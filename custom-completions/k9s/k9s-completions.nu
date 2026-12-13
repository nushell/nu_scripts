# Completions for k9s (derailed/k9s: cmd/{root,info,version}.go & internal/config/flags.go).

const K9S_LOG_LEVELS = {
    error: "Log error events only"
    warn: "Log warnings and errors"
    info: "Log informational, warning, and error events (default)"
    debug: "Log verbose debug traces"
}

const K9S_SHELLS = {
    bash: "Bourne Again SHell completions"
    zsh: "Z shell completions"
    fish: "Friendly Interactive SHell completions"
    powershell: "PowerShell completions"
}

def k9s-kubeconfig-files []: nothing -> list<string> {
    let env_kc = ($env.KUBECONFIG? | default "")
    if ($env_kc | is-not-empty) {
        $env_kc | split row (char esep) | where {|p| ($p | is-not-empty) and ($p | path exists) }
    } else {
        let def_kc = ($nu.home-dir | path join ".kube" "config")
        if ($def_kc | path exists) { [$def_kc] } else { [] }
    }
}

# Read kubeconfig contexts directly from YAML without spawning kubectl
@refresh 10sec
def k9s-contexts []: nothing -> table<value: string, description: string> {
    mut rows = []
    for f in (k9s-kubeconfig-files) {
        let parsed = try { open --raw $f | from yaml } catch { {} }
        let ctxs = ($parsed.contexts? | default [])
        for c in $ctxs {
            let name = ($c.name? | default "")
            if ($name | is-not-empty) {
                let cluster = ($c.context?.cluster? | default "")
                let ns = ($c.context?.namespace? | default "default")
                $rows = ($rows | append {value: $name, description: $"cluster=($cluster) ns=($ns)"})
            }
        }
    }
    $rows | uniq-by value
}

@refresh 10sec
def k9s-clusters []: nothing -> list<string> {
    mut out = []
    for f in (k9s-kubeconfig-files) {
        let parsed = try { open --raw $f | from yaml } catch { {} }
        for c in ($parsed.clusters? | default []) {
            let name = ($c.name? | default "")
            if ($name | is-not-empty) { $out = ($out | append $name) }
        }
    }
    $out | uniq
}

@refresh 10sec
def k9s-users []: nothing -> list<string> {
    mut out = []
    for f in (k9s-kubeconfig-files) {
        let parsed = try { open --raw $f | from yaml } catch { {} }
        for u in ($parsed.users? | default []) {
            let name = ($u.name? | default "")
            if ($name | is-not-empty) { $out = ($out | append $name) }
        }
    }
    $out | uniq
}

@refresh 10sec
def k9s-namespaces []: nothing -> list<string> {
    mut out = ["default" "kube-system" "kube-public" "kube-node-lease"]
    for f in (k9s-kubeconfig-files) {
        let parsed = try { open --raw $f | from yaml } catch { {} }
        for c in ($parsed.contexts? | default []) {
            let ns = ($c.context?.namespace? | default "")
            if ($ns | is-not-empty) { $out = ($out | append $ns) }
        }
    }
    $out | uniq
}

# Provide built-in K9s views/commands plus user aliases from aliases.yaml
@refresh 15sec
def k9s-commands []: nothing -> list<string> {
    mut cmds = [
        "pods" "po" "deployments" "deploy" "services" "svc" "namespaces" "ns"
        "nodes" "no" "statefulsets" "sts" "daemonsets" "ds" "replicasets" "rs"
        "jobs" "cronjobs" "cj" "configmaps" "cm" "secrets" "sec" "ingresses" "ing"
        "persistentvolumeclaims" "pvc" "persistentvolumes" "pv" "storageclasses" "sc"
        "serviceaccounts" "sa" "roles" "rolebindings" "clusterroles" "clusterrolebindings"
        "networkpolicies" "netpol" "events" "ev" "endpoints" "ep" "endpointslices"
        "horizontalpodautoscalers" "hpa" "poddisruptionbudgets" "pdb"
        "customresourcedefinitions" "crd" "contexts" "ctx" "users" "usr" "groups" "grp"
        "portforwards" "pf" "benchmarks" "be" "screendumps" "sd" "pulses" "pu"
        "xray" "popeye" "helm" "workloads" "wk" "dir" "aliases"
    ]
    let xdg = ($env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join ".config"))
    let alias_file = ($xdg | path join "k9s" "aliases.yaml")
    if ($alias_file | path exists) {
        let parsed = try { open --raw $alias_file | from yaml } catch { {} }
        let custom = try { $parsed.aliases? | default {} | columns } catch { [] }
        $cmds = ($cmds | append $custom)
    }
    $cmds | uniq
}

# Graphical terminal UI for managing Kubernetes clusters
@at-most-one [--readonly --write]
@example "Manage a cluster using a kubeconfig context" "k9s --context <kubeconfig_context_name>"
@example "Manage a cluster in read-only mode (disabling all commands that may cause modifications)" "k9s --readonly --cluster <cluster_name>"
@example "Manage a cluster using a given Kubernetes namespace" "k9s -n <kubernetes_namespace> --cluster <cluster_name>"
@example "Manage a cluster launching k9s in the pod view and enable debug logging" "k9s -c <pod> -l debug --cluster <cluster_name>"
export extern k9s [
    --refresh(-r): float                  # Refresh interval in seconds (default: 2.0)
    --logLevel(-l): string@$K9S_LOG_LEVELS # Log level (default: info)
    --logFile: path                       # Specify log file path
    --headless                            # Hide K9s application header
    --logoless                            # Hide K9s ASCII logo
    --crumbsless                          # Hide K9s bottom breadcrumbs bar
    --splashless                          # Skip K9s startup splash screen
    --invert                              # Invert color skin (dark <-> light)
    --all-namespaces(-A)                  # Launch K9s viewing all namespaces
    --command(-c): string@k9s-commands    # Override startup resource view or alias
    --readonly                            # Enable read-only mode (overrides config)
    --write                               # Enable write mode (overrides readOnly config)
    --screen-dump-dir: directory          # Directory path for screen dumps
    --kubeconfig: path                    # Kubeconfig file to use for CLI requests
    --request-timeout: string             # Single API server request timeout (e.g. `30s`, `0`)
    --context: string@k9s-contexts        # Kubeconfig context name to use
    --cluster: string@k9s-clusters        # Kubeconfig cluster name to use
    --user: string@k9s-users              # Kubeconfig user auth entry to use
    --namespace(-n): string@k9s-namespaces # Namespace scope for startup
    --as: string                          # Username to impersonate for Kubernetes operations
    --as-group*: string                   # Group to impersonate for Kubernetes operations (repeatable)
    --insecure-skip-tls-verify            # Skip TLS certificate verification for API server
    --certificate-authority: path         # CA certificate file path
    --client-key: path                    # TLS client private key file path
    --client-certificate: path            # TLS client certificate file path
    --token: string                       # Bearer token for API server authentication
    --help(-h)                            # Show usage help
]

# Print K9s configuration, plugin, skin, log, and dump file locations
export extern "k9s info" [
    --help(-h)                            # Show command help
]

# Print K9s version, commit, and build timestamp
export extern "k9s version" [
    --short(-s)                           # Print version info without ASCII logo or ANSI color
    --help(-h)                            # Show command help
]

# Generate shell completion script for k9s
export extern "k9s completion" [
    --no-descriptions                     # Disable completion descriptions
    --help(-h)                            # Show command help
    shell?: string@$K9S_SHELLS            # Target shell
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
