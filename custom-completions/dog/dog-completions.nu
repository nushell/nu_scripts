# Completions for dog (ogham/dog: src/options.rs).

const DOG_RECORD_TYPES = {
    A: "IPv4 address"
    AAAA: "IPv6 address"
    ANY: "All available records"
    AXFR: "Zone transfer"
    CAA: "Certification Authority Authorization"
    CNAME: "Canonical name alias"
    EUI48: "48-bit MAC address"
    EUI64: "64-bit EUI address"
    HINFO: "Host CPU and OS info"
    HTTPS: "HTTPS service binding"
    IXFR: "Incremental zone transfer"
    LOC: "Geographic location"
    MX: "Mail exchange server"
    NAPTR: "Naming Authority Pointer"
    NS: "Authoritative name server"
    OPENPGPKEY: "OpenPGP public key"
    PTR: "Reverse DNS pointer"
    SOA: "Start of authority"
    SRV: "Service locator"
    SSHFP: "SSH host key fingerprint"
    SVCB: "Service binding"
    TLSA: "DANE TLS certificate association"
    TXT: "Text record"
    URI: "URI record"
}

const DOG_CLASSES = {options: {case_sensitive: false}, completions: {
    IN: "Internet class (default)"
    CH: "Chaos class"
    HS: "Hesiod class"
}}

const DOG_EDNS = {
    disable: "Do not send EDNS OPT record"
    off: "Alias for disable"
    hide: "Send EDNS OPT record and hide it from output (default)"
    show: "Send EDNS OPT record and display it in output"
}

const DOG_COLORS = {
    automatic: "Colorize when stdout is a terminal (default)"
    auto: "Alias for automatic"
    always: "Always emit ANSI colors"
    yes: "Alias for always"
    never: "Disable ANSI colors"
    no: "Alias for never"
}

const DOG_TWEAK_FLAGS = {
    aa: "Set Authoritative Answer bit"
    authoritative: "Set Authoritative Answer bit"
    ad: "Set Authentic Data bit"
    authentic: "Set Authentic Data bit"
    cd: "Set Checking Disabled bit"
    checking-disabled: "Set Checking Disabled bit"
}

type dog-qtype = [
    named: string@$DOG_RECORD_TYPES
    | code: int
]

type dog-qclass = [
    named: string@$DOG_CLASSES
    | code: int
]

type dog-txid = [
    "0x" hex: string
    | dec: int
]

type dog-tweak = [
    flag: string@$DOG_TWEAK_FLAGS
    | "bufsize=" size: int
]

type dog-arg = [
    "@" server: string@hosts
    | qtype: string@$DOG_RECORD_TYPES
    | qclass: string@$DOG_CLASSES
    | domain: string@hosts
]

# Command-line DNS client supporting UDP, TCP, DoT, DoH, and JSON output
@example "Look up the IP(s) associated with a hostname (A records)" "dog <example_com>"
@example "Query the MX records type associated with a given domain name" "dog <example_com> MX"
@example "Specify a specific DNS server to query (e.g" "dog <example_com> MX @<1_1_1_1>"
@example "Query over TCP rather than UDP" "dog <example_com> MX @<1_1_1_1> -T"
@example "Query the MX records type associated with a given domain name over TCP using explicit arguments" "dog -q <example_com> -t MX -n <1_1_1_1> -T"
@example "Look up the IP(s) associated with a hostname (A records) using DNS over HTTPS (DoH)" "dog <example_com> -H @<https_cloudflare-dns_com_dns-query>"
export extern dog [
    --query(-q)*: string@hosts        # Host name or domain name to query
    --type(-t)*: dog-qtype            # DNS record type (`A`, `MX`, `SOA`, `TXT`, or numeric code)
    --nameserver(-n)*: string@hosts   # Nameserver IP, hostname, or DoH HTTPS URL
    --class*: dog-qclass              # DNS network class (`IN`, `CH`, `HS`, or numeric code)
    --edns: string@$DOG_EDNS          # EDNS OPT behavior (`disable`, `hide`, `show`)
    --txid: dog-txid                  # Fixed DNS transaction ID (decimal or `0x` hex)
    -Z*: dog-tweak                    # Protocol tweaks (`aa`, `ad`, `cd`, `bufsize=<bytes>`)
    --udp(-U)                         # Send DNS query over UDP
    --tcp(-T)                         # Send DNS query over TCP
    --tls(-S)                         # Send DNS query over DNS-over-TLS (DoT)
    --https(-H)                       # Send DNS query over DNS-over-HTTPS (DoH; requires URL nameserver)
    --color(--colour): string@$DOG_COLORS  # Terminal color mode
    --json(-J)                        # Format DNS response output as JSON
    --seconds                         # Display TTLs as raw seconds instead of human units
    --short(-1)                       # Display only the first answer value
    --time                            # Print elapsed response duration
    --version(-v)                     # Print dog version information
    --help(-?)                        # Print list of command-line options
    ...args: dog-arg                  # Free-order domain names, `@nameserver`, record types, or classes
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
