# Completions for doggo (mr-karan/doggo: cmd/doggo/{cli.go,config.go,parse.go,completions.go} & pkg/models/record_type.go).

const DOGGO_RECORD_TYPES = {
    A: "IPv4 host address (RFC 1035)"
    AAAA: "IPv6 host address (RFC 3596)"
    ANY: "All cached/available record types"
    AXFR: "Full zone transfer"
    CAA: "Certification Authority Authorization"
    CDNSKEY: "Child DNSKEY for DS rollover"
    CDS: "Child Delegation Signer"
    CERT: "Certificate / CRL record"
    CNAME: "Canonical name alias"
    CSYNC: "Child-to-Parent synchronization"
    DHCID: "DHCP identifier"
    DLV: "DNSSEC Lookaside Validation"
    DNAME: "Delegation domain subtree alias"
    DNSKEY: "DNSSEC public key"
    DS: "DNSSEC Delegation Signer"
    EUI48: "IEEE 48-bit MAC address"
    EUI64: "IEEE 64-bit extended identifier"
    HINFO: "Host CPU and OS information"
    HIP: "Host Identity Protocol"
    HTTPS: "HTTPS service binding and ALPN hints (RFC 9460)"
    IPSECKEY: "IPsec public key"
    IXFR: "Incremental zone transfer"
    KEY: "Legacy DNSSEC/SIG(0) public key"
    KX: "Key Exchanger"
    LOC: "Geographic location"
    MX: "Mail exchange server"
    NAPTR: "Naming Authority Pointer"
    NS: "Authoritative name server"
    NSEC: "DNSSEC Next Secure record"
    NSEC3: "DNSSEC hashed Next Secure record"
    NSEC3PARAM: "NSEC3 parameters"
    OPENPGPKEY: "OpenPGP public key"
    PTR: "Reverse pointer to canonical name"
    RP: "Responsible Person"
    RRSIG: "DNSSEC resource record signature"
    SMIMEA: "S/MIME certificate association"
    SOA: "Start of a zone of authority"
    SPF: "Legacy Sender Policy Framework"
    SRV: "Service locator (host and port)"
    SSHFP: "SSH public key fingerprint"
    SVCB: "General service binding (RFC 9460)"
    TA: "DNSSEC Trust Authorities"
    TLSA: "DANE TLS certificate association"
    TXT: "Arbitrary descriptive text / SPF / DKIM / DMARC"
    URI: "Uniform Resource Identifier mapping"
    ZONEMD: " cryptographic message digest over DNS zone"
}

const DOGGO_CLASSES = {
    IN: "Internet class (default)"
    CH: "Chaosnet class (e.g. version.bind)"
    HS: "Hesiod class"
}

const DOGGO_STRATEGIES = {
    all: "Query all configured nameservers concurrently (default)"
    random: "Pick one configured nameserver at random"
    first: "Query only the first configured nameserver"
    internal: "Use internal Go/OS resolver logic"
}

const DOGGO_SHELLS = {
    bash: "Bash completion script"
    zsh: "Zsh completion script"
    fish: "Fish completion script"
}

type doggo-qtype = [
    named: string@$DOGGO_RECORD_TYPES
    | "TYPE" code: int
    | num: int
]

type doggo-nameserver = [
    ("@")? (
        ("udp://" | "tcp://" | "tls://" | "https://" | "quic://" | "sdns://") endpoint: text
        | host: string@hosts (":" port: int)?
    )
]

type doggo-arg = [
    "@" (
        ("udp://" | "tcp://" | "tls://" | "https://" | "quic://" | "sdns://") endpoint: text
        | server: string@hosts (":" port: int)?
    )
    | qtype: string@$DOGGO_RECORD_TYPES
    | "TYPE" type_num: int
    | qclass: string@$DOGGO_CLASSES
    | domain: string@hosts
]

# Generate shell completion script for doggo
export extern "doggo completions" [
    shell: string@$DOGGO_SHELLS  # Target shell (`bash`, `zsh`, or `fish`)
]

# Modern human-friendly DNS client supporting DoH, DoT, DoQ, DNSCrypt, and Globalping
@at-most-one [--trace --any]
@at-most-one [--trace --authoritative]
@at-most-one [--trace --gp-from]
@at-most-one [--source --gp-from]
@example "Perform a simple DNS lookup" "doggo <example_com>"
@example "Query MX records using a specific nameserver" "doggo MX <codeberg_org> @<1_1_1_2>"
@example "Use DNS over HTTPS" "doggo <example_com> @<https_dns_quad9_net_dns-query>"
@example "Output in the JSON format" "doggo <example_com> -J | jq '<responses_0_answers_address>'"
@example "Perform a reverse DNS lookup" "doggo -x <8_8_4_4> --short"
export extern doggo [
    --query(-q)*: string@hosts               # Domain name or IP to query
    --type(-t)*: doggo-qtype                 # DNS record type (`A`, `HTTPS`, `65`, `TYPE65`)
    --class(-c)*: string@$DOGGO_CLASSES      # DNS network class (`IN`, `CH`, `HS`)
    --nameserver(-n)*: doggo-nameserver      # Resolver IP/host or `tls://`, `https://`, `quic://`, `sdns://` URI
    --reverse(-x)                            # Reverse PTR lookup for IPv4 or IPv6 address
    --gp-from: string                        # Comma-separated Globalping probe locations (`world`, `EU`, `DE`)
    --gp-limit: int                          # Maximum Globalping probes to query (default: 1)
    --timeout(-T): duration                  # Per-query timeout (`5s`, `500ms`)
    --search                                 # Append search domains from /etc/resolv.conf
    --ndots: int                             # Minimum dots required to treat name as absolute FQDN
    --ipv4(-4)                               # Query over IPv4 transport only
    --ipv6(-6)                               # Query over IPv6 transport only
    --http3                                  # Use HTTP/3 for DNS-over-HTTPS resolvers
    --strategy: string@$DOGGO_STRATEGIES     # Nameserver selection strategy (default: all)
    --tls-hostname: string@hosts             # Expected TLS certificate hostname for DoT IP servers
    --skip-hostname-verification             # Skip TLS certificate hostname verification
    --source(-b): string@hosts               # Bind outgoing queries to local source IP address
    --any                                    # Fan-out query across common DNS record types
    --authoritative(-A)                      # Query authoritative nameservers directly
    --trace                                  # Iteratively trace delegation from IANA root hints
    --json(-J)                               # Format DNS responses as JSON
    --short                                  # Print concise answer values only
    --time                                   # Display query response latency
    --color                                  # Enable ANSI colorized output
    --debug                                  # Enable verbose debug logging
    --aa                                     # Set DNS Authoritative Answer (AA) header bit
    --ad                                     # Set DNS Authenticated Data (AD) header bit
    --cd                                     # Set DNS Checking Disabled (CD) header bit
    --rd                                     # Set DNS Recursion Desired (RD) header bit
    --z                                      # Set reserved DNS Z header bit
    --do                                     # Set EDNS DNSSEC OK (DO) bit
    --nsid                                   # Request EDNS Name Server Identifier (NSID)
    --cookie                                 # Send EDNS DNS Cookie option
    --padding                                # Pad query packet size using EDNS padding
    --ede                                    # Request Extended DNS Error (RFC 8914) codes
    --ecs: string                            # Send EDNS Client Subnet (`192.0.2.0/24` or `2001:db8::/32`)
    --bufsize: int                           # EDNS UDP payload buffer size in bytes (512-65535)
    --config: path                           # Path to TOML configuration file
    --version                                # Print doggo version and build date
    --help(-h)                               # Show command-line usage
    ...args: doggo-arg                       # Free-order query names, `@nameserver`, record types, or classes
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
