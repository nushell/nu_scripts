# Completions for Helm Kubernetes package manager CLI

const HELM_OUTPUT_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    table: "Formatted human-readable ASCII table"
    json: "JSON structure"
    yaml: "YAML document"
  }
}

const HELM_HISTORY_FORMATS = {
  options: {case_sensitive: false}
  completions: {
    table: "Formatted human-readable ASCII table"
    json: "JSON array of revisions"
    yaml: "YAML list of revisions"
  }
}

def helm-kubeconfig-paths [kc_param: any, buf: string]: nothing -> list<string> {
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
    let env_paths = if ($env_kc | is-not-empty) {
      $env_kc | split row ":" | where {|p| ($p | is-not-empty) and ($p | path exists) }
    } else {
      []
    }
    let home_dir = ($env | get -o HOME | default ($nu | get -o home-dir | default ""))
    let default_kc = if ($home_dir | is-not-empty) {
      let p = ($home_dir | path join ".kube" "config")
      if ($p | path exists) { [$p] } else { [] }
    } else {
      []
    }
    let local_kc = if ("kubeconfig" | path exists) { ["kubeconfig"] } else { [] }
    $local_kc | append $env_paths | append $default_kc | uniq
  }
}

# Discover Kubernetes contexts from --kubeconfig, $KUBECONFIG, or ~/.kube/config
@refresh --watch [kubeconfig ~/.kube/config]
def helm-kube-contexts [--kubeconfig: string, buffer?: string]: nothing -> table<value: string, description: string> {
  let files = (helm-kubeconfig-paths $kubeconfig ($buffer | default ""))
  $files | each {|f|
    try {
      let doc = (open --raw $f | from yaml)
      let current = ($doc | get -o "current-context" | default "" | into string)
      let ctxs = ($doc | get -o contexts | default [])
      if (($ctxs | describe) =~ '^(list|table)') {
        $ctxs | each {|c|
          let cname = ($c | get -o name | default "" | into string)
          let cluster = ($c | get -o context | default {} | get -o cluster | default "" | into string)
          let ns = ($c | get -o context | default {} | get -o namespace | default "" | into string)
          if ($cname | is-not-empty) {
            let marker = if $cname == $current { " (current)" } else { "" }
            let detail = if ($ns | is-not-empty) { $"cluster=($cluster), ns=($ns)" } else { $"cluster=($cluster)" }
            {value: $cname, description: $"($detail)($marker)"}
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

# Discover Kubernetes namespaces configured in kubeconfig plus standard cluster namespaces
@refresh --watch [kubeconfig ~/.kube/config]
def helm-kube-namespaces [--kubeconfig: string, buffer?: string]: nothing -> table<value: string, description: string> {
  let files = (helm-kubeconfig-paths $kubeconfig ($buffer | default ""))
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
    {value: "default", description: "Default Kubernetes namespace"}
    {value: "kube-system", description: "Kubernetes control-plane and system components"}
    {value: "kube-public", description: "World-readable cluster information namespace"}
    {value: "kube-node-lease", description: "Node heartbeat lease namespace"}
  ]
  $from_kc | append $defaults | uniq-by value
}

def helm-repo-config-paths [rc_param: any, buf: string]: nothing -> list<string> {
  let explicit = if ($rc_param != null) and (($rc_param | into string | str trim) != "") {
    [$rc_param | into string]
  } else {
    let toks = ($buf | str trim | split row -r '\s+' | where {|_w| $_w != "" })
    let n = ($toks | length)
    mut found = []
    mut i = 0
    while $i < $n {
      let t = ($toks | get $i)
      if ($t == "--repository-config") and (($i + 1) < $n) {
        $found = ($found | append ($toks | get ($i + 1)))
        $i = $i + 2
      } else if ($t | str starts-with "--repository-config=") {
        $found = ($found | append ($t | str replace "--repository-config=" ""))
        $i = $i + 1
      } else {
        $i = $i + 1
      }
    }
    $found
  }
  let env_rc = ($env | get -o HELM_REPOSITORY_CONFIG | default "" | into string)
  let home_dir = ($env | get -o HOME | default ($nu | get -o home-dir | default ""))
  let candidates = (
    $explicit
    | append (if ($env_rc | is-not-empty) { [$env_rc] } else { [] })
    | append ["repositories.yaml" "repositories.yml"]
    | append (if ($home_dir | is-not-empty) {
      [
        ($home_dir | path join ".config" "helm" "repositories.yaml")
        ($home_dir | path join "Library" "Preferences" "helm" "repositories.yaml")
      ]
    } else { [] })
  )
  $candidates | where {|p| $p | path exists } | uniq
}

# Discover configured Helm chart repositories from repositories.yaml
@refresh --watch [repositories.yaml repositories.yml ~/.config/helm/repositories.yaml]
def helm-repos [--repository-config: string, buffer?: string]: nothing -> table<value: string, description: string> {
  let files = (helm-repo-config-paths $repository_config ($buffer | default ""))
  $files | each {|f|
    try {
      let repos = (open $f | get -o repositories | default [])
      if (($repos | describe) =~ '^(list|table)') {
        $repos | each {|r|
          let rname = ($r | get -o name | default "" | into string)
          let rurl = ($r | get -o url | default "" | into string)
          if ($rname | is-not-empty) {
            {value: $rname, description: $rurl}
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

# Discover repo/chart references and local charts from repositories.yaml, repo index files, and Chart.yaml
@refresh --watch [Chart.yaml Chart.yml repositories.yaml repositories.yml ~/.config/helm/repositories.yaml]
def helm-charts [--repository-config: string, --repository-cache: string, buffer?: string]: nothing -> table<value: string, description: string> {
  let repos = (helm-repos --repository-config $repository_config $buffer)
  let repo_url_map = ($repos | reduce -f {} {|it, acc| $acc | upsert $it.value $it.description })

  let chart_files = (
    ["Chart.yaml" "Chart.yml"]
    | where {|p| $p | path exists }
    | append (
      try {
        %ls charts
        | where type == dir
        | each {|d|
          let c1 = ($d.name | path join "Chart.yaml")
          if ($c1 | path exists) { $c1 } else { null }
        }
        | compact
      } catch { [] }
    )
  )

  let from_chart_yaml = (
    $chart_files | each {|cf|
      try {
        let doc = (open $cf)
        let cname = ($doc | get -o name | default "" | into string)
        let cver = ($doc | get -o version | default "" | into string)
        let chart_dir = ($cf | path dirname)
        let self_entry = if ($cname | is-not-empty) {
          let target = if ($chart_dir == "") or ($chart_dir == ".") { "." } else { $"./($chart_dir)" }
          [{value: $target, description: $"Local chart ($cname) ($cver) \(($cf)\)"}]
        } else {
          []
        }
        let deps = ($doc | get -o dependencies | default [])
        let dep_entries = if (($deps | describe) =~ '^(list|table)') {
          $deps | each {|dep|
            let dname = ($dep | get -o name | default "" | into string)
            let drepo = ($dep | get -o repository | default "" | into string)
            let dver = ($dep | get -o version | default "" | into string)
            if ($dname | is-empty) {
              []
            } else if ($drepo | str starts-with "@") {
              let alias_repo = ($drepo | str substring 1..)
              [{value: $"($alias_repo)/($dname)", description: $"Chart dependency ($dver) in ($cf)"}]
            } else {
              let matched_repos = (
                $repos
                | where {|r| ($r.description | str trim -r -c '/') == ($drepo | str trim -r -c '/') }
                | get value
              )
              if ($matched_repos | is-not-empty) {
                $matched_repos | each {|mr|
                  {value: $"($mr)/($dname)", description: $"Chart dependency ($dver) from ($mr)"}
                }
              } else if ($repos | is-not-empty) {
                $repos | each {|mr|
                  {value: $"($mr.value)/($dname)", description: $"Chart ($dname) ($dver) via ($mr.value)"}
                }
              } else {
                [{value: $dname, description: $"Chart dependency ($dver) in ($cf)"}]
              }
            }
          } | flatten
        } else {
          []
        }
        $self_entry | append $dep_entries
      } catch { [] }
    } | flatten
  )

  let cache_dirs = (
    (if ($repository_cache != null) and ($repository_cache != "") { [$repository_cache] } else { [] })
    | append (if (($env | get -o HELM_REPOSITORY_CACHE | default "") != "") { [$env.HELM_REPOSITORY_CACHE] } else { [] })
    | append ["."]
    | where {|d| $d | path exists }
    | uniq
  )
  let from_indices = (
    $cache_dirs | each {|cd|
      let idx_files = (try { %ls $cd | where type == file | get name | where {|n| ($n | path basename) =~ '-index\.ya?ml$' } } catch { [] })
      $idx_files | each {|idx_f|
        let repo_name = (($idx_f | path basename) | str replace -r '-index\.ya?ml$' '')
        try {
          let entries = (open $idx_f | get -o entries | default {})
          if (($entries | describe) =~ '^record') {
            $entries | transpose ch versions | each {|row|
              let desc = (
                try {
                  let first_v = ($row.versions | first)
                  let ver = ($first_v | get -o version | default "")
                  let summary = ($first_v | get -o description | default $"Chart in ($repo_name)")
                  $"($summary) \(($ver)\)"
                } catch { $"Chart in ($repo_name)" }
              )
              {value: $"($repo_name)/($row.ch)", description: $desc}
            }
          } else {
            []
          }
        } catch { [] }
      } | flatten
    } | flatten
  )

  let repo_prefixes = (
    $repos | each {|r|
      {value: $"($r.value)/", description: $"Charts in repository ($r.value) \(($r.description)\)"}
    }
  )
  let _ = $repo_url_map
  $from_indices | append $from_chart_yaml | append $repo_prefixes | uniq-by value
}

def helm-flatten-yaml-keys [node: any, prefix: string, src_label: string]: nothing -> list<record<value: string, description: string>> {
  let dtype = ($node | describe)
  if ($dtype =~ '^record') {
    $node | transpose k v | each {|row|
      let key_path = if ($prefix | is-empty) { $row.k } else { $"($prefix).($row.k)" }
      let vtype = ($row.v | describe)
      if ($vtype =~ '^record') {
        [{value: $key_path, description: $"Map in ($src_label)"}]
        | append (helm-flatten-yaml-keys $row.v $key_path $src_label)
      } else if ($vtype =~ '^(list|table)') {
        let len = ($row.v | length)
        let first_nested = if $len > 0 and ((($row.v | first) | describe) =~ '^record') {
          helm-flatten-yaml-keys ($row.v | first) $"($key_path)[0]" $src_label
        } else {
          []
        }
        [{value: $key_path, description: $"List [($len) items] in ($src_label)"}]
        | append $first_nested
      } else {
        let preview = ($row.v | default "null" | into string | str substring 0..40)
        [{value: $key_path, description: $"Default: ($preview) \(($src_label)\)"}]
      }
    } | flatten
  } else {
    []
  }
}

def helm-candidate-values-files [values_param: any, buf: string]: nothing -> list<string> {
  let from_param = if ($values_param == null) {
    []
  } else if (($values_param | describe) =~ '^(list|table)') {
    $values_param | each {|x| $x | into string }
  } else {
    [$values_param | into string]
  }
  let toks = ($buf | str trim | split row -r '\s+' | where {|_w| $_w != "" })
  let n = ($toks | length)
  mut explicit_vals = []
  mut chart_dirs = []
  mut i = 1
  while $i < $n {
    let t = ($toks | get $i)
    if ($t == "-f") or ($t == "--values") {
      if ($i + 1) < $n {
        $explicit_vals = ($explicit_vals | append ($toks | get ($i + 1)))
      }
      $i = $i + 2
    } else if ($t | str starts-with "--values=") {
      $explicit_vals = ($explicit_vals | append ($t | str replace "--values=" ""))
      $i = $i + 1
    } else if (not ($t | str starts-with "-")) and ($t | path exists) and ((try { $t | path type } catch { "" }) == "dir") {
      $chart_dirs = ($chart_dirs | append $t)
      $i = $i + 1
    } else {
      $i = $i + 1
    }
  }
  let dir_vals = (
    $chart_dirs | each {|d|
      [($d | path join "values.yaml") ($d | path join "values.yml")]
      | where {|p| $p | path exists }
    } | flatten
  )
  let cwd_vals = (["values.yaml" "values.yml"] | where {|p| $p | path exists })
  ($explicit_vals | append $from_param | where {|p| $p | path exists })
  | append $dir_vals
  | append $cwd_vals
  | uniq
}

# Discover dot-separated value paths from values.yaml in the chart directory, -f/--values, or cwd
@refresh --watch [values.yaml values.yml Chart.yaml]
def helm-value-paths [--values: any, buffer?: string]: nothing -> table<value: string, description: string> {
  let files = (helm-candidate-values-files $values ($buffer | default ""))
  $files | each {|f|
    let label = ($f | path basename)
    try {
      let doc = (open --raw $f | from yaml)
      helm-flatten-yaml-keys $doc "" $label
    } catch { [] }
  } | flatten | uniq-by value
}

type helm-set-kv = list<[key: string@helm-value-paths.value | string "=" value: text]> | [key: string@helm-value-paths.value | string "=" value: text]
type helm-set-single-kv = [key: string@helm-value-paths.value | string "=" value: text]
type helm-set-file-kv = list<[key: string@helm-value-paths.value | string "=" file: path]> | [key: string@helm-value-paths.value | string "=" file: path]

# Chart repository TLS and authentication options
type helm-chart-fetch-flags = (
  --ca-file: path # Verify certificates of HTTPS-enabled servers using this CA bundle
  --cert-file: path # Identify HTTPS client using this SSL certificate file
  --devel # Use development versions, too (equivalent to version '>0.0.0-0')
  --insecure-skip-tls-verify # Skip TLS certificate checks for the chart download
  --key-file: path # Identify HTTPS client using this SSL key file
  --keyring: path # Location of public keys used for verification (default ~/.gnupg/pubring.gpg)
  --pass-credentials # Pass credentials to all domains
  --password: string # Chart repository password where to locate the requested chart
  --plain-http # Use insecure HTTP connections for the chart download
  --repo: string # Chart repository URL where to locate the requested chart
  --username: string # Chart repository username where to locate the requested chart
  --verify # Verify the package before using it
  --version: string # Specify a version constraint for the chart version to use
)

# Value override options (--values, --set, --set-string, --set-file, --set-json, --set-literal)
type helm-value-override-flags = (
  --set*: helm-set-kv # Set values on the command line (can specify multiple or separate values with commas: key1=val1,key2=val2)
  --set-file*: helm-set-file-kv # Set values from respective files specified via the command line (key1=path1,key2=path2)
  --set-json*: helm-set-single-kv # Set JSON values on the command line (key=jsonval)
  --set-literal*: helm-set-single-kv # Set a literal STRING value on the command line without type coercion
  --set-string*: helm-set-kv # Set STRING values on the command line (key1=val1,key2=val2)
  --values(-f)*: path # Specify values in a YAML file or a URL (can specify multiple)
)

# Release deployment lifecycle options
type helm-deploy-flags = (
  --atomic # If set, limit installation/upgrade process to roll back changes made in case of failed operation
  --cleanup-on-fail # Allow deletion of new resources created in this operation when it fails
  --create-namespace # Create the release namespace if not present
  --dependency-update # Update dependencies if they are missing before installing the chart
  --description: string # Add a custom description to the release revision
  --disable-openapi-validation # If set, the operation will not validate rendered templates against the Kubernetes OpenAPI Schema
  --dry-run?: string@[none client server] # Simulate an operation ('client' or 'server' validation)
  --enable-dns # Enable DNS lookups when rendering templates
  --force # Force resource updates through a replacement strategy
  --hide-notes # If set, do not show notes in operation output
  --labels(-l)*: [key: string "=" value: text] # Labels that would be added to release metadata
  --no-hooks # Prevent hooks from running during the release operation
  --output(-o): string@$HELM_OUTPUT_FORMATS # Prints the output in the specified format
  --post-renderer: path | string # The path to an executable to be used for post rendering
  --post-renderer-args*: string # An argument to the post-renderer (can specify multiple)
  --render-subchart-notes # If set, render subchart notes along with the parent
  --skip-crds # If set, no CRDs will be installed; by default, CRDs are installed if not already present
  --skip-schema-validation # If set, disables JSON schema validation against values.schema.json
  --take-ownership # If set, install/upgrade will ignore the check for helm annotations and take ownership of existing resources
  --timeout: string # Time to wait for any individual Kubernetes operation (like Jobs for hooks) (default 5m0s)
  --wait # If set, will wait until all Pods, PVCs, Services, and minimum number of Pods of a Deployment are ready
  --wait-for-jobs # If set and --wait enabled, will wait until all Jobs have been completed before marking release as successful
)

# The Kubernetes package manager
@global
export extern helm [
  --burst-limit: int # Client-side default throttling limit (default 100)
  --debug # Enable verbose output
  --help(-h) # Help for helm
  --kube-apiserver: string # The address and the port for the Kubernetes API server
  --kube-as-group*: string # Group to impersonate for the operation, this flag can be repeated to specify multiple groups
  --kube-as-user: string # Username to impersonate for the operation
  --kube-ca-file: path # The certificate authority file for the Kubernetes API server connection
  --kube-context: string@helm-kube-contexts.value | string # Name of the kubeconfig context to use
  --kube-insecure-skip-tls-verify # If true, the Kubernetes API server's certificate will not be checked for validity
  --kube-tls-server-name: string # Server name to use for Kubernetes API server certificate validation
  --kube-token: string # Bearer token used for authentication
  --kubeconfig: path # Path to the kubeconfig file
  --namespace(-n): string@helm-kube-namespaces.value | string # Namespace scope for this request
  --qps: number # Queries per second used when communicating with the Kubernetes API
  --registry-config: path # Path to the registry config file
  --repository-cache: directory # Path to the directory containing cached repository indexes
  --repository-config: path # Path to the file containing repository names and URLs
]

# Install a chart into a Kubernetes cluster
@example "Install a helm chart" "helm install <name> <repository_name>/<chart_name>"
@example "Install a helm chart from an unpacked chart directory" "helm install <name> <path_to_source_directory>"
@example "Install a helm chart from a URL" "helm install <package_name> <https_example_com_charts_packagename-1_2_3_tgz>"
@example "Install a helm chart and generate a name" "helm install <repository_name>/<chart_name> -g"
@example "Simulate an install without actually doing it" "helm install <name> <repository_name>/<chart_name> --dry-run"
@example "Install a helm chart with custom values" "helm install <name> <repository_name>/<chart_name> --set <parameter1>=<value1>,<parameter2>=<value2>"
@example "Install a helm chart passing a custom values file" "helm install <name> <repository_name>/<chart_name> -f <path_to_values_yaml>"
export extern "helm install" [
  name_or_chart: string@helm-charts.value | path | string # Release name (or chart when --generate-name is set)
  chart?: string@helm-charts.value | path | string # Chart reference ('repo/chart'), archive path, URL, or directory
  ...helm-chart-fetch-flags
  ...helm-value-override-flags
  ...helm-deploy-flags
  --generate-name(-g) # Generate the release name (and omit the NAME parameter)
  --name-template: string # Specify template used to name the release
  --replace # Re-use the given name, only if that name is a deleted release which remains in the history
]

# Upgrade a release to a new version of a chart
@example "Upgrade a release to the latest version of a chart" "helm upgrade <release_name> <repository_name>/<chart_name>"
@example "Upgrade a release from an unpacked chart directory" "helm upgrade <release_name> <path_to_source_directory>"
@example "Upgrade a release, or install it if it does not exist yet" "helm upgrade -i <release_name> <repository_name>/<chart_name>"
@example "Upgrade a release to a specific chart version" "helm upgrade <release_name> <repository_name>/<chart_name> --version <chart_version>"
@example "Upgrade a release in a specific namespace" "helm upgrade <release_name> <repository_name>/<chart_name> -n <namespace>"
@example "Upgrade a release with custom values" "helm upgrade <release_name> <repository_name>/<chart_name> --set <parameter1>=<value1>,<parameter2>=<value2>"
@example "Upgrade a release passing a custom values file" "helm upgrade <release_name> <repository_name>/<chart_name> -f <path_to_values_yaml>"
@example "Simulate an upgrade without actually doing it" "helm upgrade <release_name> <repository_name>/<chart_name> --dry-run"
export extern "helm upgrade" [
  release: string # Release name to upgrade
  chart: string@helm-charts.value | path | string # Chart reference ('repo/chart'), archive path, URL, or directory
  ...helm-chart-fetch-flags
  ...helm-value-override-flags
  ...helm-deploy-flags
  --history-max: int # Limit the maximum number of revisions saved per release (0 for no limit)
  --install(-i) # If a release by this name doesn't already exist, run an install
  (--reset-then-reuse-values | --reset-values | --reuse-values)?
]

# Uninstall one or more releases from Kubernetes
export extern "helm uninstall(del delete un)" [
  ...release_names: string # Release name(s) to uninstall
  --cascade: string@[background orphan foreground] # Cascade deletion policy (default 'background')
  --description: string # Add a custom description to the uninstall record
  --dry-run # Simulate a uninstall
  --ignore-not-found # Treat 'release not found' as a successful uninstall
  --keep-history # Remove all associated resources and mark the release as deleted, but retain the release history
  --no-hooks # Prevent hooks from running during uninstallation
  --timeout: string # Time to wait for any individual Kubernetes operation (default 5m0s)
  --wait # If set, will wait until all the resources are deleted before returning
]

# Roll back a release to a previous revision
export extern "helm rollback" [
  release: string # Release name to roll back
  revision?: int # Revision number to roll back to (defaults to previous revision)
  --cleanup-on-fail # Allow deletion of new resources created in this rollback when rollback fails
  --dry-run # Simulate a rollback
  --force # Force resource update through delete/recreate if needed
  --history-max: int # Limit the maximum number of revisions saved per release
  --no-hooks # Prevent hooks from running during rollback
  --recreate-pods # Performs pods restart for the resource if applicable
  --timeout: string # Time to wait for any individual Kubernetes operation (default 5m0s)
  --wait # If set, will wait until all Pods, PVCs, and Services are in a ready state
  --wait-for-jobs # If set and --wait enabled, will wait until all Jobs have been completed
]

# List releases
export extern "helm list(ls)" [
  --all(-a) # Show all releases without any filter applied
  --all-namespaces(-A) # List releases across all namespaces
  --date(-d) # Sort by release date
  --deployed # Show deployed releases
  --failed # Show failed releases
  --filter(-f): string # A regular expression (Perl compatible) to filter releases by name
  --max(-m): int # Maximum number of releases to fetch (default 256)
  --no-headers # Don't print headers when using the default output format
  --offset: int # Next release index in the list, used to offset from start value
  --output(-o): string@$HELM_OUTPUT_FORMATS # Prints the output in the specified format
  --pending # Show pending releases
  --reverse(-r) # Reverse the sort order
  --selector(-l): string # Selector (label query) to filter on, supports '=', '==', and '!='
  --short(-q) # Output short (quiet) listing format
  --superseded # Show superseded releases
  --time-format: string # Format time using Golang time layout string
  --uninstalled # Show uninstalled releases (if 'helm uninstall --keep-history' was used)
  --uninstalling # Show releases that are currently being uninstalled
]

# Display the status of the named release
export extern "helm status" [
  release_name: string # Release name to inspect
  --output(-o): string@$HELM_OUTPUT_FORMATS # Prints the output in the specified format
  --revision: int # If set, display the status of the named release with revision
  --show-desc # If set, display the description message of the named release
  --show-resources # If set, display the resources of the named release
]

# Fetch release history
export extern "helm history(hist)" [
  release_name: string # Release name whose revision history to display
  --max: int # Maximum number of revision to include in history (default 256)
  --output(-o): string@$HELM_HISTORY_FORMATS # Prints the output in the specified format
]

# Run tests for a release
export extern "helm test" [
  release: string # Release name to run test hooks against
  --filter*: string # Specify tests by attribute (currently 'name') using attribute=value syntax or '!attribute=value'
  --logs # Dump the logs from test pods (this runs after all tests are complete, but before any cleanup)
  --timeout: string # Time to wait for any individual Kubernetes operation (default 5m0s)
]

# Download extended information of a named release
@example "Download helm chart as a `.tar` archive" "helm get <chart_release_name>"
export extern "helm get" []

# Download all information for a named release
export extern "helm get all" [
  release_name: string # Release name to query
  --revision: int # Get the named release with revision
  --template: string # Go template for formatting the output
]

# Download all hooks for a named release
export extern "helm get hooks" [
  release_name: string # Release name to query
  --revision: int # Get the named release with revision
]

# Download the manifest for a named release
export extern "helm get manifest" [
  release_name: string # Release name to query
  --revision: int # Get the named release with revision
]

# This command fetches metadata for a given release
export extern "helm get metadata" [
  release_name: string # Release name to query
  --output(-o): string@$HELM_OUTPUT_FORMATS # Prints the output in the specified format
  --revision: int # Get the named release with revision
]

# Download the notes for a named release
export extern "helm get notes" [
  release_name: string # Release name to query
  --revision: int # Get the named release with revision
]

# Download the values file for a named release
export extern "helm get values" [
  release_name: string # Release name to query
  --all(-a) # Dump all (computed) values, including chart defaults
  --output(-o): string@$HELM_OUTPUT_FORMATS # Prints the output in the specified format
  --revision: int # Get the named release with revision
]

# Show information of a chart
export extern "helm show(inspect)" []

# Show all information of the chart
export extern "helm show all" [
  chart: string@helm-charts.value | path | string # Chart reference ('repo/chart'), archive, URL, or directory
  ...helm-chart-fetch-flags
  --jsonpath: string # Supply a JSONPath expression to filter the output
]

# Show the chart's definition (Chart.yaml)
export extern "helm show chart" [
  chart: string@helm-charts.value | path | string # Chart reference ('repo/chart'), archive, URL, or directory
  ...helm-chart-fetch-flags
]

# Show the chart's CRDs
export extern "helm show crds" [
  chart: string@helm-charts.value | path | string # Chart reference ('repo/chart'), archive, URL, or directory
  ...helm-chart-fetch-flags
]

# Show the chart's README
export extern "helm show readme" [
  chart: string@helm-charts.value | path | string # Chart reference ('repo/chart'), archive, URL, or directory
  ...helm-chart-fetch-flags
]

# Show the chart's default values (values.yaml)
export extern "helm show values" [
  chart: string@helm-charts.value | path | string # Chart reference ('repo/chart'), archive, URL, or directory
  ...helm-chart-fetch-flags
  --jsonpath: string # Supply a JSONPath expression to filter the output
]

# Locally render templates without installing into Kubernetes
export extern "helm template" [
  name_or_chart: string@helm-charts.value | path | string # Release name (or chart when --generate-name is set)
  chart?: string@helm-charts.value | path | string # Chart reference ('repo/chart'), archive, URL, or directory
  ...helm-chart-fetch-flags
  ...helm-value-override-flags
  --api-versions(-a)*: string # Kubernetes API versions used for Capabilities.APIVersions
  --create-namespace # Create the release namespace if not present
  --dependency-update # Update dependencies if they are missing before rendering the chart
  --dry-run?: string@[none client server] # Set dry-run mode ('client' or 'server' cluster lookup)
  --enable-dns # Enable DNS lookups when rendering templates
  --generate-name(-g) # Generate the name (and omit the NAME parameter)
  --include-crds # Include CRDs in the templated output
  --is-upgrade # Set .Release.IsUpgrade instead of .Release.IsInstall
  --kube-version: string # Kubernetes version used for Capabilities.KubeVersion
  --name-template: string # Specify template used to name the release
  --no-hooks # Prevent hooks from being rendered in output
  --output-dir: directory # Writes the executed templates to files in output-dir instead of stdout
  --post-renderer: path | string # The path to an executable to be used for post rendering
  --post-renderer-args*: string # An argument to the post-renderer (can specify multiple)
  --release-name # Use release name in the output-dir path
  --render-subchart-notes # If set, render subchart notes along with the parent
  --show-only(-s)*: string # Only show manifests rendered from the given templates
  --skip-schema-validation # If set, disables JSON schema validation
  --skip-tests # Skip tests from templated output
  --validate # Validate your manifests against the current Kubernetes cluster you are pointing at
]

# Examine a chart for possible issues
export extern "helm lint" [
  ...paths: directory # Path(s) to chart directories or archives to lint
  ...helm-value-override-flags
  --quiet # Print only warnings and errors
  --skip-schema-validation # If set, disables JSON schema validation
  --strict # Fail on lint warnings
  --with-subcharts # Lint dependent charts
]

# Package a chart directory into a versioned chart archive
export extern "helm package" [
  ...chart_paths: directory # Chart directory path(s) to package
  --app-version: string # Set the appVersion on the chart to this version
  --ca-file: path # Verify certificates of HTTPS-enabled servers using this CA bundle
  --cert-file: path # Identify HTTPS client using this SSL certificate file
  --dependency-update(-u) # Update dependencies from 'Chart.yaml' to dir 'charts/' before packaging
  --destination(-d): directory # Location to write the chart `.tgz` archive (default '.')
  --insecure-skip-tls-verify # Skip TLS certificate checks for chart downloads
  --key: string # Name of the key to use when signing (required if --sign is true)
  --key-file: path # Identify HTTPS client using this SSL key file
  --keyring: path # Location of a public keyring
  --passphrase-file: path # Location of a file which contains the passphrase for the signing key
  --plain-http # Use insecure HTTP connections for chart downloads
  --sign # Use a PGP private key to sign this package
  --version: string # Set the version on the chart to this semver version
]

# Download a chart from a repository and (optionally) unpack it in local directory
export extern "helm pull(fetch)" [
  ...chart_urls_or_repos: string@helm-charts.value | string # Chart URL or 'repo/chart' reference(s)
  ...helm-chart-fetch-flags
  --destination(-d): directory # Location to write the chart (ifuntarred, untardir takes precedence)
  --prov # Fetch the provenance file, but don't perform verification
  --untar # If set to true, will untar the chart after downloading it
  --untardir: directory # If untar is specified, this flag specifies the name of the directory into which the chart is expanded
]

# Push a chart archive to an OCI remote registry
export extern "helm push" [
  chart: path # Packaged chart `.tgz` archive to push
  remote: string # Target OCI registry URI ('oci://...')
  --ca-file: path # Verify certificates of HTTPS-enabled servers using this CA bundle
  --cert-file: path # Identify registry client using this SSL certificate file
  --insecure-skip-tls-verify # Skip TLS certificate checks for the chart upload
  --key-file: path # Identify registry client using this SSL key file
  --plain-http # Use insecure HTTP connections for the chart upload
]

# Verify that a chart at the given path has been signed and is valid
export extern "helm verify" [
  chart_path: path # Path to the chart archive `.tgz` file to verify
  --keyring: path # Keyring containing PGP public keys
]

# Create a new chart directory with the given name
@example "Create a helm chart" "helm create <chart_name>"
export extern "helm create" [
  name: string # Name or path of the new chart directory to create
  --starter(-p): string # The name or absolute path to Helm starter scaffold
]

# Helm client environment information
export extern "helm env" [
]

# Print the client version information
export extern "helm version" [
  --short # Print the version number only
  --template: string # Template for version string format
]

# Search for a keyword in charts
export extern "helm search" []

# Search for charts in the Artifact Hub or your own hub instance
export extern "helm search hub" [
  keyword?: string # Keyword to search for on Artifact Hub
  --endpoint: string # Hub instance to query for charts (default 'https://hub.helm.sh')
  --list-repo-url # Print charts repository URL
  --max-col-width: int # Maximum column width for output table (default 50)
  --output(-o): string@$HELM_OUTPUT_FORMATS # Prints the output in the specified format
]

# Search repositories for a keyword in charts
export extern "helm search repo" [
  keyword?: string@helm-charts.value | string # Keyword or repo/chart prefix to search
  --devel # Use development versions (alpha, beta, and release candidate releases), too
  --max-col-width: int # Maximum column width for output table (default 50)
  --output(-o): string@$HELM_OUTPUT_FORMATS # Prints the output in the specified format
  --regexp(-r) # Use regular expressions for searching repositories you have added
  --version: string # Search using semantic versioning constraints on repositories you have added
  --versions(-l) # Show the long listing, with each version of each chart on its own line
]

# Add, list, remove, update, and index chart repositories
export extern "helm repo" []

# Add a chart repository
@example "Add a new helm repository" "helm repo add <repository_name>"
export extern "helm repo add" [
  name: string # Local alias for the chart repository
  url: string # Chart repository URL
  --allow-deprecated-repos # By default, this command will not allow adding official repos that have been permanently deleted
  --ca-file: path # Verify certificates of HTTPS-enabled servers using this CA bundle
  --cert-file: path # Identify HTTPS client using this SSL certificate file
  --force-update # Replace (overwrite) the repo if it already exists
  --insecure-skip-tls-verify # Skip TLS certificate checks for the repository
  --key-file: path # Identify HTTPS client using this SSL key file
  --no-update # Raise error if repo is already registered
  --pass-credentials # Pass credentials to all domains
  --password: string # Chart repository password
  --password-stdin # Read chart repository password from stdin
  --plain-http # Use insecure HTTP connections
  --username: string # Chart repository username
]

# List chart repositories
@example "List helm repositories" "helm repo ls"
export extern "helm repo list(ls)" [
  --output(-o): string@$HELM_OUTPUT_FORMATS # Prints the output in the specified format
]

# Remove one or more chart repositories
@example "Delete a helm repository" "helm repo rm <repository_name>"
export extern "helm repo remove(rm)" [
  ...names: string@helm-repos.value | string # Configured repository name(s) to remove
]

# Generate an index file given a directory containing packaged charts
export extern "helm repo index" [
  dir: directory # Directory containing packaged `.tgz` charts to index
  --merge: path # Merge the generated index with the given index.yaml file
  --url: string # Base URL of chart repository for download entries
]

# Update information of available charts locally from chart repositories
export extern "helm repo update(up)" [
  ...names: string@helm-repos.value | string # Optional specific repository name(s) to update
  --fail-on-repo-update-fail # Update fails if any of the repository updates fail
]

# Perform a client operation on an OCI registry
export extern "helm registry" []

# Log in to a registry
export extern "helm registry login" [
  host: string # OCI registry hostname (optionally with port)
  --ca-file: path # Verify certificates of HTTPS-enabled servers using this CA bundle
  --cert-file: path # Identify registry client using this SSL certificate file
  --insecure # Allow connections to TLS registry without certs
  --key-file: path # Identify registry client using this SSL key file
  --password(-p): string # Registry password or identity token
  --password-stdin # Take the password or identity token from stdin
  --plain-http # Use insecure HTTP connections
  --username(-u): string # Registry username
]

# Log out from a registry
export extern "helm registry logout" [
  host: string # OCI registry hostname to log out from
]

# Manage a chart's dependencies
@example "Update helm dependencies" "helm dep up"
export extern "helm dependency(dep dependencies)" []

# Rebuild the charts/ directory based on the Chart.lock file
export extern "helm dependency build" [
  chart?: directory # Path to the chart directory (default '.')
  --keyring: path # Keyring containing public keys
  --skip-refresh # Do not refresh the local repository cache
  --verify # Verify the packages against signatures
]

# List the dependencies for the given chart
export extern "helm dependency list(ls)" [
  chart?: directory # Path to the chart directory (default '.')
  --max-col-width: int # Maximum column width for output table (default 80)
]

# Update charts/ based on the contents of Chart.yaml
export extern "helm dependency update(up)" [
  chart?: directory # Path to the chart directory (default '.')
  --keyring: path # Keyring containing public keys
  --skip-refresh # Do not refresh the local repository cache
  --verify # Verify the packages against signatures
]

# Install, list, or uninstall Helm plugins
export extern "helm plugin" []

# Install a Helm plugin from a local path or VCS URL
export extern "helm plugin install" [
  ...paths_or_urls: path | string # Local directory, archive, or VCS URL(s)
  --verify # Verify the plugin signature before installing
  --version: string # Specify a version constraint (tag/branch/commit or semver)
]

# List installed Helm plugins
export extern "helm plugin list(ls)" [
]

# Uninstall one or more Helm plugins
export extern "helm plugin uninstall(rm remove)" [
  ...plugins: string # Installed plugin name(s) to remove
]

# Update one or more Helm plugins
export extern "helm plugin update(up)" [
  ...plugins: string # Installed plugin name(s) to update
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
