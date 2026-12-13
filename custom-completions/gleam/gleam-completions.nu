# Completions for gleam, the Gleam compiler, build tool, and Hex client.
#
# Modeled directly from gleam/compiler-cli/src/lib.rs, new.rs, docs.rs,
# dependencies.rs, hex.rs, and owner.rs.

const GLEAM_TARGETS = {
    options: {case_sensitive: false}
    completions: {
        erlang: "Compile for the Erlang/BEAM virtual machine"
        javascript: "Compile for JavaScript runtimes"
    }
}

const GLEAM_RUNTIMES = {
    options: {case_sensitive: false}
    completions: {
        nodejs: "Run JavaScript output on Node.js"
        deno: "Run JavaScript output on Deno"
        bun: "Run JavaScript output on Bun"
    }
}

const GLEAM_TEMPLATES = {
    options: {case_sensitive: false}
    completions: {
        erlang: "Generate an Erlang-targeted Gleam project"
        javascript: "Generate a JavaScript-targeted Gleam project"
    }
}

const GLEAM_AUDIT_FORMATS = {
    text: "Human-readable advisory report (default)"
    json: "Machine-readable JSON advisory report"
}

const GLEAM_RETIRE_REASONS = {
    other: "Retired for another reason"
    invalid: "Release artifact or metadata is invalid"
    security: "Release contains a security vulnerability"
    deprecated: "Package or release is deprecated"
    renamed: "Package has been renamed"
}

const GLEAM_OWNER_LEVELS = {
    maintainer: "Can publish releases and manage docs (default)"
    full: "Full ownership including adding and removing owners"
}

const GLEAM_HELP_TOPICS = {
    add: "Add new dependencies"
    audit: "Check for security advisories and retirements"
    build: "Build the project"
    check: "Type check the project"
    clean: "Delete build artifacts for this project"
    compile-package: "Compile a single Gleam package (low-level API)"
    deps: "Work with dependency packages"
    dev: "Run the project development entrypoint"
    docs: "Render or publish HTML documentation"
    export: "Export deployment or prelude artifacts"
    fix: "Rewrite deprecated Gleam code"
    format: "Format Gleam source code"
    help: "Print help for a subcommand"
    hex: "Work with the Hex package manager"
    lsp: "Run the Gleam language server"
    new: "Create a new Gleam project"
    publish: "Publish the project to Hex"
    remove: "Remove project dependencies"
    run: "Run the project entrypoint"
    shell: "Start an Erlang REPL with project code loaded"
    test: "Run the project tests"
    update: "Update dependency packages to latest versions"
}

# Read direct dependency names from gleam.toml and locked packages from manifest.toml.
@refresh --watch [gleam.toml manifest.toml]
def gleam-packages []: nothing -> table<value: string, description: string> {
    try {
        let direct = (
            if ("gleam.toml" | path exists) {
                let raw = (open --raw gleam.toml)
                let sections = ($raw | split row "[")
                $sections
                | where {|s| ($s | str starts-with "dependencies]") or ($s | str starts-with "dev_dependencies]") or ($s | str starts-with "dev-dependencies]") }
                | each {|s|
                    let kind = if ($s | str starts-with "dev") { "Dev dependency (gleam.toml)" } else { "Dependency (gleam.toml)" }
                    $s
                    | lines
                    | skip 1
                    | parse --regex '^\s*(?<value>[a-z][a-z0-9_]*)\s*='
                    | each {|r| {value: $r.value, description: $kind} }
                }
                | flatten
            } else { [] }
        )
        let locked = (
            if ("manifest.toml" | path exists) {
                open --raw manifest.toml
                | parse --regex '(?m)^\s*name\s*=\s*"(?<value>[a-z][a-z0-9_]*)"'
                | each {|r| {value: $r.value, description: "Locked package (manifest.toml)"} }
            } else { [] }
        )
        ($direct ++ $locked) | uniq-by value
    } catch { [] }
}

# Discover Gleam module names under src/, dev/, and test/.
@refresh --watch [src dev test]
def gleam-modules []: nothing -> table<value: string, description: string> {
    try {
        [
            {root: "src", label: "Source module"}
            {root: "dev", label: "Development module"}
            {root: "test", label: "Test module"}
        ]
        | each {|entry|
            if ($entry.root | path exists) {
                glob $"($entry.root)/**/*.gleam"
                | each {|f|
                    let rel = ($f | path relative-to ($entry.root | path expand) | str replace --regex '\.gleam$' '' | str replace --all '\' '/')
                    {value: $rel, description: $entry.label}
                }
            } else { [] }
        }
        | flatten
        | uniq-by value
    } catch { [] }
}

type gleam-pkg-spec = [package: string ("@" version: text)?]
type gleam-otp-map = [package: string "=" otp_app: string]

# Gleam compiler, build tool, and package manager.
export extern gleam [
    --help(-h)                                                              # Print help information
    --version(-V)                                                           # Print Gleam version
]

# Add new Hex dependencies to gleam.toml.
@example "Add a hex dependency to your project" "gleam add <dependency_name>"
export extern "gleam add" [
    --dev                                                                   # Add packages as dev-only dependencies
    --help(-h)                                                              # Print help information
    (...packages: gleam-pkg-spec)+                                          # Hex packages to add (name or name@version)
]

# Check dependencies for security advisories and retirements.
export extern "gleam audit" [
    --format: string@$GLEAM_AUDIT_FORMATS                                   # Output format for audit report
    --help(-h)                                                              # Print help information
]

# Build the Gleam project.
export extern "gleam build" [
    --warnings-as-errors                                                    # Treat compiler warnings as build errors
    --target(-t): string@$GLEAM_TARGETS                                     # Compilation platform to target
    --no-print-progress                                                     # Suppress build progress output
    --help(-h)                                                              # Print help information
]

# Type check the Gleam project without code generation.
export extern "gleam check" [
    --target(-t): string@$GLEAM_TARGETS                                     # Compilation platform to target
    --help(-h)                                                              # Print help information
]

# Delete build artifacts for this project.
export extern "gleam clean" [
    --help(-h)                                                              # Print help information
]

# Compile a single Gleam package (low-level build-tool interface).
export extern "gleam compile-package" [
    (--target: string@$GLEAM_TARGETS)                                       # Compilation platform for generated package
    (--package: directory)                                                  # Directory of the Gleam package
    (--out: directory)                                                      # Output directory for compiled artifacts
    (--lib: directory)                                                      # Directory of precompiled dependency libraries
    --javascript-prelude: path                                              # Relative path to JavaScript prelude module
    --no-beam                                                               # Skip Erlang-to-BEAM bytecode compilation
    --no-dev                                                                # Skip dev/, test/, and dev_dependencies
    --otp-app-names: list<gleam-otp-map>                                    # Comma-separated package=otp_app mappings
    --help(-h)                                                              # Print help information
]

# Work with dependency packages.
export extern "gleam deps" [
    --help(-h)                                                              # Print help information
]

# List all dependency packages.
export extern "gleam deps list" [
    --help(-h)                                                              # Print help information
]

# Download all dependency packages.
export extern "gleam deps download" [
    --help(-h)                                                              # Print help information
]

# List all outdated dependencies.
export extern "gleam deps outdated" [
    --help(-h)                                                              # Print help information
]

# Update dependency packages to their latest compatible versions.
export extern "gleam deps update" [
    --help(-h)                                                              # Print help information
    ...packages: string@gleam-packages | string                             # Optional package names to update
]

# Display a tree of all dependency packages.
export extern "gleam deps tree" [
    (
        --package(-p): string@gleam-packages | string                       # Package to use as the root of the tree
        | --invert(-i): string@gleam-packages | string                      # Invert tree direction and focus on package
    )?
    --help(-h)                                                              # Print help information
]

# Run the project development entrypoint.
export extern "gleam dev" [
    --target(-t): string@$GLEAM_TARGETS                                     # Compilation platform to target
    --runtime: string@$GLEAM_RUNTIMES                                       # JavaScript runtime to target
    --no-print-progress                                                     # Suppress build progress output
    --help(-h)                                                              # Print help information
    --
    ...arguments: string                                                    # Arguments passed to the dev entrypoint
]

# Render or manage HTML documentation for the package.
export extern "gleam docs" [
    --help(-h)                                                              # Print help information
]

# Render HTML documentation locally.
export extern "gleam docs build" [
    --open                                                                  # Open rendered docs in a browser
    --target(-t): string@$GLEAM_TARGETS                                     # Compilation platform to target
    --help(-h)                                                              # Print help information
]

# Publish HTML documentation to HexDocs.
export extern "gleam docs publish" [
    --help(-h)                                                              # Print help information
]

# Remove HTML documentation from HexDocs.
export extern "gleam docs remove" [
    (--package: string)                                                     # Name of the Hex package
    (--version: string)                                                     # Version of the docs to remove
    --help(-h)                                                              # Print help information
]

# Export deployment bundles, precompiled archives, or metadata from the project.
export extern "gleam export" [
    --help(-h)                                                              # Print help information
]

# Export precompiled Erlang in a single standalone escript file.
export extern "gleam export escript" [
    --help(-h)                                                              # Print help information
]

# Export precompiled Erlang shipment directory suitable for deployment.
export extern "gleam export erlang-shipment" [
    --help(-h)                                                              # Print help information
]

# Bundle the package into a tarball suitable for publishing to Hex.
export extern "gleam export hex-tarball" [
    --help(-h)                                                              # Print help information
]

# Export the Gleam JavaScript prelude module.
export extern "gleam export javascript-prelude" [
    --out: path                                                             # Output file path (defaults to stdout)
    --help(-h)                                                              # Print help information
]

# Export the Gleam TypeScript prelude definitions.
export extern "gleam export typescript-prelude" [
    --out: path                                                             # Output file path (defaults to stdout)
    --help(-h)                                                              # Print help information
]

# Export project modules, functions, and types metadata as JSON.
export extern "gleam export package-interface" [
    --out: path                                                             # Output JSON file path (defaults to stdout)
    --help(-h)                                                              # Print help information
]

# Export gleam.toml package metadata as JSON.
export extern "gleam export package-information" [
    --out: path                                                             # Output JSON file path (defaults to stdout)
    --help(-h)                                                              # Print help information
]

# Rewrite deprecated Gleam syntax in project source files.
export extern "gleam fix" [
    --help(-h)                                                              # Print help information
]

# Format Gleam source files or directories.
export extern "gleam format" [
    --stdin                                                                 # Read Gleam source from standard input
    --check                                                                 # Verify inputs are formatted without writing
    --help(-h)                                                              # Print help information
    ...files: path                                                          # Files or directories to format
]

# Print help message or help for given subcommands.
export extern "gleam help" [
    ...subcommand: string@$GLEAM_HELP_TOPICS                                # Subcommand names to inspect
]

# Work with the Hex package manager.
export extern "gleam hex" [
    --help(-h)                                                              # Print help information
]

# Log in to Hex and store API credentials.
export extern "gleam hex authenticate" [
    --help(-h)                                                              # Print help information
]

# Retire a published release on Hex.
export extern "gleam hex retire" [
    (--package: string)                                                     # Name of the package to retire
    (--version: string)                                                     # Version string to retire
    (--reason: string@$GLEAM_RETIRE_REASONS)                                # Retirement reason code
    --help(-h)                                                              # Print help information
    message?: string                                                        # Optional retirement explanation message
]

# Un-retire a previously retired release on Hex.
export extern "gleam hex unretire" [
    (--package: string)                                                     # Name of the package to un-retire
    (--version: string)                                                     # Version string to un-retire
    --help(-h)                                                              # Print help information
]

# Revert a release published within the last 24 hours, removing it from Hex.
export extern "gleam hex revert" [
    --package: string                                                       # Name of the package to revert
    --version: string                                                       # Version string to revert
    --help(-h)                                                              # Print help information
]

# Manage Hex package ownership.
export extern "gleam hex owner" [
    --help(-h)                                                              # Print help information
]

# Add a new owner to a Hex package.
export extern "gleam hex owner add" [
    (--package: string)                                                     # Name of the Hex package
    (--user: string)                                                        # Username or email of additional owner
    --level: string@$GLEAM_OWNER_LEVELS                                     # Ownership level to grant
    --help(-h)                                                              # Print help information
]

# Transfer ownership of a Hex package to another Hex user.
export extern "gleam hex owner transfer" [
    (--package: string)                                                     # Name of the Hex package
    (--user: string)                                                        # Username or email of new owner
    --help(-h)                                                              # Print help information
]

# Run the Gleam Language Server Protocol (LSP) server.
export extern "gleam lsp" [
    --help(-h)                                                              # Print help information
]

# Create a new Gleam project.
@example "Create a new gleam project" "gleam new <project_name>"
export extern "gleam new" [
    --name: string                                                          # Override project package name
    --template: string@$GLEAM_TEMPLATES                                     # Project template to scaffold
    --skip-readme                                                           # Skip creating README.md
    --skip-git                                                              # Skip git init and .gitignore/.github files
    --skip-github                                                           # Skip creating .github/* workflow files
    --help(-h)                                                              # Print help information
    project_root: path                                                      # Directory path for the new project
]

# Read and print parsed gleam.toml configuration for debugging.
export extern "gleam print-config" [
    --help(-h)                                                              # Print help information
]

# Publish the project to the Hex package repository.
export extern "gleam publish" [
    --replace                                                               # Replace the latest release with this one
    --yes(-y)                                                               # Automatically accept confirmation prompts
    --help(-h)                                                              # Print help information
]

# Remove dependencies from gleam.toml.
export extern "gleam remove" [
    --help(-h)                                                              # Print help information
    (...packages: string@gleam-packages | string)+                          # Dependency packages to remove
]

# Run the project main entrypoint or a specified module.
@example "Run a project for a particular platform and runtime" "gleam run --target <platform> --runtime <runtime>"
export extern "gleam run" [
    --target(-t): string@$GLEAM_TARGETS                                     # Compilation platform to target
    --runtime: string@$GLEAM_RUNTIMES                                       # JavaScript runtime to target
    --module(-m): string@gleam-modules | string                             # Module containing main() to execute
    --no-print-progress                                                     # Suppress build progress output
    --help(-h)                                                              # Print help information
    --
    ...arguments: string                                                    # Arguments passed to the Gleam program
]

# Start an interactive Erlang REPL with compiled Gleam modules loaded.
export extern "gleam shell" [
    --help(-h)                                                              # Print help information
]

# Compile and run the project's test suite.
export extern "gleam test" [
    --target(-t): string@$GLEAM_TARGETS                                     # Compilation platform to target
    --runtime: string@$GLEAM_RUNTIMES                                       # JavaScript runtime to target
    --help(-h)                                                              # Print help information
    --
    ...arguments: string                                                    # Arguments passed to the test runner
]

# Update dependency packages to their latest compatible versions.
export extern "gleam update" [
    --help(-h)                                                              # Print help information
    ...packages: string@gleam-packages | string                             # Optional package names to update
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
