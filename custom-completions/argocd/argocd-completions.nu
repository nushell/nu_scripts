# Completions for Argo CD declarative GitOps continuous delivery CLI

const ARGOCD_LOG_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    text: "Human-readable structured text log lines"
    json: "JSON structured log lines"
  }
}

const ARGOCD_LOG_LEVELS = {
  options: {case_sensitive: false}
  completions: {
    debug: "Verbose debug level logging"
    info: "Informational level logging"
    warn: "Warning level logging"
    error: "Error level logging"
  }
}

const ARGOCD_OUTPUT_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    yaml: "YAML output"
    json: "JSON output"
    wide: "Extended tabular output"
    short: "Compact summary output"
  }
}

const ARGOCD_APP_OUTPUT_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    wide: "Extended tabular output"
    name: "Application names only"
    json: "JSON output"
    yaml: "YAML output"
    tree: "Resource hierarchy tree output"
  }
}

const ARGOCD_LIST_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    wide: "Extended tabular output"
    name: "Resource names or IDs only"
    json: "JSON output"
    yaml: "YAML output"
  }
}

const ARGOCD_PATCH_TYPES = {
  json: "RFC 6902 JSON Patch ('application/json-patch+json')"
  merge: "RFC 7396 JSON Merge Patch ('application/merge-patch+json')"
  strategic: "Kubernetes Strategic Merge Patch"
}

const ARGOCD_PROPAGATION_POLICIES = {
  options: {case_sensitive: false}
  completions: {
    foreground: "Block parent deletion until dependents are removed"
    background: "Delete parent immediately and garbage-collect dependents in background"
    orphan: "Leave dependent cluster resources orphaned"
  }
}

const ARGOCD_SYNC_POLICIES = {
  options: {case_sensitive: false}
  completions: {
    none: "Disable automated sync"
    automated: "Enable automated GitOps synchronization"
    auto: "Alias for automated GitOps synchronization"
  }
}

def argocd-config-paths [cfg_param: any, buf: string]: nothing -> list<string> {
  let explicit = if ($cfg_param != null) and (($cfg_param | into string | str trim) != "") {
    [$cfg_param | into string]
  } else {
    let toks = ($buf | str trim | split row -r '\s+' | where {|_w| $_w != "" })
    let n = ($toks | length)
    mut found = []
    mut i = 0
    while $i < $n {
      let t = ($toks | get $i)
      if ($t == "--config") and (($i + 1) < $n) {
        $found = ($found | append ($toks | get ($i + 1)))
        $i = $i + 2
      } else if ($t | str starts-with "--config=") {
        $found = ($found | append ($t | str replace "--config=" ""))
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
    let env_cfg = ($env | get -o ARGOCD_CONFIG | default "" | into string)
    let home_dir = ($env | get -o HOME | default ($nu | get -o home-dir | default ""))
    let candidates = (
      (if ($env_cfg | is-not-empty) { [$env_cfg] } else { [] })
      | append ["argocd-config"]
      | append (if ($home_dir | is-not-empty) {
        [
          ($home_dir | path join ".config" "argocd" "config")
          ($home_dir | path join ".argocd" "config")
        ]
      } else { [] })
    )
    $candidates | where {|p| $p | path exists } | uniq
  }
}

# Discover Argo CD contexts from --config, $ARGOCD_CONFIG, or ~/.config/argocd/config
@refresh --watch [argocd-config ~/.config/argocd/config ~/.argocd/config]
def argocd-contexts [--config: string, buffer?: string]: nothing -> table<value: string, description: string> {
  let files = (argocd-config-paths $config ($buffer | default ""))
  $files | each {|f|
    try {
      let doc = (open --raw $f | from yaml)
      let current = ($doc | get -o "current-context" | default "" | into string)
      let ctxs = ($doc | get -o contexts | default [])
      if (($ctxs | describe) =~ '^(list|table)') {
        $ctxs | each {|c|
          let cname = ($c | get -o name | default "" | into string)
          let srv = ($c | get -o server | default "" | into string)
          let usr = ($c | get -o user | default "" | into string)
          if ($cname | is-not-empty) {
            let cur_tag = if $cname == $current { " (current)" } else { "" }
            {value: $cname, description: $"server=($srv), user=($usr)($cur_tag)"}
          } else {
            null
          }
        } | compact
      } else {
        []
      }
    } catch { [] }
  } | flatten | uniq-by value
}

# Discover Argo CD server endpoints from ~/.config/argocd/config
@refresh --watch [argocd-config ~/.config/argocd/config ~/.argocd/config]
def argocd-servers [--config: string, buffer?: string]: nothing -> table<value: string, description: string> {
  let files = (argocd-config-paths $config ($buffer | default ""))
  $files | each {|f|
    try {
      let doc = (open --raw $f | from yaml)
      let srvs = ($doc | get -o servers | default [])
      let from_servers = if (($srvs | describe) =~ '^(list|table)') {
        $srvs | each {|s|
          let addr = ($s | get -o server | default "" | into string)
          if ($addr | is-not-empty) {
            {value: $addr, description: $"Configured Argo CD server \(($f | path basename)\)"}
          } else {
            null
          }
        } | compact
      } else {
        []
      }
      let ctxs = ($doc | get -o contexts | default [])
      let from_ctxs = if (($ctxs | describe) =~ '^(list|table)') {
        $ctxs | each {|c|
          let addr = ($c | get -o server | default "" | into string)
          let cname = ($c | get -o name | default "" | into string)
          if ($addr | is-not-empty) {
            {value: $addr, description: $"Server for context ($cname)"}
          } else {
            null
          }
        } | compact
      } else {
        []
      }
      $from_servers | append $from_ctxs
    } catch { [] }
  } | flatten | uniq-by value
}

# Discover Kubernetes contexts from kubeconfig for Argo CD cluster management
@refresh --watch [kubeconfig ~/.kube/config]
def argocd-kube-contexts []: nothing -> table<value: string, description: string> {
  let env_kc = ($env | get -o KUBECONFIG | default "" | into string)
  let home_dir = ($env | get -o HOME | default ($nu | get -o home-dir | default ""))
  let candidates = (
    ["kubeconfig"]
    | append (if ($env_kc | is-not-empty) { $env_kc | split row ":" } else { [] })
    | append (if ($home_dir | is-not-empty) { [($home_dir | path join ".kube" "config")] } else { [] })
    | where {|p| ($p | is-not-empty) and ($p | path exists) }
    | uniq
  )
  $candidates | each {|f|
    try {
      let doc = (open --raw $f | from yaml)
      let current = ($doc | get -o "current-context" | default "" | into string)
      let ctxs = ($doc | get -o contexts | default [])
      $ctxs | each {|c|
        let cname = ($c | get -o name | default "" | into string)
        let cl = ($c | get -o context | default {} | get -o cluster | default "" | into string)
        if ($cname | is-not-empty) {
          let mark = if $cname == $current { " (current)" } else { "" }
          {value: $cname, description: $"Kubernetes cluster ($cl)($mark)"}
        } else {
          null
        }
      } | compact
    } catch { [] }
  } | flatten | uniq-by value
}

# Shared Application source and sync specification options
type argocd-app-spec-flags = (
  --allow-empty # Set allow empty live resources when automated sync is enabled
  --app-namespace(-N): string # Namespace where the Application resource resides
  --auto-prune # Set automatic pruning when sync is automated
  --config-management-plugin: string # Config management plugin name
  --dest-name: string # K8s cluster Name (e.g. 'in-cluster')
  --dest-namespace: string # K8s target namespace
  --dest-server: string # K8s cluster URL (e.g. 'https://kubernetes.default.svc')
  --directory-exclude: string # Set glob expression used to exclude files from directory source
  --directory-include: string # Set glob expression used to include files from directory source
  --directory-recurse # Recurse directory manifests
  --helm-chart: string # Helm Chart name when pulling from a Helm repo
  --helm-pass-credentials # Pass credentials to all domain repositories in Helm chart
  --helm-set*: [key: string "=" value: text] # Helm set values on the command line (can be repeated)
  --helm-set-file*: [key: string "=" file: path] # Helm set values from respective files
  --helm-set-string*: [key: string "=" value: text] # Helm set STRING values on the command line
  --helm-skip-crds # Skip helm crd installation step
  --helm-skip-schema-validation # Skip helm JSON schema validation step
  --helm-version: string # Helm version to use for rendering ('v2' or 'v3')
  --ignore-missing-value-files # Ignore locally missing valueFiles when rendering Helm
  --jsonnet-ext-var*: [key: string "=" value: text] # Jsonnet extVar string ('key=value')
  --jsonnet-ext-var-code*: [key: string "=" value: text] # Jsonnet extVar code ('key=code')
  --jsonnet-libs*: string # Additional jsonnet library search directory
  --jsonnet-tla-code*: [key: string "=" value: text] # Jsonnet top-level code argument ('key=code')
  --jsonnet-tla-str*: [key: string "=" value: text] # Jsonnet top-level string argument ('key=value')
  --kustomize-common-annotation*: [key: string "=" value: text] # Set Kustomize commonAnnotations ('key=value')
  --kustomize-common-label*: [key: string "=" value: text] # Set Kustomize commonLabels ('key=value')
  --kustomize-force-common-annotation # Force common annotations overwrite in Kustomize
  --kustomize-force-common-label # Force common labels overwrite in Kustomize
  --kustomize-image*: string # Set Kustomize image override (e.g. 'nginx=nginx:1.27')
  --kustomize-namespace: string # Override Kustomize target namespace
  --kustomize-replica*: [deployment: string "=" count: int] # Set Kustomize replicas ('deployment=count')
  --kustomize-version: string # Kustomize binary version string
  --nameprefix: string # Kustomize nameprefix
  --namesuffix: string # Kustomize namesuffix
  --parameter(-p)*: [param: string "=" value: text] # Set a parameter override ('param=value')
  --path: string # Path in Git repository to the directory or manifest
  --plugin-env*: [name: string "=" value: text] # Additional plugin environment variables
  --project: string # Argo CD project name
  --ref: string # Ref name to reference this source from multi-source values files
  --release-name: string # Helm release-name override
  --repo: string # Repository URL, ignored if a file is used
  --revision: string # The tracking source branch, tag, commit, or Helm chart version constraint
  --revision-history-limit: int # How many application sync history items to keep
  --self-heal # Set self healing when sync is automated
  --sync-option*: [option: string "=" value: text] | string # Add or remove a sync option (e.g. 'CreateNamespace=true')
  --sync-policy: string@$ARGOCD_SYNC_POLICIES # Set the sync policy ('none' or 'automated')
  --sync-retry-backoff-duration: string # Sync retry backoff base duration (e.g. '5s')
  --sync-retry-backoff-factor: int # Factor to multiply backoff duration after each failed retry
  --sync-retry-backoff-max-duration: string # Maximum sync retry backoff duration (e.g. '3m0s')
  --sync-retry-limit: int # Max number of allowed sync retries
  --validate # Validation of repo and cluster (default true)
  --values*: string # Helm values file(s) relative to the chart path
  --values-literal-file: path # Filename or URL to import as a literal Helm values block
)

# Resource identity selector flags (--group, --kind, --namespace, --resource-name)
type argocd-resource-target-flags = (
  --all # Indicates whether to match all objects of the specified kind
  --group: string # API group of the Kubernetes resource
  --kind: string # Kind of the Kubernetes resource (e.g. Deployment, Pod, ConfigMap)
  --namespace: string # Kubernetes namespace of the target resource
  --resource-name: string # Name of the specific Kubernetes resource
)

# Repository connection and credential flags
type argocd-repo-cred-flags = (
  --bearer-token: string # Bearer token for OCI or HTTP repository authentication
  --enable-lfs # Enable git-lfs support for this repository
  --enable-oci # Specify whether the Helm repository uses OCI protocol
  --force-http-basic-auth # Force HTTP basic auth on Git HTTP/HTTPS connections
  --gcp-service-account-key-path: path # Path to Google Cloud service account JSON key
  --github-app-enterprise-base-url: string # Base URL when authenticating against GitHub Enterprise
  --github-app-id: int # GitHub App ID used for GitHub App repo authentication
  --github-app-installation-id: int # GitHub App Installation ID
  --github-app-private-key-path: path # Path to GitHub App PEM private key
  --insecure-ignore-host-key # Disables SSH strict host key checking (deprecated, use --insecure-skip-server-verification)
  --insecure-oci-force-http # Use plain HTTP for OCI repository connections
  --insecure-skip-server-verification # Disables server certificate and host key checks
  --name: string # Repository display name
  --password: string # Password or personal access token for authenticating at the repo server
  --project: string # Project to scope this repository or credential template to
  --proxy: string # HTTP/HTTPS proxy URL used to access the repository
  --ssh-private-key-path: path # Path to the private SSH key (e.g. '~/.ssh/id_rsa')
  --tls-client-cert-key-path: path # Path to the TLS client certificate private key
  --tls-client-cert-path: path # Path to the TLS client certificate
  --type: string@[git helm oci] # Type of the repository ('git', 'helm', or 'oci')
  --upsert # Replace an existing repository or credential entry if present
  --username: string # Username for authenticating at the repository
)

# Control an Argo CD server from the command line
@global
export extern argocd [
  --auth-token: string # Authentication bearer token
  --client-crt: path # Client certificate file
  --client-crt-key: path # Client certificate key file
  --config: path # Path to Argo CD config file (default '~/.config/argocd/config')
  --core # If set to true then CLI talks directly to Kubernetes instead of Argo CD API server
  --grpc-web # Enables gRPC-web protocol (useful if Argo CD server is behind proxy which does not support HTTP2)
  --grpc-web-root-path: string # Enables gRPC-web protocol and sets the context root path (e.g. '/argo-cd')
  --header(-H)*: string # Sets additional header to all requests made by Argo CD CLI
  --help(-h) # Help for argocd
  --http-retry-max: int # Maximum number of retries to establish http connection to Argo CD server
  --insecure # Skip server certificate and domain verification
  --kube-context: string@argocd-kube-contexts.value | string # Directs the command to the given kube-context (in --core mode)
  --logformat: string@$ARGOCD_LOG_FORMATS # Set the logging format ('text' or 'json')
  --loglevel: string@$ARGOCD_LOG_LEVELS # Set the logging level ('debug', 'info', 'warn', 'error')
  --plaintext # Disable TLS on connections to Argo CD API server
  --port-forward # Connect to a random argocd-server pod using Kubernetes port forwarding
  --port-forward-namespace: string # Namespace name which should be used for port forwarding
  --prompts-enabled # Force optional interactive prompts to be enabled or disabled
  --server: string@argocd-servers.value | string # Argo CD server address ('host:port')
  --server-crt: path # Server CA certificate file
]

# Log in to an Argo CD instance and save context credentials
@example "Log in to Argo CD server" "argocd login --insecure --username <user> --password <password> <argocd_server_port>"
export extern "argocd login" [
  server?: string@argocd-servers.value | string # Argo CD server address ('host[:port]')
  --name: string # Name to use for the saved Argo CD context
  --password: string # The password of an account to authenticate
  --skip-test-tls # Skip testing whether the server is configured with TLS
  --sso # Perform Single Sign-On OIDC login
  --sso-launch-browser # Automatically launch the system default browser when performing SSO login
  --sso-port: int # Port to run local OAuth2 callback listener on (default 8085)
  --username: string # The username of an account to authenticate
]

# Log out from an Argo CD context
export extern "argocd logout" [
  server?: string@argocd-servers.value | string # Argo CD context or server address to log out from
]

# Refresh an expired token for the current Argo CD context
export extern "argocd relogin" [
  --password: string # The password of an account to authenticate
  --sso-launch-browser # Automatically launch the system default browser for SSO relogin
  --sso-port: int # Port to run local OAuth2 callback listener on
  --username: string # The username of an account to authenticate
]

# Switch between or delete Argo CD contexts
export extern "argocd context" [
  context?: string@argocd-contexts.value | string # Context name to switch to (lists contexts if omitted)
  --delete # Delete the context instead of switching to it
]

# Print version information for Argo CD CLI and API server
export extern "argocd version" [
  --client # Client version only (no server required)
  --output(-o): string@$ARGOCD_OUTPUT_FORMATS # Output format ('yaml', 'json', 'short', 'wide')
  --short # Print just the version number
]

# Manage applications
export extern "argocd app" []

# Manage Resource actions on an application
export extern "argocd app actions" []

# List available resource actions on an application
export extern "argocd app actions list" [
  appname: string # Application name
  ...argocd-resource-target-flags
  --app-namespace(-N): string # Namespace where the Application resource resides
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format
]

# Run an available resource action on an application
export extern "argocd app actions run" [
  appname: string # Application name
  action_name: string # Resource action name (e.g. 'restart')
  ...argocd-resource-target-flags
  --app-namespace(-N): string # Namespace where the Application resource resides
]

# Create an application
@example "Deploy application internally (to the same cluster that Argo CD is running in)" "argocd app create <app_name> --repo <git_repo_url> --path <path_to_repo> --dest-server https://kubernetes.default.svc --dest-namespace <ns>"
export extern "argocd app create" [
  appname?: string # Application name (optional if provided in --file)
  ...argocd-app-spec-flags
  --file(-f): path # Filename or URL to Kubernetes manifests for the app
  --label(-l)*: [key: string "=" value: text] # Labels to apply to the Application resource ('key=value')
  --name: string # A name for the app, ignored if a file is set (deprecated in favor of positional appname)
  --set-finalizer # Sets deletion finalizer on the Application resource for cascade deletion
  --upsert # Allows to override application with the same name even if supplied application spec is different
]

# Delete one or more applications
@example "Delete an application" "argocd app delete <app_name>"
export extern "argocd app delete" [
  ...appnames: string # Application name(s) to delete
  --app-namespace(-N): string # Only delete applications in namespace
  --cascade # Perform a cascaded deletion of all application resources (default true)
  --propagation-policy: string@$ARGOCD_PROPAGATION_POLICIES # Specify propagation policy for deletion of application's resources
  --selector(-l): string # Delete applications matching label selector
  --wait # Wait until deletion of the application(s) completes
  --yes(-y) # Turn off confirmation prompt
]

# Delete a single resource in an application
export extern "argocd app delete-resource" [
  appname: string # Application name
  ...argocd-resource-target-flags
  --app-namespace(-N): string # Namespace where the Application resource resides
  --force # Indicates whether to force delete the resource
  --orphan # Indicates whether to orphan the dependents of the deleted resource
]

# Perform a diff against the target and live state
export extern "argocd app diff" [
  appname: string # Application name
  --app-namespace(-N): string # Namespace where the Application resource resides
  --exit-code # Return non-zero exit code when there is a diff (default true)
  --hard-refresh # Refresh application data as well as target manifests cache
  --local: directory # Compare live app against a local directory of manifests
  --local-include*: string # Used with --local to specify glob pattern(s) of filenames to send
  --local-repo-root: directory # Path to the repository root (used with --local, default '/')
  --refresh # Refresh application data when retrieving
  --revision: string # Compare live app against a particular revision
  --revisions*: string # Show manifests diff against specific revisions for multi-source apps
  --server-side-generate # Send local manifests to argocd-repo-server to render manifests server-side
  --source-positions*: int # List of 1-indexed source positions for multi-source revision comparison
]

# Get application details
@example "Get application details" "argocd app get <app_name> --output <json_yaml_wide>"
export extern "argocd app get" [
  appname: string # Application name
  --app-namespace(-N): string # Namespace where the Application resource resides
  --hard-refresh # Refresh application data as well as target manifests cache
  --output(-o): string@$ARGOCD_APP_OUTPUT_FORMATS # Output format ('wide', 'yaml', 'json', 'tree')
  --refresh # Refresh application data when retrieving
  --show-operation # Show application current sync/operation details
  --show-params # Show application parameters and overrides
]

# Show application deployment history
@example "Show application deployment history" "argocd app history <app_name> --output <wide_id>"
export extern "argocd app history" [
  appname: string # Application name
  --app-namespace(-N): string # Namespace where the Application resource resides
  --id: int # Show parameters for a specific history revision ID
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format ('wide', 'id', 'json', 'yaml')
]

# List applications
@example "List applications" "argocd app list --output <json_yaml_wide>"
export extern "argocd app list" [
  --app-namespace(-N): string # Only list applications in namespace
  --dest-namespace: string # Filter applications by destination namespace
  --output(-o): string@$ARGOCD_APP_OUTPUT_FORMATS # Output format ('wide', 'name', 'json', 'yaml')
  --project(-p)*: string # Filter applications by project name
  --repo(-r): string # Filter applications by source repo URL
  --selector(-l): string # List applications by label selector
]

# Get logs of application pods
export extern "argocd app logs" [
  appname: string # Application name
  pod_name?: string # Optional specific Pod name
  --app-namespace(-N): string # Namespace where the Application resource resides
  --container(-c): string # Container name inside the Pod
  --filter: string # Only return log lines containing this string
  --follow(-f) # Specify if the logs should be streamed
  --group: string # Resource API group filter
  --ignore-case(-i) # Perform case-insensitive log filtering
  --kind: string # Resource Kind filter (e.g. Deployment, StatefulSet)
  --match-case # Perform case-sensitive log filtering
  --name: string # Resource name filter
  --namespace: string # Resource namespace filter
  --previous(-p) # Specify if the previously terminated container logs should be returned
  --since: string # Only return logs newer than a relative duration like 5s, 2m, or 3h
  --since-seconds: int # Only return logs newer than a relative duration in seconds
  --tail: int # Number of lines from the end of the logs to show
  --until-time: string # Only return logs before a specific RFC3339 date/time
]

# Print manifests of an application
export extern "argocd app manifests" [
  appname: string # Application name
  --app-namespace(-N): string # Namespace where the Application resource resides
  --revision: string # Show manifests at a particular Git revision
  --revisions*: string # Show manifests at specific revisions for multi-source apps
  --source: string@[git live] # Source of manifests ('git' target desired state or 'live' cluster state)
  --source-positions*: int # List of source positions for multi-source apps
]

# Patch application resource metadata or spec
export extern "argocd app patch" [
  appname: string # Application name
  --app-namespace(-N): string # Namespace where the Application resource resides
  --patch: string # Patch body string (JSON or YAML)
  --type: string@$ARGOCD_PATCH_TYPES # Patch strategy ('json', 'merge', or 'strategic')
]

# Patch a single resource managed by an application
export extern "argocd app patch-resource" [
  appname: string # Application name
  ...argocd-resource-target-flags
  --app-namespace(-N): string # Namespace where the Application resource resides
  --patch: string # Patch body string
  --patch-type: string@$ARGOCD_PATCH_TYPES # Which patch strategy to use ('application/json-patch+json', 'json', 'merge', 'strategic')
]

# List resources of an application
export extern "argocd app resources" [
  appname: string # Application name
  --app-namespace(-N): string # Namespace where the Application resource resides
  --group: string # Filter by API group
  --kind: string # Filter by Kubernetes Kind
  --name: string # Filter by resource metadata.name
  --namespace: string # Filter by resource namespace
  --orphaned # Lists only orphaned resources in target namespaces
  --output(-o): string@[wide tree json yaml] # Output format
  --parent-group: string # Filter by parent resource API group
  --parent-kind: string # Filter by parent resource Kind
  --parent-name: string # Filter by parent resource name
]

# Rollback application to a previous deployed version by History ID
@example "Roll back application to a previous deployed version by history ID (deleting unexpected resources)" "argocd app rollback <app_name> <history_id> --prune"
export extern "argocd app rollback" [
  appname: string # Application name
  id: int # Deployment history ID to roll back to
  --app-namespace(-N): string # Namespace where the Application resource resides
  --prune # Allow deleting unexpected resources during rollback
  --timeout: int # Time out after this many seconds
]

# Set application parameters
@example "Enable application auto-sync" "argocd app set <app_name> --sync-policy auto --auto-prune --self-heal"
export extern "argocd app set" [
  appname: string # Application name
  ...argocd-app-spec-flags
  --source-name: string # Name of source in multi-source Application to modify
  --source-position: int # 1-indexed position of source in multi-source Application
]

# Sync an application to its target state
@example "Simulate app synchronization, including pruning, without affecting the cluster" "argocd app sync <app_name> --dry-run --prune"
export extern "argocd app sync" [
  ...appnames: string # Application name(s) to sync
  --app-namespace(-N): string # Only sync applications in namespace
  --apply-out-of-sync-only # Sync only out-of-sync resources in the application
  --assumeYes(-y) # Assume yes for all interactive prompts
  --async # Do not wait for application sync to complete
  --dry-run # Preview apply without persisting changes to cluster
  --force # Use a force apply (delete and re-create resources that fail strategic apply)
  --info*: [name: string "=" value: text] # A list of key-value pairs to record on the sync operation
  --label(-l)*: string # Sync applications matching label selector
  --local: directory # Sync from a local directory of manifests rather than Git
  --local-include*: string # Used with --local to specify glob pattern(s) to send
  --local-repo-root: directory # Path to the repository root (used with --local)
  --project*: string # Sync all applications belonging to the specified project(s)
  --prune # Allow deleting unexpected resources during sync
  --replace # Use kubectl replace/create instead of kubectl apply
  --resource*: string # Sync only specific resources as 'GROUP:KIND:NAME' or 'GROUP:KIND:NAMESPACE/NAME'
  --retry-backoff-duration: string # Retry backoff base duration (e.g. '5s')
  --retry-backoff-factor: int # Factor to multiply retry backoff duration
  --retry-backoff-max-duration: string # Max retry backoff duration (e.g. '3m0s')
  --retry-limit: int # Max number of allowed sync retries
  --revision: string # Sync to a specific revision (branch, tag, commit, or chart version)
  --revisions*: string # Sync to specific revisions for multi-source apps
  --server-side # Use Kubernetes Server-Side Apply during sync
  --source-names*: string # Source names for multi-source revision sync
  --source-positions*: int # Source positions for multi-source revision sync
  --strategy: string@[apply hook] # Sync strategy ('apply' or 'hook')
  --timeout: int # Time out waiting for sync completion after this many seconds
]

# Terminate running operation of an application
export extern "argocd app terminate-op" [
  appname: string # Application name
  --app-namespace(-N): string # Namespace where the Application resource resides
]

# Unset application parameters
export extern "argocd app unset" [
  appname: string # Application name
  --app-namespace(-N): string # Namespace where the Application resource resides
  --directory-exclude # Unset directory exclude glob
  --directory-include # Unset directory include glob
  --ignore-missing-value-files # Unset ignore-missing-value-files flag
  --jsonnet-ext-var*: string # Unset Jsonnet extVar by key name
  --jsonnet-libs*: string # Unset Jsonnet library search directory
  --jsonnet-tla-code*: string # Unset Jsonnet top-level code argument by name
  --jsonnet-tla-str*: string # Unset Jsonnet top-level string argument by name
  --kustomize-common-annotation*: string # Unset Kustomize commonAnnotation by key
  --kustomize-common-label*: string # Unset Kustomize commonLabel by key
  --kustomize-image*: string # Unset Kustomize image override by image name
  --kustomize-namespace # Unset Kustomize target namespace override
  --kustomize-replica*: string # Unset Kustomize replica override by deployment name
  --kustomize-version # Unset Kustomize version override
  --nameprefix # Unset Kustomize nameprefix
  --namesuffix # Unset Kustomize namesuffix
  --parameter(-p)*: string # Unset a parameter override ('param')
  --pass-credentials # Unset passCredentials on Helm chart source
  --plugin-env*: string # Unset plugin environment variable by name
  --ref # Unset ref field on source
  --skip-crds # Unset skipCrds on Helm source
  --skip-schema-validation # Unset skipSchemaValidation on Helm source
  --source-name: string # Name of source in multi-source Application
  --source-position: int # 1-indexed position of source in multi-source Application
  --sync-option*: string # Unset one or more sync options
  --sync-policy # Unset automated sync policy
  --sync-retry-limit # Unset sync retry policy
  --values*: string # Unset one or more Helm values file paths
  --values-literal # Unset literal Helm values block
]

# Wait for one or more applications to reach a synced and healthy state
export extern "argocd app wait" [
  ...appnames: string # Application name(s) to wait on
  --app-namespace(-N): string # Only wait on applications in namespace
  --degraded # Wait until application health enters Degraded state
  --delete # Wait until the application is completely deleted
  --health # Wait for application health status to become Healthy
  --operation # Wait for any pending in-progress operation to complete
  --output(-o): string@$ARGOCD_APP_OUTPUT_FORMATS # Output format
  --project*: string # Wait on applications belonging to the specified project(s)
  --resource*: string # Wait only on specific resources ('GROUP:KIND:NAME')
  --selector(-l): string # Wait on applications matching label selector
  --suspended # Wait for application health status to become Suspended
  --sync # Wait for application sync status to become Synced
  --timeout: int # Time out after this many seconds
]

# Manage ApplicationSets
export extern "argocd appset" []

# Create one or more ApplicationSets from file or URL
export extern "argocd appset create" [
  ...files: path # YAML or JSON manifest file(s) defining ApplicationSet resources
  --appset-namespace(-N): string # Namespace where the ApplicationSet will be created
  --dry-run # Evaluate ApplicationSet creation without persisting
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format
  --upsert # Update existing ApplicationSets with matching names
]

# Delete one or more ApplicationSets
export extern "argocd appset delete" [
  ...appset_names: string # ApplicationSet name(s) to delete
  --appset-namespace(-N): string # Namespace where the ApplicationSet resides
  --selector(-l): string # Delete ApplicationSets matching label selector
  --wait # Wait until ApplicationSet deletion finishes
  --yes(-y) # Turn off confirmation prompt
]

# Generate Application manifests locally from an ApplicationSet specification
export extern "argocd appset generate" [
  file_or_url: path | string # Path to ApplicationSet YAML/JSON file
  --output(-o): string@$ARGOCD_OUTPUT_FORMATS # Output format for generated Applications
]

# Get ApplicationSet details
export extern "argocd appset get" [
  appset_name: string # ApplicationSet name to inspect
  --appset-namespace(-N): string # Namespace where the ApplicationSet resides
  --output(-o): string@$ARGOCD_APP_OUTPUT_FORMATS # Output format
  --show-params # Show ApplicationSet generator parameters
]

# List ApplicationSets
export extern "argocd appset list" [
  --appset-namespace(-N): string # Only list ApplicationSets in namespace
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format ('wide', 'name', 'json', 'yaml')
  --project(-p)*: string # Filter ApplicationSets by project
  --selector(-l): string # Filter ApplicationSets by label selector
]

# Manage projects
export extern "argocd proj" []

# Removes a cluster resource from the deny list or adds it to the allow list
export extern "argocd proj allow-cluster-resource" [
  project: string # Project name
  group: string # Kubernetes API group (use '*' for wildcard)
  kind: string # Kubernetes resource Kind (use '*' for wildcard)
]

# Create a new project
export extern "argocd proj create" [
  project?: string # Project name (optional when using --file)
  --allow-cluster-resource*: string # Cluster-scoped Group/Kind pairs allowed in project
  --allow-namespaced-resource*: string # Namespace-scoped Group/Kind pairs allowed
  --deny-cluster-resource*: string # Cluster-scoped Group/Kind pairs denied
  --deny-namespaced-resource*: string # Namespace-scoped Group/Kind pairs denied
  --description(-d): string # Project description
  --dest*: string # Permitted destination server and namespace ('server,namespace')
  --file(-f): path # Filename or URL to Kubernetes manifest for the AppProject
  --orphaned-resources # Enable orphaned resource monitoring in target namespaces
  --orphaned-resources-warn # Set whether applications should enter warning state on orphaned resources
  --signature-keys*: string # GPG key IDs required for commit signature verification
  --source-namespaces*: string # Namespaces where Application resources belonging to this project may live
  --src(-s)*: string # Permitted source repository URLs (or '*' for all)
  --upsert # Allows overriding an existing project with the same name
]

# Delete a project
export extern "argocd proj delete" [
  project: string # Project name to delete
]

# Adds a cluster-level resource to the deny list or removes it from the allow list
export extern "argocd proj deny-cluster-resource" [
  project: string # Project name
  group: string # Kubernetes API group
  kind: string # Kubernetes resource Kind
]

# Edit project specification interactively
export extern "argocd proj edit" [
  project: string # Project name to open in $EDITOR
]

# Get project details
export extern "argocd proj get" [
  project: string # Project name to inspect
  --output(-o): string@$ARGOCD_OUTPUT_FORMATS # Output format ('yaml', 'json', 'wide')
]

# List projects
export extern "argocd proj list" [
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format ('wide', 'name', 'json', 'yaml')
]

# Manage project roles and RBAC policies
export extern "argocd proj role" []

# Add a policy rule to a project role
export extern "argocd proj role add-policy" [
  project: string # Project name
  role_name: string # Role name
  --action(-a): string@[get create update delete sync override "*"] # RBAC action verb
  --object(-o): string # Application object pattern (e.g. '*' or 'my-app')
  --permission(-p): string@[allow deny] # Policy effect ('allow' or 'deny')
  --resource: string@[applications repositories clusters logs exec] # Resource type (default 'applications')
]

# Create a new project role
export extern "argocd proj role create" [
  project: string # Project name
  role_name: string # New role name
  --description: string # Human-readable role description
]

# Delete a project role
export extern "argocd proj role delete" [
  project: string # Project name
  role_name: string # Role name to delete
]

# Create a JWT token for a project role
export extern "argocd proj role create-token(add-token)" [
  project: string # Project name
  role_name: string # Role name
  --expires-in(-e): string # Duration before token expires (e.g. '10m', '24h', '7d')
  --id(-t): string # Optional explicit token ID
  --token-only # Print only the raw JWT token string
]

# Delete a JWT token from a project role
export extern "argocd proj role delete-token" [
  project: string # Project name
  role_name: string # Role name
  iat_or_id: string # Token issued-at timestamp or token ID
]

# Get the details of a project role
export extern "argocd proj role get" [
  project: string # Project name
  role_name: string # Role name
  --output(-o): string@$ARGOCD_OUTPUT_FORMATS # Output format
]

# List all roles in a project
export extern "argocd proj role list" [
  project: string # Project name
]

# Remove a policy rule from a project role
export extern "argocd proj role remove-policy" [
  project: string # Project name
  role_name: string # Role name
  --action(-a): string@[get create update delete sync override "*"] # RBAC action verb
  --object(-o): string # Application object pattern
  --permission(-p): string@[allow deny] # Policy effect ('allow' or 'deny')
  --resource: string@[applications repositories clusters logs exec] # Resource type
]

# Set project parameters
export extern "argocd proj set" [
  project: string # Project name
  --description(-d): string # Project description
  --dest*: string # Permitted destination ('server,namespace')
  --orphaned-resources # Enable orphaned resource monitoring
  --orphaned-resources-warn # Warn on orphaned resources
  --signature-keys*: string # GPG key IDs required for commit verification
  --source-namespaces*: string # Permitted Application namespaces
  --src(-s)*: string # Permitted source repository URLs
]

# Manage project sync windows
export extern "argocd proj windows" []

# Add a sync window to a project
export extern "argocd proj windows add" [
  project: string # Project name
  --applications*: string # Applications that the schedule will be applied to (supports wildcards)
  --clusters*: string # Clusters that the schedule will be applied to
  --duration: string # Sync window duration (e.g. '1h', '30m')
  --kind: string@[allow deny] # Sync window kind ('allow' or 'deny')
  --manual-sync # Enables manual syncs inside deny windows or outside allow windows
  --namespaces*: string # Target namespaces that the schedule will be applied to
  --schedule: string # Sync window start schedule in cron format (e.g. '0 22 * * *')
  --time-zone: string # Time zone of the sync window (default 'UTC')
]

# Delete a sync window from a project
export extern "argocd proj windows delete" [
  project: string # Project name
  id: int # Sync window numeric ID
]

# Disable manual sync for a sync window on a project
export extern "argocd proj windows disable-manual-sync" [
  project: string # Project name
  id: int # Sync window numeric ID
]

# Enable manual sync for a sync window on a project
export extern "argocd proj windows enable-manual-sync" [
  project: string # Project name
  id: int # Sync window numeric ID
]

# List project sync windows
export extern "argocd proj windows list" [
  project: string # Project name
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format
]

# Update a project sync window
export extern "argocd proj windows update" [
  project: string # Project name
  id: int # Sync window numeric ID
  --applications*: string # Updated application list
  --clusters*: string # Updated cluster list
  --duration: string # Updated window duration
  --namespaces*: string # Updated namespace list
  --schedule: string # Updated cron schedule
  --time-zone: string # Updated IANA time zone
]

# Manage cluster credentials
export extern "argocd cluster" []

# Add a target cluster configuration to Argo CD from kubeconfig
export extern "argocd cluster add" [
  context?: string@argocd-kube-contexts.value | string # kubeconfig context name to register with Argo CD
  --annotation*: [key: string "=" value: text] # Set metadata annotations on the cluster Secret
  --aws-cluster-name: string # AWS EKS cluster name for IAM authenticator
  --aws-role-arn: string # Optional AWS IAM role ARN to assume
  --cluster-resources # Manage all cluster-level resources in addition to listed namespaces
  --exec-command: string # Command to run to obtain cluster credentials
  --in-cluster # Indicates Argo CD is deployed inside this target cluster
  --kubeconfig: path # Path to kubeconfig file used to read the target context
  --label*: [key: string "=" value: text] # Set metadata labels on the cluster Secret
  --name: string # Override the display name of the registered cluster
  --namespace*: string # List of namespaces which Argo CD is allowed to manage in the cluster
  --project: string # Scope this cluster credential to a specific Argo CD project
  --service-account: string # System namespace service account to use for kubernetes resource management
  --shard: int # Cluster shard number to be managed by specific application controller replica
  --system-namespace: string # Use different system namespace for argocd-manager ServiceAccount (default 'kube-system')
  --upsert # Override an existing cluster entry with the same server address
  --yes(-y) # Bypass confirmation prompts
]

# Get cluster information
export extern "argocd cluster get" [
  server_or_name: string # Cluster server URL or display name
  --output(-o): string@$ARGOCD_OUTPUT_FORMATS # Output format ('yaml', 'json', 'wide', 'server')
]

# List configured clusters
export extern "argocd cluster list" [
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format ('wide', 'server', 'json', 'yaml')
]

# Remove cluster target configuration
export extern "argocd cluster rm" [
  ...servers_or_names: string@argocd-kube-contexts.value | string # Cluster server URL(s) or display name(s)
  --yes(-y) # Bypass confirmation prompts
]

# Rotate service-account bearer token auth for a cluster
export extern "argocd cluster rotate-auth" [
  server_or_name: string # Cluster server URL or display name
]

# Set cluster information
export extern "argocd cluster set" [
  server_or_name: string # Cluster server URL or display name
  --cluster-resources # Enable managing cluster-scoped resources
  --name: string # Update cluster display name
  --namespace*: string # List of namespaces which are allowed to be managed
  --shard: int # Cluster shard index
]

# Manage repository connection parameters
export extern "argocd repo" []

# Add git, helm, or oci repository connection parameters
export extern "argocd repo add" [
  repo_url: string # Git, Helm, or OCI repository URL
  ...argocd-repo-cred-flags
]

# Get a configured repository by URL
export extern "argocd repo get" [
  repo_url: string # Repository URL to inspect
  --app-project: string # Project scoping the repository
  --output(-o): string@$ARGOCD_OUTPUT_FORMATS # Output format
]

# List configured repositories
export extern "argocd repo list" [
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format ('wide', 'url', 'json', 'yaml')
]

# Remove repository credentials
export extern "argocd repo rm" [
  ...repos: string # Repository URL(s) to remove
  --app-project: string # Project scoping the repository
]

# Manage repository connection credential templates
export extern "argocd repocreds" []

# Add git or helm repository credential template for a URL prefix
export extern "argocd repocreds add" [
  repo_url_prefix: string # Repository URL prefix matched by this credential template
  ...argocd-repo-cred-flags
]

# List configured repository credential templates
export extern "argocd repocreds list" [
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format ('wide', 'url', 'json', 'yaml')
]

# Remove repository credential templates
export extern "argocd repocreds rm" [
  ...url_prefixes: string # Repository URL prefix(es) to delete credential templates for
]

# Manage local user accounts and tokens
export extern "argocd account" []

# Generate bcrypt hash for a password (offline helper for argocd-secret)
export extern "argocd account bcrypt" [
  --password: string # Password to hash with bcrypt
]

# Check whether the current user can perform an RBAC action
export extern "argocd account can-i" [
  action: string@[get create update delete sync override] # RBAC action verb
  resource: string@[applications projects clusters repositories certificates accounts gpgkeys logs exec extensions] # Argo CD RBAC resource
  subresource: string # Target resource pattern (e.g. 'default/*' or '*')
]

# Change an account's password (deprecated alias for update-password)
export extern "argocd account change-password" [
  --account: string # Account name whose password to update (defaults to current user)
  --current-password: string # Current password of the authenticated user
  --new-password: string # New password to set
]

# Delete an account API token
export extern "argocd account delete-token" [
  --account: string # Account name (defaults to current user)
  id: string # Token ID to revoke
]

# Generate an account API JWT token
export extern "argocd account generate-token" [
  --account: string # Account name to generate token for (defaults to current user)
  --expires-in(-e): string # Duration before token expires (e.g. '24h', '30d')
  --id: string # Optional explicit token ID
]

# Get account details
export extern "argocd account get" [
  --account: string # Account name to inspect (defaults to current user)
  --output(-o): string@$ARGOCD_OUTPUT_FORMATS # Output format
]

# Get detailed information about the currently authenticated user
export extern "argocd account get-user-info" [
  --output(-o): string@$ARGOCD_OUTPUT_FORMATS # Output format ('yaml', 'json')
]

# List local accounts configured in argocd-cm
export extern "argocd account list" [
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format
]

# Update an account's password
export extern "argocd account update-password" [
  --account: string # Account name whose password to update (defaults to current user)
  --current-password: string # Current password of the authenticated user
  --new-password: string # New password to set
]

# Manage repository TLS certificates and SSH known hosts entries
export extern "argocd cert" []

# Add SSH known host entry(s) to Argo CD
export extern "argocd cert add-ssh" [
  --batch # Read OpenSSH known_hosts lines in batch from --from or stdin
  --from: path # Path to file containing SSH known_hosts entries
  --upsert # Replace existing SSH host keys for matching hostnames
]

# Add TLS certificate data for connecting to a repository server
export extern "argocd cert add-tls" [
  hostname: string # Server hostname to associate the TLS CA bundle with
  --from: path # Path to PEM file containing TLS certificate(s)
  --upsert # Replace existing TLS certificate data for this hostname
]

# List configured known hosts and TLS certificates
export extern "argocd cert list" [
  --cert-type: string@[ssh https] # Filter entries by certificate type ('ssh' or 'https')
  --hostname-pattern: string # Glob pattern to filter hostnames
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format
]

# Remove certificates or SSH known hosts entries matching hostname
export extern "argocd cert rm" [
  ...hostnames: string # Hostname(s) or glob patterns whose certificates should be removed
  --cert-type: string@[ssh https] # Remove only entries of the specified type ('ssh' or 'https')
  --yes(-y) # Bypass confirmation prompts
]

# Manage GPG public keys used for commit signature verification
export extern "argocd gpg" []

# Add GPG public key(s) from a keyring file to Argo CD
export extern "argocd gpg add" [
  --from: path # Path to ASCII-armored or binary GPG public key file
]

# Get a single configured GPG public key by key ID
export extern "argocd gpg get" [
  key_id: string # GPG key ID to retrieve
  --output(-o): string@$ARGOCD_OUTPUT_FORMATS # Output format
]

# List configured GPG public keys
export extern "argocd gpg list" [
  --output(-o): string@$ARGOCD_LIST_FORMATS # Output format
]

# Delete a GPG public key by key ID
export extern "argocd gpg rm" [
  key_id: string # GPG key ID to remove
]

# Manage Argo CD installation and administrative tasks via direct Kubernetes access
export extern "argocd admin" []

# Manage applications configuration offline/administratively
export extern "argocd admin app" [
  ...args: string # Administrative app subcommand arguments
]

# Manage clusters configuration administratively
export extern "argocd admin cluster" [
  ...args: string # Administrative cluster subcommand arguments
]

# Starts Argo CD Web UI locally via port-forwarding / core mode
export extern "argocd admin dashboard" [
  --address: string # Listen address for local dashboard server (default 'localhost')
  --port: int # Listen port for local dashboard server (default 8080)
]

# Export all Argo CD resources (projects, apps, secrets, configmaps) to stdout or file
export extern "argocd admin export" [
  --out(-o): path # Write exported YAML stream to file (default '-' for stdout)
]

# Import all Argo CD resources from stdin or exported backup file
export extern "argocd admin import" [
  input_file?: path # Backup YAML file to import (or '-' for stdin)
  --dry-run # Print diff/summary without modifying cluster resources
  --ignore-tracking # Do not import resource tracking annotations
  --prune # Prune existing Argo CD objects not present in the import stream
  --stop-operation # Stop any active Application sync operations during import
  --verbose # Verbose import status output
]

# Print the initial admin password from argocd-initial-admin-secret in Kubernetes
export extern "argocd admin initial-password" [
  --namespace(-n): string # Namespace where Argo CD is installed (default 'argocd')
]

# Tools for troubleshooting and testing Argo CD Notifications configurations
export extern "argocd admin notifications" [
  ...args: string # Administrative notifications subcommand arguments
]

# Manage projects configuration administratively
export extern "argocd admin proj" [
  ...args: string # Administrative proj subcommand arguments
]

# Manage repositories configuration administratively
export extern "argocd admin repo" [
  ...args: string # Administrative repo subcommand arguments
]

# Validate and inspect Argo CD argocd-cm / argocd-rbac-cm settings
export extern "argocd admin settings" [
  ...args: string # Administrative settings subcommand arguments
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
