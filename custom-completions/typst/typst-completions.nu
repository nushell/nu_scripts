# Completions for typst, written in the completion language.
#
# Checked against `typst --help` 0.15. `typst init` completes the template packages available
# offline (the local package directory and the download cache); `--open` takes an optional viewer.

# The template packages available offline, as `@namespace/name:version`.
@refresh once
export def typst-templates []: nothing -> table<value: string, description: string> {
    try {
        let dirs = match $nu.os-info.name {
            "macos" => ["~/Library/Application Support/typst/packages" "~/Library/Caches/typst/packages"]
            "windows" => [($env.APPDATA | path join typst packages) ($env.LOCALAPPDATA | path join typst packages)]
            _ => [($env.XDG_DATA_HOME? | default "~/.local/share" | path join typst packages) ($env.XDG_CACHE_HOME? | default "~/.cache" | path join typst packages)]
        }
        let dirs = $dirs | append ($env.TYPST_PACKAGE_PATH? | default []) | append ($env.TYPST_PACKAGE_CACHE_PATH? | default [])
        $dirs | each {|d| $d | path expand }
        | where {|d| $d | path exists }
        | each {|d| glob ($d | path join "*" "*" "*") --no-file }
        | flatten
        | each {|p| let parts = ($p | path split | last 3); {value: $"@($parts.0)/($parts.1):($parts.2)", description: "Template package"} }
        | uniq-by value
    } catch { [] }
}

const typst_deps_format = [
    [value description];
    [json "JSON, failing for non-Unicode paths"]
    [zero "NULL-separated"]
    [make "Make format"]
]

# Compile and watch Typst documents.
export extern typst [
    --color: string@[auto always never]  # When to use colour
    --cert: path                         # Custom CA certificate for network requests (TYPST_CERT)
]

# Print help or the version.
export extern typst [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print version
    )
]

# Compile a file to PDF, PNG, SVG or HTML.
@alias [c]
export extern "typst compile" [
    --format(-f): string@[pdf png svg html bundle]      # Output format (inferred from the output extension by default)
    --root: directory                                   # Project root for absolute paths (TYPST_ROOT)
    --input*: string@none                               # Add a string key-value pair visible through `sys.inputs` (key=value)
    (
        --font-path*: directory                         # Additional directories to search for fonts (TYPST_FONT_PATHS)
        | --ignore-system-fonts                         # Ignore system fonts
    )?
    --ignore-embedded-fonts                             # Ignore fonts embedded into Typst
    --package-path: directory                           # Custom path to local packages (TYPST_PACKAGE_PATH)
    --package-cache-path: directory                     # Custom path to the package cache (TYPST_PACKAGE_CACHE_PATH)
    --creation-timestamp: int                           # Document creation date as a UNIX timestamp (SOURCE_DATE_EPOCH)
    --jobs(-j): int                                     # Number of parallel jobs spawned during compilation
    --features: list<string@[html bundle a11y-extras]>  # Enable in-development features (TYPST_FEATURES)
    --diagnostic-format: string@[human short]           # Format to emit diagnostics in
    --help(-h)                                          # Print help
    --pages: list<string@none>                          # Pages to export, e.g. `2,3-6,8-`
    --pdf-standard: list<string@[1.4 1.5 1.6 1.7 2.0 a-1b a-1a a-2b a-2u a-2a a-3b a-3u a-3a a-4 a-4f a-4e ua-1]>  # PDF standards to enforce conformance with
    --no-pdf-tags                                       # Do not write tags into the PDF
    --ppi: int                                          # Pixels per inch for PNG export (default 144)
    --deps: path                                        # File to write a list of dependencies to
    --deps-format: string@$typst_deps_format            # Format of the dependency list
    --pretty                                            # Pretty-print the HTML output
    --open[=]: string@command                           # Open the output file with the default viewer, or this one
    --timings[=]: path                                  # Produce performance timings (JSON trace)
    input: path                                         # Path to the input file (`-` for stdin)
    output?: path                                       # Output path (`-` for stdout; may contain {p}, {0p}, {t} for multi-page images)
]

# Compile a file again whenever it changes.
@alias [w]
export extern "typst watch" [
    --format(-f): string@[pdf png svg html bundle]      # Output format (inferred from the output extension by default)
    --root: directory                                   # Project root for absolute paths (TYPST_ROOT)
    --input*: string@none                               # Add a string key-value pair visible through `sys.inputs` (key=value)
    (
        --font-path*: directory                         # Additional directories to search for fonts (TYPST_FONT_PATHS)
        | --ignore-system-fonts                         # Ignore system fonts
    )?
    --ignore-embedded-fonts                             # Ignore fonts embedded into Typst
    --package-path: directory                           # Custom path to local packages (TYPST_PACKAGE_PATH)
    --package-cache-path: directory                     # Custom path to the package cache (TYPST_PACKAGE_CACHE_PATH)
    --creation-timestamp: int                           # Document creation date as a UNIX timestamp (SOURCE_DATE_EPOCH)
    --jobs(-j): int                                     # Number of parallel jobs spawned during compilation
    --features: list<string@[html bundle a11y-extras]>  # Enable in-development features (TYPST_FEATURES)
    --diagnostic-format: string@[human short]           # Format to emit diagnostics in
    --help(-h)                                          # Print help
    --pages: list<string@none>                          # Pages to export, e.g. `2,3-6,8-`
    --pdf-standard: list<string@[1.4 1.5 1.6 1.7 2.0 a-1b a-1a a-2b a-2u a-2a a-3b a-3u a-3a a-4 a-4f a-4e ua-1]>  # PDF standards to enforce conformance with
    --no-pdf-tags                                       # Do not write tags into the PDF
    --ppi: int                                          # Pixels per inch for PNG export (default 144)
    --deps: path                                        # File to write a list of dependencies to
    --deps-format: string@$typst_deps_format            # Format of the dependency list
    --pretty                                            # Pretty-print the HTML output
    --open[=]: string@command                           # Open the output file with the default viewer, or this one
    --timings[=]: path                                  # Produce performance timings (JSON trace)
    --no-serve                                          # Disable the built-in HTTP server for HTML export
    --no-reload                                         # Disable live reload in the browser
    --port: int                                         # Port for the HTTP server
    input: path                                         # Path to the input file (`-` for stdin)
    output?: path                                       # Output path (`-` for stdout; may contain {p}, {0p}, {t} for multi-page images)
]

# Create a project from a template.
export extern "typst init" [
    --package-path: directory         # Custom path to local packages (TYPST_PACKAGE_PATH)
    --package-cache-path: directory   # Custom path to the package cache (TYPST_PACKAGE_CACHE_PATH)
    --help(-h)                        # Print help
    template: string@typst-templates  # Template to use, e.g. `@preview/charged-ieee`
    dir?: directory                   # Project directory (defaults to the template name)
]

# Evaluate a Typst expression, optionally in the context of a document.
export extern "typst eval" [
    --in: path                                          # File to evaluate the expression in the context of
    --target: string@[paged html]                       # Target to compile for
    --format: string@[json yaml]                        # Output format of the result
    --pretty                                            # Pretty-print the serialized output
    --root: directory                                   # Project root for absolute paths (TYPST_ROOT)
    --input*: string@none                               # Add a string key-value pair visible through `sys.inputs` (key=value)
    (
        --font-path*: directory                         # Additional directories to search for fonts (TYPST_FONT_PATHS)
        | --ignore-system-fonts                         # Ignore system fonts
    )?
    --ignore-embedded-fonts                             # Ignore fonts embedded into Typst
    --package-path: directory                           # Custom path to local packages (TYPST_PACKAGE_PATH)
    --package-cache-path: directory                     # Custom path to the package cache (TYPST_PACKAGE_CACHE_PATH)
    --creation-timestamp: int                           # Document creation date as a UNIX timestamp (SOURCE_DATE_EPOCH)
    --jobs(-j): int                                     # Number of parallel jobs spawned during compilation
    --features: list<string@[html bundle a11y-extras]>  # Enable in-development features (TYPST_FEATURES)
    --diagnostic-format: string@[human short]           # Format to emit diagnostics in
    --help(-h)                                          # Print help
    expression: string@none                             # The Typst expression to evaluate
]

# List the fonts found in the system and in the font paths.
export extern "typst fonts" [
    --font-path*: directory  # Additional directories to search for fonts (TYPST_FONT_PATHS)
    --ignore-system-fonts    # Ignore system fonts
    --ignore-embedded-fonts  # Ignore fonts embedded into Typst
    --variants               # Also list style variants of each font family
    --help(-h)               # Print help
]

# Print a shell completion script.
export extern "typst completions" [
    --help(-h)                                       # Print help
    shell: string@[bash elvish fish powershell zsh]  # The shell to generate completions for
]

# Print information for debugging Typst.
export extern "typst info" [
    --format(-f): string@[json yaml]  # Output format (human-readable when omitted)
    --help(-h)                        # Print help
]

# Print help for a subcommand.
export extern "typst help" [
    command?: string@[compile watch init eval fonts completions info help]  # Subcommand to show help for
]
