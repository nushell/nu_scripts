# Completions for glab (official GitLab CLI)

const GLAB_HTTP_METHODS = {
  GET: "Fetch resource from GitLab API"
  POST: "Create resource or submit GraphQL query"
  PUT: "Replace resource"
  PATCH: "Partially update resource"
  DELETE: "Delete resource"
  HEAD: "Fetch response headers only"
}

const GLAB_API_OUTPUTS = {
  json: "Single pretty/formatted JSON value"
  ndjson: "Newline-delimited JSON stream"
}

const GLAB_BOOL = {
  "true": "Boolean true"
  "false": "Boolean false"
}

const GLAB_CONFIG_KEYS = {
  git_protocol: "Git protocol to use (ssh or https)"
  editor: "Preferred text editor binary"
  browser: "Web browser used to open URLs"
  glamour_style: "Markdown terminal style (dark, light, notty)"
  check_update: "Periodically check for glab updates (true/false)"
  display_hyperlinks: "Render OSC 8 terminal hyperlinks (true/false)"
  host: "Default GitLab instance hostname"
  token: "Personal access token for host"
  job_token: "CI job token for host"
  api_host: "Custom API hostname override"
  api_protocol: "API protocol (https or http)"
  container_registry_domains: "Container registry domains for host"
  telemetry: "Enable usage telemetry (true/false)"
}

const GLAB_STATUS_OUTPUT = {
  text: "Human-readable text"
  json: "JSON output"
}
const GLAB_GET_VALUE_FORMAT = {
  json: "JSON encoding"
  protojson: "Protobuf JSON encoding"
}
const GLAB_NOTE_TYPE = {
  all: "All notes"
  general: "General comments only"
  diff: "Diff comments only"
  system: "System notes only"
}
const GLAB_NOTE_STATE = {
  all: "All discussions"
  resolved: "Resolved discussions only"
  unresolved: "Unresolved discussions only"
}
const GLAB_PUBLISH_REVIEWER_STATE = {
  requested_changes: "Request changes"
  reviewed: "Mark as reviewed"
}
const GLAB_CREATE_ACCESS_LEVEL = {
  not_protected: "Runner picks jobs from any ref"
  ref_protected: "Runner picks jobs from protected refs only"
}
const GLAB_ADD_USAGE_TYPE = {
  auth: "Authentication key"
  signing: "Commit signing key"
  auth_and_signing: "Authentication and signing key"
}

type glab-api-raw-field = [key: string "=" val: text]
type glab-api-typed-field = [key: string "=" val: ["@-" | "@" file: path | "true" | "false" | "null" | text]]
type glab-api-header = [header: string ":" val: text]
type glab-pipeline-input = [key: string ":" val: ["int(" n: int ")" | "float(" f: float ")" | "bool(" b: string@$GLAB_BOOL ")" | "string(" s: text ")" | "array(" items: text ")" | text]]

def glab-config-dir [] {
  if (($env.GLAB_CONFIG_DIR? | default "") | is-not-empty) {
    $env.GLAB_CONFIG_DIR
  } else {
    ($env.XDG_CONFIG_HOME? | default (($env.HOME? | default "~") | path expand | path join ".config")) | path join "glab-cli"
  }
}

@refresh 30sec
def glab-aliases [] {
  let af = ((glab-config-dir) | path join "aliases.yml")
  if not ($af | path exists) {
    return []
  }
  try {
    open $af | transpose name expansion | where ($it.name | is-not-empty) and not ($it.expansion | str starts-with '!')
  } catch {
    []
  }
}

@refresh 30sec
def glab-hosts [] {
  let cf = ((glab-config-dir) | path join "config.yml")
  if not ($cf | path exists) {
    return [{host: "gitlab.com", description: "GitLab SaaS"}]
  }
  try {
    let data = (open $cf)
    let hosts = ($data.hosts? | default {} | columns | each {|h| {host: $h, description: "Configured GitLab host"} })
    if ($hosts | is-empty) { [{host: "gitlab.com", description: "GitLab SaaS"}] } else { $hosts }
  } catch {
    [{host: "gitlab.com", description: "GitLab SaaS"}]
  }
}

@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def glab-git-branches [] {
  try {
    ^git for-each-ref --format="%(refname:short)" refs/heads | lines | where ($it | is-not-empty)
  } catch {
    []
  }
}

@refresh 1min --watch [.git/refs/tags .git/packed-refs]
def glab-git-tags [] {
  try {
    ^git for-each-ref --format="%(refname:short)" refs/tags | lines | where ($it | is-not-empty)
  } catch {
    []
  }
}

# Interact with GitLab repositories, merge requests, pipelines, and APIs
@expand glab-aliases
@global [--repo --help]
@example "Check out a specific merge request locally" "glab co <mr_number>"
@example "Check out a merge request of a specific repo" "glab co <mr_number> -R <repo_owner>/<repository>"
@example "Check out a specific pull request locally" "glab co <pr_number>"
export extern glab [
  --repo(-R): string                                    # Select GitLab repository (OWNER/REPO or URL)
  --version(-v)                                         # Show glab version information
  --help(-h)                                            # Show help for this command
]

# Create, list, and delete aliases.
export extern "glab alias" [
]

# Delete an alias.
@example "Delete a command shortcut" "glab alias delete <alias_name>"
export extern "glab alias delete" [
  alias_name: string@glab-aliases.name                  # Alias name to delete
]

# List aliases.
export extern "glab alias list" [
]

# Set an alias for a longer command.
@example "Create a `glab` subcommand alias" "glab alias set <mrv> '<mr_view>'"
@example "Set a shell command as a `glab` subcommand" "glab alias set -s <alias_name> <command>"
export extern "glab alias set" [
  --shell(-s)                                          # Declare an alias to be passed through a shell inter...
]

# Manage glab settings.
export extern "glab config(conf)" [
  --global(-g)                                         # Use global config file.
]

# Prints the value of a given configuration key.
@example "Display the value of a specific configuration key" "glab config get <key>"
@example "Display the value of a configuration key for a specific host" "glab config get <key> --host <host>"
export extern "glab config get" [
  --host: string@glab-hosts.host                       # Get per-host setting.
  --global(-g)                                         # Read from global config file (~/.config/glab-cli/co...
  key: string@$GLAB_CONFIG_KEYS                         # Configuration key name
]

# Updates configuration with the value of a given key.
@example "Set a configuration key in the current repository's configuration" 'glab config set <key> "<value>"'
@example "Set a configuration key globally" 'glab config set <key> "<value>" -g'
@example "Set a configuration key for a specific host" 'glab config set <key> "<value>" --host <host>'
export extern "glab config set" [
  --host: string@glab-hosts.host                       # Set per-host setting.
  --global(-g)                                         # Write to global '~/.config/glab-cli/config.yml' fil...
  key: string@$GLAB_CONFIG_KEYS                         # Configuration key name
  value: string                                         # Configuration value
]

# Opens the glab configuration file.
@example "Open the local configuration file in the default text editor" "glab config edit -l"
export extern "glab config edit" [
  --local(-l)                                          # Open '.git/glab-cli/config.yml' file instead of the...
]

# Print the location of the global configuration file.
export extern "glab config path" [
  --dir                                                # Print the configuration directory instead of the co...
]

# Generate shell completion scripts.
export extern "glab completion" [
  --shell(-s): string                                  # Shell type: bash, zsh, fish, powershell.
  --no-desc                                            # Do not include shell completion description.
]

# Show version information for glab.
export extern "glab version(v)" [
]

# Show release notes for new versions of glab.
@at-most-one [--since --latest]
export extern "glab whatsnew" [
  --since: string                                      # Show release notes for every release newer than thi...
  --latest                                             # Show release notes for the latest published release...
  version?: string                                     # version
]

# Manage authentication for glab.
export extern "glab auth" [
]

# Authenticate with a GitLab instance.
@at-most-one [--token --stdin --job-token --web --device]
@at-most-one [--use-keyring --insecure-storage]
@example "Log in with a token" "glab auth login -t <token>"
@example "Log in to a specific GitLab instance" "glab auth login -h <gitlab_example_com>"
export extern "glab auth login" [
  --hostname: string@glab-hosts.host                   # The hostname of the GitLab instance to authenticate...
  --token(-t): string                                  # Your GitLab access token.
  --job-token(-j): string                              # CI job token.
  --stdin                                              # Read the token from standard input.
  --use-keyring                                        # Store the token in your operating system's keyring.
  --insecure-storage                                   # Store the token as plaintext in the configuration f...
  --web                                                # Skip the login type prompt and use web/OAuth login.
  --device                                             # Use the OAuth 2.0 device authorization flow. Useful...
  --api-host(-a): string                               # Hostname for the API endpoint, if different from --...
  --api-protocol(-p): string                           # API protocol. Options: https, http.
  --git-protocol(-g): string                           # Git protocol. Options: ssh, https, http.
  --ssh-hostname: string                               # SSH hostname for instances with a different SSH end...
  --container-registry-domains: string                 # Container registry and image dependency proxy domai...
  --setup-git-credential-helper                        # Configure glab as the Git credential helper for thi...
]

# View authentication status.
@at-most-one [--all --hostname]
@requires [--jq] [--output]
export extern "glab auth status" [
  --hostname: string@glab-hosts.host                   # Check the authentication status of a specific insta...
  --show-token(-t)                                     # Display the authentication token.
  --all(-a)                                            # Check the authentication status of all configured i...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Implements Git credential helper manager.
export extern "glab auth git-credential" [
]

# Generate a DPoP (demonstrating-proof-of-possession) proof J...
export extern "glab auth dpop-gen" [
  --private-key(-p): string                            # Location of the private SSH key on the local system.
  --pat: string                                        # Personal access token (PAT) to generate a DPoP proo...
  --hostname: string@glab-hosts.host                   # The hostname of the GitLab instance to authenticate...
]

# Log out from a GitLab instance.
export extern "glab auth logout" [
  --hostname: string@glab-hosts.host                   # The hostname of the GitLab instance.
]

# Register glab as a Docker credential helper.
export extern "glab auth configure-docker" [
]

# A Docker credential helper for GitLab container registries...
export extern "glab auth docker-helper" [
]

# Implements a generic credential helper.
export extern "glab auth credential-helper" [
]

# Make an authenticated HTTP or GraphQL request to the GitLab API
export extern "glab api" [
  --field(-F)*: glab-api-typed-field                    # Add typed/file parameter (key=val/@file)
  --raw-field(-f)*: glab-api-raw-field                  # Add raw string parameter (key=value)
  --header(-H)*: glab-api-header                        # Add custom HTTP header (key:value)
  --hostname: string@glab-hosts.host                    # GitLab hostname for request
  --input: ["-" | path]                                 # File for HTTP request body ('-' stdin)
  --include(-i)                                         # Include HTTP response status and headers
  --jq(-q): string                                      # Filter JSON response with jq expression
  --method(-X): string@$GLAB_HTTP_METHODS               # HTTP method (default GET or POST)
  --output: string@$GLAB_API_OUTPUTS                    # Format output as json or ndjson
  --paginate                                            # Fetch all pages of results automatically
  --silent                                              # Do not print the response body
  endpoint: ["graphql" | string]                        # API endpoint path or graphql
]

# Authenticate with GitLab Artifact Central. (EXPERIMENTAL)
export extern "glab artifact-central(ac)" [
]

# Check your access to GitLab Artifact Central. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab artifact-central status" [
  --hostname: string@glab-hosts.host                   # GitLab hostname to check. Defaults to the configure...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Get a short-lived access token for GitLab Artifact Central....
@requires [--jq] [--output]
export extern "glab artifact-central get-token" [
  --hostname: string@glab-hosts.host                   # GitLab hostname to request the token from. Defaults...
  --duration: duration                                 # How long the token should remain valid. Must be bet...
  --require-build-attribution                          # Fail instead of using a token without build attribu...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Authenticate the go command against GitLab Artifact Central...
export extern "glab artifact-central go-auth" [
  --registry: string                                   # Go repository URL. Must use https.
  --hostname: string@glab-hosts.host                   # GitLab hostname to request the token from. Defaults...
  url?: string                                         # url
  url_2?: string                                       # url
]

# Run workflows on GitLab AutoFlow. (EXPERIMENTAL)
export extern "glab autoflow" [
]

# Manage AutoFlow workflows. (EXPERIMENTAL)
export extern "glab autoflow workflow" [
]

# Start an AutoFlow workflow. (EXPERIMENTAL)
@at-most-one [--script --script-file]
@requires [--jq] [--output]
export extern "glab autoflow workflow start" [
  --script: string                                     # Workflow definition as Starlark source.
  --script-file: path                                  # Path to a file with the workflow definition. Use -...
  --idempotency-key: string                            # Key that deduplicates submissions within the namesp...
  --kwarg*: string                                     # Keyword argument of the workflow's main function, a...
  --channel*: string                                   # Name of a channel to create and pass to the workflo...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Get the state and result of an AutoFlow workflow. (EXPERIME...
@requires [--jq] [--output]
export extern "glab autoflow workflow get" [
  --value-format: string@$GLAB_GET_VALUE_FORMAT        # Format of the result value: json, protojson.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  workflow_key: string                                 # workflow-key
]

# Cancel an AutoFlow workflow. (EXPERIMENTAL)
export extern "glab autoflow workflow cancel" [
  workflow_key: string                                 # workflow-key
]

# Send a value to a channel of an AutoFlow workflow. (EXPERIM...
export extern "glab autoflow workflow send" [
  --value: string                                      # Value to send, as JSON.
  --idempotency-key: string                            # Key that deduplicates deliveries to the workflow. D...
]

# Generate changelogs from your project's commit history.
export extern "glab changelog" [
]

# Generate a changelog for the current project.
export extern "glab changelog generate" [
  --version(-v): string                                # Version to generate the changelog for. Must follow...
  --config-file: path                                  # Path to the changelog configuration file in the pro...
  --date: string                                       # Date and time of the release, in ISO 8601 format (2...
  --from: string                                       # Start of the range of commits to use when generatin...
  --to: string                                         # End of the range of commits to use when generating...
  --trailer: string                                    # The Git trailer to use to include commits. Defaults...
]

# Manage GitLab Agents for Kubernetes and their clusters.
export extern "glab cluster" [
]

# Manage GitLab Agents for Kubernetes.
export extern "glab cluster agent" [
]

# Manage GitLab Agents for Kubernetes tokens.
export extern "glab cluster agent token" [
]

# List tokens for a GitLab Agent for Kubernetes.
@requires [--jq] [--output]
export extern "glab cluster agent token list" [
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  agent_id: string                                     # agent-id
]

# Revoke an agent token.
export extern "glab cluster agent token revoke" [
  agent_id: string                                     # agent-id
  token_id: string                                     # token-id
]

# Manage cached GitLab Agent tokens.
export extern "glab cluster agent token-cache" [
]

# List cached GitLab Agent tokens.
export extern "glab cluster agent token-cache list" [
  --filesystem                                         # Include tokens from filesystem cache.
  --keyring                                            # Include tokens from keyring cache.
  --agent*: list<string>                               # Filter by specific agent IDs.
]

# Clear cached GitLab Agent tokens.
export extern "glab cluster agent token-cache clear" [
  --filesystem                                         # Clear tokens from filesystem cache.
  --keyring                                            # Clear tokens from keyring cache.
  --revoke                                             # Revoke tokens on GitLab server before clearing cache.
  --agent*: list<string>                               # Clear tokens for specific agent IDs only.
]

# List GitLab Agents for Kubernetes in a project.
@requires [--jq] [--output]
export extern "glab cluster agent list(ls)" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Create a personal access token for a GitLab Agent for Kuber...
export extern "glab cluster agent get-token" [
  --agent(-a): int                                     # The numerical Agent ID to connect to.
  --jq: string                                         # Filter JSON output with a jq expression
]

# Update your kubeconfig for use with a GitLab Agent for Kube...
export extern "glab cluster agent update-kubeconfig" [
]

# Find agents using deprecated GitOps manifest settings. (EXP...
export extern "glab cluster agent check-manifest-usage(check_manifest_usage)" [
  --group(-g): string                                  # Group ID to check.
  --page(-p): int                                      # Page number for projects.
  --per-page(-P): int                                  # Number of projects to list per page.
  --agent-page(-a): int                                # Page number for agents.
  --agent-per-page(-A): int                            # Number of agents to list per page.
  --recursive(-r)                                      # Recursively check subgroups.
]

# Bootstrap a GitLab Agent for Kubernetes in a project.
@at-most-one [--use-api-commit-author --commit-author-name]
@at-most-one [--use-api-commit-author --commit-author-email]
export extern "glab cluster agent bootstrap(bs)" [
  --manifest-path(-p): string                          # Location of directory in Git repository for storing...
  --manifest-branch(-b): string                        # Branch to commit the Flux Manifests to. Defaults to...
  --no-reconcile                                       # Do not trigger Flux reconciliation for GitLab Agent...
  --helm-repository-address: string                    # Address of the HelmRepository.
  --helm-repository-name: string                       # Name of the Flux HelmRepository manifest.
  --helm-repository-namespace: string                  # Namespace of the Flux HelmRepository manifest.
  --helm-repository-filepath: path                     # File path within the GitLab Agent project to commit...
  --helm-release-name: string                          # Name of the Flux HelmRelease manifest.
  --helm-release-namespace: string                     # Namespace of the Flux HelmRelease manifest.
  --helm-release-filepath: path                        # File path within the GitLab Agent project to commit...
  --helm-release-target-namespace: string              # Namespace of the GitLab Agent deployment.
  --helm-release-values*: list<string>                 # Local path to values.yaml files. Multiple files can...
  --helm-release-values-from*: list<string>            # Kubernetes object reference that contains the value...
  --gitlab-agent-token-secret-name: string             # Name of the Secret where the token for the GitLab A...
  --flux-source-type: string                           # Source type of the flux-system, like Git, OCI, or H...
  --flux-source-namespace: string                      # Flux source namespace.
  --flux-source-name: string                           # Flux source name.
  --create-environment                                 # Create an environment for the GitLab Agent.
  --environment-name: string                           # Name of the environment for the GitLab Agent.
  --environment-namespace: string                      # Kubernetes namespace of the environment for the Git...
  --environment-flux-resource-path: string             # Flux resource path of the environment for the GitLa...
  --create-flux-environment                            # Create an environment for FluxCD. Affects only the...
  --flux-environment-name: string                      # Name of the environment for FluxCD.
  --flux-environment-namespace: string                 # Kubernetes namespace of the environment for FluxCD.
  --flux-environment-flux-resource-path: string        # Flux resource path of the environment for FluxCD.
  --use-api-commit-author                              # When creating Git commits use the user from the aut...
  --commit-author-name: string                         # The Git commit author name to use. Conflicts with '...
  --commit-author-email: string                        # The Git commit author email to use. Conflicts with...
  agent_name: string                                   # agent-name
]

# Query the Kubernetes object graph using the GitLab Agent fo...
@at-most-one [--stdin --namespace]
@at-most-one [--stdin --ns-label-selector]
@at-most-one [--stdin --ns-field-selector]
@at-most-one [--stdin --ns-expression]
@at-most-one [--stdin --root-expression]
@at-most-one [--stdin --resource]
@at-most-one [--stdin --core]
@at-most-one [--stdin --batch]
@at-most-one [--stdin --apps]
@at-most-one [--stdin --rbac]
@at-most-one [--stdin --cluster-rbac]
@at-most-one [--stdin --crd]
export extern "glab cluster graph" [
  --agent(-a): int                                     # The numeric agent ID to connect to.
  --listen-net: string                                 # Network on which to listen for connections.
  --listen-addr: string                                # Address to listen on.
  --log-watch-request                                  # Log watch request to stdout. Helpful for debugging.
  --namespace(-n)*: string                             # Namespaces to watch. If not specified, all namespac...
  --ns-label-selector: string                          # Label selector to select namespaces.
  --ns-field-selector: string                          # Field selector to select namespaces.
  --ns-expression: string                              # CEL expression to select namespaces. Evaluated befo...
  --root-expression*: string                           # CEL expression to select root objects. Requires Git...
  --ignore-arc-direction                               # Ignore arc direction when evaluating root connectiv...
  --resource(-r)*: string                              # Resources to watch. You can see the list of resourc...
  --core                                               # Watch pods, secrets, configmaps, and serviceaccount...
  --batch                                              # Watch jobs and cronjobs in the batch/v1 group.
  --apps                                               # Watch deployments, replicasets, daemonsets, and sta...
  --rbac                                               # Watch roles and rolebindings in the rbac.authorizat...
  --cluster-rbac                                       # Watch clusterroles and clusterrolebindings in the r...
  --crd                                                # Watch customresourcedefinitions in the apiextension...
  --stdin                                              # Read watch request from standard input.
]

# Work with GitLab container registries.
export extern "glab container-registry(cr)" [
]

# Manage container registry tags.
export extern "glab container-registry tag(tags)" [
]

# List container registry repository tags.
@requires [--jq] [--output]
export extern "glab container-registry tag list(ls)" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --details                                            # Fetch digest, size, and creation time for each tag....
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  repository_id: string                                # repository-id
]

# View a container registry tag.
@requires [--jq] [--output]
export extern "glab container-registry tag view(show)" [
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  repository_id: string                                # repository-id
  tag_name: string@glab-git-tags                       # tag-name
]

# Delete container registry tags.
export extern "glab container-registry tag delete(del)" [
  --name-regex-delete: string                          # Regular expression for tag names to delete. Bulk de...
  --name-regex-keep: string                            # Regular expression for tag names to keep. Bulk dele...
  --keep-n: int                                        # Keep the latest N matching tags. Bulk deletion only...
  --older-than: string                                 # Delete tags older than the given duration, such as...
  --yes(-y)                                            # Skip the confirmation prompt.
  repository_id: string                                # repository-id
  tag_name?: string@glab-git-tags                      # tag-name
]

# Manage deploy keys.
export extern "glab deploy-key" [
]

# Add a deploy key to a GitLab project.
export extern "glab deploy-key add" [
  --title(-t): string                                  # New deploy key's title.
  --can-push(-c)                                       # If true, deploy keys can be used for pushing code t...
  --expires-at(-e): string                             # The expiration date of the deploy key, using the IS...
  key_file?: path                                      # key-file
]

# Returns a single deploy key specified by the ID.
@requires [--jq] [--output]
export extern "glab deploy-key get" [
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  key_id: string                                       # key-id
]

# Get a list of deploy keys for the current project.
@requires [--jq] [--output]
export extern "glab deploy-key list" [
  --show-id                                            # Shows IDs of deploy keys.
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Deletes a single deploy key specified by the ID.
export extern "glab deploy-key delete" [
  key_id: string                                       # key-id
]

# Manage deploy tokens.
export extern "glab deploy-token" [
]

# Create a deploy token.
@requires [--jq] [--output]
export extern "glab deploy-token create" [
  --group(-g): string                                  # Create a deploy token for a 'group' instead of a pr...
  --scope(-S)*: list<string>                           # Scope to grant the token. Multiple scopes can be co...
  --username: string                                   # Username for the token. Defaults to 'gitlab+deploy-...
  --expires-at(-E): string                             # Set expires-at
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  name: string                                         # name
]

# Delete a deploy token.
export extern "glab deploy-token delete(del)" [
  --group(-g): string                                  # Delete a deploy token of a 'group' instead of a pro...
  --yes(-y)                                            # Skip the confirmation prompt.
  token_id: string                                     # token-id
]

# Get a deploy token.
@requires [--jq] [--output]
export extern "glab deploy-token get" [
  --group(-g): string                                  # Get a deploy token of a 'group' instead of a projec...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  token_id: string                                     # token-id
]

# List deploy tokens.
@at-most-one [--group --instance]
@requires [--jq] [--output]
export extern "glab deploy-token list(ls)" [
  --group(-g): string                                  # List the deploy tokens of a 'group' instead of a pr...
  --active(-a)                                         # List only the tokens that are neither revoked nor e...
  --instance(-i)                                       # List every deploy token on the instance instead of...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Configure and monitor GitLab Dependency Firewall for local...
export extern "glab dependency-firewall(df)" [
]

# Check a package against the GitLab Dependency Firewall. (BETA)
export extern "glab dependency-firewall package" [
  purl: string                                         # purl
]

# Run one Dependency Firewall proxy for a whole CI/CD job. (E...
export extern "glab dependency-firewall job-proxy(session)" [
]

# Start the job-level proxy and print shell exports to route...
export extern "glab dependency-firewall job-proxy start" [
]

# Stop the job-level proxy started by 'job-proxy start'.
export extern "glab dependency-firewall job-proxy stop" [
]

# Run the job-level proxy in the foreground (internal).
export extern "glab dependency-firewall job-proxy serve" [
  --state-dir: string                                  # Directory for the proxy's runtime state.
]

# Summarize Dependency Firewall activity from the CI log. (BETA)
export extern "glab dependency-firewall ci-summary" [
]

# Work with GitLab Duo.
export extern "glab duo" [
]

# Generate Git commands from natural language.
export extern "glab duo ask" [
  --git                                                # Ask a question about Git.
  prompt: string                                       # prompt
]

# Manage AI governance. (EXPERIMENTAL)
export extern "glab govern" [
]

# Manage GPG keys registered with your GitLab account.
export extern "glab gpg-key" [
]

# Add a GPG key to your GitLab account.
export extern "glab gpg-key add" [
  key_file?: path                                      # key-file
]

# Returns a single GPG key specified by the ID.
@requires [--jq] [--output]
export extern "glab gpg-key get" [
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  key_id: string                                       # key-id
]

# Get a list of GPG keys for the currently authenticated user.
@requires [--jq] [--output]
export extern "glab gpg-key list" [
  --show-id                                            # Shows IDs of GPG keys.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Deletes a single GPG key specified by the ID.
export extern "glab gpg-key delete" [
  key_id: string                                       # key-id
]

# Work with GitLab incidents.
export extern "glab incident" [
]

# Work with GitLab issues.
@example "Display a specific issue" "glab issue view <issue_number>"
@example "Display a specific issue in the default web browser" "glab issue view <issue_number> -w"
@example "List the last 10 issues with the `bug` label" 'glab issue list -P 10 -l "bug"'
@example "List closed issues made by a specific user" "glab issue list -c --author <username>"
@example "Reopen a specific issue" "glab issue reopen <issue_number>"
@example "View and filter the open issues of the current repository" "glab issue list"
@example "View an issue in the default browser" "glab issue view -w <issue_number>"
export extern "glab issue" [
]

# Work with GitLab issue boards in the given project.
export extern "glab issue board" [
]

# Create a project issue board.
export extern "glab issue board create(new)" [
  --name(-n): string                                   # The name of the new board.
]

# View project issue board.
export extern "glab issue board view" [
]

# Create an issue.
@at-most-one [--template --description]
@example "Create a new issue in the default web browser" "glab issue create --web"
export extern "glab issue create(new)" [
  --title(-t): string                                  # Issue title.
  --description(-d): string                            # Issue description. Set to '-' to open an editor.
  --label(-l)*: list<string>                           # Add label by name. Multiple labels can be comma-sep...
  --assignee(-a)*: list<string>                        # Assign issue to people by their 'usernames'. Multip...
  --milestone(-m): string                              # The global ID or title of a milestone to assign.
  --confidential(-c)                                   # Set an issue to be confidential.
  --linked-mr: int                                     # The IID of a merge request in which to resolve all...
  --weight(-w): int                                    # Issue weight. Valid values are greater than or equa...
  --no-editor                                          # Don't open editor to enter a description. If set to...
  --yes(-y)                                            # Don't prompt for confirmation to submit the issue.
  --web                                                # Continue issue creation with web interface.
  --linked-issues*: list<string>                       # The IIDs of issues that this issue links to. Multip...
  --link-type: string                                  # Type for the issue link.
  --time-estimate(-e): string                          # Set time estimate for the issue.
  --time-spent(-s): string                             # Set time spent for the issue.
  --recover                                            # Save the options to a file if the issue fails to be...
  --epic: int                                          # ID of the epic to add the issue to.
  --due-date: string                                   # A date in 'YYYY-MM-DD' format.
  --template: string                                   # Template to pre-populate the description. A name is...
]

# Delete an issue.
export extern "glab issue delete(del)" [
  id: string                                           # id
]

# Update issue.
@at-most-one [--estimate --remove-estimate]
@at-most-one [--spend --remove-time-spent]
export extern "glab issue update" [
  --title(-t): string                                  # Title of issue.
  --lock-discussion                                    # Lock discussion on issue.
  --unlock-discussion                                  # Unlock discussion on issue.
  --description(-d): string                            # Issue description. Set to '-' to open an editor.
  --label(-l)*: list<string>                           # Add labels.
  --unlabel(-u)*: list<string>                         # Remove labels.
  --public(-p)                                         # Make issue public.
  --confidential(-c)                                   # Make issue confidential.
  --milestone(-m): string                              # Title of the milestone to assign Set to '' or 0 to...
  --unassign                                           # Unassign all users.
  --weight(-w): int                                    # Set weight of the issue.
  --due-date: string                                   # A date in 'YYYY-MM-DD' format.
  --estimate: string                                   # Set the time estimate for the issue, for example '2...
  --remove-estimate                                    # Remove the time estimate from the issue.
  --spend: string                                      # Add time spent on the issue, for example '1h30m'.
  --remove-time-spent                                  # Remove all time spent from the issue.
  id: string                                           # id
]

# Retrieve iteration information.
export extern "glab iteration" [
]

# List project iterations.
@requires [--jq] [--output]
export extern "glab iteration list(ls)" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --group(-g): string                                  # List iterations for a group.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Work with GitLab CI/CD jobs.
export extern "glab job" [
]

# Download all artifacts from the most recent pipeline.
export extern "glab job artifact(push)" [
  --path(-p): string                                   # Path to download the artifact files.
  --list-paths(-l)                                     # Print the paths of downloaded artifacts.
  refname: string                                      # refName
  jobname: string                                      # jobName
]

# Manage project and group labels.
export extern "glab label" [
]

# List labels in a project or group.
@requires [--jq] [--output]
@example "List labels for the current repository" "glab label ls"
@example "List labels for a specific repository" "glab label list -R <owner>/<repository>"
@example "List labels for a specific group" "glab label list -g <group_name>"
export extern "glab label list(ls)" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --group(-g): string                                  # List labels for a group.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Create a label in a project.
@example "Create a new label with a name and color (name or hex code, defaults to `#428BCA`)" 'glab label create -n <name> -c "<color>"'
@example "Create a new label with a description" 'glab label create -n <name> -d "<description>"'
export extern "glab label create(new)" [
  --name(-n): string                                   # Name of the label.
  --color(-c): string                                  # Color of the label, in plain or HEX code.
  --description(-d): string                            # Label description.
  --priority(-p): int                                  # Label priority.
]

# Delete a label from a project.
@example "Delete a label from the current repository" "glab label delete <name>"
export extern "glab label delete" [
  name: string                                         # name
]

# Edit a label in a project.
@example "Update a label's name and description by its numeric ID" 'glab label edit -l <label_id> -n <new_name> -d "<description>"'
export extern "glab label edit" [
  --label-id(-l): int                                  # The label ID we are updating.
  --new-name(-n): string                               # The new name of the label.
  --color(-c): string                                  # The color of the label given in 6-digit hex notatio...
  --description(-d): string                            # Label description.
  --priority(-p): int                                  # Label priority.
]

# Get information about a single label by ID.
@requires [--jq] [--output]
export extern "glab label get" [
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  label_id: string                                     # label-id
]

# Manage group or project milestones.
export extern "glab milestone" [
]

# Create a milestone in a project or group.
export extern "glab milestone create" [
  --project: string                                    # The ID or URL-encoded path of the project.
  --group: string                                      # The ID or URL-encoded path of the group.
  --title: string                                      # Title of the milestone.
  --description: string                                # Description of the milestone.
  --due-date: string                                   # Due date for the milestone. Expected in ISO 8601 fo...
  --start-date: string                                 # Start date for the milestone. Expected in ISO 8601...
]

# Delete a milestone from a project or group.
export extern "glab milestone delete" [
  --project: string                                    # The ID or URL-encoded path of the project.
  --group: string                                      # The ID or URL-encoded path of the group.
  id: string                                           # id
]

# Edit a milestone in a project or group.
export extern "glab milestone edit" [
  --project: string                                    # The ID or URL-encoded path of the project.
  --group: string                                      # The ID or URL-encoded path of the group.
  --title: string                                      # Title of the milestone.
  --description: string                                # Description of the milestone.
  --due-date: string                                   # Due date for the milestone. Expected in ISO 8601 fo...
  --start-date: string                                 # Start date for the milestone. Expected in ISO 8601...
  --state: string                                      # State of the milestone. Can be 'activate' or 'close'.
  id: string                                           # id
]

# Get a milestone by ID in a project or group.
@requires [--jq] [--output]
export extern "glab milestone get" [
  --project: string                                    # The ID or URL-encoded path of the project.
  --group: string                                      # The ID or URL-encoded path of the group.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  id?: string                                          # id
]

# List milestones in a project or group.
@at-most-one [--project --include-descendants]
@requires [--jq] [--output]
export extern "glab milestone list" [
  --project: string                                    # The ID or URL-encoded path of the project.
  --group: string                                      # The ID or URL-encoded path of the group.
  --title: string                                      # Return only the milestones having the given title.
  --search: string                                     # Return only milestones with a title or description...
  --state: string                                      # Return only 'active' or 'closed' milestones.
  --include-ancestors                                  # Include milestones from all parent groups.
  --include-descendants                                # Include milestones from all subgroups and descendan...
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --show-id                                            # Show IDs in table output.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Manage AI governance and run the GitLab Endpoint Agent Plat...
export extern "glab minder" [
  --yes(-y)                                            # Skip confirmation prompts.
  --install                                            # Install the agent client binary without running it.
  --update                                             # Check for and install updates to the binary. Same a...
]

# Update the GitLab Endpoint Agent Platform binary to the lat...
export extern "glab minder update" [
  --yes(-y)                                            # Skip the download prompt when the binary is not ins...
]

# Create, view, and manage merge requests.
@example "Edit a merge request interactively" "glab mr update"
@example "Edit the target branch of a merge request" "glab mr update --target-branch <branch_name>"
export extern "glab mr" [
]

# Approve merge requests.
export extern "glab mr approve" [
  --sha(-s): string                                    # SHA, which must match the SHA of the HEAD commit of...
  id?: string                                          # id
]

# List eligible approvers for merge requests in any state.
@requires [--jq] [--output]
export extern "glab mr approvers" [
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  id?: string                                          # id
]

# Check out an open merge request.
export extern "glab mr checkout" [
  --branch(-b): string@glab-git-branches               # Check out merge request with name <branch>.
  --track(-t)                                          # Set checked out branch to track the remote branch.
  --set-upstream-to(-u): string                        # Set tracking of checked-out branch to [REMOTE/]BRANCH.
  --force(-f)                                          # Reset local branch to remote when they have diverge...
  --worktree: string                                   # Check out the merge request into a Git worktree at...
  id?: string                                          # id
]

# Close a merge request.
export extern "glab mr close" [
  id?: string                                          # id
]

# Create a new merge request.
@at-most-one [--template --description]
@at-most-one [--template --fill]
@at-most-one [--template --related-issue]
@example "Create a merge request, determining the title and description from the commit messages of the current branch" "glab mr create -f"
@example "Create a draft merge request" "glab mr create --draft"
@example "Create a merge request specifying the target branch, title, and description" 'glab mr create -b <target_branch> -t "<title>" -d "<description>"'
@example "Start opening a merge request in the default web browser" "glab mr create -w"
export extern "glab mr create(new)" [
  --fill(-f)                                           # Do not prompt for title or description, and just us...
  --fill-commit-body                                   # Fill description with each commit body when multipl...
  --draft                                              # Mark merge request as a draft.
  --wip                                                # Alias for --draft.
  --push                                               # Push committed changes before creating the merge re...
  --title(-t): string                                  # Supply a title for the merge request.
  --description(-d): string                            # Supply a description for the merge request. Set to...
  --label(-l)*: list<string>                           # Add label by name. Multiple labels can be comma-sep...
  --assignee(-a)*: list<string>                        # Assign merge request to people by their 'usernames'...
  --reviewer*: list<string>                            # Request review from users by their 'usernames'. Mul...
  --source-branch(-s): string@glab-git-branches        # Create a merge request from this branch. Defaults t...
  --target-branch(-b): string@glab-git-branches        # The target or base branch into which you want your...
  --create-source-branch                               # Create a source branch if it does not exist.
  --milestone(-m): string                              # The global ID or title of a milestone to assign.
  --allow-collaboration                                # Allow commits from other members. Set to true/false...
  --remove-source-branch                               # Remove source branch on merge. Set to true/false to...
  --squash-before-merge                                # Squash commits into a single commit when merging. S...
  --auto-merge                                         # Set the merge request to merge when all merge check...
  --merge-after: string                                # Prevent the merge request from being merged before...
  --no-editor                                          # Don't open editor to enter a description. If true,...
  --head(-H): string@glab-git-branches                 # Select another head repository using the 'OWNER/REP...
  --yes(-y)                                            # Skip submission confirmation prompt. Use --fill to...
  --web(-w)                                            # Continue merge request creation in a browser.
  --copy-issue-labels                                  # Copy labels from issue to the merge request. Used w...
  --related-issue(-i): string                          # Create a merge request for an issue. Uses the issue...
  --recover                                            # Save the options to a file if the merge request cre...
  --signoff                                            # Append a DCO signoff to the merge request description.
  --target-project: string                             # Add target project by id, OWNER/REPO, or GROUP/NAME...
  --template: string                                   # Template to pre-populate the description. A name is...
]

# Delete a merge request.
export extern "glab mr delete(del)" [
  id?: string                                          # id
]

# View changes in a merge request.
export extern "glab mr diff" [
  --color: string                                      # Use color in diff output: always, never, auto.
  --raw                                                # Use raw diff format that can be piped to commands.
  id?: string                                          # id
]

# Create a new merge request for an issue.
export extern "glab mr for(new-for create-for for-issue)" [
  --draft                                              # Mark merge request as a draft.
  --wip                                                # Mark merge request as a work in progress. Overrides...
  --label(-l): string                                  # Add label by name. Multiple labels should be comma-...
  --assignee(-a): string                               # Assign merge request to people by their IDs. Multip...
  --allow-collaboration                                # Allow commits from other members.
  --remove-source-branch                               # Remove source branch on merge.
  --milestone(-m): int                                 # Add milestone by <id> for this merge request.
  --target-branch(-b): string@glab-git-branches        # The target or base branch into which you want your...
  --with-labels                                        # Copy labels from issue to the merge request.
]

# Get issues that close when a merge request is merged.
export extern "glab mr issues(issue)" [
  id?: string                                          # id
]

# List merge requests.
@at-most-one [--draft --not-draft]
@at-most-one [--label --not-label]
@at-most-one [--closed --merged]
@requires [--jq] [--output]
export extern "glab mr list(ls)" [
  --label(-l)*: list<string>                           # Filter merge request by label <name>. Multiple labe...
  --not-label*: list<string>                           # Filter merge requests by not having label <name>. M...
  --author: string                                     # Filter merge request by author <username>.
  --milestone(-m): string                              # Filter merge request by milestone <title>.
  --source-branch(-s): string@glab-git-branches        # Filter by source branch <name>.
  --target-branch(-t): string@glab-git-branches        # Filter by target branch <name>.
  --search: string                                     # Filter by <string> in title and description.
  --all(-A)                                            # Get all merge requests.
  --closed(-c)                                         # Get only closed merge requests.
  --merged(-M)                                         # Get only merged merge requests.
  --draft(-d)                                          # Filter by draft merge requests.
  --not-draft                                          # Filter by non-draft merge requests.
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --assignee(-a)*: list<string>                        # Get only merge requests assigned to users. Multiple...
  --reviewer(-r)*: list<string>                        # Get only merge requests with users as reviewer. Mul...
  --sort(-S): string                                   # Sort direction for --order field: asc or desc.
  --order(-o): string                                  # Order merge requests by <field>. Order options: cre...
  --created-before: string                             # Filter merge requests created before a certain date.
  --created-after: string                              # Filter merge requests created after a certain date.
  --deployed-before: string                            # Filter merge requests deployed before a certain date.
  --deployed-after: string                             # Filter merge requests deployed after a certain date.
  --environment: string                                # Filter merge requests deployed to the given environ...
  --opened(-O)                                         # Get only open merge requests.
  --mine                                               # Get only merge requests assigned to me.
  --group(-g): string                                  # Select a group/subgroup. This option is ignored if...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Merge or accept a merge request.
@at-most-one [--squash --rebase]
@at-most-one [--sha --rebase]
@example "Merge the specified merge request, interactively" "glab mr merge <mr_number>"
@example "Merge the merge request, removing the branch on both the local and the remote" "glab mr merge -d"
@example "Squash the current merge request into one commit with the message body and merge" 'glab mr merge -s -m "<commit_message_body>"'
@example "Display help" "glab mr merge --help"
export extern "glab mr merge(accept)" [
  --sha: string                                        # Merge only if the HEAD of the source branch matches...
  --remove-source-branch(-d)                           # Remove source branch on merge.
  --auto-merge                                         # Set auto-merge.
  --message(-m): string                                # Custom merge commit message.
  --squash-message: string                             # Custom squash commit message.
  --squash(-s)                                         # Squash commits on merge.
  --rebase(-r)                                         # Rebase the commits onto the base branch.
  --yes(-y)                                            # Skip submission confirmation prompt.
  --skip-ci                                            # Add [ci skip] to the commit that lands on the targe...
  --when-pipeline-succeeds                             # Merge only when pipeline succeeds
  id?: string                                          # id
]

# Manage comments and discussions on a merge request.
@at-most-one [--message --resolve]
@at-most-one [--message --unresolve]
@at-most-one [--resolve --unresolve]
@at-most-one [--reply --unique]
@at-most-one [--reply --file]
@at-most-one [--unique --file]
@at-most-one [--line --old-line]
@at-most-one [--internal --file]
@requires [--jq] [--output]
export extern "glab mr note(comment)" [
  --message(-m): string                                # Comment or note message.
  --unique                                             # Do not create a comment if a comment with the same...
  --resolve: int                                       # Resolve the discussion containing the specified not...
  --unresolve: int                                     # Unresolve the discussion containing the specified n...
  --reply: string                                      # Reply to an existing discussion. Accepts a full dis...
  --file: path                                         # File path for a diff comment, like <path/to/file>....
  --line: string                                       # Line in the new version. A single line number, like...
  --old-line: int                                      # Line in the old version, for commenting on a remove...
  --resolvable                                         # Create the note as a resolvable discussion thread....
  --internal                                           # Create the note as an internal note, visible only t...
  --yes(-y)                                            # Skip confirmation prompt.
  --type(-t): string@$GLAB_NOTE_TYPE                   # Note type: all, general, diff, system.
  --state: string@$GLAB_NOTE_STATE                     # Resolution state: all, resolved, unresolved.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  id?: string                                          # id
]

# Create a comment or discussion on a merge request. (EXPERIM...
@at-most-one [--reply --unique]
@at-most-one [--reply --file]
@at-most-one [--unique --file]
@at-most-one [--line --old-line]
@at-most-one [--internal --file]
export extern "glab mr note create" [
  --message(-m): string                                # Comment or note message.
  --unique                                             # Don't create a note if a note with the same body al...
  --reply: string                                      # Reply to an existing discussion. Accepts a full dis...
  --file: path                                         # File path for a diff comment, like <path/to/file>....
  --line: string                                       # Line in the new version. A single line number, like...
  --old-line: int                                      # Line in the old version, for commenting on a remove...
  --resolvable                                         # Create the note as a resolvable discussion thread....
  --internal                                           # Create the note as an internal note, visible only t...
  id?: string                                          # id
]

# Manage your pending review comments on a merge request. (EX...
export extern "glab mr note draft" [
]

# Add a pending review comment to a merge request. (EXPERIMEN...
@at-most-one [--reply --file]
@at-most-one [--line --old-line]
export extern "glab mr note draft create" [
  --message(-m): string                                # Comment message. If omitted, opens an editor or rea...
  --reply: string                                      # Reply to an existing discussion. Accepts a full dis...
  --file: path                                         # File path for a diff comment, like <path/to/file>....
  --line: string                                       # Line in the new version. A single line number, like...
  --old-line: int                                      # Line in the old version, for commenting on a remove...
  id?: string                                          # id
]

# List your pending review comments on a merge request. (EXPE...
@requires [--jq] [--output]
export extern "glab mr note draft list" [
  --file: path                                         # Show only pending diff comments on this file path.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  id?: string                                          # id
]

# Update the body of one of your pending review comments. (EX...
export extern "glab mr note draft update" [
  --message(-m): string                                # New comment body. If omitted, opens an editor with...
  id?: string                                          # id
  draft_note_id?: string                               # draft-note-id
]

# Delete one of your pending review comments from a merge req...
export extern "glab mr note draft delete" [
  --yes(-y)                                            # Skip confirmation prompt.
  id?: string                                          # id
  draft_note_id?: string                               # draft-note-id
]

# Publish all your pending review comments on a merge request...
export extern "glab mr note draft publish" [
  --message(-m): string                                # Summary note to add to the merge request when publi...
  --internal                                           # Mark the summary note as internal. Requires --message.
  --reviewer-state: string@$GLAB_PUBLISH_REVIEWER_STATE # Set the review state after publishing: requested_ch...
  --yes(-y)                                            # Skip confirmation prompt.
  id?: string                                          # id
]

# List merge request discussions. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab mr note list" [
  --type(-t): string@$GLAB_NOTE_TYPE                   # Note type: all, general, diff, system.
  --state: string@$GLAB_NOTE_STATE                     # Resolution state: all, resolved, unresolved.
  --file: path                                         # Show only diff notes on this file path.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  id?: string                                          # id
]

# Update the body of a note on a merge request. (EXPERIMENTAL)
export extern "glab mr note update" [
  --message(-m): string                                # New note body. If omitted, opens an editor with the...
  id?: string                                          # id
  note_id?: string                                     # note-id
]

# Delete a note from a merge request. (EXPERIMENTAL)
export extern "glab mr note delete" [
  --yes(-y)                                            # Skip confirmation prompt.
  id?: string                                          # id
  note_id?: string                                     # note-id
]

# Rebase the source branch of a merge request against its tar...
export extern "glab mr rebase" [
  --skip-ci                                            # Rebase merge request while skipping CI/CD pipeline.
  id?: string                                          # id
]

# Reopen a merge request.
export extern "glab mr reopen(open)" [
  ...ids: string                                     # Target arguments
]

# Revoke approval on a merge request.
export extern "glab mr revoke(unapprove)" [
  id?: string                                          # id
]

# Subscribe to a merge request.
export extern "glab mr subscribe(sub)" [
  id?: string                                          # id
]

# Unsubscribe from a merge request.
export extern "glab mr unsubscribe(unsub)" [
  id?: string                                          # id
]

# Add a to-do item to a merge request.
export extern "glab mr todo(add-todo)" [
  id?: string                                          # id
]

# Display the title, body, and other information about a merg...
@requires [--jq] [--output]
@example "View a pull request in the default web browser" "glab mr view -w <pr_number>"
export extern "glab mr view(show)" [
  --comments(-c)                                       # Show merge request comments and activities.
  --system-logs(-s)                                    # Show system activities and logs.
  --resolved                                           # Show only resolved discussions (implies --comments).
  --unresolved                                         # Show only unresolved discussions (implies --comments).
  --web(-w)                                            # Open merge request in a browser. Uses default brows...
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  id?: string                                          # id
]

# Work with the OpenTofu or Terraform integration.
export extern "glab opentofu(terraform tf)" [
]

# Initialize OpenTofu or Terraform.
export extern "glab opentofu init" [
  --binary(-b): string                                 # Name or path of the OpenTofu or Terraform binary to...
  --directory(-d): string                              # Directory of the OpenTofu or Terraform project to i...
  state: string                                        # state
]

# Work with the OpenTofu or Terraform states.
export extern "glab opentofu state" [
]

# List states.
@requires [--jq] [--output]
export extern "glab opentofu state list" [
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Lock the given state.
export extern "glab opentofu state lock" [
  state: string                                        # state
]

# Unlock the given state.
export extern "glab opentofu state unlock" [
  state: string                                        # state
]

# Download the given state and output as JSON to stdout.
export extern "glab opentofu state download" [
  state: string                                        # state
  serial?: string                                      # serial
]

# Delete a state or a specific version of a state.
export extern "glab opentofu state delete" [
  --force(-f)                                          # Force delete the state without prompting.
  state: string                                        # state
  serial?: string                                      # serial
]

# Query the GitLab Orbit context graph. (EXPERIMENTAL)
export extern "glab orbit" [
  --yes(-y)                                            # Skip confirmation prompts.
  --install                                            # Install the Orbit binary without running it.
  --update                                             # Check for and install updates to the binary. Same a...
]

# Update the GitLab Orbit CLI binary to the latest version. (...
export extern "glab orbit update" [
  --yes(-y)                                            # Skip the download prompt when the binary is not ins...
]

# Manage packages in the GitLab package registry.
export extern "glab packages" [
]

# Download a file from a project's package registry.
export extern "glab packages download(dl)" [
  --name(-n): string                                   # Name of the package.
  --version: string                                    # Version of the package.
  --filename: path                                     # Name of the file within the package to download.
  --path(-p): string                                   # Directory to save the file in (keeps its original n...
  --no-verify                                          # Do not verify the checksum of the downloaded file....
  --force                                              # Overwrite the target file if it already exists.
  package: string                                      # package
  version: string                                      # version
  file: path                                           # file
]

# List packages in a project's package registry.
export extern "glab packages list(ls)" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --name(-n): string                                   # Filter packages by name (substring match).
  --package-type: string                               # Filter packages by type
  --jq: string                                         # Filter JSON output with a jq expression
]

# Upload a file to a project's package registry.
export extern "glab packages upload(ul)" [
  --name(-n): string                                   # Name of the package.
  --version(-v): string                                # Version of the package.
  --filename: path                                     # Name to store the file under. Defaults to the local...
  file: path                                           # file
  package: string                                      # package
  version: string                                      # version
]

# Manage software attestations. (EXPERIMENTAL)
export extern "glab attestation" [
]

# Verify the provenance of a specific artifact or file. (EXPE...
export extern "glab attestation verify" [
  project_id: string                                   # project-id
  artifact_path: path                                  # artifact-path
]

# Work with GitLab CI/CD pipelines and jobs.
@example "View a running pipeline on the current branch" "glab pipeline status"
@example "View a running pipeline on a specific branch" "glab pipeline status --branch <branch_name>"
@example "Get the list of pipelines" "glab pipeline list"
@example "Run a manual pipeline on the current branch" "glab pipeline run"
@example "Run a manual pipeline on a specific branch" "glab pipeline run --branch <branch_name>"
export extern "glab ci(pipe pipeline)" [
]

# Trace a CI/CD job log in real time.
@example "Stream the log of a specific job in real time" "glab ci trace <job_id_job_name>"
export extern "glab ci trace" [
  --branch(-b): string@glab-git-branches               # The branch to search for the job. Defaults to the c...
  --pipeline-id(-p): int                               # The pipeline ID to search for the job.
  job_id?: string                                      # job-id
]

# View, run, retry, and cancel CI/CD pipeline jobs.
export extern "glab ci view" [
  --web(-w)                                            # Open pipeline in a browser. Uses the default browse...
  --pipelineid(-p): int                                # Check pipeline status for a specific pipeline ID.
  branch?: string@glab-git-branches                    # branch
]

# Check if your '.gitlab-ci.yml' file is valid.
export extern "glab ci lint" [
  --dry-run                                            # Run pipeline creation simulation.
  --include-jobs                                       # Include the list of jobs that would exist in a stat...
  --ref: string                                        # When '--dry-run' is true, sets the branch or tag co...
]

# Cancel a running pipeline or job.
export extern "glab ci cancel" [
]

# Cancel CI/CD pipelines.
export extern "glab ci cancel pipeline" [
  ...ids: string                                     # Target arguments
]

# Cancel CI/CD jobs.
export extern "glab ci cancel job" [
  ...ids: string                                     # Target arguments
]

# Delete CI/CD pipelines.
export extern "glab ci delete" [
  id: string                                           # id
]

# List CI/CD pipelines.
@requires [--jq] [--output]
@example "List pipelines with a specific status" "glab ci list -s <failed_running_success>"
export extern "glab ci list" [
  --status(-s): string                                 # Filter pipelines by status. Options: running, pendi...
  --order(-o): string                                  # Order pipelines by this field. Options: id, status,...
  --orderBy: string                                    # Deprecated: use --order instead.
  --sort: string                                       # Sort direction for '--order': asc or desc.
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page. Defaults to the G...
  --output(-F): string                                 # Format output. Options: text, json.
  --ref(-r): string                                    # Return only pipelines for the given ref.
  --scope: string                                      # Return only pipelines with the given scope. Options...
  --source: string                                     # Return only pipelines triggered by the given source...
  --sha: string                                        # Return only pipelines with the given SHA.
  --yaml-errors(-y)                                    # Return only pipelines with invalid configurations.
  --name(-n): string                                   # Return only pipelines with the given name.
  --username(-u): string                               # Return only pipelines triggered by the given username.
  --updated-before(-b): string                         # Return only pipelines updated before the specified...
  --updated-after(-a): string                          # Return only pipelines updated after the specified d...
  --jq: string                                         # Filter JSON output with a jq expression
]

# View CI/CD pipeline status.
@at-most-one [--branch --pipeline-id]
@requires [--jq] [--output]
@example "Watch the status of the latest pipeline on the current branch in real time" "glab ci status -l"
export extern "glab ci status(stats)" [
  --live(-l)                                           # Show status in real time until the pipeline ends.
  --compact(-c)                                        # Show status in compact format.
  --wait(-w)                                           # Wait to return until the pipeline is finished, and...
  --branch(-b): string@glab-git-branches               # Check pipeline status for a branch. Defaults to the...
  --pipeline-id(-p): int                               # Check status for a specific pipeline <id>.
  --fail-on-manual: string                             # Exit 1 when the pipeline stops with manual jobs tha...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  pipeline_url?: string                                # pipeline-url
]

# Retry a CI/CD job.
@example "Retry a specific job" "glab ci retry <job_id_job_name>"
export extern "glab ci retry" [
  --branch(-b): string@glab-git-branches               # The branch to search for the job. Defaults to the c...
  --pipeline-id(-p): int                               # The pipeline ID to search for the job.
  job_id?: string                                      # job-id
]

# Create a new CI/CD pipeline.
@example "Run a new pipeline on a specific branch, passing a CI/CD variable" "glab ci run -b <branch_name> --variables <key>:<value>"
export extern "glab ci run(create)" [
  --branch(-b): string@glab-git-branches               # Create pipeline on branch or reference <string>.
  --variables*: list<string>                           # Pass variables to the pipeline in the format <key>:...
  --variables-env*: list<string>                       # Pass variables to the pipeline in the format <key>:...
  --variables-file*: list<string>                      # Pass file contents as a file variable to the pipeli...
  --variables-from(-f): string                         # JSON file with variables for pipeline execution. Ex...
  --web(-w)                                            # Open pipeline in a browser. Uses default browser, o...
  --mr                                                 # Run merge request pipeline instead of branch pipeline.
  --input(-i)*: glab-pipeline-input                    # Pass typed pipeline input (key:val)
]

# Trigger a manual CI/CD job.
export extern "glab ci trigger" [
  --branch(-b): string@glab-git-branches               # The branch to search for the job. Defaults to the c...
  --pipeline-id(-p): int                               # The pipeline ID to search for the job.
  job_id?: string                                      # job-id
]

# Run a CI/CD pipeline trigger.
export extern "glab ci run-trig" [
  --token(-t): string                                  # Pipeline trigger token. Can be omitted only if the...
  --branch(-b): string@glab-git-branches               # Create pipeline on branch or reference <string>.
  --variables*: list<string>                           # Pass variables to pipeline in the format <key>:<val...
  --input(-i)*: glab-pipeline-input                    # Pass typed pipeline input (key:val)
]

# Download all artifacts from the last pipeline.
export extern "glab ci artifact(push)" [
  --path(-p): string                                   # Path to download the artifact files.
  refname: string                                      # refName
  jobname: string                                      # jobName
]

# Get the details of a CI/CD pipeline.
@at-most-one [--merge-request --pipeline-id]
@at-most-one [--merge-request --branch]
@requires [--jq] [--output]
export extern "glab ci get(stats)" [
  --branch(-b): string@glab-git-branches               # Get the pipeline for a branch. Defaults to the curr...
  --pipeline-id(-p): int                               # Get the pipeline with the given <id>.
  --merge-request: int                                 # Show the pipeline for the given merge request <iid>.
  --output(-F): string                                 # Format output. Options: text, json.
  --output-format(-o): string                          # Use output.
  --with-job-details(-d)                               # Show extended job information.
  --with-variables                                     # Show variables in pipeline. Requires the Maintainer...
  --status(-s): string                                 # Show only jobs in the given state. Passed through t...
  --jq: string                                         # Filter JSON output with a jq expression
]

# View and inspect GitLab CI/CD configuration.
export extern "glab ci config" [
]

# View the merged CI/CD configuration.
export extern "glab ci config compile" [
  --job: string                                        # Job name to extract script for.
  path?: path                                          # path
]

# Work with GitLab repositories and projects.
export extern "glab repo(project)" [
]

# Get an archive of the repository.
export extern "glab repo archive" [
  --format(-f): string                                 # Optional. Specify format if you want a downloaded a...
  --sha(-s): string                                    # The commit SHA to download. A tag, branch reference...
  repo?: string                                        # repo
  dir?: path                                           # dir
]

# Clone a GitLab repository or project.
@at-most-one [--group --wiki]
@example "Clone a repository" "glab repo clone <owner>/<repository>"
export extern "glab repo clone" [
  --group(-g): string                                  # Specify the group to clone repositories from.
  --preserve-namespace(-p)                             # Clone the repository in a subdirectory based on nam...
  --leaf-group                                         # Clone into a directory named after the selected gro...
  --active                                             # Limit by project status. When true, returns active...
  --archived(-a)                                       # Limit by archived status. Use with '-a=false' to ex...
  --include-subgroups(-G)                              # Include projects in subgroups of this group. Defaul...
  --exclude-subgroup*: list<string>                    # Skip projects in this subgroup, as a path relative...
  --mine(-m)                                           # Limit by projects in the group owned by the current...
  --visibility(-v): string                             # Limit by visibility: public, internal, private. Use...
  --with-issues-enabled(-I)                            # Limit by projects with the issues feature enabled....
  --with-mr-enabled(-M)                                # Limit by projects with the merge request feature en...
  --with-shared(-S)                                    # Include projects shared to this group. Default is t...
  --paginate                                           # Make additional HTTP requests to fetch all pages of...
  --page: int                                          # Page number.
  --per-page: int                                      # Number of items to list per page.
  --wiki                                               # Clone the project's wiki repository.
  ...items: string                                     # Target arguments
]

# Get repository contributors list.
@requires [--jq] [--output]
export extern "glab repo contributors(users)" [
  --order(-o): string                                  # Return contributors ordered by name, email, or comm...
  --sort(-s): string                                   # Sort direction for --order field: asc or desc.
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Get list of repositories.
@at-most-one [--user --group]
@requires [--jq] [--output]
export extern "glab repo list(ls)" [
  --order(-o): string                                  # Return repositories ordered by id, name, path, crea...
  --sort(-s): string                                   # Sort direction for --order field: asc or desc.
  --group(-g): string                                  # Return repositories in only the given group.
  --include-subgroups(-G)                              # Include projects in subgroups of this group. Defaul...
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --paginate                                           # Make additional HTTP requests to fetch all pages of...
  --all(-a)                                            # List projects on the instance without the ownership...
  --mine(-m)                                           # List only projects you own. Default if no filters a...
  --user(-u): string                                   # List user projects.
  --member                                             # List only projects of which you are a member.
  --starred                                            # List only starred projects.
  --archived                                           # Limit by archived status. Use 'false' to exclude ar...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Manage project members.
export extern "glab repo members" [
]

# Add a member to the project.
@at-most-one [--username --user-id]
@at-most-one [--role --role-id]
export extern "glab repo members add" [
  --role(-r): string                                   # Role for the user (guest, reporter, developer, main...
  --role-id: int                                       # ID of a custom role defined in the project or group.
  --expires-at(-e): string                             # Expiration date for the membership (YYYY-MM-DD)
  --user-id(-u): int                                   # User ID instead of username.
  --username: string                                   # Username instead of user-id.
]

# Remove a member from the project.
@at-most-one [--username --user-id]
export extern "glab repo members remove" [
  --user-id(-u): int                                   # User ID instead of username.
  --username: string                                   # Username instead of user-id.
]

# Create a new GitLab project/repository.
@example "Create a new repository (if the repository name is not set, the default name will be the name of the current directory)" "glab repo create <name>"
export extern "glab repo create" [
  --name(-n): string                                   # Name of the new project.
  --group(-g): string                                  # Namespace or group for the new project. Defaults to...
  --description(-d): string                            # Description of the new project. Set to '-' to open...
  --defaultBranch: string                              # Branch name for the new project, overriding both th...
  --remoteName: string                                 # Remote name for the Git repository you're in. Defau...
  --tag(-t)*: string@glab-git-tags                     # The list of topics for the project.
  --internal                                           # Make project internal: visible to any authenticated...
  --private(-p)                                        # Make project private: visible only to project members.
  --public(-P)                                         # Make project public: visible without any authentica...
  --readme                                             # Initialize project with 'README.md'. The repository...
  --skipGitInit(-s)                                    # Skip local repository setup (skips both 'git init'...
  path?: path                                          # path
]

# Delete an existing project on GitLab.
export extern "glab repo delete" [
  --yes(-y)                                            # Skip the confirmation prompt and immediately delete...
  namespace?: string                                   # Project path, as [NAMESPACE/]NAME
  name?: string                                        # Project name when given separately
]

# Fork a GitLab repository.
@example "Fork and clone a repository" "glab repo fork <owner>/<repository> -c"
export extern "glab repo fork" [
  repo?: string                                        # repo
]

# Search for GitLab repositories and projects by name.
@requires [--jq] [--output]
@example "Search some repositories in the GitLab instance" "glab repo search -s <search_string>"
export extern "glab repo search(find lookup)" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --search(-s): string                                 # A string contained in the project name.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Transfer a repository to a new namespace.
export extern "glab repo transfer" [
  --yes(-y)                                            # Warning: Skip confirmation prompt and force transfe...
  --target-namespace(-t): string                       # The namespace where your project should be transfer...
  repo?: string                                        # repo
]

# Update an existing GitLab project or repository.
export extern "glab repo update" [
  path?: path                                          # path
]

# View a project or repository.
@requires [--jq] [--output]
@example "View a repository in the default web browser" "glab repo view <owner>/<repository> -w"
export extern "glab repo view" [
  --web(-w)                                            # Open a project in the browser.
  --branch(-b): string@glab-git-branches               # View a specific branch of the repository.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  repository?: string                                  # repository
]

# Configure mirroring on an existing project to sync with a r...
export extern "glab repo mirror" [
  --url: string                                        # The target URL to which the repository is mirrored.
  --direction: string                                  # Mirror direction. Options: pull, push.
  --enabled                                            # Determines if the mirror is enabled.
  --protected-branches-only                            # Determines if only protected branches are mirrored.
  --allow-divergence                                   # Determines if divergent refs are skipped.
  id?: string                                          # id
]

# Delete local Git branches whose merge request has been merged.
export extern "glab repo prune" [
  --dry-run                                            # Preview branches that would be deleted without dele...
  --yes(-y)                                            # Skip the confirmation prompt.
  --exclude(-e)*: list<string>                         # Branch name or glob pattern to exclude. Comma-separ...
  --merged                                             # Use 'git branch --merged' instead of querying GitLa...
]

# Publishes resources in the project.
export extern "glab repo publish" [
]

# [EXPERIMENTAL] Publishes CI/CD components to the catalog.
export extern "glab repo publish catalog" [
  tag_name: string@glab-git-tags                       # tag-name
]

# Manage Git remotes for a GitLab project.
export extern "glab repo remote" [
]

# Add a Git remote for a GitLab project.
export extern "glab repo remote add" [
  --name(-n): string                                   # Name for the remote (default: first path component)
  --protocol(-p): string                               # Git protocol: ssh, https (default: git_protocol con...
  namespace_project: string                            # namespace/project
]

# Manage GitLab releases.
export extern "glab release" [
]

# List releases in a repository.
@requires [--jq] [--output]
export extern "glab release list(ls)" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --tag(-t): string@glab-git-tags                      # Filter releases by tag <name>.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Create a new GitLab release, or update an existing one.
@at-most-one [--experimental-notes-text-or-file --notes]
@at-most-one [--experimental-notes-text-or-file --notes-file]
@example "Create a new release" "glab release create <tag>"
export extern "glab release create" [
  --name(-n): string                                   # The release name or title.
  --ref(-r): string                                    # If the specified tag doesn't exist, create a releas...
  --tag-message(-T): string                            # Message to use if creating a new annotated tag.
  --notes(-N): string                                  # The release notes or description. Accepts Markdown.
  --notes-file(-F): path                               # Read release notes 'file'. To read from stdin, use...
  --released-at(-D): string                            # ISO 8601 datetime when the release was ready. Defau...
  --milestone(-m)*: list<string>                       # The title of each milestone the release is associat...
  --assets-links(-a): string                           # JSON string representation of assets links. See Exa...
  --publish-to-catalog                                 # (EXPERIMENTAL) Publish the release to the GitLab CI...
  --no-update                                          # Prevent updating the existing release.
  --no-close-milestone                                 # Prevent closing milestones after creating the release.
  --experimental-notes-text-or-file: path              # (EXPERIMENTAL) Value to use as release notes. If a...
  --use-package-registry                               # Upload release assets to the generic package regist...
  --package-name: string                               # The package name, when uploading assets to the gene...
  ...tags: string@glab-git-tags                         # Tag names
]

# Upload release asset files or links to a GitLab release.
@example "Upload assets to a specific release" "glab release upload <tag> <path_to_file1> <path_to_file2>"
export extern "glab release upload" [
  --assets-links(-a): string                           # 'JSON' string representation of assets links, like:...
  --use-package-registry                               # Upload release assets to the generic package regist...
  --package-name: string                               # The package name to use when uploading the assets t...
  ...tags: string@glab-git-tags                         # Tag names
]

# Delete a GitLab release.
@example "Delete a specific release" "glab release delete <tag>"
export extern "glab release delete" [
  --yes(-y)                                            # Skip the confirmation prompt.
  --with-tag(-t)                                       # Delete the associated tag.
  tag: string@glab-git-tags                            # tag
]

# View information about a GitLab release.
@requires [--jq] [--output]
@example "Display information about a specific release" "glab release view <tag>"
export extern "glab release view" [
  --web(-w)                                            # Open the release in the browser.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  tag?: string@glab-git-tags                           # tag
]

# Download asset files from a GitLab release.
@at-most-one [--clobber --skip-existing]
@example "Download assets from a specific release" "glab release download <tag>"
export extern "glab release download" [
  --asset-name(-n)*: string                            # Download only assets that match the name or a glob...
  --dir(-D): string                                    # Directory to download the release assets to.
  --clobber                                            # Overwrite files that already exist in the download...
  --skip-existing                                      # Keep files that already exist in the download direc...
  tag?: string@glab-git-tags                           # tag
]

# Manage GitLab CI/CD runners.
export extern "glab runner" [
]

# Assign a runner to a project.
export extern "glab runner assign" [
  runner_id: string                                    # runner-id
]

# List runners.
@at-most-one [--instance --group]
@requires [--jq] [--output]
export extern "glab runner list(ls)" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --group(-g): string                                  # List runners for a group. Ignored if -R/--repo is set.
  --instance(-i)                                       # List all runners available to the user (instance sc...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Create a CI/CD runner.
@at-most-one [--group --instance]
@requires [--jq] [--output]
export extern "glab runner create" [
  --group(-g): string                                  # Create a runner for the specified group.
  --instance(-i)                                       # Create an instance runner.
  --description: string                                # Description of the runner.
  --pause                                              # Pause the runner so it ignores new jobs.
  --locked                                             # Lock the runner to its assigned projects.
  --run-untagged                                       # Allow the runner to process jobs without tags.
  --tag*: list<string>                                 # Runner tags. Multiple tags can be comma-separated o...
  --access-level: string@$GLAB_CREATE_ACCESS_LEVEL     # Access level. Accepted values are 'not_protected' a...
  --maintenance-note: string                           # Maintenance note (up to 1024 characters).
  --maximum-timeout: int                               # Maximum job duration in seconds for this runner.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# List runner managers.
@requires [--jq] [--output]
export extern "glab runner managers" [
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  runner_id: string                                    # runner-id
]

# List jobs processed by a runner.
@requires [--jq] [--output]
export extern "glab runner jobs" [
  --status: string                                     # Filter jobs by status: running, success, failed, ca...
  --order-by: string                                   # Order jobs by: id.
  --sort: string                                       # Sort order: asc or desc.
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  runner_id: string                                    # runner-id
]

# Update a runner.
@at-most-one [--pause --unpause]
export extern "glab runner update" [
  --pause                                              # Pause the runner.
  --unpause                                            # Resume a paused runner.
  runner_id: string                                    # runner-id
]

# Delete a runner.
export extern "glab runner delete" [
  --force(-f)                                          # Skip confirmation prompt.
  runner_id: string                                    # runner-id
]

# Unassign a runner from a project.
export extern "glab runner unassign" [
  runner_id: string                                    # runner-id
]

# Work with GitLab CI/CD schedules.
export extern "glab schedule(sched skd)" [
]

# List pipeline schedules in a project.
@requires [--jq] [--output]
@example "List pipeline schedules for a specific repository" "glab schedule list -R <owner>/<repository>"
export extern "glab schedule list" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Trigger a pipeline schedule to run immediately.
@example "Trigger a pipeline schedule to run immediately" "glab schedule run <schedule_id>"
export extern "glab schedule run" [
  id: string                                           # id
]

# Create a new pipeline schedule.
@example "Create a new pipeline schedule" 'glab schedule create --cron "<cron_pattern>" --description "<description>" --ref "<branch>"'
@example "Create a pipeline schedule with variables" 'glab schedule create --cron "<cron_pattern>" --description "<description>" --ref "<branch>" --variable "<key>:<value>"'
export extern "glab schedule create" [
  --description: string                                # Description of the schedule.
  --ref: string                                        # Target branch or tag.
  --cron: string                                       # Cron interval pattern.
  --cronTimeZone: string                               # Cron timezone.
  --active                                             # Whether or not the schedule is active.
  --variable*: list<string>                            # Pass variables to schedule in the format <key>:<val...
]

# Delete a pipeline schedule by ID.
@example "Delete a pipeline schedule" "glab schedule delete <schedule_id>"
export extern "glab schedule delete" [
  id: string                                           # id
]

# Update a pipeline schedule.
@example "Update the cron interval of a pipeline schedule" 'glab schedule update <schedule_id> --cron "<cron_pattern>"'
@example "Enable or disable a pipeline schedule" "glab schedule update <schedule_id> --active=<true_false>"
export extern "glab schedule update" [
  --description: string                                # Description of the schedule.
  --ref: string                                        # Target branch or tag.
  --cron: string                                       # Cron interval pattern.
  --cronTimeZone: string                               # Cron timezone.
  --active                                             # Whether or not the schedule is active.
  --create-variable*: list<string>                     # Pass new variables to schedule in format <key>:<val...
  --update-variable*: list<string>                     # Pass updated variables to schedule in format <key>:...
  --delete-variable*: list<string>                     # Pass variables you want to delete from schedule in...
  id: string                                           # id
]

# Search for code and resources in a GitLab project. (BETA)
export extern "glab search" [
]

# Search project code using natural language.
@requires [--jq] [--output]
export extern "glab search semantic" [
  --query(-q): string                                  # Natural language search query.
  --directory-path(-d): string                         # Restrict search to files under this path (e.g. app/...
  --knn: int                                           # Nearest neighbours to retrieve (1–100). Defaults to...
  --limit(-l): int                                     # Maximum number of results (1–100). Defaults to 20 s...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Manage secure files for a project.
export extern "glab securefile" [
]

# Upload a new secure file to a project.
export extern "glab securefile create(upload)" [
  name: string                                         # name
  path: path                                           # path
]

# Download one or more secure files from a project.
@at-most-one [--no-verify --force-download]
@at-most-one [--path --output-dir]
@at-most-one [--path --all]
@at-most-one [--id --name --all]
export extern "glab securefile download" [
  --path(-p): string                                   # Path to download the secure file to, including file...
  --output-dir: string                                 # Output directory for files downloaded with --all.
  --id: int                                            # ID of the secure file to download.
  --name: string                                       # Name of the secure file to download. Saves the file...
  --no-verify                                          # Do not verify the checksum of the downloaded file(s...
  --force-download                                     # Force download file(s) even if checksum verificatio...
  --all                                                # Download all of a project's secure files. Files are...
  id?: string                                          # id
]

# Get details of a secure file by ID.
export extern "glab securefile get(show)" [
  --jq: string                                         # Filter JSON output with a jq expression
  id: string                                           # id
]

# List secure files in a project.
export extern "glab securefile list(ls)" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --jq: string                                         # Filter JSON output with a jq expression
]

# Update a secure file in a project.
export extern "glab securefile update(overwrite)" [
  --yes(-y)                                            # Skip the confirmation prompt.
  name: string                                         # name
  path: path                                           # path
]

# Remove a secure file from a project.
@at-most-one [--id --name]
export extern "glab securefile remove(rm delete)" [
  --yes(-y)                                            # Skip the confirmation prompt.
  --id: int                                            # ID of the secure file to remove.
  --name: string                                       # Name of the secure file to remove.
  id?: string                                          # id
]

# Manage GitLab security scan profiles for a project. (EXPERI...
export extern "glab security" [
]

# Configure security scan profiles for a project. (EXPERIMENTAL)
export extern "glab security config" [
]

# Enable a security scan profile for a project. (EXPERIMENTAL)
export extern "glab security config enable" [
  profile: path                                        # profile
]

# Disable a security scan profile for a project. (EXPERIMENTAL)
export extern "glab security config disable" [
  profile: path                                        # profile
]

# Show the status of a security scan profile for a project. (...
export extern "glab security config status" [
  profile: path                                        # profile
]

# Manage service accounts.
export extern "glab service-account" [
]

# Create a service account.
@requires [--jq] [--output]
export extern "glab service-account create" [
  --group(-g): string                                  # Create a service account for a 'group' instead of a...
  --name: string                                       # Name of the service account.
  --username: string                                   # The service account's 'username'.
  --email: string                                      # Email address of the service account.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Delete a service account.
export extern "glab service-account delete(del)" [
  --group(-g): string                                  # Delete a service account of a 'group' instead of a...
  --yes(-y)                                            # Skip the confirmation prompt.
  id_username: string                                  # id | username
]

# Get a service account.
@requires [--jq] [--output]
export extern "glab service-account get" [
  --group(-g): string                                  # Get a service account of a 'group' instead of a pro...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  id_username: string                                  # id | username
]

# List service accounts.
@requires [--jq] [--output]
export extern "glab service-account list(ls)" [
  --group(-g): string                                  # List the service accounts of a 'group' instead of a...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Manage the tokens of a service account.
export extern "glab service-account token" [
]

# Create a token for a service account.
@at-most-one [--duration --expires-at]
@requires [--jq] [--output]
export extern "glab service-account token create" [
  --group(-g): string                                  # Create a token for a service account of a 'group' i...
  --scope(-S)*: list<string>                           # Scope to grant the token. Multiple scopes can be co...
  --description: string                                # Description of the token.
  --duration(-D): string                               # Sets the token lifetime in days. Accepts: days (30d...
  --expires-at(-E): string                             # Set expires-at
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  account_id_username: string                          # account-id | username
  name: string                                         # name
]

# List the tokens of a service account.
@requires [--jq] [--output]
export extern "glab service-account token list" [
  --group(-g): string                                  # List the tokens of a service account of a 'group' i...
  --active(-a)                                         # List only the active tokens.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  account_id_username: string                          # account-id | username
]

# Revoke a token of a service account.
export extern "glab service-account token revoke" [
  --group(-g): string                                  # Revoke a token of a service account of a 'group' in...
  account_id_username: string                          # account-id | username
  token_id_name: string                                # token-id | name
]

# Rotate a token of a service account.
@at-most-one [--duration --expires-at]
@requires [--jq] [--output]
export extern "glab service-account token rotate" [
  --group(-g): string                                  # Rotate a token of a service account of a 'group' in...
  --duration(-D): string                               # Sets the token lifetime in days. Accepts: days (30d...
  --expires-at(-E): string                             # Set expires-at
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  account_id_username: string                          # account-id | username
  token_id_name: string                                # token-id | name
]

# Update a service account.
@requires [--jq] [--output]
export extern "glab service-account update" [
  --group(-g): string                                  # Update a service account of a 'group' instead of a...
  --name: string                                       # New name of the service account.
  --username: string                                   # New 'username' of the service account.
  --email: string                                      # New email address of the service account.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  id_username: string                                  # id | username
]

# Create snippets.
export extern "glab snippet" [
]

# Create a new snippet.
@example "Create a new project snippet from a file" 'glab snippet create <path_to_file> -t "<title>"'
@example "Create a new personal snippet" 'glab snippet create -p <path_to_file> -t "<title>"'
@example "Create a snippet with a description" 'glab snippet create <path_to_file> -t "<title>" -d "<description>"'
@example "Create a snippet with a specific visibility level" 'glab snippet create <path_to_file> -t "<title>" -v <public_internal_private>'
@example "Create a snippet for a specific repository" 'glab snippet create -R <owner>/<repository> <path_to_file> -t "<title>"'
export extern "glab snippet create(new)" [
  --title(-t): string                                  # (required) Title of the snippet.
  --filename(-f): path                                 # Filename of the snippet in GitLab.
  --description(-d): string                            # Description of the snippet. Set to '-' to open an e...
  --visibility(-v): string                             # Limit by visibility: 'public', 'internal', or 'priv...
  --personal(-p)                                       # Create a personal snippet.
  ...files: path                                        # File paths
]

# Manage SSH keys registered with your GitLab account.
export extern "glab ssh-key" [
]

# Add an SSH key to your GitLab account.
@example "Add an SSH key from a public key file with a title" 'glab ssh-key add <path_to_key_pub> -t "<title>"'
@example "Add an SSH key from `stdin` with a title" 'glab ssh-key add -t "<title>"'
@example "Add an SSH key with a specific usage type (defaults to `auth_and_signing`)" 'glab ssh-key add <path_to_key_pub> -t "<title>" -u <auth_signing_auth_and_signing>'
@example "Add an SSH key with an expiration date (ISO 8601 format)" 'glab ssh-key add <path_to_key_pub> -t "<title>" -e "<YYYY-MM-DD>"'
export extern "glab ssh-key add" [
  --title(-t): string                                  # New SSH key's title.
  --usage-type(-u): string@$GLAB_ADD_USAGE_TYPE        # Usage scope for the key. Possible values: 'auth', '...
  --expires-at(-e): string                             # The expiration date of the SSH key. Uses ISO 8601 f...
  --replace                                            # Delete an existing key with the same fingerprint, s...
  key_file?: path                                      # key-file
]

# Returns a single SSH key specified by the ID.
@requires [--jq] [--output]
@example "View details of a specific SSH key by its numeric ID" "glab ssh-key get <key_id>"
export extern "glab ssh-key get" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  key_id?: string                                      # key-id
]

# Get a list of SSH keys for the currently authenticated user.
@requires [--jq] [--output]
@example "List SSH keys including their numeric IDs" "glab ssh-key list --show-id"
export extern "glab ssh-key list" [
  --show-id                                            # Shows IDs of SSH keys.
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Deletes a single SSH key specified by the ID.
@example "Delete an SSH key from the authenticated user's account by its numeric ID" "glab ssh-key delete <key_id>"
export extern "glab ssh-key delete" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  key_id?: string                                      # key-id
]

# Create, manage, and work with stacked diffs. (EXPERIMENTAL)
export extern "glab stack(stacks)" [
]

# Create a new stack. (EXPERIMENTAL)
export extern "glab stack create(new)" [
]

# Save your changes as a new diff. (EXPERIMENTAL)
export extern "glab stack save" [
  --description(-d): string                            # Description of the change.
  --message(-m): string                                # Alias for the description flag.
  --all(-a)                                            # Automatically stage modified and deleted tracked fi...
  --no-verify                                          # Bypass the pre-commit and commit-msg hooks of git-c...
]

# Save your changes to an existing diff. (EXPERIMENTAL)
@at-most-one [--message --description]
@at-most-one [--all --reword]
export extern "glab stack amend" [
  --description(-d): string                            # A description of the change.
  --message(-m): string                                # Alias for the description flag.
  --all(-a)                                            # Automatically stage modified and deleted tracked fi...
  --no-verify                                          # Bypass the pre-commit and commit-msg hooks of git-c...
  --reword                                             # Only update the commit message without staging any...
]

# Push the stack to GitLab, and create or update its merge re...
export extern "glab stack sync" [
  --no-verify                                          # Bypass the pre-push hook. (See githooks(5) for more...
  --update-base                                        # Rebase the stack onto the latest version of the bas...
  --skip-push                                          # Rebase the stack locally without pushing branches o...
  --skip-mr-creation                                   # Skip creating merge requests for branches that don'...
  --assignee(-a)*: list<string>                        # Assign merge request to people by their 'usernames'...
  --label(-l)*: list<string>                           # Add label by 'name'. Multiple labels can be comma-s...
  --reviewer*: list<string>                            # Request review from users by their 'usernames'. Mul...
  --template: string                                   # Template for new merge requests. A 'name' is looked...
]

# Move to the previous diff in the stack. (EXPERIMENTAL)
export extern "glab stack prev" [
]

# Move to the next diff in the stack. (EXPERIMENTAL)
export extern "glab stack next" [
]

# Move to the first diff in the stack. (EXPERIMENTAL)
export extern "glab stack first" [
]

# Move to the last diff in the stack. (EXPERIMENTAL)
export extern "glab stack last" [
]

# Move to a specific diff in the stack. (EXPERIMENTAL)
export extern "glab stack move" [
]

# List all diffs in the stack. (EXPERIMENTAL)
export extern "glab stack list(ls)" [
]

# Reorder a stack of diffs. (EXPERIMENTAL)
@at-most-one [--continue --abort]
export extern "glab stack reorder" [
  --continue                                           # Continue a reorder after resolving conflicts.
  --abort                                              # Abort a reorder and restore original branch state.
  ...branches: string@glab-git-branches                 # Branch names
]

# Switch between stacks. (EXPERIMENTAL)
export extern "glab stack switch" [
  stack_name?: string                                  # stack-name
]

# Add diffs to a stack based on a range of commits. (EXPERIME...
export extern "glab stack infer" [
  --name(-n): string                                   # Name for the new stack (used when creating a stack)
  --all(-a)                                            # Include all commits in the revision range without p...
  revision_range: string                               # revision-range
]

# Delete a stack. (EXPERIMENTAL)
export extern "glab stack delete" [
  --yes(-y)                                            # Skip the confirmation prompt.
  stack_name?: string                                  # stack-name
]

# Report on time logged on issues and merge requests.
export extern "glab timelog" [
]

# List time logged on issues and merge requests.
@requires [--jq] [--output]
export extern "glab timelog list(ls)" [
  --group(-g): string                                  # List time logged in a group and its subgroups.
  --user: string                                       # List only the time logged by this 'username'. Use @...
  --start-date: string                                 # Set start-date
  --end-date: string                                   # Set end-date
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Manage your to-do list.
export extern "glab todo" [
]

# List your to-do items.
@requires [--jq] [--output]
export extern "glab todo list(ls)" [
  --state(-s): string                                  # Filter by state: pending, done, all.
  --action(-a): string                                 # Filter by action: assigned, mentioned, build_failed...
  --type(-t): string                                   # Filter by target type: Issue, MergeRequest.
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Mark a to-do item as done.
export extern "glab todo done" [
  --all                                                # Mark all pending to-do items as done.
  id?: string                                          # id
]

# Manage personal, project, or group tokens.
export extern "glab token" [
]

# Creates user, group, or project access tokens.
@at-most-one [--user --group]
@at-most-one [--expires-at --duration]
@requires [--jq] [--output]
export extern "glab token create(new)" [
  --group(-g): string                                  # Create a group access token. Ignored if a user or r...
  --user(-U): string                                   # Create a personal access token. For the current use...
  --description: string                                # Sets the token's description.
  --duration(-D): string                               # Sets the token lifetime in days. Accepts: days (30d...
  --expires-at(-E): string                             # Sets the token's expiration date and time, in YYYY-...
  --scope(-S)*: list<string>                           # Scopes for the token. Multiple scopes can be comma-...
  --access-level(-A): string                           # Access level of the token
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  name: string                                         # name
]

# Revoke user, group, or project access tokens.
@at-most-one [--group --user]
@requires [--jq] [--output]
export extern "glab token revoke(rm)" [
  --group(-g): string                                  # Revoke group access token. Ignored if a user or rep...
  --user(-U): string                                   # Revoke personal access token. Use @me for the curre...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  token_name_token_id: string                          # token-name|token-id
]

# Rotate user, group, or project access tokens.
@at-most-one [--duration --expires-at]
@at-most-one [--self --user]
@at-most-one [--self --group]
@requires [--jq] [--output]
export extern "glab token rotate(rot)" [
  --group(-g): string                                  # Rotate group access token. Ignored if a user or rep...
  --user(-U): string                                   # Rotate personal access token. Use @me for the curre...
  --self                                               # Rotate the access token currently used for authenti...
  --duration(-D): string                               # Sets the token lifetime in days. Accepts: days (30d...
  --expires-at(-E): string                             # Sets the token's expiration date and time, in YYYY-...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  token_name?: string                                  # token-name
]

# List user, group, or project access tokens.
@at-most-one [--group --user]
@requires [--jq] [--output]
export extern "glab token list(ls)" [
  --group(-g): string                                  # List group access tokens. Ignored if a user or repo...
  --user(-U): string                                   # List personal access tokens. Use @me for the curren...
  --active(-a)                                         # List only the active tokens.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Interact with a GitLab user account.
export extern "glab user" [
]

# View user events.
@requires [--jq] [--output]
export extern "glab user events" [
  --all(-a)                                            # Get events from all projects.
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string                                 # Format output as: 'text', 'json'.
  --jq: string                                         # Filter JSON output with a jq expression
]

# Manage variables for a GitLab project or group.
export extern "glab variable(var)" [
]

# Create a new variable for a project or group.
@example "Set a project variable" 'glab variable set <key> "<value>"'
@example "Set a masked and protected variable for a specific environment scope" 'glab variable set <key> "<value>" -m -p -s "<scope>"'
@example "Set a variable with a specific type (defaults to `env_var`)" 'glab variable set <key> "<value>" -t <env_var_file>'
export extern "glab variable set(new create)" [
  --value(-v): string                                  # The value of a variable.
  --type(-t): string                                   # The type of a variable: env_var, file.
  --scope(-s): string                                  # The environment_scope of the variable. Values: all...
  --group(-g): string                                  # Set variable for a group.
  --masked(-m)                                         # Whether the variable is masked.
  --hidden                                             # Whether the variable is hidden.
  --raw(-r)                                            # Whether the variable is treated as a raw string.
  --protected(-p)                                      # Whether the variable is protected.
  --description(-d): string                            # Set description of a variable.
  key: string                                          # key
  value: string                                        # value
]

# List variables for a project or group.
@requires [--jq] [--output]
@example "List variables for a specific GitLab group" "glab variable list -g <group_name>"
export extern "glab variable list(ls)" [
  --group(-g): string                                  # Select a group or subgroup. Ignored if a repository...
  --per-page(-P): int                                  # Number of items to list per page.
  --page(-p): int                                      # Page number.
  --instance(-i)                                       # Display instance variables.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Delete a variable for a project or group.
@example "Delete a project variable" "glab variable delete <key>"
export extern "glab variable delete(remove)" [
  --scope(-s): string                                  # The 'environment_scope' of the variable. Options: a...
  --group(-g): string                                  # Delete variable from a group.
  key: string                                          # key
]

# Update an existing variable for a project or group.
export extern "glab variable update" [
  --value(-v): string                                  # The value of a variable.
  --type(-t): string                                   # The type of a variable: env_var, file.
  --scope(-s): string                                  # The environment_scope of the variable. Values: all...
  --group(-g): string                                  # Set variable for a group.
  --masked(-m)                                         # Whether the variable is masked.
  --raw(-r)                                            # Whether the variable is treated as a raw string.
  --protected(-p)                                      # Whether the variable is protected.
  --description(-d): string                            # Set description of a variable.
  key: string                                          # key
  value: string                                        # value
]

# Get a variable for a project or group.
@requires [--jq] [--output]
@example "Display the value of a specific variable" "glab variable get <key>"
export extern "glab variable get" [
  --scope(-s): string                                  # The environment_scope of the variable. Values: all...
  --group(-g): string                                  # Get variable for a group.
  --inherited                                          # If the key is not defined at the selected level, lo...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  key: string                                          # key
]

# Export variables from a project or group.
@requires [--jq] [--output]
@example "Export project variables as `KEY=VALUE` pairs" "glab variable export -F env"
export extern "glab variable export(ex)" [
  --group(-g): string                                  # Select a group or subgroup. Ignored if a repository...
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items to list per page.
  --output(-F): string                                 # Format output as: json, export, env.
  --scope(-s): string                                  # The environment_scope of the variables. Values: '*'...
  --format: string                                     # Format of output: json, export, env.
  --jq: string                                         # Filter JSON output with a jq expression
]

# Import variables from a JSON file or standard input.
export extern "glab variable import(im)" [
  --group(-g): string                                  # Select a group or subgroup. Ignored if a repository...
  --input-file(-i): path                               # Read the variables JSON from this file instead of s...
  --skip-existing                                      # Skip variables that already exist instead of failing.
]

# Manage runner controllers. (EXPERIMENTAL)
export extern "glab runner-controller(rc)" [
]

# Create a runner controller. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab runner-controller create" [
  --description(-d): string                            # Description of the runner controller.
  --state: string                                      # State of the runner controller: disabled, enabled,...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Delete a runner controller. (EXPERIMENTAL)
export extern "glab runner-controller delete" [
  --force(-f)                                          # Skip confirmation prompt.
  id: string                                           # id
]

# Get details of a runner controller. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab runner-controller get" [
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as: text, json.
  --jq: string                                         # Filter JSON output with a jq expression
  controller_id: string                                # controller-id
]

# List runner controllers. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab runner-controller list" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Manage runner controller scopes. (EXPERIMENTAL)
export extern "glab runner-controller scope" [
]

# Create a scope for a runner controller. (EXPERIMENTAL)
@at-most-one [--instance --runner]
@requires [--jq] [--output]
export extern "glab runner-controller scope create" [
  --instance                                           # Add an instance-level scope.
  --runner*: list<string>                              # Add a runner-level scope for the specified runner I...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  controller_id: string                                # controller-id
]

# Delete a scope from a runner controller. (EXPERIMENTAL)
@at-most-one [--instance --runner]
export extern "glab runner-controller scope delete" [
  --instance                                           # Remove an instance-level scope.
  --runner*: list<string>                              # Remove a runner-level scope for the specified runne...
  --force(-f)                                          # Skip confirmation prompt.
  controller_id: string                                # controller-id
]

# List scopes for a runner controller. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab runner-controller scope list" [
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  controller_id: string                                # controller-id
]

# Manage runner controller tokens. (EXPERIMENTAL)
export extern "glab runner-controller token" [
]

# Create a token for a runner controller. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab runner-controller token create" [
  --description(-d): string                            # Description of the token.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  controller_id: string                                # controller-id
]

# List tokens for a runner controller. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab runner-controller token list" [
  --page(-p): int                                      # Page number.
  --per-page(-P): int                                  # Number of items per page.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  controller_id: string                                # controller-id
]

# Revoke a token from a runner controller. (EXPERIMENTAL)
export extern "glab runner-controller token revoke" [
  --force(-f)                                          # Skip confirmation prompt.
  controller_id: string                                # controller-id
  token_id: string                                     # token-id
]

# Rotate a token for a runner controller. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab runner-controller token rotate" [
  --force(-f)                                          # Skip confirmation prompt.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  controller_id: string                                # controller-id
  token_id: string                                     # token-id
]

# Update a runner controller. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab runner-controller update" [
  --description(-d): string                            # Description of the runner controller.
  --state: string                                      # State of the runner controller: disabled, enabled,...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  id: string                                           # id
]

# Manage glab agent skills. (EXPERIMENTAL)
export extern "glab skills" [
]

# Install glab's bundled agent skills. (EXPERIMENTAL)
@at-most-one [--global --path]
export extern "glab skills install" [
  --global(-g)                                         # Install skills at user scope (~/.agents/skills/).
  --path: string                                       # Install skills to the directory at <path>.
  --force(-f)                                          # Overwrite existing skill files.
  name?: string                                        # name
]

# List the available bundled agent skills. (EXPERIMENTAL)
export extern "glab skills list" [
]

# Manage work items. (EXPERIMENTAL)
export extern "glab work-items" [
]

# List work items in a project or group. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab work-items list(ls)" [
  --group(-g): string                                  # List work items for a group or subgroup.
  --type(-t)*: list<string>                            # Filter by work item type (epic, issue, task, etc.)...
  --state: string                                      # Filter by state: opened, closed, all.
  --after: string                                      # Fetch items after this cursor (for pagination)
  --per-page(-P): int                                  # Number of items to list per page (max 100)
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Create work items in a project or group. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab work-items create" [
  --group(-g): string                                  # Create work items for a group or subgroup.
  --type(-T): string                                   # Type of work item
  --title(-t): string                                  # Add a title for the work item.
  --description(-d): string                            # Description of the work item. Set to '-' to open an...
  --confidential(-c)                                   # Mark work item confidential.
  --iteration: int                                     # Add the work item to the iteration with this ID.
  --parent: string                                     # Set the parent work item by <id>, reference, or URL.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
]

# Delete a work item in a project or group. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab work-items delete" [
  --group(-g): string                                  # Delete a work items from a group or subgroup.
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  iid: string                                          # iid
]

# Update work items in a project or group. (EXPERIMENTAL)
@requires [--jq] [--output]
export extern "glab work-items update" [
  --group(-g): string                                  # Update work items for a group or subgroup.
  --title(-t): string                                  # Update the title for the work item.
  --description(-d): string                            # Update the description for the work item.
  --weight(-w): int                                    # Update the weight value for the work item.
  --assignee(-a)*: list<string>                        # Update the work item assignee with the supplied Git...
  --milestone(-m): string                              # Update the work item milestone with the title or ID.
  --startdate: string                                  # Update the start date for the work item.
  --duedate: string                                    # Update the due date for the work item.
  --iteration: int                                     # Move the work item to the iteration with this ID.
  --parent: string                                     # Set the parent work item by <id>, reference, or URL.
  --status: string                                     # Set the work item status: todo, in-progress, done,...
  --output(-F): string@$GLAB_STATUS_OUTPUT             # Format output as text or json
  --jq: string                                         # Filter JSON output with a jq expression
  iid: string                                          # iid
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
