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

const typst_deps_format = {
    json: "JSON, failing for non-Unicode paths"
    zero: "NULL-separated"
    make: "Make format"
}

const typst_pdf_standards = {
    "1.4": "PDF 1.4"
    "1.5": "PDF 1.5"
    "1.6": "PDF 1.6"
    "1.7": "PDF 1.7"
    "2.0": "PDF 2.0"
    a-1b: "PDF/A-1b"
    a-1a: "PDF/A-1a"
    a-2b: "PDF/A-2b"
    a-2u: "PDF/A-2u"
    a-2a: "PDF/A-2a"
    a-3b: "PDF/A-3b"
    a-3u: "PDF/A-3u"
    a-3a: "PDF/A-3a"
    a-4: "PDF/A-4"
    a-4f: "PDF/A-4f"
    a-4e: "PDF/A-4e"
    ua-1: "PDF/UA-1"
}

const typst_targets = {
    paged: "PDF and image formats (default)"
    html: "HTML"
    bundle: "Bundle"
}

# A page or a range of pages: `2`, `3-6`, `8-`.
type typst-pages = [from: int ("-" (to: int)?)?] | ["-" to: int]

# Typst shared options
type typst-flags-1 = (
    --root: directory  # Project root for absolute paths (TYPST_ROOT)
    --input*: [key: string "=" value: string]  # Add a string key-value pair visible through `sys.inputs`
    --font-path*: directory  # Additional directories to search for fonts (TYPST_FONT_PATHS)
    --ignore-system-fonts  # Ignore system fonts, unless included with --font-path
    --ignore-embedded-fonts  # Ignore fonts embedded into Typst
    --package-path: directory  # Custom path to local packages (TYPST_PACKAGE_PATH)
    --package-cache-path: directory  # Custom path to the package cache (TYPST_PACKAGE_CACHE_PATH)
    --creation-timestamp: int  # Document creation date as a UNIX timestamp (SOURCE_DATE_EPOCH)
    --jobs(-j): int  # Number of parallel jobs spawned during compilation
    --features: list<string@[html bundle a11y-extras]>  # Enable in-development features (TYPST_FEATURES)
    --diagnostic-format: string@[human short]  # Format to emit diagnostics in
    --help(-h)  # Print help
)

# Typst export options
type typst-export-flags = (
    --format(-f): string@[pdf png svg html bundle]  # Output format (inferred from the output extension by default)
    ...typst-flags-1
    --pages: list<typst-pages>  # Pages to export, e.g. `2,3-6,8-`
    --pdf-standard: list<string@$typst_pdf_standards>  # PDF standards to enforce conformance with
    --no-pdf-tags  # Do not write tags into the PDF
    --ppi: int  # Pixels per inch for PNG export (default 144)
    --deps: path  # File to write a list of dependencies to
    --deps-format: string@$typst_deps_format  # Format of the dependency list
    --pretty  # Pretty-print the HTML, SVG or PDF output
    --open?: string@command  # Open the output file with the default viewer, or this program
    --timings: path  # Write performance timings to this JSON file
)

# Compile and watch Typst documents.
@example "List all discoverable fonts in the system and the given directory" "typst --font-path <path_to_fonts_directory> fonts"
export extern typst [
    --color: string@[auto always never]  # When to use colour
    --cert: path  # Custom CA certificate for network requests (TYPST_CERT)
]

# Print help or the version.
export extern typst [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Compile a file to PDF, PNG, SVG or HTML.
@example "Compile a Typst file" "typst compile <path_to_source_typ> <path_to_output_pdf>"
export extern "typst compile(c)" [
    ...typst-export-flags
    input: path  # Path to the input file (`-` for stdin)
    output?: path  # Output path (`-` for stdout; may contain {p}, {0p}, {t} for multi-page images)
]

# Compile a file again whenever it changes.
@example "Watch a Typst file and recompile on changes" "typst watch <path_to_source_typ> <path_to_output_pdf>"
export extern "typst watch(w)" [
    ...typst-export-flags
    --no-serve  # Disable the built-in HTTP server for HTML export
    --no-reload  # Disable live reload in the browser
    --port: int  # Port for the HTTP server (default the first free one of 3000-3005)
    input: path  # Path to the input file (`-` for stdin)
    output?: path  # Output path (`-` for stdout; may contain {p}, {0p}, {t} for multi-page images)
]

# Create a project from a template.
@example "Initialize a new Typst project in a given directory using a template (e.g., `@preview/charged-ieee`)" 'typst init "<template>" <path_to_directory>'
export extern "typst init" [
    --package-path: directory  # Custom path to local packages (TYPST_PACKAGE_PATH)
    --package-cache-path: directory  # Custom path to the package cache (TYPST_PACKAGE_CACHE_PATH)
    --help(-h)  # Print help
    template: string@typst-templates  # Template to use, e.g. `@preview/charged-ieee`
    dir?: directory  # Project directory (defaults to the template name)
]

# Extract metadata from a document (deprecated: use `typst eval`).
export extern "typst query" [
    --field: string  # Extract just this field of each element
    --one  # Expect exactly one element
    --format: string@[json yaml]  # Output format of the result
    --pretty  # Pretty-print the JSON output
    --target: string@$typst_targets  # Target to compile for
    ...typst-flags-1
    input: path  # Path to the input file (`-` for stdin)
    selector: string  # Elements to retrieve, e.g. `<label>` or `heading`
]

# Evaluate a Typst expression, optionally in the context of a document.
export extern "typst eval" [
    --in: path  # File to evaluate the expression in the context of
    --target: string@$typst_targets  # Target to compile for
    --format: string@[json yaml]  # Output format of the result
    --pretty  # Pretty-print the JSON output
    ...typst-flags-1
    expression: string  # The Typst expression to evaluate
]

# List the fonts found in the system and in the font paths.
export extern "typst fonts" [
    --font-path*: directory  # Additional directories to search for fonts (TYPST_FONT_PATHS)
    --ignore-system-fonts  # Ignore system fonts
    --ignore-embedded-fonts  # Ignore fonts embedded into Typst
    --variants  # Also list style variants of each font family
    --help(-h)  # Print help
]

# Update typst itself, or go back to the version before the last update.
export extern "typst update" [
    --force  # Allow a downgrade to an older version
    --revert  # Go back to the version before the last update
    --backup-path: path  # Backup file of the update, used by --revert (TYPST_UPDATE_BACKUP_PATH)
    --help(-h)  # Print help
    version?: string  # Version to update to (default the latest)
]

# Print a shell completion script.
export extern "typst completions" [
    --help(-h)  # Print help
    shell: string@[bash elvish fish powershell zsh]  # The shell to generate completions for
]

# Print information for debugging Typst.
export extern "typst info" [
    --format(-f): string@[json yaml]  # Output format (human-readable when omitted)
    --pretty  # Pretty-print the JSON output
    --help(-h)  # Print help
]

# Print help for a subcommand.
export extern "typst help" [
    command?: string@[compile watch init query eval fonts update completions info help]  # Subcommand to show help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
