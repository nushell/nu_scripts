# Completions for skaffold (Continuous Kubernetes development and deployment workflow tool)

const SKAFFOLD_VERBOSITY = {
  options: {case_sensitive: false}
  completions: {
    panic: "Log only panic events"
    fatal: "Log fatal errors"
    error: "Log error messages"
    warn: "Log warnings and errors"
    warning: "Log warnings and errors"
    info: "Log informational events"
    debug: "Log verbose debug events"
    trace: "Log finest-grained trace events"
  }
}

const SKAFFOLD_TRIGGERS = {
  notify: "Trigger rebuild/redeploy immediately on filesystem notification"
  polling: "Poll filesystem periodically for changes"
  manual: "Rebuild and redeploy only when user presses Enter"
}

const SKAFFOLD_INSPECT_FORMATS = {
  json: "Machine-readable JSON output"
}

def skaffold-yaml-docs [file: string]: nothing -> list<any> {
  try {
    if not ($file | path exists) {
      return []
    }
    let parsed = (open --raw $file | from yaml)
    let d = ($parsed | describe)
    if ($d | str starts-with "record") {
      [$parsed]
    } else if ($d | str starts-with "list") or ($d | str starts-with "table") {
      $parsed | where {|item| ($item | describe | str starts-with "record") }
    } else {
      []
    }
  } catch {
    []
  }
}

def skaffold-resolve-file [explicit?: path]: nothing -> string {
  if ($explicit != null) and (($explicit | into string | str trim) != "") {
    return ($explicit | into string | path expand)
  }
  for candidate in ["skaffold.yaml" "skaffold.yml"] {
    if ($candidate | path exists) {
      return $candidate
    }
  }
  "skaffold.yaml"
}

# Read Skaffold profile names from skaffold.yaml or --filename(-f)
@refresh 5sec --watch [skaffold.yaml skaffold.yml]
def skaffold-profiles [--filename: path]: nothing -> table<name: string, description: string> {
  let target = (skaffold-resolve-file $filename)
  let base = ($target | path basename)
  skaffold-yaml-docs $target
  | each {|doc|
    let mod_name = ($doc.metadata?.name? | default "" | into string | str trim)
    ($doc.profiles? | default [])
    | each {|p|
      let pname = ($p.name? | default "" | into string | str trim)
      if $pname != "" {
        let suffix = if $mod_name != "" { $" in module ($mod_name) [($base)]" } else { $" in ($base)" }
        {name: $pname, description: $"Skaffold profile($suffix)"}
      } else {
        null
      }
    }
    | where {|x| $x != null }
  }
  | flatten
  | uniq-by name
}

# Read Skaffold module names (metadata.name) from skaffold.yaml or --filename(-f)
@refresh 5sec --watch [skaffold.yaml skaffold.yml]
def skaffold-modules [--filename: path]: nothing -> table<name: string, description: string> {
  let target = (skaffold-resolve-file $filename)
  let base = ($target | path basename)
  skaffold-yaml-docs $target
  | each {|doc|
    let mname = ($doc.metadata?.name? | default "" | into string | str trim)
    let api = ($doc.apiVersion? | default "" | into string | str trim)
    if $mname != "" {
      {name: $mname, description: $"Skaffold module [($api)] in ($base)"}
    } else {
      null
    }
  }
  | where {|x| $x != null }
  | uniq-by name
}

# Read Kubernetes contexts from $env.KUBECONFIG or ~/.kube/config for --kube-context
@refresh 5sec --watch [~/.kube/config kubeconfig kubeconfig.yaml]
def skaffold-kube-contexts [--kubeconfig: path]: nothing -> table<name: string, description: string> {
  let files = if ($kubeconfig != null) and (($kubeconfig | into string | str trim) != "") {
    [($kubeconfig | into string | path expand)]
  } else {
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

# Shared Skaffold pipeline and configuration flags
type skaffold-pipeline-flags = (
  --assume-yes(-y) # Do not prompt for affirmative confirmation
  --auto-create-config[=]: bool # Automatically create default config if skaffold.yaml is missing
  --cache-artifacts[=]: bool # Enable artifact caching across runs
  --cache-file: path # Specify location of the Skaffold artifact cache file
  --config(-c): path # File for global Skaffold configuration (default ~/.skaffold/config)
  --default-repo(-d): string # Default container image repository URI
  --filename(-f): path # Path or URL to the Skaffold config YAML (default skaffold.yaml)
  --insecure-registry*: string # Target registries for built images which are not secure
  --kube-context: string@skaffold-kube-contexts.name | string # Deploy to this Kubernetes context
  --kubeconfig: path # Use this kubeconfig file to connect to the cluster
  --module(-m)*: list<string@skaffold-modules.name | string> # Filter Skaffold execution to specific module name(s)
  --namespace(-n): string # Run deployments in the specified Kubernetes namespace
  --profile(-p)*: list<string@skaffold-profiles.name | string> # Activate profiles by name (prefixed with - to disable a profile)
  --profile-auto-activation[=]: bool # Automatically activate profiles matching activation criteria
  --propagate-profiles[=]: bool # Propagate profiles given by --profile across imported dependencies
  --remote-cache-dir: directory # Directory location for remote git dependency cache
  --sync-remote-cache: string@[always missing never] # Control how Skaffold syncs remote git config cache
  --toot # Emit a terminal bell when deploy finishes
)

# Shared Skaffold inner-loop deploy/watch flags
type skaffold-loop-flags = (
  --auto-build[=]: bool # Automatically build artifacts on file changes
  --auto-deploy[=]: bool # Automatically redeploy workloads on file changes
  --auto-sync[=]: bool # Automatically sync changed files into running containers
  --cleanup[=]: bool # Delete deployments after dev or debug mode is interrupted
  --force[=]: bool # Recreate Kubernetes resources if necessary for deployment
  --label(-l)*: [key: string "=" value: text] # Add custom labels to deployed Kubernetes objects (key=value)
  --no-prune[=]: bool # Skip pruning images and containers built by Skaffold
  --no-prune-children[=]: bool # Skip pruning intermediary layers built by Skaffold
  --port-forward[=]: list<string@[user debug pods services off]> | bool # Port-forward exposed resources automatically
  --rpc-http-port: int # TCP port to expose Skaffold event REST API over HTTP
  --rpc-port: int # TCP port to expose Skaffold gRPC event API
  --skip-tests[=]: bool # Disable running tests after build phase
  --status-check[=]: bool # Wait for deployed workloads to stabilize
  --tail[=]: bool # Stream logs from deployed objects
  --trigger: string@$SKAFFOLD_TRIGGERS # How change detection is triggered (notify, polling, manual)
  --wait-for-connection[=]: bool # Block ending execution until /v1/events client connects
  --watch-image*: string # Filter artifacts watched for changes
  --watch-poll-interval(-i): int # Interval in ms between polls when --trigger=polling
)

# Easy and repeatable Kubernetes development and continuous delivery
@global [--color --help --interactive --timestamps --update-check --verbosity]
export extern skaffold [
  --color: int # Specify default ANSI color code for Skaffold output
  --help(-h) # Show help information
  --interactive[=]: bool # Allow user prompts for more information
  --timestamps # Print timestamps in logs
  --update-check[=]: bool # Check for a more recent version of Skaffold
  --verbosity(-v): string@$SKAFFOLD_VERBOSITY # Log level
]

# Apply hydrated Kubernetes manifests to a cluster
export extern "skaffold apply" [
  ...skaffold-pipeline-flags
  --force[=]: bool # Recreate Kubernetes resources if necessary for deployment
  --iterative-status-check[=]: bool # Run `status-check` iteratively after each deploy step
  --label(-l)*: [key: string "=" value: text] # Add custom labels to deployed objects
  --status-check[=]: bool # Wait for deployed resources to stabilize
  --tail[=]: bool # Stream logs from deployed objects
  ...manifests: path # Hydrated manifest file paths to apply
]

# Build the container image artifacts
@example "Build artifacts for specific profile and module" { skaffold build -f skaffold.yaml -p staging -m backend }
@example "Build the artifacts" "skaffold build -f <skaffold_yaml>"
export extern "skaffold build" [
  ...skaffold-pipeline-flags
  --build-concurrency: int # Number of concurrently running image builds (0 for unlimited)
  --build-image(-b)*: string # Only build artifacts with image names matching pattern
  --dry-run # Print build plan without executing image builds
  --file-output: path # Filename to write build result JSON output to
  --muted-build[=]: bool # Suppress build output logs to console
  --output(-o): string # Go template format for printing build results
  --platform*: string # Target platform(s) in os/arch[/variant] format (e.g. linux/amd64)
  --push[=]: bool # Push the built images to the target registry
  --quiet(-q) # Suppress the build output and print image result only
  --tag(-t): string # Custom image tag to use instead of tagger policy
]

# Output shell completion code for the specified shell
export extern "skaffold completion" [
  shell: string@[bash zsh fish powershell] # Target shell name
]

# Interact with global Skaffold config options
export extern "skaffold config" []

# List all values set in the global Skaffold config
export extern "skaffold config list" [
  --all(-a) # Show values for all kubecontexts
  --config(-c): path # Path to Skaffold config
  --kube-context(-k): string@skaffold-kube-contexts.name | string # Kubectl context to inspect values for
]

# Set a value in the global Skaffold config
export extern "skaffold config set" [
  --config(-c): path # Path to Skaffold config
  --global(-g) # Set value globally rather than per kubecontext
  --kube-context(-k): string@skaffold-kube-contexts.name | string # Kubectl context to set value against
  property: string@[default-repo multi-level-repo local-cluster insecure-registries debug-helpers-registry update-check survey collect-metrics] | string # Config key name
  value: string # Value to store
]

# Unset a value in the global Skaffold config
export extern "skaffold config unset" [
  --config(-c): path # Path to Skaffold config
  --global(-g) # Unset value globally rather than per kubecontext
  --kube-context(-k): string@skaffold-kube-contexts.name | string # Kubectl context to unset value from
  property: string@[default-repo multi-level-repo local-cluster insecure-registries debug-helpers-registry update-check survey collect-metrics] | string # Config key name
]

# Export third-party notices and credits to a directory
export extern "skaffold credits" [
  --dir(-d): directory # Destination directory to write OSS credit files
]

# Run a pipeline in debug mode with language runtime debuggers configured
export extern "skaffold debug" [
  ...skaffold-pipeline-flags
  ...skaffold-loop-flags
  --protocols*: list<string@[dlv gdb jdwp nodejs python netcore]> # Priority-sorted list of debugger protocols
]

# Delete any resources deployed by Skaffold
export extern "skaffold delete" [
  ...skaffold-pipeline-flags
  --dry-run # Print resources to be deleted without deleting them
]

# Deploy pre-built artifacts to Kubernetes
@example "Deploy the artifacts" "skaffold deploy -f <skaffold_yaml>"
export extern "skaffold deploy" [
  ...skaffold-pipeline-flags
  --build-artifacts(-a): path # File containing JSON build result output from a previous 'skaffold build'
  --force[=]: bool # Recreate Kubernetes resources if necessary
  --images(-i)*: string # Pre-built image reference(s) to deploy
  --label(-l)*: [key: string "=" value: text] # Add custom labels to deployed objects
  --load-images # Ensure pre-built images are loaded into local cluster nodes
  --port-forward[=]: list<string@[user debug pods services off]> | bool # Port-forward exposed resources
  --status-check[=]: bool # Wait for deployed workloads to stabilize
  --tail[=]: bool # Stream logs from deployed objects
]

# Run a pipeline in continuous development mode watching source files
@example "Start inner-loop continuous dev for api module with local profile" { skaffold dev -p local -m api --port-forward }
@example "Build and deploy your app every time your code changes" "skaffold dev -f <skaffold_yaml>"
export extern "skaffold dev" [
  ...skaffold-pipeline-flags
  ...skaffold-loop-flags
]

# Run a diagnostic check on Skaffold configuration and environment
@example "Run a diagnostic on Skaffold" "skaffold diagnose -f <skaffold_yaml>"
export extern "skaffold diagnose" [
  ...skaffold-pipeline-flags
  --yaml-only # Only print the effective resolved skaffold.yaml configuration
]

# Execute a custom action defined in skaffold.yaml
export extern "skaffold exec" [
  ...skaffold-pipeline-flags
  --build-artifacts(-a): path # File containing build result output from previous 'skaffold build'
  --images*: string # Pre-built image tags for custom actions
  action: string # Name of the custom action defined in customActions
]

# Filter and transform rendered Kubernetes manifests from stdin
export extern "skaffold filter" [
  ...skaffold-pipeline-flags
  --build-artifacts(-a): path # File containing JSON build result output
  --debugging # Apply Skaffold debug runtime transformations to manifests
]

# Update old configuration file to a newer Skaffold schema version
export extern "skaffold fix" [
  --assume-yes(-y) # Do not prompt for confirmation
  --filename(-f): path # Path to Skaffold config to upgrade
  --module(-m)*: list<string@skaffold-modules.name | string> # Filter to specific modules
  --output(-o): path # File to write upgraded config to (or overwrite with --overwrite)
  --overwrite # Overwrite original config file in place
  --version: string # Target Skaffold schema apiVersion to upgrade to
]

# Help about any Skaffold command
export extern "skaffold help" [
  ...command: string # Command path to inspect
]

# Generate configuration for deploying an application with Skaffold
export extern "skaffold init" [
  --analyze # Print JSON report of discovered builders and images without writing files
  --artifact(-a)*: string # JSON pair associating build artifact file and image reference
  --assume-yes(-y) # Do not prompt for confirmation
  --compose-file: path # Path to a docker-compose.yaml file to convert
  --filename(-f): path # Output path for generated skaffold.yaml
  --force # Force generation of Skaffold config overwriting existing file
  --generate-manifests # Allow Skaffold to try generating basic Kubernetes manifests
  --kubernetes-manifest(-k)*: path # Explicit Kubernetes manifest paths to include
  --skip-build # Skip generating build artifacts section in Skaffold config
  --skip-unreachable-dirs # Skip directories that cannot be read instead of failing
]

# Helper commands for IDE and CI tooling to inspect skaffold.yaml structure
export extern "skaffold inspect" [
  --format(-o): string@$SKAFFOLD_INSPECT_FORMATS # Output format (default json)
]

# Interact with Skaffold build environment definitions
export extern "skaffold inspect build-env" []

# Add a new build environment definition (googleCloudBuild, cluster, local)
export extern "skaffold inspect build-env add" []

# Add local build environment to skaffold.yaml
export extern "skaffold inspect build-env add local" [
  --filename(-f): path # Path to skaffold.yaml
  --module(-m)*: list<string@skaffold-modules.name | string> # Target module(s)
  --profile(-p): string@skaffold-profiles.name | string # Target profile
  --push[=]: bool # Whether images should be pushed
  --use-buildkit[=]: bool # Whether to use BuildKit
]

# Add Google Cloud Build environment to skaffold.yaml
export extern "skaffold inspect build-env add googleCloudBuild" [
  --filename(-f): path # Path to skaffold.yaml
  --module(-m)*: list<string@skaffold-modules.name | string> # Target module(s)
  --profile(-p): string@skaffold-profiles.name | string # Target profile
  --project-id: string # GCP project ID
]

# Add in-cluster Kaniko/docker build environment to skaffold.yaml
export extern "skaffold inspect build-env add cluster" [
  --filename(-f): path # Path to skaffold.yaml
  --module(-m)*: list<string@skaffold-modules.name | string> # Target module(s)
  --namespace: string # Kubernetes build namespace
  --profile(-p): string@skaffold-profiles.name | string # Target profile
  --pull-secret-path: path # Path to pull secret JSON
]

# List build environments defined in skaffold.yaml
export extern "skaffold inspect build-env list" [
  --filename(-f): path # Path to skaffold.yaml
  --format(-o): string@$SKAFFOLD_INSPECT_FORMATS # Output format
  --module(-m)*: list<string@skaffold-modules.name | string> # Filter by module(s)
  --profile(-p)*: list<string@skaffold-profiles.name | string> # Filter by profile(s)
]

# Modify existing build environment definitions
export extern "skaffold inspect build-env modify" [
  --filename(-f): path # Path to skaffold.yaml
  --profile(-p): string@skaffold-profiles.name | string # Target profile
]

# View Skaffold execution modes information
export extern "skaffold inspect execution-modes" []

# List execution modes configured in skaffold.yaml
export extern "skaffold inspect execution-modes list" [
  --filename(-f): path # Path to skaffold.yaml
  --format(-o): string@$SKAFFOLD_INSPECT_FORMATS # Output format
  --module(-m)*: list<string@skaffold-modules.name | string> # Filter by module(s)
  --profile(-p)*: list<string@skaffold-profiles.name | string> # Filter by profile(s)
]

# View or modify Skaffold job manifest paths
export extern "skaffold inspect job-manifest-paths" []

# List job manifest paths defined in skaffold.yaml
export extern "skaffold inspect job-manifest-paths list" [
  --filename(-f): path # Path to skaffold.yaml
  --format(-o): string@$SKAFFOLD_INSPECT_FORMATS # Output format
  --module(-m)*: list<string@skaffold-modules.name | string> # Filter by module(s)
  --profile(-p)*: list<string@skaffold-profiles.name | string> # Filter by profile(s)
]

# Modify job manifest paths in skaffold.yaml
export extern "skaffold inspect job-manifest-paths modify" [
  --filename(-f): path # Path to skaffold.yaml
  --format(-o): string@$SKAFFOLD_INSPECT_FORMATS # Output format
  --module(-m)*: list<string@skaffold-modules.name | string> # Filter by module(s)
  --profile(-p)*: list<string@skaffold-profiles.name | string> # Filter by profile(s)
  path_map?: path # JSON mapping of manifest paths
]

# View Skaffold module information
export extern "skaffold inspect modules" []

# List modules defined in skaffold.yaml
export extern "skaffold inspect modules list" [
  --filename(-f): path # Path to skaffold.yaml
  --format(-o): string@$SKAFFOLD_INSPECT_FORMATS # Output format
]

# View Kubernetes namespaces defined in manifests and skaffold.yaml
export extern "skaffold inspect namespaces" []

# List namespaces referenced in skaffold.yaml
export extern "skaffold inspect namespaces list" [
  --build-artifacts(-a): path # Path to build artifacts JSON
  --filename(-f): path # Path to skaffold.yaml
  --format(-o): string@$SKAFFOLD_INSPECT_FORMATS # Output format
  --module(-m)*: list<string@skaffold-modules.name | string> # Filter by module(s)
  --profile(-p)*: list<string@skaffold-profiles.name | string> # Filter by profile(s)
]

# View Skaffold profile names and activations
export extern "skaffold inspect profiles" []

# List profiles defined in skaffold.yaml
export extern "skaffold inspect profiles list" [
  --build-env: string@[local googleCloudBuild cluster] # Filter profiles by target build environment
  --filename(-f): path # Path to skaffold.yaml
  --format(-o): string@$SKAFFOLD_INSPECT_FORMATS # Output format
  --module(-m)*: list<string@skaffold-modules.name | string> # Filter by module(s)
]

# View test definitions in skaffold.yaml
export extern "skaffold inspect tests" []

# List tests defined in skaffold.yaml
export extern "skaffold inspect tests list" [
  --filename(-f): path # Path to skaffold.yaml
  --format(-o): string@$SKAFFOLD_INSPECT_FORMATS # Output format
  --module(-m)*: list<string@skaffold-modules.name | string> # Filter by module(s)
  --profile(-p)*: list<string@skaffold-profiles.name | string> # Filter by profile(s)
]

# Print list of global command-line flags accepted by all commands
export extern "skaffold options" []

# Perform all image builds, tests, and render final Kubernetes manifests
export extern "skaffold render" [
  ...skaffold-pipeline-flags
  --build-artifacts(-a): path # File containing pre-built image results JSON
  --digest-source: string@[remote local tag none] # Set how image digests are resolved in rendered output
  --images*: string # Pre-built image tags to substitute into manifests
  --loud # Show full build logs and output during render
  --offline # Do not connect to Kubernetes API server while rendering manifests
  --output(-o): path # File to write rendered manifests to (stdout if omitted)
]

# Run a build, test, and deploy pipeline once
@example "Build and deploy once using prod profile" { skaffold run -p prod --tail }
@example "Run a pipeline file" "skaffold run -f <skaffold_yaml>"
export extern "skaffold run" [
  ...skaffold-pipeline-flags
  --build-concurrency: int # Number of concurrently running builds
  --cleanup[=]: bool # Delete deployments after run is interrupted
  --custom-tag(-t): string # Custom tag to apply to built images
  --force[=]: bool # Recreate Kubernetes resources if necessary
  --iterative-status-check[=]: bool # Run status checks iteratively per step
  --label(-l)*: [key: string "=" value: text] # Add custom labels to deployed objects
  --no-prune[=]: bool # Skip pruning images and containers built by Skaffold
  --no-prune-children[=]: bool # Skip pruning intermediary layers built by Skaffold
  --port-forward[=]: list<string@[user debug pods services off]> | bool # Port-forward exposed resources
  --Render-only # Render manifests only without deploying
  --skip-tests[=]: bool # Disable running tests after build
  --status-check[=]: bool # Wait for deployed workloads to stabilize
  --tail[=]: bool # Stream logs from deployed workloads
]

# List JSON schemas used to validate skaffold.yaml configuration
export extern "skaffold schema" []

# Print a given skaffold.yaml JSON schema version
export extern "skaffold schema get" [
  version: string # Schema version string (e.g. skaffold/v4beta11)
]

# List all available skaffold.yaml schema versions
export extern "skaffold schema list" [
  --output(-o): string@[json text] # Output format
]

# Open the Skaffold user survey in a web browser
export extern "skaffold survey" [
  --id: string # Survey ID to open
]

# Run tests against built artifact images
export extern "skaffold test" [
  ...skaffold-pipeline-flags
  --build-artifacts(-a): path # File containing build output from a previous 'skaffold build'
  --images*: string # Pre-built image references to test
]

# Run verification tests against a Skaffold deployment
export extern "skaffold verify" [
  ...skaffold-pipeline-flags
  --build-artifacts(-a): path # File containing build output from 'skaffold build'
  --docker-network: string # Name of an existing Docker network to run local container verifications in
  --port-forward[=]: list<string@[user debug pods services off]> | bool # Port-forward verification endpoints
  --status-check[=]: bool # Wait for verification jobs to complete
]

# Print the Skaffold version information
export extern "skaffold version" [
  --output(-o): string # Go template format string for version output
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
