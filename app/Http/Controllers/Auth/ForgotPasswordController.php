<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Rules\TurnstileValid;
use App\Services\EmailQuotaGuard;
use Illuminate\Foundation\Auth\SendsPasswordResetEmails;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Password;

class ForgotPasswordController extends Controller
{
    use SendsPasswordResetEmails;

    public function __construct()
    {
        // Proteksi: maks 3 request forgot password per 10 menit per IP
        // Mencegah spam / enumerasi email
        $this->middleware('throttle:3,10');
    }

    /**
     * Validasi email + Cloudflare Turnstile (jika aktif).
     */
    protected function validateEmail(Request $request)
    {
        $request->validate([
            'email'                 => 'required|email',
            'cf-turnstile-response' => [new TurnstileValid($request->ip())],
        ]);
    }

    /**
     * Override pengiriman link reset password dengan guard kuota Resend & try-catch.
     */
    public function sendResetLinkEmail(Request $request)
    {
        $this->validateEmail($request);

        $email = (string) $request->input('email');
        $ip = (string) $request->ip();
        $emailGuard = app(EmailQuotaGuard::class);

        $check = $emailGuard->check('reset', $email, $ip, ipHourlyLimit: 3);

        if (!$check['allowed']) {
            if ($check['reason'] === 'daily_limit') {
                return back()
                    ->withInput($request->only('email'))
                    ->withErrors([
                        'email' => 'Layanan pengiriman email harian sedang mencapai batas. Silakan login menggunakan Google atau hubungi pengurus RW.',
                    ]);
            }

            // Untuk cooldown / ip_limit tetap tampilkan pesan generik agar anti-enumeration terjaga
            return $this->sendResetLinkResponse($request, Password::RESET_LINK_SENT);
        }

        $brokerResponse = null;
        $result = $emailGuard->attempt(
            purpose: 'reset',
            email: $email,
            ip: $ip,
            sendCallback: function () use ($request, &$brokerResponse) {
                $brokerResponse = $this->broker()->sendResetLink(
                    $this->credentials($request)
                );

                return $brokerResponse === Password::RESET_LINK_SENT;
            },
            cooldownSeconds: 180,
            ipHourlyLimit: 3,
        );

        if ($result['reason'] === 'error') {
            return back()
                ->withInput($request->only('email'))
                ->withErrors([
                    'email' => 'Gagal mengirim email reset password saat ini. Silakan coba beberapa saat lagi.',
                ]);
        }

        return $brokerResponse === Password::RESET_LINK_SENT
            ? $this->sendResetLinkResponse($request, $brokerResponse)
            : $this->sendResetLinkFailedResponse($request, $brokerResponse);
    }

    /**
     * Override: respons ketika email tidak ditemukan — pakai pesan yang tidak
     * mengungkapkan apakah email terdaftar atau tidak (anti-enumeration).
     */
    protected function sendResetLinkFailedResponse(Request $request, $response)
    {
        // Pakai pesan yang sama baik email ada maupun tidak ada
        // untuk mencegah user/attacker mengetahui email mana yang terdaftar
        return back()
            ->withInput($request->only('email'))
            ->with('status', 'Jika email terdaftar, link reset password akan dikirim ke inbox Anda.');
    }

    /**
     * Override: respons ketika email berhasil dikirim.
     */
    protected function sendResetLinkResponse(Request $request, $response)
    {
        return back()->with('status', 'Jika email terdaftar, link reset password akan dikirim ke inbox Anda.');
    }
}
