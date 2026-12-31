# Completions for curlie (rs/curlie: main.go, args/{args.go,curlopts.go,httpie.go}).
# Note: In curlie, -F/--form and -i are boolean flags handled by curlie before invoking curl.

const CURLIE_METHODS = {
    GET: "Fetch resource"
    POST: "Send JSON or form data"
    PUT: "Replace target resource"
    PATCH: "Modify resource partially"
    DELETE: "Remove resource"
    HEAD: "Fetch response headers only"
    OPTIONS: "Query allowed methods"
    TRACE: "Echo request back"
}

const CURLIE_CERT_TYPES = {
    PEM: "PEM encoded certificate/key"
    DER: "DER binary certificate/key"
    ENG: "OpenSSL engine identifier"
    P12: "PKCS#12 bundle"
}

const CURLIE_TLS_MAX = {
    default: "Highest supported TLS version"
    "1.0": "TLS 1.0"
    "1.1": "TLS 1.1"
    "1.2": "TLS 1.2"
    "1.3": "TLS 1.3"
}

type curlie-header = [
    name: string ":" (" ")* value: text
]

type curlie-user = [
    user: string (":" password: text)?
]

type curlie-resolve = [
    ("+" | "-")? host: string@hosts ":" port: int ":" addresses: text
]

type curlie-connect-to = [
    (host: string@hosts)? ":" (port: int)? ":" (to_host: string@hosts)? ":" (to_port: int)?
]

type curlie-item = [
    name: string (
        ":=" raw_json: text
        | "==" query_val: text
        | "=" field_val: text
        | ":" (header_val: text)?
    )
]

type curlie-flags = (
    --pretty                                   # Force colorized, formatted JSON and header output
    --curl                                     # Print translated curl command without executing it
    --form(-F)                                 # Serialize key=value items as multipart form fields
    -i                                         # Accepted curlie compatibility flag (headers shown on TTY)
    --verbose(-v)                              # Show full request, response headers, and curl trace info
    --silent(-s)                               # Suppress response headers and progress output
    --show-error(-S)                           # Show errors even when --silent is active
    --include                                  # Include HTTP response headers in stdout
    --head(-I)                                 # Perform HTTP HEAD request
    --location(-L)                             # Follow HTTP 3xx redirects
    --location-trusted                         # Follow redirects and forward auth credentials
    --compressed                               # Request compressed response and decode automatically
    --insecure(-k)                             # Skip TLS certificate verification
    --fail(-f)                                 # Fail quietly on HTTP 4xx/5xx errors
    --fail-with-body                           # Fail on HTTP 4xx/5xx while still saving response body
    --ipv4(-4)                                 # Resolve names to IPv4 addresses only
    --ipv6(-6)                                 # Resolve names to IPv6 addresses only
    --http1.0(-0)                              # Use HTTP/1.0
    --http1.1                                  # Use HTTP/1.1
    --http2                                    # Use HTTP/2
    --http2-prior-knowledge                    # Use cleartext HTTP/2 without HTTP/1.1 Upgrade
    --http3                                    # Use HTTP/3
    --http3-only                               # Use HTTP/3 exclusively without fallback
    --tlsv1(-1)                                # Use TLSv1.0 or greater
    --tlsv1.0                                  # Use TLSv1.0 or greater
    --tlsv1.1                                  # Use TLSv1.1 or greater
    --tlsv1.2                                  # Use TLSv1.2 or greater
    --tlsv1.3                                  # Use TLSv1.3 or greater
    --tls-max: string@$CURLIE_TLS_MAX          # Maximum allowed TLS protocol version
    --netrc(-n)                                # Read credentials from ~/.netrc
    --netrc-optional                           # Use ~/.netrc if present
    --netrc-file: path                         # Custom netrc credentials file
    --anyauth                                  # Pick HTTP authentication scheme automatically
    --basic                                    # Use HTTP Basic authentication
    --digest                                   # Use HTTP Digest authentication
    --ntlm                                     # Use HTTP NTLM authentication
    --negotiate                                # Use HTTP SPNEGO Negotiate authentication
    --aws-sigv4: string                        # AWS SigV4 provider string (`aws:amz:region:service`)
    --oauth2-bearer: string                    # OAuth 2.0 Bearer token
    --user(-u): curlie-user                    # Server username and optional password (`user[:pass]`)
    --proxy-user(-U): curlie-user              # Proxy username and optional password (`user[:pass]`)
    --request(-X): string@$CURLIE_METHODS      # Explicit HTTP request method
    --header(-H)*: curlie-header               # Extra HTTP header (`Name: value`)
    --proxy-header*: curlie-header             # Extra HTTP header for proxy
    --data(-d)*: string                        # HTTP POST data (`@file` to read from file)
    --data-ascii*: string                      # HTTP POST ASCII data
    --data-binary*: string                     # HTTP POST binary data without stripping newlines
    --data-raw*: string                        # HTTP POST data treating `@` literally
    --data-urlencode*: string                  # URL-encoded HTTP POST data
    --json*: string                            # Send JSON body with JSON Content-Type/Accept headers
    --url-query*: string                       # Append URL-encoded query parameter
    --form-string*: string                     # Literal multipart form string (`name=string`)
    --upload-file(-T)*: path                   # Upload local file to destination URL
    --output(-o): path                         # Write response body to file
    --output-dir: directory                    # Directory for saved output files
    --remote-name(-O)*                         # Write output to file named after URL basename
    --remote-header-name(-J)                   # Use server Content-Disposition filename for -O
    --continue-at(-C): string                  # Resume transfer at byte offset (`-` to auto-detect)
    --dump-header(-D): path                    # Write received headers to file
    --cookie(-b): string                       # Cookie string (`name=val`) or cookie filename
    --cookie-jar(-c): path                     # Write cookies to file after operation
    --referer(-e): string                      # Referer URL
    --user-agent(-A): string                   # Custom User-Agent string
    --proxy(-x): string                        # Proxy `[protocol://]host[:port]`
    --preproxy: string                         # SOCKS proxy used before HTTP proxy
    --proxy1.0: string                         # HTTP/1.0 proxy `host[:port]`
    --noproxy: string                          # Comma-separated hosts that bypass proxy
    --socks4: string                           # SOCKS4 proxy `host[:port]`
    --socks4a: string                          # SOCKS4a proxy `host[:port]`
    --socks5: string                           # SOCKS5 proxy `host[:port]`
    --socks5-hostname: string                  # SOCKS5 proxy resolving hostnames remotely
    --unix-socket: path                        # Connect through Unix domain socket
    --abstract-unix-socket: string             # Connect through Linux abstract Unix socket
    --interface: string                        # Bind outgoing connection to network interface or IP
    --local-port: string                       # Bind outgoing connection to local port or range
    --resolve*: curlie-resolve                 # Custom host:port:addr DNS mapping
    --connect-to*: curlie-connect-to           # Redirect host1:port1 connections to host2:port2
    --doh-url: string                          # DNS-over-HTTPS server URL
    --dns-servers: string                      # Comma-separated DNS server addresses
    --dns-interface: string                    # Outgoing interface for DNS requests
    --dns-ipv4-addr: string                    # Source IPv4 address for DNS requests
    --dns-ipv6-addr: string                    # Source IPv6 address for DNS requests
    --cacert: path                             # CA certificate bundle file
    --capath: directory                        # Directory of hashed CA certificates
    --cert(-E): path                           # Client certificate file (`cert[:password]`)
    --cert-type: string@$CURLIE_CERT_TYPES     # Client certificate format
    --key: path                                # Client private key file
    --key-type: string@$CURLIE_CERT_TYPES      # Client private key format
    --pass: string                             # Passphrase for private key
    --pinnedpubkey: string                     # Expected peer public key file or sha256//hash
    --crlfile: path                            # Certificate revocation list file
    --ciphers: string                          # TLSv1.2 cipher list
    --tls13-ciphers: string                    # TLSv1.3 cipher suites
    --curves: string                           # TLS key exchange curves
    --sigalgs: string                          # TLS signature algorithms
    --ech: string                              # Encrypted Client Hello mode
    --proxy-cacert: path                       # CA bundle for HTTPS proxy verification
    --proxy-capath: directory                  # CA directory for HTTPS proxy verification
    --proxy-cert: path                         # Client certificate for HTTPS proxy
    --proxy-cert-type: string@$CURLIE_CERT_TYPES # Proxy certificate format
    --proxy-key: path                          # Private key for HTTPS proxy certificate
    --proxy-key-type: string@$CURLIE_CERT_TYPES # Proxy key format
    --proxy-pass: string                       # Passphrase for HTTPS proxy private key
    --proxy-ciphers: string                    # TLS ciphers for HTTPS proxy
    --proxy-tls13-ciphers: string              # TLS 1.3 cipher suites for HTTPS proxy
    --proxy-pinnedpubkey: string               # Pinned public key for HTTPS proxy
    --proxy-crlfile: path                      # CRL file for HTTPS proxy
    --connect-timeout: float                   # Maximum seconds allowed for connection setup
    --max-time(-m): float                      # Maximum seconds allowed for entire transfer
    --expect100-timeout: float                 # Seconds to wait for 100-continue response
    --happy-eyeballs-timeout-ms: int           # Dual-stack connection fallback delay in milliseconds
    --keepalive-time: int                      # Seconds between TCP keepalive probes
    --keepalive-cnt: int                       # Maximum missed TCP keepalive probes
    --limit-rate: string                       # Maximum transfer speed (`100K`, `2M`)
    --rate: string                             # Maximum request initiation rate (`10/s`, `60/m`)
    --max-filesize: int                        # Maximum response size in bytes to download
    --max-redirs: int                          # Maximum redirects to follow
    --retry: int                               # Retry count for transient failures
    --retry-delay: int                         # Wait seconds between retries
    --retry-max-time: int                      # Retry deadline in seconds
    --retry-all-errors                         # Retry on all error types
    --retry-connrefused                        # Retry on connection refused
    --speed-limit(-Y): int                     # Minimum transfer speed floor in bytes/sec
    --speed-time(-y): int                      # Window in seconds for --speed-limit
    --range(-r): string                        # Byte range to retrieve (`0-499`)
    --time-cond(-z): string                    # Transfer only if modified since time or file
    --write-out(-w): string                    # Output template string after completion
    --trace: path                              # Full hex trace output file
    --trace-ascii: path                        # ASCII trace output file
    --trace-config: string                     # Components to include in trace output
    --stderr: path                             # Redirect stderr messages to file
    --config(-K): path                         # Read curl arguments from config file
    --alt-svc: path                            # Alt-Svc cache file
    --hsts: path                               # HSTS cache file
    --etag-save: path                          # Save received ETag to file
    --etag-compare: path                       # Send If-None-Match from saved ETag file
    --request-target: string                   # Custom HTTP request target (`*` or path)
    --proto: string                            # Allowed transfer protocols
    --proto-default: string                    # Default scheme for schemeless URLs
    --proto-redir: string                      # Allowed protocols on redirects
    --url*: string                             # Explicit target URL
    --variable*: string                        # Set curl config variable (`name=value`)
    --help(-h)?: string                        # Print help
    --version(-V)                              # Print curl version details
)

# Print curlie version and build date
export extern "curlie version" []

# curl frontend with HTTPie request-item syntax and formatted JSON output
@example "Send a GET request" "curlie <httpbin_org_get>"
@example "Send a POST request" "curlie post <httpbin_org_post> <name_john> <age_25>"
@example "Send a GET request with query parameters (e.g. `first_param=5&second_param=true`)" "curlie get <httpbin_org_get> <first_param_5> <second_param_true>"
@example "Send a GET request with a custom header" "curlie get <httpbin_org_get> <header-name_header-value>"
export extern curlie [
    ...curlie-flags
    method: string@$CURLIE_METHODS  # HTTP request method
    url: string                     # Request URL
    ...items: curlie-item           # HTTPie items (`Header:val`, `key==val`, `key=val`, `key:=json`)
]

# curl frontend with HTTPie request-item syntax (implicit GET/POST method)
export extern curlie [
    ...curlie-flags
    url?: string                    # Request URL
    ...items: curlie-item           # HTTPie items (`Header:val`, `key==val`, `key=val`, `key:=json`)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
