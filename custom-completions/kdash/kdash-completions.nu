# Completions for kdash (kdash-rs/kdash: src/main.rs).

const KDASH_DEBUG_LEVELS = {
    info: "Write INFO and above logs to ./kdash-debug-<ts>.log (default when bare -d/--debug)"
    debug: "Write DEBUG and above logs"
    trace: "Write verbose TRACE logs"
    warn: "Write WARN and ERROR logs"
    error: "Write ERROR logs only"
}

def kdash-kubeconfig-files []: nothing -> list<string> {
    let env_kc = ($env.KUBECONFIG? | default "")
    if ($env_kc | is-not-empty) {
        $env_kc | split row (char esep) | where {|p| ($p | is-not-empty) and ($p | path exists) }
    } else {
        let def_kc = ($nu.home-dir | path join ".kube" "config")
        if ($def_kc | path exists) { [$def_kc] } else { [] }
    }
}

@refresh 10sec
def kdash-contexts []: nothing -> table<value: string, description: string> {
    mut rows = []
    for f in (kdash-kubeconfig-files) {
        let parsed = try { open --raw $f | from yaml } catch { {} }
        for c in ($parsed.contexts? | default []) {
            let name = ($c.name? | default "")
            if ($name | is-not-empty) {
                let cluster = ($c.context?.cluster? | default "")
                $rows = ($rows | append {value: $name, description: $"cluster: ($cluster)"})
            }
        }
    }
    $rows | uniq-by value
}

@refresh 10sec
def kdash-namespaces []: nothing -> list<string> {
    mut out = ["default" "kube-system" "kube-public" "kube-node-lease"]
    for f in (kdash-kubeconfig-files) {
        let parsed = try { open --raw $f | from yaml } catch { {} }
        for c in ($parsed.contexts? | default []) {
            let ns = ($c.context?.namespace? | default "")
            if ($ns | is-not-empty) { $out = ($out | append $ns) }
        }
    }
    $out | uniq
}

# Fast and simple Kubernetes terminal dashboard
@example "Show dashboard in debug mode and write logs to a file in the current directory" "kdash -d"
@example "Set the tick rate" "kdash -t <100>"
@example "Set the polling rate (must be a multiple of the tick rate)" "kdash -t <200> -p <400>"
export extern kdash [
    --tick-rate(-t): int                      # UI frame tick interval in ms (< 1000, default: 250)
    --poll-rate(-p): int                      # Network API polling interval in ms (multiple of tick-rate, default: 5000)
    --enhanced-graphics(-e)?: bool            # Use Unicode symbols for borders and charts (default: true)
    --debug(-d)[=]: string@$KDASH_DEBUG_LEVELS # Enable debug log file with optional `=<level>` (default: info)
    --log-tail-lines: int                     # Historical log lines fetched before live streaming (>= 1)
    --namespace(-n): string@kdash-namespaces  # Pre-select Kubernetes namespace on startup
    --context(-c): string@kdash-contexts      # Pre-select kubeconfig context on startup
    --help(-h)                                # Print help information
    --version(-V)                             # Print version information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
