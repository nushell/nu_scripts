# Completions for the Ninja build system (1.12), in the completion language.

const NINJA_DEBUG_MODES = {
    list: "List all available debugging modes"
    stats: "Print operation counts and timing statistics on exit"
    explain: "Explain what caused each command to execute"
    keepdepfile: "Do not delete generated depfiles after reading them"
    keeprsp: "Do not delete @response files on command success"
    nostatcache: "Disable per-directory stat() batching and caching"
}

const NINJA_WARN_KEYS = {
    dupbuild: "Multiple build statements generating the same output path"
    phonycycle: "Phony build statement referencing itself in a cycle"
    depfilemulti: "Depfile mentioning multiple output targets"
}

const NINJA_WARN_LEVELS = {
    err: "Treat this warning condition as a fatal build error"
    warn: "Emit a warning diagnostic and continue building"
}

const NINJA_TOOLS = {
    browse: "Browse dependency graph interactively in a web browser"
    clean: "Remove built output files"
    cleandead: "Remove built files no longer produced by the manifest"
    commands: "List all shell commands required to rebuild given targets"
    compdb: "Dump JSON compilation database to stdout for rules"
    "compdb-targets": "Dump JSON compilation database for given targets"
    deps: "Show implicit dependencies stored in .ninja_deps"
    graph: "Output Graphviz dot dependency diagram for targets"
    inputs: "List all transitive explicit, implicit, and order-only inputs"
    missingdeps: "Check targets for missing generated file dependencies"
    msvc: "Helper wrapper around MSVC cl.exe /showIncludes filtering"
    query: "Display direct inputs and outputs for given paths"
    recompact: "Recompact internal .ninja_log and .ninja_deps files"
    restat: "Update recorded output mtimes in .ninja_log"
    rules: "List all rules defined in the build manifest"
    targets: "List targets by rule name or DAG depth"
    wincodepage: "Print the active Windows ANSI/OEM code page"
}

const NINJA_TARGETS_MODES = {
    rule: "List targets produced by a named rule (or source files if omitted)"
    depth: "List targets up to a maximum DAG depth"
    all: "List every target declared in build.ninja"
}

# Parse `rule <name>` and `build <outputs>: <rule>` statements from `build.ninja` (respecting `-C` and `-f`).
def ninja-manifest-entries [-f: string]: nothing -> table<kind: string, name: string, description: string> {
    let manifest = ($f | default "build.ninja")
    if not ($manifest | path exists) { return [] }
    let lines = (try { open --raw $manifest | lines } catch { [] })
    mut rows = []
    for line in $lines {
        if ($line | str starts-with "rule ") {
            let rname = ($line | str substring 5.. | str trim)
            if not ($rname | is-empty) {
                $rows = ($rows | append [[kind name description]; [rule $rname "Ninja rule"]])
            }
        } else if ($line | str starts-with "build ") {
            let body = ($line | str substring 6.. | str replace --all "$:" "\u{fff0}")
            let parts = ($body | split row ":")
            if ($parts | length) >= 2 {
                let outs_raw = ($parts | first | split row "|" | first | str trim)
                let rhs_words = ($parts | get 1 | str trim | split row --regex '\s+')
                let rule_name = if ($rhs_words | is-empty) { "build" } else { $rhs_words | first }
                for tok in ($outs_raw | split row --regex '\s+') {
                    let tname = ($tok | str replace --all "\u{fff0}" ":")
                    if not ($tname | is-empty) {
                        $rows = ($rows | append [[kind name description]; [target $tname $"Built via ($rule_name)"]])
                    }
                }
            }
        }
    }
    $rows | uniq-by kind name
}

# Warning flag value (`list` or `<flag>=err|warn`).
type ninja-warn-spec = ["list"] | [
    flag: string@$NINJA_WARN_KEYS "=" level: string@$NINJA_WARN_LEVELS
]

# Target name from `build.ninja` or custom target path.
type ninja-target-spec = string@ninja-manifest-entries.name(kind: target) | [custom: string]

# Rule name from `build.ninja` or custom rule identifier.
type ninja-rule-spec = string@ninja-manifest-entries.name(kind: rule) | [custom: string]

# Either a target or a rule name (used by `ninja -t clean [-r]`).
type ninja-clean-item = string@ninja-manifest-entries.name | [custom: string]

# Shared top-level Ninja options accepted before targets or `-t <tool>`.
type ninja-common-flags = (
    -C: directory@cwd                   # Change to directory before reading manifest or building
    -f: path                            # Specify input build manifest (default: build.ninja)
    -j: int                             # Run N jobs in parallel (0 means infinity)
    -k: int                             # Keep going until N jobs fail (0 means infinity)
    -l: number                          # Do not start new jobs if load average exceeds N
    -n                                  # Dry run (do not execute commands; act like they succeeded)
    (
        --verbose(-v)                   # Show all command lines while building
        | --quiet                       # Suppress progress status output
    )?
    -d*: string@$NINJA_DEBUG_MODES      # Enable a debugging mode (use `list` to list modes)
    -w*: ninja-warn-spec                # Adjust diagnostic warning level (`flag=err|warn` or `list`)
)

# Small, fast build system focused on incremental rebuild speed.
@example "Build in the current directory, executing 4 jobs at a time in parallel" "ninja -j 4"
@example "Build a program in a given directory" "ninja -C <path_to_directory>"
@example "Display verbose output" "ninja -v"
@example "Display help" "ninja -h"
export extern ninja [
    ...ninja-common-flags
    --version                           # Print ninja version and exit
    ...targets: ninja-target-spec       # Targets to build (defaults to `default` statements or all roots)
]

# Run a Ninja query or maintenance subtool (`ninja -t <tool>`).
export extern ninja [
    ...ninja-common-flags
    (-t: string@$NINJA_TOOLS)           # Run a Ninja subtool instead of building
]

# Browse the dependency DAG interactively in a web browser (`ninja -t browse`).
export extern "ninja -t browse" [
    --port: int                         # Local HTTP port to listen on (default: 8000)
    --no-browser                        # Do not automatically launch a web browser
    --httpd: path                       # Python interpreter path used to serve the UI
    ...targets: ninja-target-spec       # Initial focal target(s) to open
]

# Remove built files (`ninja -t clean`), or remove outputs of specific rules with `-r`.
export extern "ninja -t clean" [
    -g                                  # Also remove targets marked with `generator = 1`
    -r                                  # Interpret positional arguments as rule names instead of targets
    ...items: ninja-clean-item          # Targets (or rule names when `-r` is set) to clean
]

# Remove stale outputs no longer produced by the current manifest (`ninja -t cleandead`).
export extern "ninja -t cleandead" []

# Print every command required to rebuild specified targets (`ninja -t commands`).
export extern "ninja -t commands" [
    -s                                  # Only print the final single command per target
    ...targets: ninja-target-spec       # Targets whose build commands to print
]

# Dump a `compile_commands.json` database for the given rules (`ninja -t compdb`).
export extern "ninja -t compdb" [
    -x                                  # Expand `@rspfile` response files inline in commands
    ...rules: ninja-rule-spec           # Rules whose edges to emit into compile_commands.json
]

# Dump a `compile_commands.json` database reachable from specific targets (`ninja -t compdb-targets`).
export extern "ninja -t compdb-targets" [
    -x                                  # Expand `@rspfile` response files inline in commands
    ...targets: ninja-target-spec       # Root targets whose transitive compile commands to dump
]

# Show dependencies stored in `.ninja_deps` (`ninja -t deps`).
export extern "ninja -t deps" [
    ...targets: ninja-target-spec       # Targets to inspect in the deps log (all if omitted)
]

# Output a Graphviz `dot` graph for the specified targets (`ninja -t graph`).
export extern "ninja -t graph" [
    ...targets: ninja-target-spec       # Root targets to render in Graphviz dot syntax
]

# List all transitive inputs required to build the given targets (`ninja -t inputs`).
export extern "ninja -t inputs" [
    --no-shell-escape                   # Print raw paths without shell escaping
    --print0(-0)                        # Terminate output paths with NUL instead of newline
    --dependency-order                  # Sort listed inputs in topological dependency order
    ...targets: ninja-target-spec       # Targets whose transitive inputs to list
]

# Diagnose build outputs that depend on generated files without declared edges (`ninja -t missingdeps`).
export extern "ninja -t missingdeps" [
    ...targets: ninja-target-spec       # Targets to audit for undeclared generated dependencies
]

# Run MSVC compiler wrapper filtering `/showIncludes` lines (`ninja -t msvc`).
export extern "ninja -t msvc" [
    -e: path                            # Environment block file applied before launching cl.exe
    -o: path                            # Output depfile path to write
    -p: string                          # Localized `/showIncludes` prefix string
    --
    ...command: string@command          # Compiler command line to execute
]

# Show direct input and output edges touching given paths (`ninja -t query`).
export extern "ninja -t query" [
    ...targets: ninja-target-spec       # Paths or targets to query in the build graph
]

# Recompact `.ninja_log` and `.ninja_deps` internal files (`ninja -t recompact`).
export extern "ninja -t recompact" []

# Refresh recorded mtimes in `.ninja_log` (`ninja -t restat`).
export extern "ninja -t restat" [
    ...outputs: ninja-target-spec       # Output files to restat in the build log
]

# List all rules defined in the manifest (`ninja -t rules`).
export extern "ninja -t rules" [
    -d                                  # Also print each rule's `description` binding
]

# List targets by rule, DAG depth, or all targets (`ninja -t targets`).
export extern "ninja -t targets" [
    mode?: string@$NINJA_TARGETS_MODES  # Target listing mode (`rule`, `depth`, or `all`)
    arg?: ninja-rule-spec               # Rule name (for `rule`) or max integer depth (for `depth`)
]

# Display the Windows code page used by Ninja (`ninja -t wincodepage`).
export extern "ninja -t wincodepage" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
