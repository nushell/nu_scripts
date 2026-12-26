# Completions for reflector, written in the completion language.
#
# reflector retrieves and filters the latest Arch Linux mirror list; countries, sort keys and
# protocols complete with descriptions.

const reflector_sorts = {
    age: "Last synchronization"
    rate: "Download rate"
    country: "Country name, either alphabetically or in the order given by --country"
    score: "MirrorStatus score"
    delay: "MirrorStatus delay"
}

const reflector_protocols = {
    https: "HTTPS mirrors"
    http: "HTTP mirrors"
    rsync: "rsync mirrors"
    ftp: "FTP mirrors"
}

# The countries of the Arch Linux mirrors, by code.
const reflector_countries = {
    AU: "Australia"
    AT: "Austria"
    BD: "Bangladesh"
    BY: "Belarus"
    BE: "Belgium"
    BA: "Bosnia and Herzegovina"
    BR: "Brazil"
    BG: "Bulgaria"
    KH: "Cambodia"
    CA: "Canada"
    CL: "Chile"
    CN: "China"
    CO: "Colombia"
    HR: "Croatia"
    CZ: "Czechia"
    DK: "Denmark"
    EC: "Ecuador"
    EE: "Estonia"
    FI: "Finland"
    FR: "France"
    GE: "Georgia"
    DE: "Germany"
    GR: "Greece"
    HK: "Hong Kong"
    HU: "Hungary"
    IS: "Iceland"
    IN: "India"
    ID: "Indonesia"
    IR: "Iran"
    IE: "Ireland"
    IL: "Israel"
    IT: "Italy"
    JP: "Japan"
    KZ: "Kazakhstan"
    KE: "Kenya"
    LV: "Latvia"
    LT: "Lithuania"
    LU: "Luxembourg"
    MU: "Mauritius"
    MX: "Mexico"
    MD: "Moldova"
    MA: "Morocco"
    NP: "Nepal"
    NL: "Netherlands"
    NC: "New Caledonia"
    NZ: "New Zealand"
    MK: "North Macedonia"
    NO: "Norway"
    PY: "Paraguay"
    PL: "Poland"
    PT: "Portugal"
    RE: "Reunion"
    RO: "Romania"
    RU: "Russia"
    RS: "Serbia"
    SG: "Singapore"
    SK: "Slovakia"
    SI: "Slovenia"
    ZA: "South Africa"
    KR: "South Korea"
    ES: "Spain"
    SE: "Sweden"
    CH: "Switzerland"
    TW: "Taiwan"
    TH: "Thailand"
    TR: "Turkey"
    UA: "Ukraine"
    AE: "United Arab Emirates"
    GB: "United Kingdom"
    US: "United States"
    UZ: "Uzbekistan"
    VN: "Vietnam"
}

# Retrieve and filter the latest Arch Linux mirror list.
@example "Only get German HTTPS mirrors" "reflector -c Germany -p https"
@example "Only get the 10 recently synced mirrors" "reflector -l 10"
@example "Display help" "reflector -h"
export extern reflector [
    --connection-timeout: int                           # Seconds before a connection times out [default: 5]
    --download-timeout: int                             # Seconds before a download times out [default: 5]
    --cache-timeout: int                                # Mirror status cache timeout in seconds [default: 300]
    --url: string                                       # URL of the mirror status JSON
    --save: path                                        # Save the mirrorlist to this path
    --sort: string@$reflector_sorts                     # Sort the mirrorlist
    --threads: int                                      # Threads used to rate mirrors
    --verbose                                           # Print extra information to stderr
    --info                                              # Print mirror information instead of a list
    --exclude(-x)*: string                              # Exclude servers whose URL matches this regex (repeatable)
    --include(-i)*: string                              # Include only servers whose URL matches this regex (repeatable)
    --age(-a): number                                   # Only mirrors synced in the last N hours
    --delay: number                                     # Only mirrors with a sync delay of N hours or less
    --country(-c)*: list<string@$reflector_countries>   # Restrict to these countries (names or codes, comma-separated or repeated)
    --fastest(-f): int                                  # Return the N fastest mirrors
    --latest(-l): int                                   # Return the N most recently synced mirrors
    --score: int                                        # Return the N highest-scoring mirrors
    --number(-n): int                                   # Return at most N mirrors
    --protocol(-p)*: list<string@$reflector_protocols>  # Allowed protocols (comma-separated or repeated)
    --completion-percent: number                        # Minimum completion percent [default: 100]
    --isos                                              # Only mirrors that host ISOs
    --ipv4                                              # Only mirrors that support IPv4
    --ipv6                                              # Only mirrors that support IPv6
]

# Show help, or the distribution of servers by country.
export extern reflector [
    (
        --help(-h)          # Show help and exit
        | --list-countries  # Show the distribution of servers by country
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
