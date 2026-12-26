# Completions for doctl (Official DigitalOcean command-line interface)

const DOCTL_OUTPUTS = {
  options: {case_sensitive: false}
  completions: {
    text: "Human-readable tabular plain text"
    json: "Machine-readable JSON output"
  }
}

const DOCTL_REGIONS = {
  nyc1: "New York City, United States (Datacenter 1)"
  nyc2: "New York City, United States (Datacenter 2)"
  nyc3: "New York City, United States (Datacenter 3)"
  sfo2: "San Francisco, United States (Datacenter 2)"
  sfo3: "San Francisco, United States (Datacenter 3)"
  ams3: "Amsterdam, Netherlands (Datacenter 3)"
  sgp1: "Singapore (Datacenter 1)"
  lon1: "London, United Kingdom (Datacenter 1)"
  fra1: "Frankfurt, Germany (Datacenter 1)"
  tor1: "Toronto, Canada (Datacenter 1)"
  blr1: "Bangalore, India (Datacenter 1)"
  syd1: "Sydney, Australia (Datacenter 1)"
  atl1: "Atlanta, United States (Datacenter 1)"
}

const DOCTL_DROPLET_SIZES = {
  "s-1vcpu-512mb-10gb": "Basic shared: 1 vCPU, 512 MiB RAM, 10 GB SSD"
  "s-1vcpu-1gb": "Basic shared: 1 vCPU, 1 GiB RAM, 25 GB SSD"
  "s-1vcpu-2gb": "Basic shared: 1 vCPU, 2 GiB RAM, 50 GB SSD"
  "s-2vcpu-2gb": "Basic shared: 2 vCPUs, 2 GiB RAM, 60 GB SSD"
  "s-2vcpu-4gb": "Basic shared: 2 vCPUs, 4 GiB RAM, 80 GB SSD"
  "s-4vcpu-8gb": "Basic shared: 4 vCPUs, 8 GiB RAM, 160 GB SSD"
  "s-8vcpu-16gb": "Basic shared: 8 vCPUs, 16 GiB RAM, 320 GB SSD"
  "c-2": "CPU-Optimized dedicated: 2 vCPUs, 4 GiB RAM"
  "c-4": "CPU-Optimized dedicated: 4 vCPUs, 8 GiB RAM"
  "c-8": "CPU-Optimized dedicated: 8 vCPUs, 16 GiB RAM"
  "g-2vcpu-8gb": "General Purpose dedicated: 2 vCPUs, 8 GiB RAM"
  "g-4vcpu-16gb": "General Purpose dedicated: 4 vCPUs, 16 GiB RAM"
  "gd-2vcpu-8gb": "General Purpose NVMe dedicated: 2 vCPUs, 8 GiB RAM"
  "m-2vcpu-16gb": "Memory-Optimized dedicated: 2 vCPUs, 16 GiB RAM"
  "m-4vcpu-32gb": "Memory-Optimized dedicated: 4 vCPUs, 32 GiB RAM"
  "so-2vcpu-16gb": "Storage-Optimized dedicated: 2 vCPUs, 16 GiB RAM"
  "gpu-h100x1-80gb": "GPU Droplet: 1x NVIDIA H100 80 GB VRAM"
}

const DOCTL_IMAGES = {
  "ubuntu-24-04-x64": "Ubuntu 24.04 LTS (Noble Numbat) x86_64"
  "ubuntu-22-04-x64": "Ubuntu 22.04 LTS (Jammy Jellyfish) x86_64"
  "debian-12-x64": "Debian 12 (Bookworm) x86_64"
  "debian-11-x64": "Debian 11 (Bullseye) x86_64"
  "fedora-40-x64": "Fedora Cloud 40 x86_64"
  "rockylinux-9-x64": "Rocky Linux 9 x86_64"
  "almalinux-9-x64": "AlmaLinux 9 x86_64"
  "centos-stream-9-x64": "CentOS Stream 9 x86_64"
  "docker-20-04": "Docker 1-Click Marketplace Ubuntu image"
}

const DOCTL_DB_ENGINES = {
  pg: "Managed PostgreSQL relational database"
  mysql: "Managed MySQL 8 relational database"
  redis: "Managed Redis in-memory data store"
  valkey: "Managed Valkey open-source key-value store"
  mongodb: "Managed MongoDB document database"
  kafka: "Managed Apache Kafka event streaming cluster"
  opensearch: "Managed OpenSearch search and analytics engine"
}

const DOCTL_DNS_RECORD_TYPES = {
  options: {case_sensitive: false}
  completions: {
    A: "IPv4 address record"
    AAAA: "IPv6 address record"
    CAA: "Certification Authority Authorization record"
    CNAME: "Canonical domain name alias record"
    MX: "Mail exchange server record"
    NS: "Authoritative nameserver record"
    SOA: "Start of Authority record"
    SRV: "Service locator record"
    TXT: "Arbitrary text / SPF / DKIM verification record"
  }
}

def doctl-config-paths [explicit?: path]: nothing -> list<string> {
  if ($explicit != null) and (($explicit | into string | str trim) != "") {
    return [($explicit | into string | path expand)]
  }
  let env_cfg = ($env.DOCTL_CONFIG? | default "" | str trim)
  if not ($env_cfg | is-empty) {
    return [($env_cfg | path expand)]
  }
  let xdg = ($env.XDG_CONFIG_HOME? | default "" | str trim)
  [
    (if $xdg != "" { $xdg | path expand | path join "doctl" "config.yaml" } else { "" })
    ("~/.config/doctl/config.yaml" | path expand)
    ("~/Library/Application Support/doctl/config.yaml" | path expand)
  ]
  | where {|p| $p != "" }
  | uniq
}

# Read authentication contexts from ~/.config/doctl/config.yaml
@refresh 5sec --watch [~/.config/doctl/config.yaml]
def doctl-contexts [--config: path]: nothing -> table<name: string, description: string> {
  let files = (doctl-config-paths $config | where {|p| $p | path exists })
  if ($files | is-empty) {
    return [{name: "default", description: "Default doctl authentication context"}]
  }

  let rows = (
    $files
    | each {|f|
      try {
        let doc = (open --raw $f | from yaml)
        if ($doc | describe | str starts-with "record") {
          let active = ($doc.context? | default "default" | into string | str trim)
          let auth_map = ($doc."auth-contexts"? | default {})
          let extra_names = if ($auth_map | describe | str starts-with "record") {
            $auth_map | columns
          } else {
            []
          }
          let all_names = (["default" $active $extra_names] | flatten | where {|n| ($n | into string | str trim) != "" } | uniq)
          let base = ($f | path basename)
          $all_names
          | each {|n|
            let s = ($n | into string)
            let prefix = if $s == $active { "[active] " } else { "" }
            {name: $s, description: $"($prefix)doctl auth context in ($base)"}
          }
        } else {
          []
        }
      } catch {
        []
      }
    }
    | flatten
  )

  if ($rows | is-empty) {
    [{name: "default", description: "Default doctl authentication context"}]
  } else {
    $rows | uniq-by name
  }
}

# Official DigitalOcean CLI for managing droplets, Kubernetes, databases, apps, and networking
@global [
  --access-token
  --api-url
  --config
  --context
  --format
  --help
  --http-retry-max
  --http-retry-wait-max
  --http-retry-wait-min
  --interactive
  --no-header
  --output
  --trace
  --verbose
]
@example "Create an app" "doctl a c"
@example "Create a deployment for a specific app" "doctl a cd <app_id>"
@example "Delete an app interactively" "doctl a d <app_id>"
@example "Get an app" "doctl a g"
@example "List all apps" "doctl a ls"
@example "List all deployments from a specific app" "doctl a lsd <app_id>"
@example "Get logs from a specific app" "doctl a l <app_id>"
@example "Update a specific app with a given app spec" "doctl a u <app_id> --spec <path_to_spec_yml>"
@example "Run a `doctl databases db` command with an access token" "doctl d db <command> -t <access_token>"
@example "Retrieve the name of the given database hosted in the given database cluster" "doctl d db g <database_id> <database_name>"
@example "List existing databases hosted within a given database cluster" "doctl d db ls <database_id>"
@example "Create a database with the given name in the given database cluster" "doctl d db c <database_id> <database_name>"
@example "Delete the database with the given name in the given database cluster" "doctl d db rm <database_id> <database_name>"
@example "Run a `doctl databases firewalls` command with an access token" "doctl d fw <command> -t <access_token>"
@example "Retrieve a list of firewall rules for a given database" "doctl d fw ls"
@example "Add a database firewall rule to a given database" "doctl d fw a <database_id> --rule <droplet_k8s_ip_addr_tag_app>:<value>"
@example "Remove a firewall rule for a given database" "doctl d fw rm <database_id> <rule_uuid>"
@example "Run a `doctl databases maintenance-window` command with an access token" "doctl d mw <command> -t <access_token>"
@example "Retrieve details about a database cluster's maintenance windows" "doctl d mw g <database_id>"
@example "Update the maintenance window for a database cluster" "doctl d mw u <database_id> --day <day_of_the_week> --hour <hour_in_24_hours_format>"
@example "Run a `doctl databases options` command with an access token" "doctl d o <command> -t <access_token>"
@example "Retrieve a list of the available database engines" "doctl d o eng"
@example "Retrieve a list of the available regions for a given database engine" "doctl d o r --engine <pg_mysql_redis_mongodb>"
@example "Retrieve a list of the available slugs for a given database engine" "doctl d o s --engine <pg_mysql_redis_mongodb>"
@example "Retrieve a list of the available versions for a given database engine" "doctl d o v --engine <pg_mysql_redis_mongodb>"
@example "Run a `doctl databases pool` command with an access token" "doctl d p <command> -t <access_token>"
@example "Retrieve information about a database connection pool" "doctl d p g <database_id> <pool_name>"
@example "List connection pools for a database cluster" "doctl d p ls <database_id>"
@example "Create a connection pool for a database" "doctl d p c <database_id> <pool_name> --db <new_pool_name> --size <pool_size>"
@example "Delete a connection pool for a database" "doctl d p rm <database_id> <pool_name>"
@example "Run a `doctl databases replica` command with an access token" "doctl d r <command> -t <access_token>"
@example "Retrieve information about a read-only database replica" "doctl d r g <database_id> <replica_name>"
@example "Retrieve list of read-only database replicas" "doctl d r ls <database_id>"
@example "Create a read-only database replica" "doctl d r c <database_id> <replica_name>"
@example "Delete a read-only database replica" "doctl d r rm <database_id> <replica_name>"
@example "Run a `doctl databases sql-mode` command with an access token" "doctl d sm <command> -t <access_token>"
@example "Get a MySQL database cluster's SQL modes" "doctl d sm g <database_id>"
@example "Overwrite a MySQL database cluster's SQL modes to the specified modes" "doctl d sm s <database_id> <sql_mode_1> <sql_mode_2>"
@example "Run a `doctl databases user` command with an access token" "doctl d u <command> -t <access_token>"
@example "Retrieve details about a database user" "doctl d u g <database_id> <user_name>"
@example "Retrieve a list of database users for a given database" "doctl d u ls <database_id>"
@example "Reset the auth password for a given user" "doctl d u rs <database_id> <user_name>"
@example "Reset the MySQL auth plugn for a given user" "doctl d u rs <database_id> <user_name> <caching_sha2_password_mysql_native_password>"
@example "Create a user in the given database with a given username" "doctl d u c <database_id> <user_name>"
@example "Delete a user from the given database with the given username" "doctl d u rm <database_id> <user_name>"
@example "Run a `doctl databases` command with an access token" "doctl d <command> -t <access_token>"
@example "Get details for a database cluster" "doctl d g"
@example "List your database clusters" "doctl d ls"
@example "Create a database cluster" "doctl d c <database_name>"
@example "Delete a cluster" "doctl d rm <database_id>"
@example "List all invoices" "doctl invoice list"
@example "Retrieve an itemized list of resources on a specific invoice" "doctl invoice get <invoice_uuid>"
@example "Get a summary of a specific invoice" "doctl invoice summary <invoice_uuid>"
@example "Download a PDF file of a specific invoice" "doctl invoice pdf <invoice_uuid>"
@example "Download a CSV file of a specific invoice" "doctl invoice csv <invoice_uuid>"
@example "Create a Kubernetes cluster" "doctl k c c --count <3> --region <nyc1> --size <s-1vcpu-2gb> --version <latest> <cluster_name>"
@example "List all Kubernetes clusters" "doctl k c ls"
@example "Fetch and save the kubeconfig" "doctl k c cfg s <cluster_name>"
@example "Check for available upgrades" "doctl k c gu <cluster_name>"
@example "Upgrade a cluster to a new Kubernetes version" "doctl k c upgrade <cluster_name>"
@example "Delete a cluster" "doctl k c d <cluster_name>"
@example "List regions that support Kubernetes clusters" "doctl k o r"
@example "List machine sizes that can be used in a Kubernetes cluster" "doctl k o s"
@example "List Kubernetes versions that can be used with DigitalOcean clusters" "doctl k o v"
export extern doctl [
  --access-token(-t): string # DigitalOcean API v2 personal access token
  --api-url(-u): string # Override default DigitalOcean API v2 endpoint URL
  --config: path # Specify custom doctl config.yaml file path
  --context(-c): string@doctl-contexts.name | string # Specify named authentication context from config.yaml
  --format: list<string> # Columns to include in tabular output
  --help(-h) # Show help for doctl
  --http-retry-max: int # Maximum number of retries for failed API requests
  --http-retry-wait-max: int # Maximum seconds to wait before retrying failed API requests
  --http-retry-wait-min: int # Minimum seconds to wait before retrying failed API requests
  --interactive # Enable interactive prompts where supported
  --no-header # Hide column headers in text table output
  --output(-o): string@$DOCTL_OUTPUTS # Desired output format (text or json)
  --trace # Print full HTTP API request/response trace log
  --verbose(-v) # Enable verbose logging output
]

# Display commands that pertain to DigitalOcean 1-Click Marketplace applications
@example "Display help" "doctl 1-click -h"
export extern "doctl 1-click" []

# List available 1-Click Marketplace applications
export extern "doctl 1-click list" [
  --type: string@[droplet kubernetes] # Filter 1-Click apps by target platform type
]

# Retrieve user account profile details and API rate limits
@example "Show the hourly API limit, progress towards it, and when the rate limit resets" "doctl account rl"
@example "Display help" "doctl account -h"
export extern "doctl account" []

# Retrieve account profile details for the authenticated user or team
export extern "doctl account get" []

# Retrieve API rate limit quota and remaining requests
export extern "doctl account ratelimit" []

# Display commands for managing DigitalOcean App Platform applications
export extern "doctl apps" []

# Create a new App Platform application from an app spec
export extern "doctl apps create" [
  --project-id: string # Assign the created app to a specific DigitalOcean project UUID
  --spec: path # Path to an App Platform YAML or JSON specification file
  --upsert # Update existing app if one with the same name already exists
  --wait # Wait for the initial deployment to complete
]

# Trigger a new deployment for an App Platform application
export extern "doctl apps create-deployment" [
  --force-rebuild # Force re-building all container components bypassing build cache
  --wait # Wait for deployment to finish rolling out
  app_id: string # Application UUID
]

# Delete an App Platform application
export extern "doctl apps delete" [
  --force(-f) # Delete app without interactive confirmation prompt
  ...app_ids: string # Application UUID(s) to delete
]

# Local development and build testing commands for App Platform
export extern "doctl apps dev" []

# Build an App Platform component locally in Docker/Cloud Native Buildpacks
export extern "doctl apps dev build" [
  --app: string # Remote App ID to pull live config/env vars from
  --build-command: string # Override component build command
  --env-file: path # Path to local .env overrides file
  --no-cache # Disable local container build cache
  --registry: string # Local OCI image tag prefix
  --spec: path # Path to local app spec YAML
  --timeout: string # Maximum build execution timeout
  component_name?: string # Component name from app spec to build
]

# Manage local doctl apps dev configuration settings
export extern "doctl apps dev config" []

# Set a local App Platform dev config key=value
export extern "doctl apps dev config set" [
  --dev-config: path # Path to dev-config.yaml
  ...pairs: [key: string "=" value: text] # Configuration key=value assignments
]

# Unset a local App Platform dev config key
export extern "doctl apps dev config unset" [
  --dev-config: path # Path to dev-config.yaml
  ...keys: string # Configuration keys to remove
]

# Get details of an App Platform application
export extern "doctl apps get" [
  app_id: string # Application UUID
]

# Retrieve details of a specific App Platform deployment
export extern "doctl apps get-deployment" [
  app_id: string # Application UUID
  deployment_id: string # Deployment UUID
]

# List all App Platform applications in the account
export extern "doctl apps list" [
  --with-projects # Fetch associated project IDs for listed apps
]

# List deployments for an App Platform application
export extern "doctl apps list-deployments" [
  app_id: string # Application UUID
]

# List all available App Platform deployment regions
export extern "doctl apps list-regions" []

# Fetch build, deploy, or runtime logs for an App Platform application
export extern "doctl apps logs" [
  --deployment: string # Specific deployment UUID to inspect logs for
  --follow(-f) # Stream logs in real time
  --tail: int # Number of trailing log lines to show
  --type: string@[build deploy run run_restarted] # Log phase type to fetch
  app_id: string # Application UUID
  component_name?: string # Optional component name within the app
]

# Propose and validate an App Platform spec and estimate monthly cost
export extern "doctl apps propose" [
  --app: string # Existing App ID when proposing an update
  --spec: path # Path to App Platform YAML or JSON spec
]

# Inspect and validate App Platform specifications
export extern "doctl apps spec" []

# Retrieve an existing application's latest AppSpec YAML or JSON
export extern "doctl apps spec get" [
  --deployment: string # Specific deployment UUID whose spec to retrieve
  --format: string@[yaml json] # Spec serialization format
  app_id: string # Application UUID
]

# Validate a local App Platform spec file against the schema
export extern "doctl apps spec validate" [
  --schema-only # Perform offline JSON Schema check without calling API
  spec_file: path # Path to local app spec YAML or JSON
]

# View App Platform pricing tiers and instance sizes
export extern "doctl apps tier" []

# Retrieve details of an App Platform tier slug
export extern "doctl apps tier get" [
  slug: string@[basic professional] | string # Tier slug
]

# Manage App Platform component instance sizes
export extern "doctl apps tier instance-size" []

# Retrieve details of an App Platform instance size slug
export extern "doctl apps tier instance-size get" [
  slug: string # Instance size slug (e.g. basic-xxs, apps-s-1vcpu-1gb)
]

# List all available App Platform instance sizes
export extern "doctl apps tier instance-size list" []

# List all available App Platform tiers
export extern "doctl apps tier list" []

# Update an existing App Platform application
export extern "doctl apps update" [
  --create-all-resources # Recreate resources defined in spec
  --spec: path # Updated App Platform spec file
  --wait # Wait for resulting deployment to finish
  app_id: string # Application UUID
]

# Display commands for authenticating doctl with DigitalOcean accounts
@example "List authentication contexts (API tokens)" "doctl auth ls"
@example "Show available commands" "doctl auth -h"
export extern "doctl auth" []

# Initialize doctl authentication token for the current or named context
@example "Open a prompt to enter an API token and label its context" "doctl auth init --context <token_label>"
export extern "doctl auth init" [
  --token-validation-server: string # Custom validation endpoint URL
]

# List all configured authentication contexts in config.yaml
export extern "doctl auth list" []

# Remove a saved authentication context and token from config.yaml
@example "Remove a stored authentication context (API token)" "doctl auth remove --context <token_label>"
export extern "doctl auth remove" [
  --context: string@doctl-contexts.name | string # Auth context name to remove
]

# Switch the default active authentication context in config.yaml
@example "Switch active DigitalOcean auth context to prod" { doctl auth switch --context prod }
@example "Switch contexts (API tokens)" "doctl auth switch --context <token_label>"
export extern "doctl auth switch" [
  --context: string@doctl-contexts.name | string # Auth context name to make default
]

# Display commands for viewing account billing balance
@example "Get the balance of an account associated with an access token" "doctl balance g -t <access_token>"
@example "Get the balance of an account associated with a specified context" "doctl balance g --context"
export extern "doctl balance" []

# Retrieve month-to-date usage and account balance
export extern "doctl balance get" []

# Display commands for viewing historical billing ledger entries
@example "Display help" "doctl billing-history -h"
export extern "doctl billing-history" []

# List paginated billing history items for the account
export extern "doctl billing-history list" []

# Display commands for managing Spaces CDN endpoints
export extern "doctl cdn" []

# Create a new Spaces CDN endpoint
export extern "doctl cdn create" [
  --certificate-id: string # DigitalOcean TLS certificate UUID for custom domain
  --domain: string # Custom subdomain CNAME for CDN endpoint
  --ttl: int # Cache time-to-live in seconds (default 3600)
  origin: string # Origin Spaces bucket FQDN
]

# Delete a Spaces CDN endpoint
export extern "doctl cdn delete" [
  --force(-f) # Delete CDN endpoint without confirmation prompt
  cdn_id: string # CDN endpoint UUID
]

# Flush cached assets from a Spaces CDN endpoint
export extern "doctl cdn flush" [
  --files*: list<string> # Wildcard paths to purge from edge cache (default *)
  cdn_id: string # CDN endpoint UUID
]

# Retrieve configuration details of a Spaces CDN endpoint
export extern "doctl cdn get" [
  cdn_id: string # CDN endpoint UUID
]

# List all Spaces CDN endpoints
export extern "doctl cdn list" []

# Update TTL or custom domain/certificate of a Spaces CDN endpoint
export extern "doctl cdn update" [
  --certificate-id: string # TLS certificate UUID for custom domain
  --domain: string # Custom subdomain CNAME
  --ttl: int # Cache time-to-live in seconds
  cdn_id: string # CDN endpoint UUID
]

# Generate shell autocompletion script for bash, zsh, fish, or powershell
@example "Generate the autocompletion script for Bash" "doctl completion bash"
@example "Generate the autocompletion script for fish" "doctl completion fish"
@example "Generate the autocompletion script for PowerShell" "doctl completion powershell"
@example "Generate the autocompletion script for Zsh" "doctl completion zsh"
export extern "doctl completion" [
  shell: string@[bash zsh fish powershell] # Target shell name
]

# Display commands that manage DigitalOcean compute infrastructure (Droplets, Volumes, Firewalls, LBs)
export extern "doctl compute" []

# Display commands for retrieving history of compute actions
export extern "doctl compute action" []

# Retrieve status of a specific compute action ID
export extern "doctl compute action get" [
  action_id: int # Numeric action ID
]

# List recent compute actions across account resources
export extern "doctl compute action list" [
  --action-type: string # Filter by action type
  --after: string # RFC3339 timestamp lower bound
  --before: string # RFC3339 timestamp upper bound
  --region: string@$DOCTL_REGIONS | string # Filter by datacenter region slug
  --resource-type: string # Filter by resource type (backend, droplet, volume, ...)
  --status: string@[in-progress completed errored] # Filter by action execution status
]

# Block until a compute action completes
export extern "doctl compute action wait" [
  --poll-timeout: int # Polling timeout in seconds
  action_id: int # Numeric action ID
]

# Manage Spaces CDN endpoints under compute namespace
export extern "doctl compute cdn" []

# Create a CDN endpoint
export extern "doctl compute cdn create" [
  --certificate-id: string # TLS certificate UUID
  --domain: string # Custom domain name
  --ttl: int # Cache TTL in seconds
  origin: string # Spaces origin domain
]

# Delete a CDN endpoint
export extern "doctl compute cdn delete" [
  --force(-f) # Skip confirmation prompt
  cdn_id: string # CDN endpoint UUID
]

# Flush cached files from a CDN endpoint
export extern "doctl compute cdn flush" [
  --files*: list<string> # File patterns to purge
  cdn_id: string # CDN endpoint UUID
]

# Get a CDN endpoint by ID
export extern "doctl compute cdn get" [
  cdn_id: string # CDN endpoint UUID
]

# List CDN endpoints
export extern "doctl compute cdn list" []

# Update a CDN endpoint
export extern "doctl compute cdn update" [
  --certificate-id: string # TLS certificate UUID
  --domain: string # Custom domain name
  --ttl: int # Cache TTL in seconds
  cdn_id: string # CDN endpoint UUID
]

# Manage TLS certificates (Let's Encrypt and custom uploaded certs)
export extern "doctl compute certificate" []

# Create a new custom or Let's Encrypt TLS certificate
export extern "doctl compute certificate create" [
  --certificate-chain-path: path # Path to intermediate PEM certificate chain
  --dns-names*: list<string> # FQDNs for automatic Let's Encrypt DNS-validated certificate
  --leaf-certificate-path: path # Path to PEM public leaf certificate
  --name: string # Human-readable certificate name
  --private-key-path: path # Path to PEM private key
  --type: string@[custom lets_encrypt] # Certificate provisioning method
]

# Delete a TLS certificate
export extern "doctl compute certificate delete" [
  --force(-f) # Delete without confirmation prompt
  cert_id: string # Certificate UUID
]

# Retrieve metadata of a TLS certificate
export extern "doctl compute certificate get" [
  cert_id: string # Certificate UUID
]

# List all TLS certificates in the account
export extern "doctl compute certificate list" [
  --name: string # Filter certificates by exact name
]

# Manage DNS domains and zone records under compute namespace
export extern "doctl compute domain" []

# Add a domain to DigitalOcean DNS
export extern "doctl compute domain create" [
  --ip-address: string # Optional initial A record IPv4 address
  domain: string # Domain name (e.g. example.com)
]

# Remove a domain from DigitalOcean DNS
export extern "doctl compute domain delete" [
  --force(-f) # Delete without confirmation
  domain: string # Domain name to delete
]

# Retrieve details of a DNS domain
export extern "doctl compute domain get" [
  domain: string # Domain name
]

# List all DNS domains in the account
export extern "doctl compute domain list" []

# Manage DNS records within a domain zone
export extern "doctl compute domain records" []

# Create a DNS record in a domain
export extern "doctl compute domain records create" [
  --record-data: string # Record target IP, hostname, or TXT value
  --record-flags: int # CAA flags integer (0-255)
  --record-name: string # Host/subdomain name (@ for apex)
  --record-port: int # Port number for SRV records
  --record-priority: int # Priority for MX or SRV records
  --record-tag: string@[issue issuewild iodef] # CAA property tag
  --record-ttl: int # Record TTL in seconds
  --record-type: string@$DOCTL_DNS_RECORD_TYPES # DNS record type
  --record-weight: int # Weight for SRV records
  domain: string # Domain name
]

# Delete DNS record(s) from a domain
export extern "doctl compute domain records delete" [
  --force(-f) # Skip confirmation prompt
  domain: string # Domain name
  ...record_ids: int # Numeric DNS record ID(s)
]

# List DNS records in a domain
export extern "doctl compute domain records list" [
  --record-name: string # Filter by FQDN record name
  --record-type: string@$DOCTL_DNS_RECORD_TYPES # Filter by DNS record type
  domain: string # Domain name
]

# Update an existing DNS record
export extern "doctl compute domain records update" [
  --record-data: string # Updated target data
  --record-flags: int # Updated CAA flags
  --record-id: int # Numeric record ID to update
  --record-name: string # Updated record subdomain
  --record-port: int # Updated SRV port
  --record-priority: int # Updated MX/SRV priority
  --record-tag: string@[issue issuewild iodef] # Updated CAA tag
  --record-ttl: int # Updated TTL in seconds
  --record-type: string@$DOCTL_DNS_RECORD_TYPES # Updated DNS record type
  --record-weight: int # Updated SRV weight
  domain: string # Domain name
]

# Manage virtual machine Droplets
@example "Create a droplet" "doctl compute d c --region <region> --image <os_image> --size <vps_type> <droplet_name>"
@example "Delete a droplet" "doctl compute d d <droplet_id_droplet_name>"
@example "List droplets" "doctl compute d ls"
export extern "doctl compute droplet(d)" []

# List compute actions performed on a Droplet
export extern "doctl compute droplet actions" [
  droplet_id: int | string # Droplet ID
]

# List automatic backups available for a Droplet
export extern "doctl compute droplet backups" [
  droplet_id: int | string # Droplet ID
]

# Create one or more new DigitalOcean Droplets
@example "Create an Ubuntu 24.04 Droplet in nyc3 with 2 vCPUs and monitoring" { doctl compute droplet create web-01 --region nyc3 --size s-2vcpu-4gb --image ubuntu-24-04-x64 --enable-monitoring }
@example "Create a new Droplet" "doctl compute droplet create <name> --size <size> --image <image> --region <region>"
export extern "doctl compute droplet create" [
  --droplet-agent[=]: bool # Explicitly install or skip DigitalOcean console agent
  --enable-backups # Enable automated weekly Droplet backups
  --enable-ipv6 # Enable public IPv6 networking on the Droplet
  --enable-monitoring # Install DigitalOcean metrics monitoring agent
  --enable-private-networking # Enable VPC private networking
  --image: string@$DOCTL_IMAGES | string # OS distribution slug, Marketplace slug, or numeric snapshot/backup image ID
  --project-id: string # Assign Droplet(s) to a specific project UUID
  --region: string@$DOCTL_REGIONS | string # Datacenter region slug (e.g. nyc3, sfo3, fra1)
  --size: string@$DOCTL_DROPLET_SIZES | string # Droplet machine size slug (e.g. s-2vcpu-4gb, c-4)
  --ssh-keys*: list<string> # SSH key IDs or MD5 fingerprints to authorize for root user
  --tag-name: string # Single tag name to apply to Droplet
  --tag-names*: list<string> # Comma-separated tag names to apply to Droplet
  --user-data: string # Inline cloud-init script or YAML string
  --user-data-file: path # Path to local cloud-init user-data file
  --volumes*: list<string> # Block storage volume UUIDs to attach at creation
  --vpc-uuid: string # Specific VPC network UUID in the target region
  --wait # Wait for Droplet creation and boot action to complete
  ...names: string # Hostname(s) for the new Droplet(s)
]

# Delete Droplet(s) by ID, name, or tag
export extern "doctl compute droplet delete" [
  --force(-f) # Delete Droplet without confirmation prompt
  --tag-name: string # Delete all Droplets carrying this tag
  ...droplets: int | string # Droplet ID(s) or exact name(s)
]

# Retrieve details of a specific Droplet
export extern "doctl compute droplet get" [
  --template: string # Go template format string
  droplet: int | string # Droplet ID or name
]

# List available Linux kernels for a Droplet
export extern "doctl compute droplet kernels" [
  droplet_id: int | string # Droplet ID
]

# List Droplets on the account
export extern "doctl compute droplet list" [
  --GPUs # List only GPU Droplets
  --region: string@$DOCTL_REGIONS | string # Filter Droplets by region slug
  --tag-name: string # Filter Droplets by tag name
  glob_name?: string # Optional glob pattern matching Droplet hostnames
]

# List co-located Droplet neighbors sharing the same physical hypervisor
export extern "doctl compute droplet neighbors" [
  droplet_id?: int | string # Optional Droplet ID (lists all account neighbor groups if omitted)
]

# List user snapshots taken of a Droplet
export extern "doctl compute droplet snapshots" [
  droplet_id: int | string # Droplet ID
]

# Apply a tag to a Droplet
export extern "doctl compute droplet tag" [
  --tag-name: string # Tag name to apply
  droplet: int | string # Droplet ID or name
]

# Remove a tag from a Droplet
export extern "doctl compute droplet untag" [
  --tag-name: string # Tag name to remove
  droplet: int | string # Droplet ID or name
]

# Perform power, snapshot, resize, and lifecycle actions on existing Droplets
export extern "doctl compute droplet-action" []

# Change the active kernel of a Droplet
export extern "doctl compute droplet-action change-kernel" [
  --kernel-id: int # Target kernel ID
  --wait # Wait for action to complete
  droplet_id: int | string # Droplet ID
]

# Disable automated backups on a Droplet
export extern "doctl compute droplet-action disable-backups" [
  --wait # Wait for action to complete
  droplet_id: int | string # Droplet ID
]

# Enable automated backups on a Droplet
export extern "doctl compute droplet-action enable-backups" [
  --wait # Wait for action to complete
  droplet_id: int | string # Droplet ID
]

# Enable IPv6 networking on a Droplet
export extern "doctl compute droplet-action enable-ipv6" [
  --wait # Wait for action to complete
  droplet_id: int | string # Droplet ID
]

# Enable private networking on a Droplet
export extern "doctl compute droplet-action enable-private-networking" [
  --wait # Wait for action to complete
  droplet_id: int | string # Droplet ID
]

# Retrieve details of a specific Droplet action
export extern "doctl compute droplet-action get" [
  --action-id: int # Numeric action ID
  droplet_id: int | string # Droplet ID
]

# Trigger a root password reset on a Droplet
export extern "doctl compute droplet-action password-reset" [
  --wait # Wait for action to complete
  droplet_id: int | string # Droplet ID
]

# Hard power-cycle a Droplet
export extern "doctl compute droplet-action power-cycle" [
  --wait # Wait for action to complete
  droplet_id: int | string # Droplet ID
]

# Hard power-off a Droplet
export extern "doctl compute droplet-action power-off" [
  --wait # Wait for action to complete
  droplet_id: int | string # Droplet ID
]

# Power on a stopped Droplet
export extern "doctl compute droplet-action power-on" [
  --wait # Wait for action to complete
  droplet_id: int | string # Droplet ID
]

# Gracefully reboot a Droplet via ACPI
export extern "doctl compute droplet-action reboot" [
  --wait # Wait for action to complete
  droplet_id: int | string # Droplet ID
]

# Rebuild a Droplet in place from a fresh OS or snapshot image
export extern "doctl compute droplet-action rebuild" [
  --image: string@$DOCTL_IMAGES | string # Image slug or numeric snapshot ID
  --wait # Wait for rebuild to complete
  droplet_id: int | string # Droplet ID
]

# Rename an existing Droplet hostname
export extern "doctl compute droplet-action rename" [
  --droplet-name: string # New hostname for the Droplet
  --wait # Wait for rename to complete
  droplet_id: int | string # Droplet ID
]

# Resize a Droplet's vCPU, RAM, and optionally disk
export extern "doctl compute droplet-action resize" [
  --resize-disk # Permanently grow root disk alongside vCPU/RAM upgrade
  --size: string@$DOCTL_DROPLET_SIZES | string # New Droplet size slug
  --wait # Wait for resize action to complete
  droplet_id: int | string # Droplet ID
]

# Restore a Droplet from a backup image ID
export extern "doctl compute droplet-action restore" [
  --image-id: int # Numeric backup image ID
  --wait # Wait for restore to complete
  droplet_id: int | string # Droplet ID
]

# Gracefully shut down a Droplet
export extern "doctl compute droplet-action shutdown" [
  --wait # Wait for shutdown to complete
  droplet_id: int | string # Droplet ID
]

# Take a point-in-time snapshot image of a Droplet
export extern "doctl compute droplet-action snapshot" [
  --snapshot-name: string # Name for the created snapshot
  --wait # Wait for snapshot to complete
  droplet_id: int | string # Droplet ID
]

# Manage Cloud Firewalls and inbound/outbound packet rules
export extern "doctl compute firewall" []

# Assign Droplets to an existing Cloud Firewall
export extern "doctl compute firewall add-droplets" [
  --droplet-ids*: list<int> # Numeric Droplet IDs to assign
  firewall_id: string # Firewall UUID
]

# Add inbound or outbound rules to an existing Cloud Firewall
export extern "doctl compute firewall add-rules" [
  --inbound-rules: string # Space-separated protocol:...,ports:...,address:... rules
  --outbound-rules: string # Space-separated protocol:...,ports:...,address:... rules
  firewall_id: string # Firewall UUID
]

# Add target Droplet tags to a Cloud Firewall
export extern "doctl compute firewall add-tags" [
  --tag-names*: list<string> # Tag names to associate with firewall
  firewall_id: string # Firewall UUID
]

# Create a new Cloud Firewall
export extern "doctl compute firewall create" [
  --droplet-ids*: list<int> # Droplet IDs protected by firewall
  --inbound-rules: string # Inbound traffic rules string
  --name: string # Firewall name
  --outbound-rules: string # Outbound traffic rules string
  --tag-names*: list<string> # Tag names protected by firewall
]

# Delete Cloud Firewall(s)
export extern "doctl compute firewall delete" [
  --force(-f) # Skip confirmation prompt
  ...firewall_ids: string # Firewall UUID(s)
]

# Retrieve details of a Cloud Firewall
export extern "doctl compute firewall get" [
  firewall_id: string # Firewall UUID
]

# List all Cloud Firewalls in the account
export extern "doctl compute firewall list" []

# List Cloud Firewalls protecting a given Droplet
export extern "doctl compute firewall list-by-droplet" [
  droplet_id: int # Numeric Droplet ID
]

# Remove Droplets from a Cloud Firewall
export extern "doctl compute firewall remove-droplets" [
  --droplet-ids*: list<int> # Numeric Droplet IDs to detach
  firewall_id: string # Firewall UUID
]

# Remove inbound or outbound rules from a Cloud Firewall
export extern "doctl compute firewall remove-rules" [
  --inbound-rules: string # Inbound traffic rules to remove
  --outbound-rules: string # Outbound traffic rules to remove
  firewall_id: string # Firewall UUID
]

# Remove tags from a Cloud Firewall
export extern "doctl compute firewall remove-tags" [
  --tag-names*: list<string> # Tag names to disassociate
  firewall_id: string # Firewall UUID
]

# Replace configuration of an existing Cloud Firewall
export extern "doctl compute firewall update" [
  --droplet-ids*: list<int> # Updated Droplet IDs
  --inbound-rules: string # Updated inbound rules
  --name: string # Updated firewall name
  --outbound-rules: string # Updated outbound rules
  --tag-names*: list<string> # Updated tag names
  firewall_id: string # Firewall UUID
]

# Manage legacy Floating IPv4 addresses (superseded by reserved-ip)
export extern "doctl compute floating-ip" []

# Allocate a new Floating IP
export extern "doctl compute floating-ip create" [
  --droplet-id: int # Assign directly to Droplet ID
  --project-id: string # Assign to project UUID
  --region: string@$DOCTL_REGIONS | string # Allocate unassigned IP in region slug
]

# Release Floating IP(s)
export extern "doctl compute floating-ip delete" [
  --force(-f) # Skip confirmation prompt
  ...ips: string # Floating IPv4 address(es)
]

# Get details of a Floating IP
export extern "doctl compute floating-ip get" [
  ip: string # Floating IPv4 address
]

# List Floating IPs on the account
export extern "doctl compute floating-ip list" [
  --region: string@$DOCTL_REGIONS | string # Filter by region slug
]

# Assign or unassign Floating IPv4 addresses
export extern "doctl compute floating-ip-action" []

# Assign a Floating IP to a Droplet
export extern "doctl compute floating-ip-action assign" [
  ip: string # Floating IPv4 address
  droplet_id: int # Target Droplet ID
]

# Retrieve status of a Floating IP action
export extern "doctl compute floating-ip-action get" [
  ip: string # Floating IPv4 address
  action_id: int # Numeric action ID
]

# Unassign a Floating IP from its Droplet
export extern "doctl compute floating-ip-action unassign" [
  ip: string # Floating IPv4 address
]

# Manage OS, application, snapshot, and custom compute images
export extern "doctl compute image" []

# Import a custom OS disk image from an HTTP/HTTPS URL
export extern "doctl compute image create" [
  --image-description: string # Optional description of custom image
  --image-distribution: string # OS distribution label (Ubuntu, Debian, Fedora, ...)
  --image-url: string # Direct URL to qcow2/raw/vmdk/vhdx image
  --region: string@$DOCTL_REGIONS | string # Target datacenter region slug
  --tag-names*: list<string> # Tags to apply to custom image
  image_name: string # Display name for imported custom image
]

# Delete user custom or snapshot image(s)
export extern "doctl compute image delete" [
  --force(-f) # Skip confirmation prompt
  ...image_ids: int | string # Numeric image ID(s)
]

# Retrieve metadata of an image by ID or slug
export extern "doctl compute image get" [
  image: int | string@$DOCTL_IMAGES | string # Image ID or slug
]

# List images available to the account
export extern "doctl compute image list" [
  --public # Include public DigitalOcean distribution and Marketplace images
]

# List 1-Click application images
export extern "doctl compute image list-application" [
  --public # Include public Marketplace images
]

# List base Linux distribution images
export extern "doctl compute image list-distribution" [
  --public # Include public distribution images
]

# List private user snapshots, backups, and custom images
export extern "doctl compute image list-user" [
  --public # Include public images
]

# Rename or update distribution metadata on a user image
export extern "doctl compute image update" [
  --image-description: string # Updated image description
  --image-distribution: string # Updated OS distribution label
  --image-name: string # Updated image display name
  image_id: int # Numeric image ID
]

# Transfer or convert user compute images across regions
export extern "doctl compute image-action" []

# Convert an automated backup image into a persistent user snapshot
export extern "doctl compute image-action convert" [
  --wait # Wait for conversion to complete
  image_id: int # Numeric backup image ID
]

# Get status of an image action
export extern "doctl compute image-action get" [
  --action-id: int # Numeric action ID
  image_id: int # Numeric image ID
]

# Transfer a snapshot or custom image to another DigitalOcean region
export extern "doctl compute image-action transfer" [
  --region: string@$DOCTL_REGIONS | string # Destination region slug
  --wait # Wait for transfer to complete
  image_id: int # Numeric image ID
]

# Manage DigitalOcean managed Load Balancers
export extern "doctl compute load-balancer" []

# Attach backend Droplets to a Load Balancer
export extern "doctl compute load-balancer add-droplets" [
  --droplet-ids*: list<int> # Droplet IDs to register
  lb_id: string # Load Balancer UUID
]

# Add traffic forwarding rules to a Load Balancer
export extern "doctl compute load-balancer add-forwarding-rules" [
  --forwarding-rules: string # Forwarding rule specifications
  lb_id: string # Load Balancer UUID
]

# Create a new managed Load Balancer
export extern "doctl compute load-balancer create" [
  --algorithm: string@[round_robin least_connections] # Traffic balancing algorithm
  --disable-lets-encrypt-dns-records # Do not auto-manage Let's Encrypt DNS records
  --droplet-ids*: list<int> # Backend Droplet IDs
  --enable-backend-keepalive # Reuse persistent HTTP connections to backend Droplets
  --enable-proxy-protocol # Send HAProxy PROXY protocol headers to backends
  --forwarding-rules: string # Entry/target protocol and port forwarding specs
  --health-check: string # Backend health check probe spec
  --http-idle-timeout-seconds: int # Idle client HTTP timeout in seconds
  --name: string # Load Balancer name
  --project-id: string # Project UUID
  --redirect-http-to-https # Automatically redirect port 80 HTTP requests to 443 HTTPS
  --region: string@$DOCTL_REGIONS | string # Datacenter region slug
  --size: string@[lb-small lb-medium lb-large] # Legacy Load Balancer size tier
  --size-unit: int # Number of Load Balancer nodes (1-100)
  --sticky-sessions: string # Cookie affinity configuration
  --tag-name: string # Route traffic dynamically to all Droplets carrying this tag
  --type: string@[REGIONAL REGIONAL_NETWORK GLOBAL] # Load Balancer architecture type
  --vpc-uuid: string # VPC network UUID
]

# Delete a Load Balancer
export extern "doctl compute load-balancer delete" [
  --force(-f) # Skip confirmation prompt
  lb_id: string # Load Balancer UUID
]

# Retrieve details of a Load Balancer
export extern "doctl compute load-balancer get" [
  lb_id: string # Load Balancer UUID
]

# List all Load Balancers in the account
export extern "doctl compute load-balancer list" []

# Purge cached content on a Global Load Balancer
export extern "doctl compute load-balancer purge-cache" [
  lb_id: string # Global Load Balancer UUID
]

# Remove backend Droplets from a Load Balancer
export extern "doctl compute load-balancer remove-droplets" [
  --droplet-ids*: list<int> # Droplet IDs to deregister
  lb_id: string # Load Balancer UUID
]

# Remove forwarding rules from a Load Balancer
export extern "doctl compute load-balancer remove-forwarding-rules" [
  --forwarding-rules: string # Forwarding rule specs to remove
  lb_id: string # Load Balancer UUID
]

# Update configuration of an existing Load Balancer
export extern "doctl compute load-balancer update" [
  --algorithm: string@[round_robin least_connections] # Traffic balancing algorithm
  --droplet-ids*: list<int> # Backend Droplet IDs
  --enable-backend-keepalive # Enable HTTP keepalive to backends
  --enable-proxy-protocol # Enable PROXY protocol headers
  --forwarding-rules: string # Forwarding rule specifications
  --health-check: string # Health check configuration
  --name: string # Load Balancer name
  --redirect-http-to-https # Redirect HTTP to HTTPS
  --region: string@$DOCTL_REGIONS | string # Region slug
  --size-unit: int # Number of Load Balancer sizing units
  --sticky-sessions: string # Sticky session settings
  --tag-name: string # Target Droplet tag name
  --vpc-uuid: string # VPC network UUID
  lb_id: string # Load Balancer UUID
]

# Display DigitalOcean datacenter regions
export extern "doctl compute region" []

# List all available DigitalOcean datacenter regions
export extern "doctl compute region list" []

# Manage static Reserved IPv4 addresses
export extern "doctl compute reserved-ip" []

# Allocate a new Reserved IPv4 address
export extern "doctl compute reserved-ip create" [
  --droplet-id: int # Assign directly to Droplet ID
  --project-id: string # Project UUID
  --region: string@$DOCTL_REGIONS | string # Allocate unassigned Reserved IP in region
]

# Release Reserved IPv4 address(es)
export extern "doctl compute reserved-ip delete" [
  --force(-f) # Skip confirmation prompt
  ...ips: string # Reserved IPv4 address(es)
]

# Retrieve details of a Reserved IPv4 address
export extern "doctl compute reserved-ip get" [
  ip: string # Reserved IPv4 address
]

# List all Reserved IPv4 addresses on the account
export extern "doctl compute reserved-ip list" [
  --region: string@$DOCTL_REGIONS | string # Filter by region slug
]

# Assign or unassign Reserved IPv4 addresses
export extern "doctl compute reserved-ip-action" []

# Assign a Reserved IPv4 address to a Droplet
export extern "doctl compute reserved-ip-action assign" [
  ip: string # Reserved IPv4 address
  droplet_id: int # Target Droplet ID
]

# Retrieve status of a Reserved IP action
export extern "doctl compute reserved-ip-action get" [
  ip: string # Reserved IPv4 address
  action_id: int # Numeric action ID
]

# Unassign a Reserved IPv4 address from its Droplet
export extern "doctl compute reserved-ip-action unassign" [
  ip: string # Reserved IPv4 address
]

# Display available Droplet machine sizes and pricing
export extern "doctl compute size" []

# List all Droplet size slugs, vCPUs, RAM, disk, and hourly/monthly prices
export extern "doctl compute size list" []

# Manage Droplet and Block Storage volume snapshots
export extern "doctl compute snapshot" []

# Delete snapshot(s) by ID
export extern "doctl compute snapshot delete" [
  --force(-f) # Skip confirmation prompt
  ...snapshot_ids: string # Snapshot ID(s) to delete
]

# Retrieve details of a snapshot
export extern "doctl compute snapshot get" [
  snapshot_id: string # Snapshot ID
]

# List Droplet and volume snapshots
export extern "doctl compute snapshot list" [
  --region: string@$DOCTL_REGIONS | string # Filter snapshots available in region
  --resource: string@[droplet volume] # Filter snapshots by source resource type
]

# Connect to a Droplet over SSH by name or ID
@example "SSH into a Droplet" "doctl compute ssh <droplet_id>"
export extern "doctl compute ssh" [
  --ssh-agent-forwarding # Enable SSH authentication agent forwarding (-A)
  --ssh-command: string # Execute single remote command instead of interactive login shell
  --ssh-key-path: path # Path to local SSH private identity key
  --ssh-port: int # Remote SSH daemon TCP port (default 22)
  --ssh-private-ip # Connect using the Droplet's VPC private IPv4 address
  --ssh-retry-max: int # Max connection retries while Droplet sshd starts up
  --ssh-user: string # Remote SSH login user (default root)
  droplet: string # Droplet ID, hostname, or user@droplet
]

# Manage SSH public keys registered on the DigitalOcean account
export extern "doctl compute ssh-key" []

# Register a new SSH public key string
export extern "doctl compute ssh-key create" [
  --public-key: string # Raw OpenSSH public key contents ('ssh-ed25519 AAAA...')
  key_name: string # Display name for the SSH key
]

# Delete SSH public key(s) from the account
export extern "doctl compute ssh-key delete" [
  --force(-f) # Skip confirmation prompt
  ...keys: string # SSH key ID(s) or MD5 fingerprint(s)
]

# Retrieve details of an SSH public key
export extern "doctl compute ssh-key get" [
  key: string # SSH key ID or MD5 fingerprint
]

# Import an SSH public key from a local file path
export extern "doctl compute ssh-key import" [
  --public-key-file: path # Path to local .pub OpenSSH public key file
  key_name: string # Display name for the imported SSH key
]

# List all SSH public keys on the account
export extern "doctl compute ssh-key list" []

# Rename an existing SSH public key
export extern "doctl compute ssh-key update" [
  --key-name: string # New display name for the SSH key
  key: string # SSH key ID or MD5 fingerprint
]

# Manage resource organization tags
export extern "doctl compute tag" []

# Apply a tag to compute resources
export extern "doctl compute tag apply" [
  --resources*: list<string> # Resource URNs (do:droplet:12345, do:volume:...)
  tag_name: string # Tag name
]

# Create a new tag
export extern "doctl compute tag create" [
  tag_name: string # Tag name to create
]

# Delete tag(s)
export extern "doctl compute tag delete" [
  --force(-f) # Skip confirmation prompt
  ...tags: string # Tag name(s) to delete
]

# Retrieve resource counts for a tag
export extern "doctl compute tag get" [
  tag_name: string # Tag name
]

# List all tags in the account
export extern "doctl compute tag list" []

# Remove a tag from compute resources
export extern "doctl compute tag remove" [
  --resources*: list<string> # Resource URNs to untag
  tag_name: string # Tag name
]

# Manage Block Storage NVMe volumes
export extern "doctl compute volume" []

# Create a new Block Storage volume
export extern "doctl compute volume create" [
  --desc: string # Free-text volume description
  --fs-label: string # Filesystem volume label when auto-formatting
  --fs-type: string@[ext4 xfs] # Automatically pre-format volume as ext4 or xfs
  --region: string@$DOCTL_REGIONS | string # Datacenter region slug
  --size: string # Volume size with GiB/TiB suffix (e.g. 100GiB, default 4TiB)
  --snapshot: string # Create volume from existing volume snapshot ID
  --tag*: list<string> # Tags to apply to volume
  volume_name: string # Name of the Block Storage volume
]

# Delete Block Storage volume(s)
export extern "doctl compute volume delete" [
  --force(-f) # Skip confirmation prompt
  ...volume_ids: string # Volume UUID(s)
]

# Retrieve details of a Block Storage volume
export extern "doctl compute volume get" [
  volume_id: string # Volume UUID
]

# List Block Storage volumes
export extern "doctl compute volume list" [
  --region: string@$DOCTL_REGIONS | string # Filter volumes by region slug
  glob_name?: string # Optional volume name filter
]

# Create a snapshot of a Block Storage volume
export extern "doctl compute volume snapshot" [
  --snapshot-desc: string # Snapshot description
  --snapshot-name: string # Name for the created volume snapshot
  --tag*: list<string> # Tags to apply to snapshot
  volume_id: string # Source volume UUID
]

# Attach, detach, and resize Block Storage volumes
export extern "doctl compute volume-action" []

# Attach a Block Storage volume to a Droplet
export extern "doctl compute volume-action attach" [
  --wait # Wait for attachment to complete
  volume_id: string # Volume UUID
  droplet_id: int # Target Droplet ID
]

# Detach a Block Storage volume from a Droplet
export extern "doctl compute volume-action detach" [
  --wait # Wait for detachment to complete
  volume_id: string # Volume UUID
  droplet_id: int # Droplet ID currently holding the volume
]

# Detach a volume by Droplet ID
export extern "doctl compute volume-action detach-by-droplet-id" [
  --wait # Wait for detachment to complete
  volume_id: string # Volume UUID
  droplet_id: int # Droplet ID
]

# Retrieve status of a volume action
export extern "doctl compute volume-action get" [
  --action-id: int # Numeric action ID
  volume_id: string # Volume UUID
]

# List actions performed on a Block Storage volume
export extern "doctl compute volume-action list" [
  volume_id: string # Volume UUID
]

# Grow a Block Storage volume online
export extern "doctl compute volume-action resize" [
  --region: string@$DOCTL_REGIONS | string # Volume region slug
  --size: int # New size in GiB
  --wait # Wait for resize to complete
  volume_id: string # Volume UUID
]

# Display commands that manage DigitalOcean Managed Databases (PostgreSQL, MySQL, Redis, Valkey, MongoDB, Kafka, OpenSearch)
export extern "doctl databases" []

# List point-in-time backups for a managed database cluster
export extern "doctl databases backups" [
  db_id: string # Database cluster UUID
]

# Retrieve TLS CA certificate for a managed database cluster
export extern "doctl databases ca" []

# Download the PEM CA certificate for verifying database TLS connections
export extern "doctl databases ca get" [
  db_id: string # Database cluster UUID
]

# View and update advanced engine configuration parameters for a database cluster
export extern "doctl databases config" []

# Retrieve advanced engine configuration parameters
export extern "doctl databases config get" [
  --engine: string@$DOCTL_DB_ENGINES # Database engine slug
  db_id: string # Database cluster UUID
]

# Update advanced engine configuration parameters from JSON
export extern "doctl databases config update" [
  --config-json: string # Inline JSON object of engine configuration settings
  --engine: string@$DOCTL_DB_ENGINES # Database engine slug
  db_id: string # Database cluster UUID
]

# Retrieve connection string, host, port, and credentials for a database cluster
export extern "doctl databases connection" []

# Print connection details and URI for a database cluster
export extern "doctl databases connection get" [
  --private # Return private VPC network endpoint connection details
  db_id: string # Database cluster UUID
]

# Create a new managed database cluster
@example "Create a 2-node PostgreSQL 16 cluster in nyc3" { doctl databases create app-pg --engine pg --version 16 --region nyc3 --size db-s-2vcpu-4gb --num-nodes 2 }
export extern "doctl databases create" [
  --backup-restore-cluster-name: string # Source cluster name when restoring from backup
  --backup-restore-timestamp: string # Point-in-time timestamp for backup restore
  --engine: string@$DOCTL_DB_ENGINES # Database engine
  --num-nodes: int # Number of nodes in cluster (1 primary + N-1 standby)
  --private-network-uuid: string # VPC UUID for private cluster networking
  --project-id: string # Assign cluster to specific project UUID
  --region: string@$DOCTL_REGIONS | string # Datacenter region slug
  --size: string # Database node size slug (e.g. db-s-1vcpu-1gb, db-s-2vcpu-4gb)
  --storage-size-mib: int # Additional storage allocation in MiB
  --tag*: list<string> # Tags to apply to database cluster
  --version: string # Engine major version (e.g. 16 for pg, 8 for mysql)
  --wait # Wait for database cluster provisioning to finish
  cluster_name: string # Name for the database cluster
]

# Manage logical databases inside a database cluster
export extern "doctl databases db" []

# Create a logical database inside a cluster
export extern "doctl databases db create" [
  cluster_id: string # Database cluster UUID
  db_name: string # Logical database name
]

# Delete a logical database from a cluster
export extern "doctl databases db delete" [
  --force(-f) # Skip confirmation prompt
  cluster_id: string # Database cluster UUID
  db_name: string # Logical database name
]

# Get details of a logical database
export extern "doctl databases db get" [
  cluster_id: string # Database cluster UUID
  db_name: string # Logical database name
]

# List logical databases inside a cluster
export extern "doctl databases db list" [
  cluster_id: string # Database cluster UUID
]

# Delete managed database cluster(s)
export extern "doctl databases delete" [
  --force(-f) # Delete cluster without confirmation prompt
  ...cluster_ids: string # Database cluster UUID(s)
]

# Manage cache key eviction policy for Redis/Valkey clusters
export extern "doctl databases eviction-policy" []

# Retrieve current memory eviction policy
export extern "doctl databases eviction-policy get" [
  cluster_id: string # Redis/Valkey cluster UUID
]

# Set memory eviction policy on a Redis/Valkey cluster
export extern "doctl databases eviction-policy set" [
  cluster_id: string # Redis/Valkey cluster UUID
  policy: string@[noeviction allkeys_lru allkeys_random volatile_lru volatile_random volatile_ttl] # Eviction policy name
]

# Manage trusted sources firewall rules for a database cluster
export extern "doctl databases firewalls" []

# Add a trusted source rule to a database cluster firewall
export extern "doctl databases firewalls add" [
  --rule: string # Rule in type:value format (ip_addr:1.2.3.4, droplet:123, k8s:uuid, tag:app)
  cluster_id: string # Database cluster UUID
]

# List trusted source firewall rules for a database cluster
export extern "doctl databases firewalls list" [
  cluster_id: string # Database cluster UUID
]

# Remove a trusted source firewall rule by UUID
export extern "doctl databases firewalls remove" [
  --uuid: string # Firewall rule UUID to remove
  cluster_id: string # Database cluster UUID
]

# Replace all trusted source firewall rules on a database cluster
export extern "doctl databases firewalls replace" [
  --rule*: string # Complete set of type:value firewall rules
  cluster_id: string # Database cluster UUID
]

# Get details of a managed database cluster
export extern "doctl databases get" [
  cluster_id: string # Database cluster UUID
]

# List all managed database clusters on the account
export extern "doctl databases list" []

# View and configure weekly maintenance window for a database cluster
export extern "doctl databases maintenance-window" []

# Retrieve scheduled maintenance window day and hour
export extern "doctl databases maintenance-window get" [
  cluster_id: string # Database cluster UUID
]

# Update weekly maintenance window day and UTC start time
export extern "doctl databases maintenance-window update" [
  --day: string@[monday tuesday wednesday thursday friday saturday sunday] # Day of week
  --hour: string # Start time in HH:MM 24-hour UTC format
  cluster_id: string # Database cluster UUID
]

# Migrate a managed database cluster to a new DigitalOcean region
export extern "doctl databases migrate" [
  --private-network-uuid: string # Target VPC UUID in new region
  --region: string@$DOCTL_REGIONS | string # Destination region slug
  cluster_id: string # Database cluster UUID
]

# List supported database engines, versions, regions, and node sizes
export extern "doctl databases options" []

# List supported managed database engines
export extern "doctl databases options engines" []

# List regions supporting a database engine
export extern "doctl databases options regions" [
  --engine: string@$DOCTL_DB_ENGINES # Filter by database engine
]

# List node sizes and node-count layouts for a database engine
export extern "doctl databases options sizes" [
  --engine: string@$DOCTL_DB_ENGINES # Database engine slug
]

# List available engine versions
export extern "doctl databases options versions" [
  --engine: string@$DOCTL_DB_ENGINES # Filter by database engine
]

# Manage PgBouncer connection pools on PostgreSQL clusters
export extern "doctl databases pool" []

# Create a PostgreSQL connection pool
export extern "doctl databases pool create" [
  --db: string # Target logical database name
  --mode: string@[transaction session statement] # PgBouncer pooling mode
  --size: int # Maximum backend server connections in pool
  --user: string # Database user for pool connections (inbound user if omitted)
  cluster_id: string # PostgreSQL cluster UUID
  pool_name: string # Connection pool name
]

# Delete a PostgreSQL connection pool
export extern "doctl databases pool delete" [
  --force(-f) # Skip confirmation prompt
  cluster_id: string # PostgreSQL cluster UUID
  pool_name: string # Connection pool name
]

# Retrieve connection details for a PostgreSQL connection pool
export extern "doctl databases pool get" [
  cluster_id: string # PostgreSQL cluster UUID
  pool_name: string # Connection pool name
]

# List connection pools on a PostgreSQL cluster
export extern "doctl databases pool list" [
  cluster_id: string # PostgreSQL cluster UUID
]

# Update mode, size, database, or user on an existing connection pool
export extern "doctl databases pool update" [
  --db: string # Target logical database name
  --mode: string@[transaction session statement] # PgBouncer pooling mode
  --size: int # Pool connection size
  --user: string # Database user
  cluster_id: string # PostgreSQL cluster UUID
  pool_name: string # Connection pool name
]

# Manage read-only database replicas
export extern "doctl databases replica" []

# Create a read-only database replica
export extern "doctl databases replica create" [
  --private-network-uuid: string # VPC UUID for replica
  --region: string@$DOCTL_REGIONS | string # Region slug for read replica
  --size: string # Replica node size slug
  --tag*: list<string> # Tags to apply to replica
  cluster_id: string # Primary database cluster UUID
  replica_name: string # Name for read replica
]

# Delete a read-only database replica
export extern "doctl databases replica delete" [
  --force(-f) # Skip confirmation prompt
  cluster_id: string # Primary database cluster UUID
  replica_name: string # Read replica name
]

# Get details of a read-only database replica
export extern "doctl databases replica get" [
  cluster_id: string # Primary database cluster UUID
  replica_name: string # Read replica name
]

# List read-only replicas of a database cluster
export extern "doctl databases replica list" [
  cluster_id: string # Primary database cluster UUID
]

# Promote a read-only replica to a standalone primary cluster
export extern "doctl databases replica promote" [
  cluster_id: string # Primary database cluster UUID
  replica_name: string # Read replica name to promote
]

# Resize node size, node count, or storage of a managed database cluster
export extern "doctl databases resize" [
  --num-nodes: int # Target number of cluster nodes
  --size: string # Target database node size slug
  --storage-size-mib: int # Target storage capacity in MiB
  cluster_id: string # Database cluster UUID
]

# View or configure global SQL modes on a MySQL database cluster
export extern "doctl databases sql-mode" []

# Retrieve active MySQL SQL modes
export extern "doctl databases sql-mode get" [
  cluster_id: string # MySQL cluster UUID
]

# Replace active MySQL SQL modes
export extern "doctl databases sql-mode set" [
  cluster_id: string # MySQL cluster UUID
  ...modes: string # MySQL SQL mode identifiers (e.g. ANSI, STRICT_ALL_TABLES)
]

# Manage database users and authentication plugins
export extern "doctl databases user" []

# Create a database user
export extern "doctl databases user create" [
  --mysql-auth-plugin: string@[mysql_native_password caching_sha2_password] # MySQL password authentication plugin
  cluster_id: string # Database cluster UUID
  username: string # Database username
]

# Delete a database user
export extern "doctl databases user delete" [
  --force(-f) # Skip confirmation prompt
  cluster_id: string # Database cluster UUID
  username: string # Database username
]

# Retrieve details and password of a database user
export extern "doctl databases user get" [
  cluster_id: string # Database cluster UUID
  username: string # Database username
]

# List users on a database cluster
export extern "doctl databases user list" [
  cluster_id: string # Database cluster UUID
]

# Reset password or authentication plugin of a database user
export extern "doctl databases user reset" [
  --mysql-auth-plugin: string@[mysql_native_password caching_sha2_password] # MySQL authentication plugin
  cluster_id: string # Database cluster UUID
  username: string # Database username
]

# Manage top-level DNS domains and zone records
export extern "doctl domains" []

# Add a domain to DigitalOcean DNS
export extern "doctl domains create" [
  --ip-address: string # Optional initial apex A record IPv4
  domain: string # Domain name
]

# Remove a domain from DigitalOcean DNS
export extern "doctl domains delete" [
  --force(-f) # Skip confirmation prompt
  domain: string # Domain name
]

# Retrieve details of a DNS domain
export extern "doctl domains get" [
  domain: string # Domain name
]

# List all DNS domains in the account
export extern "doctl domains list" []

# Manage DNS records inside a domain
export extern "doctl domains records" []

# Create a DNS record in a domain
export extern "doctl domains records create" [
  --record-data: string # Target IP, hostname, or TXT data
  --record-flags: int # CAA flags (0-255)
  --record-name: string # Subdomain host (@ for apex)
  --record-port: int # SRV port
  --record-priority: int # MX or SRV priority
  --record-tag: string@[issue issuewild iodef] # CAA tag
  --record-ttl: int # TTL in seconds
  --record-type: string@$DOCTL_DNS_RECORD_TYPES # DNS record type
  --record-weight: int # SRV weight
  domain: string # Domain name
]

# Delete DNS record(s) from a domain
export extern "doctl domains records delete" [
  --force(-f) # Skip confirmation prompt
  domain: string # Domain name
  ...record_ids: int # Numeric DNS record ID(s)
]

# List DNS records in a domain
export extern "doctl domains records list" [
  --record-name: string # Filter by FQDN record name
  --record-type: string@$DOCTL_DNS_RECORD_TYPES # Filter by record type
  domain: string # Domain name
]

# Update an existing DNS record
export extern "doctl domains records update" [
  --record-data: string # Updated target data
  --record-flags: int # Updated CAA flags
  --record-id: int # Numeric record ID
  --record-name: string # Updated record name
  --record-port: int # Updated SRV port
  --record-priority: int # Updated MX/SRV priority
  --record-tag: string@[issue issuewild iodef] # Updated CAA tag
  --record-ttl: int # Updated TTL
  --record-type: string@$DOCTL_DNS_RECORD_TYPES # Updated record type
  --record-weight: int # Updated SRV weight
  domain: string # Domain name
]

# Help about any doctl command
export extern "doctl help" [
  ...command: string # Command path to inspect
]

# Display commands for retrieving account billing invoices
export extern "doctl invoices" []

# Download an invoice as a CSV file
export extern "doctl invoices csv" [
  invoice_uuid: string # Invoice UUID (or 'preview')
  output_file?: path # Destination CSV file path
]

# List line items belonging to a specific invoice
export extern "doctl invoices get" [
  invoice_uuid: string # Invoice UUID (or 'preview')
]

# List all invoices and current invoice preview on the account
export extern "doctl invoices list" []

# Download an invoice as a PDF file
export extern "doctl invoices pdf" [
  invoice_uuid: string # Invoice UUID
  output_file?: path # Destination PDF file path
]

# Retrieve top-level billing summary for an invoice
export extern "doctl invoices summary" [
  invoice_uuid: string # Invoice UUID (or 'preview')
]

# Display commands for managing DigitalOcean Kubernetes (DOKS) clusters and node pools
export extern "doctl kubernetes(k8s)" []

# Manage 1-Click applications installed onto DOKS clusters
export extern "doctl kubernetes 1-click" []

# Install 1-Click Kubernetes apps onto an existing DOKS cluster
export extern "doctl kubernetes 1-click install" [
  --1-clicks: list<string> # Slugs of Kubernetes 1-Click apps to install
  cluster: string # Target DOKS cluster ID or name
]

# List available 1-Click applications for Kubernetes
export extern "doctl kubernetes 1-click list" []

# Manage DOKS clusters, kubeconfigs, and worker node pools
export extern "doctl kubernetes cluster" []

# Create a new DigitalOcean Kubernetes (DOKS) cluster
@example "Create an HA DOKS cluster in sfo3 with autoscaling worker pool" { doctl k8s cluster create prod-k8s --region sfo3 --ha --size s-4vcpu-8gb --count 3 }
@example "Create a Kubernetes cluster" "doctl kubernetes cluster create <cluster_name>"
export extern "doctl kubernetes cluster create" [
  --1-clicks: list<string> # 1-Click apps to preinstall on cluster
  --auto-upgrade # Enable automatic patch/minor upgrades during maintenance window
  --cluster-subnet: string # Custom CIDR block for Pod IPs
  --control-plane-firewall: string # Configure control-plane API firewall rules
  --count: int # Number of worker nodes in default node pool (default 3)
  --enable-routing-agent # Enable VPC native routing agent
  --ha # Provision Highly Available replicated control plane
  --maintenance-window: string # Maintenance window as day=HH:MM (e.g. saturday=02:00)
  --node-pool*: string # Detailed node pool specs (name=X;size=Y;count=Z;auto-scale=true;min-nodes=1;max-nodes=5)
  --project-id: string # Assign cluster to project UUID
  --region: string@$DOCTL_REGIONS | string # Datacenter region slug
  --service-subnet: string # Custom CIDR block for ClusterIP Services
  --set-current-context[=]: bool # Set kubeconfig current-context to new cluster (default true)
  --size: string@$DOCTL_DROPLET_SIZES | string # Worker node Droplet size slug in default pool
  --surge-upgrade[=]: bool # Use surge upgrades when rolling out new versions
  --tag*: list<string> # Tags to apply to cluster and nodes
  --update-kubeconfig[=]: bool # Automatically merge credentials into local kubeconfig (default true)
  --version: string # Kubernetes version slug (e.g. latest or 1.31.1-do.0)
  --vpc-uuid: string # VPC network UUID to deploy cluster into
  --wait[=]: bool # Wait for cluster to finish provisioning (default true)
  cluster_name: string # Name for the new DOKS cluster
]

# Delete DOKS cluster(s)
export extern "doctl kubernetes cluster delete" [
  --dangerous # Also delete all associated volumes, load balancers, and snapshots
  --force(-f) # Skip confirmation prompt
  --update-kubeconfig[=]: bool # Remove cluster context from local kubeconfig (default true)
  ...clusters: string # DOKS cluster ID(s) or name(s)
]

# Delete DOKS cluster along with selective associated resources
export extern "doctl kubernetes cluster delete-selective" [
  --force(-f) # Skip confirmation prompt
  --load-balancers*: list<string> # Associated Load Balancer IDs to delete
  --update-kubeconfig[=]: bool # Remove cluster context from local kubeconfig
  --volume-snapshots*: list<string> # Associated volume snapshot IDs to delete
  --volumes*: list<string> # Associated Block Storage volume IDs to delete
  cluster: string # DOKS cluster ID or name
]

# Retrieve details of a DOKS cluster
export extern "doctl kubernetes cluster get" [
  cluster: string # DOKS cluster ID or name
]

# Manage local kubeconfig credentials for DOKS clusters
export extern "doctl kubernetes cluster kubeconfig" []

# Remove a DOKS cluster's context and credentials from local kubeconfig
export extern "doctl kubernetes cluster kubeconfig remove" [
  cluster: string # DOKS cluster ID or context name
]

# Merge a DOKS cluster's credentials into local kubeconfig
export extern "doctl kubernetes cluster kubeconfig save" [
  --expiry-seconds: int # Issue short-lived token expiring in N seconds
  --set-current-context[=]: bool # Switch current-context to saved cluster (default true)
  cluster: string # DOKS cluster ID or name
]

# Print a DOKS cluster's standalone kubeconfig YAML to stdout
export extern "doctl kubernetes cluster kubeconfig show" [
  --expiry-seconds: int # Issue short-lived token expiring in N seconds
  cluster: string # DOKS cluster ID or name
]

# List all DOKS clusters on the account
export extern "doctl kubernetes cluster list" []

# List volumes, volume snapshots, and load balancers associated with a DOKS cluster
export extern "doctl kubernetes cluster list-associated-resources" [
  cluster: string # DOKS cluster ID or name
]

# Manage worker node pools inside a DOKS cluster
export extern "doctl kubernetes cluster node-pool" []

# Add a new worker node pool to a DOKS cluster
export extern "doctl kubernetes cluster node-pool create" [
  --auto-scale # Enable cluster autoscaler on this node pool
  --count: int # Initial number of worker nodes
  --label*: [key: string "=" value: text] # Kubernetes node labels (key=value)
  --max-nodes: int # Maximum autoscaled nodes
  --min-nodes: int # Minimum autoscaled nodes
  --name: string # Node pool name
  --size: string@$DOCTL_DROPLET_SIZES | string # Worker node Droplet size slug
  --tag*: list<string> # Tags to apply to worker nodes
  --taint*: string # Kubernetes node taints (key=value:effect)
  cluster: string # DOKS cluster ID or name
]

# Delete a worker node pool from a DOKS cluster
export extern "doctl kubernetes cluster node-pool delete" [
  --force(-f) # Skip confirmation prompt
  cluster: string # DOKS cluster ID or name
  pool: string # Node pool ID or name
]

# Retrieve details of a worker node pool
export extern "doctl kubernetes cluster node-pool get" [
  cluster: string # DOKS cluster ID or name
  pool: string # Node pool ID or name
]

# List all worker node pools in a DOKS cluster
export extern "doctl kubernetes cluster node-pool list" [
  cluster: string # DOKS cluster ID or name
]

# Recycle specific worker nodes in a node pool
export extern "doctl kubernetes cluster node-pool recycle" [
  --node-ids*: list<string> # Node UUIDs to drain and replace
  cluster: string # DOKS cluster ID or name
  pool: string # Node pool ID or name
]

# Drain and replace a specific worker node inside a node pool
export extern "doctl kubernetes cluster node-pool replace" [
  --skip-drain # Immediately terminate node without cordoning/draining pods
  cluster: string # DOKS cluster ID or name
  pool: string # Node pool ID or name
  node_id: string # Worker node UUID
]

# Update count, autoscaling, labels, or taints of an existing node pool
export extern "doctl kubernetes cluster node-pool update" [
  --auto-scale[=]: bool # Enable or disable cluster autoscaler
  --count: int # Target worker node count
  --label*: [key: string "=" value: text] # Updated Kubernetes node labels
  --max-nodes: int # Maximum autoscaled nodes
  --min-nodes: int # Minimum autoscaled nodes
  --name: string # Updated node pool name
  --tag*: list<string> # Updated node tags
  --taint*: string # Updated Kubernetes node taints
  cluster: string # DOKS cluster ID or name
  pool: string # Node pool ID or name
]

# Integrate DigitalOcean Container Registry pull secrets with DOKS clusters
export extern "doctl kubernetes cluster registry" []

# Add Container Registry imagePullSecrets integration to DOKS cluster(s)
export extern "doctl kubernetes cluster registry add" [
  ...clusters: string # DOKS cluster ID(s) or name(s)
]

# Remove Container Registry integration from DOKS cluster(s)
export extern "doctl kubernetes cluster registry remove" [
  ...clusters: string # DOKS cluster ID(s) or name(s)
]

# Update maintenance window, HA, auto-upgrade, or name of a DOKS cluster
export extern "doctl kubernetes cluster update" [
  --auto-upgrade[=]: bool # Enable or disable automatic upgrades
  --cluster-name: string # Rename DOKS cluster
  --ha # Upgrade cluster to Highly Available control plane
  --maintenance-window: string # Maintenance window day=HH:MM
  --set-current-context[=]: bool # Update local kubeconfig current-context
  --surge-upgrade[=]: bool # Enable or disable surge upgrades
  --tag*: list<string> # Updated cluster tags
  --update-kubeconfig[=]: bool # Refresh local kubeconfig entry
  cluster: string # DOKS cluster ID or name
]

# Upgrade a DOKS cluster to a newer Kubernetes version
export extern "doctl kubernetes cluster upgrade" [
  --version: string # Target Kubernetes version slug (or 'latest')
  cluster: string # DOKS cluster ID or name
]

# List available DOKS Kubernetes versions, regions, and worker node sizes
export extern "doctl kubernetes options" []

# List regions supporting DigitalOcean Kubernetes
export extern "doctl kubernetes options regions" []

# List worker node machine sizes supported for DOKS
export extern "doctl kubernetes options sizes" []

# List supported Kubernetes version slugs for DOKS
export extern "doctl kubernetes options versions" []

# Display commands for managing infrastructure monitoring alert policies
export extern "doctl monitoring" []

# Manage metric alert policies and notification channels
export extern "doctl monitoring alert" []

# Create a monitoring metric alert policy
export extern "doctl monitoring alert create" [
  --compare: string@[GreaterThan LessThan] # Threshold comparison direction
  --description: string # Human-readable alert description
  --emails*: list<string> # Email addresses to notify
  --enabled[=]: bool # Enable alert policy immediately (default true)
  --entities*: list<string> # Droplet IDs monitored by policy
  --slack-channels*: list<string> # Slack channels to notify
  --slack-urls*: list<string> # Slack incoming webhook URLs
  --tags*: list<string> # Monitor all Droplets carrying these tags
  --type: string # Metric type identifier (e.g. v1/insights/droplet/cpu)
  --value: float # Numeric threshold value
  --window: string@[5m 10m 30m 1h] # Rolling evaluation window duration
]

# Delete monitoring alert policy/policies
export extern "doctl monitoring alert delete" [
  --force(-f) # Skip confirmation prompt
  ...alert_uuids: string # Alert policy UUID(s)
]

# Retrieve details of a monitoring alert policy
export extern "doctl monitoring alert get" [
  alert_uuid: string # Alert policy UUID
]

# List all monitoring alert policies
export extern "doctl monitoring alert list" []

# Update a monitoring alert policy
export extern "doctl monitoring alert update" [
  --compare: string@[GreaterThan LessThan] # Threshold comparison direction
  --description: string # Alert description
  --emails*: list<string> # Notification email addresses
  --enabled[=]: bool # Enable or disable alert policy
  --entities*: list<string> # Monitored Droplet IDs
  --slack-channels*: list<string> # Slack channels
  --slack-urls*: list<string> # Slack webhook URLs
  --tags*: list<string> # Monitored Droplet tags
  --type: string # Metric type identifier
  --value: float # Threshold value
  --window: string@[5m 10m 30m 1h] # Evaluation window
  alert_uuid: string # Alert policy UUID
]

# Manage DigitalOcean Projects and assigned cloud resources
export extern "doctl projects" []

# Create a new DigitalOcean Project
export extern "doctl projects create" [
  --description: string # Optional description of project
  --environment: string@[Development Staging Production] # Project lifecycle environment
  --name: string # Project name
  --purpose: string # Purpose of the project (e.g. 'Web Application')
]

# Delete project(s)
export extern "doctl projects delete" [
  --force(-f) # Skip confirmation prompt
  ...project_ids: string # Project UUID(s)
]

# Retrieve details of a project (use 'default' for the default project)
export extern "doctl projects get" [
  project_id: string # Project UUID or 'default'
]

# List all projects in the account
export extern "doctl projects list" []

# Manage resources assigned to a project
export extern "doctl projects resources" []

# Assign cloud resources by URN to a project
export extern "doctl projects resources assign" [
  --resource*: string # Resource URN (e.g. do:droplet:12345, do:kubernetes:uuid)
  project_id: string # Target project UUID
]

# Resolve a resource URN
export extern "doctl projects resources get" [
  urn: string # Resource URN (do:<type>:<id>)
]

# List all resources assigned to a project
export extern "doctl projects resources list" [
  project_id: string # Project UUID or 'default'
]

# Update metadata or default flag of an existing project
export extern "doctl projects update" [
  --description: string # Updated project description
  --environment: string@[Development Staging Production] # Updated environment
  --is-default[=]: bool # Mark project as the account's default project
  --name: string # Updated project name
  --purpose: string # Updated purpose
  project_id: string # Project UUID
]

# Display commands for managing DigitalOcean Container Registry (DOCR)
export extern "doctl registry(reg)" []

# Create a private DigitalOcean Container Registry
export extern "doctl registry create" [
  --region: string@$DOCTL_REGIONS | string # Storage region slug for registry
  --subscription-tier: string@[starter basic professional] # Registry subscription tier slug
  registry_name: string # Globally unique registry name
]

# Delete the DigitalOcean Container Registry
export extern "doctl registry delete" [
  --force(-f) # Delete registry and all images without confirmation
  registry_name?: string # Optional registry name
]

# Generate Docker config.json credentials for the registry
export extern "doctl registry docker-config" [
  --expiry-seconds: int # Issue token expiring after N seconds
  --read-write # Request read-write push/pull credentials (default read-only)
  registry_name?: string # Optional registry name
]

# Manage unreferenced blob garbage collection runs on Container Registry
export extern "doctl registry garbage-collection" []

# Retrieve any currently active garbage collection run
export extern "doctl registry garbage-collection get-active" [
  registry_name?: string # Optional registry name
]

# List past and current garbage collection runs
export extern "doctl registry garbage-collection list" [
  registry_name?: string # Optional registry name
]

# Start an online garbage collection pass on Container Registry
export extern "doctl registry garbage-collection start" [
  --exclude-untagged-manifests # Only delete unreferenced blobs, keeping untagged manifests
  --force(-f) # Skip confirmation prompt
  --include-untagged-manifests # Also delete untagged image manifests
  registry_name?: string # Optional registry name
]

# Cancel or update a running garbage collection pass
export extern "doctl registry garbage-collection update" [
  --cancel # Cancel active garbage collection run
  gc_uuid: string # Garbage collection run UUID
]

# Retrieve details of the Container Registry
export extern "doctl registry get" [
  registry_name?: string # Optional registry name
]

# Output a Kubernetes Secret manifest containing registry pull credentials
export extern "doctl registry kubernetes-manifest" [
  --name: string # Secret resource name (default registry-<name>)
  --namespace: string # Target Kubernetes namespace (default default)
  registry_name?: string # Optional registry name
]

# Log local Docker or Podman client into DigitalOcean Container Registry
export extern "doctl registry login" [
  --expiry-seconds: int # Token validity in seconds
  --never-expire # Issue non-expiring credentials
  --read-only # Request pull-only credentials
  registry_name?: string # Optional registry name
]

# Log local Docker or Podman client out of DigitalOcean Container Registry
export extern "doctl registry logout" [
  registry_name?: string # Optional registry name
]

# List available Container Registry regions and subscription tiers
export extern "doctl registry options" []

# List regions available for hosting Container Registry storage
export extern "doctl registry options available-regions" []

# List Container Registry subscription tiers and storage quotas
export extern "doctl registry options subscription-tiers" []

# Manage repositories, tags, and image digests inside Container Registry
export extern "doctl registry repository" []

# Delete an OCI image manifest by sha256 digest
export extern "doctl registry repository delete-manifest" [
  --force(-f) # Skip confirmation prompt
  repository: string # Repository name
  ...digests: string # Manifest sha256 digest(s)
]

# Delete image tag(s) from a repository
export extern "doctl registry repository delete-tag" [
  --force(-f) # Skip confirmation prompt
  repository: string # Repository name
  ...tags: string # Image tag(s) to delete
]

# List repositories in the Container Registry (deprecated v1 endpoint)
export extern "doctl registry repository list" []

# List OCI manifests and digests in a repository
export extern "doctl registry repository list-manifests" [
  repository: string # Repository name
]

# List image tags in a repository
export extern "doctl registry repository list-tags" [
  repository: string # Repository name
]

# List repositories in the Container Registry (v2 endpoint)
export extern "doctl registry repository list-v2" []

# View or change the Container Registry subscription tier
export extern "doctl registry tier" []

# Retrieve the current subscription tier of the Container Registry
export extern "doctl registry tier get" []

# Upgrade or downgrade the Container Registry subscription tier
export extern "doctl registry tier update" [
  tier_slug: string@[starter basic professional] # Target subscription tier slug
]

# Display commands for DigitalOcean Functions serverless platform
@example "Connect local serverless support to a functions namespace" "doctl sls connect"
@example "Deploy a functions project to your functions namespace" "doctl sls deploy"
@example "Obtain metadata of a functions project" "doctl sls get-metadata"
@example "Provide information about serverless support" "doctl sls status"
export extern "doctl serverless(sls sbx)" []

# Inspect past serverless function invocation activations
export extern "doctl serverless activations" []

# Retrieve full activation record by activation ID
export extern "doctl serverless activations get" [
  --last # Fetch most recent activation
  --logs # Print activation stdout/stderr logs only
  --quiet(-q) # Suppress non-error messages
  --result # Print activation JSON return payload only
  activation_id?: string # Activation ID
]

# List recent serverless function activations
export extern "doctl serverless activations list" [
  --count # Display total count of matching activations only
  --full(-f) # Include full activation result and logs
  --limit(-l): int # Max activations to return (max 200)
  --since: int # Unix epoch ms lower bound
  --skip(-s): int # Number of activations to skip
  --upto: int # Unix epoch ms upper bound
  function_or_package?: string # Optional function or package filter
]

# Fetch or follow logs from serverless activations
export extern "doctl serverless activations logs" [
  --follow(-f) # Poll continuously for new activation logs
  --function: string # Filter logs to specific function
  --last(-l) # Fetch logs from most recent activation
  --limit(-n): int # Number of activations to fetch logs for
  --package: string # Filter logs to specific package
  --strip(-r) # Strip timestamp/stream metadata prefix from log lines
  activation_id?: string # Optional activation ID
]

# Retrieve the return value JSON of an activation
export extern "doctl serverless activations result" [
  --last(-l) # Fetch result of most recent activation
  --limit(-n): int # Number of results to fetch
  --quiet(-q) # Suppress non-error messages
  activation_id?: string # Optional activation ID
]

# Connect local serverless sandbox state to a remote Functions namespace
export extern "doctl serverless connect" [
  namespace?: string # Namespace ID or label to connect to
]

# Deploy a local serverless Functions project directory to the cloud
export extern "doctl serverless deploy" [
  --apihost: string # Override Functions API host
  --auth: string # Override Functions auth token
  --build-env: path # Path to build-time .env file
  --env: path # Path to runtime .env file
  --exclude: string # Comma-separated package/function patterns to skip
  --include: string # Comma-separated package/function patterns to deploy
  --incremental # Deploy only functions modified since last deploy
  --insecure # Skip TLS certificate verification
  --remote-build # Execute function build steps remotely in cloud runtime
  --verbose-build # Show verbose build script output
  --verbose-zip # Show files added during zip packaging
  --yarn # Use yarn instead of npm for Node.js function builds
  project_dir: directory # Path to local serverless project root
]

# List, inspect, and invoke deployed serverless functions
export extern "doctl serverless functions" []

# Get metadata, code, or public web URL of a deployed function
export extern "doctl serverless functions get" [
  --code # Save or print deployed function source code
  --save # Save function artifact locally
  --save-as: path # Save function artifact to specific file path
  --save-env: path # Save function environment variables to file
  --save-env-json: path # Save function environment variables as JSON
  --url(-u) # Print the public HTTPS invocation URL of the function
  function_name: string # Deployed function name ([package/]function)
]

# Invoke a deployed serverless function and print its response
export extern "doctl serverless functions invoke" [
  --full(-f) # Print full activation record instead of just result JSON
  --no-wait(-n) # Trigger asynchronous non-blocking invocation
  --param(-p)*: [key: string ":" value: text] # Inline parameter key:value pairs
  --param-file(-P): path # JSON file containing invocation parameters
  function_name: string # Deployed function name ([package/]function)
]

# List all functions deployed in the connected serverless namespace
export extern "doctl serverless functions list" [
  --count # Print total function count only
  --limit(-l): int # Max functions to list
  --name # Sort by function name
  --name-sort(-n) # Sort results alphabetically by name
  --skip(-s): int # Offset count
  package_name?: string # Optional package name filter
]

# Scaffold a new local DigitalOcean Functions project directory
export extern "doctl serverless init" [
  --language(-l): string@[go js php python typescript] # Sample function runtime language
  --overwrite # Overwrite existing files in target directory
  project_dir: directory # Directory to initialize project in
]

# Install the DigitalOcean serverless sandbox plugin locally
export extern "doctl serverless install" []

# Manage cloud Functions namespaces
export extern "doctl serverless namespaces" []

# Create a new serverless Functions namespace
export extern "doctl serverless namespaces create" [
  --label: string # Human-readable label for namespace
  --region: string@$DOCTL_REGIONS | string # Datacenter region slug
]

# Delete a serverless Functions namespace
export extern "doctl serverless namespaces delete" [
  --force(-f) # Skip confirmation prompt
  namespace_id: string # Namespace ID
]

# List serverless Functions namespaces on the account
export extern "doctl serverless namespaces list" []

# List datacenter regions supporting DigitalOcean Functions
export extern "doctl serverless namespaces list-regions" []

# Show current serverless plugin installation and connected namespace status
export extern "doctl serverless status" [
  --languages(-l) # Also print supported function runtime versions
]

# Remove deployed functions or packages from the connected namespace
export extern "doctl serverless undeploy" [
  --all # Remove every function, package, and trigger in namespace
  --clean-triggers # Also remove orphaned triggers
  --force(-f) # Skip confirmation prompt
  --packages # Interpret positional arguments as package names
  --triggers # Interpret positional arguments as trigger names
  ...targets: string # Function, package, or trigger names to undeploy
]

# Upgrade the local serverless sandbox plugin to the latest compatible version
export extern "doctl serverless upgrade" []

# Watch a local Functions project directory and redeploy automatically on file edits
export extern "doctl serverless watch" [
  --build-env: path # Path to build-time .env file
  --env: path # Path to runtime .env file
  --exclude: string # Patterns to exclude from deployment
  --include: string # Patterns to include in deployment
  --remote-build # Execute builds remotely
  project_dir?: directory # Local Functions project directory (default .)
]

# Display the current doctl version
export extern "doctl version" []

# Display commands for managing Virtual Private Cloud (VPC) networks and peerings
export extern "doctl vpcs" []

# Create a new VPC network in a region
@example "Create a VPC network with a specific name, region, and IP range" "doctl vpcs create --name <vpc_name> --region <nyc1> --ip-range <10_116_0_0_20>"
export extern "doctl vpcs create" [
  --description: string # Free-text VPC description
  --ip-range: string # Private RFC1918 IPv4 CIDR block (auto-assigned if omitted)
  --name: string # VPC network name
  --region: string@$DOCTL_REGIONS | string # Datacenter region slug
]

# Delete a VPC network
@example "Delete a VPC network" "doctl vpcs delete <vpc_id>"
export extern "doctl vpcs delete" [
  --force(-f) # Skip confirmation prompt
  vpc_uuid: string # VPC UUID
]

# Retrieve details of a VPC network
@example "Retrieve details of a specific VPC network" "doctl vpcs get <vpc_id>"
export extern "doctl vpcs get" [
  vpc_uuid: string # VPC UUID
]

# List all VPC networks on the account
export extern "doctl vpcs list" []

# Partially update name, description, or default flag of a VPC
export extern "doctl vpcs patch" [
  --default[=]: bool # Mark VPC as default network for its region
  --description: string # Updated VPC description
  --name: string # Updated VPC name
  vpc_uuid: string # VPC UUID
]

# Manage VPC Peering connections between two VPC networks
export extern "doctl vpcs peerings" []

# Create a peering connection between two VPCs
export extern "doctl vpcs peerings create" [
  --vpc-ids*: list<string> # Pair of comma-separated VPC UUIDs to peer
  peering_name: string # Name for the VPC peering
]

# Delete a VPC peering connection
export extern "doctl vpcs peerings delete" [
  --force(-f) # Skip confirmation prompt
  peering_id: string # VPC peering UUID
]

# Retrieve details of a VPC peering connection
export extern "doctl vpcs peerings get" [
  peering_id: string # VPC peering UUID
]

# List VPC peering connections
export extern "doctl vpcs peerings list" [
  --region: string@$DOCTL_REGIONS | string # Filter peerings by region slug
  --vpc-id: string # List peerings involving a specific VPC UUID
]

# Rename a VPC peering connection
export extern "doctl vpcs peerings update" [
  --name: string # Updated peering name
  peering_id: string # VPC peering UUID
]

# Update name, description, or default status of a VPC network
@example "Update the name of a specific VPC network" "doctl vpcs update <vpc_id> --name <new_name>"
export extern "doctl vpcs update" [
  --default[=]: bool # Set VPC as region default
  --description: string # Updated description
  --name: string # Updated VPC name
  vpc_uuid: string # VPC UUID
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
