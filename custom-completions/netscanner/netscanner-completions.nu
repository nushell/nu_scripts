# Completions for netscanner (Chleba/netscanner: src/cli.rs).

@refresh 30sec
def netscanner-interfaces []: nothing -> list<string> {
    if ('/sys/class/net' | path exists) {
        %ls /sys/class/net | get name | path basename
    } else {
        []
    }
}

type netscanner-scan-target = [
    host: string@hosts ("/" prefix: int)? ("%" zone: string@netscanner-interfaces)?
]

type netscanner-host-target = [
    host: string@hosts ("%" zone: string@netscanner-interfaces)?
]

type netscanner-port-range = [
    start: int ("-" end: int)?
]

# Terminal network scanner, packet sniffer, and WiFi diagnostic TUI
export extern netscanner [
    --tick-rate(-t): float   # TUI tick rate in ticks per second (default: 1.0)
    --frame-rate(-f): float  # TUI redraw rate in frames per second (default: 10.0)
    --help(-h)               # Print help
    --version(-V)            # Print version
]

# Discover live hosts via ICMP sweep, ARP, reverse DNS, and OUI vendor lookup
export extern "netscanner scan" [
    --interface(-i): string@netscanner-interfaces  # Network interface to scan on
    --timeout(-T): int                             # Per-ping timeout in seconds (default: 2)
    --json                                         # Output scan results as stable JSON
    --help(-h)                                     # Print help
    target: netscanner-scan-target                 # CIDR block or IP (`192.168.1.0/24`, `fe80::1%eno1`)
]

# Scan nearby WiFi networks using the system WiFi stack
export extern "netscanner wifi" [
    --json      # Output WiFi scan table as stable JSON
    --help(-h)  # Print help
]

# TCP connect-scan a host across common or specified port ranges
export extern "netscanner ports" [
    --ports(-p): list<netscanner-port-range>  # Comma-separated ports/ranges (`22,80,8000-8100`)
    --timeout: int                            # Per-port connect timeout in seconds (default: 2)
    --json                                    # Output open ports as stable JSON
    --help(-h)                                # Print help
    target: netscanner-host-target            # Target IP address or hostname (`fe80::1%eno1` for link-local)
]

# List local network interfaces and assigned IP addresses
export extern "netscanner interfaces" [
    --json      # Output interface list as stable JSON
    --help(-h)  # Print help
]
