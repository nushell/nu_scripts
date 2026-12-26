# Completions for k3d (Lightweight K3s Kubernetes clusters in Docker)

const K3D_OUTPUT_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    json: "JSON structured output"
    yaml: "YAML structured output"
  }
}

const K3D_NODE_ROLES = {
  agent: "Worker agent node running workloads"
  server: "Control-plane server node running K3s API and etcd/sqlite"
}

const K3D_IMAGE_MODES = {
  auto: "Automatically choose direct or tools-node image import mode"
  direct: "Stream image archive directly into node containerd"
  tools: "Import via temporary k3d-tools helper container"
}

const K3D_NODE_FILTERS = {
  "server:*": "All K3s server control-plane nodes"
  "server:0": "Primary K3s server node 0"
  "agent:*": "All K3s worker agent nodes"
  "agent:0": "First K3s worker agent node 0"
  loadbalancer: "Cluster serverlb ingress proxy container"
  all: "All cluster nodes including loadbalancer"
}

type k3d-node-filter = string@$K3D_NODE_FILTERS | string

type k3d-port-spec = [
  ((host_ip: string ":")? host_port: int ":")?
  container_port: int
  ("/" proto: string@[tcp udp])?
  ("@" node_filters: list<k3d-node-filter>)?
]

type k3d-volume-spec = [
  (source: path ":")?
  destination: path
  ("@" node_filters: list<k3d-node-filter>)?
]

type k3d-k3s-arg = [
  arg: string
  ("@" node_filters: list<k3d-node-filter>)?
]

type k3d-env-spec = [
  key: string@env | string
  ("=" value: text)?
  ("@" node_filters: list<k3d-node-filter>)?
]

type k3d-label-spec = [
  key: string
  "="
  value: text
  ("@" node_filters: list<k3d-node-filter>)?
]

def k3d-kubeconfig-paths []: nothing -> list<string> {
  let raw = ($env.KUBECONFIG? | default "" | str trim)
  if ($raw | is-empty) {
    [("~/.kube/config" | path expand)]
  } else {
    $raw
    | split row ":"
    | each {|part| $part | split row ";" }
    | flatten
    | each {|p| $p | str trim }
    | where {|p| not ($p | is-empty) }
    | each {|p| $p | path expand }
  }
}

def k3d-local-config-files [explicit?: path]: nothing -> list<string> {
  let candidates = if ($explicit != null) and (($explicit | into string | str trim) != "") {
    [($explicit | into string | path expand)]
  } else {
    [
      "k3d.yaml"
      "k3d.yml"
      "k3d-config.yaml"
      "k3d-config.yml"
      ".k3d.yaml"
      (try { glob k3d-*.yaml } catch { [] })
      (try { glob k3d-*.yml } catch { [] })
    ]
    | flatten
    | each {|f| $f | into string }
    | uniq
  }
  $candidates | where {|f| $f | path exists }
}

# Discover k3d clusters from k3d.yaml configs and kubeconfig k3d-* contexts
@refresh 5sec --watch [~/.kube/config k3d.yaml k3d-config.yaml .k3d.yaml]
def k3d-clusters [--config(-c): path]: nothing -> table<name: string, description: string> {
  let from_cfg = (
    k3d-local-config-files $config
    | each {|f|
      try {
        let doc = (open --raw $f | from yaml)
        if ($doc | describe | str starts-with "record") {
          let cname = ($doc.metadata?.name? | default ($doc.name? | default "") | into string | str trim)
          if $cname != "" {
            let servers = ($doc.servers? | default 1)
            let agents = ($doc.agents? | default 0)
            let base = ($f | path basename)
            {name: $cname, description: $"From ($base) [servers=($servers), agents=($agents)]"}
          } else {
            null
          }
        } else {
          null
        }
      } catch {
        null
      }
    }
    | where {|x| $x != null }
  )

  let from_kc = (
    k3d-kubeconfig-paths
    | where {|p| $p | path exists }
    | each {|f|
      try {
        let doc = (open --raw $f | from yaml)
        if ($doc | describe | str starts-with "record") {
          let ctx_names = ($doc.contexts? | default [] | each {|c| $c.name? | default "" | into string })
          let cl_names = ($doc.clusters? | default [] | each {|c| $c.name? | default "" | into string })
          [$ctx_names $cl_names]
          | flatten
          | where {|n| $n | str starts-with "k3d-" }
          | each {|n|
            let stripped = ($n | str replace "k3d-" "")
            if $stripped != "" {
              {name: $stripped, description: $"From kubeconfig ($n)"}
            } else {
              null
            }
          }
          | where {|x| $x != null }
        } else {
          []
        }
      } catch {
        []
      }
    }
    | flatten
  )

  [$from_cfg $from_kc [{name: "k3s-default", description: "Default k3d cluster name"}]]
  | flatten
  | uniq-by name
}

# Discover k3d registries from k3d.yaml configs
@refresh 5sec --watch [k3d.yaml k3d-config.yaml .k3d.yaml]
def k3d-registries []: nothing -> table<name: string, description: string> {
  let from_cfg = (
    k3d-local-config-files
    | each {|f|
      try {
        let doc = (open --raw $f | from yaml)
        if ($doc | describe | str starts-with "record") {
          let base = ($f | path basename)
          let created = ($doc.registries?.create?.name? | default "" | into string | str trim)
          let used = ($doc.registries?.use? | default [] | each {|u| $u | into string | split row ":" | first })
          [
            (if $created != "" { {name: $created, description: $"Managed registry in ($base)"} } else { null })
            ($used | each {|u| if $u != "" { {name: $u, description: $"Referenced registry in ($base)"} } else { null } })
          ]
          | flatten
          | where {|x| $x != null }
        } else {
          []
        }
      } catch {
        []
      }
    }
    | flatten
  )

  [$from_cfg [{name: "k3d-registry.localhost", description: "Default local k3d OCI registry"}]]
  | flatten
  | uniq-by name
}

# Synthesize k3d node names from discovered k3d clusters
@refresh 5sec --watch [~/.kube/config k3d.yaml k3d-config.yaml .k3d.yaml]
def k3d-nodes []: nothing -> table<name: string, description: string> {
  k3d-clusters
  | each {|cl|
    let c = $cl.name
    [
      {name: $"k3d-($c)-server-0", description: $"Control-plane server 0 for cluster ($c)"}
      {name: $"k3d-($c)-agent-0", description: $"Worker agent 0 for cluster ($c)"}
      {name: $"k3d-($c)-serverlb", description: $"Load-balancer proxy node for cluster ($c)"}
    ]
  }
  | flatten
  | uniq-by name
}

# Shared cluster creation flags
type k3d-cluster-create-flags = (
  --agents(-a): int # Specify how many agent worker nodes to create
  --agents-memory: string # Memory limit imposed on agent nodes (e.g. 2g)
  --api-port: string # Specify the Kubernetes API server port exposed on the loadbalancer
  --config(-c): path # Path of a k3d config YAML file to use
  --env(-e)*: k3d-env-spec # Add environment variables to nodes (KEY[=VALUE][@NODEFILTER])
  --gpus: string # GPU devices to add to cluster node containers ('all' or device spec)
  --host-alias*: [ip: string ":" hostnames: list<string>] # Add ip:host[,host...] mappings to /etc/hosts
  --host-pid-mode # Enable host PID mode for server and agent container nodes
  --image(-i): string # Specify K3s container image used for the nodes
  --k3s-arg*: k3d-k3s-arg # Additional arguments passed to k3s process (ARG[@NODEFILTER])
  --k3s-node-label*: k3d-label-spec # Add Kubernetes node label (KEY=VALUE[@NODEFILTER])
  --kubeconfig-switch-context[=]: bool # Directly switch default kubeconfig current-context to new cluster
  --kubeconfig-update-default[=]: bool # Update default kubeconfig with details of the new cluster
  --label(-l)*: k3d-label-spec # Add Docker container label to node containers (KEY=VALUE[@NODEFILTER])
  --lb-config-override*: string # Dotted YAML path overrides for loadbalancer nginx/ports config
  --network: string # Join an existing container runtime network
  --no-image-volume # Do not create a volume for importing images
  --no-lb # Disable creation of the serverlb loadbalancer proxy
  --no-rollback # Disable automatic rollback actions when cluster creation fails
  --port(-p)*: k3d-port-spec # Map ports from node containers to host ([HOST:][HOSTPORT:]CONTAINERPORT[/PROTO][@NODEFILTER])
  --registry-config: path # Path to an extra registries.yaml file for K3s containerd
  --registry-create*: string # Create a k3d-managed registry and connect cluster to it (NAME[:HOST][:HOSTPORT])
  --registry-use*: string@k3d-registries.name | string # Connect to one or more existing k3d-managed registries
  --runtime-label*: k3d-label-spec # Add container runtime label to nodes
  --runtime-ulimit*: [name: string "=" soft: int ":" hard: int] # Set container runtime ulimit (ulimit=soft:hard)
  --servers(-s): int # Specify how many control-plane server nodes to create
  --servers-memory: string # Memory limit imposed on server nodes (e.g. 4g)
  --subnet: string # Subnet CIDR for newly created container network (or 'auto')
  --timeout: string # Maximum waiting time before aborting creation (e.g. 120s)
  --token: string # Specify K3s cluster shared secret token
  --volume(-v)*: k3d-volume-spec # Mount volumes into cluster nodes ([SOURCE:]DEST[@NODEFILTER])
  --wait[=]: bool # Wait for server nodes and loadbalancer to be ready before returning
)

# Run lightweight K3s Kubernetes clusters in Docker
@global [--help --timestamps --trace --verbose]
@example "Check if docker is running" "k3d check-tools"
@example "Start a subshell for a cluster" "k3d shell"
@example "Get kubeconfig location for cluster" "k3d get-kubeconfig --name <cluster_name>"
@example "Import a comma- or space-separated list of container images from your local docker daemon into the cluster" "k3d import-images"
export extern k3d [
  --help(-h) # Print usage information
  --timestamps # Enable log timestamps
  --trace # Enable super verbose trace output
  --verbose # Enable verbose debug output
  --version # Show k3d and default K3s version
]

# Manage k3d cluster(s)
export extern "k3d cluster" []

# Create a new K3s cluster in Docker
@example "Create a cluster exposing HTTP port 8080 to ingress loadbalancer" { k3d cluster create dev -s 1 -a 2 -p 8080:80@loadbalancer }
@example "Create a cluster" "k3d cluster create <cluster_name>"
export extern "k3d cluster create" [
  ...k3d-cluster-create-flags
  ...names: string@k3d-clusters.name | string # Cluster name(s) to create (defaults to k3s-default)
]

# Delete existing cluster(s)
@example "Delete a cluster" "k3d cluster delete <cluster_name>"
export extern "k3d cluster delete" [
  --all(-a) # Delete all existing clusters
  --config(-c): path # Path of a k3d config file to determine cluster name
  ...clusters: string@k3d-clusters.name | string # Cluster name(s) to delete
]

# Edit an existing cluster's port bindings or settings
export extern "k3d cluster edit" [
  --port-add*: k3d-port-spec # Add port mapping to existing cluster loadbalancer
  cluster: string@k3d-clusters.name | string # Cluster name to edit
]

# List existing k3d cluster(s)
@example "List clusters in JSON or YAML format" "k3d cluster list -o <json_yaml>"
@example "List clusters without headers" "k3d cluster list --no-headers"
export extern "k3d cluster list" [
  --no-headers # Disable table headers in text output
  --output(-o): string@$K3D_OUTPUT_FORMATS # Structured output format (json or yaml)
  --token # Print K3s cluster token column
  ...clusters: string@k3d-clusters.name | string # Optional cluster name(s) to filter
]

# Start existing stopped k3d cluster(s)
export extern "k3d cluster start" [
  --all(-a) # Start all existing clusters
  --timeout: string # Maximum waiting time before aborting
  --wait[=]: bool # Wait for all server nodes to come up
  ...clusters: string@k3d-clusters.name | string # Cluster name(s) to start
]

# Stop running k3d cluster(s)
export extern "k3d cluster stop" [
  --all(-a) # Stop all running clusters
  ...clusters: string@k3d-clusters.name | string # Cluster name(s) to stop
]

# Generate shell completion scripts
export extern "k3d completion" []

# Generate shell completion script for bash
export extern "k3d completion bash" []

# Generate shell completion script for fish
export extern "k3d completion fish" []

# Generate shell completion script for powershell
export extern "k3d completion powershell" []

# Generate shell completion script for zsh
export extern "k3d completion zsh" []

# Work with k3d config files
export extern "k3d config" []

# Write a default k3d config file as a starting point
export extern "k3d config init" [
  --force(-f) # Force overwrite of target config file
  --output(-o): path # Write a default k3d config file (default k3d-default.yaml or - for stdout)
]

# Migrate an older k3d config file to the current schema version
export extern "k3d config migrate" [
  input: path # Source config file to migrate
  output?: path # Target output config file (stdout if omitted)
]

# Handle container images inside k3d clusters
export extern "k3d image" []

# Import image(s) from local Docker daemon or tar archive into k3d cluster(s)
@example "Import an image from Docker into a k3d cluster" "k3d image import <image_name> -c <cluster_name>"
export extern "k3d image import(load)" [
  --cluster(-c)*: string@k3d-clusters.name | string # Target cluster(s) to import images into
  --keep-tarball(-k) # Do not delete temporary tarball containing saved images from shared volume
  --keep-tools(-t) # Do not delete the k3d-tools node after import finishes
  --mode(-m): string@$K3D_IMAGE_MODES # Mode used to import images into cluster nodes
  ...images: string | path # Docker image names:tags or local tar archive paths
]

# Manage kubeconfig(s) for k3d clusters
export extern "k3d kubeconfig" [
  --all(-a) # Operate on kubeconfigs from all existing clusters
]

# Print kubeconfig(s) from cluster(s) to stdout
export extern "k3d kubeconfig get" [
  --all(-a) # Output kubeconfigs from all existing clusters
  ...clusters: string@k3d-clusters.name | string # Cluster name(s) to retrieve kubeconfig for
]

# Write/merge kubeconfig(s) from cluster(s) into an existing kubeconfig file
export extern "k3d kubeconfig merge(update)" [
  --all(-a) # Get kubeconfigs from all existing clusters
  --kubeconfig-merge-default(-d) # Merge into the default kubeconfig ($KUBECONFIG or ~/.kube/config)
  --kubeconfig-switch-context(-s)[=]: bool # Switch current-context to newly merged context
  --output(-o): path # Define output kubeconfig file path
  --overwrite # Overwrite existing file ignoring current contents
  --port(-p): int # Override API server port in generated kubeconfig
  ...clusters: string@k3d-clusters.name | string # Cluster name(s) to merge kubeconfig for
]

# Write kubeconfig(s) from cluster(s) to file and print path
export extern "k3d kubeconfig write" [
  --all(-a) # Write kubeconfigs from all existing clusters
  --kubeconfig-merge-default(-d) # Merge into the default kubeconfig
  --kubeconfig-switch-context(-s)[=]: bool # Switch current-context to written context
  --output(-o): path # Define output kubeconfig file path
  --overwrite # Overwrite existing file ignoring current contents
  ...clusters: string@k3d-clusters.name | string # Cluster name(s) to write kubeconfig for
]

# Manage node(s) in k3d clusters
export extern "k3d node" []

# Create new k3d node(s) and join to cluster
@example "Create a new containerized k3s node" "k3d node create <node_name>"
export extern "k3d node create" [
  --cluster(-c): string@k3d-clusters.name | string # Target cluster URL or k3d cluster name
  --image(-i): string # Specify K3s image used for the node(s)
  --k3s-arg*: k3d-k3s-arg # Additional args passed to k3s command on node
  --k3s-node-label*: k3d-label-spec # Add Kubernetes node label
  --memory: string # Memory limit imposed on the node(s)
  --network*: string # Add node to supplementary container networks
  --replicas: int # Number of replicas of this node spec
  --role: string@$K3D_NODE_ROLES # Specify node role (agent or server)
  --runtime-label*: k3d-label-spec # Add container runtime label to node
  --runtime-ulimit*: [name: string "=" soft: int ":" hard: int] # Set container runtime ulimit
  --timeout: string # Maximum waiting time before aborting
  --token: string # Specify K3s cluster token
  --wait[=]: bool # Wait for the node(s) to be ready before returning
  ...names: string@k3d-nodes.name | string # Node name(s) to create
]

# Delete existing node(s)
export extern "k3d node delete" [
  --all(-a) # Delete all existing nodes
  --registries(-r) # Also delete registry nodes
  ...nodes: string@k3d-nodes.name | string # Node name(s) to delete
]

# Edit existing node configuration
export extern "k3d node edit" [
  --port-add*: k3d-port-spec # Add port mappings to loadbalancer node
  node: string@k3d-nodes.name | string # Node name to edit
]

# List node(s)
export extern "k3d node list" [
  --no-headers # Disable table headers
  --output(-o): string@$K3D_OUTPUT_FORMATS # Structured output format (json or yaml)
  ...nodes: string@k3d-nodes.name | string # Optional node name(s) to filter
]

# Start existing stopped k3d node(s)
export extern "k3d node start" [
  --all(-a) # Start all stopped nodes
  ...nodes: string@k3d-nodes.name | string # Node name(s) to start
]

# Stop existing running k3d node(s)
export extern "k3d node stop" [
  --all(-a) # Stop all running nodes
  ...nodes: string@k3d-nodes.name | string # Node name(s) to stop
]

# Manage k3d-managed container registry/registries
export extern "k3d registry" []

# Create a new k3d-managed OCI registry container
@example "Create a new registry" "k3d registry create <registry_name>"
export extern "k3d registry create" [
  --default-network # Connect registry to the default docker bridge network
  --delete-enabled # Enable image tag deletion in the registry
  --help(-h) # Show help for registry create
  --image(-i): string # Specify image used for the registry container
  --no-help # Disable usage hints printed after creation
  --port(-p): [(host_ip: string ":")? host_port: int] | int | string # Select host port or [HOST:]HOSTPORT exposed by registry
  --proxy-password: string # Password when proxying an upstream remote registry
  --proxy-remote-url: string # Upstream registry URL to act as pull-through cache for
  --proxy-username: string # Username when proxying an upstream remote registry
  --volume(-v)*: k3d-volume-spec # Mount persistent volume into registry container
  ...names: string@k3d-registries.name | string # Registry name(s) to create
]

# Delete existing k3d-managed registry/registries
export extern "k3d registry delete" [
  --all(-a) # Delete all existing k3d registries
  ...registries: string@k3d-registries.name | string # Registry name(s) to delete
]

# List k3d-managed registries
export extern "k3d registry list" [
  --no-headers # Disable table headers
  --output(-o): string@$K3D_OUTPUT_FORMATS # Structured output format (json or yaml)
  ...registries: string@k3d-registries.name | string # Optional registry name(s) to filter
]

# Show k3d and default K3s version
export extern "k3d version" [
  --output(-o): string@$K3D_OUTPUT_FORMATS # Structured output format
]

# List available k3d or K3s release versions
export extern "k3d version list" [
  --exclude(-e)*: string # Regex pattern to exclude versions
  --format(-f): string # Output format for version listing
  --include(-i)*: string # Regex pattern to include versions
  --limit(-l): int # Maximum number of versions to return
  --sort: string@[asc desc] # Sort direction for versions
  component?: string@[k3d k3s k3d-tools k3d-proxy] # Component to list versions for
]

# Print usage help for any command
export extern "k3d help" [
  ...command: string # Command path to inspect
]

# Legacy top-level alias commands from autogen_ref/k3d.nu for strict superset compatibility

# Create a new cluster (legacy alias for k3d cluster create)
@example "Create a single k3s cluster in docker containers" "k3d create --name <cluster_name>"
@example "Create a multi-node k3s cluster in docker containers" "k3d create --name <name> --workers <worker_count>"
export extern "k3d create" [
  ...k3d-cluster-create-flags
  ...names: string@k3d-clusters.name | string # Cluster name(s) to create
]

# List cluster(s) (legacy alias for k3d cluster list)
export extern "k3d list" [
  --no-headers # Disable table headers
  --output(-o): string@$K3D_OUTPUT_FORMATS # Structured output format
  ...clusters: string@k3d-clusters.name | string # Optional cluster name(s)
]

# Delete cluster(s) (legacy alias for k3d cluster delete)
@example "Delete cluster" "k3d delete --name <cluster_name>"
export extern "k3d delete" [
  --all(-a) # Delete all existing clusters
  ...clusters: string@k3d-clusters.name | string # Cluster name(s) to delete
]

# Start existing k3d cluster(s) (legacy alias for k3d cluster start)
@example "Start a stopped cluster" "k3d start --name <cluster_name>"
export extern "k3d start" [
  --all(-a) # Start all existing clusters
  --wait[=]: bool # Wait for server nodes to be ready
  ...clusters: string@k3d-clusters.name | string # Cluster name(s) to start
]

# Stop existing k3d cluster(s) (legacy alias for k3d cluster stop)
@example "Stop cluster" "k3d stop --name <cluster_name>"
export extern "k3d stop" [
  --all(-a) # Stop all running clusters
  ...clusters: string@k3d-clusters.name | string # Cluster name(s) to stop
]

# Import image(s) from Docker into k3d cluster(s) (legacy alias for k3d image import)
export extern "k3d import" [
  --cluster(-c)*: string@k3d-clusters.name | string # Target cluster(s)
  --mode(-m): string@$K3D_IMAGE_MODES # Image import mode
  ...images: string | path # Images or tarballs to import
]

# Get kubeconfig from cluster(s) (legacy alias for k3d kubeconfig get)
export extern "k3d get" [
  --all(-a) # Get kubeconfig from all existing clusters
  ...clusters: string@k3d-clusters.name | string # Cluster name(s)
]

# Merge/write kubeconfig(s) from cluster(s) (legacy alias for k3d kubeconfig merge)
export extern "k3d merge" [
  --all(-a) # Get kubeconfig from all existing clusters
  --kubeconfig-merge-default(-d) # Merge into default kubeconfig
  --kubeconfig-switch-context(-s)[=]: bool # Switch current context
  --output(-o): path # Output file path
  --overwrite # Overwrite existing file
  ...clusters: string@k3d-clusters.name | string # Cluster name(s)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
