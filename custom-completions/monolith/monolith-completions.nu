# Completions for monolith (Y2Z/monolith: src/main.rs).

const MONOLITH_FORMATS = {options: {case_sensitive: false}, completions: {
    html: "Single self-contained HTML document (default)"
    mhtml: "MIME encapsulation of aggregate HTML documents"
    warc: "Web ARChive format"
    warcgz: "Record-by-record gzip-compressed WARC"
}}

const MONOLITH_ENCODINGS = {
    UTF-8: "Unicode UTF-8"
    UTF-16LE: "Unicode UTF-16 little-endian"
    UTF-16BE: "Unicode UTF-16 big-endian"
    ISO-8859-1: "Latin-1 Western European"
    windows-1252: "Windows-1252 Western European"
    Shift_JIS: "Japanese Shift_JIS"
    EUC-JP: "Japanese EUC-JP"
    GBK: "Simplified Chinese GBK"
    Big5: "Traditional Chinese Big5"
}

# Bundle any web page and its assets into a single HTML, MHTML, or WARC file
@requires [--whitelist] [--domain]
@at-most-one [--archive --browser]
@example "Save a webpage as a single HTML file" "monolith <url>"
@example "Save a webpage as a single HTML file, excluding audio" "monolith <url> -a"
@example "Save a webpage as a single HTML file, excluding CSS" "monolith <url> -c"
@example "Save a webpage as a single HTML file, excluding images" "monolith <url> -i"
@example "Save a webpage as a single HTML file, excluding videos" "monolith <url> -v"
@example "Save a webpage as a single HTML file, excluding JavaScript" "monolith <url> -j"
@example "Save a webpage as a single HTML file, accepting invalid TLS certificates" "monolith <url> -k"
@example "Save a webpage as a single HTML file, specifying a specific output file" "monolith <url> -o <path_to_file_html>"
export extern monolith [
    --archive(-a)*: path                      # Read offline from WARC/HAR/MHTML/WebArchive file
    --base-url(-b): string                    # Custom base URL for relative links
    --browser(-B)                             # Pre-render page in headless browser using a clean profile
    --cookie-file(-C): path                   # Netscape/JSON cookie file to send
    --domain(-d)*: string@hosts               # Blacklist domain (or whitelist when used with -W)
    --ignore-errors(-e)                       # Continue bundling on network or asset errors
    --encoding(-E): string@$MONOLITH_ENCODINGS # Force custom document character encoding
    --format(-F): string@$MONOLITH_FORMATS    # Output container format (default: HTML)
    --remove-fonts(-f)                        # Strip web fonts
    --remove-images(-i)                       # Strip images
    --isolate(-I)                             # Cut off saved document from making external requests
    --remove-js(-j)                           # Strip JavaScript from saved output
    --insecure(-k)                            # Accept invalid or self-signed TLS certificates
    --unwrap-noscript(-n)                     # Replace NOSCRIPT elements with their inner contents
    --output(-o): path                        # Destination file or directory (`-` for stdout)
    --quiet(-q)                               # Suppress diagnostic messages
    --remove(-r)*: string                     # Remove DOM elements matching CSS selector
    --simplify(-S)                            # Extract main article content only
    --remove-styles(-s)                       # Strip stylesheets and inline styles
    --timeout(-t): int                        # Network request timeout in seconds (default: 120)
    --user-agent(-u): string                  # Custom HTTP User-Agent header
    --wipe(-w)*: string                       # Wipe text/sources of DOM elements matching CSS selector
    --whitelist(-W)                           # Only retrieve assets from domains given via --domain
    --help(-h)                                # Print help
    --version(-V)                             # Print version
    ...targets: path                          # Target URLs, local HTML files, or `-` for stdin
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
