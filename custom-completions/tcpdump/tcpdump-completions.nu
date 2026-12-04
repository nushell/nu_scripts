# Completions for tcpdump, written in the completion language.
#
# tcpdump 4.99, flags from tcpdump(1) including Apple's additions. Interfaces come from `tcpdump -D`
# with their state; the time stamp and data link types of the interface given with -i come from
# `tcpdump -J`/`-L` (a common set when the capture device cannot be opened). The filter expression
# is typed as pcap-filter(7): `not`, `and`/`or` and parenthesised terms around primitives such as
# `tcp dst port 443` or `src host gateway`, whose host completes from the known hosts. Repeatable
# flags (`-vv`, `-tttt`, `-XX`) bundle.

# The primitive protocols a filter can name.
const tcpdump_protocols = [
    [value description];
    [ether "Ethernet (link layer)"]
    [fddi "FDDI (link layer)"]
    [wlan "802.11 (link layer)"]
    [ip "IPv4"]
    [ip6 "IPv6"]
    [arp "ARP"]
    [rarp "Reverse ARP"]
    [tcp "TCP"]
    [udp "UDP"]
    [sctp "SCTP"]
    [icmp "ICMP"]
    [icmp6 "ICMPv6"]
    [igmp "IGMP"]
    [vrrp "VRRP"]
    [decnet "DECnet"]
]

# The protocols `-T` can interpret selected packets as.
const tcpdump_packet_types = [
    [value description];
    [aodv "Ad-hoc On-demand Distance Vector protocol"]
    [carp "Common Address Redundancy Protocol"]
    [cdp "Cisco Discovery Protocol"]
    [cnfp "Cisco NetFlow protocol"]
    [domain "Domain Name System"]
    [lmp "Link Management Protocol"]
    [pgm "Pragmatic General Multicast"]
    [pgm_zmtp1 "ZMTP/1.0 inside PGM/EPGM"]
    [ptp "Precision Time Protocol"]
    [quic "QUIC"]
    [radius "RADIUS"]
    [resp "REdis Serialization Protocol"]
    [rpc "Remote Procedure Call"]
    [rtcp "Real-Time Applications control protocol"]
    [rtp "Real-Time Applications protocol"]
    [snmp "Simple Network Management Protocol"]
    [someip "SOME/IP"]
    [tftp "Trivial File Transfer Protocol"]
    [vat "Visual Audio Tool"]
    [vxlan "Virtual eXtensible Local Area Network"]
    [wb "distributed White Board"]
    [zmtp1 "ZeroMQ Message Transport Protocol 1.0"]
]

# The time stamp types of most interfaces, when `tcpdump -J` cannot tell.
const tcpdump_time_stamp_types = [
    [value description];
    [host "Time stamp provided by the host on which tcpdump is running"]
    [host_lowprec "Low-precision host time stamp"]
    [host_hiprec "High-precision host time stamp"]
    [host_hiprec_unsynced "High-precision host time stamp, not synced with the system clock"]
    [adapter "High-precision time stamp from the capture device, synced with the host"]
    [adapter_unsynced "High-precision time stamp from the capture device, not synced"]
]

# The data link types most interfaces offer, when `tcpdump -L` cannot tell.
const tcpdump_link_types = [
    [value description];
    [EN10MB "Ethernet"]
    [RAW "Raw IP"]
    [NULL "BSD loopback"]
    [IEEE802_11 "802.11"]
    [IEEE802_11_RADIO "802.11 plus radiotap header"]
    [PKTAP "Apple DLT_PKTAP"]
    [LINUX_SLL "Linux cooked v1"]
    [LINUX_SLL2 "Linux cooked v2"]
]

# A tcpdump query; its output lines, or nothing on any failure (including no capture permission).
def tcpdump-lines [args: list<string>]: nothing -> list<string> {
    try {
        let out = ^tcpdump ...$args | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout | lines
    } catch { [] }
}

# The interfaces tcpdump can capture on, described by their flags (`tcpdump -D`).
@refresh 30sec
def tcpdump-interfaces []: nothing -> table<value: string, description: string> {
    tcpdump-lines [-D]
    | parse --regex '^\d+\.(?<value>\S+)\s*(?:\[(?<description>.*)\])?'
    | default 'interface' description
}

# The time stamp types of the interface given with -i (`tcpdump -J`).
@refresh 30sec
def tcpdump-time-stamp-types [--interface: string]: nothing -> table<value: string, description: string> {
    let args = if $interface != null { [-J -i $interface] } else { [-J] }
    let found = tcpdump-lines $args | parse --regex '^\s+(?<value>\S+)\s+\((?<description>.*)\)'
    if ($found | is-empty) { $tcpdump_time_stamp_types } else { $found }
}

# The data link types of the interface given with -i (`tcpdump -L`).
@refresh 30sec
def tcpdump-link-types [--interface: string]: nothing -> table<value: string, description: string> {
    let args = if $interface != null { [-L -i $interface] } else { [-L] }
    let found = tcpdump-lines $args | parse --regex '^\s+(?<value>\S+)\s+\((?<description>.*)\)'
    if ($found | is-empty) { $tcpdump_link_types } else { $found }
}

# A pcap-filter(7) expression: terms joined by `and`/`or`.
type tcpdump-filter = [tcpdump-term (("and" | "or" | "&&" | "||") tcpdump-term)*]

# A negated term, a parenthesised expression, or a primitive.
type tcpdump-term = [("not" | "!") tcpdump-term] | ["(" tcpdump-filter ")"] | tcpdump-primitive

# A primitive: `[proto] [src|dst] host|net|port|portrange ID`, a protocol, or a length test.
type tcpdump-primitive = [(tcpdump-protocol)? ("src" | "dst")? tcpdump-id]
                       | [tcpdump-protocol ("broadcast" | "multicast")?]
                       | [("broadcast" | "multicast")]
                       | [("less" | "greater") int]
                       | [("vlan" | "mpls") (int)?]

# What a primitive matches on: a host, a network, a port or a port range.
type tcpdump-id = ["host" host: string@hosts]
                | ["net" string@none ("mask" string@none)?]
                | ["port" int]
                | ["portrange" string@none]
                | ["gateway" string@hosts]

# A protocol qualifier.
type tcpdump-protocol = string@$tcpdump_protocols

# Capture and print the packets that travel over a network.
export extern tcpdump [
    -A                                                 # Print each packet (minus its link header) in ASCII
    -b                                                 # Print BGP AS numbers in ASDOT notation
    --buffer-size(-B): int                             # Operating-system capture buffer size, in KiB
    -c: int                                            # Exit after receiving this many packets
    --count                                            # Print only the number of packets captured
    -C: int                                            # Rotate the savefile after this many million bytes
    -d*                                                # Dump the compiled packet-matching code and stop
    -e                                                 # Print the link-level header on each dump line
    -E: string@none                                    # Decrypt IPsec ESP packets: spi@ipaddr algo:secret
    -f                                                 # Print foreign IPv4 addresses numerically
    -F: path                                           # Read the filter expression from this file
    -G: int                                            # Rotate the savefile every this many seconds
    --apple-oneline(-g)                                # Print each packet on one line (Apple)
    -H                                                 # Detect 802.11s draft mesh headers
    --interface(-i): string@tcpdump-interfaces         # Interface to capture on
    --monitor-mode(-I)                                 # Put the interface in monitor mode
    --immediate-mode                                   # Capture in immediate mode
    --time-stamp-type(-j): string@tcpdump-time-stamp-types  # Time stamp type of the capture
    (
        | --time-stamp-precision: string@[micro nano]  # Time stamp precision of the capture
        | --micro                                      # Same as --time-stamp-precision=micro
        | --nano                                       # Same as --time-stamp-precision=nano
    )?
    --apple-md-print(-k): string@none                  # Print packet metadata (Apple)
    --dont-verify-checksums(-K)                        # Don't verify IP, TCP, or UDP checksums
    -l                                                 # Make stdout line buffered
    -m*: path                                          # Load SMI MIB module definitions from this file
    -M: string@none                                    # Shared secret for TCP-MD5 signature validation
    -n                                                 # Don't convert addresses to names
    -N                                                 # Don't print domain name qualification of host names
    --number(-#)                                       # Print a packet number at the start of each line
    --no-optimize(-O)                                  # Do not run the packet-matching code optimizer
    --apple-pcapng(-P)                                 # Write the savefile in pcapng format (Apple)
    --no-promiscuous-mode(-p)                          # Don't put the interface into promiscuous mode
    --print                                            # Print parsed packets even while writing with -w
    --direction: string@[in out inout]                 # Direction of packets to capture
    -Q: string@none                                    # Direction (in/out/inout) or Apple metadata filter
    --apple-md-filter: string@none                     # Filter on packet metadata (Apple)
    (
        | -q                                           # Quick output: less protocol information
        | -v*                                          # Verbose output (-vv, -vvv for more)
    )?
    -r: path                                           # Read packets from this savefile
    --absolute-tcp-sequence-numbers(-S)                # Print absolute TCP sequence numbers
    --snapshot-length(-s): int                         # Capture at most this many bytes of each packet
    -T: string@$tcpdump_packet_types                   # Interpret selected packets as this protocol
    -t*                                                # Don't print a timestamp (-tt, -ttt … pick other forms)
    -u                                                 # Print undecoded NFS handles
    --packet-buffered(-U)                              # Write each packet as soon as it is saved
    -V: path                                           # Read a list of savefiles from this file
    -w: path                                           # Write the raw packets to this file
    -W: int                                            # Limit the number of rotated files
    (
        | -x*                                          # Print each packet's data in hex (-xx with the link header)
        | -X*                                          # Print each packet's data in hex and ASCII (-XX with the link header)
        | -A                                           # Print each packet in ASCII
    )?
    --linktype(-y): string@tcpdump-link-types          # Data link type to use while capturing
    -z: string@command                                 # Run this command on each rotated savefile
    --relinquish-privileges(-Z): string@users          # Drop privileges to this user
    ...expression: tcpdump-filter                      # pcap-filter expression, e.g. `tcp port 443`
]

# List the time stamp or data link types of an interface.
export extern tcpdump [
    (
        | --list-time-stamp-types(-J)           # List the time stamp types of the interface
        | --list-data-link-types(-L)            # List the data link types of the interface
    )
    --interface(-i): string@tcpdump-interfaces  # Interface to list
]

# Print help, the version or the interfaces.
export extern tcpdump [
    (
        | --help(-h)             # Print version strings and a usage message
        | --version              # Print the tcpdump and libpcap version strings
        | --list-interfaces(-D)  # Print the interfaces available for capture
    )
]
