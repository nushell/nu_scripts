# Completions for dyff (https://github.com/homeport/dyff), from internal/cmd/.

# Color and truecolor mode values (gonvenience/bunt)
const DYFF_COLOR_MODES = {
    auto: "Detect terminal color support automatically"
    on: "Always enable color sequences"
    off: "Disable color sequences"
}

# Report output styles accepted by -o / --output
const DYFF_OUTPUT_STYLES = {
    human: "Side-by-side human-readable diff report (default)"
    bosh: "Alias for human BOSH-style diff output"
    brief: "One-line summary of detected changes"
    short: "Alias for brief summary output"
    summary: "Alias for brief summary output"
    github: "GitHub/Linguist diff syntax highlighting format"
    linguist: "Alias for github diff syntax format"
    gitlab: "GitLab/Rouge diff syntax highlighting format"
    rogue: "Alias for gitlab diff syntax format"
    gitea: "Gitea/Forgejo diff syntax highlighting format"
    forgejo: "Alias for gitea diff syntax format"
}

# Report comparison, formatting, and filtering flags shared by between and last-applied
type dyff-report-flags = (
    --output(-o): string@$DYFF_OUTPUT_STYLES    # Diff report output style
    --use-indent-lines[=]: bool                 # Draw vertical indentation guide lines (default true)
    --ignore-order-changes(-i)                  # Ignore list element order changes
    --ignore-whitespace-changes                 # Ignore leading or trailing whitespace differences
    --ignore-value-changes(-v)                  # Exclude scalar value changes and show structural changes only
    --detect-renames[=]: bool                   # Detect renamed documents and Kubernetes resources (default true)
    --format-strings[=]: bool                   # Pretty-format embedded JSON/YAML strings before comparing (default true)
    --no-table-style(-l)                        # Place text blocks in a single column instead of side by side
    --no-cert-inspection(-x)                    # Compare x509 PEM certificates as raw text without decoding
    --use-go-patch-style(-g)                    # Format paths using Go-Patch (/a/b) style instead of Spruce
    --minor-change-threshold: float             # Edit-distance ratio threshold for inline minor change highlighting
    --multi-line-context-lines: int             # Number of surrounding context lines in multi-line diffs
    --detect-kubernetes[=]: bool                # Identify Kubernetes resources by apiVersion/kind/metadata (default true)
    --additional-identifier*: string            # Additional field name used to match list entries by identity
    --filter*: list<string>                     # Restrict diff output to matching document paths
    --exclude*: list<string>                    # Exclude matching document paths from diff output
    --filter-regexp*: list<string>              # Restrict diff output to paths matching regular expressions
    --exclude-regexp*: list<string>             # Exclude paths matching regular expressions from diff output
    --omit-header(-b)                           # Omit the dyff banner and summary header
    --set-exit-code(-s --set-exit-status)       # Exit 0 on no differences, 1 on differences, 255 on error
)

# Shared formatting flags for dyff yaml and dyff json
type dyff-convert-flags = (
    --plain(-p)                                 # Output in plain mode without ANSI syntax highlighting
    --restructure(-r)                           # Reorder map keys into idiomatic human order
    --in-place(-i)                              # Overwrite each input file in place
    --omit-indent-helper(-O)                    # Omit vertical indentation helper guides in highlighted output
)

# Diff tool for YAML files, and sometimes JSON
@global
export extern dyff [
    --color(-c): string@$DYFF_COLOR_MODES       # Control ANSI color output
    --truecolor(-t): string@$DYFF_COLOR_MODES   # Control 24-bit truecolor output
    --fixed-width(-w): int                      # Override terminal width detection with fixed column count
    --preserve-key-order-in-json(-k)            # Preserve map key order when decoding JSON inputs
    --help(-h)                                  # Show command help
]

# Compare differences between two YAML or JSON input locations
export extern "dyff between(bw)" [
    --swap                                      # Swap from and to inputs before comparison
    --chroot: string                            # Change document root path in both inputs
    --chroot-of-from: string                    # Change document root path in the from input only
    --chroot-of-to: string                      # Change document root path in the to input only
    --chroot-list-to-documents                  # Treat a list target at chroot as a stream of documents
    ...dyff-report-flags
    from: path                                  # Base YAML/JSON file or URI (or '-' for stdin)
    to: path                                    # Target YAML/JSON file or URI (or '-' for stdin)
]

# Compare current Kubernetes resource state against metadata last-applied-configuration
export extern "dyff last-applied(la)" [
    ...dyff-report-flags
    file: path                                  # Kubernetes YAML or JSON manifest containing last-applied annotation
]

# Convert input documents to YAML while preserving map key order
export extern "dyff yaml(yml)" [
    ...dyff-convert-flags
    --enforce-document-start-marker             # Always print '---' YAML document start marker
    file: path                                  # First input YAML or JSON file
    ...files: path                              # Additional input files
]

# Convert input documents to JSON while preserving map key order
export extern "dyff json" [
    ...dyff-convert-flags
    file: path                                  # First input YAML or JSON file
    ...files: path                              # Additional input files
]

# Show the dyff version
export extern "dyff version" []

# Generate shell autocompletion scripts
export extern "dyff completion" []

# Generate autocompletion script for bash
export extern "dyff completion bash" [
    --no-descriptions                           # Disable completion descriptions
]

# Generate autocompletion script for zsh
export extern "dyff completion zsh" [
    --no-descriptions                           # Disable completion descriptions
]

# Generate autocompletion script for fish
export extern "dyff completion fish" [
    --no-descriptions                           # Disable completion descriptions
]

# Generate autocompletion script for powershell
export extern "dyff completion powershell" [
    --no-descriptions                           # Disable completion descriptions
]
