<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Rules\NotDisposableEmail;
use App\Rules\TurnstileValid;
use App\Services\EmailQuotaGuard;
use Illuminate\Foundation\Auth\RegistersUsers;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

class RegisterController extends Controller
{
    use RegistersUsers;

    /**
     * Setelah registrasi, redirect ke halaman "cek email".
     * User sudah login tapi perlu verifikasi email dulu.
     */
    protected $redirectTo = '/email/verify';

    public function __construct()
    {
        $this->middleware('guest');
        $this->middleware('throttle:auth-register')->only('register');
    }

    /**
     * Validasi input registrasi.
     */
    protected function validator(array $data)
    {
        return Validator::make($data, [
            'name'     => ['required', 'string', 'max:255'],
            'email'    => [
                'required',
                'string',
                'email',
                'max:255',
                new NotDisposableEmail(),
                Rule::unique('users')->whereNotNull('email_verified_at'),
            ],
            'password' => ['required', 'string', 'confirmed', Password::min(8)->letters()->numbers()],
            'no_hp'    => ['nullable', 'string', 'max:15'],
            'alamat'   => ['nullable', 'string'],
            'cf-turnstile-response' => [new TurnstileValid(request()->ip())],
        ], [
            'name.required'      => 'Nama lengkap wajib diisi.',
            'email.required'     => 'Alamat email wajib diisi.',
            'email.unique'       => 'Email ini sudah terdaftar dan terverifikasi. Silakan login.',
            'password.min'       => 'Password minimal 8 karakter.',
            'password.letters'   => 'Password harus mengandung minimal 1 huruf.',
            'password.numbers'   => 'Password harus mengandung minimal 1 angka.',
            'password.confirmed' => 'Konfirmasi password tidak cocok.',
        ]);
    }

    /**
     * Override register: buat user, login, dan kirim email verifikasi secara aman dengan guard kuota.
     */
    public function register(Request $request)
    {
        $this->validator($request->all())->validate();

        DB::beginTransaction();
        try {
            $user = $this->create($request->all());
            DB::commit();
        } catch (\Exception $e) {
            DB::rollBack();
            return back()->with('error', 'Terjadi kesalahan saat registrasi. Silakan coba lagi.')->withInput();
        }

        $this->guard()->login($user);

        $emailGuard = app(EmailQuotaGuard::class);
        $result = $emailGuard->attempt(
            purpose: 'verify',
            email: $user->email,
            ip: (string) $request->ip(),
            sendCallback: function () use ($user) {
                $user->sendEmailVerificationNotification();
                return true;
            },
            cooldownSeconds: 120,
            ipHourlyLimit: 3,
        );

        if ($result['sent']) {
            return redirect()->route('verification.notice')->with('resent', true);
        }

        $warning = match ($result['reason']) {
            'cooldown'    => "Email verifikasi baru saja dikirim ke alamat ini. Silakan periksa inbox/spam atau tunggu {$result['retry_after']} detik untuk mengirim ulang.",
            'daily_limit' => 'Batas pengiriman email harian sedang penuh. Silakan keluar lalu daftar cepat menggunakan akun Google, atau coba lagi besok.',
            'ip_limit'    => 'Batas pengiriman email sementara dari jaringan Anda tercapai. Silakan coba lagi dalam 1 jam atau daftar menggunakan Google.',
            default       => 'Akun Anda berhasil dibuat, namun email verifikasi belum dapat dikirim saat ini. Silakan coba klik Kirim Ulang beberapa saat lagi.',
        };

        return redirect()->route('verification.notice')->with('resend_error', $warning);
    }

    /**
     * Buat user baru — status langsung approved (tidak perlu persetujuan Admin).
     * Email verification yang menjadi gatekeeper.
     */
    protected function create(array $data)
    {
        // Jika email sudah ada tapi belum terverifikasi (lolos validasi),
        // perbarui akun tersebut alih-alih membuat baru.
        $existing = User::where('email', $data['email'])
            ->whereNull('email_verified_at')
            ->where('role', 'nasabah')
            ->first();

        $attributes = [
            'name'     => $data['name'],
            'password' => Hash::make($data['password']),
            'role'     => 'nasabah',
            'status'   => 'approved', // langsung approved, gatekeeper adalah email verification
        ];

        $nasabahData = [
            'no_hp'  => $data['no_hp'] ?? null,
            'alamat' => $data['alamat'] ?? null,
        ];

        if ($existing) {
            $existing->update($attributes);
            $existing->nasabah()->updateOrCreate(['user_id' => $existing->id], $nasabahData);
            return $existing;
        }

        $user = User::create($attributes + ['email' => $data['email']]);
        $user->nasabah()->create($nasabahData);

        return $user;
    }
}
