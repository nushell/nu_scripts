# Completions for `atac` (Arguably a Terminal API Client), written in the completion language.
#
# Collections, requests and `.env.*` environments complete from the main directory ($ATAC_MAIN_DIR
# or the config directory).
# Load with `use atac-completions.nu *`.

const ATAC_PROTOCOLS = {
    HTTP: "HTTP / HTTPS request (default)"
    websocket: "WebSocket (`ws://` or `wss://`) persistent session"
    MQTT: "MQTT (`mqtt://` or `mqtts://`) pub/sub broker session"
}

const ATAC_METHODS = {
    GET: "HTTP GET method (default)"
    POST: "HTTP POST method"
    QUERY: "HTTP QUERY method"
    PUT: "HTTP PUT method"
    PATCH: "HTTP PATCH method"
    DELETE: "HTTP DELETE method"
    OPTIONS: "HTTP OPTIONS method"
    HEAD: "HTTP HEAD method"
    TRACE: "HTTP TRACE method"
    CONNECT: "HTTP CONNECT method"
}

const ATAC_JWT_ALGS = {
    hs256: "HMAC using SHA-256"
    hs384: "HMAC using SHA-384"
    hs512: "HMAC using SHA-512"
    es256: "ECDSA using P-256 and SHA-256"
    es384: "ECDSA using P-384 and SHA-384"
    rs256: "RSASSA-PKCS1-v1_5 using SHA-256"
    rs384: "RSASSA-PKCS1-v1_5 using SHA-384"
    rs512: "RSASSA-PKCS1-v1_5 using SHA-512"
    ps256: "RSASSA-PSS using SHA-256"
    ps384: "RSASSA-PSS using SHA-384"
    ps512: "RSASSA-PSS using SHA-512"
    "ed-dsa": "Edwards-curve Digital Signature Algorithm (Ed25519)"
}

const ATAC_JWT_SECRET_TYPES = {
    text: "Plain UTF-8 secret string"
    base64: "Standard Base64-encoded secret"
    "url-safe-base64": "URL-safe Base64-encoded secret"
    pem: "PEM key file path"
    der: "DER binary key file path"
}

const ATAC_DIGEST_ALGS = {
    md5: "MD5 digest hashing"
    "md5-sess": "MD5 session digest hashing"
    sha256: "SHA-256 digest hashing"
    "sha256-sess": "SHA-256 session digest hashing"
    sha512: "SHA-512/256 digest hashing"
    "sha512-sess": "SHA-512/256 session digest hashing"
}

const ATAC_DIGEST_QOPS = {
    none: "No quality-of-protection directive"
    auth: "Authentication quality of protection"
    "auth-int": "Authentication with integrity protection"
}

const ATAC_DIGEST_CHARSETS = {
    ascii: "US-ASCII digest credentials"
    utf8: "UTF-8 digest credentials"
}

const ATAC_MQTT_VERSIONS = {
    "3.1.1": "MQTT v3.1.1 protocol (default)"
    "5": "MQTT v5.0 protocol"
}

const ATAC_MQTT_QOS = {
    "0": "QoS 0: At most once delivery"
    "1": "QoS 1: At least once delivery"
    "2": "QoS 2: Exactly once delivery"
}

const ATAC_SCRIPT_TYPES = {
    pre: "Pre-request JavaScript hook"
    post: "Post-request JavaScript hook"
}

const ATAC_SETTING_NAMES = {
    proxy: "Use configured HTTP/HTTPS proxy (bool)"
    redirects: "Follow HTTP redirects (bool)"
    timeout: "Request timeout in milliseconds (u32)"
    cookies: "Store received cookies (bool)"
    pretty: "Pretty-print response payload (bool)"
}

const ATAC_EXPORT_FORMATS = {
    http: "Raw HTTP wire request"
    curl: "cURL shell command"
    php: "PHP Guzzle client snippet"
    js: "Node.js Axios client snippet"
    rust: "Rust reqwest client snippet"
}

const ATAC_SHELLS = {
    bash: "Generate Bash completion file"
    elvish: "Generate Elvish completion file"
    fish: "Generate Fish completion file"
    powershell: "Generate PowerShell completion file"
    zsh: "Generate Zsh completion file"
}

# Resolve ATAC's main workspace directory (--directory, $ATAC_MAIN_DIR, or OS config dir).
def atac-dir [directory?: directory]: nothing -> path {
    if ($directory | is-not-empty) {
        $directory | path expand
    } else if ($env.ATAC_MAIN_DIR? | is-not-empty) {
        $env.ATAC_MAIN_DIR | path expand
    } else if $nu.os-info.name == "macos" {
        $nu.home-dir | path join "Library" "Application Support" "com.Julien-cpsn.ATAC"
    } else if $nu.os-info.name == "windows" {
        ($env.APPDATA? | default ($nu.home-dir | path join "AppData" "Roaming")) | path join "Julien-cpsn" "ATAC" "config"
    } else {
        ($env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join ".config")) | path join "atac"
    }
}

# Saved ATAC collections read from JSON/YAML collection files in the main directory.
@refresh 5sec
export def atac-collections [--directory(-d): directory]: nothing -> table<name: string, description: string> {
    let dir = (atac-dir $directory)
    try {
        %ls $dir
        | where type == file
        | where ($it.name | str ends-with ".json") or ($it.name | str ends-with ".yaml") or ($it.name | str ends-with ".yml")
        | each {|f|
            let doc = try { open $f.name } catch { {} }
            let name = ($doc.name? | default ($f.name | path parse | get stem))
            let count = ($doc.requests? | default [] | length)
            {name: ($name | into string), description: $"Collection \(($count) requests\)"}
        }
    } catch { [] }
}

# Saved `<collection>/<request>` targets across JSON/YAML collections in the main directory.
@refresh 5sec
export def atac-requests [--directory(-d): directory]: nothing -> table<target: string, description: string> {
    let dir = (atac-dir $directory)
    try {
        %ls $dir
        | where type == file
        | where ($it.name | str ends-with ".json") or ($it.name | str ends-with ".yaml") or ($it.name | str ends-with ".yml")
        | each {|f|
            let doc = try { open $f.name } catch { {} }
            let col = ($doc.name? | default ($f.name | path parse | get stem))
            $doc.requests? | default []
            | each {|req|
                let rname = ($req.name? | default "")
                {target: $"($col)/($rname)", description: ($req.url? | default $"Request in ($col)")}
            }
            | where target != $"($col)/"
        }
        | flatten
    } catch { [] }
}

# Saved ATAC environments from `.env.<name>` files in the main directory.
@refresh 5sec
export def atac-envs [--directory(-d): directory]: nothing -> table<name: string, description: string> {
    let dir = (atac-dir $directory)
    try {
        %ls -a $dir
        | where type == file
        | each {|f| $f.name | path basename }
        | where ($it | str starts-with ".env.")
        | each {|base|
            let name = ($base | str replace --regex '^\.env\.' '')
            {name: $name, description: $"Environment file \(($base)\)"}
        }
    } catch { [] }
}

# Open JWT algorithm and secret type wrappers for multi-word `--auth-jwt-token` tuple.
type atac-jwt-alg = [string@$ATAC_JWT_ALGS] | [string]
type atac-jwt-secret-type = [string@$ATAC_JWT_SECRET_TYPES] | [string]
type atac-mqtt-qos = [string@$ATAC_MQTT_QOS]

# `<collection>/<new_request>` sequence for `atac request new`.
type atac-new-request-path = [collection: string@atac-collections.name "/" request: string]

# Shared response output flags (`SendCommand`).
type atac-send-flags = (
    --hide-content                      # Suppress printing the response body
    --status-code                       # Print the HTTP response status code
    --duration                          # Print the request round-trip duration
    --headers                           # Print response headers
    --cookies                           # Print response cookies
    --console                           # Print pre/post-request script console output
    --request-name                      # Print the request name header
    --env: string@atac-envs.name        # Environment name (from `.env.<name>`) to apply
)

# Shared request creation and one-shot flags (`NewRequestCommand`).
type atac-new-request-flags = (
    --url(-u): string                                                                                               # Target HTTP, WebSocket or MQTT broker URL
    --protocol(-p): string@$ATAC_PROTOCOLS                                                                          # Communication protocol (`HTTP`, `websocket`, `MQTT`)
    --method(-m): string@$ATAC_METHODS                                                                              # HTTP request method
    --add-param*: (key: string, value: string)                                                                      # Add a URL query parameter (`KEY VALUE`)
    --auth-basic: (username: string, password: string)                                                              # Configure HTTP Basic authentication (`USERNAME PASSWORD`)
    --auth-bearer-token: string                                                                                     # Configure Bearer token authentication
    --auth-jwt-token: (algorithm: atac-jwt-alg, secret_type: atac-jwt-secret-type, secret: string, payload: string) # Configure JWT authentication (`ALG SECRET_TYPE SECRET PAYLOAD`)
    --auth-digest: (username: string, password: string, www_authenticate_header: string)                            # Configure Digest authentication (`USER PASS WWW_AUTH_HEADER`)
    --no-base-headers                                                                                               # Omit ATAC's default User-Agent, Accept and Cache-Control headers
    --add-header*: (key: string, value: string)                                                                     # Add an HTTP header (`KEY VALUE`)
    --body-file: path                                                                                               # Send file contents as the request body
    --add-body-multipart*: (key: string, value: string)                                                             # Add a `multipart/form-data` field (`KEY VALUE`)
    --add-body-form*: (key: string, value: string)                                                                  # Add an `application/x-www-form-urlencoded` field (`KEY VALUE`)
    --body-raw: string                                                                                              # Send a raw plain-text request body
    --body-json: string                                                                                             # Send a JSON request body
    --body-xml: string                                                                                              # Send an XML request body
    --body-html: string                                                                                             # Send an HTML request body
    --body-javascript: string                                                                                       # Send a JavaScript request body
    --pre-request-script: string                                                                                    # Pre-request JavaScript snippet
    --post-request-script: string                                                                                   # Post-request JavaScript snippet
    --no-proxy                                                                                                      # Bypass the configured proxy for this request
    --no-redirects                                                                                                  # Do not follow HTTP 3xx redirects
    --timeout: int                                                                                                  # Request timeout in milliseconds (default 30000)
    --no-cookies                                                                                                    # Do not persist cookies received from the server
    --no-pretty                                                                                                     # Disable pretty-printing of response payloads
    --accept-invalid-certs                                                                                          # Accept self-signed or expired TLS certificates
    --accept-invalid-hostnames                                                                                      # Accept TLS certificates with mismatched hostnames
    --mqtt-version: string@$ATAC_MQTT_VERSIONS                                                                      # MQTT protocol version (`3.1.1` or `5`)
    --client-id: string                                                                                             # MQTT client identifier
    --no-clean-session                                                                                              # Persist MQTT broker session across disconnects
    --session-expiry: int                                                                                           # MQTT v5 session expiry interval in seconds
    --keep-alive: int                                                                                               # MQTT keep-alive ping interval in seconds
    --max-packet-size: int                                                                                          # Maximum MQTT packet size in bytes
    --add-subscription*: (topic: string, qos: atac-mqtt-qos)                                                        # Subscribe to an MQTT topic with QoS (`0`, `1`, `2`)
    --publish-topic: string                                                                                         # Default MQTT topic to publish stdin lines to
    --publish-qos: string@$ATAC_MQTT_QOS                                                                            # MQTT publish Quality of Service (`0`, `1`, `2`)
    --publish-retain                                                                                                # Set the MQTT retain flag on published messages
)

# Arguably a Terminal API Client (launches TUI when no subcommand is given).
@global [--filter --tui --dry-run --no-ansi-log --verbose --quiet]
export extern atac [
    --help(-h)                          # Print help information
    --version(-V)                       # Print version information
    --directory(-d): directory          # Main directory holding collections, atac.toml and .env.* files
    --filter: string                    # Only load collection files matching this regular expression
    --tui                               # Launch the ATAC TUI after executing a CLI subcommand
    --dry-run                           # Avoid saving changes back to collection and environment files
    --no-ansi-log                       # Disable ANSI escape codes in log output
    --verbose(-v)*                      # Increase logging verbosity (`-v`, `-vv`, `-vvv`)
    --quiet(-q)*                        # Decrease logging verbosity
]

# Manage request collections.
@global [--env]
export extern "atac collection" [
    --help(-h)                          # Print help information
    --env: string@atac-envs.name        # Environment name to select
]

# List all collections in the workspace.
export extern "atac collection list" [
    --help(-h)                          # Print help information
    --request-names                     # Also list request names inside each collection
]

# Describe a collection and its requests.
export extern "atac collection info" [
    --help(-h)                                      # Print help information
    --without-request-names                         # Omit individual request names
    collection_name: string@atac-collections.name   # Collection name to inspect
]

# Create a new empty collection.
export extern "atac collection new" [
    --help(-h)                                      # Print help information
    collection_name: string                         # Name for the new collection
]

# Delete an existing collection.
export extern "atac collection delete" [
    --help(-h)                                      # Print help information
    collection_name: string@atac-collections.name   # Collection name to delete
]

# Rename an existing collection.
export extern "atac collection rename" [
    --help(-h)                                      # Print help information
    collection_name: string@atac-collections.name   # Current collection name
    new_collection_name: string                     # New collection name
]

# Execute all requests in a collection sequentially.
export extern "atac collection send" [
    --help(-h)                                      # Print help information
    ...atac-send-flags
    collection_name: string@atac-collections.name   # Collection whose requests to send
]

# Inspect, create, edit, send and export individual requests.
export extern "atac request" [
    --help(-h)                                      # Print help information
]

# Print full details of a saved request.
export extern "atac request info" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
]

# Create a new HTTP, WebSocket or MQTT request inside a collection.
@at-most-one [--auth-basic --auth-bearer-token --auth-jwt-token --auth-digest]
@at-most-one [--body-file --body-raw --body-json --body-xml --body-html --body-javascript]
export extern "atac request new" [
    --help(-h)                                              # Print help information
    ...atac-new-request-flags
    collection_slash_request: atac-new-request-path         # New request path (`<collection>/<request>`)
]

# Delete a request from a collection.
export extern "atac request delete" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
]

# Rename a request within its collection.
export extern "atac request rename" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
    new_request_name: string                                # New request name
]

# Get or set a request's target URL.
export extern "atac request url" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
    (
        "get"
      | "set" new_url: string
    )
]

# Get or set an HTTP request's method.
export extern "atac request method" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
    (
        "get"
      | "set" new_method: string@$ATAC_METHODS
    )
]

# Manage URL query parameters on a request.
export extern "atac request params" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
    (
        "all"
      | "get" key: string
      | "set" key: string value: string
      | "add" key: string value: string
      | "delete" key: string
      | "rename" key: string new_key: string
      | "toggle" key: string (state: bool)?
    )
]

# Get or set the authentication scheme on a request.
export extern "atac request auth" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
    (
        "get"
      | "set" "no-auth"
      | "set" "basic-auth" username: string password: string
      | "set" "basic" username: string password: string
      | "set" "bearer-token" token: string
      | "set" "bearer" token: string
      | "set" "jwt-token" algorithm: string@$ATAC_JWT_ALGS secret_type: string@$ATAC_JWT_SECRET_TYPES secret: string payload: string
      | "set" "jwt" algorithm: string@$ATAC_JWT_ALGS secret_type: string@$ATAC_JWT_SECRET_TYPES secret: string payload: string
      | "set" "digest" username: string password: string domains: string realm: string nonce: string opaque: string stale: bool algorithm: string@$ATAC_DIGEST_ALGS qop: string@$ATAC_DIGEST_QOPS user_hash: bool charset: string@$ATAC_DIGEST_CHARSETS
    )
]

# Manage HTTP headers on a request.
export extern "atac request header" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
    (
        "all"
      | "get" key: string
      | "set" key: string value: string
      | "add" key: string value: string
      | "delete" key: string
      | "rename" key: string new_key: string
      | "toggle" key: string (state: bool)?
    )
]

# Get, set or edit form fields of an HTTP request body.
export extern "atac request body" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
    (
        "get"
      | "set" "no-body"
      | "set" "multipart"
      | "set" "form"
      | "set" "file" file_path: path
      | "set" "raw" text: string
      | "set" "json" json: string
      | "set" "xml" xml: string
      | "set" "html" html: string
      | "set" "javascript" javascript: string
      | "key" "all"
      | "key" "get" key: string
      | "key" "set" key: string value: string
      | "key" "add" key: string value: string
      | "key" "delete" key: string
      | "key" "rename" key: string new_key: string
      | "key" "toggle" key: string (state: bool)?
    )
]

# Get or set pre-request and post-request scripts on a request.
export extern "atac request scripts" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
    (
        "get" script_type: string@$ATAC_SCRIPT_TYPES
      | "set" script_type: string@$ATAC_SCRIPT_TYPES (script: string)?
    )
]

# Send a saved request and print or stream its response.
export extern "atac request send" [
    --help(-h)                                              # Print help information
    ...atac-send-flags
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
]

# Inspect or modify per-request transport settings.
export extern "atac request settings" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
    (
        "all"
      | "get" setting_name: string@$ATAC_SETTING_NAMES
      | "set" setting_name: string@$ATAC_SETTING_NAMES new_value: string
    )
]

# Export a request as raw HTTP, cURL, PHP Guzzle, Node.js Axios or Rust reqwest code.
export extern "atac request export" [
    --help(-h)                                              # Print help information
    collection_slash_request: string@atac-requests.target   # Target request (`<collection>/<request>`)
    format: string@$ATAC_EXPORT_FORMATS                     # Target export code format
]

# Send an ad-hoc one-shot HTTP, WebSocket or MQTT request without saving to a collection.
@at-most-one [--auth-basic --auth-bearer-token --auth-jwt-token --auth-digest]
@at-most-one [--body-file --body-raw --body-json --body-xml --body-html --body-javascript]
export extern "atac try" [
    --help(-h)                                              # Print help information
    ...atac-new-request-flags
    ...atac-send-flags
]

# Inspect and edit `.env.<name>` environment files.
export extern "atac env" [
    --help(-h)                                              # Print help information
]

# Display variables defined in an environment file.
export extern "atac env info" [
    --help(-h)                                              # Print help information
    --os-vars(-o)                                           # Also list inherited OS environment variables
    env_name: string@atac-envs.name                         # Environment name (from `.env.<name>`)
]

# Get, set, add, delete or rename variables in an environment file.
export extern "atac env key" [
    --help(-h)                                              # Print help information
    env_name: string@atac-envs.name                         # Environment name (from `.env.<name>`)
    (
        "get" key: string
      | "set" key: string value: string
      | "add" key: string value: string
      | "delete" key: string
      | "rename" key: string new_key: string
    )
]

# Import collections, requests or environments from Postman, cURL or OpenAPI files.
export extern "atac import" [
    --help(-h)                                              # Print help information
]

# Import a Postman v2.1.0 collection JSON file.
export extern "atac import postman" [
    --help(-h)                                              # Print help information
    --max-depth: int                                        # Max folder nesting depth before flattening requests
    import_path: path                                       # Path to Postman collection JSON file
]

# Import a Postman environment JSON/YAML file.
export extern "atac import postman-env" [
    --help(-h)                                              # Print help information
    --force-uppercase-keys(-f)                              # Convert imported variable names to UPPERCASE
    --use-disabled(-u)                                      # Include variables marked disabled in Postman
    import_path: path                                       # Path to Postman environment file
]

# Import a single cURL command file into a collection.
export extern "atac import curl" [
    --help(-h)                                              # Print help information
    import_path: path                                       # Path to cURL file
    collection_name: string@atac-collections.name           # Target collection name
    request_name?: string                                   # Request name (defaults to file stem)
]

# Recursively import a folder of cURL command files into a collection.
@requires [--max-depth] [--recursive]
export extern "atac import curl" [
    --help(-h)                                              # Print help information
    (--recursive(-r))                                       # Recursively walk directory for cURL files
    --max-depth: int                                        # Maximum directory walk depth
    import_path: path                                       # Directory containing cURL files
    collection_name: string@atac-collections.name           # Target collection name
]

# Import an OpenAPI v3 JSON or YAML specification as a collection.
export extern "atac import open-api(openapi)" [
    --help(-h)                                              # Print help information
    --max-depth: int                                        # Max nesting depth for imported operations
    import_path: path                                       # Path to OpenAPI JSON or YAML specification
]

# Generate shell completion files for atac.
export extern "atac completions" [
    --help(-h)                                              # Print help information
    shell: string@$ATAC_SHELLS                              # Target shell
    output_directory?: directory                            # Output directory for generated completion file
]

# Generate the `atac.1` roff manpage.
export extern "atac man" [
    --help(-h)                                              # Print help information
    output_directory?: directory                            # Output directory for `atac.1`
]
