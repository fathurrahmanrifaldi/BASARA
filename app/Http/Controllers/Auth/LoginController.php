<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Rules\TurnstileValid;
use Illuminate\Foundation\Auth\AuthenticatesUsers;
use Illuminate\Http\Request;

class LoginController extends Controller
{
    use AuthenticatesUsers;

    /**
     * Redirect setelah login berhasil.
     */
    protected $redirectTo = '/home';

    public function __construct()
    {
        // Batasi percobaan login: max 5 kali per 1 menit (brute force protection)
        $this->middleware('guest')->except('logout');
        $this->middleware('auth')->only('logout');
        $this->middleware('throttle:5,1')->only('login');
    }

    /**
     * Validasi login termasuk verifikasi Cloudflare Turnstile jika aktif.
     */
    protected function validateLogin(Request $request)
    {
        $request->validate([
            $this->username()     => 'required|string',
            'password'            => 'required|string',
            'cf-turnstile-response' => [new TurnstileValid($request->ip())],
        ]);
    }

    /**
     * Blokir akun yang berstatus nonaktif segera setelah autentikasi berhasil.
     */
    protected function authenticated(Request $request, $user)
    {
        if (!$user->isAktif()) {
            $this->guard()->logout();
            $request->session()->invalidate();
            $request->session()->regenerateToken();

            return redirect()->route('login')
                ->with('error', 'Akun Anda telah dinonaktifkan. Hubungi Ketua RW untuk informasi lebih lanjut.');
        }
    }

    /**
     * Override pesan terlalu banyak percobaan login (Bahasa Indonesia).
     */
    protected function sendLockoutResponse(Request $request)
    {
        $seconds = $this->limiter()->availableIn(
            $this->throttleKey($request)
        );

        return redirect()->back()
            ->withInput($request->only($this->username(), 'remember'))
            ->withErrors([
                $this->username() => trans('Terlalu banyak percobaan login. Silakan coba lagi dalam :seconds detik.', [
                    'seconds' => $seconds,
                ]),
            ]);
    }
}
