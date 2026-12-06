<?php

namespace Tests\Unit;

use App\Models\User;
use App\Rules\NotDisposableEmail;
use App\Rules\TurnstileValid;
use App\Services\EmailQuotaGuard;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Validator;
use Tests\TestCase;

class AuthProtectionUnitTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
    }

    public function test_disposable_email_domains_are_blocked(): void
    {
        foreach (['spam@mailinator.com', 'bot@sub.yopmail.com', 'x@10minutemail.com'] as $badEmail) {
            $validator = Validator::make(['email' => $badEmail], ['email' => [new NotDisposableEmail()]]);
            $this->assertTrue($validator->fails(), "Expected {$badEmail} to be rejected.");
        }

        foreach (['warga@gmail.com', 'pengurus@basara42.my.id', 'ibu@yahoo.co.id'] as $goodEmail) {
            $validator = Validator::make(['email' => $goodEmail], ['email' => [new NotDisposableEmail()]]);
            $this->assertFalse($validator->fails(), "Expected {$goodEmail} to pass.");
        }
    }

    public function test_turnstile_rule_passes_when_disabled_and_enforces_when_enabled(): void
    {
        Config::set('services.turnstile.site_key', null);
        Config::set('services.turnstile.secret_key', null);

        $disabledValidator = Validator::make(
            ['cf-turnstile-response' => ''],
            ['cf-turnstile-response' => [new TurnstileValid('127.0.0.1')]]
        );
        $this->assertFalse($disabledValidator->fails());

        Config::set('services.turnstile.site_key', 'site-key');
        Config::set('services.turnstile.secret_key', 'secret-key');

        // Missing field fails
        $missingValidator = Validator::make(
            [],
            ['cf-turnstile-response' => [new TurnstileValid('127.0.0.1')]]
        );
        $this->assertTrue($missingValidator->fails());

        // Empty token fails
        $emptyValidator = Validator::make(
            ['cf-turnstile-response' => ''],
            ['cf-turnstile-response' => [new TurnstileValid('127.0.0.1')]]
        );
        $this->assertTrue($emptyValidator->fails());

        Http::fake([
            'https://challenges.cloudflare.com/turnstile/v0/siteverify' => Http::sequence()
                ->push(['success' => false], 200)
                ->push(['success' => true], 200),
        ]);

        // Failed Cloudflare verification fails
        $rejectedValidator = Validator::make(
            ['cf-turnstile-response' => 'bad-token'],
            ['cf-turnstile-response' => [new TurnstileValid('127.0.0.1')]]
        );
        $this->assertTrue($rejectedValidator->fails());

        // Valid Cloudflare verification passes
        $okValidator = Validator::make(
            ['cf-turnstile-response' => 'good-token'],
            ['cf-turnstile-response' => [new TurnstileValid('127.0.0.1')]]
        );
        $this->assertFalse($okValidator->fails());
    }

    public function test_email_quota_guard_enforces_cooldown_ip_limit_and_daily_cap(): void
    {
        Config::set('mail.daily_limit', 2);
        $guard = app(EmailQuotaGuard::class);

        // 1. Sukses pertama
        $first = $guard->attempt('verify', 'a@gmail.com', '10.0.0.1', fn () => true, cooldownSeconds: 120, ipHourlyLimit: 2);
        $this->assertTrue($first['sent']);
        $this->assertSame(1, $guard->dailyCount());

        // 2. Email sama dalam masa cooldown -> ditahan tanpa menyentuh callback
        $called = false;
        $cooldown = $guard->attempt('verify', 'A@gmail.com', '10.0.0.1', function () use (&$called) {
            $called = true;
            return true;
        }, cooldownSeconds: 120, ipHourlyLimit: 2);
        $this->assertFalse($cooldown['sent']);
        $this->assertSame('cooldown', $cooldown['reason']);
        $this->assertFalse($called);

        // 3. Email berbeda dari IP sama -> sukses ke-2 (mencapai daily_limit=2 & ip_limit=2)
        $second = $guard->attempt('verify', 'b@gmail.com', '10.0.0.1', fn () => true, cooldownSeconds: 120, ipHourlyLimit: 2);
        $this->assertTrue($second['sent']);
        $this->assertSame(2, $guard->dailyCount());

        // 4. Dari IP baru pun tetap ditahan oleh daily_limit
        $dailyBlocked = $guard->attempt('verify', 'c@gmail.com', '10.0.0.2', fn () => true, cooldownSeconds: 120, ipHourlyLimit: 2);
        $this->assertFalse($dailyBlocked['sent']);
        $this->assertSame('daily_limit', $dailyBlocked['reason']);

        // 5. Cek ip_limit saat daily_limit masih tersedia
        Config::set('mail.daily_limit', 10);
        $ipBlocked = $guard->attempt('verify', 'd@gmail.com', '10.0.0.1', fn () => true, cooldownSeconds: 120, ipHourlyLimit: 2);
        $this->assertFalse($ipBlocked['sent']);
        $this->assertSame('ip_limit', $ipBlocked['reason']);
    }

    public function test_email_quota_guard_handles_exceptions_without_incrementing_daily_count(): void
    {
        $guard = app(EmailQuotaGuard::class);

        $result = $guard->attempt('reset', 'err@gmail.com', '10.0.0.9', function () {
            throw new \RuntimeException('Resend 429');
        });

        $this->assertFalse($result['sent']);
        $this->assertSame('error', $result['reason']);
        $this->assertSame(0, $guard->dailyCount());
    }

    public function test_user_is_aktif_uses_whitelist_statuses(): void
    {
        $this->assertTrue((new User(['status' => 'aktif']))->isAktif());
        $this->assertTrue((new User(['status' => 'approved']))->isAktif());
        $this->assertFalse((new User(['status' => 'nonaktif']))->isAktif());
        $this->assertFalse((new User(['status' => 'pending']))->isAktif());
        $this->assertFalse((new User(['status' => 'rejected']))->isAktif());
        $this->assertFalse((new User(['status' => null]))->isAktif());
    }
}
