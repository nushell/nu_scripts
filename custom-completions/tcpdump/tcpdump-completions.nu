# Completions for tcpdump, written in the completion language.
#
# tcpdump 4.99, flags from tcpdump(1) including Apple's additions. Interfaces come from `tcpdump -D`
# with their state; the time stamp and data link types of the interface given with -i come from
# `tcpdump -J`/`-L` (a common set when the capture device cannot be opened). The filter expression
# is typed as pcap-filter(7): `not`, `and`/`or` and parenthesised terms around primitives such as
# `tcp dst port 443` or `src host gateway`, whose host completes from the known hosts, and
# comparisons of packet data such as `'tcp[13]' '&' tcp-syn '!=' 0`. Repeatable flags (`-vv`,
# `-tttt`, `-XX`) bundle.

# The protocols a primitive can name.
const tcpdump_protocols = [
    [value description];
    [ether "Ethernet link layer"]
    [fddi "FDDI link layer"]
    [tr "Token Ring link layer"]
    [wlan "IEEE 802.11 wireless LAN"]
    [ip "IPv4"]
    [ip6 "IPv6"]
    [arp "Address Resolution Protocol"]
    [rarp "Reverse ARP"]
    [decnet "DECnet"]
    [tcp "Transmission Control Protocol"]
    [udp "User Datagram Protocol"]
    [sctp "Stream Control Transmission Protocol"]
    [icmp "Internet Control Message Protocol"]
    [icmp6 "ICMPv6"]
    [igmp "Internet Group Management Protocol"]
    [igrp "Interior Gateway Routing Protocol"]
    [pim "Protocol Independent Multicast"]
    [ah "IPsec Authentication Header"]
    [esp "IPsec Encapsulating Security Payload"]
    [vrrp "Virtual Router Redundancy Protocol"]
    [atalk "AppleTalk"]
    [aarp "AppleTalk ARP"]
    [iso "ISO OSI protocols"]
    [stp "Spanning Tree Protocol"]
    [ipx "Novell IPX"]
    [netbeui "NetBEUI"]
    [lat "DEC LAT"]
    [moprc "DEC MOP Remote Console"]
    [mopdl "DEC MOP Dump/Load"]
    [isis "IS-IS routing protocol"]
    [esis "ES-IS routing protocol"]
    [clnp "Connectionless Network Protocol"]
    [l1 "IS-IS Level 1 packets"]
    [l2 "IS-IS Level 2 packets"]
    [iih "IS-IS Hello packets"]
    [lsp "IS-IS Link State PDUs"]
    [snp "IS-IS Sequence Number PDUs"]
    [csnp "IS-IS Complete Sequence Number PDUs"]
    [psnp "IS-IS Partial Sequence Number PDUs"]
]

# The protocols `-T` can interpret selected packets as.
const tcpdump_packet_types = {
    aodv: "Ad-hoc On-demand Distance Vector protocol"
    carp: "Common Address Redundancy Protocol"
    cdp: "Cisco Discovery Protocol"
    cnfp: "Cisco NetFlow protocol"
    domain: "Domain Name System"
    geneve: "Generic Network Virtualization Encapsulation"
    lmp: "Link Management Protocol"
    pgm: "Pragmatic General Multicast"
    pgm_zmtp1: "ZMTP/1.0 inside PGM/EPGM"
    ptp: "Precision Time Protocol"
    quic: "QUIC transport protocol"
    radius: "RADIUS"
    resp: "REdis Serialization Protocol"
    rpc: "Sun Remote Procedure Call"
    rtcp: "Real-Time Applications control protocol"
    rtp: "Real-Time Applications protocol"
    snmp: "Simple Network Management Protocol"
    someip: "SOME/IP automotive protocol"
    tftp: "Trivial File Transfer Protocol"
    vat: "Visual Audio Tool"
    vxlan: "Virtual eXtensible Local Area Network"
    wb: "distributed White Board"
    zmtp1: "ZeroMQ Message Transport Protocol 1.0"
}

# The time stamp types of most interfaces, when `tcpdump -J` cannot tell.
const tcpdump_time_stamp_types = [
    [value description];
    [host "Host clock timestamp"]
    [host_lowprec "Low-precision host clock timestamp"]
    [host_hiprec "High-precision host clock timestamp"]
    [host_hiprec_unsynced "High-precision host timestamp, unsynced with system clock"]
    [adapter "Capture adapter hardware timestamp, synced with host"]
    [adapter_unsynced "Capture adapter hardware timestamp, unsynced"]
]

# The data link types most interfaces offer, when `tcpdump -L` cannot tell.
const tcpdump_link_types = [
    [value description];
    [EN10MB "Ethernet (10Mb, 100Mb, 1000Mb, and up)"]
    [LINUX_SLL "Linux cooked capture v1"]
    [LINUX_SLL2 "Linux cooked capture v2"]
    [RAW "Raw IP"]
    [NULL "BSD loopback encapsulation"]
    [LOOP "OpenBSD loopback encapsulation"]
    [IEEE802_11 "IEEE 802.11 wireless LAN"]
    [IEEE802_11_RADIO "IEEE 802.11 plus radiotap header"]
    [PKTAP "Apple DLT_PKTAP"]
    [NFLOG "Linux netfilter log (NFLOG)"]
    [PFLOG "OpenBSD pflog"]
]

# Well-known ports and service names, for `port`.
const tcpdump_common_ports = [
    [value description];
    [22 "SSH"]
    [53 "DNS"]
    [67 "DHCP server"]
    [68 "DHCP client"]
    [80 "HTTP"]
    [123 "NTP"]
    [179 "BGP"]
    [443 "HTTPS"]
    [500 "IKE / IPsec"]
    [5432 "PostgreSQL"]
    [6379 "Redis"]
    [8080 "HTTP alternate"]
    [domain "DNS (53)"]
    [http "HTTP (80)"]
    [https "HTTPS (443)"]
    [ntp "NTP (123)"]
    [ssh "SSH (22)"]
]

# `len` and the named TCP flags and ICMP types of packet-data comparisons.
const tcpdump_field_consts = [
    len tcp-fin tcp-syn tcp-rst tcp-push tcp-ack tcp-urg tcp-ece tcp-cwr
    icmp-echoreply icmp-unreach icmp-sourcequench icmp-redirect icmp-echo
    icmp-routeradvert icmp-routersolicit icmp-timxceed icmp-paramprob
    icmp-tstamp icmp-tstampreply icmp-ireq icmp-ireqreply icmp-maskreq icmp-maskreply
]

# The ESP decryption algorithms of `-E`.
const tcpdump_esp_algos = [
    des-cbc 3des-cbc blowfish-cbc rc3-cbc cast128-cbc
    aes-cbc aes128-cbc aes192-cbc aes256-cbc none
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

# The filter's ports, protocols, directions and operators are commands rather than constants: a
# filter whose holes ask commands is read a word at a time, one of constants a character at a time.

# Ports, by number or service name.
def tcpdump-ports []: nothing -> table<value: string, description: string> {
    $tcpdump_common_ports
}

# Protocol qualifiers.
def tcpdump-protocols []: nothing -> table<value: string, description: string> {
    $tcpdump_protocols
}

# Direction qualifiers, with 802.11's addresses.
def tcpdump-dirs []: nothing -> list<string> {
    [src dst ra ta addr1 addr2 addr3 addr4]
}

# The units of a savefile size, in either case.
const TCPDUMP_SIZE_UNITS = {options: {case_sensitive: false}, completions: {
    k: "Kibibytes (1024 bytes)"
    m: "Mebibytes (1024^2 bytes)"
    g: "Gibibytes (1024^3 bytes)"
}}

# A savefile size for `-C`: millions of bytes, or a k, m or g size.
type tcpdump-file-size = [size: int (unit: string@$TCPDUMP_SIZE_UNITS)?]

# An ESP secret for `-E`: `[spi@addr ]algo:secret`.
type tcpdump-esp-spec = [(spi: text "@" addr: text " ")? algo: string@$tcpdump_esp_algos ":" secret: text]

# Packet data at an offset: `proto[offset[:size]]`, as `tcp[13]` or `ip[2:2]`.
type tcpdump-byte-access = [proto: string@$tcpdump_protocols "[" offset: text "]"]

# A direction: `src`, `dst`, `src or dst`, `src and dst`, or an 802.11 address.
type tcpdump-dir = [dir: string@tcpdump-dirs (("or" | "and") dir2: string@[src dst])?]

# What a primitive matches on: a host, a network, a port, a port range or a protocol number.
type tcpdump-id = ["host" host: string@hosts]
                | ["net" net: string ("mask" mask: string)?]
                | ["port" port: string@tcpdump-ports]
                | ["portrange" range: string]
                | ["gateway" host: string@hosts]
                | [("proto" | "protochain") proto: string]

# A primitive: `[proto] [dir] host|net|port|portrange ID`, a protocol, or a length or other test.
type tcpdump-primitive = [(proto: string@tcpdump-protocols)? (...tcpdump-dir)? (...tcpdump-id)]
                       | [proto: string@tcpdump-protocols ("broadcast" | "multicast")?]
                       | [("broadcast" | "multicast" | "inbound" | "outbound")]
                       | [("less" | "greater") len: int]
                       | [("vlan" | "mpls" | "pppoed" | "pppoes" | "geneve" | "vxlan") (id: string)?]
                       | ["llc" (kind: string@[i s u rr rnr rej ui ua disc sabme test xid frmr])?]
                       | [("ifname" | "on") iface: string@tcpdump-interfaces]
                       | ["ifindex" idx: int]
                       | [("rnr" | "rulenum" | "srnr" | "subrulenum") num: int]
                       | ["reason" code: string@[match bad-offset fragment short normalize memory]]
                       | ["action" act: string@[pass block nat rdr binat scrub]]
                       | ["wlan" ("type" string@[mgt ctl data] ("subtype" string)? | "subtype" string | "dir" string@[nods tods fromds dstods])]

# The operators of packet-data arithmetic.
def tcpdump-arith-ops []: nothing -> list<string> {
    ["&" "|" "^" "+" "-" "*" "/" "%" "<<" ">>"]
}

# Packet-data arithmetic, as `tcp[13] & 2`.
type tcpdump-arith = [(...tcpdump-arith-atom) (op: string@tcpdump-arith-ops (...tcpdump-arith-atom))*]

type tcpdump-arith-atom = ["(" tcpdump-arith ")"]
                        | [access: tcpdump-byte-access]
                        | [val: int]
                        | [sym: string@$tcpdump_field_consts]

# A pcap-filter(7) expression: terms joined by `and`/`or`.
type tcpdump-filter = [tcpdump-term (("and" | "or" | "&&" | "||") tcpdump-term)*]

# A negated term, a parenthesised expression, a comparison of packet data, or a primitive.
type tcpdump-term = [("not" | "!") tcpdump-term]
                  | ["(" tcpdump-filter ")"]
                  | [(...tcpdump-arith) ("=" | "==" | "!=" | "<" | ">" | "<=" | ">=") (...tcpdump-arith)]
                  | [...tcpdump-primitive]

# tcpdump capture and print options
type tcpdump-capture-flags = (
    -a                                                 # Try to convert network and broadcast addresses to names
    -A                                                 # Print each packet (minus its link header) in ASCII
    -b                                                 # Print BGP AS numbers in ASDOT notation
    --buffer-size(-B): int                             # Operating-system capture buffer size, in KiB
    -c: int                                            # Exit after receiving this many packets
    --count                                            # Print only the number of packets captured
    -C: tcpdump-file-size                              # Rotate the savefile after this many million bytes
    -d*                                                # Dump the compiled packet-matching code and stop
    -e                                                 # Print the link-level header on each dump line
    -E: tcpdump-esp-spec                               # Decrypt IPsec ESP packets: spi@ipaddr algo:secret
    -f                                                 # Print foreign IPv4 addresses numerically
    -F: path                                           # Read the filter expression from this file
    -G: int                                            # Rotate the savefile every this many seconds
    --ip-oneline(-g)                                   # Don't break the line after the IP header with -v
    --apple-oneline                                    # Print each packet on one line (Apple)
    -H                                                 # Detect 802.11s draft mesh headers
    --interface(-i): string@tcpdump-interfaces         # Interface to capture on
    --monitor-mode(-I)                                 # Put the interface in monitor mode
    --immediate-mode                                   # Capture in immediate mode
    --time-stamp-type(-j): string@tcpdump-time-stamp-types  # Time stamp type of the capture
    (
        --time-stamp-precision: string@[micro nano]    # Time stamp precision of the capture
        | --micro                                      # Same as --time-stamp-precision=micro
        | --nano                                       # Same as --time-stamp-precision=nano
    )?
    --apple-md-print(-k): string                       # Print packet metadata (Apple)
    --dont-verify-checksums(-K)                        # Don't verify IP, TCP, or UDP checksums
    -l                                                 # Make stdout line buffered
    --lengths                                          # Print the captured and the original length of each packet
    -m*: path                                          # Load SMI MIB module definitions from this file
    -M: string                                         # Shared secret for TCP-MD5 signature validation
    -n                                                 # Don't convert addresses to names
    -N                                                 # Don't print domain name qualification of host names
    --number(-#)                                       # Print a packet number at the start of each line
    --no-optimize(-O)                                  # Do not run the packet-matching code optimizer
    --apple-pcapng(-P)                                 # Write the savefile in pcapng format (Apple)
    --no-promiscuous-mode(-p)                          # Don't put the interface into promiscuous mode
    --print                                            # Print parsed packets even while writing with -w
    --print-sampling: int                              # Print only every this many packets
    --direction(-Q): string@[in out inout]             # Direction of packets to capture (Apple: -Q is a metadata filter)
    --apple-md-filter: string                          # Filter on packet metadata (Apple)
    (
        -q                                             # Quick output: less protocol information
        | -v*                                          # Verbose output (-vv, -vvv for more)
    )?
    -r: path                                           # Read packets from this savefile
    --absolute-tcp-sequence-numbers(-S)                # Print absolute TCP sequence numbers
    --snapshot-length(-s): int                         # Capture at most this many bytes of each packet
    --skip: int                                        # Skip this many packets first
    -T: string@$tcpdump_packet_types                   # Interpret selected packets as this protocol
    -t*                                                # Don't print a timestamp (-tt, -ttt … pick other forms)
    -u                                                 # Print undecoded NFS handles
    --packet-buffered(-U)                              # Write each packet as soon as it is saved
    -V: path                                           # Read a list of savefiles from this file
    -w: path                                           # Write the raw packets to this file
    -W: int                                            # Limit the number of rotated files
    -x*                                                # Print each packet's data in hex (-xx with the link header)
    -X*                                                # Print each packet's data in hex and ASCII (-XX with the link header)
    --linktype(-y): string@tcpdump-link-types          # Data link type to use while capturing
    --debug-filter-parser(-Y)                          # Debug the filter expression parser
    -z: string@command                             # Run this program on each rotated savefile
    --relinquish-privileges(-Z): string@users          # Drop privileges to this user
)

# Capture and print the packets that travel over a network.
@example "Read from a given dump file" "tcpdump -r <path_to_dumpfile_pcap>"
@example "Capture packets from a specific network interface" "tcpdump -i eth0"
@example "Capture only a certain number of packets" "tcpdump -c 10"
@example "Capture and write packets to a file for later analysis" "tcpdump -w capture.pcap"
@example "Read packets from a file" "tcpdump -r capture.pcap"
@example "Capture packets from a specific host" "tcpdump host 192.168.1.1"
@example "Capture packets from a specific port" "tcpdump port 80"
@example "Capture packets based on a specific protocol (e.g., TCP)" "tcpdump tcp"
@example "Capture packets and filter for HTTP traffic" "tcpdump 'tcp port 80 and (((ip[2:2] - ((ip[0]&0xf)<<2)) - ((tcp[12]&0xf0)>>2)) != 0)'"
@example "Capture packets from a specific source IP" "tcpdump src 192.168.1.1"
@example "Capture packets to a specific destination IP" "tcpdump dst 192.168.1.2"
@example "Display captured packets with timestamp" "tcpdump -tttt"
@example "Capture packets and display with verbose output" "tcpdump -v"
@example "Capture packets and display with extra verbose output" "tcpdump -vv"
@example "Capture packets and resolve hostnames" "tcpdump -n"
@example "Capture packets and disable resolving hostnames" "tcpdump -nn"
@example "Capture packets and show link-layer headers" "tcpdump -e"
@example "Capture IPv6 packets" "tcpdump ip6"
@example "Capture packets larger than a specific size" "tcpdump greater 1024"
@example "Intercepts all packets from/to 173.194.40.120" "tcpdump host 173.194.40.120"
@example "Intercepts all packets on all interfaces from / to 173.194.40.120 port 80 -nn => Disables name resolution for IP addresses and port numbers" "tcpdump -nn -i any host 173.194.40.120 and port 80"
@example "Make a grep on tcpdump (ASCII) -A  => Show only ASCII in packets. -s snaplen => Capture only snaplen bytes of data from each packet" "tcpdump -i any -A host 173.194.40.120 and port 80 | grep 'User-Agent'"
@example "Intercepts all packets on all interfaces from / to 8.8.8.8 or 173.194.40.127 on port 80" "tcpdump 'host ( 8.8.8.8 or 173.194.40.127 ) and port 80' -i any"
@example "Intercepts all packets SYN and FIN of each TCP session" "tcpdump 'tcp[tcpflags] & (tcp-syn|tcp-fin) != 0'"
@example "Display SYN and FIN packets of each TCP session to a host that is not on our network" "tcpdump 'tcp[tcpflags] & (tcp-syn|tcp-fin) != 0 and not src and dst net local_addr'"
@example "Saving captured data" "tcpdump -w file.cap"
@example "Reading from capture file" "tcpdump -r file.cap"
@example "Show content in hexa Change -x to -xx => show extra header (ethernet)" "tcpdump -x"
@example "Show content in hexa and ASCII Change -X to -XX => show extra header (ethernet)" "tcpdump -X"
export extern tcpdump [
    ...tcpdump-capture-flags
    ...expression: tcpdump-filter  # pcap-filter expression, e.g. `tcp port 443`
]

# Capture and print the packets a filter written as one word selects.
export extern tcpdump [
    ...tcpdump-capture-flags
    filter: string  # pcap-filter expression, e.g. 'tcp port 443'
]

# List the time stamp or data link types of an interface.
export extern tcpdump [
    (
        --list-time-stamp-types(-J)             # List the time stamp types of the interface
        | --list-data-link-types(-L)            # List the data link types of the interface
    )
    --interface(-i): string@tcpdump-interfaces  # Interface to list
]

# Print help, the version or the interfaces.
export extern tcpdump [
    (
        --help(-h)                               # Print version strings and a usage message
        | --version                              # Print the tcpdump and libpcap version strings
        | --list-interfaces(-D)                  # Print the interfaces available for capture
        | --list-remote-interfaces: string       # Print the remote capture interfaces of an rpcap:// URL
        | --fp-type                              # Print the floating-point type of the build
        | --time-t-size                          # Print the size of time_t, in bits
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
