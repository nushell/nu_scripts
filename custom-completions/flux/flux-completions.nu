# Completions for Flux v2 GitOps Kubernetes continuous delivery CLI

const FLUX_OUTPUT_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    json: "JSON output"
    yaml: "YAML output"
  }
}

const FLUX_LOG_LEVELS = {
  options: {case_sensitive: false}
  completions: {
    info: "Informational controller logs"
    debug: "Debug controller logs"
    error: "Error controller logs"
  }
}

const FLUX_PROVIDERS = {
  generic: "Generic HTTP webhook receiver or alert provider"
  "generic-hmac": "Generic HTTP webhook with HMAC signature verification"
  slack: "Slack webhook or bot alert provider"
  discord: "Discord webhook alert provider"
  msteams: "Microsoft Teams webhook alert provider"
  rocket: "Rocket.Chat webhook alert provider"
  webex: "Cisco Webex webhook alert provider"
  sentry: "Sentry event alert provider"
  opsgenie: "Opsgenie incident alert provider"
  pagerduty: "PagerDuty v2 Events API alert provider"
  datadog: "Datadog Events API alert provider"
  grafana: "Grafana annotations API alert provider"
  github: "GitHub commit status or webhook provider"
  gitlab: "GitLab commit status or webhook provider"
  gitea: "Gitea commit status or webhook provider"
  bitbucket: "Bitbucket Cloud commit status or webhook provider"
  "bitbucket-server": "Bitbucket Server / Data Center provider"
  azuredevops: "Azure DevOps commit status or Event Hub provider"
  googlechat: "Google Chat webhook alert provider"
  googlepubsub: "Google Cloud Pub/Sub alert provider"
  matrix: "Matrix room alert provider"
  lark: "Feishu / Lark webhook alert provider"
  telegram: "Telegram Bot API alert provider"
}

const FLUX_OCI_PROVIDERS = {
  generic: "Standard anonymous or Secret-based OCI registry authentication"
  aws: "Amazon ECR workload IAM authentication"
  azure: "Azure Container Registry workload identity authentication"
  gcp: "Google Artifact Registry / GCR workload identity authentication"
}

const FLUX_COMPONENTS = {
  "source-controller": "Fetches artifacts from Git, Helm, OCI, and S3 Bucket sources"
  "kustomize-controller": "Reconciles Kustomization manifests onto the cluster"
  "helm-controller": "Reconciles declarative HelmRelease resources"
  "notification-controller": "Handles inbound webhooks and outbound event alerts"
  "image-reflector-controller": "Scans container registries and updates ImagePolicy tags"
  "image-automation-controller": "Commits automated image tag updates back to Git"
}

def flux-kubeconfig-paths [kc_param: any, buf: string]: nothing -> list<string> {
  let explicit = if ($kc_param != null) and (($kc_param | into string | str trim) != "") {
    [$kc_param | into string]
  } else {
    let toks = ($buf | str trim | split row -r '\s+' | where {|_w| $_w != "" })
    let n = ($toks | length)
    mut found = []
    mut i = 0
    while $i < $n {
      let t = ($toks | get $i)
      if ($t == "--kubeconfig") and (($i + 1) < $n) {
        $found = ($found | append ($toks | get ($i + 1)))
        $i = $i + 2
      } else if ($t | str starts-with "--kubeconfig=") {
        $found = ($found | append ($t | str replace "--kubeconfig=" ""))
        $i = $i + 1
      } else {
        $i = $i + 1
      }
    }
    $found
  }
  if ($explicit | is-not-empty) {
    $explicit | where {|p| $p | path exists }
  } else {
    let env_kc = ($env | get -o KUBECONFIG | default "" | into string)
    let home_dir = ($env | get -o HOME | default ($nu | get -o home-dir | default ""))
    let candidates = (
      ["kubeconfig"]
      | append (if ($env_kc | is-not-empty) { $env_kc | split row ":" } else { [] })
      | append (if ($home_dir | is-not-empty) { [($home_dir | path join ".kube" "config")] } else { [] })
      | where {|p| ($p | is-not-empty) and ($p | path exists) }
      | uniq
    )
    $candidates
  }
}

# Discover Kubernetes contexts from --kubeconfig, $KUBECONFIG, or ~/.kube/config
@refresh --watch [kubeconfig ~/.kube/config]
def flux-kube-contexts [--kubeconfig: string, buffer?: string]: nothing -> table<value: string, description: string> {
  let files = (flux-kubeconfig-paths $kubeconfig ($buffer | default ""))
  $files | each {|f|
    try {
      let doc = (open --raw $f | from yaml)
      let current = ($doc | get -o "current-context" | default "" | into string)
      let ctxs = ($doc | get -o contexts | default [])
      $ctxs | each {|c|
        let cname = ($c | get -o name | default "" | into string)
        let cluster = ($c | get -o context | default {} | get -o cluster | default "" | into string)
        if ($cname | is-not-empty) {
          let cur = if $cname == $current { " (current)" } else { "" }
          {value: $cname, description: $"cluster=($cluster)($cur)"}
        } else {
          null
        }
      } | compact
    } catch { [] }
  } | flatten | uniq-by value
}

# Discover Kubernetes namespaces from kubeconfig plus flux-system and standard namespaces
@refresh --watch [kubeconfig ~/.kube/config]
def flux-kube-namespaces [--kubeconfig: string, buffer?: string]: nothing -> table<value: string, description: string> {
  let files = (flux-kubeconfig-paths $kubeconfig ($buffer | default ""))
  let from_kc = (
    $files | each {|f|
      try {
        let ctxs = (open --raw $f | from yaml | get -o contexts | default [])
        $ctxs | each {|c|
          let ns = ($c | get -o context | default {} | get -o namespace | default "" | into string)
          let cname = ($c | get -o name | default "" | into string)
          if ($ns | is-not-empty) {
            {value: $ns, description: $"Namespace from context ($cname)"}
          } else {
            null
          }
        } | compact
      } catch { [] }
    } | flatten
  )
  let defaults = [
    {value: "flux-system", description: "Default Flux v2 controllers and resources namespace"}
    {value: "default", description: "Default Kubernetes namespace"}
    {value: "kube-system", description: "Kubernetes control-plane namespace"}
  ]
  $defaults | append $from_kc | uniq-by value
}

# Discover Flux custom resources declared in local workspace YAML manifests
@refresh --watch [gotk-sync.yaml kustomization.yaml]
def flux-resources []: nothing -> table<name: string, kind: string, description: string> {
  let yaml_files = (
    try {
      %ls
      | where type == file
      | get name
      | each {|f| $f | path basename }
      | where {|b| $b =~ '\.ya?ml$' }
    } catch { [] }
  )
  $yaml_files | each {|f|
    try {
      let raw = (open --raw $f)
      let docs = ($raw | split row -r '(?m)^---\s*$' | where {|s| ($s | str trim) != "" })
      $docs | each {|chunk|
        try {
          let doc = ($chunk | from yaml)
          if (($doc | describe) =~ '^record') {
            let k = ($doc | get -o kind | default "" | into string)
            let nm = ($doc | get -o metadata | default {} | get -o name | default "" | into string)
            if ($k | is-not-empty) and ($nm | is-not-empty) {
              {name: $nm, kind: $k, description: $"($k) in ($f)"}
            } else {
              null
            }
          } else {
            null
          }
        } catch { null }
      } | compact
    } catch { [] }
  } | flatten | uniq-by name
}

# Common Flux reconciliation and manifest export flags
type flux-create-common-flags = (
  --annotation*: [key: string "=" value: text] # Set metadata annotations on the generated Flux resource ('key=value')
  --export # Export resource in YAML format to stdout instead of applying to the cluster
  --interval: string # Source or reconciliation interval (default '1m0s')
  --label*: [key: string "=" value: text] # Set metadata labels on the generated Flux resource ('key=value')
)

# Common Flux bootstrap options across Git providers
type flux-bootstrap-common-flags = (
  --author-email: string # Author email for Git commits created by Flux bootstrap
  --author-name: string # Author name for Git commits created by Flux bootstrap (default 'Flux')
  --branch: string # Git branch to bootstrap Flux manifests onto (default 'main')
  --ca-file: path # Path to TLS CA file used to validate self-hosted Git or registry servers
  --cluster-domain: string # Internal Kubernetes cluster domain (default 'cluster.local')
  --commit-message-appendix: string # String appended to bootstrap commit messages
  --components*: list<string@$FLUX_COMPONENTS> # List of core Flux controllers to deploy
  --components-extra*: list<string@$FLUX_COMPONENTS> # Additional optional Flux controllers (e.g. image automation)
  --force # Override existing Flux configuration in Git repository if conflict detected
  --gpg-key-id: string # Key ID for signing bootstrap Git commits
  --gpg-key-ring: path # Path to GPG key ring for signing bootstrap commits
  --gpg-passphrase: string # Passphrase for decrypting GPG secret key
  --image-pull-secret: string # Kubernetes Secret name used for pulling Flux controller images
  --log-level: string@$FLUX_LOG_LEVELS # Controller log verbosity level ('info', 'debug', 'error')
  --network-policy # Install Kubernetes NetworkPolicy manifests isolating Flux controllers (default true)
  --path: directory | string # Path relative to the repository root where Flux manifests are stored
  --private-key-file: path # Path to SSH private key file used to authenticate with Git over SSH
  --recurse-submodules # Configure GitRepository source to initialize and update Git submodules
  --registry: string # Container registry where Flux controller images are hosted (default 'ghcr.io/fluxcd')
  --registry-creds: string # Container registry credentials in 'user:password' format
  --secret-name: string # Name of the Kubernetes Secret storing Git credentials (default 'flux-system')
  --ssh-ecdsa-curve: string@[p256 p384 p521] #SSH ECDSA elliptic curve size
  --ssh-hostname: string # Override SSH hostname when Git SSH port or endpoint differs from HTTPS
  --ssh-key-algorithm: string@[rsa ecdsa ed25519] # SSH public key algorithm to generate for deploy key
  --ssh-rsa-bits: int # SSH RSA key bit size (default 2048)
  --token-auth # Use HTTP/HTTPS token-based authentication instead of SSH deploy keys
  --toleration-keys*: string # List of taint keys Flux controller Pods should tolerate
  --version(-v): string # Flux distribution version (e.g. 'v2.4.0' or 'latest')
  --watch-all-namespaces # Allow watching for Flux custom resources across all namespaces (default true)
)

# Common OCI registry authentication and TLS options
type flux-oci-flags = (
  --aws-region: string # AWS region when using ECR provider authentication
  --ca-file: path # Path to TLS CA certificate file
  --cert-file: path # Path to TLS client certificate file
  --creds: string # Credentials for OCI registry in 'username:password' format
  --insecure # Allow connections to OCI registry over plain HTTP or unverified TLS
  --key-file: path # Path to TLS client private key file
  --provider: string@$FLUX_OCI_PROVIDERS # Cloud OCI authentication provider ('generic', 'aws', 'azure', 'gcp')
)

# Common Flux get listing flags
type flux-get-flags = (
  --all-namespaces(-A) # List the requested object(s) across all namespaces
  --no-header # Skip printing column headers in tabular output
  --selector(-l): string # Label selector query to filter Flux resources
  --status-selector: string # Filter by reconciliation status (e.g. 'ready=false')
  --watch(-w) # After listing objects, watch for live reconciliation status changes
)

# Open and extensible continuous delivery solution for Kubernetes
@global
@example "Display help for a specific subcommand" "flux <subcommand> --help"
export extern flux [
  --as: string # Username to impersonate for the Kubernetes API operation
  --as-group*: string # Group to impersonate for the operation (can be repeated)
  --as-uid: string # UID to impersonate for the operation
  --cache-dir: directory # Default Kubernetes HTTP discovery cache directory
  --certificate-authority: path # Path to a cert file for the Kubernetes certificate authority
  --client-certificate: path # Path to a client certificate file for TLS
  --client-key: path # Path to a client key file for TLS
  --cluster: string # The name of the kubeconfig cluster to use
  --context: string@flux-kube-contexts.value | string # The name of the kubeconfig context to use
  --help(-h) # Help for flux
  --insecure-skip-tls-verify # If true, the Kubernetes server's certificate will not be checked for validity
  --kube-api-burst: int # Maximum burst for throttle when talking to the Kubernetes API
  --kube-api-qps: number # Maximum queries-per-second to the Kubernetes API
  --kubeconfig: path # Path to the kubeconfig file to use for CLI requests
  --namespace(-n): string@flux-kube-namespaces.value | string # The Kubernetes namespace scope for this CLI request (default 'flux-system')
  --server: string # The address and port of the Kubernetes API server
  --timeout: string # Timeout for this operation (default '5m0s')
  --tls-server-name: string # Server name to use for server certificate validation
  --token: string # Bearer token for authentication to the Kubernetes API server
  --user: string # The name of the kubeconfig user to use
  --verbose # Print verbose diagnostic logs
]

# Deploy Flux controllers onto a cluster and configure them to sync from a Git repository
@example "Bootstrap Flux on a Kubernetes cluster" "flux bootstrap <github_gitlab> --owner <owner> --repository <repository> --path <path_to_cluster_directory>"
export extern "flux bootstrap" []

# Deploy Flux controllers synced to a generic Git server over SSH or HTTPS
@example "Bootstrap from a generic Git repository via SSH" "flux bootstrap git --url <ssh_git_example_com_repository_git> --branch <main> --path <path_to_cluster_directory>"
export extern "flux bootstrap git" [
  ...flux-bootstrap-common-flags
  --allow-insecure-http # Allow plain HTTP Git connections
  --password(-p): string # Basic authentication password or personal access token
  --silent(-s) # Assume yes on interactive deploy key prompts
  --url: string # Git repository URL (e.g. 'ssh://git@example.com/org/fleet.git')
  --username(-u): string # Basic authentication username (default 'git')
]

# Deploy Flux controllers and store manifests in a GitHub or GitHub Enterprise repository
@example "Bootstrap using a GitHub repository" "flux bootstrap github --owner <owner> --repository <repository> --path <path_to_cluster_directory> --personal"
export extern "flux bootstrap github" [
  ...flux-bootstrap-common-flags
  --hostname: string # GitHub Enterprise hostname (default 'github.com')
  --interval: string # GitRepository sync interval (default '1m0s')
  --owner: string # GitHub user or organization name
  --personal # If true, owner is assumed to be a GitHub personal user rather than an org
  --private # If true, created GitHub repository is private (default true)
  --read-write-key # Give the generated GitHub deploy key push permissions (needed for image automation)
  --reconcile # If true, also reconcile any existing repository configuration immediately
  --repository: string # GitHub repository name to create or update
  --team*: string # GitHub team and access level to grant ('team-slug' or 'team-slug:maintain')
]

# Deploy Flux controllers and store manifests in a GitLab repository
@example "Bootstrap using a GitLab repository" "flux bootstrap gitlab --owner <owner> --repository <repository> --path <path_to_cluster_directory>"
export extern "flux bootstrap gitlab" [
  ...flux-bootstrap-common-flags
  --deploy-token-auth # Use a GitLab Project Deploy Token instead of SSH deploy keys or PAT
  --hostname: string # GitLab instance hostname (default 'gitlab.com')
  --interval: string # GitRepository sync interval
  --owner: string # GitLab user or group/subgroup path
  --personal # If true, owner is assumed to be a personal GitLab user
  --private # If true, created GitLab project has private visibility (default true)
  --read-write-key # Configure deploy key with write access
  --reconcile # Immediately reconcile existing repository state
  --repository: string # GitLab project name
  --team*: string # GitLab group to share the project with
  --visibility: string@[private internal public] # Explicit GitLab project visibility
]

# Deploy Flux controllers and store manifests in a Gitea repository
export extern "flux bootstrap gitea" [
  ...flux-bootstrap-common-flags
  --hostname: string # Gitea instance hostname
  --interval: string # GitRepository sync interval
  --owner: string # Gitea user or organization name
  --personal # If true, owner is assumed to be a personal Gitea user
  --private # If true, created Gitea repository is private (default true)
  --read-write-key # Configure deploy key with write access
  --reconcile # Immediately reconcile existing repository state
  --repository: string # Gitea repository name
  --team*: string # Gitea team(s) to grant repository access
]

# Deploy Flux controllers and store manifests in a Bitbucket Server / Data Center repository
export extern "flux bootstrap bitbucket-server" [
  ...flux-bootstrap-common-flags
  --group*: string # Bitbucket Server groups to grant repository permissions
  --hostname: string # Bitbucket Server hostname
  --interval: string # GitRepository sync interval
  --owner: string # Bitbucket Server project key or ~username
  --personal # If true, owner is assumed to be a Bitbucket personal user repository
  --private # If true, created repository is private (default true)
  --read-write-key # Configure access key with write permissions
  --reconcile # Immediately reconcile existing repository state
  --repository: string # Bitbucket Server repository name
  --username(-u): string # Bitbucket Server authentication username
]

# Build Flux artifacts or render Flux Kustomization overlays locally
export extern "flux build" []

# Build an OCI artifact tarball from local Kubernetes manifests or Kustomize directory
export extern "flux build artifact" [
  --exclude*: string # Glob pattern(s) of files to exclude when packaging the artifact
  --output(-o): path # Path to write the generated `.tgz` artifact archive
  --path(-p): path # Path to the directory or file containing Kubernetes manifests
]

# Build a Flux Kustomization overlay locally including variable substitutions and SOPS/patches
@example "Build a Kustomization" "flux build kustomization <name> --path <path_to_kustomization>"
@example "Build a Kustomization and output the manifests to a file" "flux build kustomization <name> --path <path_to_kustomization> o> <path_to_manifests_yaml>"
@example "Build a Kustomization and pipe it directly to `kubectl`" "flux build kustomization <name> --path <path_to_kustomization> | kubectl apply -f -"
export extern "flux build kustomization(ks)" [
  name: string@flux-resources.name(kind: Kustomization) | string # Flux Kustomization resource name
  --dry-run # Render locally using only local --kustomization-file without querying the cluster
  --ignore-paths*: string # Comma-separated or repeated paths to exclude during rendering
  --kustomization-file: path # Path to local Flux Kustomization YAML manifest file
  --local-sources*: [kind_ns_name: string "=" dir: directory] # Map Flux sources ('Kind/ns/name=dir') to local directories
  --path: directory # Path to the local manifests directory matching spec.path
  --recursive(-r) # Recursively build nested Flux Kustomizations
  --strict-substitute # Fail build if a postBuild substitution variable is undefined without a default
]

# Check prerequisites and Flux controller installation health on the target cluster
@example "Check pre-requisites before installing Flux" "flux check --pre"
export extern "flux check" [
  --components*: list<string@$FLUX_COMPONENTS> # Core Flux controllers to verify
  --components-extra*: list<string@$FLUX_COMPONENTS> # Extra Flux controllers to verify
  --poll-interval: string # Interval used when polling controller readiness (default '5s')
  --pre # Only check pre-installation Kubernetes cluster and kubectl version prerequisites
]

# Create or update Flux sources, reconcilers, secrets, and notification resources
export extern "flux create" []

# Create or update a Flux Alert resource
export extern "flux create alert" [
  name: string@flux-resources.name(kind: Alert) | string # Alert resource name
  ...flux-create-common-flags
  --event-severity: string@[info error] # Severity filter of events forwarded by this alert (default 'info')
  --event-source*: string # Flux event sources in 'Kind/name[.namespace]' format (e.g. 'Kustomization/*')
  --exclusion-list*: string # Regex patterns of event messages to suppress
  --inclusion-list*: string # Regex patterns of event messages to include
  --provider-ref: string@flux-resources.name(kind: Provider) | string # Name of the Alert Provider resource
  --summary: string # Short summary string attached to outgoing alert notifications (deprecated)
  --suspend # Create the Alert in a suspended state
]

# Create or update a Flux Alert Provider resource
export extern "flux create alert-provider" [
  name: string@flux-resources.name(kind: Provider) | string # Provider resource name
  ...flux-create-common-flags
  --address: string # Webhook URL, API endpoint, or server address
  --cert-secret-ref: string # Name of Secret containing TLS CA cert for custom webhook endpoints
  --channel: string # Chat channel, room, or project target
  --commit-status-expr: string # CEL expression computing custom commit status identifier
  --proxy: string # HTTP/HTTPS proxy URL for outgoing notifications
  --secret-ref: string # Name of Secret holding webhook URL or API token
  --service-account: string # ServiceAccount used for cloud workload identity authentication
  --type: string@$FLUX_PROVIDERS # Notification provider type (e.g. 'slack', 'github', 'pagerduty')
  --username: string # Bot username override for chat notifications
]

# Create or update a Flux HelmRelease resource
@example "Create a HelmRelease" "flux create helmrelease <release_name> --chart <chart_name> --source <HelmRepository_repository_name>"
export extern "flux create helmrelease(hr)" [
  name: string@flux-resources.name(kind: HelmRelease) | string # HelmRelease resource name
  ...flux-create-common-flags
  --chart: string # Helm chart name or path inside GitRepository/Bucket
  --chart-interval: string # Interval at which to check for new chart versions
  --chart-ref: string # Reference to an existing HelmChart or OCIRepository ('Kind/name[.namespace]')
  --chart-version: string # Helm chart version semver constraint (e.g. '>=1.0.0 <2.0.0')
  --crds: string@[Skip Create CreateReplace] # CRD upgrade policy ('Skip', 'Create', or 'CreateReplace')
  --create-target-namespace # Automatically create targetNamespace if missing during install
  --depends-on*: string # HelmRelease dependencies ('[namespace/]name') that must be Ready first
  --kubeconfig-secret-ref: string # Name of Secret containing kubeconfig for remote cluster deployment
  --reconcile-strategy: string@[ChartVersion Revision] # When HelmChart template rebuilds ('ChartVersion' or 'Revision')
  --release-name: string # Override the target Helm release name
  --service-account: string # ServiceAccount to impersonate when applying Helm resources
  --source: string # Source providing the chart ('HelmRepository/name', 'GitRepository/name', 'Bucket/name')
  --storage-namespace: string # Namespace used to store the Helm release Secret
  --suspend # Create the HelmRelease in a suspended state
  --target-namespace: string # Target namespace where chart resources will be installed
  --values*: path # Local YAML file(s) whose contents are embedded in spec.values
  --values-from*: string # ConfigMap or Secret references ('ConfigMap/name', 'Secret/name')
]

# Create or update Flux image automation resources
export extern "flux create image" []

# Create or update an ImagePolicy resource
export extern "flux create image policy" [
  name: string@flux-resources.name(kind: ImagePolicy) | string # ImagePolicy resource name
  ...flux-create-common-flags
  --filter-regex: string # Regular expression used to extract version substring from image tags
  --filter-regex-extract: string # Replacement capture pattern (e.g. '$1') for --filter-regex
  --image-ref: string@flux-resources.name(kind: ImageRepository) | string # Referenced ImageRepository name
  --select-alpha: string@[asc desc] # Alphabetical sorting policy ('asc' or 'desc')
  --select-numeric: string@[asc desc] # Numerical sorting policy ('asc' or 'desc')
  --select-semver: string # Semver range constraint (e.g. '1.2.x' or '>=1.0.0')
]

# Create or update an ImageRepository resource
export extern "flux create image repository" [
  name: string@flux-resources.name(kind: ImageRepository) | string # ImageRepository resource name
  ...flux-create-common-flags
  --cert-secret-ref: string # Name of TLS client/CA certificate Secret
  --exclusion-list*: string # Regex patterns of image tags to ignore during scanning
  --image: string # Container image repository without tag (e.g. 'ghcr.io/org/app')
  --insecure # Connect to container registry over plain HTTP
  --provider: string@$FLUX_OCI_PROVIDERS # Cloud registry authentication provider ('generic', 'aws', 'azure', 'gcp')
  --scan-timeout: string # Timeout for scanning registry tags
  --secret-ref: string # Name of docker-registry Secret for authentication
  --service-account: string # ServiceAccount with imagePullSecrets or workload identity
  --suspend # Create ImageRepository in a suspended state
]

# Create or update an ImageUpdateAutomation resource
export extern "flux create image update" [
  name: string@flux-resources.name(kind: ImageUpdateAutomation) | string # ImageUpdateAutomation resource name
  ...flux-create-common-flags
  --author-email: string # Git author email for automated image update commits
  --author-name: string # Git author name for automated image update commits
  --checkout-branch: string # Git branch to check out and scan for image setter markers
  --commit-template: string # Go template for formatting automated commit messages
  --git-repo-path: string # Relative path inside the Git repository to update
  --git-repo-ref: string@flux-resources.name(kind: GitRepository) | string # Referenced GitRepository name
  --push-branch: string # Target Git branch to push automated commits to
  --signing-key-secret-ref: string # Secret holding GPG signing key for automated commits
  --suspend # Create ImageUpdateAutomation in a suspended state
]

# Create or update a Flux Kustomization resource
@example "Create a Kustomization resource to sync a directory from a Git source" "flux create kustomization <kustomization_name> --source <source_name> --path <path_to_directory>"
export extern "flux create kustomization(ks)" [
  name: string@flux-resources.name(kind: Kustomization) | string # Kustomization resource name
  ...flux-create-common-flags
  --decryption-provider: string@[sops] # Secret decryption engine ('sops')
  --decryption-secret: string # Secret containing SOPS GPG/Age/Cloud decryption keys
  --depends-on*: string # Kustomizations ('[namespace/]name') that must be Ready before applying this one
  --force # Recreate immutable Kubernetes objects when strategic apply fails
  --health-check*: string # Workload health check target ('Kind/name.namespace')
  --health-check-timeout: string # Timeout waiting for health checks to become Ready
  --kubeconfig-secret-ref: string # Secret containing kubeconfig for remote cluster reconciliation
  --path: string # Path to the directory containing kustomization.yaml or manifests inside the source
  --prune # Enable garbage collection of removed Kubernetes objects
  --retry-interval: string # Interval before retrying a failed reconciliation
  --service-account: string # ServiceAccount to impersonate during reconciliation
  --source: string # Source reference ('[GitRepository|OCIRepository|Bucket]/name[.namespace]')
  --suspend # Create the Kustomization in a suspended state
  --target-namespace: string # Override namespace for all reconciled objects
  --validation: string@[none client server] # Validation mode (deprecated; server-side apply validates automatically)
  --wait # Wait for all applied resources to become Ready
]

# Create or update an OCIRepository source (shorthand alias for create source oci)
export extern "flux create oci" [
  name: string@flux-resources.name(kind: OCIRepository) | string # OCIRepository resource name
  ...flux-create-common-flags
  --cert-secret-ref: string # Name of Secret containing TLS certs for registry
  --ignore-paths*: string # Paths to exclude from pulled OCI artifact
  --insecure # Allow pulling from plain HTTP OCI registries
  --provider: string@$FLUX_OCI_PROVIDERS # Cloud OCI registry auth provider ('generic', 'aws', 'azure', 'gcp')
  --secret-ref: string # Name of docker-registry Secret for OCI authentication
  --service-account: string # ServiceAccount with imagePullSecrets or workload identity
  --tag: string # OCI image tag to track
  --tag-semver: string # Semver filter range across OCI tags
  --url: string # OCI repository URL ('oci://ghcr.io/org/manifests')
  --verify-issuer: string # OIDC issuer for Cosign keyless verification
  --verify-provider: string@[cosign notation] # OCI signature verification provider
  --verify-secret-ref: string # Secret holding Cosign public key or Notation trust policy
  --verify-subject: string # OIDC subject regex for Cosign keyless verification
]

# Create or update a Flux Receiver webhook resource
export extern "flux create receiver" [
  name: string@flux-resources.name(kind: Receiver) | string # Receiver resource name
  ...flux-create-common-flags
  --event*: string # Webhook event types to accept (e.g. 'push', 'ping', 'tag_push')
  --resource*: string # Flux resources to trigger reconciliation on ('Kind/name[.namespace]')
  --secret-ref: string # Secret containing the shared webhook HMAC token
  --suspend # Create Receiver in a suspended state
  --type: string@$FLUX_PROVIDERS # Webhook sender type (e.g. 'github', 'gitlab', 'harbor', 'dockerhub', 'generic-hmac')
]

# Create or update Kubernetes Secrets formatted for Flux controllers
export extern "flux create secret" []

# Create a Kubernetes Secret containing Git SSH or basic auth credentials
@example "Create a Secret to authenticate with a Git repository" 'flux create secret git <secret_name> --url <https_github_com_repository> --username "<username>" --password "<password>"'
export extern "flux create secret git" [
  name: string # Secret name to create
  ...flux-create-common-flags
  --bearer-token: string # Bearer token for Git HTTP authentication
  --ca-file: path # TLS CA bundle file for self-signed Git servers
  --password(-p): string # Password or personal access token for Git basic auth
  --private-key-file: path # Existing SSH private key file instead of generating a new keypair
  --ssh-ecdsa-curve: string@[p256 p384 p521] # Elliptic curve when generating ECDSA SSH keys
  --ssh-key-algorithm: string@[rsa ecdsa ed25519] # Key algorithm when generating SSH deploy keys
  --ssh-rsa-bits: int # RSA key size when generating RSA SSH deploy keys
  --url(-u): string # Git repository URL (used to scan SSH host keys or configure auth)
  --username: string # Username for Git HTTP basic auth
]

# Create a Kubernetes Secret containing GitHub App authentication credentials
export extern "flux create secret githubapp" [
  name: string # Secret name to create
  ...flux-create-common-flags
  --app-base-url: string # GitHub Enterprise API base URL
  --app-id: string # GitHub App ID
  --app-installation-id: string # GitHub App Installation ID
  --app-private-key: path # Path to GitHub App PEM private key file
]

# Create a Kubernetes Secret containing Helm repository basic auth and TLS credentials
export extern "flux create secret helm" [
  name: string # Secret name to create
  ...flux-create-common-flags
  --ca-file: path # Path to TLS CA bundle file
  --cert-file: path # Path to TLS client certificate file
  --key-file: path # Path to TLS client private key file
  --password(-p): string # Helm repository password
  --username(-u): string # Helm repository username
]

# Create a Kubernetes docker-registry Secret for OCIRepository or ImageRepository authentication
export extern "flux create secret oci" [
  name: string # Secret name to create
  ...flux-create-common-flags
  --password(-p): string # OCI registry password or token
  --url(-u): string # OCI registry hostname or address (e.g. 'ghcr.io')
  --username: string # OCI registry username
]

# Create a Kubernetes Secret containing HTTP/HTTPS proxy address credentials
export extern "flux create secret proxy" [
  name: string # Secret name to create
  ...flux-create-common-flags
  --address: string # Proxy URL ('http://user:pass@proxy:8080')
]

# Create a Kubernetes Secret containing TLS client certificates and CA bundle
export extern "flux create secret tls" [
  name: string # Secret name to create
  ...flux-create-common-flags
  --ca-crt-file: path # Path to TLS CA certificate PEM file
  --tls-crt-file: path # Path to TLS client certificate PEM file
  --tls-key-file: path # Path to TLS client private key PEM file
]

# Create a Kubernetes Secret containing a Receiver webhook token
export extern "flux create secret webhook" [
  name: string # Secret name to create
  ...flux-create-common-flags
  --token: string # Explicit webhook shared secret token (generates random token if omitted)
]

# Create or update Flux artifact sources
export extern "flux create source" []

# Create or update a Bucket source (S3, GCS, Azure Blob)
export extern "flux create source bucket" [
  name: string@flux-resources.name(kind: Bucket) | string # Bucket resource name
  ...flux-create-common-flags
  --bucket-name: string # Object storage bucket name
  --cert-secret-ref: string # Secret containing custom TLS CA cert for S3 endpoint
  --endpoint: string # Object storage API endpoint (e.g. 's3.amazonaws.com')
  --ignore-paths*: string # Paths to exclude from fetched bucket contents
  --insecure # Connect to bucket endpoint over plain HTTP
  --prefix: string # Directory prefix within the bucket
  --provider: string@[generic aws gcp azure] # Cloud object storage provider ('generic', 'aws', 'gcp', 'azure')
  --proxy-secret-ref: string # Secret holding HTTP/HTTPS proxy configuration
  --region: string # Bucket cloud region
  --secret-ref: string # Secret holding static access key and secret key
  --sts-endpoint: string # STS endpoint for workload identity token exchange
]

# Create or update a HelmChart source
export extern "flux create source chart" [
  name: string@flux-resources.name(kind: HelmChart) | string # HelmChart resource name
  ...flux-create-common-flags
  --chart: string # Chart name or relative path within the source
  --chart-version: string # Semver chart version constraint
  --reconcile-strategy: string@[ChartVersion Revision] # Chart packaging trigger strategy
  --source: string # Source reference ('HelmRepository/name', 'GitRepository/name', 'Bucket/name')
  --values-files*: string # Values file paths inside the chart to merge during packaging
  --verify-provider: string@[cosign] # Chart signature verification provider
  --verify-secret-ref: string # Secret containing public key for chart verification
]

# Create or update a GitRepository source
@example "Create a GitRepository source" "flux create source git <source_name> --url <https_github_com_repository> --branch <branch_name>"
export extern "flux create source git" [
  name: string@flux-resources.name(kind: GitRepository) | string # GitRepository resource name
  ...flux-create-common-flags
  --branch: string # Git branch to track
  --commit: string # Specific Git commit SHA to pin
  --ignore-paths*: string # Newline/comma-separated gitignore patterns to exclude from artifact
  --proxy-secret-ref: string # Secret holding HTTP/HTTPS proxy settings
  --recurse-submodules # Initialize and fetch Git submodules recursively
  --ref-name: string # Explicit Git ref (e.g. 'refs/heads/main' or 'refs/pull/1/head')
  --secret-ref: string # Name of Secret containing SSH key, basic auth, or GitHub App credentials
  --silent(-s) # Skip interactive SSH host key confirmation
  --tag: string # Specific Git tag to track
  --tag-semver: string # Semver range across Git tags (e.g. '>=1.0.0 <2.0.0')
  --url: string # Git repository URL ('https://...' or 'ssh://...')
  --verify-mode: string@[head tag TagAndHead] # OpenPGP commit/tag signature verification mode
  --verify-secret-ref: string # Secret containing GPG public keys for verification
]

# Create or update a HelmRepository source
export extern "flux create source helm" [
  name: string@flux-resources.name(kind: HelmRepository) | string # HelmRepository resource name
  ...flux-create-common-flags
  --cert-secret-ref: string # Secret containing TLS client/CA certificates
  --insecure # Allow plain HTTP OCI Helm repository connections
  --pass-credentials # Pass repository credentials to chart download hosts on different domains
  --password(-p): string # Inline password to generate an accompanying auth Secret
  --provider: string@$FLUX_OCI_PROVIDERS # Cloud OCI auth provider when repository URL is 'oci://...'
  --secret-ref: string # Existing Secret containing repository credentials
  --type: string@[default oci] # HelmRepository protocol type ('default' index.yaml or 'oci')
  --url: string # Helm repository URL ('https://...' or 'oci://...')
  --username(-u): string # Inline username to generate an accompanying auth Secret
]

# Create or update an OCIRepository source
export extern "flux create source oci" [
  name: string@flux-resources.name(kind: OCIRepository) | string # OCIRepository resource name
  ...flux-create-common-flags
  --cert-secret-ref: string # Secret containing TLS certificates for registry
  --ignore-paths*: string # Paths to exclude from pulled OCI artifact
  --insecure # Allow pulling from plain HTTP OCI registries
  --layer-media-type: string # Specific OCI layer mediaType to extract
  --layer-operation: string@[extract copy] # How to unpack the selected OCI layer ('extract' or 'copy')
  --provider: string@$FLUX_OCI_PROVIDERS # Cloud OCI auth provider ('generic', 'aws', 'azure', 'gcp')
  --proxy-secret-ref: string # Secret holding HTTP/HTTPS proxy settings
  --secret-ref: string # Name of docker-registry Secret for authentication
  --service-account: string # ServiceAccount with imagePullSecrets or workload identity
  --tag: string # OCI image tag to track
  --tag-semver: string # Semver filter range across OCI tags
  --url: string # OCI repository URL ('oci://ghcr.io/org/manifests')
  --verify-issuer: string # OIDC issuer for Cosign keyless verification
  --verify-provider: string@[cosign notation] # OCI signature verification provider
  --verify-secret-ref: string # Secret holding Cosign public key or Notation trust policy
  --verify-subject: string # OIDC subject regex for Cosign keyless verification
]

# Create or update multi-tenancy Namespace, ServiceAccount, and RoleBinding manifests
export extern "flux create tenant" [
  name: string # Tenant name
  --cluster-role: string # ClusterRole bound inside tenant namespaces (default 'cluster-admin')
  --export # Export tenant RBAC manifests in YAML format to stdout
  --label*: [key: string "=" value: text] # Labels applied to generated tenant resources
  --with-namespace*: string # Tenant Kubernetes namespace(s) to create and bind
]

# Delete Flux resources from the cluster
export extern "flux delete" []

# Delete an Alert resource
export extern "flux delete alert" [
  name: string@flux-resources.name(kind: Alert) | string # Alert name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete an Alert Provider resource
export extern "flux delete alert-provider" [
  name: string@flux-resources.name(kind: Provider) | string # Alert Provider name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete a HelmRelease resource
@example "Delete a HelmRelease" "flux delete helmrelease <release_name>"
export extern "flux delete helmrelease(hr)" [
  name: string@flux-resources.name(kind: HelmRelease) | string # HelmRelease name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete Flux image automation resources
export extern "flux delete image" []

# Delete an ImagePolicy resource
export extern "flux delete image policy" [
  name: string@flux-resources.name(kind: ImagePolicy) | string # ImagePolicy name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete an ImageRepository resource
export extern "flux delete image repository" [
  name: string@flux-resources.name(kind: ImageRepository) | string # ImageRepository name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete an ImageUpdateAutomation resource
export extern "flux delete image update" [
  name: string@flux-resources.name(kind: ImageUpdateAutomation) | string # ImageUpdateAutomation name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete a Flux Kustomization resource
@example "Delete a Kustomization" "flux delete kustomization <kustomization_name>"
@example "Delete a Kustomization without asking for confirmation" "flux delete kustomization <kustomization_name> -s"
export extern "flux delete kustomization(ks)" [
  name: string@flux-resources.name(kind: Kustomization) | string # Kustomization name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete a Receiver resource
export extern "flux delete receiver" [
  name: string@flux-resources.name(kind: Receiver) | string # Receiver name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete Flux source resources
export extern "flux delete source" []

# Delete a Bucket source
export extern "flux delete source bucket" [
  name: string@flux-resources.name(kind: Bucket) | string # Bucket name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete a HelmChart source
export extern "flux delete source chart" [
  name: string@flux-resources.name(kind: HelmChart) | string # HelmChart name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete a GitRepository source
@example "Delete a GitRepository source" "flux delete source git <source_name>"
export extern "flux delete source git" [
  name: string@flux-resources.name(kind: GitRepository) | string # GitRepository name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete a HelmRepository source
@example "Delete a HelmRepository source" "flux delete source helm <source_name>"
export extern "flux delete source helm" [
  name: string@flux-resources.name(kind: HelmRepository) | string # HelmRepository name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Delete an OCIRepository source
export extern "flux delete source oci" [
  name: string@flux-resources.name(kind: OCIRepository) | string # OCIRepository name to delete
  --silent(-s) # Delete resource without prompting for confirmation
]

# Diff local manifests against remote OCI artifacts or live cluster Flux Kustomizations
export extern "flux diff" []

# Diff a remote OCI artifact against a local directory of Kubernetes manifests
export extern "flux diff artifact" [
  oci_url: string # Remote OCI artifact URL ('oci://registry/org/repo:tag')
  ...flux-oci-flags
  --exclude*: string # Glob patterns of local files to exclude from comparison
  --path: path # Local directory or file path to compare against the remote artifact
]

# Diff a local directory against a live cluster Flux Kustomization via server-side dry-run
export extern "flux diff kustomization(ks)" [
  name: string@flux-resources.name(kind: Kustomization) | string # Flux Kustomization name on the cluster
  --ignore-paths*: string # Paths to exclude from diff evaluation
  --kustomization-file: path # Local Flux Kustomization YAML manifest override
  --local-sources*: [kind_ns_name: string "=" dir: directory] # Map Flux sources to local directories
  --path: directory # Path to the local manifests directory
  --progress-bar # Show interactive progress bar while dry-running resources (default true)
  --recursive(-r) # Recursively diff nested Flux Kustomizations
  --strict-substitute # Fail diff if a postBuild substitution variable lacks a value
]

# Display Kubernetes events emitted for Flux resources
export extern "flux events" [
  --all-namespaces(-A) # List Flux events across all namespaces
  --for: string # Filter events for a specific Flux object ('Kind/name')
  --types: string # Comma-separated event types to display (e.g. 'Normal,Warning')
  --watch(-w) # Stream new Flux events in real time
]

# Export existing cluster Flux resources in clean YAML format
export extern "flux export" []

# Export Alert resource(s) as YAML
export extern "flux export alert" [
  name?: string@flux-resources.name(kind: Alert) | string # Alert name (or --all)
  --all # Export all Alert resources in the namespace
  --show-credentials # Include referenced credential Secrets
]

# Export Alert Provider resource(s) as YAML
export extern "flux export alert-provider" [
  name?: string@flux-resources.name(kind: Provider) | string # Alert Provider name (or --all)
  --all # Export all Alert Provider resources in the namespace
  --show-credentials # Include referenced credential Secrets
]

# Export HelmRelease resource(s) as YAML
@example "Export a HelmRelease" "flux export helmrelease <release_name>"
export extern "flux export helmrelease(hr)" [
  name?: string@flux-resources.name(kind: HelmRelease) | string # HelmRelease name (or --all)
  --all # Export all HelmRelease resources in the namespace
]

# Export Flux image automation resources as YAML
export extern "flux export image" []

# Export ImagePolicy resource(s) as YAML
export extern "flux export image policy" [
  name?: string@flux-resources.name(kind: ImagePolicy) | string # ImagePolicy name (or --all)
  --all # Export all ImagePolicy resources
]

# Export ImageRepository resource(s) as YAML
export extern "flux export image repository" [
  name?: string@flux-resources.name(kind: ImageRepository) | string # ImageRepository name (or --all)
  --all # Export all ImageRepository resources
  --show-credentials # Include referenced registry Secrets
]

# Export ImageUpdateAutomation resource(s) as YAML
export extern "flux export image update" [
  name?: string@flux-resources.name(kind: ImageUpdateAutomation) | string # ImageUpdateAutomation name (or --all)
  --all # Export all ImageUpdateAutomation resources
]

# Export Flux Kustomization resource(s) as YAML
@example "Export a Kustomization" "flux export kustomization <kustomization_name>"
@example "Export all Kustomization resources and save them to a file" "flux export kustomization --all o> <path_to_kustomizations_yaml>"
export extern "flux export kustomization(ks)" [
  name?: string@flux-resources.name(kind: Kustomization) | string # Kustomization name (or --all)
  --all # Export all Kustomization resources in the namespace
]

# Export Receiver resource(s) as YAML
export extern "flux export receiver" [
  name?: string@flux-resources.name(kind: Receiver) | string # Receiver name (or --all)
  --all # Export all Receiver resources in the namespace
  --show-credentials # Include referenced webhook Secrets
]

# Export Flux source resources as YAML
export extern "flux export source" []

# Export Bucket source(s) as YAML
export extern "flux export source bucket" [
  name?: string@flux-resources.name(kind: Bucket) | string # Bucket name (or --all)
  --all # Export all Bucket sources
  --show-credentials # Include referenced bucket credential Secrets
]

# Export HelmChart source(s) as YAML
export extern "flux export source chart" [
  name?: string@flux-resources.name(kind: HelmChart) | string # HelmChart name (or --all)
  --all # Export all HelmChart sources
]

# Export GitRepository source(s) as YAML
@example "Export a GitRepository source including credentials" "flux export source git <source_name> --with-credentials"
@example "Export all GitRepository sources" "flux export source git --all"
export extern "flux export source git" [
  name?: string@flux-resources.name(kind: GitRepository) | string # GitRepository name (or --all)
  --all # Export all GitRepository sources
  --show-credentials # Include referenced Git credential Secrets
]

# Export HelmRepository source(s) as YAML
export extern "flux export source helm" [
  name?: string@flux-resources.name(kind: HelmRepository) | string # HelmRepository name (or --all)
  --all # Export all HelmRepository sources
  --show-credentials # Include referenced Helm credential Secrets
]

# Export OCIRepository source(s) as YAML
export extern "flux export source oci" [
  name?: string@flux-resources.name(kind: OCIRepository) | string # OCIRepository name (or --all)
  --all # Export all OCIRepository sources
  --show-credentials # Include referenced OCI credential Secrets
]

# Get the reconciliation status of Flux resources
export extern "flux get" []

# Get status of all Flux resources
@example "List all resources and statuses across all namespaces" "flux get all -A"
export extern "flux get all" [
  ...flux-get-flags
]

# Get status of Alert Provider resources
export extern "flux get alert-providers" [
  ...names: string@flux-resources.name(kind: Provider) | string # Optional Provider name(s)
  ...flux-get-flags
]

# Get status of Alert resources
export extern "flux get alerts" [
  ...names: string@flux-resources.name(kind: Alert) | string # Optional Alert name(s)
  ...flux-get-flags
]

# Get status of HelmRelease resources
export extern "flux get helmreleases(hr)" [
  ...names: string@flux-resources.name(kind: HelmRelease) | string # Optional HelmRelease name(s)
  ...flux-get-flags
]

# Get status of Flux image automation resources
export extern "flux get images" []

# Get status of all Flux image automation resources
export extern "flux get images all" [
  ...flux-get-flags
]

# Get status of ImagePolicy resources
export extern "flux get images policy" [
  ...names: string@flux-resources.name(kind: ImagePolicy) | string # Optional ImagePolicy name(s)
  ...flux-get-flags
]

# Get status of ImageRepository resources
export extern "flux get images repository" [
  ...names: string@flux-resources.name(kind: ImageRepository) | string # Optional ImageRepository name(s)
  ...flux-get-flags
]

# Get status of ImageUpdateAutomation resources
export extern "flux get images update" [
  ...names: string@flux-resources.name(kind: ImageUpdateAutomation) | string # Optional ImageUpdateAutomation name(s)
  ...flux-get-flags
]

# Get status of Flux Kustomization resources
@example "List all Kustomizations with source information" "flux get kustomizations --show-source"
@example "Watch Kustomizations for changes" "flux get kustomizations -w"
export extern "flux get kustomizations(ks)" [
  ...names: string@flux-resources.name(kind: Kustomization) | string # Optional Kustomization name(s)
  ...flux-get-flags
]

# Get status of Receiver resources
export extern "flux get receivers" [
  ...names: string@flux-resources.name(kind: Receiver) | string # Optional Receiver name(s)
  ...flux-get-flags
]

# Get status of Flux source resources
export extern "flux get sources" []

# Get status of all Flux sources
export extern "flux get sources all" [
  ...flux-get-flags
]

# Get status of Bucket sources
export extern "flux get sources bucket" [
  ...names: string@flux-resources.name(kind: Bucket) | string # Optional Bucket name(s)
  ...flux-get-flags
]

# Get status of HelmChart sources
export extern "flux get sources chart" [
  ...names: string@flux-resources.name(kind: HelmChart) | string # Optional HelmChart name(s)
  ...flux-get-flags
]

# Get status of GitRepository sources
export extern "flux get sources git" [
  ...names: string@flux-resources.name(kind: GitRepository) | string # Optional GitRepository name(s)
  ...flux-get-flags
]

# Get status of HelmRepository sources
export extern "flux get sources helm" [
  ...names: string@flux-resources.name(kind: HelmRepository) | string # Optional HelmRepository name(s)
  ...flux-get-flags
]

# Get status of OCIRepository sources
export extern "flux get sources oci" [
  ...names: string@flux-resources.name(kind: OCIRepository) | string # Optional OCIRepository name(s)
  ...flux-get-flags
]

# Install or upgrade Flux controllers directly on the cluster (or export manifests with --export)
export extern "flux install" [
  --cluster-domain: string # Internal Kubernetes cluster domain (default 'cluster.local')
  --components*: list<string@$FLUX_COMPONENTS> # Core Flux controllers to install
  --components-extra*: list<string@$FLUX_COMPONENTS> # Extra Flux controllers to install
  --export # Write the install manifests in YAML format to stdout instead of applying
  --image-pull-secret: string # Kubernetes Secret name used for pulling Flux controller images
  --log-level: string@$FLUX_LOG_LEVELS # Controller log verbosity ('info', 'debug', 'error')
  --network-policy # Install NetworkPolicy manifests isolating Flux controllers (default true)
  --registry: string # Container registry hosting Flux controller images (default 'ghcr.io/fluxcd')
  --registry-creds: string # Registry credentials ('user:password') to create image pull Secret
  --toleration-keys*: string # Taint keys Flux controller Pods should tolerate
  --version(-v): string # Flux version to install (e.g. 'v2.4.0' or 'latest')
  --watch-all-namespaces # Allow controllers to watch Flux resources across all namespaces
]

# Display formatted logs from Flux controllers
export extern "flux logs" [
  --all-namespaces(-A) # Filter logs for objects across all namespaces
  --flux-namespace: string # Namespace where Flux controller Pods run (default 'flux-system')
  --follow(-f) # Stream live controller logs
  --kind: string # Filter logs for a specific Flux resource Kind (e.g. Kustomization, HelmRelease)
  --level: string@$FLUX_LOG_LEVELS # Filter controller logs by severity level ('info', 'debug', 'error')
  --name: string # Filter logs for a specific Flux resource name
  --since: string # Only return logs newer than a relative duration (e.g. '5m', '1h')
  --tail: int # Number of recent log lines to display per controller Pod (default -1)
]

# Pull Flux OCI artifacts from a container registry
export extern "flux pull" []

# Pull an OCI artifact created by Flux and extract manifests to disk
export extern "flux pull artifact" [
  oci_url: string # Remote OCI artifact URL ('oci://registry/org/repo:tag')
  ...flux-oci-flags
  --output(-o): directory # Directory where pulled manifests will be extracted
]

# Push Flux OCI artifacts to a container registry
export extern "flux push" []

# Package and push local Kubernetes manifests as an OCI artifact
export extern "flux push artifact" [
  oci_url: string # Target OCI artifact URL ('oci://registry/org/repo:tag')
  ...flux-oci-flags
  --annotations(-a)*: [key: string "=" value: text] # Set custom OCI manifest annotations ('key=value')
  --debug # Dump OCI registry HTTP request/response diagnostics
  --exclude*: string # Glob patterns of local files to exclude from the pushed artifact
  --output(-o): string@$FLUX_OUTPUT_FORMATS # Format in which to print pushed digest details
  --path(-p): path # Path to directory or manifest file to package and push
  --revision: string # Source Git revision metadata (e.g. 'main@sha1:abcdef')
  --source: string # Source Git repository URL metadata
]

# Trigger immediate reconciliation of a Flux resource
export extern "flux reconcile" []

# Trigger reconciliation of an Alert resource
export extern "flux reconcile alert" [
  name: string@flux-resources.name(kind: Alert) | string # Alert name to reconcile
]

# Trigger reconciliation of an Alert Provider resource
export extern "flux reconcile alert-provider" [
  name: string@flux-resources.name(kind: Provider) | string # Alert Provider name to reconcile
]

# Trigger reconciliation of a HelmRelease resource
@example "Trigger reconciliation of a HelmRelease" "flux reconcile helmrelease <release_name>"
@example "Trigger reconciliation of a HelmRelease and its source" "flux reconcile helmrelease <release_name> --with-source"
export extern "flux reconcile helmrelease(hr)" [
  name: string@flux-resources.name(kind: HelmRelease) | string # HelmRelease name to reconcile
  --force # Force a one-off Helm upgrade even when chart and values are unchanged
  --reset # Reset HelmRelease failure retry counters before reconciling
  --with-source # Reconcile the referenced chart source before reconciling the HelmRelease
]

# Trigger reconciliation of Flux image automation resources
export extern "flux reconcile image" []

# Trigger scan of an ImageRepository resource
export extern "flux reconcile image repository" [
  name: string@flux-resources.name(kind: ImageRepository) | string # ImageRepository name to scan
]

# Trigger run of an ImageUpdateAutomation resource
export extern "flux reconcile image update" [
  name: string@flux-resources.name(kind: ImageUpdateAutomation) | string # ImageUpdateAutomation name to run
]

# Trigger reconciliation of a Flux Kustomization resource
@example "Trigger reconciliation of a Kustomization" "flux reconcile kustomization <kustomization_name>"
@example "Trigger reconciliation of a Kustomization and its source" "flux reconcile kustomization <kustomization_name> --with-source"
@example "Trigger a reconciliation for a specific Kustomization and apply changes from source" "flux reconcile kustomization <name> --with-source"
export extern "flux reconcile kustomization(ks)" [
  name: string@flux-resources.name(kind: Kustomization) | string # Kustomization name to reconcile
  --with-source # Reconcile the referenced GitRepository/OCIRepository/Bucket source first
]

# Trigger reconciliation of a Receiver resource
export extern "flux reconcile receiver" [
  name: string@flux-resources.name(kind: Receiver) | string # Receiver name to reconcile
]

# Trigger reconciliation of Flux sources
export extern "flux reconcile source" []

# Trigger reconciliation of a Bucket source
export extern "flux reconcile source bucket" [
  name: string@flux-resources.name(kind: Bucket) | string # Bucket name to reconcile
]

# Trigger reconciliation of a HelmChart source
export extern "flux reconcile source chart" [
  name: string@flux-resources.name(kind: HelmChart) | string # HelmChart name to reconcile
  --with-source # Reconcile the upstream repository source first
]

# Trigger reconciliation of a GitRepository source
@example "Trigger reconciliation of a GitRepository source" "flux reconcile source git <source_name>"
export extern "flux reconcile source git" [
  name: string@flux-resources.name(kind: GitRepository) | string # GitRepository name to reconcile
]

# Trigger reconciliation of a HelmRepository source
export extern "flux reconcile source helm" [
  name: string@flux-resources.name(kind: HelmRepository) | string # HelmRepository name to reconcile
]

# Trigger reconciliation of an OCIRepository source
export extern "flux reconcile source oci" [
  name: string@flux-resources.name(kind: OCIRepository) | string # OCIRepository name to reconcile
]

# Resume suspended Flux resources so automated reconciliation continues
export extern "flux resume" []

# Resume a suspended Alert
export extern "flux resume alert" [
  ...names: string@flux-resources.name(kind: Alert) | string # Alert name(s) to resume
  --all # Resume all Alerts in the namespace
]

# Resume a suspended HelmRelease
@example "Resume reconciliation for a HelmRelease" "flux resume helmrelease <release_name>"
export extern "flux resume helmrelease(hr)" [
  ...names: string@flux-resources.name(kind: HelmRelease) | string # HelmRelease name(s) to resume
  --all # Resume all HelmReleases in the namespace
]

# Resume suspended Flux image automation resources
export extern "flux resume image" []

# Resume a suspended ImageRepository
export extern "flux resume image repository" [
  ...names: string@flux-resources.name(kind: ImageRepository) | string # ImageRepository name(s) to resume
  --all # Resume all ImageRepositories in the namespace
]

# Resume a suspended ImageUpdateAutomation
@example "Resume reconciliation for an ImageUpdateAutomation resource" "flux resume image update <automation_name>"
export extern "flux resume image update" [
  ...names: string@flux-resources.name(kind: ImageUpdateAutomation) | string # ImageUpdateAutomation name(s) to resume
  --all # Resume all ImageUpdateAutomations in the namespace
]

# Resume a suspended Flux Kustomization
@example "Resume reconciliation for a Kustomization" "flux resume kustomization <kustomization_name>"
@example "Resume reconciliation for all Kustomizations in a namespace" "flux resume kustomization --all"
@example "Resume reconciliation for a Kustomization" "flux resume kustomization <name>"
export extern "flux resume kustomization(ks)" [
  ...names: string@flux-resources.name(kind: Kustomization) | string # Kustomization name(s) to resume
  --all # Resume all Kustomizations in the namespace
]

# Resume a suspended Receiver
export extern "flux resume receiver" [
  ...names: string@flux-resources.name(kind: Receiver) | string # Receiver name(s) to resume
  --all # Resume all Receivers in the namespace
]

# Resume suspended Flux sources
export extern "flux resume source" []

# Resume a suspended Bucket source
export extern "flux resume source bucket" [
  ...names: string@flux-resources.name(kind: Bucket) | string # Bucket name(s) to resume
  --all # Resume all Bucket sources
]

# Resume a suspended HelmChart source
export extern "flux resume source chart" [
  ...names: string@flux-resources.name(kind: HelmChart) | string # HelmChart name(s) to resume
  --all # Resume all HelmChart sources
]

# Resume a suspended GitRepository source
@example "Resume reconciliation for a GitRepository source" "flux resume source git <source_name>"
export extern "flux resume source git" [
  ...names: string@flux-resources.name(kind: GitRepository) | string # GitRepository name(s) to resume
  --all # Resume all GitRepository sources
]

# Resume a suspended HelmRepository source
export extern "flux resume source helm" [
  ...names: string@flux-resources.name(kind: HelmRepository) | string # HelmRepository name(s) to resume
  --all # Resume all HelmRepository sources
]

# Resume a suspended OCIRepository source
export extern "flux resume source oci" [
  ...names: string@flux-resources.name(kind: OCIRepository) | string # OCIRepository name(s) to resume
  --all # Resume all OCIRepository sources
]

# Suspend automated reconciliation of Flux resources
export extern "flux suspend" []

# Suspend an Alert
export extern "flux suspend alert" [
  ...names: string@flux-resources.name(kind: Alert) | string # Alert name(s) to suspend
  --all # Suspend all Alerts in the namespace
]

# Suspend a HelmRelease
@example "Suspend reconciliation for a HelmRelease" "flux suspend helmrelease <release_name>"
export extern "flux suspend helmrelease(hr)" [
  ...names: string@flux-resources.name(kind: HelmRelease) | string # HelmRelease name(s) to suspend
  --all # Suspend all HelmReleases in the namespace
]

# Suspend Flux image automation resources
export extern "flux suspend image" []

# Suspend an ImageRepository
export extern "flux suspend image repository" [
  ...names: string@flux-resources.name(kind: ImageRepository) | string # ImageRepository name(s) to suspend
  --all # Suspend all ImageRepositories in the namespace
]

# Suspend an ImageUpdateAutomation
@example "Suspend reconciliation for an ImageUpdateAutomation resource" "flux suspend image update <automation_name>"
export extern "flux suspend image update" [
  ...names: string@flux-resources.name(kind: ImageUpdateAutomation) | string # ImageUpdateAutomation name(s) to suspend
  --all # Suspend all ImageUpdateAutomations in the namespace
]

# Suspend a Flux Kustomization
@example "Suspend reconciliation for a Kustomization" "flux suspend kustomization <kustomization_name>"
@example "Suspend reconciliation for all Kustomizations in a namespace" "flux suspend kustomization --all"
@example "Suspend reconciliation for a Kustomization" "flux suspend kustomization <name>"
export extern "flux suspend kustomization(ks)" [
  ...names: string@flux-resources.name(kind: Kustomization) | string # Kustomization name(s) to suspend
  --all # Suspend all Kustomizations in the namespace
]

# Suspend a Receiver
export extern "flux suspend receiver" [
  ...names: string@flux-resources.name(kind: Receiver) | string # Receiver name(s) to suspend
  --all # Suspend all Receivers in the namespace
]

# Suspend Flux sources
export extern "flux suspend source" []

# Suspend a Bucket source
export extern "flux suspend source bucket" [
  ...names: string@flux-resources.name(kind: Bucket) | string # Bucket name(s) to suspend
  --all # Suspend all Bucket sources
]

# Suspend a HelmChart source
export extern "flux suspend source chart" [
  ...names: string@flux-resources.name(kind: HelmChart) | string # HelmChart name(s) to suspend
  --all # Suspend all HelmChart sources
]

# Suspend a GitRepository source
@example "Suspend reconciliation for a GitRepository source" "flux suspend source git <source_name>"
export extern "flux suspend source git" [
  ...names: string@flux-resources.name(kind: GitRepository) | string # GitRepository name(s) to suspend
  --all # Suspend all GitRepository sources
]

# Suspend a HelmRepository source
export extern "flux suspend source helm" [
  ...names: string@flux-resources.name(kind: HelmRepository) | string # HelmRepository name(s) to suspend
  --all # Suspend all HelmRepository sources
]

# Suspend an OCIRepository source
export extern "flux suspend source oci" [
  ...names: string@flux-resources.name(kind: OCIRepository) | string # OCIRepository name(s) to suspend
  --all # Suspend all OCIRepository sources
]

# Display summary reconciliation statistics and resource usage of Flux controllers
export extern "flux stats" [
  --all-namespaces(-A) # Gather statistics for Flux resources across all namespaces
]

# Tag Flux OCI artifacts in a container registry
export extern "flux tag" []

# Tag an existing remote Flux OCI artifact with one or more new tags
export extern "flux tag artifact" [
  oci_url: string # Existing OCI artifact URL ('oci://registry/org/repo:tag' or '@sha256:...')
  ...flux-oci-flags
  --tag*: string # New tag name(s) to apply to the OCI artifact
]

# List Flux OCI artifacts stored in a container registry
export extern "flux list(List)" []

# List tags and revision metadata of Flux OCI artifacts in a remote repository
export extern "flux list artifacts(artifact)" [
  oci_url: string # OCI repository URL ('oci://registry/org/repo')
  ...flux-oci-flags
  --omit-header # Omit table header row from output
]

# Trace how a Kubernetes cluster object is managed by Flux Kustomization/HelmRelease and Git/OCI source
export extern "flux trace" [
  ...objects: string # Object name(s) or '<kind>/<name>' (e.g. 'deployment/podinfo')
  --api-version: string # Kubernetes resource apiVersion (e.g. 'apps/v1')
  --kind: string # Kubernetes resource Kind when object names omit '<kind>/'
]

# Print tree of Kubernetes objects managed by a Flux resource or packaged in an OCI artifact
export extern "flux tree" []

# Print Kubernetes objects packaged inside a remote Flux OCI artifact
export extern "flux tree artifact" [
  oci_url: string # Remote OCI artifact URL ('oci://registry/org/repo:tag')
  ...flux-oci-flags
]

# Print tree of Kubernetes objects reconciled by a cluster Flux Kustomization
export extern "flux tree kustomization(ks)" [
  name: string@flux-resources.name(kind: Kustomization) | string # Flux Kustomization name
  --compact # Exclude nested Flux Kustomizations from output tree
]

# Uninstall Flux controllers and CRDs from the cluster
@example "Uninstall Flux without asking for confirmation" "flux uninstall -s"
@example "Uninstall Flux from a specific namespace" "flux uninstall -n <namespace>"
@example "Uninstall Flux but keep the namespace" "flux uninstall --keep-namespace"
@example "Simulate uninstalling Flux" "flux uninstall --dry-run"
export extern "flux uninstall" [
  --dry-run # Only print the Kubernetes objects that would be uninstalled
  --keep-namespace # Skip deleting the Flux installation namespace
  --silent(-s) # Delete Flux components and CRDs without prompting for confirmation
]

# Print Flux CLI and cluster controller version information
export extern "flux version" [
  --client # Print client version only without connecting to Kubernetes
  --output(-o): string@$FLUX_OUTPUT_FORMATS # Output format ('json' or 'yaml')
]

# Substitute environment variables in stdin YAML/text using Flux postBuild substitution syntax
export extern "flux envsubst" [
  --strict # Fail with error if any referenced variable is unset and defines no default
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
