# Completions for clojure and clj, the official Clojure CLI tools.
#
# Modeled directly from clojure/brew-install clojure & clj scripts, root-deps.edn,
# and clojure.main / clojure.run.exec command-line grammars.

const CLJ_REPORT_TARGETS = {
    file: "Write uncaught exception trace to a temp file (default)"
    stderr: "Print uncaught exception trace to stderr"
    none: "Suppress uncaught exception report output"
}

const CLJ_BUILTIN_ALIASES = {
    deps: "Built-in dependency inspection and Maven/Git helper programs"
}

const CLJ_DEPS_PROGRAMS = {
    aliases: "List available aliases and their config source"
    list: "List full transitive dependency set and licenses"
    tree: "Print dependency tree"
    basis: "Print runtime basis EDN"
    find-versions: "Find available versions of a Maven or Git library"
    prep: "Prepare all unprepped libraries in the dependency tree"
    mvn-pom: "Generate or update pom.xml with deps and paths"
    mvn-install: "Install a Maven jar into the local repository cache"
    git-resolve-tags: "Resolve Git coord tags to SHAs in deps.edn"
}

# Extract alias names (without leading colon) from local deps.edn plus built-in :deps.
@refresh --watch [deps.edn]
def clojure-aliases []: nothing -> table<value: string, description: string> {
    try {
        let builtin = [
            {value: "deps", description: "Built-in Clojure tools.deps programs"}
        ]
        let project = (
            if ("deps.edn" | path exists) {
                let raw = (open --raw deps.edn)
                let after = ($raw | split row ":aliases")
                let body = if ($after | length) > 1 { $after | skip 1 | str join ":aliases" } else { "" }
                $body
                | parse --regex '(?:^|\s|\{):(?<value>[A-Za-z0-9_.*+!-]+(?:/[A-Za-z0-9_.*+!-]+)?)\s*\{'
                | where {|r| $r.value not-in ["paths" "extra-paths" "deps" "extra-deps" "override-deps" "default-deps" "jvm-opts" "main-opts" "exec-args" "ns-default" "ns-aliases" "classpath-overrides" "replace-paths" "replace-deps" "git/url" "local/root" "mvn/version"] }
                | each {|r| {value: $r.value, description: "Project alias (deps.edn)"} }
            } else { [] }
        )
        ($builtin ++ $project) | uniq-by value
    } catch {
        [{value: "deps", description: "Built-in Clojure tools.deps programs"}]
    }
}

# Discover installed Clojure CLI tools (-T<tool>) from ~/.clojure/tools or $CLJ_CONFIG/tools.
@refresh 30sec
def clojure-tools []: nothing -> table<value: string, description: string> {
    try {
        let builtin = [{value: "tools", description: "Built-in Clojure tool installer (tools.tools)"}]
        let cfg_dir = if ("CLJ_CONFIG" in $env) and (($env.CLJ_CONFIG | str trim) != "") {
            $env.CLJ_CONFIG
        } else if ("XDG_CONFIG_HOME" in $env) and (($env.XDG_CONFIG_HOME | str trim) != "") {
            $env.XDG_CONFIG_HOME | path join "clojure"
        } else if ("HOME" in $env) {
            $env.HOME | path join ".clojure"
        } else { "" }
        let installed = if ($cfg_dir != "") and (($cfg_dir | path join "tools") | path exists) {
            glob $"($cfg_dir)/tools/*.edn"
            | each {|f|
                let name = ($f | path parse | get stem)
                if $name != "tools" {
                    [{value: $name, description: "Installed Clojure tool"}]
                } else { [] }
            }
            | flatten
        } else { [] }
        ($builtin ++ $installed) | uniq-by value
    } catch {
        [{value: "tools", description: "Built-in Clojure tool installer (tools.tools)"}]
    }
}

# Discover Clojure namespaces from src/ and test/ trees for -m / --main.
@refresh --watch [src test]
def clojure-namespaces []: nothing -> table<value: string, description: string> {
    try {
        [
            {root: "src", label: "Source namespace"}
            {root: "test", label: "Test namespace"}
        ]
        | each {|entry|
            if ($entry.root | path exists) {
                glob $"($entry.root)/**/*.clj*"
                | each {|f|
                    let ns_name = (
                        $f
                        | path relative-to ($entry.root | path expand)
                        | str replace --regex '\.cljc?$' ''
                        | str replace --all '\' '/'
                        | str replace --all '/' '.'
                        | str replace --all '_' '-'
                    )
                    {value: $ns_name, description: $entry.label}
                }
            } else { [] }
        }
        | flatten
        | uniq-by value
    } catch { [] }
}

# Aliases written one after the other: `:dev:test`.
type clj-alias-chain = [(":" alias: string@clojure-aliases)+]

# Shared clj-opts accepted before REPL, -M, -X, or -T execution modes.
type clojure-common-flags = (
    "-J<opt>"*: string                                                      # Pass JVM option through to java (e.g. -J-Xmx512m)
    "-A<aliases>"*: clj-alias-chain                                         # Concatenate aliases to modify REPL classpath
    -P                                                                      # Prepare dependencies and cache classpath only
    -Sdeps: string | path                                                   # Inline EDN deps map or path to deps.edn file
    -Scp: string                                                            # Override computed classpath with explicit string
    -Spath                                                                  # Compute classpath and print to stdout only
    -Stree                                                                  # Print dependency tree to stdout
    -Srepro                                                                 # Ignore user ~/.clojure/deps.edn config file
    -Sforce                                                                 # Force recomputation of classpath ignoring cache
    -Sverbose                                                               # Print resolved version, config, and cache paths
    -Sthreads: int                                                          # Set number of concurrent artifact download threads
    -Strace                                                                 # Write trace.edn file tracing dependency expansion
    -Sdescribe                                                              # Print environment and config description as EDN
    -Spom                                                                   # Generate or update pom.xml from deps.edn
    --version(-version)                                                     # Print Clojure CLI version and exit
    --help(-h -?)                                                           # Print Clojure CLI usage help
)

# Run Clojure REPL or script via clojure.main (optionally under -M / -M:aliases).
@options-first
export extern clojure [
    ...clojure-common-flags
    (
        -M                                                                  # Run clojure.main mode without extra aliases
        | "-M<aliases>": clj-alias-chain                                    # Run clojure.main with concatenated :aliases
    )?
    --init(-i)*: path                                                       # Load Clojure file or resource before main/REPL
    --eval(-e)*: string                                                     # Evaluate expressions in string and print non-nil
    --report: string@$CLJ_REPORT_TARGETS | path                             # Set uncaught exception report target
    --repl(-r)?: (--, ...args: string)                                      # Start an interactive Clojure REPL, passing it the remaining words
    --main(-m): (namespace: string@clojure-namespaces | string, --, ...args: string)  # Invoke -main function from namespace with args
    script?: path                                                           # Run a Clojure script file or '-' for stdin
    ...args: string                                                         # Arguments passed to the Clojure script
]

# Execute a Clojure function or installed tool with EDN key/value arguments (-X / -T).
export extern clojure [
    ...clojure-common-flags
    (
        -X                                                                  # Execute function via clojure.run.exec
        | "-X<aliases>": clj-alias-chain                                    # Execute function with concatenated :aliases
        | -T                                                                # Invoke tool mode without tool name or aliases
        | "-T<tool>": clj-alias-chain | string@clojure-tools | string     # Invoke installed tool name or :aliases in tool mode
    )
    fn?: string@$CLJ_DEPS_PROGRAMS | string                                 # Qualified function, :deps program, or tool fn
    ...kv_args: string                                                      # Alternating EDN key/value pairs and trailing map
]

export alias clj = clojure
