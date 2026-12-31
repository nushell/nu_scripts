# Completions for bore (ekzhang/bore: src/main.rs).

# TCP tunnel tool that exposes local ports to a remote server
@example "Display help" "bore -h"
export extern bore [
    --help(-h)     # Print help
    --version(-V)  # Print version
]

# Start a local proxy tunnel to a remote bore server
@example "Expose a local port to a remote Bore server" "bore local -t <remote_server_address> <local_port>"
@example "Expose a specific local host instead of `localhost`" "bore local -l <host> -t <remote_server_address> <local_port>"
@example "Specify a remote server port explicitly" "bore local -t <remote_server_address> -p <remote_port> <local_port>"
@example "Use a secret for authentication" "bore local -t <remote_server_address> -s <your_secret> <local_port>"
@example "Display help" "bore local -h"
export extern "bore local" [
    --local-host(-l): string@hosts  # Local host to expose (default: localhost)
    --to(-t): string@hosts          # Remote bore server address (or BORE_SERVER)
    --port(-p): int                 # Remote TCP port to request (default: 0, random)
    --secret(-s): string            # Shared authentication secret (or BORE_SECRET)
    --help(-h)                      # Print help
    local_port?: int                # Local TCP port to expose (or BORE_LOCAL_PORT)
]

# Run the remote bore proxy server
export extern "bore server" [
    --min-port: int                 # Minimum accepted TCP port (default: 1024)
    --max-port: int                 # Maximum accepted TCP port (default: 65535)
    --secret(-s): string            # Shared authentication secret (or BORE_SECRET)
    --bind-addr: string@hosts       # IP address for control connections (default: 0.0.0.0)
    --bind-tunnels: string@hosts    # IP address where tunnels listen (default: --bind-addr)
    --help(-h)                      # Print help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
