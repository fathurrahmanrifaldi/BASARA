<?php

namespace App\Rules;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class TurnstileValid implements ValidationRule
{
    /**
     * Pastikan rule tetap dijalankan meski field cf-turnstile-response kosong atau tidak dikirim.
     */
    public bool $implicit = true;

    public function __construct(
        private readonly ?string $remoteIp = null
    ) {}

    public static function isEnabled(): bool
    {
        return filled(config('services.turnstile.site_key'))
            && filled(config('services.turnstile.secret_key'));
    }

    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (!self::isEnabled()) {
            return;
        }

        if (!is_string($value) || trim($value) === '') {
            $fail('Silakan selesaikan verifikasi keamanan (CAPTCHA) terlebih dahulu.');
            return;
        }

        try {
            $payload = [
                'secret'   => config('services.turnstile.secret_key'),
                'response' => $value,
            ];

            if ($this->remoteIp) {
                $payload['remoteip'] = $this->remoteIp;
            }

            $response = Http::asForm()
                ->timeout(5)
                ->post('https://challenges.cloudflare.com/turnstile/v0/siteverify', $payload);

            if (!$response->successful() || !$response->json('success', false)) {
                $fail('Verifikasi keamanan (CAPTCHA) gagal atau kedaluwarsa. Silakan coba lagi.');
            }
        } catch (\Throwable $e) {
            Log::warning('Cloudflare Turnstile verification error: ' . $e->getMessage());
            $fail('Verifikasi keamanan tidak dapat diproses saat ini. Silakan coba beberapa saat lagi.');
        }
    }
}
