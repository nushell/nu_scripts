# Completions for tilt (Multi-service Kubernetes local development environment orchestrator)

const TILT_WEB_MODES = {
  default: "Default bundled web UI assets"
  local: "Serve Tilt web UI from local development server"
  prod: "Serve production bundled web UI assets"
  prebuilt: "Serve prebuilt web UI snapshot"
}

const TILT_LOG_SOURCES = {
  all: "Both build and runtime container logs"
  build: "Only build and Tiltfile evaluation logs"
  runtime: "Only running pod/container runtime logs"
}

const TILT_LOG_LEVELS = {
  warn: "Warning and error log lines only"
  error: "Error log lines only"
}

const TILT_API_RESOURCES = {
  cluster: "Kubernetes or Docker cluster connection object"
  cmd: "Local command process managed by Tilt"
  configmap: "Tilt internal configuration map"
  dockercomposeservice: "Docker Compose service managed by Tilt"
  dockerimage: "Container image built by Tilt"
  extension: "Loaded Tiltfile extension instance"
  extensionrepo: "Source repository for Tiltfile extensions"
  filewatch: "Filesystem watcher trigger specification"
  helmrelease: "Helm release managed by Tilt"
  imagetarget: "Image build target specification"
  kubernetesapply: "Kubernetes YAML/Helm apply target"
  kubernetesdiscovery: "Pod discovery and port-forward tracker"
  local: "Local execution command resource"
  portforward: "Active local-to-pod port forward"
  session: "Active Tilt up/ci execution session"
  tiltfile: "Evaluated Tiltfile script object"
  togglebutton: "UI toggle button state"
  uibutton: "Interactive UI action button"
  uiresource: "Unified dashboard status of a Tilt resource"
  uisession: "Dashboard global UI session state"
}

const TILT_OUTPUT_FORMATS = {
  json: "JSON structured API output"
  yaml: "YAML structured API output"
  name: "Print resource kind/name only"
  wide: "Extended plain-text table output"
  "jsonpath=": "Extract fields with JSONPath expression"
  "go-template=": "Format fields with Go template string"
}

def tilt-resolve-file [explicit?: path]: nothing -> string {
  if ($explicit != null) and (($explicit | into string | str trim) != "") {
    return ($explicit | into string | path expand)
  }
  if ("Tiltfile" | path exists) {
    return "Tiltfile"
  }
  if ("tiltfile" | path exists) {
    return "tiltfile"
  }
  "Tiltfile"
}

# Parse resource and image target names from Tiltfile (or --file/-f)
@refresh 5sec --watch [Tiltfile tiltfile]
def tilt-resources [--file: path]: nothing -> table<name: string, kind: string, description: string> {
  let target = (tilt-resolve-file $file)
  if not ($target | path exists) {
    return []
  }

  let content = (try { open --raw $target } catch { "" })
  if ($content | is-empty) {
    return []
  }

  let base = ($target | path basename)

  # Match k8s_resource(..., new_name='alias') overrides first
  let k8s_renamed = (
    $content
    | parse --regex 'k8s_resource\s*\([^)]*?new_name\s*=\s*["\x27](?<name>[^"\x27]+)["\x27]'
    | each {|m| {name: $m.name, kind: "k8s_resource", description: $"k8s_resource [new_name] in ($base)"} }
  )

  # Match positional or named first arg of resource/build functions in Starlark
  let direct_calls = (
    $content
    | parse --regex '(?<fn>local_resource|k8s_resource|helm_resource|helm_remote|dc_resource|docker_build|custom_build)\s*\(\s*(?:(?:name|workload|ref)\s*=\s*)?["\x27](?<name>[^"\x27]+)["\x27]'
    | each {|m|
      {
        name: $m.name
        kind: $m.fn
        description: $"($m.fn) in ($base)"
      }
    }
  )

  [$k8s_renamed $direct_calls]
  | flatten
  | where {|r| ($r.name | str trim) != "" }
  | uniq-by name
}

# Read Kubernetes contexts from $env.KUBECONFIG or ~/.kube/config
@refresh 5sec --watch [~/.kube/config kubeconfig kubeconfig.yaml]
def tilt-kube-contexts []: nothing -> table<name: string, description: string> {
  let raw = ($env.KUBECONFIG? | default "" | str trim)
  let files = if ($raw | is-empty) {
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

  $files
  | where {|p| $p | path exists }
  | each {|f|
    try {
      let doc = (open --raw $f | from yaml)
      if ($doc | describe | str starts-with "record") {
        ($doc.contexts? | default [])
        | each {|c|
          let n = ($c.name? | default "" | into string | str trim)
          let cl = ($c.context?.cluster? | default "" | into string)
          if $n != "" {
            {name: $n, description: (if $cl != "" { $"cluster=($cl)" } else { "Kubernetes context" })}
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
  | uniq-by name
}

# Shared connection flags to communicate with a running Tilt apiserver
type tilt-server-flags = (
  --host: string # Host for the Tilt HTTP/API server (default localhost)
  --port: int # Port for the Tilt HTTP/API server (default 10350)
)

# Shared kubectl-style output flags for Tilt API server commands
type tilt-kubectl-output-flags = (
  --allow-missing-template-keys[=]: bool # Ignore missing keys in templates
  --output(-o): string@$TILT_OUTPUT_FORMATS | string # Output format (json, yaml, wide, name, jsonpath=...)
  --show-managed-fields # Keep managedFields when printing objects in JSON or YAML
  --template: string # Template string or path to template file
)

# Manage multi-service local Kubernetes development environments defined by a Tiltfile
@global [--debug --help --klog --verbose]
export extern tilt [
  --debug # Enable debug logging
  --help(-h) # Show help for tilt
  --klog: int # Enable Kubernetes client klog verbosity level (0-9)
  --verbose(-v) # Enable verbose logging
]

# Experimental and alpha Tilt subcommands
export extern "tilt alpha" []

# Record HTTP Archive (HAR) logs of Tilt web interactions
export extern "tilt alpha har" [
  ...tilt-server-flags
  output?: path # Output HAR file path
]

# Open an interactive shell inside the container of a Tilt resource
export extern "tilt alpha shell" [
  ...tilt-server-flags
  --container(-c): string # Target container name inside pod
  resource: string@tilt-resources.name | string # Resource name to open shell in
  ...command: string # Optional command to run inside container
]

# Execute a Tiltfile and dump its JSON evaluation result without deploying
export extern "tilt alpha tiltfile-result" [
  --exit-control # Respect fail() calls with non-zero exit codes
  --file(-f): path # Path to Tiltfile to evaluate
  ...args: string # Arguments passed to Tiltfile config.parse()
]

# Render and watch API server resources using updog experimental viewer
export extern "tilt alpha updog" [
  ...tilt-server-flags
  ...args: string # Target API resource specifiers
]

# Print the supported API resources on the running Tilt server
export extern "tilt api-resources" [
  ...tilt-server-flags
  --api-group: string # Limit to resources in the specified API group
  --cached # Use cached list of resources if available
  --namespaced[=]: bool # Filter by whether resources are namespaced
  --no-headers # Do not print column headers
  --output(-o): string@[wide name] # Output format
  --sort-by: string@[name kind] # Sort resource list by field
  --verbs*: list<string> # Filter resources supporting specific verbs
]

# Apply a configuration to a Tilt API resource by file name or stdin
export extern "tilt apply" [
  ...tilt-server-flags
  ...tilt-kubectl-output-flags
  --dry-run: string@[none client server] # Preview object changes without persisting
  --field-manager: string # Name of manager used to track field ownership
  --filename(-f)*: path # Files or directories containing Tilt API resource manifests
  --force # Delete and re-create the specified API resource
  --force-conflicts # Overwrite fields on server-side apply conflict
  --kustomize(-k): directory # Process a kustomization directory
  --recursive(-R) # Process directories in -f/--filename recursively
  --server-side # Run apply merge in the Tilt apiserver
]

# Change the Tiltfile command-line args on a running Tilt instance
export extern "tilt args" [
  ...tilt-server-flags
  --clear # Clear all currently set Tiltfile args
  ...resources: string@tilt-resources.name | string # Resource filter or args passed to Tiltfile
]

# Batch build, deploy, and wait for all Tiltfile resources in CI mode
@example "Run Tiltfile in CI mode with a 5m timeout" { tilt ci -f Tiltfile --timeout 5m }
export extern "tilt ci" [
  ...tilt-server-flags
  --context: string@tilt-kube-contexts.name | string # Kubernetes context override
  --file(-f): path # Path to Tiltfile (default ./Tiltfile)
  --grace-period: string # Time to allow logs to drain before exiting on failure
  --namespace: string # Default Kubernetes namespace for workloads
  --output-snapshot-on-exit: path # Write UI/engine snapshot JSON to path on exit
  --timeout: string # Maximum duration for all resources to become ready (e.g. 10m)
  ...resources: string@tilt-resources.name | string # Subset of Tiltfile resources to run
]

# Generate shell autocompletion script for the specified shell
export extern "tilt completion" [
  shell: string@[bash zsh fish powershell] # Target shell name
]

# Create a Tilt API resource from a file or from stdin
export extern "tilt create" [
  ...tilt-server-flags
  ...tilt-kubectl-output-flags
  --dry-run: string@[none client server] # Preview creation without persisting
  --filename(-f)*: path # Files containing Tilt API resource definitions
  --raw: string # Raw URI to POST to the Tilt apiserver
]

# Delete Tilt API resources by filenames, stdin, or type and names
export extern "tilt delete" [
  ...tilt-server-flags
  --all # Delete all resources of the specified type
  --dry-run: string@[none client server] # Preview deletion without persisting
  --filename(-f)*: path # Files containing resources to delete
  --force # Immediately remove resources from API
  --grace-period: int # Period of time in seconds given to resource to terminate
  --ignore-not-found # Treat resource not found as a successful delete
  --selector(-l): string # Label selector to filter resources to delete
  --wait[=]: bool # Wait for resources to be gone before returning
  type_or_name?: string@$TILT_API_RESOURCES | string # API resource kind or TYPE/NAME
  ...names: string@tilt-resources.name | string # Specific resource names to delete
]

# Launch a self-contained Tilt demo environment cluster
export extern "tilt demo" [
  ...tilt-server-flags
  --branch: string # Git branch of tilt-avatars demo repo to check out
  --no-browser # Do not automatically open browser window
]

# Show detailed status of a specific Tilt API resource or group of resources
export extern "tilt describe" [
  ...tilt-server-flags
  --filename(-f)*: path # Files identifying resources to describe
  --selector(-l): string # Label selector to filter resources
  --show-events[=]: bool # Display events related to the described object
  type_or_name?: string@$TILT_API_RESOURCES | string # API resource kind (e.g. uiresource, cmd, filewatch)
  ...names: string@tilt-resources.name | string # Resource names to describe
]

# Disable live Tiltfile resources in a running Tilt session
export extern "tilt disable" [
  ...tilt-server-flags
  --all # Disable all resources
  --labels(-l)*: list<string> # Disable all resources matching specified labels
  ...resources: string@tilt-resources.name | string # Resource names to disable
]

# Execute Docker CLI commands against the Docker environment Tilt is connected to
export extern "tilt docker" [
  ...tilt-server-flags
  --file(-f): path # Path to Tiltfile to determine Docker environment
  ...args: string # Arguments forwarded to docker
]

# Run Docker image pruning using Tilt's garbage collection rules
export extern "tilt docker-prune" [
  ...tilt-server-flags
  --file(-f): path # Path to Tiltfile
]

# Print diagnostic information about the Tilt client, Docker, and Kubernetes cluster
export extern "tilt doctor" [
  ...tilt-server-flags
]

# Delete Kubernetes resources created by a Tiltfile
export extern "tilt down" [
  --context: string@tilt-kube-contexts.name | string # Kubernetes context override
  --delete-namespaces # Also delete namespaces created by the Tiltfile
  --file(-f): path # Path to Tiltfile (default ./Tiltfile)
  --namespace: string # Default namespace override
  ...resources: string@tilt-resources.name | string # Subset of Tiltfile resources to tear down
]

# Dump internal Tilt state, schemas, or documentation
export extern "tilt dump" []

# Dump Markdown or manpage CLI documentation for Tilt
export extern "tilt dump cli-docs" [
  --dir: directory # Output directory to write generated CLI docs
]

# Dump the internal Tilt engine state JSON from a running session
export extern "tilt dump engine" [
  ...tilt-server-flags
]

# Determine the ref and metadata under which Tilt deployed a given image
export extern "tilt dump image-deploy-ref" [
  --context: string@tilt-kube-contexts.name | string # Kubernetes context override
  --namespace: string # Namespace to inspect
  image: string # Base container image name
]

# Dump the OpenAPI specification for the Tilt apiserver types
export extern "tilt dump openapi" [
  --file: path # Output path for OpenAPI spec
]

# Dump the evaluated Tiltfile AST/execution representation
export extern "tilt dump tiltfile(Tiltfile)" [
  ...tilt-server-flags
  --file(-f): path # Path to Tiltfile
]

# Dump the webview JSON state backing the Tilt browser UI
export extern "tilt dump webview" [
  ...tilt-server-flags
]

# Edit a live Tilt API resource on the server
export extern "tilt edit" [
  ...tilt-server-flags
  ...tilt-kubectl-output-flags
  --filename(-f)*: path # Files identifying resource to edit
  type_or_name?: string@$TILT_API_RESOURCES | string # API resource kind or TYPE/NAME
  name?: string@tilt-resources.name | string # Resource name to edit
]

# Enable disabled Tiltfile resources in a running Tilt session
export extern "tilt enable" [
  ...tilt-server-flags
  --all # Enable all resources
  --labels(-l)*: list<string> # Enable all resources matching specified labels
  --only # Enable only the specified resources and disable all others
  ...resources: string@tilt-resources.name | string # Resource names to enable
]

# Print documentation for Tilt API resource types and fields
export extern "tilt explain" [
  ...tilt-server-flags
  --api-version: string # Explain resource fields from a specific API groupVersion
  --recursive # Print all nested fields of the API resource schema
  resource: string@$TILT_API_RESOURCES | string # API resource or dotted field path (e.g. uiresource.status)
]

# Display one or many Tilt API resources from a running session
export extern "tilt get" [
  ...tilt-server-flags
  ...tilt-kubectl-output-flags
  --filename(-f)*: path # Files identifying resources to get
  --ignore-not-found # Return exit code 0 if requested resource does not exist
  --no-headers # Do not print column headers in table output
  --selector(-l): string # Label selector query to filter on
  --show-kind # Always include resource kind prefix in output names
  --show-labels # Show all resource labels as the final table column
  --watch(-w) # Watch for changes after listing the requested objects
  --watch-only # Watch for changes without printing initial state first
  type_or_name?: string@$TILT_API_RESOURCES | string # API resource kind (e.g. uiresources, cmds, filewatches)
  ...names: string@tilt-resources.name | string # Optional specific resource names
]

# Help about any Tilt command
export extern "tilt help" [
  ...command: string # Command path to inspect
]

# Stream or fetch logs from a running Tilt instance
@example "Follow error logs for api and worker resources" { tilt logs -f --level error api worker }
export extern "tilt logs" [
  ...tilt-server-flags
  --follow(-f) # Stream logs continuously from the running Tilt session
  --json # Output structured log lines as JSON objects
  --level: string@$TILT_LOG_LEVELS # Filter logs by minimum severity (warn or error)
  --since: string # Only return logs newer than a relative duration like 5m or 1h
  --source: string@$TILT_LOG_SOURCES # Filter log stream by origin (all, build, runtime)
  --tail: int # Lines of recent log file to display (-1 for all)
  ...resources: string@tilt-resources.name | string # Filter logs to specific Tilt resource names
]

# Language Server Protocol commands for Starlark / Tiltfile IDE support
export extern "tilt lsp" []

# Start the Tiltfile Starlark language server
export extern "tilt lsp start" [
  --address: string # Listen on TCP host:port instead of stdio
  --debug # Verbose LSP protocol debug logging
  --stdio # Communicate with LSP client over stdin/stdout
]

# Update fields of a live Tilt API resource using strategic, JSON, or merge patch
export extern "tilt patch" [
  ...tilt-server-flags
  ...tilt-kubectl-output-flags
  --dry-run: string@[none client server] # Preview patch without persisting
  --filename(-f)*: path # Files identifying resource to patch
  --patch(-p): string # Inline JSON or YAML patch payload
  --patch-file: path # File containing patch payload
  --type: string@[json merge strategic] # Patch merge strategy
  type_or_name?: string@$TILT_API_RESOURCES | string # API resource kind or TYPE/NAME
  name?: string@tilt-resources.name | string # Resource name to patch
]

# Force an immediate update/rebuild trigger for a manual or live Tilt resource
@example "Trigger immediate rebuild of backend service" { tilt trigger backend }
export extern "tilt trigger" [
  ...tilt-server-flags
  resource: string@tilt-resources.name | string # Name of Tilt resource or UIButton to trigger
]

# Start Tilt and continuously build, deploy, and watch resources in a Tiltfile
@example "Start Tilt watching specific services in Tiltfile" { tilt up -f Tiltfile frontend api }
export extern "tilt up" [
  ...tilt-server-flags
  --context: string@tilt-kube-contexts.name | string # Kubernetes context override
  --file(-f): path # Path to Tiltfile (default ./Tiltfile)
  --hud[=]: bool # Enable legacy terminal HUD interface
  --legacy # Open legacy terminal UI instead of web dashboard
  --namespace: string # Default Kubernetes namespace for workloads
  --output-snapshot-on-exit: path # Write engine snapshot JSON to file when Tilt exits
  --stream # Stream logs directly to stdout without terminal TUI
  --watch[=]: bool # Automatically rebuild and redeploy when watched files change
  --web-mode: string@$TILT_WEB_MODES # Select web UI asset mode
  ...resources: string@tilt-resources.name | string # Subset of Tiltfile resources to run
]

# Verify that the Tilt binary installation works properly
export extern "tilt verify-install" []

# Print current Tilt client build version
export extern "tilt version" []

# Wait for a specific condition on one or many Tilt API resources
export extern "tilt wait" [
  ...tilt-server-flags
  ...tilt-kubectl-output-flags
  --all # Select all resources of the specified resource type
  --filename(-f)*: path # Files identifying resources to wait on
  --for: string # Condition to wait on (e.g. delete, condition=Ready, jsonpath=...)
  --selector(-l): string # Label selector to filter resources
  --timeout: string # Maximum length of time to wait before giving up (e.g. 60s)
  type_or_name?: string@$TILT_API_RESOURCES | string # API resource kind or TYPE/NAME
  ...names: string@tilt-resources.name | string # Resource names to wait on
]
