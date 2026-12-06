<?php

namespace Tests\Feature;

use App\Models\User;
use App\Services\EmailQuotaGuard;
use Illuminate\Auth\Notifications\ResetPassword;
use Illuminate\Auth\Notifications\VerifyEmail;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class AuthResendProtectionTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();

        Cache::flush();

        // Buat skema minimal SQLite agar tidak tergantung migrasi MySQL-specific ALTER ENUM
        Schema::dropIfExists('password_reset_tokens');
        Schema::dropIfExists('nasabah');
        Schema::dropIfExists('users');

        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('email')->unique();
            $table->timestamp('email_verified_at')->nullable();
            $table->string('password');
            $table->string('status')->default('aktif');
            $table->string('google_id')->nullable();
            $table->string('role')->default('nasabah');
            $table->rememberToken();
            $table->timestamps();
        });

        Schema::create('nasabah', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->text('alamat')->nullable();
            $table->string('no_hp')->nullable();
            $table->decimal('saldo', 12, 2)->default(0);
            $table->timestamps();
        });

        Schema::create('password_reset_tokens', function (Blueprint $table) {
            $table->string('email')->primary();
            $table->string('token');
            $table->timestamp('created_at')->nullable();
        });
    }

    public function test_register_rejects_disposable_email_and_weak_password(): void
    {
        Notification::fake();

        $response = $this->post('/register', [
            'name'                  => 'Bot Spammer',
            'email'                 => 'spam@mailinator.com',
            'password'              => '12345678',
            'password_confirmation' => '12345678',
        ]);

        $response->assertSessionHasErrors(['email', 'password']);
        Notification::assertNothingSent();
        $this->assertDatabaseCount('users', 0);
    }

    public function test_register_enforces_turnstile_when_configured(): void
    {
        Notification::fake();
        Config::set('services.turnstile.site_key', 'test-site-key');
        Config::set('services.turnstile.secret_key', 'test-secret-key');

        // Tanpa token -> ditolak
        $failResponse = $this->post('/register', [
            'name'                  => 'Budi Warga',
            'email'                 => 'budi@gmail.com',
            'password'              => 'Rahasia123',
            'password_confirmation' => 'Rahasia123',
        ]);
        $failResponse->assertSessionHasErrors(['cf-turnstile-response']);
        Notification::assertNothingSent();

        // Dengan token valid -> berhasil
        Http::fake([
            'https://challenges.cloudflare.com/turnstile/v0/siteverify' => Http::response(['success' => true], 200),
        ]);

        $okResponse = $this->post('/register', [
            'name'                  => 'Budi Warga',
            'email'                 => 'budi@gmail.com',
            'password'              => 'Rahasia123',
            'password_confirmation' => 'Rahasia123',
            'cf-turnstile-response' => 'valid-token',
        ]);

        $okResponse->assertRedirect(route('verification.notice'));
        $okResponse->assertSessionHas('resent', true);
        Notification::assertSentTimes(VerifyEmail::class, 1);
    }

    public function test_register_does_not_spam_resend_on_daily_limit_or_cooldown(): void
    {
        Notification::fake();

        // 1. Registrasi pertama berhasil & memicu 1 email
        $this->post('/register', [
            'name'                  => 'Siti Aminah',
            'email'                 => 'siti@gmail.com',
            'password'              => 'Rahasia123',
            'password_confirmation' => 'Rahasia123',
        ])->assertRedirect(route('verification.notice'));

        $this->post('/logout');

        // 2. Registrasi ulang email unverified yang sama dalam cooldown -> 0 email tambahan
        $second = $this->post('/register', [
            'name'                  => 'Siti Aminah',
            'email'                 => 'siti@gmail.com',
            'password'              => 'Rahasia123',
            'password_confirmation' => 'Rahasia123',
        ]);
        $second->assertRedirect(route('verification.notice'));
        $second->assertSessionHas('resend_error');
        Notification::assertSentTimes(VerifyEmail::class, 1);

        // 3. Simulasi kuota harian tercapai
        $this->post('/logout');
        Config::set('mail.daily_limit', 1);

        $third = $this->post('/register', [
            'name'                  => 'Andi Warga',
            'email'                 => 'andi@gmail.com',
            'password'              => 'Rahasia123',
            'password_confirmation' => 'Rahasia123',
        ]);
        $third->assertRedirect(route('verification.notice'));
        $third->assertSessionHas('resend_error');
        Notification::assertSentTimes(VerifyEmail::class, 1);
    }

    public function test_register_route_rate_limits_excessive_attempts_per_ip(): void
    {
        Notification::fake();

        for ($i = 1; $i <= 5; $i++) {
            $this->post('/register', [
                'name'                  => "Warga {$i}",
                'email'                 => "warga{$i}@gmail.com",
                'password'              => 'Rahasia123',
                'password_confirmation' => 'Rahasia123',
            ]);
            $this->post('/logout');
        }

        // Percobaan ke-6 dari IP sama harus ditahan oleh auth-register rate limiter
        $blocked = $this->post('/register', [
            'name'                  => 'Warga 6',
            'email'                 => 'warga6@gmail.com',
            'password'              => 'Rahasia123',
            'password_confirmation' => 'Rahasia123',
        ]);
        $blocked->assertSessionHasErrors(['email']);
        $this->assertDatabaseMissing('users', ['email' => 'warga6@gmail.com']);
    }

    public function test_forgot_password_respects_cooldown_and_daily_limit_without_enumeration(): void
    {
        Notification::fake();

        $user = User::create([
            'name'              => 'Warga Aktif',
            'email'             => 'warga@gmail.com',
            'password'          => Hash::make('Rahasia123'),
            'role'              => 'nasabah',
            'status'            => 'approved',
            'email_verified_at' => now(),
        ]);

        // Request ke-1: kirim email reset
        $first = $this->post('/password/email', ['email' => $user->email]);
        $first->assertSessionHas('status');
        Notification::assertSentTimes(ResetPassword::class, 1);

        // Request ke-2 dalam cooldown: tetap tampilkan pesan generik tapi TIDAK kirim email
        $second = $this->post('/password/email', ['email' => $user->email]);
        $second->assertSessionHas('status');
        Notification::assertSentTimes(ResetPassword::class, 1);

        // Simulasi kuota harian penuh
        Config::set('mail.daily_limit', 1);
        $third = $this->post('/password/email', ['email' => 'lain@gmail.com']);
        $third->assertSessionHasErrors(['email']);
        Notification::assertSentTimes(ResetPassword::class, 1);
    }

    public function test_inactive_user_cannot_login(): void
    {
        $inactive = User::create([
            'name'              => 'Petugas Nonaktif',
            'email'             => 'nonaktif@gmail.com',
            'password'          => Hash::make('Rahasia123'),
            'role'              => 'admin',
            'status'            => 'nonaktif',
            'email_verified_at' => now(),
        ]);

        $response = $this->post('/login', [
            'email'    => $inactive->email,
            'password' => 'Rahasia123',
        ]);

        $response->assertRedirect(route('login'));
        $response->assertSessionHas('error');
        $this->assertGuest();
    }

    public function test_email_quota_guard_handles_mailer_exceptions_safely(): void
    {
        $guard = app(EmailQuotaGuard::class);

        $result = $guard->attempt(
            purpose: 'verify',
            email: 'gagal@gmail.com',
            ip: '127.0.0.1',
            sendCallback: function () {
                throw new \RuntimeException('429 Resend daily quota exceeded');
            }
        );

        $this->assertFalse($result['sent']);
        $this->assertSame('error', $result['reason']);
        $this->assertSame(0, $guard->dailyCount());
    }
}
