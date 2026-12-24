# Completions for minikube (Local Kubernetes cluster runner supporting VM and container drivers)

const MINIKUBE_DRIVERS = {
  docker: "Docker Engine container driver (recommended on Linux/macOS/Windows)"
  kvm2: "Linux KVM hypervisor libvirt VM driver"
  qemu2: "QEMU full-system virtualization driver (macOS/Linux)"
  podman: "Podman rootful or rootless container driver"
  virtualbox: "Oracle VirtualBox cross-platform VM driver"
  vmware: "VMware Fusion / Workstation unified desktop VM driver"
  hyperkit: "Lightweight macOS x86_64 Hypervisor.framework VM driver"
  vfkit: "Apple Virtualization.framework macOS VM driver"
  krunkit: "GPU-accelerated Apple Silicon libkrun VM driver"
  parallels: "Parallels Desktop macOS VM driver"
  hyperv: "Microsoft Windows Hyper-V hypervisor driver"
  none: "Bare-metal host execution without VM or container isolation"
  ssh: "Remote pre-provisioned Linux machine over SSH"
}

const MINIKUBE_RUNTIMES = {
  docker: "Docker Engine via cri-dockerd"
  containerd: "CNCF containerd CRI runtime"
  "cri-o": "Lightweight Kubernetes-native CRI-O runtime"
  crio: "Alias for CRI-O runtime"
}

const MINIKUBE_CNIS = {
  auto: "Automatically choose CNI based on cluster topology and driver"
  bridge: "Standard CNI bridge plugin"
  calico: "Project Calico networking and network policy engine"
  cilium: "eBPF-based Cilium networking, observability, and security"
  flannel: "Simple overlay network fabric for Kubernetes"
  kindnet: "Minimal dual-stack CNI from kind"
  "false": "Disable automatic CNI configuration"
}

const MINIKUBE_STDERR_LEVELS = {
  options: {case_sensitive: false}
  completions: {
    INFO: "Informational messages and above"
    WARNING: "Warning messages and above"
    ERROR: "Error messages and above"
    FATAL: "Fatal error messages only"
  }
}

const MINIKUBE_ADDONS = {
  options: {case_sensitive: false}
  completions: {
    ambassador: "Ambassador API Gateway and Kubernetes Ingress controller"
    "auto-pause": "Automatically pause Kubernetes control plane when idle"
    "cloud-spanner": "Local Google Cloud Spanner emulator deployment"
    cnpg: "CloudNativePG PostgreSQL operator for Kubernetes"
    "CSI-hostpath-driver": "Kubernetes CSI hostpath volume and snapshot driver"
    dashboard: "Official Kubernetes Web UI dashboard"
    "default-storageclass": "Default standard HostPath StorageClass manifest"
    efk: "Elasticsearch, Fluentd, and Kibana logging stack"
    freshpod: "Automatically restart pods when local container images update"
    "gcp-auth": "Configure workload pods with Google Cloud credentials"
    gvisor: "Sandboxed container runtime using Google gVisor runsc"
    headlamp: "Extensible Kubernetes web UI dashboard (Headlamp)"
    "helm-tiller": "Legacy Helm v2 Tiller server deployment"
    inaccel: "InAccel FPGA device plugin operator"
    ingress: "NGINX Ingress controller for routing HTTP/HTTPS traffic"
    "ingress-dns": "In-cluster CoreDNS server for resolving .test ingress domains"
    "inspektor-gadget": "eBPF system and pod inspection gadgets for Kubernetes"
    istio: "Istio service mesh control plane and ingress gateway"
    "istio-provisioner": "Istio operator responsible for installing Istio components"
    kong: "Kong Ingress controller and API gateway"
    kubeflow: "Machine learning toolkit for Kubernetes"
    kubevirt: "Run virtual machine workloads alongside containers on Kubernetes"
    logviewer: "Lightweight browser log viewer for cluster pods"
    metallb: "Bare-metal load-balancer implementation (ARP/BGP)"
    "metrics-server": "Cluster-wide resource usage metrics aggregator for HPA/kubectl top"
    "nvidia-device-plugin": "NVIDIA GPU device plugin for Kubernetes workloads"
    "nvidia-driver-installer": "Containerized NVIDIA GPU kernel driver installer"
    "nvidia-gpu-device-plugin": "Legacy NVIDIA GPU Kubernetes device plugin"
    olm: "Operator Lifecycle Manager for installing Kubernetes Operators"
    "pod-security-policy": "Legacy PodSecurityPolicy admission templates"
    portainer: "Portainer container and Kubernetes management UI"
    registry: "In-cluster Docker/OCI container image registry on port 5000"
    "registry-aliases": "Custom DNS aliases pointing inside cluster to minikube registry"
    "registry-creds": "Sync private registry pull credentials (AWS ECR, GCR, DockerHub, ACR)"
    "storage-provisioner": "Dynamic HostPath PersistentVolume provisioner"
    "storage-provisioner-gluster": "Dynamic GlusterFS PersistentVolume provisioner"
    "storage-provisioner-rancher": "Rancher Local Path dynamic PersistentVolume provisioner"
    "storage-provisioner-rancher-local-path": "Rancher local-path storage class addon"
    "ux-metrics": "Export local minikube developer telemetry metrics"
    volumesnapshots: "Kubernetes VolumeSnapshot CRDs and snapshot controller"
    yakd: "Yet Another Kubernetes Dashboard real-time web UI"
  }
}

const MINIKUBE_CONFIG_PROPERTIES = {
  addons: "Default addons enabled on start"
  bootstrapper: "Cluster bootstrapper backend (kubeadm)"
  cni: "Default CNI plugin name"
  "container-runtime": "Default container runtime (docker, containerd, cri-o)"
  cpus: "Default CPU count allocated to minikube nodes"
  "disk-size": "Default virtual disk size allocated to nodes (e.g. 20000mb, 40g)"
  driver: "Default VM or container driver"
  "embed-certs": "Embed client TLS certificates directly in kubeconfig"
  "host-only-cidr": "CIDR subnet used for host-only VM adapter"
  "iso-url": "Custom URL for minikube boot ISO image"
  "kubernetes-version": "Default Kubernetes release version (e.g. v1.31.0, stable)"
  log_dir: "Directory to write minikube log files"
  memory: "Default RAM allocated to minikube nodes (e.g. 4096, 8g)"
  profile: "Active minikube cluster profile name"
  ReminderWaitPeriodInHours: "Hours between update check notifications"
  rootless: "Use rootless container runtime mode by default"
  ShowBootstrapperDeprecationNotification: "Show bootstrapper deprecation warnings"
  ShowDriverDeprecationNotification: "Show driver deprecation warnings"
  "vm-driver": "Legacy alias for driver property"
  WantKubectlDownloadMsg: "Show prompt when kubectl binary is missing"
  WantNoneDriverWarning: "Show warning when using the none bare-metal driver"
  WantReportError: "Automatically report fatal crash diagnostics"
  WantReportErrorPrompt: "Prompt interactively to report fatal errors"
  WantUpdateNotification: "Check and notify when new minikube releases are published"
}

def minikube-home-dir []: nothing -> string {
  let env_home = ($env.MINIKUBE_HOME? | default "" | str trim)
  if ($env_home | is-empty) {
    "~/.minikube" | path expand
  } else {
    let expanded = ($env_home | path expand)
    if (($expanded | path basename) == ".minikube") or (($expanded | path join "profiles" | path exists)) {
      $expanded
    } else if ($expanded | path join ".minikube" | path exists) {
      $expanded | path join ".minikube"
    } else {
      $expanded
    }
  }
}

# Discover minikube profiles from ~/.minikube/profiles/
@refresh 5sec --watch [~/.minikube/profiles ~/.minikube/config/config.json]
def minikube-profiles []: nothing -> table<name: string, description: string> {
  let home = (minikube-home-dir)
  let active_profile = (
    try {
      let cfg_file = ($home | path join "config" "config.json")
      if ($cfg_file | path exists) {
        (open --raw $cfg_file | from json).profile? | default "minikube" | into string
      } else {
        "minikube"
      }
    } catch {
      "minikube"
    }
  )

  let profiles_dir = ($home | path join "profiles")
  let discovered = if ($profiles_dir | path exists) {
    try {
      %ls $profiles_dir
      | where type == dir
      | each {|entry|
        let pname = ($entry.name | path basename)
        let pcfg = ($entry.name | path join "config.json")
        let desc = try {
          if ($pcfg | path exists) {
            let meta = (open --raw $pcfg | from json)
            let drv = ($meta.Driver? | default "" | into string)
            let rt = ($meta.KubernetesConfig?.ContainerRuntime? | default "" | into string)
            let k8s = ($meta.KubernetesConfig?.KubernetesVersion? | default "" | into string)
            let nodes = ($meta.Nodes? | default [] | length)
            let parts = (
              [
                (if $pname == $active_profile { "[active]" } else { "" })
                (if $drv != "" { $"driver=($drv)" } else { "" })
                (if $rt != "" { $"runtime=($rt)" } else { "" })
                (if $k8s != "" { $"k8s=($k8s)" } else { "" })
                (if $nodes > 0 { $"nodes=($nodes)" } else { "" })
              ]
              | where {|x| $x != "" }
            )
            if ($parts | is-empty) { "minikube profile" } else { $parts | str join " " }
          } else {
            if $pname == $active_profile { "[active] minikube profile" } else { "minikube profile" }
          }
        } catch {
          "minikube profile"
        }
        {name: $pname, description: $desc}
      }
    } catch {
      []
    }
  } else {
    []
  }

  let fallback_desc = if $active_profile == "minikube" {
    "[default] Default minikube cluster profile"
  } else {
    "Default minikube cluster profile"
  }

  [$discovered [{name: "minikube", description: $fallback_desc}]]
  | flatten
  | uniq-by name
}

# Provisions and manages local Kubernetes clusters optimized for development workflows
@global [
  --alsologtostderr
  --bootstrapper
  --help
  --interactive
  --keep-context
  --log_backtrace_at
  --log_dir
  --log_file
  --log_file_max_size
  --logtostderr
  --one_output
  --profile
  --rootless
  --skip_headers
  --skip_log_headers
  --stderrthreshold
  --user
  --v
  --vmodule
]
export extern minikube [
  --alsologtostderr # Log to standard error as well as log files
  --bootstrapper(-b): string@[kubeadm] | string # Cluster bootstrapper implementation
  --help(-h) # Show usage help for minikube
  --interactive[=]: bool # Allow interactive user prompts for confirmation or credentials
  --keep-context # Keep existing kubeconfig current-context unchanged on start
  --log_backtrace_at: string # Emit stack backtrace when logging hits file:N
  --log_dir: directory # Write log files into this directory
  --log_file: path # Use this specific log file path
  --log_file_max_size: int # Maximum size in megabytes a log file can grow to
  --logtostderr # Log to standard error instead of files
  --one_output # Write logs only to their primary severity file
  --profile(-p): string@minikube-profiles.name | string # Name of the minikube VM/container profile being used
  --rootless # Force container driver (Docker/Podman) to run in rootless mode
  --skip_headers # Avoid header prefixes in log file messages
  --skip_log_headers # Avoid header block when opening log files
  --stderrthreshold: int | string@$MINIKUBE_STDERR_LEVELS # Logs at or above this threshold go to stderr
  --user: string # Caller label recorded in audit trail logs
  --v(-v): int # Number for the log level verbosity
  --vmodule: list<[module: string "=" level: int]> # Comma-separated pattern=N settings for file-filtered logging
]

# Enable, disable, or configure built-in minikube Kubernetes addons
export extern "minikube addons" []

# Configure credentials or options for a minikube addon
export extern "minikube addons configure" [
  addon: string@$MINIKUBE_ADDONS | string # Addon name to configure (e.g. registry-creds, metallb)
  config_file?: path # Optional configuration file input
]

# Disable an active addon inside the minikube cluster
export extern "minikube addons disable" [
  addon: string@$MINIKUBE_ADDONS | string # Addon name to disable
]

# Enable a built-in addon inside the minikube cluster
@example "Enable ingress controller addon on dev profile" { minikube -p dev addons enable ingress }
export extern "minikube addons enable" [
  --force # Force enable addon bypassing compatibility checks
  --images: string # Custom image names override map (K1=V1,K2=V2)
  --refresh # Refresh pod status / restart pods after enabling addon
  --registries: string # Custom image registries override map
  addon: string@$MINIKUBE_ADDONS | string # Addon name to enable
]

# List container image names used by a given addon
export extern "minikube addons images" [
  addon: string@$MINIKUBE_ADDONS | string # Addon name to list images for
]

# List all available minikube addons and their current enablement status
export extern "minikube addons list" [
  --docs # Print documentation URLs column for each addon
  --output(-o): string@[list json] # Output format (list or json)
]

# Open the exposed endpoint of an enabled addon in a browser or print its URL
export extern "minikube addons open" [
  --format: string # Go template format to output addon URL in
  --https # Open the addon URL with https instead of http
  --interval: int # Initial time interval in seconds for each check before wait finishes
  --port: int # Specific service port to open when multiple ports exist
  --url # Print the addon URL to stdout instead of launching browser
  --wait: int # Number of health check attempts before giving up
  addon: string@$MINIKUBE_ADDONS | string # Addon name to open
]

# Manage local cached images preloaded into minikube
export extern "minikube cache" []

# Add an image to the local minikube image cache
export extern "minikube cache add" [
  --all(-a) # Add image to cache across all profiles
  ...images: string # Image reference(s) to cache
]

# Delete an image from the local minikube image cache
export extern "minikube cache delete" [
  ...images: string # Cached image reference(s) to delete
]

# List all images stored in the local minikube cache
export extern "minikube cache list" [
  --format: string # Go template format string for cache list output
  --output(-o): string@[text json] # Output format
]

# Reload all cached images into the active minikube cluster
export extern "minikube cache reload" []

# Generate command completion scripts for a shell
export extern "minikube completion" [
  shell: string@[bash zsh fish powershell] # Target shell name
]

# Modify persistent minikube default configuration values
export extern "minikube config" []

# List all valid default values for persistent config fields
export extern "minikube config defaults" [
  --output(-o): string@[text json yaml] # Output format
  property: string@$MINIKUBE_CONFIG_PROPERTIES | string # Property name to list defaults for
]

# Read the value of a property from the persistent minikube config file
export extern "minikube config get" [
  property: string@$MINIKUBE_CONFIG_PROPERTIES | string # Config property name
]

# Set a persistent value in the minikube config file
@example "Set docker as the default minikube driver" { minikube config set driver docker }
export extern "minikube config set" [
  property: string@$MINIKUBE_CONFIG_PROPERTIES | string # Config property name
  value: string@$MINIKUBE_DRIVERS | string # Property value to save
]

# Remove a persistent property from the minikube config file
export extern "minikube config unset" [
  property: string@$MINIKUBE_CONFIG_PROPERTIES | string # Config property name to unset
]

# Display all values currently set in the minikube config file
export extern "minikube config view" [
  --format: string # Go template format string for the config view output
]

# Copy the specified file or directory between host and minikube node
export extern "minikube cp" [
  source: path | string # Local path or <node>:<remote-path>
  target: path | string # Target <node>:<remote-path> or local path
]

# Access the Kubernetes dashboard running within the minikube cluster
export extern "minikube dashboard" [
  --port: int # Proxy port on localhost (0 chooses a random free port)
  --url # Display dashboard proxy URL instead of opening default browser
]

# Delete a local Kubernetes cluster and clean up associated profiles/volumes
export extern "minikube delete" [
  --all # Set flag to delete all profiles
  --purge # Set flag to delete the ~/.minikube folder from user directory
]

# Configure shell environment variables to use minikube's in-node Docker daemon
export extern "minikube docker-env" [
  --no-proxy # Add machine IP to NO_PROXY environment variable
  --output(-o): string@[text yaml json] # Structured output format
  --shell: string@[bash zsh fish powershell cmd tcsh emacs none auto] # Force environment syntax for target shell
  --ssh-add # Add SSH identity key to SSH_AUTH_SOCK agent
  --ssh-host # Use SSH host connection URI (ssh://...) instead of TCP TLS
  --unset(-u) # Unset variables instead of setting them
]

# Help about any minikube command
export extern "minikube help" [
  ...command: string # Command path to inspect
]

# Manage container images directly inside the minikube cluster runtime
export extern "minikube image" []

# Build a container image inside the minikube runtime
export extern "minikube image build" [
  --build-env*: [key: string "=" value: text] # Environment variables passed during image build
  --build-opt*: string # Arbitrary options passed to underlying image builder
  --file(-f): path # Path to Dockerfile within build context
  --push # Push built image to target registry after building
  --tag(-t): string # Image name:tag to apply to built artifact
  context: path | string # Build context directory or URL
]

# Load a local image or tarball into minikube nodes
export extern "minikube image load" [
  --daemon # Cache image from local Docker daemon directly
  --overwrite[=]: bool # Overwrite image even if same tag already exists in cluster
  --pull # Pull image from remote registry rather than local host
  --remote # Cache image in remote registry
  image: string | path # Docker image reference or tar archive path (`-` for stdin)
]

# List container images present inside the minikube cluster
export extern "minikube image ls(list)" [
  --format: string@[short table json yaml] # Output table or structured format
]

# Pull an image directly inside the minikube cluster
export extern "minikube image pull" [
  image: string # Remote OCI/Docker image reference to pull
]

# Push an image from inside the minikube cluster to a registry
export extern "minikube image push" [
  image: string # Image reference to push
]

# Remove one or more images from inside the minikube cluster
export extern "minikube image rm(remove)" [
  ...images: string # Image references to remove
]

# Save an image from minikube to local host daemon or tar archive
export extern "minikube image save" [
  --daemon # Save image directly into local Docker daemon
  --remote # Save image to remote registry
  image: string # Source image name inside minikube
  output?: path # Target tar archive path on host
]

# Tag an image inside the minikube cluster
export extern "minikube image tag" [
  source: string # Existing source image reference in minikube
  target: string # Target image[:tag] to assign
]

# Retrieve the IP address of the specified minikube node
export extern "minikube ip" [
  --node(-n): string # Node name whose IP address should be retrieved
]

# Run a version-matched kubectl binary inside or targeting minikube
export extern "minikube kubectl" [
  --ssh # Execute kubectl over SSH inside the control-plane node
  --
  ...args: string # Arguments forwarded directly to kubectl
]

# Output third-party open-source licenses for minikube dependencies to a directory
export extern "minikube license" [
  output_dir?: directory # Directory to extract license notices into
]

# Return logs to debug a local Kubernetes cluster
export extern "minikube logs" [
  --audit # Show minikube command audit history logs
  --file: path # Write collected logs directly to the given file path
  --follow(-f) # Follow log output continuously
  --last-start-only # Show only logs from the last start attempt
  --length(-n): int # Number of lines back to display per component
  --node: string # Node name from which to retrieve logs
  --problems # Show only log entries that point to known cluster problems
]

# Mount the specified host directory into minikube via 9p
export extern "minikube mount" [
  --9p-version: string # Specify the 9p protocol version used by mount
  --gid: string # Default group ID or name used for mounted files
  --ip: string # Bind mount server to specific host IP address
  --kill # Kill the background mount process spawned by minikube
  --mode: string # File permissions (octal) used for mounted directory
  --msize: int # Number of bytes to use for 9p packet size
  --options*: list<string> # Additional mount options
  --port: int # Port number to bind 9p mount server on
  --type: string@[9p] | string # Specify the mount filesystem type
  --uid: string # Default user ID or name used for mounted files
  mount_spec?: [source: path ":" target: path] | string # Source and target directory (<source-dir>:<target-dir>)
]

# Add, start, stop, delete, or list nodes in a multi-node minikube cluster
export extern "minikube node" []

# Add a new control-plane or worker node to an existing cluster
export extern "minikube node add" [
  --control-plane # Add the node as an HA control-plane member
  --delete-on-failure # Delete cluster/node if node addition fails
  --worker # Add the node as a worker node (default true)
]

# Delete a node from a multi-node cluster
export extern "minikube node delete" [
  node: string # Node name or suffix to remove
]

# List all nodes belonging to the active minikube profile
export extern "minikube node list" []

# Start an existing stopped node in a cluster
export extern "minikube node start" [
  node: string # Node name to start
]

# Stop a running node in a cluster
export extern "minikube node stop" [
  node: string # Node name to stop
]

# Show the list of global command-line flags inherited by all subcommands
export extern "minikube options" []

# Pause Kubernetes containers without impacting deployed application state
export extern "minikube pause" [
  --all-namespaces(-A) # Pause containers across all namespaces
  --namespaces(-n)*: list<string> # Namespaces whose containers should be paused
  --output(-o): string@[text json] # Output format
]

# Configure shell environment variables to use minikube's Podman service
export extern "minikube podman-env" [
  --shell: string@[bash zsh fish powershell cmd tcsh emacs none auto] # Force environment syntax for target shell
  --unset(-u) # Unset variables instead of setting them
]

# Get or switch the active minikube profile, or list all profiles
export extern "minikube profile" [
  profile?: string@minikube-profiles.name | string # Profile name to mark as active
]

# List all valid local minikube profiles and their cluster health
export extern "minikube profile list" [
  --light(-l) # Quickly list cached profile configs without probing live runtime state
  --output(-o): string@[table json] # Output format (table or json)
]

# Return URLs for accessing a Kubernetes Service exposed in minikube
@example "Access a service named `my_service` exposed via a node port and get the URL" "minikube service <my_service> --url"
@example "Start a service in a browser" "minikube service <service>"
export extern "minikube service" [
  --all # Open or print all services inside a namespace
  --format: string # Go template format string for service URL output
  --https # Open the service URL with https instead of http
  --interval: int # Initial polling interval in seconds while waiting for service
  --namespace(-n): string # The service namespace (default "default")
  --url # Display the Kubernetes service URL in CLI instead of opening browser
  --wait: int # Amount of time to wait for a service in seconds
  service?: string # Name of Kubernetes Service to connect to
]

# List the names and exposed NodePort URLs of all Services in the cluster
export extern "minikube service list" [
  --namespace(-n): string # Filter services to a single namespace
  --output(-o): string@[table json] # Output format
]

# Log into or run a command on a minikube node with SSH
export extern "minikube ssh" [
  --native-ssh[=]: bool # Use native Go SSH client instead of external ssh binary
  --node(-n): string # Node name to SSH into (defaults to primary control-plane)
  ...command: string # Optional remote command to execute on the node
]

# Retrieve the SSH host key entry for the specified node
export extern "minikube ssh-host" [
  --append-known # Append host key directly to ~/.ssh/known_hosts
  --node(-n): string # Node name to inspect SSH host key for
]

# Retrieve the SSH identity key path for the specified node
export extern "minikube ssh-key" [
  --node(-n): string # Node name to print private SSH key path for
]

# Start a local Kubernetes cluster
@example "Start a 2-node cluster on Docker driver with Cilium CNI and ingress" { minikube start --driver docker --nodes 2 --cni cilium --addons ingress,metrics-server }
@example "Start `minikube` with a specific Kubernetes version" "minikube start --kubernetes-version <v1_24_0>"
@example "Start `minikube` with specific resource allocations (e.g., memory and CPU)" "minikube start --memory <2048> --cpus <2>"
@example "Start `minikube` with a specific driver (e.g., VirtualBox)" "minikube start --driver <virtualbox>"
@example "Start `minikube` in the background (headless mode)" "minikube start --background"
@example "Start `minikube` with custom add-ons (e.g., the metrics server)" "minikube start --addons <metrics-server>"
@example "Start with virtualbox driver" "minikube start --vm-driver=virtualbox"
export extern "minikube start" [
  --addons*: list<string@$MINIKUBE_ADDONS | string> # Enable addons during cluster creation
  --apiserver-ips*: list<string> # Subject Alternative Name IP addresses for apiserver TLS cert
  --apiserver-name: string # Canonical apiserver Subject Alternative Name
  --apiserver-names*: list<string> # Additional DNS Subject Alternative Names for apiserver cert
  --apiserver-port: int # TCP port exposed for the Kubernetes API server
  --auto-pause-interval: string # Duration of inactivity before auto-pause addon pauses cluster
  --auto-update-drivers[=]: bool # Automatically update drivers when out of date
  --base-image: string # Custom base container image used by docker/podman drivers
  --binary-mirror: string # Mirror URL for downloading kubectl, kubelet, and kubeadm binaries
  --cache-images[=]: bool # Cache Kubernetes images locally under ~/.minikube
  --cni: string@$MINIKUBE_CNIS | string # CNI plugin to use
  --container-runtime: string@$MINIKUBE_RUNTIMES | string # Container runtime to deploy (docker, containerd, cri-o)
  --cpus: int | string@[max no-limit] # Number of CPUs allocated to Kubernetes (number, max, or no-limit)
  --cri-socket: path # Container runtime UNIX domain socket path
  --delete-on-failure # If start fails, delete the cluster and retry/clean up
  --disable-driver-mounts # Disable automatic host home directory mounts in VM drivers
  --disable-metrics # Do not run core metrics collection daemons
  --disable-optimizations # Skip local single-node kubeadm performance tuning
  --disk-size: string # Disk size allocated to the minikube VM (e.g. 20000mb, 40g)
  --dns-domain: string # Cluster DNS domain name used by CoreDNS (default cluster.local)
  --dns-proxy # Proxy VM DNS queries through host resolver
  --docker-env*: [key: string "=" value: text] # Environment variables passed to the Docker daemon inside node
  --docker-opt*: [key: string "=" value: text] # Arbitrary daemon flags passed to Docker inside node
  --download-only # Only download and cache ISOs/images without starting cluster
  --driver: string@$MINIKUBE_DRIVERS | string # Virtualization or container driver
  --dry-run # Validate configuration and print plan without creating cluster
  --embed-certs # Embed client certificates directly into kubeconfig
  --enable-default-cni # Deprecated flag to enable default CNI bridge
  --extra-config*: string # Dotted component.key=value arguments passed to kubeadm components
  --extra-disks: int # Number of extra virtual disks attached to the VM
  --feature-gates: string # Comma-separated key=true|false Kubernetes feature gates
  --force # Force minikube to perform possibly unsafe operations (e.g. running as root)
  --force-systemd # Force systemd as the cgroup manager for container runtime and kubelet
  --gpus: string@[all nvidia amd] | string # Allow pods to use NVIDIA or AMD GPUs with docker/krunkit driver
  --ha # Create Highly Available multi-control-plane cluster (requires >=3 nodes)
  --host-dns-resolver[=]: bool # Enable host DNS resolver proxy in VM drivers
  --host-only-cidr: string # CIDR used for the minikube VM host-only network adapter
  --host-only-nic-type: string # NIC hardware emulation model for VirtualBox host-only adapter
  --image-mirror-country: string # Two-letter ISO country code for mirror selection (e.g. cn)
  --image-repository: string # Alternative OCI registry mirror to pull Kubernetes system images from
  --insecure-registry*: list<string> # Insecure Docker registries allowed by the container runtime
  --install-addons[=]: bool # Install enabled addons during cluster startup
  --iso-url*: list<string> # Locations to fetch the minikube boot ISO from
  --kubernetes-version: string # Kubernetes version to deploy (e.g. v1.31.0, stable, latest, none)
  --kvm-gpu # Enable experimental NVIDIA GPU passthrough in KVM2
  --kvm-hidden # Hide KVM hypervisor CPUID signature inside guest VM
  --kvm-network: string # KVM default libvirt network name
  --kvm-numa-count: int # Simulate NUMA node topology count inside KVM2 VM
  --kvm-qemu-uri: string # Libvirt QEMU connection URI (default qemu:///system)
  --listen-address: string # IP address on host to bind exposed container ports to
  --memory: string # Amount of RAM to allocate to Kubernetes (e.g. 4096, 8g, max, no-limit)
  --mount # Automatically start a 9p directory mount daemon alongside cluster
  --mount-9p-version: string # Specify 9p version used by --mount
  --mount-gid: string # Default group ID used by --mount
  --mount-ip: string # Host IP bound by --mount server
  --mount-msize: int # 9p packet byte size used by --mount
  --mount-options*: list<string> # Additional mount options for --mount
  --mount-port: int # Port bound by --mount 9p server
  --mount-string: [source: path ":" target: path] | string # Source:destination argument passed to minikube mount daemon
  --mount-type: string@[9p] | string # Mount backend filesystem type
  --mount-uid: string # Default user ID used by --mount
  --namespace: string # Named default namespace to activate in kubeconfig context
  --nat-nic-type: string # NIC hardware emulation model for VirtualBox NAT adapter
  --network: string # Custom Docker/Podman/KVM network name to run minikube on
  --network-plugin: string # Kubelet network plugin name (cni)
  --nfs-share*: list<path> # Local folders to share with Guest via NFS
  --nfs-shares-root: path # Root directory inside Guest where NFS shares are mounted
  --no-kubernetes # Start VM/container runtime only without starting a Kubernetes cluster
  --no-vtx-check # Disable checking for hardware virtualization availability in VirtualBox
  --nodes(-n): int # Total number of nodes to spin up in the cluster
  --output(-o): string@[text json] # Output format of start progress events
  --ports*: list<string> # List of ports that should be exposed in container drivers
  --preload[=]: bool # Download prebuilt Kubernetes tarball cache before booting node
  --qemu-firmware-path: path # Path to custom UEFI/OVMF firmware file for qemu2 driver
  --registry-mirror*: list<string> # Registry mirrors passed to the Docker daemon
  --service-cluster-ip-range: string # CIDR range from which ClusterIP Services are allocated
  --socket-vmnet-client-path: path # Path to socket_vmnet_client binary on macOS
  --socket-vmnet-path: path # Path to socket_vmnet UNIX socket on macOS
  --ssh-ip-address: string # Remote machine IP address (for --driver=ssh)
  --ssh-key: path # Private SSH key path (for --driver=ssh)
  --ssh-port: int # Remote SSH port (for --driver=ssh)
  --ssh-user: string # Remote SSH username (for --driver=ssh)
  --static-ip: string # Set a static IPv4 address for the minikube container/VM
  --subnet: string # Subnet CIDR to be used on kic/docker network
  --trace: string@[gcp] # Send startup trace spans to backend
  --uuid: string # Provide explicit VM UUID to restore macOS MAC address affinity
  --vm # Filter to use only full hypervisor VM drivers
  --vm-driver: string@$MINIKUBE_DRIVERS | string # Deprecated alias for --driver
  --wait*: list<string@[apiserver system_pods default_sa apps_running node_ready kubelet all none true false]> # Components to wait for before returning
  --wait-timeout: string # Max duration to wait per Kubernetes readiness check (e.g. 6m0s)
]

# Get the status of a local Kubernetes cluster
export extern "minikube status" [
  --format(-f): string # Go template format string for status output
  --layout(-l): string@[nodes cluster] # Status display layout
  --node(-n): string # Check status of a single specific node
  --output(-o): string@[text json] # Output format
  --watch(-w): string # Continuously refresh status at specified interval (e.g. 2s)
]

# Stop a running local Kubernetes cluster while preserving state
export extern "minikube stop" [
  --all # Set flag to stop all running profiles
  --cancel-scheduled # Cancel any previously scheduled delayed stop
  --keep-context-active # Keep kubeconfig current-context active even after cluster stops
  --output(-o): string@[text json] # Output format
  --schedule: string # Schedule stop to execute after given duration (e.g. 30m)
]

# Connect to LoadBalancer services by creating host network routes
export extern "minikube tunnel" [
  --bind-address: string # Bind tunnel services to specific IP (or '*' for all interfaces)
  --cleanup(-c) # Clean up old orphaned tunnel network routes on startup
]

# Unpause paused Kubernetes containers
export extern "minikube unpause" [
  --all-namespaces(-A) # Unpause containers across all namespaces
  --namespaces(-n)*: list<string> # Namespaces whose containers should be unpaused
  --output(-o): string@[text json] # Output format
]

# Check current and latest available minikube release version
export extern "minikube update-check" []

# Update kubeconfig IP/port/certificate context entry in case cluster was restarted
export extern "minikube update-context" []

# Print the version of minikube
export extern "minikube version" [
  --components # Also list versions of all bundled softwares and drivers
  --output(-o): string@[json yaml] # Structured output format
  --short # Print just the version number string
]

# Legacy flat subcommands from autogen_ref/minikube.nu for strict superset coverage

# Disable the addon with ADDON_NAME within minikube (legacy flat form)
export extern "minikube disable" [
  addon: string@$MINIKUBE_ADDONS | string # Addon name to disable
]

# Enable the addon with ADDON_NAME within minikube (legacy flat form)
export extern "minikube enable" [
  addon: string@$MINIKUBE_ADDONS | string # Addon name to enable
]

# List all available minikube addons and current status (legacy flat form)
export extern "minikube list" []

# Open the addon with ADDON_NAME within minikube (legacy flat form)
export extern "minikube open" [
  --format: string # Format to output addon URL in
  --https # Open the addon URL with https instead of http
  --url # Display the Kubernetes addon URL instead of opening it
  addon: string@$MINIKUBE_ADDONS | string # Addon name to open
]

# Generate bash completion (legacy flat form from autogen_ref)
export extern "minikube bash" []

# Get the value of PROPERTY_NAME from minikube config (legacy flat form)
export extern "minikube get" [
  property: string@$MINIKUBE_CONFIG_PROPERTIES | string # Config property name
]

# Set an individual value in minikube config (legacy flat form)
export extern "minikube set" [
  property: string@$MINIKUBE_CONFIG_PROPERTIES | string # Config property name
  value: string@$MINIKUBE_DRIVERS | string # Property value
]

# Unset an individual value in minikube config (legacy flat form)
export extern "minikube unset" [
  property: string@$MINIKUBE_CONFIG_PROPERTIES | string # Config property name
]

# Display values currently set in minikube config (legacy flat form)
export extern "minikube view" [
  --format: string # Go template format string for config view output
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
