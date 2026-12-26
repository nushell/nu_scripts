# Completions for feroxbuster (epi052/feroxbuster: src/parser.rs).

const FEROX_METHODS = {
    GET: "HTTP GET (default)"
    POST: "HTTP POST"
    PUT: "HTTP PUT"
    PATCH: "HTTP PATCH"
    DELETE: "HTTP DELETE"
    HEAD: "HTTP HEAD"
    OPTIONS: "HTTP OPTIONS"
    TRACE: "HTTP TRACE"
}

const FEROX_PROTOCOLS = {
    https: "HTTPS transport (default)"
    http: "Plaintext HTTP transport"
}

const FEROX_TIME_UNITS = {options: {case_sensitive: false}, completions: {
    s: "Seconds"
    m: "Minutes"
    h: "Hours"
    d: "Days"
}}

type ferox-timespec = [
    amount: int unit: string@$FEROX_TIME_UNITS
]

type ferox-header = [
    name: string ":" (" ")* value: text
]

type ferox-kv = [
    key: string "=" value: text
]

type ferox-data = [
    "@" file: path
    | payload: string
]

type ferox-ext = [
    "@" file: path
    | ext: string
]

# Self-update feroxbuster binary (only compatible with --insecure and --server-certs)
@example "Discover specific directories and files that match in the wordlist with extensions and 100 threads and a random user-agent" 'feroxbuster --url "<https_example_com>" --wordlist <path_to_file> --threads 100 --extensions "<php_txt>" --random-agent'
@example "Enumerate directories without recursion through a specific proxy" 'feroxbuster --url "<https_example_com>" --wordlist <path_to_file> --no-recursion --proxy "<http_127_0_0_1_8080>"'
@example "Find links in webpages" 'feroxbuster --url "<https_example_com>" --extract-links'
@example "Filter by a specific status code and a number of chars" 'feroxbuster --url "<https_example_com>" --filter-status <301> --filter-size <4092>'
export extern feroxbuster [
    --update(-U)             # Update feroxbuster to latest GitHub release
    --insecure(-k)           # Disable TLS certificate verification during update
    --server-certs: ...path  # Custom root CA PEM/DER certificates
    --help(-h)               # Print help
    --version(-V)            # Print version
]

# Fast, simple, recursive web content discovery scanner written in Rust
@at-most-one [--url --stdin --resume-from --request-file]
@at-most-one [--burp --proxy]
@at-most-one [--burp --insecure]
@at-most-one [--burp --burp-replay]
@at-most-one [--burp-replay --replay-proxy]
@at-most-one [--burp-replay --insecure]
@at-most-one [--data --data-urlencoded --data-json]
@at-most-one [--smart --rate-limit]
@at-most-one [--smart --auto-bail]
@at-most-one [--thorough --rate-limit]
@at-most-one [--thorough --auto-bail]
@requires [--replay-codes] [--replay-proxy]
@at-most-one [--filter-status --status-codes]
@requires [--client-cert] [--client-key]
@requires [--client-key] [--client-cert]
@at-most-one [--force-recursion --no-recursion]
@requires [--parallel] [--stdin]
@at-most-one [--parallel --verbosity]
@at-most-one [--parallel --url]
@at-most-one [--auto-tune --auto-bail]
@at-most-one [--verbosity --silent]
@at-most-one [--silent --quiet]
export extern feroxbuster [
    --url(-u): string                         # Target URL(s) to scan
    --stdin                                   # Read target URLs from stdin
    --resume-from: path                       # Resume interrupted scan from `.state` file
    --request-file: path                      # Raw HTTP request template file
    --burp                                    # Route through `http://127.0.0.1:8080` with `--insecure`
    --burp-replay                             # Route hits to `--replay-proxy http://127.0.0.1:8080` with `-k`
    --data-urlencoded: ferox-data             # POST URL-encoded body (`@file` or literal)
    --data-json: ferox-data                   # POST JSON body (`@file` or literal)
    --smart                                   # Enable `--auto-tune`, `--collect-words`, and `--collect-backups`
    --thorough                                # Enable `--smart` plus `--collect-extensions` and `--scan-dir-listings`
    --proxy(-p): string                       # Outbound HTTP/HTTPS/SOCKS5 proxy URL
    --replay-proxy(-P): string                # Proxy receiving only unfiltered matching requests
    --replay-codes(-R)*: ...list<int>               # HTTP status codes forwarded to `--replay-proxy`
    --user-agent(-a): string                  # Custom HTTP User-Agent string
    --random-agent(-A)                        # Select a random User-Agent per request
    --extensions(-x)*: ...list<ferox-ext>           # File extensions to probe (`php`, `js,html`, or `@ext.txt`)
    --methods(-m)*: ...list<string@$FEROX_METHODS>  # HTTP methods to send (default: GET)
    --data: ferox-data                        # Raw request body (`@file` or string)
    --headers(-H)*: ...ferox-header           # Custom HTTP headers (`Header: value`)
    --cookies(-b)*: ...ferox-kv               # Custom HTTP cookies (`name=value`)
    --query(-Q)*: ...ferox-kv                 # URL query parameters (`key=value`)
    --add-slash(-f)                           # Append trailing `/` to every tested path
    --protocol: string@$FEROX_PROTOCOLS       # Default protocol for bare domains or `--request-file`
    --dont-scan*: ...list<string>                   # URLs or regex patterns excluded from scanning
    --scope*: ...list<string>                       # Additional domains/URLs treated as in-scope
    --filter-size(-S)*: ...list<int>                # Exclude responses matching byte length
    --filter-regex(-X)*: ...list<string>            # Exclude responses matching body/header regex
    --filter-words(-W)*: ...list<int>               # Exclude responses matching word count
    --filter-lines(-N)*: ...list<int>               # Exclude responses matching line count
    --filter-status(-C)*: ...list<int>              # Exclude responses with these HTTP status codes
    --filter-similar-to*: ...list<string>           # Exclude pages fuzzy-similar to sample soft-404 URL
    --status-codes(-s)*: ...list<int>               # Allowlist of HTTP status codes to report
    --unique                                  # Show only unique responses
    --timeout(-T): int                        # Per-request client timeout in seconds (default: 7)
    --redirects(-r)                           # Follow HTTP redirects
    --insecure(-k)                            # Skip server TLS certificate validation
    --server-certs: ...path                   # Custom root CA PEM/DER certificates
    --client-cert: path                       # Client PEM certificate for mTLS (requires --client-key)
    --client-key: path                        # Client PEM private key for mTLS (requires --client-cert)
    --threads(-t): int                        # Concurrent worker threads per scan (default: 50)
    --no-recursion(-n)                        # Disable recursive directory scanning
    --depth(-d): int                          # Maximum recursion depth (0 = unlimited, default: 4)
    --force-recursion                         # Force recursion into every discovered endpoint
    --extract-links(-e)                       # Extract and probe links inside response bodies
    --dont-extract-links                      # Disable link extraction from HTML/JS bodies
    --scan-limit(-L): int                     # Max concurrent directory scans (0 = unlimited)
    --parallel: int                           # Max parallel child processes for `--stdin` targets
    --rate-limit: int                         # Max requests per second per directory (0 = unlimited)
    --response-size-limit: int                # Max response body bytes read per request (default: 4MB)
    --time-limit: ferox-timespec              # Overall scan time budget (`30s`, `10m`, `1h`, `1d`)
    --wordlist(-w)*: ...list<path>                  # Wordlist file paths or URLs (`-` for stdin)
    --auto-tune                               # Throttle scan rate automatically upon high error rates
    --auto-bail                               # Abort scan automatically upon excessive error rates
    --dont-filter(-D)                         # Disable automatic wildcard response filtering
    --collect-extensions(-E)                  # Dynamically discover and queue file extensions
    --collect-backups(-B)*: ...list<string>         # Probe backup suffixes (`~`, `.bak`, `.old`, or custom list)
    --collect-words(-g)                       # Dynamically harvest words from responses into wordlist
    --dont-collect(-I)*: ...list<string>            # Extensions ignored by `--collect-extensions`
    --scan-dir-listings                       # Force recursion into parsed directory listings
    --verbosity(-v)*                          # Increase logging verbosity (`-v`..`-vvvv`)
    --silent                                  # Print discovered URLs/JSON only without banners or logs
    --quiet(-q)                               # Hide progress bars and startup banner
    --json                                    # Write structured NDJSON records to `--output` / `--debug-log`
    --output(-o): path                        # Append scan results to file
    --debug-log: path                         # Append diagnostic log entries to file
    --no-state                                # Do not write `.state` crash-recovery file
    --limit-bars: int                         # Cap simultaneous visible directory progress bars
    --help(-h)                                # Print help
    --version(-V)                             # Print version
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
