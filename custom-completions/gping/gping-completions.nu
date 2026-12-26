# Completions for gping (orf/gping: gping/src/main.rs).

const GPING_RST = {
    pong: "Count TCP RST (connection refused) as a reachable host reply (default)"
    drop: "Count TCP RST as a dropped/failed probe"
}

const GPING_COLORS = {
    black: "Terminal black"
    red: "Terminal red"
    green: "Terminal green"
    yellow: "Terminal yellow"
    blue: "Terminal blue"
    magenta: "Terminal magenta"
    cyan: "Terminal cyan"
    gray: "Terminal light gray"
    dark-gray: "Terminal dark gray"
    light-red: "Bright red"
    light-green: "Bright green"
    light-yellow: "Bright yellow"
    light-blue: "Bright blue"
    light-magenta: "Bright magenta"
    light-cyan: "Bright cyan"
    white: "Terminal white"
}

const GPING_AWS_REGIONS = {
    us-east-1: "AWS US East (N. Virginia)"
    us-east-2: "AWS US East (Ohio)"
    us-west-1: "AWS US West (N. California)"
    us-west-2: "AWS US West (Oregon)"
    ca-central-1: "AWS Canada (Central)"
    eu-west-1: "AWS Europe (Ireland)"
    eu-west-2: "AWS Europe (London)"
    eu-west-3: "AWS Europe (Paris)"
    eu-central-1: "AWS Europe (Frankfurt)"
    eu-north-1: "AWS Europe (Stockholm)"
    ap-northeast-1: "AWS Asia Pacific (Tokyo)"
    ap-northeast-2: "AWS Asia Pacific (Seoul)"
    ap-southeast-1: "AWS Asia Pacific (Singapore)"
    ap-southeast-2: "AWS Asia Pacific (Sydney)"
    ap-south-1: "AWS Asia Pacific (Mumbai)"
    sa-east-1: "AWS South America (Sao Paulo)"
}

@refresh 30sec
def gping-interfaces []: nothing -> list<string> {
    if ('/sys/class/net' | path exists) {
        %ls /sys/class/net | get name | path basename
    } else {
        []
    }
}

type gping-color = [
    named: string@$GPING_COLORS
    | "#" hex: string
]

type gping-target = [
    "aws:" region: string@$GPING_AWS_REGIONS
    | host: string@hosts
]

type gping-common-flags = (
    --watch-interval(-n): float               # Probe interval in seconds (default: 0.2 ping, 0.5 cmd)
    --buffer(-b): int                         # Rolling time window in seconds shown on graph (default: 30)
    (--ipv4(-4) | --ipv6(-6))?                # Resolve targets to IPv4 or IPv6 addresses
    --interface(-i): string@gping-interfaces  # Outgoing network interface for probes
    --simple-graphics(-s)                     # Render graph with dot characters instead of braille
    --vertical-margin: int                    # Top/bottom terminal margin around chart (default: 1)
    --horizontal-margin: int                  # Left/right terminal margin around chart (default: 0)
    (--ymin: int | -0)?                       # Pin Y-axis minimum in ms (`-0` pins minimum to 0)
    --ymax: int                               # Pin Y-axis maximum in ms
    --tcp                                     # Use TCP connect probes instead of ICMP echo
    --tcp-rst: string@$GPING_RST              # How TCP RST replies are scored (requires --tcp)
    --tcp-port: int                           # Destination TCP port for --tcp probes (default: 80)
    --color(-c)*: list<gping-color>           # Comma-separated color names or `#RRGGBB` codes
    --clear                                   # Clear terminal graph on exit
    --help(-h)                                # Print help
    --version(-V)                             # Print version
)

# Graph command execution durations in real time (--cmd mode)
@requires [--tcp-rst] [--tcp]
@requires [--tcp-port] [--tcp]
export extern gping [
    ...gping-common-flags
    --cmd                                     # Measure execution time of shell commands instead of pinging
    ...commands: string@(script sh)           # Shell commands whose execution latency to graph
]

# Ping hosts or cloud endpoints with a real-time latency graph
@requires [--tcp-rst] [--tcp]
@requires [--tcp-port] [--tcp]
export extern gping [
    ...gping-common-flags
    --ping-args: ...string                    # Extra platform-specific arguments forwarded to `ping`
    ...targets: gping-target                  # Hosts, IPs, or `aws:<region>` shorthands to ping
]
