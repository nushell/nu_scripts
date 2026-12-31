# Completions for oxker (mrjackwills/oxker: src/config/parse_args.rs).

# Scan system zoneinfo hierarchy for IANA timezone names without running external programs
@refresh 5min
def oxker-timezones []: nothing -> list<string> {
    let zroot = "/usr/share/zoneinfo"
    mut zones = ["UTC" "Etc/UTC" "America/Los_Angeles" "America/New_York" "America/Chicago" "Europe/London" "Europe/Berlin" "Asia/Tokyo"]
    if ($zroot | path exists) {
        let prefixes = ["Africa" "America" "Antarctica" "Arctic" "Asia" "Atlantic" "Australia" "Europe" "Indian" "Pacific" "Etc"]
        for p in $prefixes {
            let dir = ($zroot | path join $p)
            if ($dir | path exists) {
                let items = try {
                    glob $"($dir)/**/*"
                    | where ($it | path type) == "file"
                    | each {|f| $f | str replace $"($zroot)/" "" }
                } catch { [] }
                $zones = ($zones | append $items)
            }
        }
    }
    $zones | uniq | sort
}

@refresh 15sec
def oxker-sockets []: nothing -> list<string> {
    mut socks = ["/var/run/docker.sock"]
    let xdg = ($env.XDG_RUNTIME_DIR? | default "")
    if ($xdg | is-not-empty) {
        let rootless = ($xdg | path join "docker.sock")
        let podman = ($xdg | path join "podman" "podman.sock")
        if ($rootless | path exists) { $socks = ($socks | append $rootless) }
        if ($podman | path exists) { $socks = ($socks | append $podman) }
    }
    let colima = ($nu.home-dir | path join ".colima" "default" "docker.sock")
    if ($colima | path exists) { $socks = ($socks | append $colima) }
    $socks | uniq
}

type oxker-host = [
    "unix://" sock: path
    | "tcp://" host: string ":" port: int
    | "http://" host: string ":" port: int
    | sock: string@oxker-sockets
]

# Simple TUI to view and control Docker containers
@at-most-one [-c -r]
export extern oxker [
    -d: int                               # Docker stats/container poll interval in ms (min 1000, default: 1000)
    -t                                    # Omit timestamps from Docker container logs
    -c                                    # Colorize container log output (conflicts with -r)
    -r                                    # Show raw logs with ANSI escape sequences intact (conflicts with -c)
    -s                                    # Show oxker's own container when running inside Docker
    -g                                    # Disable TUI rendering and print debug polling logs
    --host: oxker-host                    # Docker socket path or daemon endpoint (default: /var/run/docker.sock)
    --no-stderr                           # Exclude stderr stream from displayed container logs
    --timezone: string@oxker-timezones    # Display log timestamps in IANA timezone (default: UTC)
    --save-dir: directory                 # Directory for exported container log files (default: $HOME)
    --config-file: path                   # Config file path (TOML, JSONC, or JSON)
    --use-cli                             # Use `docker` CLI subprocess when execing into containers
    --help(-h)                            # Print help information
    --version(-V)                         # Print version information
]
