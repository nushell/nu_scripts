# Completions for HashiCorp Consul CLI (service discovery, service mesh, KV store, ACLs, and Raft operations)

const CONSUL_LOG_LEVELS = {
    options: {case_sensitive: false}
    completions: {
        trace: "Extremely verbose trace diagnostics"
        debug: "Detailed internal debugging logs"
        info: "Standard operational log messages"
        warn: "Warning and error messages"
        err: "Error messages only"
        error: "Error messages only"
    }
}

const CONSUL_WATCH_TYPES = {
    key: "Watch a single specific key in the Consul KV store"
    keyprefix: "Watch a prefix of keys in the Consul KV store"
    services: "Watch the catalog list of available services"
    nodes: "Watch the catalog list of registered nodes"
    service: "Watch instances of a specific service"
    checks: "Watch health checks in a given state or for a service"
    event: "Watch custom user events fired via consul event"
}

const CONSUL_CONFIG_KINDS = {
    service-defaults: "Global default protocol and mesh settings for a service"
    proxy-defaults: "Global default Sidecar Envoy proxy settings"
    service-router: "L7 HTTP/gRPC traffic routing rules for a service"
    service-splitter: "L7 weighted traffic splitting across service subsets"
    service-resolver: "Service subset and failover resolution definitions"
    ingress-gateway: "External traffic entry rules into the Consul service mesh"
    terminating-gateway: "Mesh egress rules to external non-mesh destinations"
    service-intentions: "Service-to-service L4/L7 authorization intentions"
    exported-services: "Services exported across admin partitions or cluster peers"
    sameness-group: "Failover and peer grouping across partitions/peers"
    mesh: "Mesh-wide TLS, peering, and transparent proxy configuration"
    api-gateway: "Consul API Gateway listeners and TLS certificates"
    http-route: "HTTP routing rules bound to a Consul API Gateway"
    tcp-route: "TCP routing rules bound to a Consul API Gateway"
    inline-certificate: "Inline TLS certificate for API Gateway listeners"
    jwt-provider: "JWT identity provider configuration for L7 intentions"
}

# Parse Consul service names from local *.hcl and *.json configuration files
def consul-services []: nothing -> table<svc_name: string, description: string> {
    let hcl_files = (try { glob *.hcl } catch { [] })
    let from_hcl = ($hcl_files | each {|f|
        let base = ($f | path basename)
        let lines = (try { open --raw $f | lines } catch { [] })
        let named = ($lines
            | parse --regex '^\s*(?:name|Name)\s*=\s*"(?<sname>[A-Za-z0-9._-]+)"'
            | each {|r| {svc_name: $r.sname, description: $"Service/Config entry [($base)]"} })
        $named
    } | flatten)

    let json_files = (try { glob *.json } catch { [] })
    let from_json = ($json_files | each {|f|
        let base = ($f | path basename)
        try {
            let doc = (open --raw $f | from json)
            let s1 = (if ($doc.service?.name? | default "") != "" {
                [{svc_name: $doc.service.name, description: $"Service definition [($base)]"}]
            } else { [] })
            let s2 = ($doc.services? | default [] | each {|s|
                if ($s.name? | default "") != "" {
                    {svc_name: $s.name, description: $"Service definition [($base)]"}
                } else { null }
            } | compact)
            $s1 | append $s2
        } catch { [] }
    } | flatten)

    $from_hcl | append $from_json | uniq-by svc_name
}

# Parse Consul datacenter names from local *.hcl and *.json agent configuration files
def consul-datacenters []: nothing -> table<dc_name: string, description: string> {
    let files = ((try { glob *.hcl } catch { [] }) | append (try { glob *.json } catch { [] }))
    $files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '(?:datacenter|primary_datacenter)"?\s*[:=]\s*"(?<dc>[A-Za-z0-9._-]+)"'
            | each {|r| {dc_name: $r.dc, description: $"Configured datacenter [($base)]"} }
        } catch { [] }
    } | flatten | uniq-by dc_name
}

# Parse KV key paths from local KV export *.json files and ACL/watch *.hcl files
def consul-kv-keys []: nothing -> table<kv_key: string, description: string> {
    let hcl_files = (try { glob *.hcl } catch { [] })
    let from_hcl = ($hcl_files | each {|f|
        let base = ($f | path basename)
        try {
            open --raw $f
            | lines
            | parse --regex '^\s*(?:key|key_prefix)\s+"(?<kpath>[^"]+)"'
            | each {|r| {kv_key: $r.kpath, description: $"KV path [($base)]"} }
        } catch { [] }
    } | flatten)

    let json_files = (try { glob *.json } catch { [] })
    let from_json = ($json_files | each {|f|
        let base = ($f | path basename)
        try {
            let parsed = (open --raw $f | from json)
            if ($parsed | describe | str starts-with "table") or ($parsed | describe | str starts-with "list") {
                $parsed | each {|item|
                    if ($item.key? | default "") != "" {
                        {kv_key: $item.key, description: $"Exported KV entry [($base)]"}
                    } else { null }
                } | compact
            } else { [] }
        } catch { [] }
    } | flatten)

    $from_hcl | append $from_json | uniq-by kv_key
}

# Discover Consul *.hcl and *.json config/service/policy files
@refresh 10sec
def consul-config-files []: nothing -> table<cfg_file: string, description: string> {
    let files = ((try { glob *.hcl } catch { [] }) | append (try { glob *.json } catch { [] }))
    $files | each {|f|
        {cfg_file: ($f | path basename), description: "Consul HCL/JSON configuration file"}
    } | uniq-by cfg_file
}

type consul-svc = string@consul-services.svc_name | string
type consul-dc = string@consul-datacenters.dc_name | string
type consul-kv-path = string@consul-kv-keys.kv_key | string
type consul-cfg-path = string@consul-config-files.cfg_file | path
type consul-node-meta = [key: string ":" value: text]
type consul-pair = [key: string "=" value: text]

# Consul HTTP API connection, authentication, TLS, and tenancy flags
type consul-http-flags = (
    -http-addr(--http-addr): string            # Address and port of the Consul HTTP agent (e.g. http://127.0.0.1:8500)
    -token(--token): string                    # ACL token to use for authenticating API requests
    -token-file(--token-file): path            # File containing the Consul ACL secret token
    -datacenter(--datacenter): consul-dc       # Target Consul datacenter name overriding agent default
    -namespace(--namespace): string            # Consul Enterprise namespace for scoped requests
    -partition(--partition): string            # Consul Enterprise admin partition for scoped requests
    -ca-file(--ca-file): path                  # Path to PEM-encoded CA certificate file for TLS verification
    -ca-path(--ca-path): directory             # Path to directory of PEM-encoded CA certificates
    -client-cert(--client-cert): path          # Path to PEM-encoded client TLS certificate
    -client-key(--client-key): path            # Path to PEM-encoded client TLS private key
    -tls-server-name(--tls-server-name): string # Server name to use as SNI host during TLS handshake
    -stale(--stale)                            # Permit any Consul server (non-leader) to service stale reads
)

# Service networking, discovery, mesh, and distributed key-value store CLI
@example "Display help" "consul --help"
@example "Display help for a subcommand" "consul <subcommand> --help"
@example "Display version" "consul --version"
export extern consul [
    ...consul-http-flags
    -help(--help -h)                           # Show Consul CLI usage help
    -version(--version -v)                     # Print Consul version
]

# Run a Consul server or client agent process
export extern "consul agent" [
    -advertise(--advertise): string            # Set the advertise address to other nodes in the cluster
    -advertise-wan(--advertise-wan): string    # Set the WAN advertise address for cross-datacenter federation
    -bind(--bind): string                      # Address to bind internal cluster communications to
    -bootstrap(--bootstrap)                    # Set single-server bootstrap mode
    -bootstrap-expect(--bootstrap-expect): int # Expected number of servers before bootstrapping Raft cluster
    -client(--client): string                  # Interface address to bind client APIs (HTTP, DNS, gRPC)
    -config-dir(--config-dir)*: directory      # Directory of .hcl or .json agent configuration files to load
    -config-file(--config-file)*: consul-cfg-path # Specific configuration file to load
    -config-format(--config-format): string@[hcl json] # Force configuration file parser format
    -data-dir(--data-dir): directory           # Directory for agent state storage
    -datacenter(--datacenter): consul-dc       # Datacenter name this agent belongs to
    -dev(--dev)                                # Start standalone in-memory development server mode
    -domain(--domain): string                  # DNS domain for Consul queries (default: consul.)
    -encrypt(--encrypt): string                # Base64 gossip encryption key (from consul keygen)
    -hcl(--hcl)*: string                       # Inline HCL configuration snippet appended to agent config
    -join(--join)*: string                     # Address of another agent to join on startup
    -retry-join(--retry-join)*: string         # Address or cloud auto-join tag of agent to retry joining
    -log-file(--log-file): path                # Write agent logs to specified file path
    -log-json(--log-json)                      # Output logs in structured JSON format
    -log-level(--log-level): string@$CONSUL_LOG_LEVELS # Log verbosity level
    -node(--node): string                      # Name of this node within the cluster
    -node-meta(--node-meta)*: consul-node-meta   # Arbitrary node metadata key:value pair
    -pid-file(--pid-file): path                # File path to store agent PID
    -rejoin(--rejoin)                          # Ignore previous leave and attempt to rejoin cluster on startup
    -server(--server)                          # Switch agent into Raft server mode
    -ui(--ui)                                  # Enable the built-in Consul web UI
    -ui-content-path(--ui-content-path): string # Prefix path where the Consul web UI is served
]

# Tell the running Consul agent to join one or more cluster peer addresses
export extern "consul join" [
    ...consul-http-flags
    -wan(--wan)                                # Attempt to join over the WAN pool (server mode)
    ...addrs: string                           # One or more IP addresses or host:port peers to join
]

# Gracefully leave the Consul cluster and shut down the local agent
export extern "consul leave" [
    ...consul-http-flags
]

# Forcefully eject a failed or left member node from the Consul cluster
export extern "consul force-leave" [
    ...consul-http-flags
    -prune(--prune)                            # Immediately remove the node from member list instead of left state
    -wan(--wan)                                # Target a node in the WAN gossip pool
    node: string                               # Name of the Consul node to remove
]

# List cluster members known to the running Consul agent via Serf gossip
export extern "consul members" [
    ...consul-http-flags
    -detailed(--detailed)                      # Show detailed tags and metadata for each member
    -rpc-addr(--rpc-addr): string              # Deprecated RPC address
    -service(--service): string                # Filter output to nodes matching service regex
    -status(--status): string                  # Filter members whose status matches regex (alive, left, failed)
    -wan(--wan)                                # List servers in the WAN gossip pool
]

# Display low-level debugging and Raft/Serf runtime statistics from the local agent
export extern "consul info" [
    ...consul-http-flags
]

# Stream live log lines from a running Consul agent
export extern "consul monitor" [
    ...consul-http-flags
    -log-level(--log-level): string@$CONSUL_LOG_LEVELS # Minimum log verbosity level to stream
    -log-json(--log-json)                      # Stream log lines formatted as JSON
]

# Trigger a configuration reload on the running Consul agent
export extern "consul reload" [
    ...consul-http-flags
]

# Enable or disable node or service maintenance mode
export extern "consul maint" [
    ...consul-http-flags
    (-enable(--enable) | -disable(--disable))? # Enable or disable maintenance mode
    -reason(--reason): string                  # Human-readable explanation for maintenance window
    -service(--service): consul-svc            # Scope maintenance mode to a specific service ID
]

# Fire a custom user event across the Consul gossip layer
export extern "consul event" [
    ...consul-http-flags
    -name(--name): string                      # Name of the custom event to fire
    -node(--node): string                      # Regular expression filtering recipient nodes
    -service(--service): consul-svc            # Regular expression filtering nodes running service
    -tag(--tag): string                        # Regular expression filtering service tags (requires -service)
    ...payload: string                         # Optional event payload string
]

# Execute a command remotely across Consul nodes via the remote exec mechanism
export extern "consul exec" [
    ...consul-http-flags
    -node(--node): string                      # Regular expression filtering target nodes
    -service(--service): consul-svc            # Regular expression filtering nodes advertising service
    -tag(--tag): string                        # Regular expression filtering service tag
    -prefix(--prefix): consul-kv-path          # KV prefix used to coordinate remote exec job data
    -shell(--shell)[=]: bool                   # Wrap command execution inside a subshell
    -wait(--wait): string                      # Quiet period duration to wait before considering job done
    -wait-repl(--wait-repl): string            # Duration to wait for event replication
    -verbose(--verbose)                        # Print verbose remote execution status updates
    ...cmd: string                             # Command to execute across target nodes (or - for stdin)
]

# Generate a new random 32-byte gossip encryption key
export extern "consul keygen" [
]

# Examine and modify Serf gossip symmetrical encryption keys
export extern "consul keyring" [
    ...consul-http-flags
    -install(--install): string                # Install a new encryption key into the cluster keyring
    -use(--use): string                        # Promote an installed key to become the primary gossip key
    -remove(--remove): string                  # Remove an unused secondary encryption key from cluster
    -list(--list)                              # List all gossip keys currently installed across the cluster
    -local-only(--local-only)                  # Query keyring only on the connected local agent
    -relay-factor(--relay-factor): int         # Number of duplicate nodes to relay gossip responses (0-5)
    -wan(--wan)                                # Operate on the WAN server gossip keyring
]

# Acquire a distributed lock or semaphore in Consul KV and execute a child command
export extern "consul lock" [
    ...consul-http-flags
    -child-exit-code(--child-exit-code)        # Exit 2 if child command fails vs 1 on lock error
    -monitor-retry(--monitor-retry): int       # Retries if Consul becomes unreachable while holding lock
    -n(--n): int                               # Maximum concurrent semaphore holders (default 1 = exclusive lock)
    -name(--name): string                      # Optional session name associated with the lock
    -pass-stdin(--pass-stdin)                  # Forward stdin into the locked child process
    -shell(--shell)[=]: bool                   # Run child command inside a shell
    -timeout(--timeout): string                # Maximum wait time to acquire the lock before failing
    -verbose(--verbose)                        # Enable verbose lock acquisition diagnostics
    prefix: consul-kv-path                     # Consul KV key or semaphore prefix
    ...cmd: string@command                     # Child command and arguments executed while holding lock
]

# Estimate network round-trip time between two Consul nodes using network coordinates
export extern "consul rtt" [
    ...consul-http-flags
    -wan(--wan)                                # Use WAN coordinates instead of LAN coordinates
    node1: string                              # First node (or datacenter.node with -wan)
    node2?: string                             # Optional second node (defaults to connected agent's node)
]

# Verify syntax and schema of Consul configuration files or directories
export extern "consul validate" [
    -config-format(--config-format): string@[json hcl] # Configuration file format when validating single files
    -quiet(--quiet)                            # Suppress output when validation succeeds
    ...paths: consul-cfg-path                  # Configuration files or directories to validate
]

# Print the Consul CLI version and supported protocol versions
export extern "consul version" [
    -format(--format): string@[pretty json]    # Format version information as pretty text or JSON
]

# Watch for changes to Consul views (KV, services, nodes, checks, events) and invoke a handler
export extern "consul watch" [
    ...consul-http-flags
    -type(--type): string@$CONSUL_WATCH_TYPES  # Watch view type
    -key(--key): consul-kv-path                # Specific KV key to monitor (for -type=key)
    -prefix(--prefix): consul-kv-path          # KV prefix to monitor (for -type=keyprefix)
    -service(--service): consul-svc            # Service name to monitor (for -type=service or checks)
    -tag(--tag)*: string                       # Filter service instances by tag
    -passingonly(--passingonly)[=]: bool       # Only include healthy passing service instances
    -state(--state): string@[any passing warning critical] # Filter health checks by status
    -name(--name): string                      # Filter custom events by event name
    -shell(--shell)[=]: bool                   # Run handler inside a shell
    ...handler: string@command                 # Optional handler command receiving JSON view updates on stdin
]

# Interact with Consul's hierarchical key-value store
export extern "consul kv" []

# Retrieve values or metadata from the Consul KV store
@example "Read a value from the key-value store" "consul kv get <key>"
export extern "consul kv get" [
    ...consul-http-flags
    -base64(--base64)                          # Base64-encode the returned value
    -detailed(--detailed)                      # Display full KV metadata (ModifyIndex, Flags, Session)
    -keys(--keys)                              # List key names under a prefix without fetching values
    -recurse(--recurse)                        # Recursively retrieve all keys beneath prefix
    -separator(--separator): string            # Delimiter used with -keys to fold sub-prefixes
    key?: consul-kv-path                       # KV key or prefix path to read
]

# Write or CAS-update a key-value entry in the Consul KV store
@example "Store a new key-value pair" "consul kv put <key> <value>"
export extern "consul kv put" [
    ...consul-http-flags
    -acquire(--acquire)                        # Acquire lock on key using -session
    -base64(--base64)                          # Treat input value as base64-encoded binary data
    -cas(--cas)                                # Perform a Check-And-Set update using -modify-index
    -flags(--flags): int                       # Unsigned 64-bit integer metadata flag attached to key
    -modify-index(--modify-index): int         # Expected ModifyIndex required for -cas update
    -release(--release)                        # Release lock on key held by -session
    -session(--session): string                # Session UUID for lock acquisition or release
    key: consul-kv-path                        # KV key path to write
    value?: string                             # Value to store (@file for file contents, - for stdin)
]

# Remove a key or recursive prefix from the Consul KV store
@example "Delete a key-value pair" "consul kv delete <key>"
export extern "consul kv delete" [
    ...consul-http-flags
    -cas(--cas)                                # Perform Check-And-Set delete requiring -modify-index
    -modify-index(--modify-index): int         # Expected ModifyIndex for -cas deletion
    -recurse(--recurse)                        # Recursively delete all keys starting with prefix
    key: consul-kv-path                        # KV key or prefix to delete
]

# Export a KV tree as portable base64-encoded JSON
export extern "consul kv export" [
    ...consul-http-flags
    prefix?: consul-kv-path                    # Optional KV prefix to export (defaults to entire store)
]

# Import a JSON KV export into the Consul KV store
export extern "consul kv import" [
    ...consul-http-flags
    -prefix(--prefix): consul-kv-path          # Prepend target prefix onto imported keys
    data?: string | path                       # JSON string, @filename, or - for stdin
]

# Read Consul service and node catalog entries
export extern "consul catalog" []

# List all known Consul datacenters
export extern "consul catalog datacenters" [
    ...consul-http-flags
]

# List all registered nodes in the Consul catalog
export extern "consul catalog nodes" [
    ...consul-http-flags
    -detailed(--detailed)                      # Output full node IDs, tagged addresses, and metadata
    -near(--near): string                      # Sort nodes by ascending RTT from specified node (_agent for self)
    -node-meta(--node-meta)*: consul-node-meta   # Filter nodes matching metadata key:value
    -service(--service): consul-svc            # Filter to nodes hosting a specific service
]

# List all registered services in the Consul catalog
export extern "consul catalog services" [
    ...consul-http-flags
    -node(--node): string                      # Filter to services registered on specified node
    -node-meta(--node-meta)*: consul-node-meta   # Filter by node metadata key:value
    -tags(--tags)                              # Include each service's tags in output
]

# Register, deregister, and export local agent services
export extern "consul services" []

# Register one or more services with the local Consul agent
export extern "consul services register" [
    ...consul-http-flags
    -address(--address): string                # Service IP address or hostname
    -id(--id): string                          # Unique service instance ID on this agent
    -meta(--meta)*: consul-pair                  # Service metadata key=value pair
    -name(--name): consul-svc                  # Logical service name to register
    -port(--port): int                         # Network port where the service listens
    -tag(--tag)*: string                       # Service tag string
    -tagged-address(--tagged-address)*: consul-pair # Tagged address (e.g. lan_ipv4=10.0.0.5:8080)
    ...files: consul-cfg-path                  # Optional HCL or JSON service definition files
]

# Deregister services from the local Consul agent
export extern "consul services deregister" [
    ...consul-http-flags
    -id(--id): consul-svc                      # Specific service instance ID to deregister
    ...files: consul-cfg-path                  # HCL or JSON service definition files to deregister
]

# Generate an exported-services config entry for administrative partitions or cluster peering
export extern "consul services export" [
    ...consul-http-flags
    -consumer-partitions(--consumer-partitions): list<string> # Comma-separated target admin partitions
    -consumer-peers(--consumer-peers): list<string>           # Comma-separated target cluster peers
    -format(--format): string@[hcl json]       # Output format for generated config entry
    ...services: consul-svc                    # Service names to export
]

# Manage Consul Connect service mesh authorization intentions
export extern "consul intention" []

# Check whether a connection between two services is authorized by intentions
export extern "consul intention check" [
    ...consul-http-flags
    source: consul-svc                         # Source service name
    destination: consul-svc                    # Destination service name
]

# Create a service-to-service mesh authorization intention
export extern "consul intention create" [
    ...consul-http-flags
    (-allow(--allow) | -deny(--deny))?         # Authorize or block connections (default: allow)
    -file(--file)                              # Treat positional arguments as HCL/JSON intention files
    -meta(--meta)*: consul-pair                  # Attach key=value metadata to intention
    -replace(--replace)                        # Overwrite existing conflicting intention
    source: consul-svc | consul-cfg-path       # Source service name (or file path with -file)
    destination?: consul-svc                   # Destination service name
]

# Delete a service mesh intention between source and destination
export extern "consul intention delete" [
    ...consul-http-flags
    source: consul-svc                         # Source service name or intention ID
    destination?: consul-svc                   # Destination service name
]

# Show details of an intention between source and destination
export extern "consul intention get" [
    ...consul-http-flags
    source: consul-svc                         # Source service name or intention ID
    destination?: consul-svc                   # Destination service name
]

# List all configured service mesh intentions
export extern "consul intention list" [
    ...consul-http-flags
    -format(--format): string@[pretty json]    # Output table or JSON format
]

# List intentions that match a given source or destination service
export extern "consul intention match" [
    ...consul-http-flags
    (-source(--source) | -destination(--destination))? # Match direction
    target: consul-svc                         # Service name to match intentions against
]

# Manage Consul ACL bootstrap, policies, roles, tokens, auth methods, and binding rules
export extern "consul acl" []

# Perform initial Consul ACL system bootstrap and emit initial management token
export extern "consul acl bootstrap" [
    ...consul-http-flags
    -format(--format): string@[pretty json]    # Output token in human-readable or JSON format
    secret_id?: string                         # Optional user-supplied root management token UUID
]

# Manage Consul ACL policies
export extern "consul acl policy" []

# Create a new Consul ACL policy
export extern "consul acl policy create" [
    ...consul-http-flags
    -name(--name): string                      # Unique name for the ACL policy
    -description(--description): string        # Human-readable policy description
    -rules(--rules): string                    # Rules HCL/JSON string, @filepath, or - for stdin
    -valid-datacenter(--valid-datacenter)*: consul-dc # Restrict policy enforcement to named datacenters
    -format(--format): string@[pretty json]    # Output format
]

# Read an existing Consul ACL policy
export extern "consul acl policy read" [
    ...consul-http-flags
    -id(--id): string                          # Policy UUID to read
    -name(--name): string                      # Policy name to read
    -format(--format): string@[pretty json]    # Output format
]

# Update an existing Consul ACL policy
export extern "consul acl policy update" [
    ...consul-http-flags
    -id(--id): string                          # Policy UUID to update
    -name(--name): string                      # Policy name
    -description(--description): string        # Updated description
    -rules(--rules): string                    # Updated rules (@filepath or inline HCL)
    -valid-datacenter(--valid-datacenter)*: consul-dc # Valid datacenters
    -no-merge(--no-merge)                      # Overwrite unset fields rather than merging
    -format(--format): string@[pretty json]    # Output format
]

# Delete a Consul ACL policy
export extern "consul acl policy delete" [
    ...consul-http-flags
    -id(--id): string                          # Policy UUID to delete
    -name(--name): string                      # Policy name to delete
]

# List all Consul ACL policies
export extern "consul acl policy list" [
    ...consul-http-flags
    -format(--format): string@[pretty json]    # Output format
]

# Manage Consul ACL roles
export extern "consul acl role" []

# Create a Consul ACL role grouping policies and service identities
export extern "consul acl role create" [
    ...consul-http-flags
    -name(--name): string                      # Role name
    -description(--description): string        # Role description
    -policy-id(--policy-id)*: string           # Attach policy by UUID
    -policy-name(--policy-name)*: string       # Attach policy by name
    -service-identity(--service-identity)*: string # Attach synthetic service identity (svc or svc:dc1,dc2)
    -node-identity(--node-identity)*: string   # Attach synthetic node identity (node:dc)
    -format(--format): string@[pretty json]    # Output format
]

# Read a Consul ACL role
export extern "consul acl role read" [
    ...consul-http-flags
    -id(--id): string                          # Role UUID
    -name(--name): string                      # Role name
    -format(--format): string@[pretty json]    # Output format
]

# Update a Consul ACL role
export extern "consul acl role update" [
    ...consul-http-flags
    -id(--id): string                          # Role UUID
    -name(--name): string                      # Role name
    -description(--description): string        # Updated description
    -policy-id(--policy-id)*: string           # Policy UUID
    -policy-name(--policy-name)*: string       # Policy name
    -service-identity(--service-identity)*: string # Service identity
    -node-identity(--node-identity)*: string   # Node identity
    -no-merge(--no-merge)                      # Overwrite fields without merging
    -format(--format): string@[pretty json]    # Output format
]

# Delete a Consul ACL role
export extern "consul acl role delete" [
    ...consul-http-flags
    -id(--id): string                          # Role UUID
    -name(--name): string                      # Role name
]

# List all Consul ACL roles
export extern "consul acl role list" [
    ...consul-http-flags
    -policy-id(--policy-id): string            # Filter to roles linking specified policy ID
    -format(--format): string@[pretty json]    # Output format
]

# Manage Consul ACL tokens
export extern "consul acl token" []

# Create a new Consul ACL token
export extern "consul acl token create" [
    ...consul-http-flags
    -description(--description): string        # Human-readable description of token
    -policy-id(--policy-id)*: string           # Link policy by UUID
    -policy-name(--policy-name)*: string       # Link policy by name
    -role-id(--role-id)*: string               # Link role by UUID
    -role-name(--role-name)*: string           # Link role by name
    -service-identity(--service-identity)*: string # Grant synthetic service identity
    -node-identity(--node-identity)*: string   # Grant synthetic node identity
    -local(--local)                            # Scope token strictly to the local datacenter
    -expires-ttl(--expires-ttl): string        # Duration after which token expires automatically (e.g. 24h)
    -secret(--secret): string                  # Explicit SecretID UUID for created token
    -accessor(--accessor): string              # Explicit AccessorID UUID for created token
    -format(--format): string@[pretty json]    # Output format
]

# Read metadata of a Consul ACL token
export extern "consul acl token read" [
    ...consul-http-flags
    -id(--id): string                          # Token AccessorID to inspect
    -self(--self)                              # Inspect the token authenticating the current request
    -expanded(--expanded)                      # Include expanded policy and role rules
    -format(--format): string@[pretty json]    # Output format
]

# Update an existing Consul ACL token
export extern "consul acl token update" [
    ...consul-http-flags
    -id(--id): string                          # Token AccessorID to update
    -description(--description): string        # Updated description
    -policy-id(--policy-id)*: string           # Policy UUID
    -policy-name(--policy-name)*: string       # Policy name
    -role-id(--role-id)*: string               # Role UUID
    -role-name(--role-name)*: string           # Role name
    -service-identity(--service-identity)*: string # Service identity
    -node-identity(--node-identity)*: string   # Node identity
    -no-merge(--no-merge)                      # Replace rather than merge links
    -format(--format): string@[pretty json]    # Output format
]

# Clone an existing Consul ACL token into a new SecretID
export extern "consul acl token clone" [
    ...consul-http-flags
    -id(--id): string                          # Source token AccessorID to clone
    -description(--description): string        # Description for newly cloned token
    -format(--format): string@[pretty json]    # Output format
]

# Delete a Consul ACL token
export extern "consul acl token delete" [
    ...consul-http-flags
    -id(--id): string                          # Token AccessorID to revoke and delete
]

# List all Consul ACL tokens
export extern "consul acl token list" [
    ...consul-http-flags
    -policy-id(--policy-id): string            # Filter tokens linking policy UUID
    -role-id(--role-id): string                # Filter tokens linking role UUID
    -auth-method(--auth-method): string        # Filter tokens issued by auth method
    -service-name(--service-name): consul-svc  # Filter tokens carrying service identity
    -format(--format): string@[pretty json]    # Output format
]

# Manage Consul ACL binding rules for external auth methods
export extern "consul acl binding-rule" [
    ...args: string                            # Binding-rule subcommand (create, read, update, delete, list)
]

# Manage Consul ACL external authentication methods (Kubernetes, JWT, OIDC, AWS IAM)
export extern "consul acl auth-method" [
    ...args: string                            # Auth-method subcommand (create, read, update, delete, list)
]

# Translate legacy Consul ACL syntax to current exact-prefix HCL rules
export extern "consul acl translate-rules" [
    ...consul-http-flags
    -token-accessor(--token-accessor)          # Translate legacy rules attached to a token AccessorID
    source: string | path                      # Legacy rules string, @filepath, - for stdin, or token ID
]

# Manage Consul Connect service mesh proxies, Envoy bootstrap, and mTLS CA
export extern "consul connect" []

# Inspect and configure the Consul Connect service mesh Certificate Authority
export extern "consul connect ca" []

# Display the active Consul Connect CA provider configuration
export extern "consul connect ca get-config" [
    ...consul-http-flags
]

# Update the Consul Connect CA provider configuration
export extern "consul connect ca set-config" [
    ...consul-http-flags
    -config-file(--config-file): consul-cfg-path # JSON or HCL CA configuration file
    -force-without-cross-signing(--force-without-cross-signing) # Force CA rotation without cross-signing
]

# List active and trusted Connect root certificates
export extern "consul connect ca get-roots" [
    ...consul-http-flags
]

# Generate Envoy bootstrap configuration or launch Envoy sidecar/gateway proxy
export extern "consul connect envoy" [
    ...consul-http-flags
    -admin-bind(--admin-bind): string          # Address:port for Envoy local admin server
    -bootstrap(--bootstrap)                    # Print Envoy bootstrap JSON to stdout without running Envoy
    -envoy-binary(--envoy-binary): path        # Path to envoy executable binary
    -envoy-version(--envoy-version): string    # Target Envoy version for bootstrap generation
    -gateway(--gateway): string@[mesh ingress terminating api] # Gateway proxy mode
    -grpc-addr(--grpc-addr): string            # Address of Consul agent xDS gRPC endpoint
    -mesh-gateway-local(--mesh-gateway-local)  # Register gateway simultaneously when starting
    -proxy-id(--proxy-id): string             # Registered proxy service ID on local agent
    -register(--register)                      # Auto-register gateway service in Consul
    -sidecar-for(--sidecar-for): consul-svc    # Service ID of local workload to proxy as sidecar
    --                                         # Separator before extra arguments passed directly to Envoy
    ...envoy_args: string                      # Passthrough Envoy CLI flags
]

# Expose mesh service HTTP paths through an Ingress or Envoy proxy
export extern "consul connect expose" [
    ...consul-http-flags
    ...args: string                            # Expose options
]

# Run the built-in development L4 Connect mTLS proxy
export extern "consul connect proxy" [
    ...consul-http-flags
    -listen(--listen): string                  # Local host:port to bind listener
    -register(--register)                      # Auto-register sidecar proxy with local agent
    -service(--service): consul-svc            # Source service identity represented by proxy
    -service-addr(--service-addr): string      # Local backend workload host:port
    -upstream(--upstream)*: string             # Upstream spec (service_name:local_port)
]

# Configure Linux iptables/nftables rules for Consul transparent proxy redirection
export extern "consul connect redirect-traffic" [
    -proxy-uid(--proxy-uid): string            # Linux UID running the Envoy sidecar process
    -proxy-id(--proxy-id): string              # Consul proxy service ID
    -proxy-inbound-port(--proxy-inbound-port): int # Envoy inbound listener port
    -proxy-outbound-port(--proxy-outbound-port): int # Envoy outbound transparent listener port
    -exclude-inbound-port(--exclude-inbound-port)*: int # Inbound TCP ports bypassing Envoy
    -exclude-outbound-port(--exclude-outbound-port)*: int # Outbound TCP ports bypassing Envoy
    -exclude-outbound-cidr(--exclude-outbound-cidr)*: string # Outbound IP CIDRs bypassing Envoy
    -exclude-uid(--exclude-uid)*: string       # Linux UIDs bypassing outbound interception
]

# Cluster-level Raft, Autopilot, and usage administrative operations
export extern "consul operator" []

# Inspect and manage Consul Autopilot server lifecycle automation
export extern "consul operator autopilot" []

# Read current Autopilot configuration
export extern "consul operator autopilot get-config" [
    ...consul-http-flags
]

# Modify Autopilot configuration parameters
export extern "consul operator autopilot set-config" [
    ...consul-http-flags
    -cleanup-dead-servers(--cleanup-dead-servers)[=]: bool # Automatically remove failed servers when replacements join
    -last-contact-threshold(--last-contact-threshold): string # Max allowed time since leader heard from server
    -max-trailing-logs(--max-trailing-logs): int # Max Raft log entries a server may trail leader
    -min-quorum(--min-quorum): int             # Minimum number of servers before pruning dead ones
    -server-stabilization-time(--server-stabilization-time): string # Healthy duration before promoting voter
]

# Display detailed Autopilot health, voter status, and failure tolerance state
export extern "consul operator autopilot state" [
    ...consul-http-flags
    -format(--format): string@[pretty json]    # Output format
]

# Inspect and modify the Consul Raft consensus peer set
export extern "consul operator raft" []

# List all servers currently participating in the Consul Raft quorum
export extern "consul operator raft list-peers" [
    ...consul-http-flags
]

# Forcefully remove a Consul server from the Raft configuration
export extern "consul operator raft remove-peer" [
    ...consul-http-flags
    -address(--address): string                # IP:port Raft address of server to remove
    -id(--id): string                          # Node ID of server to remove
]

# Transfer Raft leadership from current leader to another healthy voter
export extern "consul operator raft transfer-leader" [
    ...consul-http-flags
    -id(--id): string                          # Optional target voter server ID
]

# Manage Enterprise network areas
export extern "consul operator area" [
    ...consul-http-flags
    ...args: string                            # Area subcommand and arguments
]

# Report service and node count usage metrics across the Consul cluster
export extern "consul operator usage" [
    ...consul-http-flags
    ...args: string                            # Usage subcommand (instances)
]

# Generate Enterprise license utilization bundle
export extern "consul operator utilization" [
    ...consul-http-flags
    ...args: string                            # Utilization options
]

# Manage cross-cluster Consul peering connections
export extern "consul peering" []

# Delete an active cluster peering connection
export extern "consul peering delete" [
    ...consul-http-flags
    -name(--name): string                      # Name of the cluster peer to delete
]

# Establish a peering connection using a token generated by the remote peer
export extern "consul peering establish" [
    ...consul-http-flags
    -name(--name): string                      # Local name assigned to the remote cluster peer
    -peering-token(--peering-token): string    # Base64 peering token issued by remote cluster
    -meta(--meta)*: consul-pair                  # Metadata key=value tags for peer
]

# Generate a peering token for a remote Consul cluster to dial this cluster
export extern "consul peering generate-token" [
    ...consul-http-flags
    -name(--name): string                      # Name identifying the dialing peer cluster
    -server-external-addresses(--server-external-addresses): list<string> # External host:port endpoints
    -meta(--meta)*: consul-pair                  # Metadata key=value tags
]

# List all cluster peering connections and their replication state
export extern "consul peering list" [
    ...consul-http-flags
    -format(--format): string@[pretty json]    # Output format
]

# Read detailed status and stream health for a named cluster peer
export extern "consul peering read" [
    ...consul-http-flags
    -name(--name): string                      # Peer name to inspect
    -format(--format): string@[pretty json]    # Output format
]

# Save, restore, and inspect atomic point-in-time Consul Raft state snapshots
export extern "consul snapshot" []

# Display metadata and section sizes of a saved Consul snapshot archive
export extern "consul snapshot inspect" [
    -format(--format): string@[pretty json]    # Output format
    file: path                                 # Snapshot .snap archive file to inspect
]

# Restore an atomic point-in-time snapshot into the Consul cluster
export extern "consul snapshot restore" [
    ...consul-http-flags
    file: path                                 # Snapshot .snap archive file to restore
]

# Capture an atomic point-in-time Raft state snapshot from the Consul cluster
export extern "consul snapshot save" [
    ...consul-http-flags
    file: path                                 # Output file path for saved .snap archive
]

# Built-in helpers for generating Consul agent mTLS CA and node certificates
export extern "consul tls" []

# Manage Consul built-in TLS Certificate Authority
export extern "consul tls ca" []

# Create a self-signed root CA certificate and key for Consul agent mTLS
export extern "consul tls ca create" [
    -additional-name-constraint(--additional-name-constraint)*: string # Extra X.509 name constraint domain
    -common-name(--common-name): string        # Common Name (CN) for generated CA certificate
    -days(--days): int                         # Validity period in days (default 1825)
    -domain(--domain): string                  # Consul DNS domain (default consul)
    -name-constraint(--name-constraint)        # Embed X.509 name constraints in CA cert
]

# Manage Consul agent server, client, and CLI TLS certificates
export extern "consul tls cert" []

# Issue a Consul server, client, or CLI TLS certificate signed by the Consul CA
export extern "consul tls cert create" [
    (-server(--server) | -client(--client) | -cli(--cli)) # Certificate role
    -additional-dnsname(--additional-dnsname)*: string # Extra DNS Subject Alternative Name
    -additional-ipaddress(--additional-ipaddress)*: string # Extra IP Subject Alternative Name
    -ca(--ca): path                            # Path to Consul CA certificate PEM file
    -days(--days): int                         # Validity period in days (default 365)
    -dc(--dc): consul-dc                       # Consul datacenter name embedded in CN (default dc1)
    -domain(--domain): string                  # Consul domain (default consul)
    -key(--key): path                          # Path to Consul CA private key PEM file
    -node(--node): string                      # Node name for server certificates
]

# Diagnose service mesh Envoy proxy, upstream, and network port connectivity
export extern "consul troubleshoot" []

# Validate local and remote Envoy sidecar proxy certificates, listeners, and clusters
export extern "consul troubleshoot proxy" [
    -envoy-admin-endpoint(--envoy-admin-endpoint): string # Envoy local admin HTTP host:port
    -service(--service): consul-svc            # Source service name registered with sidecar
    -upstream(--upstream): consul-svc          # Upstream destination service to diagnose
    -upstream-ip(--upstream-ip): string        # Upstream transparent-proxy virtual IP to diagnose
]

# List configured upstream services and virtual IPs discovered on the Envoy sidecar
export extern "consul troubleshoot upstreams" [
    -envoy-admin-endpoint(--envoy-admin-endpoint): string # Envoy local admin HTTP host:port
]

# Probe TCP/UDP connectivity to Consul server and mesh ports on a target host
export extern "consul troubleshoot ports" [
    -host(--host): string                      # Target Consul server or client hostname/IP
]

# Read, write, list, and delete centralized Consul configuration entries
export extern "consul config" []

# Write a centralized configuration entry from an HCL or JSON file
export extern "consul config write" [
    ...consul-http-flags
    -cas(--cas)                                # Perform Check-And-Set write using -modify-index
    -modify-index(--modify-index): int         # Expected ModifyIndex for -cas update
    file: consul-cfg-path                      # HCL or JSON config entry file (- for stdin)
]

# Read a centralized Consul configuration entry by kind and name
export extern "consul config read" [
    ...consul-http-flags
    -kind(--kind): string@$CONSUL_CONFIG_KINDS # Configuration entry kind (e.g. service-defaults, service-router)
    -name(--name): consul-svc                  # Configuration entry name
]

# List all centralized configuration entries of a given kind
export extern "consul config list" [
    ...consul-http-flags
    -kind(--kind): string@$CONSUL_CONFIG_KINDS # Configuration entry kind to list
    -format(--format): string@[pretty json]    # Output format
]

# Delete a centralized configuration entry by kind and name
export extern "consul config delete" [
    ...consul-http-flags
    -cas(--cas)                                # Perform Check-And-Set deletion requiring -modify-index
    -modify-index(--modify-index): int         # Expected ModifyIndex for -cas delete
    -kind(--kind): string@$CONSUL_CONFIG_KINDS # Configuration entry kind to delete
    -name(--name): consul-svc                  # Configuration entry name to delete
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
