# Completions for lfk (janosmiko/lfk: main.go & internal/completion/completion.go).

const LFK_SHELLS = {
    bash: "Bourne Again SHell completion script"
    zsh: "Z shell completion script"
    fish: "Friendly Interactive SHell completion script"
    powershell: "PowerShell completion script"
}

def lfk-config-file []: nothing -> string {
    if ($env.LFK_CONFIG_DIR? | is-not-empty) {
        $env.LFK_CONFIG_DIR | path join "config.yaml"
    } else {
        let xdg = ($env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join ".config"))
        $xdg | path join "lfk" "config.yaml"
    }
}

def lfk-kubeconfig-files []: nothing -> list<string> {
    let env_kc = ($env.KUBECONFIG? | default "")
    if ($env_kc | is-not-empty) {
        $env_kc | split row (char esep) | where {|p| ($p | is-not-empty) and ($p | path exists) }
    } else {
        mut files = []
        let def_kc = ($nu.home-dir | path join ".kube" "config")
        if ($def_kc | path exists) { $files = ($files | append $def_kc) }
        let conf_d = ($nu.home-dir | path join ".kube" "config.d")
        if ($conf_d | path exists) {
            let extra = try { glob $"($conf_d)/*" | where ($it | path type) == "file" } catch { [] }
            $files = ($files | append $extra)
        }
        $files
    }
}

@refresh 10sec
def lfk-contexts []: nothing -> table<value: string, description: string> {
    mut rows = []
    for f in (lfk-kubeconfig-files) {
        let parsed = try { open --raw $f | from yaml } catch { {} }
        for c in ($parsed.contexts? | default []) {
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
def lfk-namespaces []: nothing -> list<string> {
    mut out = ["default" "kube-system" "kube-public" "kube-node-lease"]
    for f in (lfk-kubeconfig-files) {
        let parsed = try { open --raw $f | from yaml } catch { {} }
        for c in ($parsed.contexts? | default []) {
            let ns = ($c.context?.namespace? | default "")
            if ($ns | is-not-empty) { $out = ($out | append $ns) }
        }
    }
    $out | uniq
}

# Decode named union_sets entries from ~/.config/lfk/config.yaml (both list and map forms)
@refresh 10sec
def lfk-union-sets []: nothing -> list<string> {
    let cfg = (lfk-config-file)
    if not ($cfg | path exists) { return [] }
    let parsed = try { open --raw $cfg | from yaml } catch { {} }
    let us = ($parsed.union_sets? | default null)
    if $us == null { return [] }
    let t = ($us | describe)
    if ($t | str starts-with "list") or ($t | str starts-with "table") {
        $us | each {|s| $s.name? | default "" | str trim } | where ($it | is-not-empty) | uniq
    } else if ($t | str starts-with "record") {
        $us | columns | each {|k| $k | str trim } | where ($it | is-not-empty) | sort
    } else {
        []
    }
}

@refresh 10sec
def lfk-sessions []: nothing -> list<string> {
    let state_dir = if ($env.LFK_STATE_DIR? | is-not-empty) {
        $env.LFK_STATE_DIR
    } else {
        let xdg = ($env.XDG_STATE_HOME? | default ($nu.home-dir | path join ".local" "state"))
        $xdg | path join "lfk"
    }
    let sess_dir = ($state_dir | path join "sessions")
    if not ($sess_dir | path exists) { return [] }
    try {
        %ls $sess_dir
        | where type == "file"
        | get name
        | each {|f| $f | path parse | get stem }
        | uniq
    } catch { [] }
}

# Standard Kubernetes plural/short resource names (open provider so arbitrary `name.group` CRDs pass --strict)
def lfk-resources []: nothing -> list<string> {
    [
        "pods" "po" "deployments" "deploy" "statefulsets" "sts" "daemonsets" "ds"
        "replicasets" "rs" "jobs" "cronjobs" "cj" "services" "svc" "ingresses" "ing"
        "endpoints" "ep" "endpointslices" "networkpolicies" "netpol" "configmaps" "cm"
        "secrets" "persistentvolumeclaims" "pvc" "persistentvolumes" "pv" "storageclasses" "sc"
        "namespaces" "ns" "nodes" "no" "events" "ev" "serviceaccounts" "sa"
        "roles" "rolebindings" "clusterroles" "clusterrolebindings"
        "horizontalpodautoscalers" "hpa" "poddisruptionbudgets" "pdb"
        "customresourcedefinitions" "crd" "helmreleases"
    ]
}

# Lightning Fast Kubernetes terminal navigator
@at-most-one [--context --union-context --union-set]
@at-most-one [--context --session]
@requires [--union-context] [--namespace]
export extern lfk [
    --context: string@lfk-contexts            # Kubernetes context to open
    --union-context*: string@lfk-contexts     # Context to include in multi-cluster union view (requires --namespace)
    --union-set: string@lfk-union-sets        # Named `union_sets` entry from config to expand into union view
    --namespace(-n)*: list<string@lfk-namespaces> # Namespace(s) to filter (comma-separated or repeatable)
    --session: string@lfk-sessions            # Named session to open and auto-save (mutex with --context)
    --resource: string@lfk-resources          # Startup resource Kind/plural or `<name>.<group>` CRD
    --kubeconfig: path                        # Kubeconfig file path override
    --kubeconfig-exclusive[=]: bool           # Use only $KUBECONFIG paths when set (`=false` merges defaults)
    --kubeconfig-dir*: directory              # Directory to scan for kubeconfig files (repeatable)
    --config(-c): path                        # Config file path (default: ~/.config/lfk/config.yaml)
    --no-mouse                                # Disable mouse capture for native terminal selection
    --no-color                                # Disable foreground/background colors
    --read-only                               # Disable all mutating cluster actions
    --demo                                    # Run against built-in in-memory fake cluster
    --watch-interval: duration                # Watch polling interval (`500ms`..`10m`)
    --background-watch-interval: duration     # Watch interval while window is unfocused/idle
    --foreground-idle-timeout: duration       # Idle timeout before focused window throttles (`0s` disables)
    --version(-v)                             # Print lfk version
    --help(-h)                                # Show usage help
]

# Print lfk version information
export extern "lfk version" [
    --help(-h)                                # Show command help
]

# Generate shell completion script for lfk
export extern "lfk completion" [
    --help(-h)                                # Show command help
    shell: string@$LFK_SHELLS                 # Target shell
]
