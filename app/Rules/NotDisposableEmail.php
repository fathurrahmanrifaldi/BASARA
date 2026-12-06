<?php

namespace App\Rules;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

class NotDisposableEmail implements ValidationRule
{
    /**
     * Daftar domain email sementara (disposable/temporary) yang umum dipakai bot/spammer.
     */
    private const BLOCKED_DOMAINS = [
        '10minutemail.com',
        '10minutemail.net',
        'burnermail.io',
        'dispostable.com',
        'dropmail.me',
        'emailondeck.com',
        'fakeinbox.com',
        'fakemailgenerator.com',
        'getairmail.com',
        'getnada.com',
        'guerrillamail.biz',
        'guerrillamail.com',
        'guerrillamail.de',
        'guerrillamail.info',
        'guerrillamail.net',
        'guerrillamail.org',
        'harakirimail.com',
        'inboxbear.com',
        'incognitomail.org',
        'mailcatch.com',
        'maildrop.cc',
        'mailinator.com',
        'mailinator.net',
        'mailnesia.com',
        'mintemail.com',
        'mohmal.com',
        'moakt.com',
        'mytemp.email',
        'sharklasers.com',
        'spamgourmet.com',
        'temp-mail.io',
        'temp-mail.org',
        'tempail.com',
        'tempmail.com',
        'tempmail.net',
        'tempmailo.com',
        'throwawaymail.com',
        'trashmail.com',
        'trashmail.net',
        'yopmail.com',
        'yopmail.fr',
        'yopmail.net',
    ];

    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (!is_string($value) || !str_contains($value, '@')) {
            return;
        }

        $domain = strtolower(trim(substr(strrchr($value, '@'), 1)));

        foreach (self::BLOCKED_DOMAINS as $blocked) {
            if ($domain === $blocked || str_ends_with($domain, '.' . $blocked)) {
                $fail('Email sementara (disposable email) tidak diperbolehkan. Gunakan email aktif Anda atau daftar via Google.');
                return;
            }
        }
    }
}
