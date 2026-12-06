<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;

class EmailQuotaGuard
{
    public function dailyLimit(): int
    {
        return max(1, (int) config('mail.daily_limit', 85));
    }

    public function dailyCount(): int
    {
        return (int) Cache::get($this->dailyKey(), 0);
    }

    public function hasDailyQuota(): bool
    {
        return $this->dailyCount() < $this->dailyLimit();
    }

    public function cooldownRemaining(string $purpose, string $email): int
    {
        $expiresAt = (int) Cache::get($this->emailCooldownKey($purpose, $email), 0);
        return max(0, $expiresAt - time());
    }

    public function ipCount(string $purpose, string $ip): int
    {
        return (int) Cache::get($this->ipHourlyKey($purpose, $ip), 0);
    }

    /**
     * Cek apakah request boleh mengirim email berdasarkan kuota harian global,
     * batas per-IP per jam, dan cooldown per-alamat-email.
     *
     * @return array{allowed: bool, reason: ?string, retry_after: int}
     */
    public function check(string $purpose, string $email, string $ip, int $ipHourlyLimit = 3): array
    {
        if (!$this->hasDailyQuota()) {
            return ['allowed' => false, 'reason' => 'daily_limit', 'retry_after' => 0];
        }

        $remaining = $this->cooldownRemaining($purpose, $email);
        if ($remaining > 0) {
            return ['allowed' => false, 'reason' => 'cooldown', 'retry_after' => $remaining];
        }

        if ($this->ipCount($purpose, $ip) >= $ipHourlyLimit) {
            return ['allowed' => false, 'reason' => 'ip_limit', 'retry_after' => 0];
        }

        return ['allowed' => true, 'reason' => null, 'retry_after' => 0];
    }

    /**
     * Jalankan callback pengiriman email secara aman (try-catch) sambil mencatat
     * kuota harian global, kuota IP per jam, dan cooldown per email.
     *
     * Callback harus mengembalikan true jika email benar-benar terkirim, atau
     * false jika tidak ada email yang dikirim (mis. email tidak terdaftar).
     *
     * @return array{sent: bool, reason: ?string, retry_after: int}
     */
    public function attempt(
        string $purpose,
        string $email,
        string $ip,
        callable $sendCallback,
        int $cooldownSeconds = 120,
        int $ipHourlyLimit = 3
    ): array {
        $check = $this->check($purpose, $email, $ip, $ipHourlyLimit);
        if (!$check['allowed']) {
            return [
                'sent'        => false,
                'reason'      => $check['reason'],
                'retry_after' => $check['retry_after'],
            ];
        }

        try {
            $actuallySent = (bool) $sendCallback();
        } catch (\Throwable $e) {
            Log::error("Gagal mengirim email [{$purpose}] ke {$email}: " . $e->getMessage());
            return ['sent' => false, 'reason' => 'error', 'retry_after' => 0];
        }

        // Selalu catat cooldown email & hitungan IP untuk mencegah probing/spam berulang
        $this->markEmailCooldown($purpose, $email, $cooldownSeconds);
        $this->incrementIpCounter($purpose, $ip);

        if ($actuallySent) {
            $this->incrementDailyCounter();
        }

        return ['sent' => $actuallySent, 'reason' => null, 'retry_after' => 0];
    }

    private function incrementDailyCounter(): void
    {
        $key = $this->dailyKey();
        $ttl = now('UTC')->endOfDay()->addHour();

        if (!Cache::has($key)) {
            Cache::put($key, 1, $ttl);
            return;
        }

        Cache::increment($key);
    }

    private function incrementIpCounter(string $purpose, string $ip): void
    {
        $key = $this->ipHourlyKey($purpose, $ip);

        if (!Cache::has($key)) {
            Cache::put($key, 1, now()->addHour());
            return;
        }

        Cache::increment($key);
    }

    private function markEmailCooldown(string $purpose, string $email, int $cooldownSeconds): void
    {
        Cache::put(
            $this->emailCooldownKey($purpose, $email),
            time() + $cooldownSeconds,
            now()->addSeconds($cooldownSeconds)
        );
    }

    private function dailyKey(): string
    {
        return 'email_quota_daily_' . now('UTC')->toDateString();
    }

    private function emailCooldownKey(string $purpose, string $email): string
    {
        return 'email_cooldown_' . $purpose . '_' . sha1(strtolower(trim($email)));
    }

    private function ipHourlyKey(string $purpose, string $ip): string
    {
        return 'email_ip_hourly_' . $purpose . '_' . sha1($ip);
    }
}
