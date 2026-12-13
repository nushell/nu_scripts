# Completions for age-keygen (FiloSottile/age: cmd/age-keygen/keygen.go).

# Convert an age identity file into its corresponding public recipient(s)
@example "Generate a key pair, save it to an unencrypted file, and print the public key to `stdout`" "age-keygen -o <path_to_file>"
@example "Generate a post-quantum key pair, save it to an unencrypted file, and print the public key to `stdout`" "age-keygen -pq -o <path_to_file>"
@example "Convert an identity to a recipient and print the public key to `stdout`" "age-keygen -y <path_to_file>"
export extern age-keygen [
    -y(--y)[=]: bool                # Convert an identity file to a recipients file
    --output(-o --o -output): path  # Write recipient public keys to file (default: stdout)
    --version(-version)             # Print age-keygen version
    --help(-h --h -help)            # Show usage help
    input?: path        # Identity file to extract public recipients from (default: stdin)
]

# Generate a new post-quantum hybrid ML-KEM-768 + X25519 (or classic X25519) age key pair
export extern age-keygen [
    -pq(--pq)[=]: bool              # Generate a post-quantum ML-KEM-768 + X25519 key pair (`-pq=false` for X25519)
    --output(-o --o -output): path  # Write generated identity file to path (default: stdout)
    --version(-version)             # Print age-keygen version
    --help(-h --h -help)            # Show usage help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
