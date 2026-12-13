# Completions for age (FiloSottile/age: cmd/age/age.go).

@refresh 30sec
def age-ssh-pubkeys []: nothing -> list<string> {
    let ssh_dir = ($nu.home-dir | path join ".ssh")
    if ($ssh_dir | path exists) {
        try {
            glob $"($ssh_dir)/*.pub"
            | each {|p| open --raw $p | lines | first }
            | where ($it | is-not-empty)
        } catch { [] }
    } else {
        []
    }
}

# Simple, modern, and secure file encryption (decrypt mode)
@example "Generate an encrypted file that can be decrypted with a passphrase" "age -p -o <path_to_encrypted_file_age> <path_to_unencrypted_file>"
@example "Encrypt a file with one or more public keys entered as literals (repeat the `--recipient` flag to specify multiple public keys)" "age -r <public_key> -o <path_to_encrypted_file_age> <path_to_unencrypted_file>"
@example "Encrypt a file to one or more recipients with their public keys specified in a file (one per line)" "age -R <path_to_recipients_file_txt> -o <path_to_encrypted_file_age> <path_to_unencrypted_file>"
@example "Decrypt a file with a passphrase" "age -d -o <path_to_decrypted_file> <path_to_encrypted_file_age>"
@example "Decrypt a file with a private key file" "age -d -i <path_to_private_key_file> -o <path_to_decrypted_file> <path_to_encrypted_file_age>"
export extern age [
    --decrypt(-d)          # Decrypt the input to the output
    --output(-o): path     # Write decrypted output to file (default: stdout)
    --identity(-i)*: path  # Private identity file or passphrase-encrypted key (`-` for stdin)
    -j*: string            # Data-less age plugin name (e.g. `agent`, `yubikey`)
    --version              # Print age version
    --help(-h)             # Show usage help
    input?: path           # Encrypted input file (default: stdin)
]

# Simple, modern, and secure file encryption (encrypt mode, default)
@at-most-one [--passphrase --recipient]
@at-most-one [--passphrase --recipients-file]
@at-most-one [--passphrase --identity]
@at-most-one [--passphrase -j]
export extern age [
    --encrypt(-e)                           # Encrypt the input to the output (default)
    --passphrase(-p)                        # Encrypt symmetrically with an interactive scrypt passphrase
    --recipient(-r)*: string@age-ssh-pubkeys # Recipient `age1...` or `ssh-ed25519`/`ssh-rsa` public key
    --recipients-file(-R)*: path            # File listing one recipient per line (`-` for stdin)
    --identity(-i)*: path                   # Encrypt to recipients derived from identity file (requires -e)
    -j*: string                             # Data-less age plugin name (requires -e)
    --armor(-a)                             # Encode encrypted output in PEM ASCII armor
    --output(-o): path                      # Write ciphertext to file (default: stdout)
    --version                               # Print age version
    --help(-h)                              # Show usage help
    input?: path                            # Plaintext input file (default: stdin)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
