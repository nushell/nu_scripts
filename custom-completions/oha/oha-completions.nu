# Completions for oha (hatoo/oha: src/{main.rs,cli.rs,curl_compat.rs,printer.rs,timescale.rs}).

const OHA_METHODS = {
    GET: "Fetch resource (default)"
    POST: "Submit request body"
    PUT: "Replace target resource"
    PATCH: "Partially update resource"
    DELETE: "Delete target resource"
    HEAD: "Fetch response headers only"
    OPTIONS: "Query supported communication options"
    TRACE: "Perform message loop-back test"
}

const OHA_HTTP_VERSIONS = {
    "0.9": "HTTP/0.9"
    "1.0": "HTTP/1.0"
    "1.1": "HTTP/1.1 (default)"
    "2": "HTTP/2"
    "3": "HTTP/3 over QUIC"
}

const OHA_PROXY_HTTP_VERSIONS = {
    "0.9": "HTTP/0.9 to proxy"
    "1.0": "HTTP/1.0 to proxy"
    "1.1": "HTTP/1.1 to proxy (default)"
    "2": "HTTP/2 to proxy"
}

const OHA_OUTPUT_FORMATS = {
    text: "Human-readable latency summary and histogram (default)"
    json: "Structured JSON summary and distribution"
    csv: "Per-request CSV rows"
    quiet: "Suppress summary output"
}

const OHA_TIME_UNITS = {
    ns: "Nanoseconds"
    us: "Microseconds"
    ms: "Milliseconds"
    s: "Seconds"
    m: "Minutes"
    h: "Hours"
}

const OHA_COMPLETION_SHELLS = {
    bash: "Bash completion script"
    elvish: "Elvish completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

const OHA_HEADERS = {
    Accept: "Acceptable response media types"
    Accept-Encoding: "Acceptable content encodings"
    Authorization: "Authentication credentials"
    Cache-Control: "Caching directives"
    Content-Type: "Request body media type"
    Cookie: "HTTP cookies"
    Host: "Target host and port"
    Origin: "Cross-origin request origin"
    Referer: "Referring URL"
    User-Agent: "Client User-Agent string"
    X-Api-Key: "API key header"
    X-Forwarded-For: "Client IP address through proxy"
    X-Request-Id: "Request correlation identifier"
}

# The multipliers of a request count, in either case.
const OHA_COUNT_SUFFIXES = {options: {case_sensitive: false}, completions: {
    k: "Thousands"
    m: "Millions"
}}

type oha-count = [
    count: int (string@$OHA_COUNT_SUFFIXES)?
    | scaled: float string@$OHA_COUNT_SUFFIXES
]

type oha-header = [
    name: string@$OHA_HEADERS ":" (" ")* value: text
]

type oha-connect-to = [
    req_host: string@hosts ":" req_port: int ":" target_host: string@hosts ":" target_port: int
]

type oha-form-part = [
    name: string "=" (("@" | "<") file: path | value: text)
]

type oha-auth = [
    user: string ":" secret: text
]

type oha-aws-sigv4 = [
    "aws:amz:" region: string ":" service: text
]

type oha-vsock = [
    cid: int ":" port: int
]

# HTTP load generator with real-time TUI and latency histogram
@at-most-one [-n -z]
@requires [--wait-ongoing-requests-after-deadline] [-z]
@at-most-one [-q --burst-delay]
@at-most-one [-q --burst-rate]
@requires [--burst-delay] [--burst-rate]
@requires [--burst-rate] [--burst-delay]
@requires [--max-repeat] [--rand-regex-url]
@at-most-one [-d -D -Z]
@at-most-one [-d --form]
@at-most-one [-D --form]
@at-most-one [-Z --form]
@requires [--aws-sigv4] [-a]
@at-most-one [--http-version --http2]
@at-most-one [--proxy-http-version --proxy-http2]
@requires [--cert] [--key]
@requires [--key] [--cert]
@at-most-one [--unix-socket --vsock-addr]
export extern oha [
    -n: oha-count                                         # Total requests to run (`200`, `10k`, `1m`)
    -c: int                                               # Concurrent connections (default: 50)
    -p: int                                               # Parallel HTTP/2 streams per connection (default: 1)
    -z: duration                                          # Benchmark duration (`10s`, `3m`)
    --wait-ongoing-requests-after-deadline(-w)            # Wait for in-flight requests when -z deadline expires
    -q: float                                             # Global rate limit in queries per second (QPS)
    --burst-delay: duration                               # Delay between bursts of requests
    --burst-rate: int                                     # Number of requests per burst
    --rand-regex-url                                      # Generate target URLs from a rand_regex pattern
    --urls-from-file                                      # Read target URLs line-by-line from the positional file
    --max-repeat: int                                     # Max repeat count for `--rand-regex-url` quantifiers
    --dump-urls: int                                      # Print N generated URLs and exit
    --latency-correction                                  # Correct latency for coordinated omission
    --no-tui                                              # Disable real-time terminal UI
    --fps: int                                            # TUI refresh rate in frames per second (default: 16)
    --method(-m): string@$OHA_METHODS                     # HTTP request method (default: GET)
    -H*: oha-header                                       # Custom HTTP request header (`Name: value`)
    --proxy-header*: oha-header                           # Custom HTTP header sent to proxy
    -t: duration                                          # Per-request timeout
    --connect-timeout: duration                           # TCP/TLS connection timeout (default: 5s)
    -A: string                                            # HTTP Accept header value
    -d: string                                            # Inline HTTP request body string
    -D: path                                              # File containing HTTP request body
    -Z: path                                              # File providing request bodies line by line
    --form(-F)*: oha-form-part                            # Multipart form field (`name=val`, `name=@file`, `name=<file`)
    -T: string                                            # Content-Type header value
    -a: oha-auth                                          # Basic auth (`user:pass`) or AWS (`access_key:secret_key`)
    --aws-session: string                                 # AWS temporary session token
    --aws-sigv4: oha-aws-sigv4                            # AWS SigV4 parameters (`aws:amz:region:service`)
    -x: string                                            # HTTP/SOCKS proxy URL
    --proxy-http-version: string@$OHA_PROXY_HTTP_VERSIONS # HTTP version for proxy connection
    --proxy-http2                                         # Connect to proxy over HTTP/2
    --http-version: string@$OHA_HTTP_VERSIONS             # Target HTTP protocol version
    --http2                                               # Send requests over HTTP/2
    --host: string@hosts                                  # Override HTTP Host header
    --disable-compression                                 # Disable response decompression
    --redirect(-r): int                                   # Maximum HTTP redirects to follow (default: 0)
    --disable-keepalive                                   # Disable TCP connection reuse across requests
    --no-pre-lookup                                       # Skip initial DNS lookup cache warmup
    --ipv6                                                # Resolve hostnames to IPv6 only
    --ipv4                                                # Resolve hostnames to IPv4 only
    --cacert: path                                        # Custom CA certificate bundle for peer verification
    --cert: path                                          # Client TLS certificate file (requires --key)
    --key: path                                           # Client TLS private key file (requires --cert)
    --insecure                                            # Accept invalid or self-signed TLS certificates
    --connect-to*: oha-connect-to                         # Override DNS/port (`host:port:target_host:target_port`)
    --no-color(--disable-color)                           # Disable ANSI color output
    --unix-socket: path                                   # Connect via Unix domain socket
    --vsock-addr: oha-vsock                               # Connect via Virtio VSOCK (`cid:port`)
    --stats-success-breakdown                             # Break down histograms by 2xx vs non-2xx responses
    --db-url: path                                        # Write completed request records to SQLite file
    --debug                                               # Execute one request and dump full wire exchange
    --output(-o): path                                    # Write benchmark report to file
    --output-format: string@$OHA_OUTPUT_FORMATS           # Report output format (default: text)
    --time-unit(-u): string@$OHA_TIME_UNITS               # Fixed latency unit for text summary
    --worker-threads: int                                 # Tokio runtime worker thread count
    --completions: string@$OHA_COMPLETION_SHELLS          # Generate shell completion script
    --help(-h)                                            # Print help
    --version(-V)                                         # Print version
    url?: path                                            # Target URL or URL-list file (with --urls-from-file)
]
