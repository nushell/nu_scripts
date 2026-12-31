# Completions for bb, the Babashka fast native Clojure scripting runtime.
#
# Modeled directly from babashka/src/babashka/main.clj, including Substrate VM
# options, global options, stream/eval flags, subcommands, and bb.edn tasks.
# Note: `bb clojure` delegates to `clojure` via `@(argv-of clojure)`.

const BB_DEPS_FORMATS = {
    deps: "Print merged deps.edn map with built-in and bb.edn deps"
    classpath: "Print resolved classpath string"
}

const BB_MEM_UNITS = {options: {case_sensitive: false}, completions: {
    k: "Kilobytes"
    m: "Megabytes"
    g: "Gigabytes"
}}

# Discover task names and optional :doc strings from bb.edn.
@refresh --watch [bb.edn]
def bb-tasks [--config: path]: nothing -> table<value: string, description: string> {
    try {
        let cfg = ($config | default "bb.edn")
        if ($cfg | path exists) {
            let raw = (open --raw $cfg)
            let parts = ($raw | split row ":tasks")
            let body = if ($parts | length) > 1 { $parts | skip 1 | str join ":tasks" } else { "" }
            let documented = (
                $body
                | parse --regex '(?m)^\s*(?<value>[A-Za-z0-9_.*+!/-]+)\s+\{[^}]*:doc\s+"(?<description>[^"]+)"'
            )
            let bare = (
                $body
                | parse --regex '(?m)^\s*(?<value>[A-Za-z0-9_.*+!/-]+)\s+(?:\{|\()'
                | where {|r| $r.value not-in [":requires" ":init" ":enter" ":leave" ":extra-paths" ":extra-deps"] and not ($r.value | str starts-with ":") }
                | each {|r| {value: $r.value, description: "Babashka task (bb.edn)"} }
            )
            ($documented ++ $bare) | uniq-by value
        } else { [] }
    } catch { [] }
}

type bb-sys-prop = [name: string "=" value: text]
type bb-heap-size = [size: int (unit: string@$BB_MEM_UNITS)?]
type bb-addr = [[host: string ":" port: int] | int | string]

# Substrate VM and Babashka global options accepted across invocations.
type bb-global-flags = (
    "-D<property>"*: bb-sys-prop                                            # Set JVM/Substrate system property (KEY=VALUE)
    "-Xmx<size>": bb-heap-size                                              # Set maximum Substrate VM heap size (e.g. -Xmx256M)
    --classpath(-cp): string                                              # Override bb.edn classpath
    --debug(--verbose)                                                      # Print debug info and internal stacktraces
    --init: path                                                            # Load file prior to evaluation or subcommands
    --config: path                                                          # Use alternate bb.edn configuration file
    --deps-root: directory                                                  # Treat directory as root for relative config paths
    --prn                                                                   # Print evaluation or task result via clojure.core/prn
    --force-exit                                                            # Force exit even when non-daemon threads run
    -Sforce(--force)                                                        # Force recalculation of classpath ignoring cache
    -Sdeps: string                                                          # Merge inline EDN deps map on top of bb.edn
    --file(-f): path                                                        # Execute Clojure script file
    --jar(-jar): path                                                       # Execute uberjar file
    --help(-h -?)                                                           # Print Babashka usage help
    --version(-version)                                                     # Print Babashka version
)

# Evaluation, streaming I/O, and flag-form subcommand options in parse-args.
type bb-eval-flags = (
    --eval(-e)*: string                                                     # Evaluate Clojure expression string
    --main(-m): string                                                      # Invoke -main from namespace or qualified var
    --exec(-x): string                                                      # Call qualified var with babashka.cli arg parsing
    --describe                                                              # Print EDN map describing Babashka build features
    --stream                                                                # Stream over each line or EDN value from stdin
    -i                                                                      # Bind *input* to lazy seq of stdin lines
    -I                                                                      # Bind *input* to lazy seq of stdin EDN values
    -o                                                                      # Write result lines to stdout
    -O                                                                      # Write result EDN values to stdout
    -io                                                                     # Combine -i (stdin lines) and -o (stdout lines)
    -iO                                                                     # Combine -i (stdin lines) and -O (stdout EDN)
    -Io                                                                     # Combine -I (stdin EDN) and -o (stdout lines)
    -IO                                                                     # Combine -I (stdin EDN) and -O (stdout EDN)
    --repl                                                                  # Start interactive Babashka REPL
    --connect?: bb-addr                                                     # Connect REPL to nREPL server address or port
    --socket-repl?: bb-addr                                                 # Start socket REPL server (default localhost:1666)
    --nrepl-server?: bb-addr                                                # Start nREPL server (default localhost:1667)
    --uberscript: path                                                      # Bundle required namespaces into single script file
    --uberjar: path                                                         # Bundle required namespaces and deps into uberjar
    --prepare                                                               # Download deps and pods in bb.edn ahead of time
    --tasks                                                                 # List available tasks from bb.edn
    --print-deps                                                            # Print merged deps.edn map or classpath
    --format: string@$BB_DEPS_FORMATS                                       # Output format for --print-deps
    --doc: string                                                           # Print docstring for namespace, var, or task
)

# Run Babashka Clojure scripts, one-liners, bb.edn tasks, or subcommands.
@global [--classpath --debug --init --config --deps-root --prn --force-exit -Sforce -Sdeps --help]
@example "Evaluate an expression" 'bb -e "(+ 1 2 3)"'
@example "Evaluate a script file" "bb -f <path_to_script_clj>"
export extern bb [
    ...bb-global-flags
    ...bb-eval-flags
    target?: string@bb-tasks | path                                         # Task from bb.edn, script file, or jar
    --
    ...args: string                                                         # Command-line arguments bound to *command-line-args*
]

# Print list of available tasks from bb.edn.
export extern "bb tasks" [
]

# Run a named task from bb.edn.
export extern "bb run" [
    --prn                                                                   # Print task return value using prn
    --parallel                                                              # Execute task dependencies in parallel
    --help                                                                  # Show bb run usage help
    task?: string@bb-tasks | string                                         # Task name from bb.edn
    --
    ...args: string                                                         # Arguments passed to the task
]

# Start an interactive REPL or connect to an existing nREPL server.
export extern "bb repl" [
    --connect?: bb-addr                                                     # Connect to nREPL server (reads .nrepl-port if omitted)
]

# Start a Babashka socket REPL server (default localhost:1666).
export extern "bb socket-repl" [
    address?: bb-addr                                                       # Host:port or port for socket REPL
]

# Start a Babashka nREPL server (default localhost:1667).
export extern "bb nrepl-server" [
    address?: bb-addr                                                       # Host:port or port for nREPL server
]

# Bundle all required namespaces on the classpath into a single uberscript file.
export extern "bb uberscript" [
    file: path                                                              # Destination uberscript file path
    --main(-m): string                                                      # Entrypoint namespace or qualified var
    --eval(-e)*: string                                                     # Expression to append as uberscript entrypoint
]

# Package project namespaces and dependencies into a standalone uberjar.
export extern "bb uberjar" [
    jar: path                                                               # Destination .jar file path
    --main(-m): string                                                      # Main namespace for uberjar manifest
]

# Download dependencies and pods declared in bb.edn and cache their metadata.
export extern "bb prepare" [
]

# Print merged deps.edn map or classpath including built-in Babashka deps.
export extern "bb print-deps" [
    --format: string@$BB_DEPS_FORMATS                                       # Output format (deps or classpath)
]

# Print an EDN map describing Babashka version and compiled features.
export extern "bb describe" [
]

# Print the current Babashka version.
export extern "bb version" [
]

# Print Babashka CLI help text.
export extern "bb help" [
]

# Print docstring of a Clojure var, namespace, or bb.edn task.
export extern "bb doc" [
    symbol: string@bb-tasks | string                                        # Var, namespace, or task name to inspect
]

# Invoke official Clojure CLI semantics via Babashka's built-in bdeps runner.
export extern "bb clojure" [
    ...args: string@(argv-of clojure)                                       # Arguments forwarded to Clojure CLI
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
