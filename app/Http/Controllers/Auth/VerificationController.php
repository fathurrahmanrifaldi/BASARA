<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Rules\TurnstileValid;
use App\Services\EmailQuotaGuard;
use Illuminate\Foundation\Auth\VerifiesEmails;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;

class VerificationController extends Controller
{
    use VerifiesEmails;

    /**
     * Setelah verifikasi berhasil, langsung ke dashboard nasabah.
     */
    protected $redirectTo = '/home';

    public function __construct()
    {
        $this->middleware('auth');
        // signed: URL verifikasi harus memiliki tanda tangan valid (anti-tamper)
        $this->middleware('signed')->only('verify');
        // throttle: verifikasi 6x/menit, kirim ulang maks 1x/menit
        $this->middleware('throttle:6,1')->only('verify');
        $this->middleware('throttle:1,1')->only('resend');
    }

    /**
     * Tampilkan halaman verifikasi beserta sisa waktu cooldown dari server.
     */
    public function show(Request $request)
    {
        if ($request->user()->hasVerifiedEmail()) {
            return redirect($this->redirectPath());
        }

        $cooldownSeconds = app(EmailQuotaGuard::class)
            ->cooldownRemaining('verify', $request->user()->email);

        return view('auth.verify', compact('cooldownSeconds'));
    }

    /**
     * Override resend: proteksi Turnstile, limit per user (3x/jam), cooldown email,
     * limit IP per jam, dan guard kuota harian Resend.
     */
    public function resend(Request $request)
    {
        // Jika sudah verified, redirect ke home
        if ($request->user()->hasVerifiedEmail()) {
            return redirect($this->redirectPath());
        }

        $request->validate([
            'cf-turnstile-response' => [new TurnstileValid($request->ip())],
        ]);

        $userId = $request->user()->id;
        $cacheKey = "email_verify_resend_{$userId}";

        // Cek berapa kali sudah kirim dalam 1 jam terakhir
        $sentCount = Cache::get($cacheKey, 0);

        if ($sentCount >= 3) {
            return back()->with('resend_error',
                'Batas pengiriman email tercapai (3 kali per jam). Silakan coba lagi nanti atau periksa folder spam.'
            );
        }

        $emailGuard = app(EmailQuotaGuard::class);
        $result = $emailGuard->attempt(
            purpose: 'verify',
            email: $request->user()->email,
            ip: (string) $request->ip(),
            sendCallback: function () use ($request) {
                $request->user()->sendEmailVerificationNotification();
                return true;
            },
            cooldownSeconds: 120,
            ipHourlyLimit: 3,
        );

        if ($result['sent']) {
            Cache::put($cacheKey, $sentCount + 1, now()->addHour());
            return back()->with('resent', true);
        }

        $errorMessage = match ($result['reason']) {
            'cooldown'    => "Mohon tunggu {$result['retry_after']} detik sebelum mengirim ulang email verifikasi.",
            'daily_limit' => 'Batas pengiriman email harian sistem sedang penuh. Silakan keluar lalu masuk menggunakan akun Google, atau coba lagi besok.',
            'ip_limit'    => 'Batas pengiriman email sementara dari jaringan Anda tercapai. Silakan coba lagi dalam 1 jam.',
            default       => 'Gagal mengirim email verifikasi saat ini. Silakan coba beberapa saat lagi.',
        };

        return back()->with('resend_error', $errorMessage);
    }
}
