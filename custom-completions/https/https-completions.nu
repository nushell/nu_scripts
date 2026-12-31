# Completions for HTTPie `https` (httpie/cli: httpie/cli/{definition.py,argtypes.py,constants.py}).
# Load with `use custom-completions/https/https-completions.nu *`.

const HTTPIE_METHODS = {
    GET: "Fetch resource (default without request data)"
    POST: "Submit data (default when data items are present)"
    PUT: "Replace target resource"
    PATCH: "Partially modify resource"
    DELETE: "Delete target resource"
    HEAD: "Fetch response headers only"
    OPTIONS: "Query supported methods and options"
    TRACE: "Echo received request"
}

const HTTPIE_PRETTY = {
    all: "Apply both colors and formatting (default on terminal)"
    colors: "Apply syntax highlighting only"
    format: "Pretty-print JSON/XML and sort headers without colors"
    none: "Disable output formatting and colors (default when redirected)"
}

const HTTPIE_STYLES = {
    auto: "Follow terminal ANSI color styles (default)"
    solarized: "Bundled Solarized 256-color style"
    monokai: "Pygments Monokai dark style"
    fruity: "Pygments Fruity dark style"
    dracula: "Pygments Dracula style"
    gruvbox-dark: "Pygments Gruvbox dark style"
    gruvbox-light: "Pygments Gruvbox light style"
    nord: "Pygments Nord style"
    one-dark: "Pygments One Dark style"
    zenburn: "Pygments Zenburn style"
}

const HTTPIE_AUTH_TYPES = {
    basic: "Basic HTTP authentication (default)"
    digest: "Digest HTTP authentication"
    bearer: "Bearer token authentication"
}

const HTTPIE_SSL_VERSIONS = {
    "ssl2.3": "Negotiate highest mutually supported TLS version (default)"
    ssl3: "SSL v3.0"
    tls1: "TLS v1.0"
    "tls1.1": "TLS v1.1"
    "tls1.2": "TLS v1.2"
    "tls1.3": "TLS v1.3"
}

const HTTPIE_PRINT_SPECS = {
    H: "Request headers"
    B: "Request body"
    h: "Response headers"
    b: "Response body"
    m: "Response metadata"
    hb: "Response headers and body (default)"
    HhBb: "Request and response headers and bodies (-v)"
    HhBbm: "Request, response, and metadata (-vv)"
}

const HTTPIE_VERIFY = {
    yes: "Verify peer TLS certificate (default)"
    no: "Disable TLS certificate verification"
    "true": "Verify peer TLS certificate"
    "false": "Disable TLS certificate verification"
}

@refresh 10sec
def httpie-sessions []: nothing -> list<string> {
    let base = ($env.HTTPIE_CONFIG_DIR? | default ($nu.home-dir | path join ".config" "httpie")) | path join "sessions"
    let names = if ($base | path exists) {
        try { glob $"($base)/**/*.json" | path parse | get stem | uniq } catch { [] }
    } else {
        []
    }
    $names
}

type httpie-session = [
    session: string@httpie-sessions
    | file: path
]

type httpie-auth = [
    user: string (":" password: text)?
]

type httpie-proxy = [
    protocol: string@[http https all] ":" proxy_url: text
]

type httpie-verify = [
    mode: string@$HTTPIE_VERIFY
    | ca_bundle: path
]

type httpie-format-opt = [
    "headers.sort:" hsort: bool
    | "json.format:" jfmt: bool
    | "json.indent:" jind: int
    | "json.sort_keys:" jsort: bool
    | "xml.format:" xfmt: bool
    | "xml.indent:" xind: int
]

type httpie-item = [
    "@" raw_file: path
    | key: string (
        ":=@" json_file: path
        | "=@" text_file: path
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

type httpie-flags = (
    --[no-]json(-j)                                  # Serialize data items as a JSON object (default)
    --[no-]form(-f)                                  # Serialize data items as form fields
    --[no-]multipart                                 # Always send multipart/form-data even without files
    --boundary: string                               # Custom boundary string for multipart/form-data
    --no-boundary                                    # Reset --boundary
    --raw: string                                    # Pass raw request payload without item processing
    --no-raw                                         # Reset --raw
    --compress(-x)*                                  # Deflate-compress request body (repeat to force)
    --no-compress                                    # Reset --compress
    --pretty: string@$HTTPIE_PRETTY                  # Console output coloring and formatting policy
    --no-pretty                                      # Reset --pretty
    --style(-s): string@$HTTPIE_STYLES               # Output syntax coloring style
    --no-style                                       # Reset --style
    --[no-]unsorted                                  # Disable sorting of headers and JSON keys
    --[no-]sorted                                    # Re-enable sorting of headers and JSON keys
    --response-charset: string                       # Override response encoding for display
    --no-response-charset                            # Reset --response-charset
    --response-mime: string                          # Override response MIME type (`type/subtype`)
    --no-response-mime                               # Reset --response-mime
    --format-options*: list<httpie-format-opt>       # Output formatting settings (`json.indent:2`)
    --no-format-options                              # Reset --format-options
    --print(-p): string@$HTTPIE_PRINT_SPECS          # Specify parts to output
    --no-print                                       # Reset --print
    --[no-]headers(-h)                               # Print only response headers (`--print=h`)
    --[no-]meta(-m)                                  # Print only response metadata (`--print=m`)
    --[no-]body(-b)                                  # Print only response body (`--print=b`)
    --verbose(-v)*                                   # Verbose request/response output (`-vv` adds metadata)
    --no-verbose                                     # Reset --verbose
    --[no-]all                                       # Show intermediate redirect/auth requests
    --history-print(-P): string@$HTTPIE_PRINT_SPECS  # Output parts for intermediate requests
    --no-history-print                               # Reset --history-print
    --[no-]stream(-S)                                # Stream response body line by line
    --output(-o): path                               # Save output to FILE instead of stdout
    --no-output                                      # Reset --output
    --[no-]download(-d)                              # Download response body to a file
    --[no-]continue(-c)                              # Resume interrupted download (requires --output)
    --quiet(-q)*                                     # Suppress stdout/stderr (`-qq` suppresses warnings)
    --no-quiet                                       # Reset --quiet
    --session: httpie-session                        # Create or reuse and update persistent session
    --no-session                                     # Reset --session
    --session-read-only: httpie-session              # Read persistent session without updating it
    --no-session-read-only                           # Reset --session-read-only
    --auth(-a): httpie-auth                          # Credentials (`USER[:PASS]` or bearer `TOKEN`)
    --no-auth                                        # Reset --auth
    --auth-type(-A): string@$HTTPIE_AUTH_TYPES       # Authentication mechanism (`basic`, `digest`, `bearer`)
    --no-auth-type                                   # Reset --auth-type
    --[no-]ignore-netrc                              # Ignore credentials from ~/.netrc
    --[no-]offline                                   # Build and print request without sending over network
    --proxy*: httpie-proxy                           # Protocol-to-proxy mapping (`http:http://host:3128`)
    --no-proxy                                       # Reset --proxy
    --[no-]follow(-F)                                # Follow 30x Location redirects
    --max-redirects: int                             # Maximum redirects to follow (default: 30)
    --no-max-redirects                               # Reset --max-redirects
    --max-headers: int                               # Maximum response headers to read (0 = unlimited)
    --no-max-headers                                 # Reset --max-headers
    --timeout: float                                 # Socket timeout in seconds (0 = no limit)
    --no-timeout                                     # Reset --timeout
    --[no-]check-status                              # Exit with 3/4/5 status code on HTTP errors
    --[no-]path-as-is                                # Preserve `/../` and `/./` dot segments in URL path
    --[no-]chunked                                   # Send request using chunked transfer encoding
    --verify: httpie-verify                          # `yes`, `no`, or CA bundle file path
    --no-verify                                      # Reset --verify
    --ssl: string@$HTTPIE_SSL_VERSIONS               # Desired SSL/TLS protocol version
    --no-ssl                                         # Reset --ssl
    --ciphers: string                                # OpenSSL cipher list string
    --no-ciphers                                     # Reset --ciphers
    --cert: path                                     # Client SSL certificate file
    --no-cert                                        # Reset --cert
    --cert-key: path                                 # Client SSL private key file
    --no-cert-key                                    # Reset --cert-key
    --cert-key-pass: string                          # Passphrase for client SSL private key
    --no-cert-key-pass                               # Reset --cert-key-pass
    --[no-]ignore-stdin(-I)                          # Do not attempt to read request body from stdin
    --help                                           # Show help message and exit
    --manual                                         # Show full user manual
    --version                                        # Show HTTPie version and exit
    --[no-]traceback                                 # Print Python exception traceback on error
    --default-scheme: string                         # Default URL scheme (default: https)
    --no-default-scheme                              # Reset --default-scheme
    --[no-]debug                                     # Print diagnostic details and tracebacks
)

# CLI HTTP client (default: https, explicit HTTP method)
@at-most-one [--session --session-read-only]
@requires [--continue] [--output]
export extern https [
    ...httpie-flags
    method: string@$HTTPIE_METHODS  # HTTP method
    url: string                     # Target URL (`:3000` for localhost:3000)
    ...items: httpie-item           # Request items (`Header:val`, `k==v`, `k=v`, `k:=json`, `k@file`)
]

# CLI HTTP client (default: https, implicit GET/POST)
@at-most-one [--session --session-read-only]
@requires [--continue] [--output]
export extern https [
    ...httpie-flags
    url?: string                    # Target URL (`:3000` for localhost:3000)
    ...items: httpie-item           # Request items (`Header:val`, `k==v`, `k=v`, `k:=json`, `k@file`)
]
