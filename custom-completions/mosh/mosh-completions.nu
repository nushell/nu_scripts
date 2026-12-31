# Completions for `mosh`, `mosh-server`, and `mosh-client` (the mobile shell).

const mosh_predict = {
    adaptive: "Use local echo on slower links (default)"
    always: "Always use speculative local echo"
    never: "Never use speculative local echo"
    experimental: "Aggressively echo even when possibly wrong"
}

const mosh_families = {
    inet: "Use IPv4 addresses only"
    inet6: "Use IPv6 addresses only"
    auto: "Autodetect family for single-family hosts"
    all: "Try all available network address families"
    prefer-inet: "Try all families, preferring IPv4 first (default)"
    prefer-inet6: "Try all families, preferring IPv6 first"
}

const mosh_bind_server = {
    ssh: "Reply from the IP address of the SSH connection"
    any: "Listen on all server network interfaces"
}

const mosh_remote_ip = {
    local: "Resolve host locally and connect directly"
    remote: "Read SSH_CONNECTION on the remote host over SSH"
    proxy: "Discover remote IP via an SSH ProxyCommand helper"
}

# UDP port or inclusive `PORT:PORT2` port range.
type mosh-port-range = [start: int (":" end: int)?]

# Remote `[user@]host` SSH/Mosh target.
type mosh-target = [(user: string@users "@")? host: string@hosts]

# Mobile shell with roaming and intelligent local echo.
@options-first
@example "Connect to a remote server" "mosh <username>@<remote_host>"
@example "Connect to a remote server with a specific identity (private key)" 'mosh --ssh="ssh -i <path_to_key_file>" <username>@<remote_host>'
@example "Connect to a remote server using a specific port" 'mosh --ssh="ssh -p <2222>" <username>@<remote_host>'
@example "Run a command on a remote server" "mosh <remote_host> -- <command_-with_-flags>"
@example "Select Mosh UDP port (useful when `remote_host` is behind a NAT)" "mosh -p <124> <username>@<remote_host>"
@example "Connect to a remote server when the `mosh-server` binary is outside the standard path" "mosh --server=<path_to_mosh-server> <remote_host>"
export extern mosh [
    --client: path | string             # Local mosh-client binary path or command
    --server: string                    # Remote mosh-server command to run
    --ssh: string@(script sh)           # SSH command line used to bootstrap session
    (
        --predict: string@$mosh_predict # Speculative local echo display mode
        | -a                            # Always use local echo (--predict=always)
        | -n                            # Never use local echo (--predict=never)
    )?
    --[no-]predict-overwrite(-o)        # Prediction overwrites instead of inserting
    (
        -4                              # Use IPv4 only (--family=inet)
        | -6                            # Use IPv6 only (--family=inet6)
        | --family: string@$mosh_families # Network address family policy
    )?
    --port(-p): mosh-port-range         # Server-side UDP port or PORT:PORT2 range
    --bind-server: string@$mosh_bind_server | string # Server bind policy ('ssh', 'any', or IP)
    --[no-]ssh-pty                      # Allocate a pseudo-tty on the SSH bootstrap
    --[no-]init                         # Send terminal initialization string on start
    --local                             # Run mosh-server locally without SSH
    --experimental-remote-ip: string@$mosh_remote_ip # Method used to discover remote IP
    destination: mosh-target            # Remote [user@]host destination
    ...command: string@(remote destination) # Command to execute on the remote host
]

# Display help or version information for mosh.
export extern mosh [
    (
        --help                          # Print usage message and exit
        | --version                     # Print version and license info and exit
    )
]

# Server helper for mosh connections (legacy positional form or --help/--version).
export extern mosh-server [
    (
        --help(-h)                      # Print mosh-server usage and exit
        | --version                     # Print mosh-server version and exit
    )?
    localaddr?: string                  # Legacy bind IP address
    port?: mosh-port-range              # Legacy UDP port or PORT:PORT2 range
]

# Start a new mosh-server session bound to an interface, UDP port, and locale.
export extern "mosh-server new" [
    -s                                  # Bind to the IP from SSH_CONNECTION
    -v*                                 # Verbose mode (keep stdio open; repeatable)
    -i: string                          # Local IP address to bind UDP socket to
    -p: mosh-port-range                 # Server UDP port or PORT:PORT2 range
    -c: int@[0 8 16 88 256] | int       # Number of terminal colors to advertise
    -l*: [name: string@env "=" value: string] # Export locale variable NAME=VALUE
    --                                  # End mosh-server options before command
    ...command: string@command          # Command and arguments to run in session
]

# Client helper for mosh connections (expects MOSH_KEY in environment).
export extern mosh-client [
    -v*                                 # Increase client verbosity
    "-#": string                        # Wrapper display arguments (ignored)
    ip: string                          # Remote server IPv4 or IPv6 address
    port: int                           # Remote server UDP port
]

# Query local terminfo color count or print mosh-client help/version.
export extern mosh-client [
    (
        -c                              # Print terminal color count and exit
        | --help                        # Print mosh-client usage and exit
        | --version                     # Print mosh-client version and exit
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
