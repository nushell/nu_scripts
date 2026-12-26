# Completions for xh and xhs (ducaale/xh: src/{cli.rs,request_items.rs}).

const XH_METHODS = {
    GET: "Fetch resource (default without body)"
    POST: "Send body data (default with body items)"
    PUT: "Replace resource"
    PATCH: "Partially update resource"
    DELETE: "Delete resource"
    HEAD: "Fetch response headers only"
    OPTIONS: "Query allowed methods"
    TRACE: "Loop-back diagnostic request"
    CONNECT: "Establish proxy tunnel"
    PURGE: "Purge cached resource"
}

const XH_PRETTY = {
    all: "Enable both syntax colors and formatting (default on TTY)"
    colors: "Apply syntax highlighting only"
    format: "Pretty-print JSON/XML and sort headers without color"
    none: "Disable colors and formatting"
}

const XH_THEMES = {
    auto: "Terminal ANSI palette (default)"
    solarized: "Solarized color scheme"
    monokai: "Monokai dark color scheme"
    fruity: "Fruity high-contrast color scheme"
}

const XH_AUTH_TYPES = {
    basic: "HTTP Basic authentication (default)"
    bearer: "HTTP Bearer token authentication"
    digest: "HTTP Digest challenge-response authentication"
}

const XH_SSL_VERSIONS = {
    auto: "Negotiate highest mutually supported TLS version"
    "ssl2.3": "HTTPie compatibility alias for auto negotiation"
    tls1: "TLS 1.0"
    "tls1.1": "TLS 1.1"
    "tls1.2": "TLS 1.2"
    "tls1.3": "TLS 1.3"
}

const XH_HTTP_VERSIONS = {
    "1": "HTTP/1.0 alias"
    "1.0": "HTTP/1.0"
    "1.1": "HTTP/1.1"
    "2": "HTTP/2"
    "2-prior-knowledge": "HTTP/2 cleartext without Upgrade"
    "3-prior-knowledge": "HTTP/3 over QUIC"
}

const XH_GENERATE = {
    complete-bash: "Generate Bash completions"
    complete-elvish: "Generate Elvish completions"
    complete-fish: "Generate Fish completions"
    complete-nushell: "Generate Nushell completions"
    complete-powershell: "Generate PowerShell completions"
    complete-zsh: "Generate Zsh completions"
    man: "Generate roff manual page"
    man-markdown: "Generate Markdown manual page"
}

const XH_SIG_ALGS = {
    hmac-sha256: "HMAC using SHA-256"
    ed25519: "Ed25519 Edwards-curve signature"
    ecdsa-p256-sha256: "ECDSA P-256 with SHA-256"
    ecdsa-p384-sha384: "ECDSA P-384 with SHA-384"
    rsa-v1_5-sha256: "RSASSA-PKCS1-v1_5 with SHA-256"
    rsa-pss-sha512: "RSASSA-PSS with SHA-512"
}

const XH_PROXY_PROTOCOLS = {
    http: "Proxy plain HTTP requests"
    https: "Proxy HTTPS requests"
    all: "Proxy both HTTP and HTTPS requests"
}

const XH_VERIFY_MODES = {
    yes: "Verify TLS peer certificate (default)"
    no: "Skip TLS certificate verification"
    "true": "Verify TLS peer certificate"
    "false": "Skip TLS certificate verification"
}

const XH_PRINT_PARTS = {
    H: "Request headers"
    B: "Request body"
    h: "Response headers"
    b: "Response body"
    m: "Response metadata"
    HhBb: "Full request and response headers and bodies"
    HhBbm: "Full request, response, and metadata"
    hb: "Response headers and body (default)"
}

@refresh 30sec
def xh-interfaces []: nothing -> list<string> {
    if ('/sys/class/net' | path exists) {
        %ls /sys/class/net | get name | path basename
    } else {
        []
    }
}

type xh-proxy = [
    protocol: string@$XH_PROXY_PROTOCOLS ":" url: text
]

type xh-resolve = [
    host: string@hosts ":" address: text
]

type xh-verify = [
    mode: string@$XH_VERIFY_MODES
    | ca_bundle: path
]

type xh-format-opt = [
    "json.indent:" indent: int
    | "json.format:" flag: bool
    | "xml.indent:" xml_indent: int
    | "xml.format:" xml_flag: bool
    | "headers.sort:" sort_flag: bool
]

type xh-item = [
    "@" body_file: path
    | key: string (
        ":=@" json_file: path
        | "=@" data_file: path
        | "==@" query_file: path
        | ":@" header_file: path
        | ":=" raw_json: text
        | "==" query_val: text
        | "=" field_val: text
        | "@" upload_file: path
        | ":" (header_val: text)?
        | ";"
    )
]

type xh-common-flags = (
    --[no-]json(-j)                                    # Serialize data items as JSON object (default)
    --[no-]form(-f)                                    # Serialize data items as form fields
    --[no-]multipart                                   # Force multipart/form-data request
    --raw: string                                      # Raw request body payload
    --no-raw                                           # Reset --raw
    --pretty: string@$XH_PRETTY                        # Output coloring and formatting mode
    --no-pretty                                        # Reset --pretty
    --format-options*: list<xh-format-opt>             # Formatting settings (`json.indent:2,headers.sort:false`)
    --no-format-options                                # Reset --format-options
    --style(-s): string@$XH_THEMES                     # Syntax highlighting theme
    --no-style                                         # Reset --style
    --response-charset: string                         # Override response character encoding
    --no-response-charset                              # Reset --response-charset
    --response-mime: string                            # Override response MIME type for formatting
    --no-response-mime                                 # Reset --response-mime
    --print(-p): string@$XH_PRINT_PARTS                # Parts to print
    --no-print                                         # Reset --print
    --[no-]headers(-h)                                 # Print only response headers (`--print=h`)
    --[no-]body(-b)                                    # Print only response body (`--print=b`)
    --[no-]meta(-m)                                    # Print only response metadata (`--print=m`)
    --verbose(-v)*                                     # Print full request/response (`-vv` includes metadata)
    --no-verbose                                       # Reset --verbose
    --[no-]debug                                       # Print stack traces and debug logs
    --[no-]all                                         # Show intermediate redirect requests/responses
    --history-print(-P): string@$XH_PRINT_PARTS        # Parts to print for intermediate requests
    --no-history-print                                 # Reset --history-print
    --quiet(-q)*                                       # Suppress output (`-qq` suppresses warnings)
    --no-quiet                                         # Reset --quiet
    --[no-]stream(-S)                                  # Stream response body line by line
    --compress(-x)*                                    # Deflate-compress request body (`-xx` forces)
    --no-compress                                      # Reset --compress
    --output(-o): path                                 # Save output to file instead of stdout
    --no-output                                        # Reset --output
    --[no-]download(-d)                                # Download response body to file
    --[no-]continue(-c)                                # Resume partial download (requires -d and -o)
    --session: path                                    # Create or update named session or file
    --no-session                                       # Reset --session
    --session-read-only: path                          # Read session without saving response updates
    --no-session-read-only                             # Reset --session-read-only
    --auth-type(-A): string@$XH_AUTH_TYPES             # Authentication mechanism
    --no-auth-type                                     # Reset --auth-type
    --auth(-a): string                                 # `USER[:PASS]` or bearer `TOKEN`
    --no-auth                                          # Reset --auth
    --bearer: string                                   # Bearer authentication token
    --no-bearer                                        # Reset --bearer
    --[no-]ignore-netrc                                # Ignore credentials in ~/.netrc
    --unstable-m-sig-id: string                        # RFC 9421 message signature key ID
    --no-unstable-m-sig-id                             # Reset --unstable-m-sig-id
    --unstable-m-sig-key: string                       # RFC 9421 message signature key or `@file`
    --no-unstable-m-sig-key                            # Reset --unstable-m-sig-key
    --unstable-m-sig-alg: string@$XH_SIG_ALGS          # RFC 9421 message signature algorithm
    --no-unstable-m-sig-alg                            # Reset --unstable-m-sig-alg
    --unstable-m-sig-comp*: string                     # RFC 9421 signature components (`@method,@path`)
    --no-unstable-m-sig-comp                           # Reset --unstable-m-sig-comp
    --[no-]offline                                     # Build and print HTTP request without sending
    --[no-]check-status                                # Exit with 3/4/5 status on HTTP redirects/errors
    --[no-]follow(-F)                                  # Follow 30x Location redirects
    --max-redirects: int                               # Maximum redirects to follow
    --no-max-redirects                                 # Reset --max-redirects
    --timeout: float                                   # Connection/read timeout in seconds
    --no-timeout                                       # Reset --timeout
    --proxy*: xh-proxy                                 # Proxy per protocol (`http:http://host:8080`)
    --no-proxy                                         # Reset --proxy
    --verify: xh-verify                                # `yes`, `no`, or custom CA bundle file
    --no-verify                                        # Reset --verify
    --cert: path                                       # Client TLS certificate file
    --no-cert                                          # Reset --cert
    --cert-key: path                                   # Client TLS private key file
    --no-cert-key                                      # Reset --cert-key
    --ssl: string@$XH_SSL_VERSIONS                     # Force TLS protocol version
    --no-ssl                                           # Reset --ssl
    --[no-]native-tls                                  # Use OS native TLS implementation
    --default-scheme: string                           # Default scheme for schemeless URLs
    --no-default-scheme                                # Reset --default-scheme
    --[no-]https                                       # Default to HTTPS scheme
    --http-version: string@$XH_HTTP_VERSIONS           # HTTP protocol version to use
    --no-http-version                                  # Reset --http-version
    --resolve*: xh-resolve                             # Override DNS (`host:ip_address`)
    --no-resolve                                       # Reset --resolve
    --interface: string@xh-interfaces                  # Bind to network interface or local IP
    --no-interface                                     # Reset --interface
    --[no-]ipv4(-4)                                    # Resolve hostnames to IPv4 only
    --[no-]ipv6(-6)                                    # Resolve hostnames to IPv6 only
    --unix-socket: path                                # Connect over Unix domain socket
    --no-unix-socket                                   # Reset --unix-socket
    --[no-]ignore-stdin(-I)                            # Do not read request body from stdin
    --[no-]curl                                        # Print equivalent curl command instead of sending
    --[no-]curl-long                                   # Use long flag names in --curl translation
    --help                                             # Print short help
    --version(-V)                                      # Print version
)

# Print full extended documentation for xh
export extern "xh help" []

# Friendly and fast tool for sending HTTP requests (explicit HTTP method)
@at-most-one [--multipart --raw]
@at-most-one [--multipart --compress]
@at-most-one [--session --session-read-only]
@requires [--continue] [--download --output]
@requires [--unstable-m-sig-id] [--unstable-m-sig-key]
@requires [--unstable-m-sig-key] [--unstable-m-sig-id]
@requires [--unstable-m-sig-alg] [--unstable-m-sig-key]
@example "Send a GET request (shows response headers and content)" "xh <https_postman-echo_com_get>"
@example 'Send a POST request with a JSON body (key-value pairs are added to a top-level JSON object - e.g. `{"name": "john", "age": 25}`)' "xh post <https_postman-echo_com_post> <name_john> <age_25>"
@example "Send a GET request with query parameters (e.g. <https://postman-echo.com/response-headers?foo1=bar1&foo2=bar2>)" "xh get <https_postman-echo_com_response-headers> <foo1_bar1> <foo2_bar2>"
@example "Send a GET request with a custom header" "xh get <https_postman-echo_com> <header-name_header-value>"
@example "Make a GET request and save the response body to a file" "xh -d <https_example_com> -o <path_to_file>"
@example "Simulate sending a request without actually sending it" "xh --offline <get_delete> <https_example_com>"
@example "Show equivalent `curl` command (this will not send any request)" "xh --<curl_curl-long> <--follow_--verbose_get_https_example_com_user-agent_curl>"
export extern xh [
    ...xh-common-flags
    method: string@$XH_METHODS  # HTTP request method
    url: string                 # Request URL (`:3000` for localhost:3000)
    ...items: xh-item           # Request items (`Header:val`, `k==v`, `k=v`, `k:=json`, `k@file`, `@file`)
]

# Generate shell completions or manual pages for xh
export extern xh [
    --generate: string@$XH_GENERATE  # Generate shell completions or manual pages
    --help                           # Print short help
    --version(-V)                    # Print version
]

# Friendly and fast tool for sending HTTP requests (implicit GET/POST)
@at-most-one [--multipart --raw]
@at-most-one [--multipart --compress]
@at-most-one [--session --session-read-only]
@requires [--continue] [--download --output]
@requires [--unstable-m-sig-id] [--unstable-m-sig-key]
@requires [--unstable-m-sig-key] [--unstable-m-sig-id]
@requires [--unstable-m-sig-alg] [--unstable-m-sig-key]
export extern xh [
    ...xh-common-flags
    url?: string                     # Request URL (`:3000` for localhost:3000)
    ...items: xh-item                # Request items (`Header:val`, `k==v`, `k=v`, `k:=json`, `k@file`, `@file`)
]

# Print full extended documentation for xhs
export extern "xhs help" []

# Friendly and fast tool for sending HTTPS requests by default (explicit HTTP method)
@at-most-one [--multipart --raw]
@at-most-one [--multipart --compress]
@at-most-one [--session --session-read-only]
@requires [--continue] [--download --output]
@requires [--unstable-m-sig-id] [--unstable-m-sig-key]
@requires [--unstable-m-sig-key] [--unstable-m-sig-id]
@requires [--unstable-m-sig-alg] [--unstable-m-sig-key]
export extern xhs [
    ...xh-common-flags
    method: string@$XH_METHODS  # HTTP request method
    url: string                 # Request URL (defaults to https://)
    ...items: xh-item           # Request items (`Header:val`, `k==v`, `k=v`, `k:=json`, `k@file`, `@file`)
]

# Generate shell completions or manual pages for xhs
export extern xhs [
    --generate: string@$XH_GENERATE  # Generate shell completions or manual pages
    --help                           # Print short help
    --version(-V)                    # Print version
]

# Friendly and fast tool for sending HTTPS requests by default (implicit GET/POST)
@at-most-one [--multipart --raw]
@at-most-one [--multipart --compress]
@at-most-one [--session --session-read-only]
@requires [--continue] [--download --output]
@requires [--unstable-m-sig-id] [--unstable-m-sig-key]
@requires [--unstable-m-sig-key] [--unstable-m-sig-id]
@requires [--unstable-m-sig-alg] [--unstable-m-sig-key]
export extern xhs [
    ...xh-common-flags
    url?: string                     # Request URL (defaults to https://)
    ...items: xh-item                # Request items (`Header:val`, `k==v`, `k=v`, `k:=json`, `k@file`, `@file`)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
