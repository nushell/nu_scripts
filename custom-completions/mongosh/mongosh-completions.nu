# Completions for MongoDB Shell (`mongosh`), modeled in Nushell's completion language.
# Upstream source: mongodb-js/mongosh @ 514e33d (`packages/arg-parser` & `packages/cli-repl`).
# Load with `use mongosh-completions.nu *`.

# --- Constant sources -----------------------------------------------------------------------------

const MONGOSH_LOCAL_HOSTS = {
    localhost: "Local loopback hostname"
    "127.0.0.1": "IPv4 loopback address"
    "::1": "IPv6 loopback address"
}

const MONGOSH_URI_SCHEMES = {
    "mongodb://": "Standard MongoDB connection string URI"
    "mongodb+srv://": "DNS SRV seed-list MongoDB connection URI"
}

const MONGOSH_AUTH_MECHS = {
    "SCRAM-SHA-256": "Salted Challenge Response Auth with SHA-256"
    "SCRAM-SHA-1": "Salted Challenge Response Auth with SHA-1"
    "MONGODB-X509": "TLS X.509 client certificate authentication"
    "MONGODB-AWS": "AWS IAM credentials authentication"
    "MONGODB-OIDC": "OpenID Connect workforce/workload authentication"
    GSSAPI: "Kerberos / GSSAPI authentication"
    PLAIN: "LDAP SASL PLAIN authentication"
    "MONGODB-CR": "Legacy MongoDB Challenge-Response auth"
    DEFAULT: "Negotiate default SCRAM mechanism with server"
}

const MONGOSH_AUTH_DBS = {
    admin: "Administrative authentication database"
    "$external": "External auth source (X.509, Kerberos, LDAP, AWS, OIDC)"
    test: "Default test database"
}

const MONGOSH_SSPI_CANON = {
    none: "Do not canonicalize server hostname"
    forward: "Perform forward DNS lookup for SPN"
    forwardAndReverse: "Perform forward and reverse DNS lookup for SPN"
    true: "Alias for forwardAndReverse canonicalization"
    false: "Alias for none (disable canonicalization)"
}

const MONGOSH_OIDC_FLOWS = {
    "auth-code": "Browser-based OAuth 2.0 authorization code flow"
    "device-auth": "Headless OAuth 2.0 device authorization flow"
}

const MONGOSH_OIDC_DUMP_MODES = {
    redacted: "Print OIDC token metadata with secrets redacted"
    "include-secrets": "Print full OIDC tokens including raw secrets"
}

const MONGOSH_JSON_MODES = {
    canonical: "Extended JSON v2 preserving all exact BSON types"
    relaxed: "Extended JSON v2 preferring native JSON numbers/dates"
}

const MONGOSH_JS_CONTEXTS = {
    repl: "Interactive REPL VM evaluation context"
    "plain-vm": "Single non-interactive Node VM context"
    auto: "Choose repl for TTY and plain-vm for scripts"
}

const MONGOSH_TLS_PROTOS = {
    TLS1_0: "Disable TLS 1.0 protocol"
    TLS1_1: "Disable TLS 1.1 protocol"
    TLS1_2: "Disable TLS 1.2 protocol"
    TLS1_3: "Disable TLS 1.3 protocol"
    none: "Do not disable any TLS protocol version"
}

const MONGOSH_CERT_SELECTORS = {
    subject: "Match certificate Common Name in OS certificate store"
    thumbprint: "Match certificate SHA-1 hex digest in OS store"
}

const MONGOSH_API_VERSIONS = {
    "1": "MongoDB Stable API version 1"
}

const MONGOSH_READ_PREFS = {
    primary: "Read exclusively from replica set primary"
    primaryPreferred: "Prefer primary, fall back to secondaries"
    secondary: "Read exclusively from replica set secondaries"
    secondaryPreferred: "Prefer secondaries, fall back to primary"
    nearest: "Read from member with lowest network latency"
}

const MONGOSH_WRITE_CONCERNS = {
    majority: "Acknowledge writes across a majority of voting nodes"
    "1": "Acknowledge writes on the primary node"
    "0": "Unacknowledged fire-and-forget writes"
    "2": "Acknowledge writes on two replica set nodes"
    "3": "Acknowledge writes on three replica set nodes"
}

const MONGOSH_URI_KEYS = {
    authMechanism: "Authentication mechanism (SCRAM, OIDC, GSSAPI, X509)"
    authSource: "Database containing authentication credentials"
    readPreference: "Replica set read routing preference"
    replicaSet: "Replica set name for multi-host discovery"
    retryWrites: "Automatically retry eligible write operations"
    tls: "Enable TLS encryption (true/false)"
    ssl: "Alias for tls connection parameter"
    tlsInsecure: "Disable TLS certificate and hostname checks"
    directConnection: "Connect directly to single specified host"
    w: "Write concern acknowledgment level"
    appName: "Application name sent in driver handshake"
    maxPoolSize: "Maximum sockets in driver connection pool"
    connectTimeoutMS: "TCP socket connection timeout in milliseconds"
    serverSelectionTimeoutMS: "Server discovery timeout in milliseconds"
}

const MONGOSH_BROWSERS = {
    false: "Disable automatic browser launch for OIDC"
    "xdg-open": "Open OIDC login URL via Freedesktop xdg-open"
    open: "Open OIDC login URL via macOS open"
    firefox: "Open OIDC login URL in Mozilla Firefox"
    chromium: "Open OIDC login URL in Chromium"
    "google-chrome": "Open OIDC login URL in Google Chrome"
}

const MONGOSH_LOCALES = {
    en_US: "English (United States)"
    en_GB: "English (United Kingdom)"
    de_DE: "German (Germany)"
    es_ES: "Spanish (Spain)"
    fr_FR: "French (France)"
    ja_JP: "Japanese (Japan)"
    ko_KR: "Korean (South Korea)"
    pt_BR: "Portuguese (Brazil)"
    zh_CN: "Simplified Chinese"
    zh_TW: "Traditional Chinese"
}

# --- Structured word & sequence types -------------------------------------------------------------

type mongosh-host = [string@$MONGOSH_LOCAL_HOSTS | string@hosts | string]
type mongosh-user = [string@users | string]
type mongosh-auth-db = [string@$MONGOSH_AUTH_DBS | string]

type mongosh-host-port = [host: mongosh-host (":" port: int)?]

# `[<replSetName>/]<host1>[:<port1>][,<host2>[:<port2>]...]`
type mongosh-host-spec = [(repl_set: string "/")? hosts: list<mongosh-host-port>]

# `subject=<cn>` or `thumbprint=<hex>`
type mongosh-cert-selector = [key: string@$MONGOSH_CERT_SELECTORS "=" value: text]

# `<db>.<collection>` (e.g. `encryption.__keyVault`)
type mongosh-key-vault-ns = [db: string "." collection: string]

type mongosh-uri-param = [
    "authMechanism=" mech: string@$MONGOSH_AUTH_MECHS
    | "authSource=" auth_db: mongosh-auth-db
    | "readPreference=" read_pref: string@$MONGOSH_READ_PREFS
    | "replicaSet=" repl_set: string
    | "retryWrites=" retry_writes: bool
    | "tls=" tls: bool
    | "ssl=" ssl: bool
    | "tlsInsecure=" tls_insecure: bool
    | "directConnection=" direct: bool
    | "w=" write_concern: oneof<string@$MONGOSH_WRITE_CONCERNS, string>
    | "appName=" app_name: string
    | "maxPoolSize=" pool_size: int
    | "connectTimeoutMS=" connect_ms: int
    | "serverSelectionTimeoutMS=" select_ms: int
    | param: string@$MONGOSH_URI_KEYS "=" val: string
    | key: string "=" val: string
]

type mongosh-uri = [
    scheme: string@$MONGOSH_URI_SCHEMES
    (user: mongosh-user (":" pass: string)? "@")?
    hosts: list<mongosh-host-port>
    ("/" (db: string)? ("?" mongosh-uri-param ("&" mongosh-uri-param)*)?)?
]

type mongosh-db-address = [
    mongosh-uri
    | host: mongosh-host (":" port: int)? "/" db: string
]

# --- Grouped flag spreads -------------------------------------------------------------------------

# Connection options
type mongosh-conn-flags = (
    --host: mongosh-host-spec                          # Server host or replicaSet/host1,host2 seed list
    --port: int                                        # Server TCP port to connect to (default: 27017)
    --db: string                                       # Target database name
    --ipv6                                             # Enable IPv6 support for outgoing connections
    --retryWrites[=]: bool                             # Automatically retry eligible write operations
)

# Authentication options
type mongosh-auth-flags = (
    --username(-u): mongosh-user                       # Username for authentication
    --password(-p)?: string                            # Password for authentication (omit to prompt)
    --authenticationDatabase: mongosh-auth-db          # Database holding user credentials
    --authenticationMechanism: string@$MONGOSH_AUTH_MECHS # Authentication mechanism to negotiate
    --awsIamSessionToken: string                       # Temporary AWS session token for MONGODB-AWS
    --gssapiServiceName: string                        # Kerberos/GSSAPI service name (default: mongodb)
    --gssapiHostName: string                           # Legacy GSSAPI server hostname option
    --sspiHostnameCanonicalization: string@$MONGOSH_SSPI_CANON # Kerberos SPN DNS canonicalization mode
    --sspiRealmOverride: string                        # Kerberos/SSPI service realm override
)

# OpenID Connect (OIDC) options
type mongosh-oidc-flags = (
    --oidcFlows: list<string@$MONGOSH_OIDC_FLOWS>      # Permitted OIDC auth flows (auth-code,device-auth)
    --oidcRedirectUri(--oidcRedirectUrl): string       # Local redirect URI for OIDC auth-code flow
    --oidcTrustedEndpoint                              # Treat non-Atlas endpoint as trusted for OIDC
    --oidcIdTokenAsAccessToken(--oidcIDTokenAsAccessToken) # Send OIDC ID token instead of access token
    --oidcDumpTokens[=]: string@$MONGOSH_OIDC_DUMP_MODES | bool # Dump OIDC debug tokens (redacted/include-secrets)
    --oidcNoNonce                                      # Omit nonce parameter in OIDC auth-code requests
    --browser: string@$MONGOSH_BROWSERS | string       # Browser command for OIDC login, or false
)

# TLS options
type mongosh-tls-flags = (
    --tls(--ssl)                                       # Use TLS/SSL when connecting to server
    --tlsCertificateKeyFile(--sslPEMKeyFile): path     # PEM/PFX file with client certificate and key
    --tlsCertificateKeyFilePassword(--sslPEMKeyPassword): string # Passphrase for encrypted client key file
    --tlsCAFile(--sslCAFile): path                     # PEM file containing trusted root CA certs
    --tlsCRLFile(--sslCRLFile): path                   # PEM Certificate Revocation List file
    --tlsAllowInvalidHostnames(--sslAllowInvalidHostnames) # Skip server TLS certificate hostname check
    --tlsAllowInvalidCertificates(--sslAllowInvalidCertificates) # Accept invalid or self-signed server certs
    --tlsCertificateSelector(--sslCertificateSelector): mongosh-cert-selector # Select client cert from OS store
    --tlsDisabledProtocols(--sslDisabledProtocols): list<string@$MONGOSH_TLS_PROTOS> # Comma-separated TLS versions to disable
    --tlsUseSystemCA                                   # Load trusted CA certs from operating system store
    --tlsFIPSMode                                      # Enable OpenSSL FIPS-compliant crypto mode
    --sslFIPSMode                                      # Legacy sslFIPSMode option
)

# Client-Side Field Level Encryption (CSFLE) options
type mongosh-csfle-flags = (
    --awsAccessKeyId: string                           # AWS IAM access key ID for CSFLE KMS
    --awsSecretAccessKey: string                       # AWS IAM secret access key for CSFLE KMS
    --awsSessionToken: string                          # AWS IAM session token for CSFLE KMS
    --keyVaultNamespace: mongosh-key-vault-ns          # CSFLE key vault namespace (<db>.<collection>)
    --kmsURL: string                                   # Custom KMS endpoint URL for CSFLE
    --csfleLibraryPath: path                           # Path to mongo_crypt_v1 shared library
    --cryptSharedLibPath: path                         # Path to crypt_shared auto-encryption library
)

# Stable API options
type mongosh-api-flags = (
    --apiVersion: string@$MONGOSH_API_VERSIONS | string # Server Stable API version (e.g. 1)
    --apiStrict                                        # Reject commands outside declared Stable API
    --apiDeprecationErrors                             # Error on deprecated Stable API behaviors
)

# Shell & execution options
type mongosh-shell-flags = (
    --eval*: string                                    # Evaluate JavaScript expression (repeatable)
    --file(-f)*: path                                  # Execute JavaScript/.mongodb file (repeatable)
    --shell                                            # Enter interactive REPL after running files/eval
    --norc                                             # Do not evaluate ~/.mongoshrc.js on startup
    --quiet                                            # Silence connection banners and startup chatter
    --verbose                                          # Increase shell output verbosity
    --json[=]: string@$MONGOSH_JSON_MODES | bool       # Format --eval output as Extended JSON
    --deepInspect(--deep-inspect)[=]: bool             # Deeply inspect printed objects (true/false)
    --jsContext: string@$MONGOSH_JS_CONTEXTS           # JavaScript execution context (repl/plain-vm/auto)
    --exposeAsyncRewriter                              # Expose internal async REPL rewriter API
    --skipStartupWarnings                              # Suppress server startup warnings after connect
    --locale: string@$MONGOSH_LOCALES | string         # Locale code for shell messages
    --build-info(--buildInfo)                          # Print JSON build metadata and exit
    --smokeTests                                       # Run built-in mongosh smoke test suite
    --perfTests                                        # Run built-in mongosh performance test suite
    --version                                          # Print mongosh version and exit
    --help(-h)                                         # Display command-line usage help and exit
)

# --- Extern declarations --------------------------------------------------------------------------

# Interactive or script session connecting to a MongoDB URI, host[:port]/db, or database
@example "Connect to a database" "mongosh --host <host> --port <port> <db_name>"
@example "Authenticate using the specified username on the specified database (you will be prompted for a password)" "mongosh --host <host> --port <port> --username <username> --authenticationDatabase <authdb_name> <db_name>"
@example "Evaluate a JavaScript expression on a database" "mongosh --eval '<JSON_stringify_db_foo_findOne>' <db_name>"
export extern mongosh [
    ...mongosh-shell-flags
    ...mongosh-conn-flags
    ...mongosh-auth-flags
    ...mongosh-oidc-flags
    ...mongosh-tls-flags
    ...mongosh-csfle-flags
    ...mongosh-api-flags
    target?: mongosh-db-address | path | string        # Connection URI, db address, or script file
    ...scripts: path                                   # Additional .js or .mongodb scripts to run
]

# Standalone session (`--nodb`): all positional arguments are script files
export extern mongosh [
    ...mongosh-shell-flags
    ...mongosh-conn-flags
    ...mongosh-auth-flags
    ...mongosh-oidc-flags
    ...mongosh-tls-flags
    ...mongosh-csfle-flags
    ...mongosh-api-flags
    (--nodb)                                           # Start shell without connecting to a database
    ...scripts: path                                   # .js or .mongodb scripts to execute
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
