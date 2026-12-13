# Nushell completion module for Fly.io CLI (flyctl / fly)

const FLY_REGIONS = {
  ams: "Amsterdam, Netherlands"
  arn: "Stockholm, Sweden"
  atl: "Atlanta, Georgia (US)"
  bog: "Bogota, Colombia"
  bom: "Mumbai, India"
  bos: "Boston, Massachusetts (US)"
  cdg: "Paris, France"
  den: "Denver, Colorado (US)"
  dfw: "Dallas, Texas (US)"
  ewr: "Secaucus, New Jersey (US)"
  eze: "Ezeiza, Argentina"
  fra: "Frankfurt, Germany"
  gdl: "Guadalajara, Mexico"
  gig: "Rio de Janeiro, Brazil"
  gru: "Sao Paulo, Brazil"
  hkg: "Hong Kong, Hong Kong"
  iad: "Ashburn, Virginia (US)"
  jnb: "Johannesburg, South Africa"
  lax: "Los Angeles, California (US)"
  lhr: "London, United Kingdom"
  mad: "Madrid, Spain"
  mia: "Miami, Florida (US)"
  nrt: "Tokyo, Japan"
  ord: "Chicago, Illinois (US)"
  otp: "Bucharest, Romania"
  phx: "Phoenix, Arizona (US)"
  qro: "Queretaro, Mexico"
  scl: "Santiago, Chile"
  sea: "Seattle, Washington (US)"
  sin: "Singapore, Singapore"
  sjc: "San Jose, California (US)"
  syd: "Sydney, Australia"
  waw: "Warsaw, Poland"
  yul: "Montreal, Canada"
  yyz: "Toronto, Canada"
}

const FLY_VM_SIZES = {
  shared-cpu-1x: "Shared 1 vCPU, 256MB RAM"
  shared-cpu-2x: "Shared 2 vCPU, 512MB RAM"
  shared-cpu-4x: "Shared 4 vCPU, 1GB RAM"
  shared-cpu-8x: "Shared 8 vCPU, 2GB RAM"
  performance-1x: "Dedicated 1 vCPU, 2GB RAM"
  performance-2x: "Dedicated 2 vCPU, 4GB RAM"
  performance-4x: "Dedicated 4 vCPU, 8GB RAM"
  performance-8x: "Dedicated 8 vCPU, 16GB RAM"
  performance-16x: "Dedicated 16 vCPU, 32GB RAM"
  a100-40gb: "NVIDIA A100 40GB PCIe GPU"
  a100-80gb: "NVIDIA A100 80GB SXM4 GPU"
  l40s: "NVIDIA L40S 48GB GPU"
  a10: "NVIDIA A10 24GB GPU"
}

const FLY_STRATEGIES = {
  canary: "Deploy single canary machine before rolling rest"
  rolling: "Incremental batch rolling update"
  bluegreen: "Zero-downtime parallel fleet cutover"
  immediate: "Replace all machines simultaneously without health checks"
}

def load-fly-toml [config_path?: string]: nothing -> record {
  let target = (if ($config_path | default "" | is-not-empty) {
    $config_path | path expand
  } else {
    "fly.toml"
  })
  if not ($target | path exists) {
    return {}
  }
  try { open $target } catch { {} }
}

@refresh --watch [fly.toml]
def fly-apps [--config: string]: nothing -> table<app: string, region: string, description: string> {
  let doc = (load-fly-toml $config)
  let app = ($doc.app? | default "" | into string)
  let reg = ($doc.primary_region? | default "" | into string)
  if ($app | is-empty) {
    []
  } else {
    let reg_note = (if ($reg | is-not-empty) { $" [primary_region: ($reg)]" } else { "" })
    [{app: $app, region: $reg, description: $"Fly app from fly.toml($reg_note)"}]
  }
}

@refresh --watch [fly.toml]
def fly-configured-regions [--config: string]: nothing -> table<region: string, description: string> {
  let doc = (load-fly-toml $config)
  let reg = ($doc.primary_region? | default "" | into string)
  if ($reg | is-empty) {
    []
  } else {
    [{region: $reg, description: "Primary region from fly.toml"}]
  }
}

@refresh --watch [fly.toml]
def fly-processes [--config: string]: nothing -> table<name: string, description: string> {
  let doc = (load-fly-toml $config)
  let procs = ($doc.processes? | default {})
  mut rows = []
  for entry in ($procs | transpose k v) {
    $rows = ($rows | append {
      name: ($entry.k | into string)
      description: $"Process group command: ($entry.v | into string)"
    })
  }
  if ($rows | is-empty) and (($doc.app? | default "") | is-not-empty) {
    $rows = [{name: "app", description: "Default Fly process group"}]
  }
  $rows
}

@refresh --watch [fly.toml]
def fly-env-keys [--config: string]: nothing -> table<key: string, description: string> {
  let doc = (load-fly-toml $config)
  let env_tbl = ($doc.env? | default {})
  mut rows = []
  for entry in ($env_tbl | transpose k v) {
    $rows = ($rows | append {
      key: ($entry.k | into string)
      description: $"fly.toml [env] = ($entry.v | into string)"
    })
  }
  $rows
}

@refresh --watch [fly.toml]
def fly-ports [--config: string]: nothing -> table<port: string, description: string> {
  let doc = (load-fly-toml $config)
  mut seen = []
  mut rows = []
  let http_port = ($doc.http_service?.internal_port? | default null)
  if $http_port != null {
    let p = ($http_port | into string)
    $seen = ($seen | append $p)
    $rows = ($rows | append {port: $p, description: "http_service.internal_port in fly.toml"})
  }
  for svc in ($doc.services? | default []) {
    let ip = ($svc.internal_port? | default null)
    if $ip != null {
      let p = ($ip | into string)
      if not ($p in $seen) {
        $seen = ($seen | append $p)
        let proto = ($svc.protocol? | default "tcp")
        $rows = ($rows | append {port: $p, description: $"[[services]] ($proto) internal_port in fly.toml"})
      }
    }
  }
  $rows
}

type fly-region = string@fly-configured-regions.region | string@$FLY_REGIONS | string
type fly-app = string@fly-apps.app | string
type fly-env-key = string@fly-env-keys.key | string
type fly-process = string@fly-processes.name | string
type fly-port = string@fly-ports.port | int
type fly-kv = [key: fly-env-key "=" value: string]

# Fly.io platform CLI
@global
export extern flyctl [
  --app(-a): fly-app # Application name to operate on
  --config(-c): path # Path to application configuration file (fly.toml)
  --access-token(-t): string # Fly API access token
  --debug # Print debug logs and stack traces
  --verbose # Verbose output
  --json(-j) # Render command output as JSON
  --local-only # Perform builds and operations using local docker daemon only
]

export alias fly = flyctl

# Create and configure a new app from source code or a Docker image
@example "Launch an application from a specific Dockerfile (the default path is the current working directory)" "flyctl launch --dockerfile <path_to_dockerfile>"
export extern "flyctl launch" [
  --name: string # Explicit application name
  --org(-o): string # Target Fly organization slug
  --region(-r): fly-region # Primary deployment region
  --image: string # Pre-built container image to deploy
  --dockerfile: path # Path to Dockerfile
  --copy-config # Use an existing fly.toml when initializing
  --no-deploy # Generate config and create app without deploying immediately
  --ha[=]: bool # Create spare machines for high availability
  --vm-size: string@$FLY_VM_SIZES | string # Initial machine VM size preset
  --vm-memory: string # Machine memory allocation
  --internal-port: int # Application internal HTTP listening port
  --env(-e)*: fly-kv # Set initial environment variables
  --now # Deploy immediately without confirmation prompt
  --yes(-y) # Accept all defaults automatically
  --from: string # Git repository URL template
]

# Deploy Fly applications from source or pre-built image
@example "Deploy the Fly applications from a specific Dockerfile" "flyctl deploy --dockerfile <path_to_dockerfile>"
export extern "flyctl deploy" [
  working_directory?: directory # Source directory containing Dockerfile or fly.toml
  --image(-i): string # Pre-built Docker image reference
  --dockerfile: path # Path to Dockerfile
  --strategy: string@$FLY_STRATEGIES # Deployment rollout strategy
  --region(-r)*: list<fly-region> # Target deployment regions
  --process-groups*: list<string@fly-processes.name | string> # Restrict deploy to specific process groups
  --env(-e)*: fly-kv # Environment variable KEY=VALUE overrides
  --build-arg*: [key: string "=" value: string] # Docker build-time variables
  --build-secret*: [key: string "=" value: string] # Docker BuildKit secrets
  --build-target: string # Multi-stage Dockerfile target stage
  --build-only # Build and push image without updating machines
  (--remote-only | --local-only)? # Remote builder vs local Docker daemon
  --depot: string@[true false auto] # Build with Depot builders
  --[no-]cache # Enable or bypass Docker layer cache
  --ha[=]: bool # Provision redundant high-availability machines
  --smoke-checks[=]: bool # Run smoke checks during rollout
  --detach # Return immediately without monitoring deployment
  --wait-timeout: string # Timeout waiting for machines to become healthy
  --release-command-timeout: string # Timeout for release_command execution
  --vm-size: string@$FLY_VM_SIZES | string # Machine VM preset
  --vm-cpus: int # Machine vCPU count
  --vm-cpukind: string@[shared performance] # CPU scheduling class
  --vm-memory: string # Memory size (e.g. 512mb, 2gb)
  --yes(-y) # Assume yes to interactive confirmations
]

# Show application status and running Machine summary
@example "View the status of a specific running application" "flyctl status --app <app_name>"
export extern "flyctl status" [
  --all # Include stopped and destroyed machines
  --watch # Refresh status continuously
  --rate: int # Poll interval in seconds for --watch
]

# View application log stream
export extern "flyctl logs" [
  --region(-r): fly-region # Filter logs to region code
  --machine(-i --instance): string # Filter logs to specific Machine ID
  --no-tail(-n) # Fetch recent buffered log lines and exit
]

# Open browser to current deployed application URL
export extern "flyctl open" [
  relative_uri?: string # Optional path suffix to append to app hostname
  --https # Open over HTTPS
]

# Display detailed application networking and configuration summary
export extern "flyctl info" []

# Open web browser on Fly.io dashboard for this app
export extern "flyctl dashboard" [
  target?: string@[metrics] # Optional dashboard sub-view
]

# Diagnostic checks for local environment, Docker, and WireGuard connectivity
export extern "flyctl doctor" []

# Show flyctl version details
export extern "flyctl version" []

# Test ICMP connectivity to Fly private WireGuard 6PN mesh hosts
export extern "flyctl ping" [
  target?: string # 6PN hostname or IPv6 address
  --count(-n): int # Number of echo requests to send
  --interval: string # Interval between packets
  --org(-o): string # Organization slug
]

# Make DNS requests against Fly.io internal .internal DNS server
export extern "flyctl dig" [
  type_or_name: string@[A AAAA TXT CNAME SRV PTR SOA NS MX] | string # Record type or hostname
  name?: string # Hostname when record type was given first
  --org(-o): string # Organization slug
  --short(-s) # Print compact record answers only
]

# Proxies connections to a Fly Machine over WireGuard tunnel
export extern "flyctl proxy" [
  ports: [(local: fly-port ":")? remote: fly-port] # Local:remote or single port spec
  remote_host?: string # Optional internal destination hostname
  --bind-addr(-b): string # Local IP address to bind proxy listener to
  --org(-o): string # Organization slug
  --select(-s) # Prompt interactively to pick target Machine
  --watch-stdin # Exit proxy when stdin closes
]

# Get or put files on a remote VM over SSH SFTP
export extern "flyctl sftp" []
export extern "flyctl sftp shell" [--address(-A): string, --select(-s)]
export extern "flyctl sftp get" [remote_path: string, local_path?: path, --address(-A): string, --select(-s)]
export extern "flyctl sftp put" [local_path: path, remote_path: string, --address(-A): string, --select(-s)]
export extern "flyctl sftp find" [remote_dir?: string, --address(-A): string, --select(-s)]

# Run an interactive console inside an ephemeral or existing Machine
export extern "flyctl console" [
  --command(-C): string # Command to execute in console session
  --machine: string # Connect to an existing Machine ID
  --select(-s) # Select Machine from interactive list
  --user(-u): string # Unix user to run console as
  --dockerfile: path # Custom image Dockerfile for ephemeral console
  --image: string # Container image for ephemeral console
  --vm-size: string@$FLY_VM_SIZES | string # Size for ephemeral machine
]

# Manage Fly Applications
export extern "flyctl apps" []
export extern "flyctl apps create" [name?: string, --org(-o): string, --network: string, --machines]
export extern "flyctl apps destroy" [app: fly-app, --yes(-y)]
export extern "flyctl apps errors" []
export extern "flyctl apps list" [--org(-o): string]
export extern "flyctl apps move" [app: fly-app, --org(-o): string, --yes(-y)]
export extern "flyctl apps open" [relative_uri?: string]
export extern "flyctl apps releases" [--image]
export extern "flyctl apps restart" [app?: fly-app, --force-stop, --skip-health-checks]
export extern "flyctl apps services" []

# Manage Fly Machines (individual Firecracker microVMs)
export extern "flyctl machine(machines m)" []
export extern "flyctl machine api-proxy" [--org(-o): string, --quiet(-q)]
export extern "flyctl machine clone" [id?: string, --region(-r): fly-region, --name(-n): string, --process-group: string@fly-processes.name | string, --from-snapshot: string, --attach-volume: string, --select]
export extern "flyctl machine cordon" [id?: string, --select]
export extern "flyctl machine uncordon" [id?: string, --select]
export extern "flyctl machine create" [
  image: string
  ...command: string
  --name(-n): string
  --region(-r): fly-region
  --vm-size: string@$FLY_VM_SIZES | string
  --vm-cpus: int
  --vm-memory: string
  --env(-e)*: fly-kv
  --port(-p)*: string
  --volume(-v)*: string
  --autostart[=]: bool
  --autostop: string@[off stop suspend]
  --restart: string@[no always on-failure]
]
export extern "flyctl machine run" [
  image: string
  ...command: string
  --name(-n): string
  --region(-r): fly-region
  --vm-size: string@$FLY_VM_SIZES | string
  --vm-cpus: int
  --vm-memory: string
  --env(-e)*: fly-kv
  --port(-p)*: string
  --volume(-v)*: string
  --rm # Automatically destroy Machine on exit
  --shell # Open interactive shell inside new Machine
  --detach(-d)
]
export extern "flyctl machine destroy" [...ids: string, --force(-f), --image: string, --select]
export extern "flyctl machine remove" [...ids: string, --force(-f), --select]
export extern "flyctl machine exec" [id: string, command: string, --timeout: int]
export extern "flyctl machine kill" [id?: string, --signal(-s): string@signals, --select]
export extern "flyctl machine list" [--quiet(-q)]
export extern "flyctl machine restart" [...ids: string, --force, --signal(-s): string@signals, --time-out: int, --skip-health-checks]
export extern "flyctl machine start" [...ids: string]
export extern "flyctl machine status" [id?: string, --display-config(-d), --select]
export extern "flyctl machine stop" [...ids: string, --signal(-s): string@signals, --timeout: string, --wait-timeout: string]
export extern "flyctl machine suspend" [...ids: string, --wait-timeout: string]
export extern "flyctl machine update" [id?: string, --image(-i): string, --vm-size: string@$FLY_VM_SIZES | string, --vm-cpus: int, --vm-memory: string, --env(-e)*: fly-kv, --autostart: bool, --autostop: string@[off stop suspend], --yes(-y), --select]
export extern "flyctl machine wait" [id?: string, --state(-s): string@[started stopped destroyed suspended], --wait-timeout: string]
export extern "flyctl machine leases" []
export extern "flyctl machine leases view" [...ids: string]
export extern "flyctl machine leases clear" [...ids: string]

# Scale application Machine counts, VM presets, and RAM allocations
export extern "flyctl scale" []
export extern "flyctl scale count" [
  ...targets: [group: fly-process "=" count: int] | int # Count or group=count pairs
  --region(-r)*: list<fly-region> # Regions to apply count changes to
  --process-group(-g): string@fly-processes.name | string # Target process group
  --max-per-region: int # Cap machines scheduled in any single region
  --with-new-volumes # Create new volumes when scaling stateful apps up
  --yes(-y) # Confirm scaling changes without prompting
]
export extern "flyctl scale memory" [
  memory: string # Memory allocation (e.g. 512, 1024, 2gb)
  --process-group(-g): string@fly-processes.name | string # Target process group
]
export extern "flyctl scale show" []
export extern "flyctl scale vm" [
  size_name?: string@$FLY_VM_SIZES | string # Machine size preset name
  --vm-cpus: int # Explicit vCPU count
  --vm-cpukind: string@[shared performance] # CPU kind
  --vm-memory: string # Memory size
  --process-group(-g): string@fly-processes.name | string # Process group to resize
]

# Manage application encrypted runtime secrets
export extern "flyctl secrets" []
export extern "flyctl secrets list" []
export extern "flyctl secrets set" [
  ...secrets: fly-kv # KEY=VALUE encrypted secret definitions
  --stage # Stage secrets without immediately restarting machines
  --detach # Return without monitoring rollout
]
export extern "flyctl secrets unset" [
  ...keys: string@fly-env-keys.key | string # Secret variable names to delete
  --stage # Stage secret removal without deploying immediately
  --detach
]
export extern "flyctl secrets import" [
  --stage # Stage imported stdin KEY=VALUE pairs without deploying
  --detach
]
export extern "flyctl secrets deploy" [
  --detach # Trigger deployment of staged secret changes
]

# Manage persistent NVMe Fly Volumes
export extern "flyctl volumes(vol volume)" []
export extern "flyctl volumes create" [
  volume_name: string # Volume name (underscores only)
  --region(-r): fly-region # Region where physical NVMe volume lives
  --size(-s): int # Volume size in gigabytes
  --count(-n): int # Number of volumes to provision
  --[no-]encryption # Encrypt volume data at rest
  --require-unique-zone[=]: bool # Place volumes on distinct physical hosts
  --snapshot-id: string # Restore initial data from volume snapshot
  --snapshot-retention: int # Snapshot retention window in days
  --yes(-y)
]
export extern "flyctl volumes destroy" [id?: string, --yes(-y)]
export extern "flyctl volumes extend" [id?: string, --size(-s): int, --yes(-y)]
export extern "flyctl volumes fork" [id?: string, --name(-n): string, --region(-r): fly-region, --machines-only]
export extern "flyctl volumes list" [--all]
export extern "flyctl volumes restore" [volume_id?: string, --snapshot-id: string]
export extern "flyctl volumes show" [id?: string]
export extern "flyctl volumes update" [id: string, --snapshot-retention: int, --scheduled-snapshots: bool]
export extern "flyctl volumes snapshots" []
export extern "flyctl volumes snapshots list" [volume_id?: string]
export extern "flyctl volumes snapshots create" [volume_id: string]

# Manage Anycast public and private Fly IP addresses
export extern "flyctl ips" []
export extern "flyctl ips list" []
export extern "flyctl ips private" []
export extern "flyctl ips allocate-v4" [--shared, --region(-r): fly-region, --network: string, --yes(-y)]
export extern "flyctl ips allocate-v6" [--private, --region(-r): fly-region, --network: string, --org(-o): string]
export extern "flyctl ips release" [...addresses: string]

# Manage TLS/SSL custom domain certificates
export extern "flyctl certs" []
export extern "flyctl certs add" [hostname: string]
export extern "flyctl certs check" [hostname: string]
export extern "flyctl certs list" []
export extern "flyctl certs remove" [hostname: string, --yes(-y)]
export extern "flyctl certs setup" [hostname: string]
export extern "flyctl certs show" [hostname: string]

# Manage WireGuard SSH certificates, interactive SSH consoles, and SFTP
export extern "flyctl ssh" []
export extern "flyctl ssh console" [
  --command(-C): string # Run single remote command over SSH
  --address(-A): string # Target specific 6PN IP or hostname
  --region(-r): fly-region # Connect to Machine in region
  --machine: string # Connect to specific Machine ID
  --select(-s) # Interactively pick target Machine
  --pty # Allocate pseudo-terminal for --command
  --user(-u): string # Remote Unix account username
  --quiet(-q)
]
export extern "flyctl ssh issue" [org?: string, path?: path, --agent, --dotssh, --hours: int, --overwrite, --username(-u): list<string>]
export extern "flyctl ssh log" [--org(-o): string]
export extern "flyctl ssh sftp" []
export extern "flyctl ssh sftp shell" [--address(-A): string, --select(-s)]
export extern "flyctl ssh sftp get" [remote_path: string, local_path?: path, --address(-A): string, --select(-s)]
export extern "flyctl ssh sftp put" [local_path: path, remote_path: string, --address(-A): string, --select(-s)]
export extern "flyctl ssh sftp find" [remote_dir?: string, --address(-A): string, --select(-s)]

# Manage Fly Postgres clusters
export extern "flyctl postgres(pg)" []
export extern "flyctl postgres create" [--name(-n): string, --org(-o): string, --region(-r): fly-region, --vm-size: string@$FLY_VM_SIZES | string, --volume-size: int, --initial-cluster-size: int, --flex, --stolon]
export extern "flyctl postgres list" []
export extern "flyctl postgres connect" [--database(-d): string, --user(-u): string, --password(-p): string]
export extern "flyctl postgres attach" [postgres_app: string, --database-name: string, --database-user: string, --variable-name: string, --yes(-y)]
export extern "flyctl postgres detach" [postgres_app: string]
export extern "flyctl postgres events" [--compact]
export extern "flyctl postgres failover" []
export extern "flyctl postgres import" [source_uri: string, --region(-r): fly-region, --vm-size: string@$FLY_VM_SIZES | string, --clean, --no-owner]
export extern "flyctl postgres restart" [--force]
export extern "flyctl postgres config(Config)" []
export extern "flyctl postgres config show" []
export extern "flyctl postgres config update" [--max-connections: int, --shared-buffers: string, --wal-level: string@[minimal replica logical], --log-min-duration-statement: int, --yes(-y)]
export extern "flyctl postgres db" []
export extern "flyctl postgres db list" []
export extern "flyctl postgres db create" [name: string]
export extern "flyctl postgres users" []
export extern "flyctl postgres users list" []
export extern "flyctl postgres users create" [username: string, --superuser]
export extern "flyctl postgres barman" []
export extern "flyctl postgres barman create" [--org(-o): string, --region(-r): fly-region, --vm-size: string@$FLY_VM_SIZES | string, --volume-size: int]
export extern "flyctl postgres barman check" []
export extern "flyctl postgres barman show" []
export extern "flyctl postgres barman backup" []
export extern "flyctl postgres barman recover" [--primary-machine-id: string, --target-time: string]
export extern "flyctl postgres barman switch-wal" []

# Manage Upstash for Redis clusters on Fly.io
export extern "flyctl redis" []
export extern "flyctl redis create" [--name(-n): string, --org(-o): string, --region(-r): fly-region, --replica-regions: list<fly-region>, --enable-eviction, --disable-eviction, --no-replicas]
export extern "flyctl redis destroy" [name: string, --yes(-y)]
export extern "flyctl redis list" [--org(-o): string]
export extern "flyctl redis plans" []
export extern "flyctl redis status" [name: string]
export extern "flyctl redis connect" [name?: string, --org(-o): string, --region(-r): fly-region]
export extern "flyctl redis proxy" [name?: string, --org(-o): string, --region(-r): fly-region]
export extern "flyctl redis reset" [name: string]
export extern "flyctl redis update" [name: string, --replica-regions: list<fly-region>, --enable-eviction, --disable-eviction]

# Manage Tigris S3-compatible global object storage buckets
export extern "flyctl storage" []
export extern "flyctl storage create" [--name(-n): string, --org(-o): string, --public, --shadow-access-key: string, --shadow-secret-key: string, --shadow-endpoint: string, --shadow-region: string, --yes(-y)]
export extern "flyctl storage dashboard" [bucket_name?: string, --org(-o): string]
export extern "flyctl storage destroy" [name?: string, --yes(-y)]
export extern "flyctl storage list" [--org(-o): string]
export extern "flyctl storage status" [name?: string]
export extern "flyctl storage update" [name: string, --public, --private, --clear-shadow]

# Manage WireGuard peer tunnels into Fly 6PN private networks
export extern "flyctl wireguard" []
export extern "flyctl wireguard create" [org?: string, region?: fly-region, name?: string, file?: path, --network: string]
export extern "flyctl wireguard list" [org?: string]
export extern "flyctl wireguard remove" [org?: string, name?: string]
export extern "flyctl wireguard reset" [org?: string]
export extern "flyctl wireguard token" []
export extern "flyctl wireguard token list" [org?: string]
export extern "flyctl wireguard token create" [org?: string, name?: string]
export extern "flyctl wireguard token delete" [org?: string, (--name: string | --token: string)?]
export extern "flyctl wireguard token update" [org?: string]
export extern "flyctl wireguard websockets" [mode: string@[enable disable]]

# Manage Fly Organizations and team invitations
export extern "flyctl orgs" []
export extern "flyctl orgs list" []
export extern "flyctl orgs show" [slug?: string]
export extern "flyctl orgs create" [name?: string]
export extern "flyctl orgs delete" [slug?: string]
export extern "flyctl orgs invite" [slug?: string, email?: string]
export extern "flyctl orgs remove" [slug?: string, email?: string]

# Manage authentication, Macaroon tokens, local config, images, health checks, and agent
export extern "flyctl auth" []
export extern "flyctl auth login" [--interactive(-i), --email: string, --password: string, --otp: string]
export extern "flyctl auth signup" []
export extern "flyctl auth logout" []
export extern "flyctl auth token" [--quiet(-q)]
export extern "flyctl auth whoami" []
export extern "flyctl auth docker" []

export extern "flyctl tokens" []
export extern "flyctl tokens list" [--scope: string@[app org user], --org(-o): string]
export extern "flyctl tokens revoke" [...ids: string]
export extern "flyctl tokens debug" [--token(-t): string, --file(-f): path]
export extern "flyctl tokens create" []
export extern "flyctl tokens create deploy" [--name(-n): string, --expiry(-x): string]
export extern "flyctl tokens create org" [org?: string, --name(-n): string, --expiry(-x): string]
export extern "flyctl tokens create readonly" [org?: string, --name(-n): string, --expiry(-x): string]
export extern "flyctl tokens create ssh" [--name(-n): string, --expiry(-x): string]
export extern "flyctl tokens create litefs-cloud" [--name(-n): string, --expiry(-x): string, --cluster(-C): string]

export extern "flyctl config" []
export extern "flyctl config display(show)" []
export extern "flyctl config env" []
export extern "flyctl config save" [--yes(-y)]
export extern "flyctl config validate" [--strict]

export extern "flyctl image" []
export extern "flyctl image show" []
export extern "flyctl image update" [--detach, --skip-health-checks, --yes(-y)]

export extern "flyctl checks" []
export extern "flyctl checks list" [--check-name: string]
export extern "flyctl checks handlers" []
export extern "flyctl checks handlers list" [--org(-o): string]
export extern "flyctl checks handlers create" [--type: string@[slack pagerduty], --organization(-o): string]
export extern "flyctl checks handlers delete" [org: string, handler_name: string]

export extern "flyctl agent" []
export extern "flyctl agent ping" []
export extern "flyctl agent start" []
export extern "flyctl agent daemon-start" []
export extern "flyctl agent run" [socket?: path]
export extern "flyctl agent restart" []
export extern "flyctl agent stop" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
