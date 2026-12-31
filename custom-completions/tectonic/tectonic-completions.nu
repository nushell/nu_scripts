# Completions for tectonic, the TeX/LaTeX engine, written in the completion language.
#
# `tectonic FILE` is the V1 interface; `tectonic -X COMMAND` the V2 one, which works on the
# document workspace of a Tectonic.toml.

const TECTONIC_CHATTER = {
    default: "The usual messages (default)"
    minimal: "Only warnings and errors"
}

const TECTONIC_OUTFMTS = {
    pdf: "PDF (default)"
    html: "HTML"
    xdv: "Extended DVI"
    aux: "The .aux files only"
    fmt: "A format file"
}

const TECTONIC_PASSES = {
    default: "Run TeX, BibTeX and xdvipdfmx until the references settle (default)"
    tex: "Run TeX once"
    bibtex_first: "Run BibTeX first, then as default"
}

const TECTONIC_PAPER = [letter a4 a5 b5 legal executive]

const TECTONIC_SHELLS = [bash elvish fish powershell zsh]

# A format: latex, plain, or another.
type tectonic-format = string@[latex plain] | string

# An unstable option of -Z (`-Z help` lists them).
type tectonic-unstable = [
    ("help" | "continue-on-errors" | "shell-escape" | "deterministic-mode")
    | "min-crossrefs=" count: int
    | "paper-size=" size: string@$TECTONIC_PAPER | string
    | "search-path=" dir: directory
    | "shell-escape-cwd=" dir: directory
]

# The outputs of the Tectonic.toml here.
def tectonic-outputs []: nothing -> table<value: string, description: string> {
    if not ('Tectonic.toml' | path exists) { return [] }
    try { open --raw Tectonic.toml | from toml | get -o output | default [] } catch { [] }
    | where { get -o name | is-not-empty }
    | each {|o| {value: ($o.name | into string), description: ($o | get -o type | default pdf)} }
}

# Options of a run of the engine
type tectonic-engine-flags = (
    --bundle(-b): string                       # The bundle to read support files from: a path or URL
    --only-cached(-C)                          # Use only cached support files
    --keep-intermediates(-k)                   # Keep the intermediate files
    --keep-logs                                # Keep the log files
    --print(-p)                                # Print the engine's output
    --untrusted                                # Disable the features unsafe on untrusted input
)

# Options of compiling one file
type tectonic-compile-flags = (
    --format(-f): tectonic-format              # The format to start the engine with (default: latex)
    --outfmt: string@$TECTONIC_OUTFMTS         # What to produce
    --makefile-rules: path                     # Write Makefile rules of the dependencies to this file
    --pass: string@$TECTONIC_PASSES            # Which engines to run
    --reruns(-r): int                          # Run TeX exactly this many more times
    --synctex                                  # Write SyncTeX data
    --hide*: path                              # Behave as if this file didn't exist
    --outdir(-o): directory                    # Where to write the output (default: the input's directory)
    -Z*: tectonic-unstable                     # An unstable option
    ...tectonic-engine-flags
)

# Print help or the version.
export extern tectonic [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# List the unstable options.
export extern tectonic [
    (-Z: string@[help])  # List the unstable options
]

# Compile a TeX file.
export extern tectonic [
    input: path                                # The file to compile, or - for stdin
    --chatter(-c): string@$TECTONIC_CHATTER    # How much to print
    --color: string@[auto always never]        # When to use colours
    ...tectonic-compile-flags
]

# Use the V2 interface, whose commands follow.
export extern tectonic [
    -X  # Use the V2 interface
]

# The V2 interface: work on a document workspace.
export extern "tectonic -X" [
    --chatter(-c): string@$TECTONIC_CHATTER    # How much to print
    --color: string@[auto always never]        # When to use colours
    --help(-h)                                 # Print help
    --version(-V)                              # Print the version
]

# Build the workspace's outputs.
export extern "tectonic -X build" [
    --open                                     # Open the document when it's built
    --target: string@tectonic-outputs.value    # Build only this output
    ...tectonic-engine-flags
    --help(-h)                                 # Print help
]

# Compile one TeX file.
@example "Compile a standalone TeX/LaTeX file" "tectonic -X compile <path_to_file_tex>"
@example "Compile a standalone TeX/LaTeX file with synctex data" "tectonic -X compile --synctex <path_to_file_tex>"
export extern "tectonic -X compile" [
    input: path                                # The file to compile, or - for stdin
    ...tectonic-compile-flags
    --help(-h)                                 # Print help
]

# Create a workspace in a new directory.
@example "Initialize a tectonic project in the specified directory" "tectonic -X new <project_name>"
export extern "tectonic -X new" [
    path?: directory                           # Where to create it (default: .)
    --bundle(-b): string                       # The bundle to record in Tectonic.toml
    --help(-h)                                 # Print help
]

# Create a workspace in the current directory.
export extern "tectonic -X init" [
    --bundle(-b): string                       # The bundle to record in Tectonic.toml
    --help(-h)                                 # Print help
]

# Rebuild the workspace when its files change.
export extern "tectonic -X watch" [
    --exec(-x)*: string                        # The V2 command to run on changes (default: build)
    --help(-h)                                 # Print help
]

# Build partly and print an intermediate file.
export extern "tectonic -X dump" [
    filename: string                           # The file to print
    --suffix(-s)                               # Print the files whose name ends with it
    --profile(-p): string@tectonic-outputs.value  # The output to build
    --only-cached(-C)                          # Use only cached support files
    --untrusted                                # Disable the features unsafe on untrusted input
    --help(-h)                                 # Print help
]

# Work with bundles of support files.
export extern "tectonic -X bundle" [
    --help(-h)                                 # Print help
]

# Print a file of the bundle.
export extern "tectonic -X bundle cat" [
    filename: string                           # The file
    --only-cached(-C)                          # Use only cached support files
    --help(-h)                                 # Print help
]

# List the files of the bundle.
export extern "tectonic -X bundle search" [
    term?: string                              # List only the names containing this
    --only-cached(-C)                          # Use only cached support files
    --help(-h)                                 # Print help
]

# Show tectonic's paths and completion scripts.
export extern "tectonic -X show" [
    --help(-h)                                 # Print help
]

# Print the directory of the user's bundle cache.
export extern "tectonic -X show user-cache-dir" [
    --help(-h)                                 # Print help
]

# Print the completion script of a shell.
export extern "tectonic -X show shell-completions" [
    shell: string@$TECTONIC_SHELLS             # The shell
    --help(-h)                                 # Print help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
