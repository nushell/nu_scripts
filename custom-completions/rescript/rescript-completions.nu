# Completions for ReScript (`rescript` and `rescript-tools`), written in the completion language.
# Checked against rescript-lang/rescript master (v13 Cmdliner build_system/cli.ml & tools/bin/main.ml).
# Load with `use rescript-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const RESCRIPT_HELP_FORMATS = {
    auto: "Pager when stdout is a terminal, plain text otherwise"
    pager: "Display help through a pager"
    groff: "Emit help as a groff man page"
    plain: "Print plain-text help to stdout"
}

const RESCRIPT_STDIN_EXTS = {
    ".res": "ReScript implementation source"
    ".resi": "ReScript interface source"
}

const RESCRIPT_SUBCOMMANDS = {
    build: "Build the project (default command)"
    watch: "Build, then start a file watcher"
    clean: "Clean build artifacts"
    format: "Format ReScript source files"
    "compiler-args": "Print compiler arguments for a source file"
    help: "Print general or subcommand help"
}

# Read declared feature names from `rescript.json` (or legacy `bsconfig.json`) in the target folder.
# Inspects both the top-level `features` implication map and per-source `feature` tags.
@refresh --watch [rescript.json bsconfig.json]
def rescript-features [folder?: string]: nothing -> table<value: string, description: string> {
    let base = if ($folder | is-empty) { "." } else { $folder }
    let cfg_path = (
        [($base | path join "rescript.json") ($base | path join "bsconfig.json")]
        | where {|p| $p | path exists }
        | first
        | default ""
    )
    if ($cfg_path | is-empty) { return [] }
    let cfg = try { open --raw $cfg_path | from json } catch { return [] }

    let map_rows = (
        $cfg
        | get -o features
        | default {}
        | transpose key implied
        | each {|r|
            let imp = (try { $r.implied | str join ", " } catch { "" })
            let desc = if ($imp | is-empty) {
                $"Feature in ($cfg_path | path basename)"
            } else {
                $"Implies: ($imp)"
            }
            [
                {value: $r.key, description: $desc}
                ...(try { $r.implied | each {|f| {value: ($f | into string), description: $"Implied by ($r.key)"} } } catch { [] })
            ]
        }
        | flatten
    )

    let raw_sources = ($cfg | get -o sources | default [])
    let src_list = if (($raw_sources | describe) =~ '^record') { [$raw_sources] } else { $raw_sources }
    let src_rows = (
        $src_list
        | where {|s| ($s | describe) =~ '^record' }
        | each {|s|
            let feat = ($s | get -o feature | default "")
            let dir = ($s | get -o dir | default "sources")
            if ($feat | is-empty) { [] } else { [{value: ($feat | into string), description: $"Source feature (($dir))"}] }
        }
        | flatten
    )

    $map_rows | append $src_rows | uniq-by value
}

# Subproject directories containing a `rescript.json` or `bsconfig.json` manifest.
@refresh --watch [rescript.json bsconfig.json]
def rescript-projects []: nothing -> table<value: string, description: string> {
    try {
        let cwd = $env.PWD
        glob "*/{rescript,bsconfig}.json"
        | append (glob "*/*/{rescript,bsconfig}.json")
        | each {|p|
            let dir = ($p | path dirname | path relative-to $cwd)
            let pkg = (try { open --raw $p | from json | get -o name | default "" } catch { "" })
            let desc = if ($pkg | is-empty) { $"ReScript project (($p | path basename))" } else { $"Package ($pkg)" }
            {value: $dir, description: $desc}
        }
        | uniq-by value
    } catch { [] }
}

type rescript-feature = string@rescript-features.value | string
type rescript-folder = directory | string@rescript-projects.value

# Common verbosity and display flags shared across `rescript` subcommands.
type rescript-common-flags = (
    --verbose(-v)*  # Increase logging verbosity (-v debug, -vv trace)
    --quiet(-q)*  # Decrease logging verbosity
    --help(-h)[=]: string@$RESCRIPT_HELP_FORMATS  # Show help (optionally formatted as auto, pager, groff, plain)
    --version(-V)  # Print ReScript version
)

# Shared build/watch compilation options.
type rescript-compile-flags = (
    --prod  # Skip dev-dependencies and dev sources
    --features: list<rescript-feature>  # Comma-separated set of active package features
    --warn-error: string  # Override warning configuration (e.g. +3+8+11)
    --after-build(-a): string  # Shell command to run after a successful build
    --filter(-f): string  # Filter source files by regular expression
)

# --- rescript -------------------------------------------------------------------------------------

# Fast, Simple, Fully Typed JavaScript from the Future (default build with no arguments or display flags).
export extern rescript [
    --help(-h)[=]: string@$RESCRIPT_HELP_FORMATS  # Show help (optionally formatted as auto, pager, groff, plain)
    --version(-V)  # Print ReScript version
]

# Run the default `build` command when at least one build option precedes the optional project folder.
@at-most-one [--verbose --quiet]
export extern rescript [
    (
        --verbose(-v)*  # Increase logging verbosity (-v debug, -vv trace)
        | --quiet(-q)*  # Decrease logging verbosity
        | --prod  # Skip dev-dependencies and dev sources
        | --features: list<rescript-feature>  # Comma-separated set of active package features
        | --warn-error: string  # Override warning configuration (e.g. +3+8+11)
        | --after-build(-a): string  # Shell command to run after a successful build
        | --filter(-f): string  # Filter source files by regular expression
        | --no-timing(-n)  # Disable output timing
    )+
    --
    folder?: rescript-folder  # Project or subproject folder containing rescript.json
]

# Build the ReScript project.
@at-most-one [--verbose --quiet]
export extern "rescript build" [
    ...rescript-common-flags
    ...rescript-compile-flags
    --no-timing(-n)  # Disable output timing
    folder?: rescript-folder  # Project or subproject folder containing rescript.json
    --
    raw_folder?: rescript-folder  # Project folder whose name starts with `-`
]

# Build the project and start an interactive file watcher.
@at-most-one [--verbose --quiet]
export extern "rescript watch" [
    ...rescript-common-flags
    ...rescript-compile-flags
    --clear-screen  # Clear the terminal before each interactive rebuild
    folder?: rescript-folder  # Project or subproject folder containing rescript.json
    --
    raw_folder?: rescript-folder  # Project folder whose name starts with `-`
]

# Clean build artifacts for the project.
@at-most-one [--verbose --quiet]
export extern "rescript clean" [
    ...rescript-common-flags
    --prod  # Skip dev-dependencies and dev sources
    folder?: rescript-folder  # Project or subproject folder containing rescript.json
    --
    raw_folder?: rescript-folder  # Project folder whose name starts with `-`
]

# Format ReScript files in place or verify formatting.
@at-most-one [--verbose --quiet]
export extern "rescript format" [
    ...rescript-common-flags
    --check(-c)  # Check formatting status without applying changes
    ...files: path  # Files to format (defaults to all project files)
    --
    ...raw_files: path  # Files to format after `--`
]

# Read ReScript source code from stdin and print formatted output to stdout.
@at-most-one [--verbose --quiet]
export extern "rescript format" [
    ...rescript-common-flags
    (--stdin(-s): string@$RESCRIPT_STDIN_EXTS)  # Read code from stdin as .res or .resi
]

# Print the resolved compiler arguments for a single ReScript source file (.res or .resi).
@at-most-one [--verbose --quiet]
export extern "rescript compiler-args" [
    ...rescript-common-flags
    path: path  # ReScript source file (.res or .resi)
]

# Print general CLI help or help for a subcommand.
export extern "rescript help" [
    --help(-h)[=]: string@$RESCRIPT_HELP_FORMATS  # Show help
    --version(-V)  # Print ReScript version
    command?: string@$RESCRIPT_SUBCOMMANDS  # Subcommand to show help for
]

# --- rescript-tools -------------------------------------------------------------------------------

# ReScript documentation, migration, codeblock, and dead-code analysis tools.
export extern rescript-tools [
    (
        --help(-h)  # Print help
        | --version(-v)  # Print version
    )?
]

# Generate JSON documentation from a ReScript entry-point source file.
export extern "rescript-tools doc" [
    file: path  # Entry-point .res file
    --help(-h)  # Print help
]

# Run the syntax/API migration tool on a single ReScript file.
export extern "rescript-tools migrate" [
    file: path  # ReScript file to migrate
    --stdout  # Write migrated source to stdout instead of modifying in place
]

# Run migrations across all source files in a ReScript project root.
export extern "rescript-tools migrate-all" [
    root: rescript-folder  # Project root directory containing rescript.json
]

# Format ReScript code blocks inside docstrings or Markdown files.
export extern "rescript-tools format-codeblocks" [
    file: path  # ReScript or Markdown file containing code blocks
    --stdout  # Print formatted output to stdout instead of updating in place
    --transform-assert-equal  # Transform `assertEqual` calls to `==`
    --help(-h)  # Print help
]

# Extract ReScript code blocks from docstrings or Markdown files.
export extern "rescript-tools extract-codeblocks" [
    file: path  # ReScript or Markdown file containing code blocks
    --transform-assert-equal  # Transform `==` assertions to `assertEqual`
    --help(-h)  # Print help
]

# Extract embedded extension-point payloads from a ReScript file.
export extern "rescript-tools extract-embedded" [
    extension_points: list<string>  # Comma-separated extension point names
    file: path  # ReScript source file
]

# Run internal AST0 PPX pass on a binary Parsetree file.
export extern "rescript-tools ppx" [
    input: path  # Input binary AST0 file
    output: path  # Output binary AST0 file
]

# Run dead-code, exception, and termination static analyses on a ReScript project.
@at-most-one [-transitive -no-transitive]
export extern "rescript-tools reanalyze" [
    -all  # Run all static analyses (dead code, exception, termination)
    -all-cmt: directory  # Run all analyses for all .cmt files under root path
    -ci  # Enable CI reporting mode
    -config  # Read analysis configuration from rescript.json
    -transitive  # Force transitive reporting (overrides rescript.json)
    -no-transitive  # Disable transitive reporting (overrides rescript.json)
    -dce  # Run dead-code elimination analysis
    -dce-cmt: directory  # Run dead-code analysis for all .cmt files under root path
    -debug  # Print debug information
    -exception  # Run exception analysis
    -exception-cmt: directory  # Run exception analysis for all .cmt files under root path
    -exclude-paths*: list<path>  # Comma-separated path prefixes to exclude
    -experimental  # Enable experimental analyses
    -externals  # Report on externals during dead-code analysis
    -json  # Emit analysis reports as JSON
    -live-names*: list<string>  # Comma-separated value names always treated as live
    -live-paths*: list<path>  # Comma-separated path prefixes whose values are live
    -suppress*: list<path>  # Comma-separated path prefixes to suppress reports on
    -unsuppress*: list<path>  # Comma-separated path prefixes overriding -suppress
    -termination  # Run termination analysis
    -termination-cmt: directory  # Run termination analysis for all .cmt files under root path
    -test-shuffle  # Shuffle file processing order to test order-independence
    -timing  # Report internal timing of analysis phases
    -mermaid  # Output Mermaid diagram of the reactive pipeline
    -runs: int  # Run analysis N times for cache benchmarking
    -churn: int  # Remove and re-add N random files between benchmark runs
    --version(-version)  # Show version information and exit
    --help(-help)  # Display list of options
]

# Start the reactive reanalyze background server for editor integrations.
export extern "rescript-tools reanalyze-server" [
    --socket: path  # Custom Unix domain socket path
]
