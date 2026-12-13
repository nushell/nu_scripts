# Completions for kind (Kubernetes IN Docker local cluster manager)

const KIND_LOG_LEVELS = {
  options: {case_sensitive: false}
  completions: {
    panic: "Log only panic events"
    fatal: "Log fatal errors"
    error: "Log error events"
    warning: "Log warnings and errors"
    warn: "Log warnings and errors"
    info: "Log informational events"
    debug: "Log verbose debug events"
    trace: "Log finest-grained trace events"
  }
}

const KIND_BUILD_TYPES = {
  docker: "Build node image from running docker container or source"
  file: "Build node image from a release tarball file"
  release: "Build node image from an upstream Kubernetes release version"
  source: "Build node image from a local Kubernetes source checkout"
  url: "Build node image from a Kubernetes tarball URL"
}

const KIND_ARCHS = {
  amd64: "64-bit x86 architecture"
  arm64: "64-bit ARM architecture"
}

def kind-kubeconfig-paths [explicit?: path]: nothing -> list<string> {
  if ($explicit != null) and (($explicit | into string | str trim) != "") {
    return [($explicit | into string | path expand)]
  }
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

# Discover kind cluster names from local kind configs and kubeconfig kind-* entries
@refresh 5sec --watch [~/.kube/config kind.yaml kind-config.yaml .kind.yaml]
def kind-clusters [--kubeconfig: path]: nothing -> table<name: string, description: string> {
  let cfg_files = (
    [
      "kind-config.yaml"
      "kind-config.yml"
      "kind.yaml"
      "kind.yml"
      ".kind.yaml"
      (try { glob kind-*.yaml } catch { [] })
      (try { glob kind-*.yml } catch { [] })
    ]
    | flatten
    | each {|f| $f | into string }
    | uniq
    | where {|f| $f | path exists }
  )

  let from_local = (
    $cfg_files
    | each {|f|
      try {
        let doc = (open --raw $f | from yaml)
        if ($doc | describe | str starts-with "record") {
          let api = ($doc.apiVersion? | default "" | into string)
          let k = ($doc.kind? | default "" | into string)
          if ($k == "Cluster") and ($api | str starts-with "kind.x-k8s.io/") {
            let cname = ($doc.name? | default "kind" | into string | str trim)
            let nodes_count = ($doc.nodes? | default [] | length)
            let base = ($f | path basename)
            {
              name: (if $cname == "" { "kind" } else { $cname })
              description: $"From ($base) [($nodes_count) nodes]"
            }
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

  let kc_files = (kind-kubeconfig-paths $kubeconfig | where {|p| $p | path exists })
  let from_kc = (
    $kc_files
    | each {|f|
      try {
        let doc = (open --raw $f | from yaml)
        if ($doc | describe | str starts-with "record") {
          let ctx_names = (
            $doc.contexts?
            | default []
            | each {|c| $c.name? | default "" | into string }
          )
          let cluster_names = (
            $doc.clusters?
            | default []
            | each {|c| $c.name? | default "" | into string }
          )
          [$ctx_names $cluster_names]
          | flatten
          | where {|n| $n | str starts-with "kind-" }
          | each {|n|
            let stripped = ($n | str replace "kind-" "")
            if $stripped != "" {
              {name: $stripped, description: $"From kubeconfig context ($n)"}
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

  [$from_local $from_kc [{name: "kind", description: "Default kind cluster name"}]]
  | flatten
  | uniq-by name
}

# Manage local Kubernetes clusters using Docker container nodes
@global [--help --loglevel --quiet --verbosity]
export extern kind [
  --help(-h) # Show help for kind
  --loglevel: string@$KIND_LOG_LEVELS # Set logrus log level (deprecated in favor of --verbosity)
  --quiet(-q) # Silence all stderr output
  --verbosity(-v): int # Set info log verbosity level (higher is more verbose)
]

# Build kind artifacts such as node images
export extern "kind build" []

# Build the container node image for running Kubernetes in kind
export extern "kind build node-image" [
  --arch: string@$KIND_ARCHS | string # Target CPU architecture to build for
  --base-image: string # Name:tag of the base container image to use
  --image: string # Name:tag of the resulting node image
  --kube-root: directory # Path to the Kubernetes source directory (deprecated positional)
  --type: string@$KIND_BUILD_TYPES | string # Build method for Kubernetes artifacts
  k8s_source?: path # Path or URL to Kubernetes source or archive
]

# Output shell completion code for the specified shell
export extern "kind completion" []

# Output shell completions for bash
export extern "kind completion bash" []

# Output shell completions for fish
export extern "kind completion fish" []

# Output shell completions for powershell
export extern "kind completion powershell" []

# Output shell completions for zsh
export extern "kind completion zsh" []

# Create one of the kind resources
export extern "kind create" []

# Create a local Kubernetes cluster
@example "Create a local cluster using kind-config.yaml" { kind create cluster --name dev --config kind-config.yaml --wait 60s }
@example "Create a local Kubernetes cluster" "kind create cluster --name <cluster_name>"
export extern "kind create cluster" [
  --config: path # Path to a kind cluster config YAML file
  --image: string # Node Docker image to use for booting the cluster
  --kubeconfig: path # Set kubeconfig path instead of $KUBECONFIG or $HOME/.kube/config
  --name(-n): string@kind-clusters.name | string # Cluster name (overrides config file)
  --retain # Retain nodes on failure for debugging
  --wait: string # Wait for control plane node to be ready (e.g. 60s, 5m)
]

# Delete one of the kind resources
export extern "kind delete" []

# Delete a single kind cluster
export extern "kind delete cluster" [
  --kubeconfig: path # Set kubeconfig path instead of $KUBECONFIG or $HOME/.kube/config
  --name(-n): string@kind-clusters.name | string # Cluster name to delete
]

# Delete one or more kind clusters
@example "Delete one or more clusters" "kind delete clusters <cluster_name>"
export extern "kind delete clusters" [
  --all(-A) # Delete all kind clusters
  --kubeconfig: path # Set kubeconfig path instead of $KUBECONFIG or $HOME/.kube/config
  ...clusters: string@kind-clusters.name | string # Names of kind clusters to delete
]

# Export cluster kubeconfig or logs
@example "Export the kubeconfig or the logs" "kind export <kubeconfig_logs>"
export extern "kind export" []

# Export cluster kubeconfig to file or default location
export extern "kind export kubeconfig" [
  --internal # Use internal Docker network address instead of host loopback
  --kubeconfig: path # Destination kubeconfig path
  --name(-n): string@kind-clusters.name | string # Cluster name to export kubeconfig for
]

# Export cluster logs to a temporary or specified directory
export extern "kind export logs" [
  --name(-n): string@kind-clusters.name | string # Cluster name to collect logs from
  output_dir?: directory # Directory path to export logs into
]

# Display one of [clusters, nodes, kubeconfig]
@example "Get details about clusters, nodes, or the kubeconfig" "kind get <clusters_nodes_kubeconfig>"
export extern "kind get" []

# List existing kind clusters by name
export extern "kind get clusters" []

# Print cluster kubeconfig content to stdout
export extern "kind get kubeconfig" [
  --internal # Use internal Docker network address instead of host loopback
  --name(-n): string@kind-clusters.name | string # Cluster name to print kubeconfig for
]

# List existing kind nodes by name
export extern "kind get nodes" [
  --all-clusters(-A) # List nodes across all kind clusters
  --name(-n): string@kind-clusters.name | string # Cluster name to list nodes for
]

# Help about any kind command
export extern "kind help" [
  ...command: string # Command path to inspect
]

# Load container images into kind cluster nodes
export extern "kind load" []

# Load Docker images from host daemon into cluster nodes
export extern "kind load docker-image" [
  --name(-n): string@kind-clusters.name | string # Target kind cluster name
  --nodes*: list<string> # Comma-separated list of target node names
  ...images: string # Docker image names:tags to load into nodes
]

# Load Docker image tar archive into cluster nodes
export extern "kind load image-archive" [
  --name(-n): string@kind-clusters.name | string # Target kind cluster name
  --nodes*: list<string> # Comma-separated list of target node names
  archive: path # Path to Docker image tar archive
]

# Print the kind CLI version
export extern "kind version" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
