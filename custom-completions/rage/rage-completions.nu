# Completions for rage, rage-keygen, and rage-mount (str4d/rage: rage/src/bin/{rage,rage-keygen,rage-mount}/cli.rs).

const RAGE_MOUNT_TYPES = {
    tar: "Mount an age-encrypted TAR archive via FUSE"
    zip: "Mount an age-encrypted ZIP archive via FUSE"
}

@refresh 30sec
def rage-ssh-pubkeys []: nothing -> list<string> {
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

# Rust implementation of age file encryption (decrypt mode)
@at-most-one [--identity -j]
@example "Decrypt a file with `identity_file` and save it to `message`" "rage --decrypt --identity <path_to_identity_file> --output <message>"
export extern rage [
    --decrypt(-d)           # Decrypt the input
    --max-work-factor: int  # Maximum scrypt work factor (log2 N) permitted during decryption
    --identity(-i)*: path   # Identity file to decrypt with (`-` for stdin)
    -j: string              # Decrypt using default identity of named age plugin
    --output(-o): path      # Write decrypted plaintext to file (default: stdout)
    --help(-h)              # Print help information
    --version(-V)           # Print version information
    input?: path            # Encrypted file to decrypt (default: stdin)
]

# Rust implementation of age file encryption (encrypt mode, default)
@at-most-one [--passphrase --recipient]
@at-most-one [--passphrase --recipients-file]
@at-most-one [--passphrase --identity]
export extern rage [
    --encrypt(-e)                            # Encrypt the input (default)
    --passphrase(-p)                         # Encrypt with a passphrase instead of recipients
    --max-work-factor: int                   # Maximum scrypt work factor when reading encrypted identities
    --armor(-a)                              # Encrypt to PEM-armored ASCII output
    --recipient(-r)*: string@rage-ssh-pubkeys # Encrypt to recipient public key (`age1...` or SSH pubkey)
    --recipients-file(-R)*: path             # Encrypt to recipients listed in file (`-` for stdin)
    --identity(-i)*: path                    # Encrypt to recipients corresponding to identity file
    --output(-o): path                       # Write ciphertext to file (default: stdout)
    --help(-h)                               # Print help information
    --version(-V)                            # Print version information
    input?: path                             # Plaintext file to encrypt (default: stdin)
]

# Generate age key pairs or convert identity files to recipient lists
@at-most-one [-y --pq]
export extern rage-keygen [
    --output(-o): path  # Write generated key or recipients to file (default: stdout)
    -y                  # Convert an identity file into a recipients file
    --pq[=]: bool       # Generate post-quantum ML-KEM-768 + X25519 hybrid key (`--pq=false` for X25519)
    --help(-h)          # Print help information
    --version(-V)       # Print version information
    input?: path        # Input identity file when `-y` is specified (default: stdin)
]

# Mount an age-encrypted tar or zip archive as a read-only FUSE filesystem
export extern rage-mount [
    --types(-t): string@$RAGE_MOUNT_TYPES  # Archive container format (`tar` or `zip`)
    --max-work-factor: int                 # Maximum scrypt work factor allowed for passphrase decryption
    --identity(-i)*: path                  # Identity file to decrypt archive with
    --help(-h)                             # Print help information
    --version(-V)                          # Print version information
    filename: path                         # Encrypted `.tar.age` or `.zip.age` archive to mount
    mountpoint: directory                  # Target directory where FUSE filesystem will be mounted
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
