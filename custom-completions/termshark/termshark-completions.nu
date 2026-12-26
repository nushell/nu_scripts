# Completions for termshark (gcla/termshark: cmd/termshark/termshark.go & pkg/cli/{all.go,flags.go}).

const TERMSHARK_TIMESTAMPS = {
    a: "Absolute time without date"
    ad: "Absolute time with YYYY-MM-DD date"
    adoy: "Absolute time with YYYY/DOY day-of-year"
    d: "Delta time since previous captured packet"
    dd: "Delta time since previous displayed packet"
    e: "Epoch time in seconds since 1970-01-01"
    r: "Relative time since first packet"
    u: "UTC absolute time without date"
    ud: "UTC absolute time with YYYY-MM-DD date"
    udoy: "UTC absolute time with YYYY/DOY day-of-year"
}

const TERMSHARK_PASSTHRU = {
    auto: "Exec tshark when stdout is not a TTY (default)"
    "true": "Always pass arguments directly to tshark"
    "false": "Always launch the termshark TUI"
    yes: "Always pass arguments directly to tshark"
    no: "Always launch the termshark TUI"
}

const TERMSHARK_DEBUG = {
    "true": "Enable debug logging and pprof listener"
    "false": "Disable debug mode"
    unset: "Use profile setting"
}

@refresh 30sec
def termshark-interfaces []: nothing -> list<string> {
    let sys_ifaces = if ('/sys/class/net' | path exists) {
        %ls /sys/class/net | get name | path basename
    } else {
        []
    }
    $sys_ifaces | append ["-" "any"] | uniq
}

@refresh 30sec
def termshark-profiles []: nothing -> list<string> {
    let cfg = ($env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join ".config"))
    let ts = ($cfg | path join "termshark" "profiles")
    let ws = ($cfg | path join "wireshark" "profiles")
    mut names = ["default"]
    if ($ts | path exists) {
        $names = ($names | append (%ls $ts | where type == dir | get name | path basename))
    }
    if ($ws | path exists) {
        $names = ($names | append (%ls $ws | where type == dir | get name | path basename))
    }
    $names | uniq
}

type termshark-decode-as = [
    layer_type: string "==" selector: string "," protocol: string
]

# Terminal UI for tshark aimed at interactive packet inspection
export extern termshark [
    -i*: string@termshark-interfaces          # Network interface, FIFO, or `-` for stdin capture
    -r: path                                  # Read packet data from pcap/pcapng file (`-` for stdin)
    -w: path                                  # Write raw captured packets to output file
    -d*: termshark-decode-as                  # Dissect layer (`layer_type==selector,protocol`)
    -D                                        # Print list of capture interfaces and exit
    -Y: string                                # Wireshark display filter expression
    -f: string                                # libpcap capture filter expression
    -t: string@$TERMSHARK_TIMESTAMPS          # Packet summary timestamp format
    --tty: path                               # Render the terminal UI on a specific TTY device
    --profile(-C): string@termshark-profiles  # Configuration profile to load
    --pass-thru?: string@$TERMSHARK_PASSTHRU  # Run tshark instead of TUI (`auto`, `true`, `false`)
    --log-tty?: bool                          # Emit diagnostic logs to the terminal
    --debug?: string@$TERMSHARK_DEBUG         # Toggle termshark debugging and pprof server
    --help(-h)                                # Show help message
    --version(-v)*                            # Show termshark version (`-vv` includes tshark version)
    filter_or_file?: path                     # Capture/display filter or pcap file to open
]
