# Completions for HashiCorp Vault CLI (secrets management, encryption-as-a-service, PKI, auth, and Raft ops)

const VAULT_FORMATS = {
    table: "Human-readable tabular output (default)"
    json: "Structured JSON output"
    yaml: "Structured YAML output"
    pretty: "Formatted value output"
    raw: "Raw unformatted response payload"
}

const VAULT_LOG_LEVELS = {
    options: {case_sensitive: false}
    completions: {
        trace: "Verbose trace diagnostics"
        debug: "Detailed debugging logs"
        info: "Standard operational messages"
        warn: "Warning and error messages"
        error: "Error messages only"
        off: "Disable operational logging"
    }
}

const VAULT_SECRETS_ENGINES = {
    kv: "Key-Value secrets storage engine (v1 or v2)"
    kv-v2: "Versioned Key-Value secrets engine v2"
    pki: "Dynamic X.509 Certificate Authority engine"
    transit: "Cryptographic encryption-as-a-service engine"
    ssh: "Dynamic SSH OTP and signed client certificate engine"
    database: "Dynamic SQL/NoSQL database credential engine"
    aws: "Dynamic AWS IAM and STS credential engine"
    gcp: "Dynamic Google Cloud IAM and OAuth token engine"
    azure: "Dynamic Azure Active Directory service principal engine"
    kubernetes: "Dynamic Kubernetes service account token engine"
    totp: "Time-based One-Time Password generator and validator"
    identity: "Vault internal entity and group identity engine"
    cubbyhole: "Per-token private secret storage"
    nomad: "Dynamic Nomad ACL token secrets engine"
    consul: "Dynamic Consul ACL token secrets engine"
    rabbitmq: "Dynamic RabbitMQ user credential engine"
    ldap: "Dynamic and static LDAP password management engine"
}

const VAULT_AUTH_METHODS = {
    token: "Built-in Vault token authentication"
    userpass: "Username and password authentication"
    approle: "Machine-oriented AppRole RoleID/SecretID authentication"
    kubernetes: "Kubernetes ServiceAccount JWT authentication"
    jwt: "JSON Web Token authentication"
    oidc: "OpenID Connect browser/callback authentication"
    ldap: "External LDAP directory user/group authentication"
    github: "GitHub organization and team personal token authentication"
    aws: "AWS IAM and EC2 instance metadata authentication"
    gcp: "Google Cloud IAM and GCE metadata authentication"
    azure: "Azure AD managed identity authentication"
    cert: "TLS X.509 client certificate authentication"
    radius: "RADIUS server authentication"
    kerberos: "SPNEGO/Kerberos ticket authentication"
}

# Parse policy names from local *.hcl policy files
def vault-policies []: nothing -> table<policy_name: string, description: string> {
    let hcl_files = (try { glob *.hcl } catch { [] })
    $hcl_files | each {|f|
        let base = ($f | path basename)
        let stem = ($base | str replace --regex '\.hcl$' '')
        {policy_name: $stem, description: $"Local HCL policy file [($base)]"}
    } | uniq-by policy_name
}

# Parse secret and API mount paths referenced in local Vault policy/agent *.hcl files
def vault-paths []: nothing -> table<mount_path: string, description: string> {
    let hcl_files = (try { glob *.hcl } catch { [] })
    let from_hcl = ($hcl_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*path\s+"(?<vpath>[^"*+]+)'
            | each {|r|
                let cleaned = ($r.vpath | str trim --right --char '/')
                if $cleaned != "" {
                    {mount_path: $cleaned, description: $"Policy path [($base)]"}
                } else { null }
            } | compact
        } catch { [] }
    } | flatten)

    let defaults = [
        {mount_path: "secret/", description: "Default KV secrets mount"}
        {mount_path: "sys/health", description: "System health status endpoint"}
        {mount_path: "auth/token/lookup-self", description: "Current token metadata endpoint"}
    ]
    $from_hcl | append $defaults | uniq-by mount_path
}

# Discover local *.hcl and *.json Vault server/agent configuration files
@refresh 10sec
def vault-config-files []: nothing -> table<cfg_file: string, description: string> {
    let files = ((try { glob *.hcl } catch { [] }) | append (try { glob *.json } catch { [] }))
    $files | each {|f|
        {cfg_file: ($f | path basename), description: "Vault HCL/JSON configuration file"}
    } | uniq-by cfg_file
}

type vault-path = string@vault-paths.mount_path | string
type vault-policy = string@vault-policies.policy_name | string
type vault-cfg-file = string@vault-config-files.cfg_file | path
type vault-header-kv = [header: string "=" value: text]
type vault-kv-arg = ["@" payload_file: path] | [key: string "=" "@" value_file: path] | [key: string "=" value: text] | string@["-"]

# Vault HTTP API, TLS, authentication, output formatting, and response-wrapping flags
type vault-client-flags = (
    -address(--address): string                # Address of the Vault server (overrides VAULT_ADDR)
    -token(--token): string                    # Explicit Vault authentication token (or use VAULT_TOKEN)
    -namespace(-ns --namespace): string        # Target Vault Enterprise namespace (overrides VAULT_NAMESPACE)
    -format(--format): string@$VAULT_FORMATS   # Output format
    -field(--field): string                    # Print only the raw value of the specified response field
    -ca-cert(--ca-cert): path                  # Path to PEM-encoded CA certificate file verifying Vault server
    -ca-path(--ca-path): directory             # Path to directory of PEM-encoded CA certificates
    -client-cert(--client-cert): path          # Path to PEM-encoded client certificate for mTLS
    -client-key(--client-key): path            # Path to PEM-encoded private key matching -client-cert
    -tls-server-name(--tls-server-name): string # SNI host name used when verifying Vault TLS certificate
    -tls-skip-verify(--tls-skip-verify)        # Disable verification of Vault server TLS certificates
    -wrap-ttl(--wrap-ttl): string              # Wrap API response inside a cubbyhole token with given TTL
    -header(--header)*: vault-header-kv        # Custom HTTP key=value header included in API request
    -mfa(--mfa)*: string                       # Multi-factor authentication credentials (method:key=value)
    -non-interactive(--non-interactive)        # Prevent Vault from prompting on stdin for missing input
    -output-curl-string(--output-curl-string)  # Print equivalent curl command instead of executing request
    -output-policy(--output-policy)            # Print sample HCL policy required to execute the request
    -policy-override(--policy-override)        # Override soft-mandatory Sentinel policy failures
)

# Manage secrets, encryption keys, dynamic credentials, PKI certificates, and Vault clusters
@example "Connect to a Vault server and initialize a new encrypted data store" "vault init"
@example "Unseal (unlock) the vault, by providing one of the key shares needed to access the encrypted data store" "vault unseal <key-share-x>"
@example "Seal (lock) the Vault server, by removing the encryption key of the data store from memory" "vault seal"
export extern vault [
    ...vault-client-flags
    -help(--help -h)                           # Show Vault CLI usage help
    -version(--version -v)                     # Print Vault CLI version
]

# Read data and dynamic secrets from Vault at the given logical path
@example 'Read a value from the vault, using the generic back-end called "secret"' "vault read secret/<hello>"
@example "Read a specific field from the value" "vault read -field=<field_name> secret/<hello>"
export extern "vault read" [
    ...vault-client-flags
    mount_path: vault-path                     # Logical Vault path to read from
    ...params: vault-kv-arg                    # Optional query key=value parameters
]

# Write configuration data, secrets, or trigger actions at a Vault path
@example 'Store a new secret in the vault, using the generic back-end called "secret"' "vault write secret/<hello> value=<world>"
export extern "vault write" [
    ...vault-client-flags
    -force(-f --force)                         # Allow writing to an endpoint with no key=value parameters
    mount_path: vault-path                     # Logical Vault path to write to
    ...data: vault-kv-arg                      # Data pairs (key=value, key=@file, @payload.json, or -)
]

# Delete secrets or configuration objects at the specified Vault path
export extern "vault delete" [
    ...vault-client-flags
    mount_path: vault-path                     # Logical Vault path to delete
    ...params: vault-kv-arg                    # Optional deletion parameters
]

# List keys or sub-entries beneath a Vault path
export extern "vault list" [
    ...vault-client-flags
    mount_path: vault-path                     # Logical Vault path prefix to list
]

# Authenticate to Vault using an auth method or token and persist credentials via token helper
export extern "vault login" [
    ...vault-client-flags
    -method(--method): string@$VAULT_AUTH_METHODS | string # Authentication method type
    -path(--path): string                      # Remote mount path of the auth method
    -no-print(--no-print)                      # Do not display the resulting token after login
    -no-store(--no-store)                      # Do not persist the resulting token to the token helper
    -token-only(--token-only)                  # Output only the raw token string with no metadata table
    ...auth_args: string | vault-kv-arg        # Token string or method-specific key=value / key=@file pairs
]

# Unwrap a response-wrapped Vault cubbyhole secret using its wrapping token
export extern "vault unwrap" [
    ...vault-client-flags
    wrapping_token?: string                    # One-time wrapping token (uses current token if omitted)
]

# Run the Vault Agent daemon for auto-auth, caching, and secret templating
export extern "vault agent" [
    ...vault-client-flags
    -config(--config)*: vault-cfg-file         # Path to Vault Agent HCL/JSON configuration file
    -exit-after-auth(--exit-after-auth)        # Exit agent after a single successful authentication and sink write
    -log-file(--log-file): path                # File path for Vault Agent log rotation
    -log-format(--log-format): string@[standard json] # Log formatting mode
    -log-level(--log-level): string@$VAULT_LOG_LEVELS # Log verbosity level
    -log-rotate-bytes(--log-rotate-bytes): int # Byte size threshold before rotating log file
    -log-rotate-duration(--log-rotate-duration): string # Time interval before rotating log file
    -log-rotate-max-files(--log-rotate-max-files): int  # Maximum archived log files retained
]

# Generate sample Vault Agent configuration file
export extern "vault agent generate-config" [
    ...vault-client-flags
    -type(--type): string@[env-template file-template exec] # Agent workflow template to generate
    -exec(--exec): string                      # Child command for -type=exec
    -path(--path)*: vault-path                 # Vault secret path to template
    config_file?: path                         # Destination path for generated agent.hcl
]

# Start a Vault server instance
export extern "vault server" [
    -config(--config)*: vault-cfg-file         # Path to server configuration file or directory of .hcl/.json files
    -dev(--dev)                                # Enable in-memory unsealed development server mode (insecure)
    -dev-root-token-id(--dev-root-token-id): string # Initial root token string in -dev mode
    -dev-listen-address(--dev-listen-address): string # Bind host:port in -dev mode (default 127.0.0.1:8200)
    -dev-tls(--dev-tls)                        # Enable auto-generated local mTLS certificates in -dev mode
    -dev-plugin-dir(--dev-plugin-dir): directory # Directory of local uncataloged plugins in -dev mode
    -log-file(--log-file): path                # File path for server logs
    -log-format(--log-format): string@[standard json] # Log formatting style
    -log-level(--log-level): string@$VAULT_LOG_LEVELS # Server log verbosity level
    -recovery(--recovery)                      # Start server in recovery mode for raw storage inspection
    -exit-on-core-shutdown(--exit-on-core-shutdown) # Terminate process immediately on core shutdown
]

# Print seal status, HA cluster state, and storage type of the target Vault server
export extern "vault status" [
    ...vault-client-flags
]

# Stream live server log messages from an active Vault node
export extern "vault monitor" [
    ...vault-client-flags
    -log-level(--log-level): string@$VAULT_LOG_LEVELS # Minimum log level to stream
    -log-format(--log-format): string@[standard json] # Stream output log format
]

# Inspect runtime Vault CLI configuration details (such as active token)
export extern "vault print" []

# Print the currently stored local Vault authentication token from token helper
export extern "vault print token" [
]

# Retrieve API endpoint documentation and schema help from a running Vault server
export extern "vault path-help" [
    ...vault-client-flags
    mount_path: vault-path                     # Mount or API endpoint path to query help for
]

# Poll and record a diagnostic debug bundle from the target Vault server
export extern "vault debug" [
    ...vault-client-flags
    -compress(--compress)[=]: bool             # Compress captured debug bundle into a .tar.gz archive
    -duration(--duration): string              # Total capture duration (default 2m)
    -interval(--interval): string              # Polling interval for host/server status metrics (default 30s)
    -metrics-interval(--metrics-interval): string # Polling interval for telemetry metrics
    -output(--output): path                    # Destination archive file or directory path
    -target(--target)*: string@[config host metrics pprof replication-status server-status log] # Targets to capture
]

# Print the local Vault CLI version and build timestamp
export extern "vault version" [
    ...vault-client-flags
]

# Interact with Vault Key-Value (KV v1 and versioned KV v2) secrets engines
export extern "vault kv" []

# Read a secret and optional historical version from a KV secrets engine
export extern "vault kv get" [
    ...vault-client-flags
    -mount(--mount): string                    # KV engine mount path (e.g. -mount=secret)
    -version(--version): int                   # Historical KV v2 secret version number to retrieve
    secret_path: vault-path                    # Secret key path (or relative key name when -mount is set)
]

# Write or replace a new version of a secret in a KV secrets engine
export extern "vault kv put" [
    ...vault-client-flags
    -mount(--mount): string                    # KV engine mount path (e.g. -mount=secret)
    -cas(--cas): int                           # Expected version number for Check-And-Set write (0 = create-only)
    secret_path: vault-path                    # Secret key path
    ...data: vault-kv-arg                      # Secret data pairs (key=value, key=@file, @payload.json, or -)
]

# Partially update fields of an existing KV v2 secret via server-side merge patch
export extern "vault kv patch" [
    ...vault-client-flags
    -mount(--mount): string                    # KV v2 engine mount path
    secret_path: vault-path                    # Secret key path to patch
    ...data: vault-kv-arg                      # Updated key=value, key=@file, or @patch.json data
]

# Soft-delete the latest version (or specified versions) of a KV secret
export extern "vault kv delete" [
    ...vault-client-flags
    -mount(--mount): string                    # KV engine mount path
    -versions(--versions): list<int>           # Comma-separated KV v2 version numbers to soft-delete
    secret_path: vault-path                    # Secret key path to delete
]

# Permanently erase the underlying ciphertext for specific KV v2 secret versions
export extern "vault kv destroy" [
    ...vault-client-flags
    -mount(--mount): string                    # KV v2 engine mount path
    -versions(--versions): list<int>           # Comma-separated KV v2 version numbers to permanently destroy
    secret_path: vault-path                    # Secret key path
]

# Restore previously soft-deleted KV v2 secret versions
export extern "vault kv undelete" [
    ...vault-client-flags
    -mount(--mount): string                    # KV v2 engine mount path
    -versions(--versions): list<int>           # Comma-separated KV v2 version numbers to restore
    secret_path: vault-path                    # Secret key path
]

# List secret keys stored beneath a KV prefix
export extern "vault kv list" [
    ...vault-client-flags
    -mount(--mount): string                    # KV engine mount path
    secret_path?: vault-path                   # Secret prefix path to list
]

# Manage version retention, custom metadata, and full deletion of KV v2 secrets
export extern "vault kv metadata" []

# Read version history and custom metadata of a KV v2 secret
export extern "vault kv metadata get" [
    ...vault-client-flags
    -mount(--mount): string                    # KV v2 engine mount path
    secret_path: vault-path                    # Secret key path
]

# Configure max_versions, cas_required, delete_version_after, and custom_metadata on a KV v2 key
export extern "vault kv metadata put" [
    ...vault-client-flags
    -mount(--mount): string                    # KV v2 engine mount path
    -cas-required(--cas-required)[=]: bool     # Require Check-And-Set flag on all writes to this key
    -custom-metadata(--custom-metadata)*: vault-kv-arg # Arbitrary unencrypted key=value custom metadata
    -delete-version-after(--delete-version-after): string # Auto-deletion TTL for new versions (e.g. 30d)
    -max-versions(--max-versions): int         # Maximum historical versions kept for this secret
    secret_path: vault-path                    # Secret key path
]

# Patch custom metadata settings on an existing KV v2 secret
export extern "vault kv metadata patch" [
    ...vault-client-flags
    -mount(--mount): string                    # KV v2 engine mount path
    -cas-required(--cas-required)[=]: bool     # Require Check-And-Set on writes
    -custom-metadata(--custom-metadata)*: vault-kv-arg # Updated key=value custom metadata
    -delete-version-after(--delete-version-after): string # Auto-deletion TTL for new versions
    -max-versions(--max-versions): int         # Maximum historical versions kept
    secret_path: vault-path                    # Secret key path
]

# Delete all versions and metadata of a KV v2 secret permanently
export extern "vault kv metadata delete" [
    ...vault-client-flags
    -mount(--mount): string                    # KV v2 engine mount path
    secret_path: vault-path                    # Secret key path
]

# Roll back a KV v2 secret to an earlier historical version as a new version
export extern "vault kv rollback" [
    ...vault-client-flags
    -mount(--mount): string                    # KV v2 engine mount path
    -version(--version): int                   # Historical version number to restore as latest
    secret_path: vault-path                    # Secret key path
]

# Upgrade a KV v1 secrets mount in place to versioned KV v2
export extern "vault kv enable-versioning" [
    ...vault-client-flags
    mount_path: vault-path                     # Mounted KV v1 path to upgrade (e.g. secret/)
]

# Export KV secrets recursively
export extern "vault kv export" [
    ...vault-client-flags
    mount_path: vault-path                     # KV mount or prefix path to export
]

# Enable, disable, move, tune, and list Vault secrets engines
export extern "vault secrets" []

# Enable a new secrets engine at a mount path
export extern "vault secrets enable" [
    ...vault-client-flags
    -path(--path): string                      # Mount path for the secrets engine (defaults to engine name)
    -description(--description): string        # Human-friendly description of the mount
    -default-lease-ttl(--default-lease-ttl): string # Default lease duration for issued credentials
    -max-lease-ttl(--max-lease-ttl): string    # Maximum lease duration for issued credentials
    -version(--version): int@[1 2]             # KV engine version when enabling kv
    -local(--local)                            # Mark mount as cluster-local (not replicated across PR)
    -seal-wrap(--seal-wrap)                    # Enable extra FIPS seal wrapping on storage entries
    engine_type: string@$VAULT_SECRETS_ENGINES | string # Secrets engine plugin name (e.g. kv-v2, pki, transit)
]

# Disable the secrets engine mounted at a path and revoke all its leases
export extern "vault secrets disable" [
    ...vault-client-flags
    mount_path: vault-path                     # Mount path of secrets engine to disable
]

# List all enabled secrets engines in the target namespace
export extern "vault secrets list" [
    ...vault-client-flags
    -detailed(--detailed)                      # Display detailed mount configuration, UUIDs, and TTLs
]

# Remount an existing secrets engine to a new path
export extern "vault secrets move" [
    ...vault-client-flags
    source_mount: vault-path                   # Current mount path
    destination_mount: vault-path              # New mount path
]

# Tune lease TTLs, audit headers, and visibility for an existing secrets mount
export extern "vault secrets tune" [
    ...vault-client-flags
    -default-lease-ttl(--default-lease-ttl): string # Default lease TTL
    -max-lease-ttl(--max-lease-ttl): string    # Maximum lease TTL
    -description(--description): string        # Updated mount description
    -listing-visibility(--listing-visibility): string@[hidden unauth] # Mount UI/unauth visibility
    -passthrough-request-headers(--passthrough-request-headers)*: string # Headers forwarded to plugin
    -allowed-response-headers(--allowed-response-headers)*: string # Headers plugin may return
    mount_path: vault-path                     # Mount path to tune
]

# Enable, disable, tune, and list Vault authentication methods
@example "Authenticate the CLI client against the Vault server, using an authentication token" "vault auth <authentication_token>"
export extern "vault auth" []

# Enable an authentication method plugin
export extern "vault auth enable" [
    ...vault-client-flags
    -path(--path): string                      # Mount path under auth/ (defaults to method type)
    -description(--description): string        # Human-friendly description
    -default-lease-ttl(--default-lease-ttl): string # Default token TTL issued by this auth mount
    -max-lease-ttl(--max-lease-ttl): string    # Maximum token TTL issued by this auth mount
    -local(--local)                            # Mark auth mount as local-only
    method_type: string@$VAULT_AUTH_METHODS | string # Auth method name (e.g. oidc, kubernetes, approle)
]

# Disable an enabled authentication method and revoke tokens issued through it
export extern "vault auth disable" [
    ...vault-client-flags
    auth_path: string                          # Mounted auth path (e.g. userpass/ or github/)
]

# Display CLI login usage help for a specific mounted auth method
export extern "vault auth help" [
    ...vault-client-flags
    auth_path: string@$VAULT_AUTH_METHODS | string # Auth method type or mount path
]

# List all enabled authentication methods
export extern "vault auth list" [
    ...vault-client-flags
    -detailed(--detailed)                      # Include full tuning configuration, accessor IDs, and TTLs
]

# Move an existing authentication method mount to a new path
export extern "vault auth move" [
    ...vault-client-flags
    source_path: string                        # Source auth mount path
    destination_path: string                   # Destination auth mount path
]

# Tune token TTLs, type, and header passthrough for a mounted auth method
export extern "vault auth tune" [
    ...vault-client-flags
    -default-lease-ttl(--default-lease-ttl): string # Default token lease TTL
    -max-lease-ttl(--max-lease-ttl): string    # Maximum token lease TTL
    -description(--description): string        # Updated mount description
    -listing-visibility(--listing-visibility): string@[hidden unauth] # UI login tab visibility
    -token-type(--token-type): string@[default-service default-batch service batch] # Issued token type
    auth_path: string                          # Auth mount path to tune
]

# Create, inspect, renew, revoke, and check capabilities of Vault tokens
export extern "vault token" []

# Query allowed ACL capabilities of a token on one or more Vault paths
export extern "vault token capabilities" [
    ...vault-client-flags
    token_or_path: string                      # Token string (when followed by paths) or path (for self token)
    ...paths: vault-path                       # Additional Vault paths to check capabilities against
]

# Create a new service or batch Vault authentication token
export extern "vault token create" [
    ...vault-client-flags
    -id(--id): string                          # Explicit token ID string (requires root privileges)
    -display-name(--display-name): string      # Display name label attached to token audit entries
    -ttl(--ttl): string                        # Initial lease TTL duration for token
    -explicit-max-ttl(--explicit-max-ttl): string # Hard maximum lifetime ceiling for token
    -period(--period): string                  # Periodic token renewal interval
    -renewable(--renewable)[=]: bool           # Allow token lease to be renewed before expiration
    -orphan(--orphan)                          # Create token without a parent token
    -no-default-policy(--no-default-policy)    # Omit the built-in 'default' policy from token
    -policy(--policy)*: vault-policy           # Attach named Vault ACL policy to token
    -role(--role): string                      # Create token against a pre-configured token role
    -type(--type): string@[service batch]      # Token architecture (stateful service or lightweight batch)
    -use-limit(--use-limit): int               # Maximum number of API requests token may authenticate
    -metadata(--metadata)*: vault-kv-arg       # Arbitrary key=value audit metadata attached to token
]

# Display metadata, policies, and remaining TTL for a Vault token
export extern "vault token lookup" [
    ...vault-client-flags
    -accessor(--accessor)                      # Treat positional identifier as a token accessor rather than ID
    token?: string                             # Token ID or accessor (defaults to current client token)
]

# Renew a renewable Vault token's lease duration
export extern "vault token renew" [
    ...vault-client-flags
    -accessor(--accessor)                      # Renew token by its accessor ID
    -increment(--increment): string            # Requested lease duration increment (e.g. 1h)
    token?: string                             # Token ID or accessor (defaults to current client token)
]

# Revoke one or more Vault tokens and optionally their child tokens/leases
export extern "vault token revoke" [
    ...vault-client-flags
    -accessor(--accessor)                      # Revoke token using its accessor ID
    -mode(--mode): string@[orphan path]        # Revocation mode (orphan keeps children; path revokes prefix)
    -self(--self)                              # Revoke the currently authenticated client token
    token?: string                             # Token ID, accessor, or auth prefix path
]

# Write, read, format, list, and delete Vault ACL policies
export extern "vault policy" []

# Delete an ACL policy from Vault
export extern "vault policy delete" [
    ...vault-client-flags
    name: vault-policy                         # Name of the ACL policy to delete
]

# Format local Vault HCL policy files to canonical indentation and style
export extern "vault policy fmt" [
    policy_file: path                          # Local .hcl policy file to format in place
]

# List all ACL policies configured in the active Vault namespace
export extern "vault policy list" [
    ...vault-client-flags
]

# Print the HCL rules of a named ACL policy stored in Vault
export extern "vault policy read" [
    ...vault-client-flags
    name: vault-policy                         # Name of the ACL policy to read
]

# Upload or update a named ACL policy in Vault from a file or stdin
export extern "vault policy write" [
    ...vault-client-flags
    name: vault-policy                         # Name of the ACL policy to create or update
    policy_source: path | string@["-"]         # Path to .hcl policy file or - for standard input
]

# Inspect, renew, and revoke dynamic secret leases
export extern "vault lease" []

# Look up metadata and expiration time of an active dynamic secret lease
export extern "vault lease lookup" [
    ...vault-client-flags
    lease_id: string                           # Full lease ID (e.g. database/creds/readonly/abcd...)
]

# Extend the validity TTL of a renewable dynamic secret lease
export extern "vault lease renew" [
    ...vault-client-flags
    -increment(--increment): int               # Requested lease extension in seconds
    lease_id: string                           # Full lease ID to renew
]

# Immediately revoke a lease or an entire prefix of dynamic secret leases
export extern "vault lease revoke" [
    ...vault-client-flags
    -force(-f --force)                         # Force lease removal from Vault even if backend revocation fails
    -prefix(--prefix)                          # Revoke all leases matching the given path prefix
    -sync(--sync)                              # Wait synchronously until revocation completes
    lease_id: string                           # Lease ID or path prefix (with -prefix)
]

# Cluster initialization, unsealing, root generation, Raft management, and key rotation
export extern "vault operator" []

# Run offline pre-flight diagnostics against a Vault server configuration file
export extern "vault operator diagnose" [
    -config(--config)*: vault-cfg-file         # Server HCL/JSON configuration files to diagnose
    -skip(--skip)*: string@[listener storage]  # Diagnostic phases to bypass
]

# Generate a new root token via Shamir unseal quorum or recovery keys
export extern "vault operator generate-root" [
    ...vault-client-flags
    -init(--init)                              # Initialize a new root token generation attempt
    -cancel(--cancel)                          # Abort an in-progress root generation attempt
    -status(--status)                          # Check progress of current root generation quorum
    -decode(--decode): string                  # Decode an encoded root token using the one-time OTP
    -otp(--otp): string                        # One-time pad used to XOR-encode the new root token
    -generate-otp(--generate-otp)              # Print a freshly generated random OTP and exit
    -pgp-key(--pgp-key): path | string         # PGP public key file or Keybase user to encrypt root token
    -nonce(--nonce): string                    # Operation nonce for submitting unseal key share
    unseal_key?: string                        # Shamir unseal or recovery key share
]

# Initialize a brand-new Vault server storage backend and generate key shares
export extern "vault operator init" [
    ...vault-client-flags
    -key-shares(--key-shares): int             # Number of Shamir unseal key shares to split master key into
    -key-threshold(--key-threshold): int       # Minimum key shares required to reconstruct master key
    -pgp-keys(--pgp-keys): list<string>        # Comma-separated PGP key files or Keybase usernames
    -root-token-pgp-key(--root-token-pgp-key): path | string # PGP key used to encrypt initial root token
    -recovery-shares(--recovery-shares): int   # Number of recovery key shares (when auto-unseal is active)
    -recovery-threshold(--recovery-threshold): int # Minimum recovery shares required for quorum
    -recovery-pgp-keys(--recovery-pgp-keys): list<string> # PGP keys for recovery shares
    -status(--status)                          # Print current initialization status without modifying server
]

# Report encryption key term, installation time, and encryption count
export extern "vault operator key-status" [
    ...vault-client-flags
]

# List HA cluster nodes and their active/standby status
export extern "vault operator members" [
    ...vault-client-flags
]

# Copy encrypted Vault storage data offline between two storage backends
export extern "vault operator migrate" [
    -config(--config): vault-cfg-file          # Migration HCL file defining storage_source and storage_destination
    -reset(--reset)                            # Delete existing migration cluster lock before starting
    -start(--start): string                    # Resume lexicographical scan starting at key prefix
]

# Manage Vault Integrated Storage (Raft) snapshots, peers, and autopilot
export extern "vault operator raft" []

# Join the target Vault node to an Integrated Storage Raft cluster
export extern "vault operator raft join" [
    ...vault-client-flags
    -auto-join(--auto-join): string            # Cloud go-discover auto-join configuration string
    -auto-join-scheme(--auto-join-scheme): string@[http https] # URL scheme for cloud auto-join peers
    -auto-join-port(--auto-join-port): int     # Port for cloud auto-join peers
    -leader-ca-cert(--leader-ca-cert): string  # PEM CA certificate or @file for leader TLS
    -leader-client-cert(--leader-client-cert): string # PEM client certificate or @file
    -leader-client-key(--leader-client-key): string   # PEM client key or @file
    -non-voter(--non-voter)                    # Join node as read-only non-voting Raft replica
    -retry(--retry)                            # Continuously retry joining until leader responds
    leader_api_addr?: string                   # HTTP/HTTPS API URL of an existing Raft cluster node
]

# List peers in the Integrated Storage Raft quorum
export extern "vault operator raft list-peers" [
    ...vault-client-flags
]

# Eject a node from the Integrated Storage Raft cluster
export extern "vault operator raft remove-peer" [
    ...vault-client-flags
    server_id: string                          # Node ID of the Raft peer to remove
]

# Save and restore atomic Integrated Storage Raft snapshots
export extern "vault operator raft snapshot" []

# Save an atomic Integrated Storage Raft snapshot to a local file
export extern "vault operator raft snapshot save" [
    ...vault-client-flags
    snapshot_file: path                        # Output file path for saved Raft .snap archive
]

# Restore an Integrated Storage Raft snapshot onto the cluster
export extern "vault operator raft snapshot restore" [
    ...vault-client-flags
    -force(--force)                            # Bypass seal/unseal key consistency checks when restoring
    snapshot_file: path                        # Snapshot .snap archive file to restore
]

# Inspect or modify Raft Autopilot configuration and state
export extern "vault operator raft autopilot" [
    ...vault-client-flags
    ...args: string                            # Autopilot subcommand (get-config, set-config, state)
]

# Re-generate Shamir unseal or recovery key shares with new share/threshold counts
export extern "vault operator rekey" [
    ...vault-client-flags
    -init(--init)                              # Start a new rekeying operation
    -cancel(--cancel)                          # Cancel an active rekeying operation
    -status(--status)                          # Query status of active rekeying operation
    -target(--target): string@[barrier recovery] # Key ring to rekey (barrier or auto-unseal recovery)
    -key-shares(--key-shares): int             # New total number of key shares
    -key-threshold(--key-threshold): int       # New quorum threshold of key shares
    -pgp-keys(--pgp-keys): list<string>        # Comma-separated PGP public keys to encrypt new shares
    -backup(--backup)                          # Store PGP-encrypted backup shares inside Vault storage
    -verify(--verify)                          # Require verification of newly generated shares before committing
    -nonce(--nonce): string                    # Operation nonce
    unseal_key?: string                        # Existing unseal or recovery key share
]

# Rotate Vault's internal keyring encryption key without downtime
export extern "vault operator rotate" [
    ...vault-client-flags
]

# Immediately seal the target Vault node, zeroing master keys in memory
export extern "vault operator seal" [
    ...vault-client-flags
]

# Force the active HA leader Vault node to step down and trigger election
export extern "vault operator step-down" [
    ...vault-client-flags
]

# Submit a Shamir unseal key share to unseal a sealed Vault node
export extern "vault operator unseal" [
    ...vault-client-flags
    -reset(--reset)                            # Discard any previously submitted partial unseal key shares
    -migrate(--migrate)                        # Migrate node seal configuration between Shamir and auto-unseal
    unseal_key?: string                        # Unseal key share (prompts securely if omitted)
]

# Query client count and API usage telemetry metrics
export extern "vault operator usage" [
    ...vault-client-flags
    -start(--start): string                    # Start timestamp (RFC3339 or YYYY-MM-DD)
    -end(--end): string                        # End timestamp (RFC3339 or YYYY-MM-DD)
]

# Manage Vault Enterprise tenant namespaces
export extern "vault namespace" []

# Create a new child namespace
export extern "vault namespace create" [
    ...vault-client-flags
    -custom-metadata(--custom-metadata)*: vault-kv-arg # Attach key=value custom metadata to namespace
    child_namespace: string                    # Relative path of new child namespace
]

# Delete an existing child namespace
export extern "vault namespace delete" [
    ...vault-client-flags
    child_namespace: string                    # Relative path of child namespace to delete
]

# List child namespaces under the active namespace
export extern "vault namespace list" [
    ...vault-client-flags
    -detailed(--detailed)                      # Display namespace UUIDs, custom metadata, and lock status
]

# Inspect metadata of a specific child namespace
export extern "vault namespace lookup" [
    ...vault-client-flags
    child_namespace: string                    # Child namespace name to inspect
]

# Patch custom metadata on an existing child namespace
export extern "vault namespace patch" [
    ...vault-client-flags
    -custom-metadata(--custom-metadata)*: vault-kv-arg # Updated key=value custom metadata
    child_namespace: string                    # Child namespace name to patch
]

# Lock API access to a namespace or subtree (producing an unlock key)
export extern "vault namespace lock" [
    ...vault-client-flags
    child_namespace?: string                   # Optional child namespace to lock (locks active if omitted)
]

# Unlock a previously locked namespace using its unlock key
export extern "vault namespace unlock" [
    ...vault-client-flags
    -unlock-key(--unlock-key): string          # Unlock key returned when namespace was locked
    child_namespace?: string                   # Optional child namespace to unlock
]

# PKI Certificate Authority verification, health-check, and issuer management helpers
export extern "vault pki" []

# Run automated CA validity, CRL, AIA, and security posture checks against a PKI mount
export extern "vault pki health-check" [
    ...vault-client-flags
    -health-check-file(--health-check-file): path # Optional HCL/JSON health-check rule configuration
    -return-indicator(--return-indicator): string@[default informational warning critical] # Exit code severity threshold
    -list(--list)                              # List available PKI health checks without executing them
    pki_mount: vault-path                      # Target PKI secrets engine mount path
]

# Verify whether one PKI issuer signed another PKI issuer or certificate
export extern "vault pki verify-sign" [
    ...vault-client-flags
    parent_issuer: string                      # Potential parent CA mount/issuer reference
    child_issuer: string                       # Potential child CA mount/issuer reference
]

# List intermediate PKI mounts/issuers issued by a given parent Root CA
export extern "vault pki list-intermediates" [
    ...vault-client-flags
    parent_issuer: string                      # Parent Root CA mount/issuer reference
]

# Re-issue an existing certificate pool under a newly rotated PKI issuer
export extern "vault pki reissue" [
    ...vault-client-flags
    -type(--type): string@[existing templated] # Reissuance strategy
    parent_issuer: string                      # Signing PKI issuer reference
    existing_cert: string                      # Existing certificate reference
    desired_mount: vault-path                  # Target PKI mount path
]

# Initiate SSH connections using dynamic Vault OTPs or signed SSH client certificates
export extern "vault ssh" [
    ...vault-client-flags
    -role(--role): string                      # Vault SSH engine role used to issue credentials
    -mode(--mode): string@[ca otp dynamic]     # SSH credential mechanism (ca, otp, dynamic)
    -mount-point(--mount-point): string        # Mount path of SSH secrets engine (default: ssh/)
    -no-exec(--no-exec)                        # Print generated credentials without launching ssh binary
    -strict-host-key-checking(--strict-host-key-checking): string@[ask yes no] # OpenSSH StrictHostKeyChecking value
    -user-known-hosts-file(--user-known-hosts-file): path # Path to known_hosts file passed to ssh
    -public-key-path(--public-key-path): path  # Local SSH public key file to sign in -mode=ca
    -private-key-path(--private-key-path): path # Local SSH private key file for ssh session
    -host-key-mount-point(--host-key-mount-point): string # SSH CA mount verifying remote host certificates
    -host-key-hostnames(--host-key-hostnames): string # Allowed hostnames for host certificate verification
    user_at_host: [user: string "@" host: string@hosts | string] | string # Target username@hostname
    ...ssh_args: string                        # Extra flags or remote command passed to ssh
]

# Manage Transit cryptographic keys and import key material
export extern "vault transit" []

# Wrap and import external cryptographic key material into a new Transit key
export extern "vault transit import" [
    ...vault-client-flags
    -hash-function(--hash-function): string@[SHA1 SHA256 SHA384 SHA512] # RSA-OAEP hash algorithm
    -type(--type): string@[aes128-gcm96 aes256-gcm96 chacha20-poly1305 ed25519 ecdsa-p256 ecdsa-p384 ecdsa-p521 rsa-2048 rsa-3072 rsa-4096] # Key algorithm
    transit_path: vault-path                   # Target transit/keys/<name> import endpoint
    key_material: string | path                # Base64 key or @keyfile path to wrap and import
    ...params: vault-kv-arg                    # Additional Transit key creation parameters
]

# Wrap and import a new key version into an existing Transit key
export extern "vault transit import-version" [
    ...vault-client-flags
    -hash-function(--hash-function): string@[SHA1 SHA256 SHA384 SHA512] # RSA-OAEP hash algorithm
    transit_path: vault-path                   # Target transit/keys/<name> import-version endpoint
    key_material: string | path                # Base64 key or @keyfile path
]

# Register, inspect, list, reload, and deregister external Vault plugins
export extern "vault plugin" []

# Remove a plugin entry from the Vault plugin catalog
export extern "vault plugin deregister" [
    ...vault-client-flags
    -version(--version): string                # Specific semantic version of plugin to deregister
    plugin_type: string@[auth database secret] # Plugin category
    name: string                               # Registered plugin name
]

# Display SHA256 digest, command, args, and builtin status of a cataloged plugin
export extern "vault plugin info" [
    ...vault-client-flags
    -version(--version): string                # Specific plugin version to inspect
    plugin_type: string@[auth database secret] # Plugin category
    name: string                               # Registered plugin name
]

# List all plugins available in the Vault plugin catalog
export extern "vault plugin list" [
    ...vault-client-flags
    -detailed(--detailed)                      # Include plugin versions, deprecation state, and SHA256 hashes
    plugin_type?: string@[auth database secret] # Optional plugin category filter
]

# Register a custom external plugin binary and SHA256 checksum into the Vault catalog
export extern "vault plugin register" [
    ...vault-client-flags
    -args(--args)*: string                     # Command-line argument passed when spawning plugin binary
    -command(--command): string                # Executable filename inside plugin_directory (defaults to plugin name)
    -env(--env)*: vault-kv-arg                 # Environment variable key=value passed to plugin process
    -sha256(--sha256): string                  # Hex-encoded SHA256 digest of the plugin executable
    -version(--version): string                # Semantic version tag to register (e.g. v1.2.0)
    plugin_type: string@[auth database secret] # Plugin category
    name: string                               # Name to register plugin under
]

# Trigger a live reload of running plugin backend instances across the cluster
export extern "vault plugin reload" [
    ...vault-client-flags
    -plugin(--plugin): string                  # Reload all mounts backed by named catalog plugin
    -mounts(--mounts)*: vault-path             # Reload specific mount paths
    -scope(--scope): string@[global]           # Set reload scope across replicated clusters
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
