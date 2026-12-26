# Completions for pass-otp, written in the completion language.
#
# pass-otp is the one-time-password extension of pass.

export use ../../nu-complete [pass-files pass-directories pass-entries]

# Generate an OTP code.
export extern "pass otp" [
    --clip(-c)               # Copy the code to the clipboard, cleared after 45 seconds
    --quiet(-q)              # Don't say that the code was copied
    name: string@pass-files  # The password holding the OTP secret
]

# Generate an OTP code.
export extern "pass otp code(show)" [
    --clip(-c)               # Copy the code to the clipboard, cleared after 45 seconds
    --quiet(-q)              # Don't say that the code was copied
    name: string@pass-files  # The password holding the OTP secret
]

# Prompt for an OTP key and insert it.
export extern "pass otp insert(add)" [
    --force(-f)                 # Overwrite an existing key URI without asking
    --echo(-e)                  # Echo what is typed
    --secret(-s)                # Prompt for the secret (SHA1, 30 s, 6 digits), not a key URI
    --issuer(-i): string        # Issuer of the key (with --secret)
    --account(-a): string       # Account the key belongs to (with --secret)
    --path(-p): string@pass-directories  # Folder to insert into, named from the URI's label
    name?: string@pass-entries  # The password to insert into (default: the URI's label)
]

# Append an OTP key URI to a password.
export extern "pass otp append" [
    --force(-f)                 # Overwrite an existing key URI without asking
    --echo(-e)                  # Echo what is typed
    --secret(-s)                # Prompt for the secret, not a key URI
    --issuer(-i): string        # Issuer of the key (with --secret)
    --account(-a): string       # Account the key belongs to (with --secret)
    name: string@pass-files     # The password to append to
]

# Show the key URI of a password.
export extern "pass otp uri" [
    (
        --clip(-c)           # Copy the URI to the clipboard
        | --qrcode(-q)       # Show the URI as a QR code
    )?
    name: string@pass-files  # The password
]

# Check that a URI is a valid OTP key URI.
export extern "pass otp validate" [
    uri: string  # The otpauth:// URI
]

# Print help.
export extern "pass otp help" []

# Print the version.
export extern "pass otp version" []
