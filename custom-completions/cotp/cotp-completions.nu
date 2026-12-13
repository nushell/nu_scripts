# Completions for cotp (replydev/cotp: src/arguments/*.rs & src/otp/{otp_type.rs,otp_algorithm.rs}).

const COTP_TYPES = {
    totp: "Time-based One-Time Password (RFC 6238, default)"
    hotp: "HMAC-based Counter One-Time Password (RFC 4226)"
    steam: "Steam Guard 5-character alphanumeric TOTP"
    yandex: "Yandex PIN-protected OTP"
    motp: "Mobile-OTP PIN + epoch digest"
}

const COTP_ALGORITHMS = {
    sha1: "HMAC-SHA1 (default)"
    sha256: "HMAC-SHA256"
    sha512: "HMAC-SHA512"
    md5: "MD5 (for mOTP)"
}

# Encrypted terminal TOTP/HOTP authenticator dashboard and vault manager
@global [--password-stdin --database-path]
export extern cotp [
    --password-stdin                 # Read vault master password from first line of stdin
    --database-path(-d): path        # Custom encrypted vault path (overrides COTP_DB_PATH)
    --help(-h)                       # Print help
    --version(-V)                    # Print version
]

# Add a new OTP account to the encrypted vault
export extern "cotp add" [
    --otpuri(-u)                          # Prompt interactively for a full `otpauth://` URI
    --type(-t): string@$COTP_TYPES        # OTP account type (default: totp)
    --issuer(-i): string                  # Service/provider name (e.g. `GitHub`)
    --label(-l): string                   # Account username or email label
    --algorithm(-a): string@$COTP_ALGORITHMS # Hash algorithm (default: sha1)
    --digits(-d): int                     # Code length from 1 to 10 (default: 6; 5 for Steam)
    --period(-e): int                     # TOTP refresh interval in seconds (default: 30)
    --counter(-c): int                    # Initial counter value (required for HOTP)
    --pin(-p): string                     # Account PIN (required for Yandex and mOTP)
    --secret-stdin                        # Read account secret key from stdin
    --help(-h)                            # Print help
]

# Modify metadata or secret key of an existing vault account
export extern "cotp edit" [
    --index(-i): int                         # 1-based account index from `cotp list`
    --issuer(-s): string                     # Updated service/issuer name
    --label(-l): string                      # Updated account label
    --algorithm(-a): string@$COTP_ALGORITHMS # Updated hash algorithm
    --digits(-d): int                        # Updated code length (1-10)
    --period(-e): int                        # Updated refresh period in seconds
    --counter(-c): int                       # Updated HOTP counter value
    --pin(-p): string                        # Updated Yandex/mOTP PIN
    --change-secret(-k)                      # Prompt interactively for a new secret key
    --help(-h)                               # Print help
]

# Print current one-time passwords once and exit
export extern "cotp list" [
    (
        --plain(-p)  # Render human-readable table (default)
        | --json(-e) # Output JSON array of `{issuer, label, otp_code}`
    )?
    --help(-h)       # Print help
]

# Delete the first matching account after confirmation
export extern "cotp delete" [
    --index(-i): int     # 1-based account index from `cotp list`
    --issuer(-s): string # Substring match on service/issuer name
    --label(-l): string  # Substring match on account label
    --help(-h)           # Print help
]

# Import OTP accounts from another authenticator backup
export extern "cotp import" [
    (
        --cotp(-c)                     # Unencrypted cotp JSON backup
        | --andotp(-e)                 # andOTP JSON backup
        | --aegis(-a)                  # Unencrypted Aegis JSON vault
        | --aegis-encrypted(-k)        # Password-encrypted Aegis JSON vault
        | --freeotp-plus(-f)           # FreeOTP+ JSON backup
        | --freeotp(-r)                # FreeOTP XML converted via `converters/freeotp.py`
        | --google-authenticator(-g)   # `otpauth-migration://` QR URI list file
        | --authy(-t)                  # Authy XML converted via `converters/authy.py`
        | --authy-exported(-u)         # Authy desktop debug JSON export
        | --microsoft-authenticator(-m) # Microsoft Authenticator DB converted via `converters/mauth.py`
        | --otp-uri(-o)                # JSON object with `items` list of `otpauth://` URIs
    )
    --path(-p): path                   # Backup file to import
    --help(-h)                         # Print help
]

# Export vault accounts to an unencrypted backup file
export extern "cotp export" [
    (
        --cotp(-c)          # Export unencrypted cotp JSON backup (default)
        | --andotp(-e)      # Export andOTP JSON backup
        | --otp-uri(-o)     # Export JSON object of `otpauth://` URIs
        | --freeotp-plus(-f) # Export FreeOTP+ JSON backup
    )?
    --path(-p): path        # Output file or directory (default: `./exported.cotp`)
    --help(-h)              # Print help
]

# Print the first matching OTP code and optionally copy it to clipboard
export extern "cotp extract" [
    --index(-i): int      # 0-based account index
    --issuer(-s): string  # Case-insensitive glob matching service/issuer
    --label(-l): string   # Case-insensitive glob matching account label
    --copy-clipboard(-c)  # Copy extracted OTP code to system clipboard
    --help(-h)            # Print help
]

# Re-encrypt the cotp vault with a new master password
export extern "cotp passwd" [
    --help(-h)  # Print help
]
