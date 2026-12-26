# Completions for trip / Trippy (fujiapple852/trippy: crates/trippy-tui/src/{config.rs,config/cmd.rs}).

const TRIP_MODES = {
    tui: "Interactive real-time terminal UI (default)"
    stream: "Continuous stream of hop probe events"
    pretty: "Formatted Unicode table report for N cycles"
    markdown: "Markdown table report for N cycles"
    csv: "Comma-separated report for N cycles"
    json: "Structured JSON report for N cycles"
    dot: "Graphviz DOT flow graph for N cycles"
    flows: "All distinct network path flows for N cycles"
    silent: "Run N cycles without tracing output"
}

const TRIP_PROTOCOLS = {
    icmp: "Internet Control Message Protocol (default)"
    udp: "User Datagram Protocol"
    tcp: "Transmission Control Protocol"
}

const TRIP_ADDR_FAMILIES = {
    system: "Defer to OS resolver or IPv4-then-IPv6 (default)"
    ipv4: "IPv4 only"
    ipv6: "IPv6 only"
    ipv4-then-ipv6: "Prefer IPv4 with fallback to IPv6"
    ipv6-then-ipv4: "Prefer IPv6 with fallback to IPv4"
}

const TRIP_MULTIPATH = {
    classic: "Encode sequence in source/dest port (default)"
    paris: "Encode sequence in UDP checksum (Paris traceroute)"
    dublin: "Encode sequence in IP identifier (Dublin traceroute)"
}

const TRIP_DNS_METHODS = {
    system: "System libc/OS DNS resolver (default)"
    resolv: "Direct resolver configured from /etc/resolv.conf"
    google: "Google Public DNS (8.8.8.8)"
    cloudflare: "Cloudflare Public DNS (1.1.1.1)"
}

const TRIP_ADDR_MODES = {
    host: "Show reverse-DNS hostname only (default)"
    ip: "Show IP address only"
    both: "Show both hostname and IP address"
}

const TRIP_AS_MODES = {
    asn: "Display Autonomous System Number (default)"
    prefix: "Display BGP prefix"
    country-code: "Display two-letter country code"
    registry: "Display Regional Internet Registry name"
    allocated: "Display allocation date"
    name: "Display Autonomous System organization name"
}

const TRIP_ICMP_EXT_MODES = {
    off: "Hide ICMP extension data (default)"
    mpls: "Display MPLS labels only"
    full: "Display full fields for known ICMP extensions"
    all: "Display full fields and raw objects for all extensions"
}

const TRIP_GEOIP_MODES = {
    off: "Hide GeoIP column"
    short: "City, subdivision code, and country code (default)"
    long: "Full city, subdivision, country, and continent names"
    location: "Latitude and longitude coordinates"
}

const TRIP_LOG_FORMATS = {
    compact: "Compact single-line log records"
    pretty: "Multi-line formatted log records (default)"
    json: "Structured JSON log lines"
    chrome: "Chrome trace viewer JSON format"
}

const TRIP_SPAN_EVENTS = {
    off: "Do not emit tracing span lifecycle events (default)"
    active: "Emit span enter and exit events"
    full: "Emit new, enter, exit, and close span events"
}

const TRIP_SHELLS = {
    bash: "Bash completion script"
    elvish: "Elvish completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

@refresh 30sec
def trip-interfaces []: nothing -> list<string> {
    if ('/sys/class/net' | path exists) {
        %ls /sys/class/net | get name | path basename
    } else {
        []
    }
}

type trip-kv = [
    key: string "=" value: string
]

# Network diagnostic traceroute and continuous TUI analyzer
@at-most-one [--protocol --udp --tcp --icmp]
@at-most-one [--addr-family --ipv4 --ipv6]
@at-most-one [--source-address --interface]
@example "Trace without requiring elevated privileges (supported platforms only)" "trip <example_com> --unprivileged"
export extern trip [
    --config-file(-c): path                                  # Custom TOML configuration file
    --mode(-m): string@$TRIP_MODES                           # Tracing output mode (default: tui)
    --unprivileged(-u)                                       # Trace without elevated privileges where supported
    --protocol(-p): string@$TRIP_PROTOCOLS                   # Probing protocol (default: icmp)
    --udp                                                    # Trace using UDP probes
    --tcp                                                    # Trace using TCP SYN probes
    --icmp                                                   # Trace using ICMP Echo probes
    --addr-family(-F): string@$TRIP_ADDR_FAMILIES            # IP address family selection policy
    --ipv4(-4)                                               # Use IPv4 only
    --ipv6(-6)                                               # Use IPv6 only
    --target-port(-P): int                                   # Target TCP/UDP port (default: 80)
    --source-port(-S): int                                   # Fixed source TCP/UDP port
    --source-address(-A): string@hosts                       # Local source IP address to bind
    --interface(-I): string@trip-interfaces                  # Outgoing network interface to bind
    --min-round-duration(-i): duration                       # Minimum time between probe rounds (default: 1s)
    --max-round-duration(-T): duration                       # Maximum time per probe round (default: 1s)
    --grace-duration(-g): duration                           # Wait duration after target responds (default: 100ms)
    --initial-sequence: int                                  # Initial probe sequence number (default: 33434)
    --multipath-strategy(-R): string@$TRIP_MULTIPATH         # ECMP multipath probing strategy
    --max-inflight(-U): int                                  # Maximum concurrent in-flight probes (default: 24)
    --first-ttl(-f): int                                     # Starting IP TTL value (default: 1)
    --max-ttl(-t): int                                       # Maximum IP TTL hops (default: 64)
    --packet-size: int                                       # Total IP packet size in bytes (default: 84)
    --payload-pattern: int                                   # Byte value repeated in probe payload (default: 0)
    --tos(-Q): int                                           # IPv4 Type-of-Service (DSCP/ECN) byte (default: 0)
    --icmp-extensions(-e)                                    # Parse RFC 4884 ICMP extensions (e.g. MPLS)
    --read-timeout: duration                                 # Socket poll read timeout (default: 10ms)
    --dns-resolve-method(-r): string@$TRIP_DNS_METHODS       # Reverse DNS lookup resolver
    --dns-resolve-all(-y)                                    # Trace every IP returned for each target hostname
    --dns-timeout: duration                                  # Reverse DNS lookup timeout (default: 5s)
    --dns-ttl: duration                                      # Reverse DNS cache entry TTL (default: 300s)
    --dns-lookup-as-info(-z)                                 # Query ASN metadata via DNS during lookups
    --max-samples(-s): int                                   # Maximum RTT samples retained per hop (default: 256)
    --max-flows: int                                         # Maximum distinct ECMP flows recorded (default: 64)
    --tui-address-mode(-a): string@$TRIP_ADDR_MODES          # How hop addresses are displayed
    --tui-as-mode: string@$TRIP_AS_MODES                     # How Autonomous System info is displayed
    --tui-custom-columns: string                             # Ordered TUI column letters (default: holsravbwdt)
    --tui-icmp-extension-mode: string@$TRIP_ICMP_EXT_MODES   # How ICMP extensions render in TUI
    --tui-geoip-mode: string@$TRIP_GEOIP_MODES               # How GeoIP locations render in TUI
    --tui-max-addrs(-M): int                                 # Max addresses shown per hop row
    --tui-preserve-screen                                    # Keep alternate TUI screen visible upon exit
    --tui-refresh-rate: duration                             # TUI redraw interval (default: 100ms)
    --tui-privacy-max-ttl: int                               # Mask source IP and hops up to this TTL
    --tui-locale: string                                     # TUI display language locale code
    --tui-timezone: string                                   # IANA timezone identifier for TUI timestamps
    --tui-theme-colors*: list<trip-kv>                       # Theme overrides (`item=color,item=color`)
    --print-tui-theme-items                                  # List all customizable TUI theme items and exit
    --tui-key-bindings*: list<trip-kv>                       # Key binding overrides (`command=key,command=key`)
    --print-tui-binding-commands                             # List all bindable TUI commands and exit
    --report-cycles(-C): int                                 # Probe cycles to run in batch report modes (default: 10)
    --geoip-mmdb-file(-G): path                              # MaxMind or IPinfo GeoIP `.mmdb` database
    --generate: string@$TRIP_SHELLS                          # Generate shell completion script and exit
    --generate-man                                           # Generate ROFF manual page and exit
    --print-config-template                                  # Print default TOML configuration template and exit
    --print-locales                                          # List supported TUI locales and exit
    --log-format: string@$TRIP_LOG_FORMATS                   # Diagnostic debug log output format
    --log-filter: string                                     # Tracing filter directive (default: trippy=debug)
    --log-span-events: string@$TRIP_SPAN_EVENTS              # Span lifecycle logging level
    --verbose(-v)                                            # Enable verbose diagnostic logging
    --help(-h)                                               # Print help
    --version(-V)                                            # Print version
    ...targets: string@hosts                                 # Target hostnames or IP addresses to trace
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
