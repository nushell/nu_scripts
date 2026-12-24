# Completions for HTTPie `http` (httpie/cli: httpie/cli/{definition.py,argtypes.py,constants.py}).
# Shadowed Nushell builtin: load with `use custom-completions/http/http-completions.nu` (no `*`), complete via `^http`.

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
    --default-scheme: string                         # Default URL scheme (default: http)
    --no-default-scheme                              # Reset --default-scheme
    --[no-]debug                                     # Print diagnostic details and tracebacks
)

# CLI HTTP client (default: http, explicit HTTP method)
@at-most-one [--session --session-read-only]
@requires [--continue] [--output]
@example "Make a simple GET request (shows response headers and content)" "http <https_example_com>"
@example "Print specific parts of the content (`H`: request headers, `B`: request body, `h`: response headers, `b`: response body, `m`: response metadata)" "http -p <H_B_h_b_m_Hh_Hhb> <https_example_com>"
@example "Specify the HTTP method when sending a request and use a proxy to intercept the request" "http <GET_POST_HEAD_PUT_PATCH_DELETE> --proxy <http_https>:<http_localhost_8080_socks5_localhost_9050> <https_example_com>"
@example "Follow any `3xx` redirects and specify additional headers in a request" "http -F <https_example_com> <User-Agent_Mozilla_5_0_Accept-Encoding_gzip>"
@example "Authenticate to a server using different authentication methods" "http -a <username_password_token> -A <basic_digest_bearer> <GET_POST> <https_example_com_auth>"
@example "Simulate sending a request without actually sending it" "http --offline <GET_DELETE> <https_example_com>"
@example "Use named sessions for persistent custom headers, auth credentials, and cookies" "http --session <session_name_path_to_session_json> -a <username>:<password> <https_example_com_auth> <API-KEY_xxx>"
@example 'Upload a file to a form (the example below assumes that the form field is `<input type="file" name="cv" />`)' "http -f <POST> <https_example_com_upload> <cv_path_to_file>"
@example "Custom HTTP method HTTP headers and JSON data" "http PUT example.org X-API-Token:123 name=John"
@example "Submitting forms" "http -f POST example.org hello=World"
@example "See the request that is being sent using one of the output options" "http -v example.org"
@example "Use Github API to post a comment on an issue with authentication" "http -a USERNAME POST https://api.github.com/repos/jkbrzt/httpie/issues/83/comments body='HTTPie is awesome!'"
@example "Upload a file using redirected input" "http example.org < file.json"
@example "Download a file and save it via redirected output" "http example.org/file o> file"
@example "Download a file wget style" "http --download example.org/file"
@example "Use named sessions_ to make certain aspects or the communication persistent between requests to the same host: http --session=logged-in -a username:password httpbin.org/get API-Key:123" "http --session=logged-in httpbin.org/headers"
@example "Set a custom Host header to work around missing DNS records" "http localhost:8000 Host:example.com"
@example "Simple JSON example" "http PUT example.org name=John email=john@example.org"
@example "Non-string fields use the := separator, which allows you to embed raw JSON into the resulting object" r#'http PUT api.example.com/person/1 name=John age:=29 married:=false hobbies:='["http", "pies"]' description=@about-john.txt bookmarks:=@bookmarks.json'#
@example "Send JSON data stored in a file" "http POST api.example.com/person/1 < person.json"
@example "Regular Forms" "http --form POST api.example.org/person/1 name='John Smith' email=john@example.org cv=@~/Documents/cv.txt"
@example "File Upload Forms If one or more file fields is present, the serialization and content type is multipart/form-data" "http -f POST example.com/jobs name='John Smith' cv@~/Documents/cv.pdf"
@example "Set custom headers you can use the Header:Value notation" "http example.org  User-Agent:Bacon/1.0  'Cookie:valued-visitor=yes;foo=bar' X-Foo:Bar  Referer:http://httpie.org/"
@example "Basic auth" "http -a username:password example.org"
@example "Digest auth" "http --auth-type=digest -a username:password example.org"
@example "With password prompt" "http -a username example.org"
@example "Password test" "http httpbin.org/basic-auth/httpie/test"
@example "You can specify proxies to be used through the --proxy argument for each protocol (which is included in the value in case of redirects across protocols)" "http --proxy=http:http://10.10.1.10:3128 --proxy=https:https://10.10.1.10:1080 example.org"
@example "With Basic authentication" "http --proxy=http:http://user:pass@10.10.1.10:3128 example.org"
@example "Skip the HOST'S SSL CERTIFICATE VERIFICATION, you can pass --verify=no (default is yes)" "http --verify=no https://example.org"
@example "You can also use --verify=<CA_BUNDLE_PATH> to set a CUSTOM CA BUNDLE path" "http --verify=/ssl/custom_ca_bundle https://example.org"
@example "Use a CLIENT SIDE CERTIFICATE for the SSL communication, you can pass the path of the cert file with --cert" "http --cert=client.pem https://example.org"
@example "If the PRIVATE KEY is not contained in the cert file you may pass the path of the key file with --cert-key" "http --cert=client.crt --cert-key=client.key https://example.org"
@example "You can control what should be printed via several options: --headers, -h   Only the response headers are printed. --body, -b      Only the response body is printed. --verbose, -v   Print the whole HTTP exchange (request and response). --print, -p     Selects parts of the HTTP exchange" "http --verbose PUT httpbin.org/put hello=world"
@example "Print request and response headers: Character   Stands for ----------- ------------------- H           Request headers" "http --print=Hh PUT httpbin.org/put hello=world"
@example "Let's say that there is an API that returns the whole resource when it is updated, but you are only interested in the response headers to see the status code after an update" "http --headers PATCH example.org/Really-Huge-Resource name='New Name'"
@example "Redirect from a file" "http PUT example.com/person/1 X-API-Token:123 < person.json"
@example "You can even pipe web services together using HTTPie" "http GET https://api.github.com/repos/jkbrzt/httpie | http POST httpbin.org/post"
@example "It has the advantage that THE Content-Type HEADER IS AUTOMATICALLY SET to the appropriate value based on the filename extension" "http PUT httpbin.org/put @/data/file.xml"
@example "Download a file" "http example.org/Movie.mov o> Movie.mov"
@example "Download an image of Octocat, resize it using ImageMagick, upload it elsewhere" "http octodex.github.com/images/original.jpg | convert - -resize 25% -  | http example.org/Octocats"
@example "Force colorizing and formatting, and show both the request and the response in less pager" "http --pretty=all --verbose example.org | less -R"
@example "When enabled using the --download, -d flag, response headers are printed to the terminal (stderr), and a progress bar is shown while the response body is being saved to a file" "http --download https://github.com/jkbrzt/httpie/tarball/master"
@example "You can also redirect the response body to another program while the response headers and progress are still shown in the terminal" "http -d https://github.com/jkbrzt/httpie/tarball/master |  tar zxf -"
@example "If --output, -o is specified, you can resume a partial download using the --continue, -c option" "http -dco file.zip example.org/file"
@example "Prettified streamed response" "http --stream -f -a YOUR-TWITTER-NAME https://stream.twitter.com/1/statuses/filter.json track='Justin Bieber'"
@example "Create a new session named user1 for example.org" "http --session=user1 -a user1:password example.org X-Foo:Bar"
@example "Now you can refer to the session by its name, and the previously used authorization and HTTP headers will automatically be set" "http --session=user1 example.org"
@example "Create or reuse a different session, simple specify a different name" "http --session=user2 -a user2:password example.org X-Bar:Foo"
@example "Instead of a name, you can also directly specify a path to a session file" "http --session=/tmp/session.json example.orghttp --session=/tmp/session.json admin.example.orghttp --session=~/.httpie/sessions/another.example.org/test.json example.orghttp --session-read-only=/tmp/session.json example.org"
@example "Send a get http request" "http <url>"
@example "Send a http request" "http <method> <url>"
@example "Send an authenticated http request" "http -a <username>:<password> <method> <url>"
@example "Send a http request with a json body" "http <method> <url> <bodykey>=<bodyvalue>"
@example "Send a http request with a form body" "http -f POST <url> <bodykey>=<bodyvalue>"
@example "Send a http request and see the request as well as the response" "http -v <url>"
@example "Send a post http request wih a body from a file" "http <method> <url> < <file>"
@example "Send a http request wih a custom header" "http <method> <url> <headername>:<headervalue>"
export extern http [
    ...httpie-flags
    method: string@$HTTPIE_METHODS  # HTTP method
    url: string                     # Target URL (`:3000` for localhost:3000)
    ...items: httpie-item           # Request items (`Header:val`, `k==v`, `k=v`, `k:=json`, `k@file`)
]

# CLI HTTP client (default: http, implicit GET/POST)
@at-most-one [--session --session-read-only]
@requires [--continue] [--output]
export extern http [
    ...httpie-flags
    url?: string                    # Target URL (`:3000` for localhost:3000)
    ...items: httpie-item           # Request items (`Header:val`, `k==v`, `k=v`, `k:=json`, `k@file`)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
