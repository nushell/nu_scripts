# Completions for rathole (rapiz1/rathole: src/cli.rs).

const RATHOLE_CURVES = {
    x25519: "Curve25519 Diffie-Hellman keypair for Noise transport (default)"
    x448: "Curve448 Diffie-Hellman keypair for Noise transport"
}

# Reverse proxy for NAT traversal with optional Noise protocol encryption
@at-most-one [--server --client]
export extern rathole [
    --server(-s)                       # Run in server mode
    --client(-c)                       # Run in client mode
    --genkey?: string@$RATHOLE_CURVES  # Generate a Noise keypair (optional curve: x25519 or x448)
    --help(-h)                         # Print help
    --version(-V)                      # Print version details
    config?: path                      # Path to TOML configuration file
]
