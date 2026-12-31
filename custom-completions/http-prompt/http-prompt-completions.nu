# Completions for `http-prompt` (interactive command-line HTTP client featuring autocomplete
# and syntax highlighting, built on HTTPie and prompt_toolkit), written in the completion language.
#
# Load with `use http-prompt-completions.nu *`.

const HTTP_PROMPT_AUTH_TYPES = {
    basic: "HTTP Basic authentication (`user:password`)"
    digest: "HTTP Digest authentication (`user:password`)"
    bearer: "HTTP Bearer token authentication"
}

const HTTP_PROMPT_PRETTY = {
    all: "Apply both terminal colors and indentation formatting (default)"
    colors: "Apply syntax highlighting colors without reformatting"
    format: "Pretty-print and indent payloads without ANSI colors"
    none: "Disable all output formatting and coloring"
}

const HTTP_PROMPT_VERIFY = {
    yes: "Verify server TLS certificates (default)"
    no: "Skip TLS certificate verification"
}

const HTTP_PROMPT_PRINT = {
    H: "Request headers"
    B: "Request body"
    h: "Response headers"
    b: "Response body"
    HB: "Request headers and request body"
    hb: "Response headers and response body"
    Hh: "Request and response headers"
    HhBb: "Full request and response headers and bodies"
}

const HTTP_PROMPT_STYLES = {
    algol: "Pygments Algol style"
    algol_nu: "Pygments Algol_nu style"
    autumn: "Pygments Autumn style"
    borland: "Pygments Borland style"
    bw: "Pygments black-and-white style"
    colorful: "Pygments Colorful style"
    default: "Pygments Default style"
    emacs: "Pygments Emacs style"
    friendly: "Pygments Friendly style"
    fruity: "Pygments Fruity dark style"
    igor: "Pygments Igor style"
    lovelace: "Pygments Lovelace style"
    manni: "Pygments Manni style"
    monokai: "Pygments Monokai dark style"
    murphy: "Pygments Murphy style"
    native: "Pygments Native dark style"
    "paraiso-dark": "Pygments Paraiso Dark style"
    "paraiso-light": "Pygments Paraiso Light style"
    pastie: "Pygments Pastie style"
    perldoc: "Pygments Perldoc style"
    rrt: "Pygments RRT style"
    solarized: "HTTPie Solarized 256-color style"
    tango: "Pygments Tango style"
    trac: "Pygments Trac style"
    vim: "Pygments Vim style"
    vs: "Pygments Visual Studio style"
    xcode: "Pygments Xcode style"
}

# Interactive HTTP client REPL built on HTTPie with OpenAPI spec and environment preloading.
@at-most-one [--json --form]
@example "Launch a session with a given URL" "http-prompt <http_example_com>"
@example "Launch a session with some initial options" "http-prompt <localhost_8000_api> --auth <username_password>"
export extern http-prompt [
    --help                                              # Show help message and exit
    --version                                           # Show http-prompt version and exit
    --env: path                                         # Preload an http-prompt environment script file
    --spec: path                                        # OpenAPI / Swagger JSON or YAML specification file or URL
    --auth(-a): string                                  # HTTP authentication credentials (`user[:password]` or token)
    --auth-type: string@$HTTP_PROMPT_AUTH_TYPES | string # Authentication mechanism (`basic`, `digest`, `bearer`)
    --body(-b)                                          # Print only the response body
    --cert: path                                        # Client TLS certificate file
    --cert-key: path                                    # Client TLS private key file
    --check-status                                      # Exit with non-zero status on HTTP 3xx/4xx/5xx responses
    --continue(-c)                                      # Resume an interrupted file download
    --debug                                             # Print diagnostic information for debugging
    --download(-d)                                      # Download response body to a file instead of printing
    --follow                                            # Follow HTTP 3xx Location redirects
    --form(-f)                                          # Serialize data items as `application/x-www-form-urlencoded` or multipart
    --headers(-h)                                       # Print only the response headers
    --ignore-stdin                                      # Do not attempt to read request body from stdin
    --json(-j)                                          # Serialize data items as a JSON object (default)
    --output(-o): path                                  # Save output to the specified file
    --pretty: string@$HTTP_PROMPT_PRETTY                # Control output coloring and formatting
    --print(-p): string@$HTTP_PROMPT_PRINT | string     # Parts of the HTTP exchange to print
    --proxy*: string                                    # Proxy mapping (`protocol:proxy_url`)
    --raw: string                                       # Raw request payload string
    --session: string                                   # Create or reuse and update a persistent named HTTPie session
    --session-read-only: string                         # Read a named HTTPie session without saving updates back
    --stream(-S)                                        # Stream response body line by line
    --style(-s): string@$HTTP_PROMPT_STYLES | string    # Pygments color scheme for output rendering
    --timeout: float                                    # Socket connection timeout in seconds
    --traceback                                         # Print full Python exception traceback on failure
    --verbose(-v)                                       # Print full HTTP request as well as response
    --verify: string@$HTTP_PROMPT_VERIFY | path         # `yes`, `no`, or path to a custom CA bundle
    url?: string                                        # Base URL for the interactive session (default `http://localhost:8000`)
    ...http_options: string                             # Initial HTTPie request items (`Header:val`, `key=val`, `param==val`)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
