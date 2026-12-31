# Completions for sops (getsops/sops: cmd/sops/main.go).

const SOPS_STORE_TYPES = {
    yaml: "YAML document store"
    json: "JSON document store"
    dotenv: "Dotenv KEY=VALUE store"
    ini: "INI configuration store"
    binary: "Raw binary / arbitrary text blob store"
}

const SOPS_KEY_TYPES = {
    age: "age X25519 / post-quantum identities"
    pgp: "OpenPGP / GnuPG keys"
    kms: "AWS Key Management Service"
    gcp_kms: "Google Cloud KMS"
    azure_kv: "Azure Key Vault"
    hc_vault: "HashiCorp Vault Transit engine"
    hckms: "HuaweiCloud KMS"
}

const SOPS_NETWORKS = {
    tcp: "TCP network socket (default)"
    unix: "Unix domain socket"
}

@refresh 30sec
def sops-aws-profiles []: nothing -> list<string> {
    let cfg = ($nu.home-dir | path join ".aws" "config")
    let cred = ($nu.home-dir | path join ".aws" "credentials")
    mut profs = ["default"]
    if ($cfg | path exists) {
        let found = try {
            open --raw $cfg | lines | parse --regex '^\[(?:profile\s+)?(?<name>[^\]]+)\]$' | get name
        } catch { [] }
        $profs = ($profs | append $found)
    }
    if ($cred | path exists) {
        let found = try {
            open --raw $cred | lines | parse --regex '^\[(?<name>[^\]]+)\]$' | get name
        } catch { [] }
        $profs = ($profs | append $found)
    }
    $profs | uniq
}

type sops-keyservice-uri = [
    ("tcp://" | "unix://") address: text
]

type sops-keyservice-flags = (
    --enable-local-keyservice         # Use local in-process key service (default: true)
    --keyservice*: sops-keyservice-uri # Remote gRPC keyservice URI (`tcp://host:5000` or `unix:///path`)
)

type sops-master-key-flags = (
    --kms(-k): string                            # Comma-separated AWS KMS key ARNs
    --aws-profile: string@sops-aws-profiles      # AWS profile name for KMS operations
    --gcp-kms: string                            # Comma-separated GCP KMS resource IDs
    --hckms: string                              # Comma-separated HuaweiCloud KMS IDs (`region:key-uuid`)
    --azure-kv: string                           # Comma-separated Azure Key Vault key URLs
    --hc-vault-transit: string                   # Comma-separated HashiCorp Vault Transit key URIs
    --pgp(-p): string                            # Comma-separated PGP key fingerprints
    --age(-a): string                            # Comma-separated age recipient public keys
    --encryption-context: string                 # Comma-separated AWS KMS `key:value` context pairs
    --shamir-secret-sharing-threshold: int       # Number of master key groups required to reconstruct data key
)

type sops-crypt-rule-flags = (
    --unencrypted-suffix: string         # Override unencrypted key suffix (default: `_unencrypted`)
    --encrypted-suffix: string           # Encrypt only keys ending with this suffix
    --unencrypted-regex: string          # Leave keys matching regex unencrypted
    --encrypted-regex: string            # Encrypt only keys matching regex
    --unencrypted-comment-regex: string  # Leave keys whose comments match regex unencrypted
    --encrypted-comment-regex: string    # Encrypt only keys whose comments match regex
)

type sops-rotate-key-flags = (
    --add-gcp-kms: string           # Add comma-separated GCP KMS resource IDs
    --rm-gcp-kms: string            # Remove comma-separated GCP KMS resource IDs
    --add-hckms: string             # Add comma-separated HuaweiCloud KMS key IDs
    --rm-hckms: string              # Remove comma-separated HuaweiCloud KMS key IDs
    --add-azure-kv: string          # Add comma-separated Azure Key Vault key URLs
    --rm-azure-kv: string           # Remove comma-separated Azure Key Vault key URLs
    --add-kms: string               # Add comma-separated AWS KMS key ARNs
    --rm-kms: string                # Remove comma-separated AWS KMS key ARNs
    --add-hc-vault-transit: string  # Add comma-separated HashiCorp Vault Transit URIs
    --rm-hc-vault-transit: string   # Remove comma-separated HashiCorp Vault Transit URIs
    --add-age: string               # Add comma-separated age recipient public keys
    --rm-age: string                # Remove comma-separated age recipient public keys
    --add-pgp: string               # Add comma-separated PGP fingerprints
    --rm-pgp: string                # Remove comma-separated PGP fingerprints
)

# Encrypted file editor supporting age, PGP, AWS/GCP/Huawei KMS, Azure Key Vault, and Vault Transit
@global [--config]
@at-most-one [--in-place --output]
@at-most-one [--unencrypted-suffix --encrypted-suffix --unencrypted-regex --encrypted-regex --unencrypted-comment-regex --encrypted-comment-regex]
@example "Encrypt a file" "sops -e <path_to_file_json> o> <path_to_file_enc_json>"
@example "Decrypt a file to `stdout`" "sops -d <path_to_file_enc_json>"
@example "Rotate data keys for a `sops` file" "sops -r <path_to_file_enc_yaml>"
@example "Change the extension of the file once encrypted" "sops -d --input-type json <path_to_file_enc_json>"
@example "Extract keys by naming them, and array elements by numbering them" r#'sops -d --extract '["an_array"][1]' <path_to_file_enc_json>'#
export extern sops [
    --decrypt(-d)                                   # Decrypt file and write plaintext to stdout or --output
    --encrypt(-e)                                   # Encrypt file and write ciphertext to stdout or --output
    --rotate(-r)                                    # Generate a fresh data key and re-encrypt all values
    --disable-version-check                         # Skip remote latest-version check on --version
    --check-for-updates                             # Check for latest upstream release on --version
    ...sops-master-key-flags
    ...sops-crypt-rule-flags
    ...sops-rotate-key-flags
    ...sops-keyservice-flags
    --in-place(-i)                                  # Modify target file in place instead of writing stdout
    --extract: string                               # Extract specific subtree (`'["somekey"][0]'`)
    --input-type: string@$SOPS_STORE_TYPES          # Input serialization format
    --output-type: string@$SOPS_STORE_TYPES         # Output serialization format
    --show-master-keys(-s)                          # Display sops metadata block while editing
    --ignore-mac                                    # Ignore Message Authentication Code mismatch on decrypt
    --mac-only-encrypted                            # Compute MAC over encrypted values only
    --config: path                                  # Explicit `.sops.yaml` configuration file path
    --set: string                                   # Set branch to JSON value (`'["k"] {"v":true}'`)
    --indent: int                                   # Indentation spaces for YAML/JSON output
    --verbose                                       # Enable verbose debug logging
    --output: path                                  # Write output to file instead of stdout
    --filename-override: string                     # Virtual filename for creation-rule and store lookup
    --decryption-order: list<string@$SOPS_KEY_TYPES> # Ordered key backends to try during decryption
    --help(-h)                                      # Show help
    --version(-v)                                   # Print version
    file?: path                                     # Target file to edit, encrypt, decrypt, or rotate
]

# Generate shell completion scripts
export extern "sops completion" [
    --help(-h)  # Show help
]

# Generate Bash completion script
export extern "sops completion bash" [
    --help(-h)  # Show help
]

# Generate Zsh completion script
export extern "sops completion zsh" [
    --help(-h)  # Show help
]

# Execute a command with decrypted flat values injected into environment variables
@at-most-one [--background --same-process]
export extern "sops exec-env" [
    --background                                    # Run child process in background (deprecated)
    --pristine                                      # Pass only decrypted secrets without parent environment
    --user: string                                  # Unix user to execute command as
    --same-process                                  # Exec command directly in current process
    --decryption-order: list<string@$SOPS_KEY_TYPES> # Ordered key backends to try during decryption
    ...sops-keyservice-flags
    --help(-h)                                      # Show help
    file: path                                      # Encrypted SOPS file to decrypt into env
    command: string@(script sh)                     # Shell command string to execute
]

# Execute a command with decrypted file contents mounted at a temporary FIFO or file `{}`
export extern "sops exec-file" [
    --background                                    # Run child process in background (deprecated)
    --no-fifo                                       # Write plaintext to a temporary regular file instead of FIFO
    --user: string                                  # Unix user to execute command as
    --input-type: string@$SOPS_STORE_TYPES          # Input serialization format
    --output-type: string@$SOPS_STORE_TYPES         # Output serialization format for temporary file
    --filename: string                              # Basename for temporary decrypted file
    --decryption-order: list<string@$SOPS_KEY_TYPES> # Ordered key backends to try during decryption
    ...sops-keyservice-flags
    --help(-h)                                      # Show help
    file: path                                      # Encrypted SOPS file to decrypt
    command: string@(script sh)                     # Command template referencing `{}` placeholder
]

# Publish encrypted SOPS file or directory to configured S3/GCS/Vault destinations
export extern "sops publish" [
    --yes(-y)                                       # Pre-approve uploads non-interactively
    --omit-extensions                               # Strip file extensions at published destination
    --recursive                                     # Recursively publish all files inside a directory
    --verbose                                       # Enable verbose logging
    --decryption-order: list<string@$SOPS_KEY_TYPES> # Ordered key backends to try during decryption
    ...sops-keyservice-flags
    --help(-h)                                      # Show help
    file: path                                      # File or directory to publish
]

# Start a SOPS gRPC key service server
export extern "sops keyservice" [
    --network(--net): string@$SOPS_NETWORKS  # Listener network (`tcp` or `unix`)
    --address(--addr): string                # Listener address (`127.0.0.1:5000` or `/path/sops.sock`)
    --prompt                          # Prompt interactively to approve every key request
    --verbose                         # Enable verbose logging
    --help(-h)                        # Show help
]

# Inspect a file and print JSON encryption status
export extern "sops filestatus" [
    --input-type: string@$SOPS_STORE_TYPES  # Input serialization format
    --help(-h)                              # Show help
    file: path                              # File to check
]

# Modify master key groups on an existing SOPS file
export extern "sops groups" [
    --help(-h)  # Show help
]

# Add a new master key group to a SOPS file
export extern "sops groups add" [
    --file(-f): path                             # Target SOPS file to modify
    --pgp*: string                               # PGP fingerprint to include in new group
    --kms*: string                               # AWS KMS ARN to include in new group
    --aws-profile: string@sops-aws-profiles      # AWS profile for KMS requests
    --gcp-kms*: string                           # GCP KMS resource ID to include in new group
    --hckms*: string                             # HuaweiCloud KMS key ID (`region:key-uuid`)
    --azure-kv*: string                          # Azure Key Vault key URL to include in new group
    --hc-vault-transit*: string                  # HashiCorp Vault Transit key URI
    --age*: string                               # age recipient public key to include in new group
    --in-place(-i)                               # Write updated file in place
    --shamir-secret-sharing-threshold: int       # Updated Shamir group threshold
    --encryption-context: string                 # Comma-separated AWS KMS `key:value` context pairs
    ...sops-keyservice-flags
    --help(-h)                                   # Show help
]

# Delete a master key group by zero-based index from a SOPS file
export extern "sops groups delete" [
    --file(-f): path                        # Target SOPS file to modify
    --in-place(-i)                          # Write updated file in place
    --shamir-secret-sharing-threshold: int  # Updated Shamir group threshold
    ...sops-keyservice-flags
    --help(-h)                              # Show help
    index: int                              # Zero-based key group index to remove
]

# Sync master keys on SOPS files with `.sops.yaml` creation rules
@example "Update the declared keys in a `sops` file" "sops updatekeys <path_to_file_enc_yaml>"
export extern "sops updatekeys" [
    --yes(-y)                               # Apply key additions/removals without prompting
    --input-type: string@$SOPS_STORE_TYPES  # Input serialization format
    ...sops-keyservice-flags
    --help(-h)                              # Show help
    ...files: path                          # SOPS files to update keys on
]

# Decrypt a SOPS file to stdout or an output file
@at-most-one [--in-place --output]
export extern "sops decrypt" [
    --in-place(-i)                                  # Overwrite encrypted file with plaintext in place
    --extract: string                               # Extract specific subtree (`'["somekey"][0]'`)
    --output: path                                  # Write decrypted output to file
    --input-type: string@$SOPS_STORE_TYPES          # Input serialization format
    --output-type: string@$SOPS_STORE_TYPES         # Output serialization format
    --ignore-mac                                    # Ignore Message Authentication Code mismatch
    --filename-override: string                     # Virtual filename when decrypting from stdin
    --decryption-order: list<string@$SOPS_KEY_TYPES> # Ordered key backends to try during decryption
    ...sops-keyservice-flags
    --help(-h)                                      # Show help
    file?: path                                     # Encrypted file to decrypt (default: stdin)
]

# Encrypt a plaintext file to stdout or an output file
@at-most-one [--in-place --output]
@at-most-one [--unencrypted-suffix --encrypted-suffix --unencrypted-regex --encrypted-regex --unencrypted-comment-regex --encrypted-comment-regex]
export extern "sops encrypt" [
    --in-place(-i)                          # Overwrite input file with ciphertext in place
    --output: path                          # Write encrypted output to file
    ...sops-master-key-flags
    ...sops-crypt-rule-flags
    --input-type: string@$SOPS_STORE_TYPES  # Input serialization format
    --output-type: string@$SOPS_STORE_TYPES # Output serialization format
    --filename-override: string             # Virtual filename (required when reading stdin)
    ...sops-keyservice-flags
    --help(-h)                              # Show help
    file?: path                             # Plaintext file to encrypt (default: stdin)
]

# Rotate the data encryption key and optionally add/remove master keys
@at-most-one [--in-place --output]
export extern "sops rotate" [
    --in-place(-i)                                  # Overwrite target file in place
    --output: path                                  # Write rotated ciphertext to file
    --input-type: string@$SOPS_STORE_TYPES          # Input serialization format
    --output-type: string@$SOPS_STORE_TYPES         # Output serialization format
    --encryption-context: string                    # Comma-separated AWS KMS `key:value` context pairs
    ...sops-rotate-key-flags
    --filename-override: string                     # Virtual filename for creation-rule lookup
    --decryption-order: list<string@$SOPS_KEY_TYPES> # Ordered key backends to try during decryption
    ...sops-keyservice-flags
    --help(-h)                                      # Show help
    file: path                                      # Encrypted SOPS file to rotate
]

# Interactively edit an encrypted SOPS file in `$SOPS_EDITOR` / `$EDITOR`
@at-most-one [--unencrypted-suffix --encrypted-suffix --unencrypted-regex --encrypted-regex]
export extern "sops edit" [
    ...sops-master-key-flags
    --input-type: string@$SOPS_STORE_TYPES          # Input serialization format
    --output-type: string@$SOPS_STORE_TYPES         # Output serialization format
    --unencrypted-suffix: string                    # Override unencrypted key suffix
    --encrypted-suffix: string                      # Encrypt only keys ending with this suffix
    --unencrypted-regex: string                     # Leave keys matching regex unencrypted
    --encrypted-regex: string                       # Encrypt only keys matching regex
    --show-master-keys(-s)                          # Show sops metadata block in editor buffer
    --ignore-mac                                    # Ignore MAC mismatch when opening file
    --decryption-order: list<string@$SOPS_KEY_TYPES> # Ordered key backends to try during decryption
    ...sops-keyservice-flags
    --help(-h)                                      # Show help
    file: path                                      # Encrypted file to edit (or create)
]

# Set a specific key or branch in an encrypted SOPS document
@at-most-one [--value-file --value-stdin]
export extern "sops set" [
    --input-type: string@$SOPS_STORE_TYPES          # Input serialization format
    --output-type: string@$SOPS_STORE_TYPES         # Output serialization format
    --value-file                                    # Treat `value` argument as a file path to read value from
    --value-stdin                                   # Read JSON value from stdin (omit `value` argument)
    --shamir-secret-sharing-threshold: int          # Shamir master-key threshold
    --ignore-mac                                    # Ignore MAC mismatch on decrypt
    --decryption-order: list<string@$SOPS_KEY_TYPES> # Ordered key backends to try during decryption
    --idempotent                                    # Skip rewriting file if target key already equals value
    ...sops-keyservice-flags
    --help(-h)                                      # Show help
    file: path                                      # Encrypted SOPS file to update
    index: string                                   # Python-style tree path (`'["somekey"][0]'`)
    value?: path                                    # JSON-encoded value (or file path with --value-file)
]

# Remove a specific key or branch from an encrypted SOPS document
export extern "sops unset" [
    --input-type: string@$SOPS_STORE_TYPES          # Input serialization format
    --output-type: string@$SOPS_STORE_TYPES         # Output serialization format
    --shamir-secret-sharing-threshold: int          # Shamir master-key threshold
    --ignore-mac                                    # Ignore MAC mismatch on decrypt
    --decryption-order: list<string@$SOPS_KEY_TYPES> # Ordered key backends to try during decryption
    --idempotent                                    # Succeed quietly if target key is already absent
    ...sops-keyservice-flags
    --help(-h)                                      # Show help
    file: path                                      # Encrypted SOPS file to update
    index: string                                   # Python-style tree path (`'["somekey"][0]'`)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
