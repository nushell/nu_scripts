# Completions for bandwhich (imsnif/bandwhich: src/cli.rs).

const BANDWHICH_UNITS = {
    bin-bytes: "Binary byte units: KiB, MiB, GiB (powers of 2^10, default)"
    bin-bits: "Binary bit units: Kibit, Mibit, Gibit (powers of 2^10)"
    si-bytes: "Decimal SI byte units: kB, MB, GB (powers of 10^3)"
    si-bits: "Decimal SI bit units: kbit, Mbit, Gbit (powers of 10^3)"
}

@refresh 30sec
def bandwhich-interfaces []: nothing -> list<string> {
    if ('/sys/class/net' | path exists) {
        %ls /sys/class/net | get name | path basename
    } else {
        []
    }
}

# Terminal bandwidth utilization monitor by process, connection, and remote IP
@at-most-one [--verbose --quiet]
@example "Show the remote addresses table only" "bandwhich -a"
@example "Show DNS queries" "bandwhich -s"
@example "Show total (cumulative) usage" "bandwhich -t"
@example "Show the network utilization for a specific network interface" "bandwhich -i <eth0>"
@example "Show DNS queries with a given DNS server" "bandwhich -s -d <dns_server_ip>"
export extern bandwhich [
    --interface(-i): string@bandwhich-interfaces  # Network interface to sniff (e.g. eth0, wlan0)
    --raw(-r)                                     # Machine-parsable stdout mode instead of TUI
    --no-resolve(-n)                              # Do not reverse-resolve IP addresses to hostnames
    --show-dns(-s)                                # Show DNS queries in output
    --dns-server(-d): string@hosts                # Custom IPv4 DNS server address for reverse lookups
    --log-to: path                                # Write debug logs to file
    --processes(-p)                               # Show processes utilization table only
    --connections(-c)                             # Show active connections table only
    --addresses(-a)                               # Show remote addresses table only
    --unit-family(-u): string@$BANDWHICH_UNITS    # Bandwidth measurement unit family
    --total-utilization(-t)                       # Display cumulative bytes transferred instead of rate
    --verbose(-v)*                                # Increase logging verbosity (`-v`, `-vv`, `-vvv`)
    --quiet(-q)*                                  # Decrease logging verbosity (`-q`, `-qq`)
    --help(-h)                                    # Print help
    --version(-V)                                 # Print version
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
