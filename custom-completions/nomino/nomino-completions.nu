# Completions for nomino (yaa110/nomino), in the completion language.

const NOMINO_ORDERS = {options: {case_sensitive: false}, completions: {
    asc: "Natural ascending filename order"
    desc: "Natural descending filename order"
}}

# Shared flags accepted across all nomino renaming modes.
type nomino-common-flags = (
    --test(-t --dry-run)                            # Dry-run mode without renaming actual files
    --mkdir(-k)                                     # Recursively create missing parent directories of OUTPUT
    --overwrite(-w)                                 # Overwrite existing destination files instead of prepending _
    --no-extension(-E)                              # Do not preserve input file extensions in sort/regex modes
    --dir(-d): directory@cwd                        # Set working directory before renaming
    --generate(-g): path                            # Write JSON rename map to file after renaming
    --quiet(-q)                                     # Do not print rename map table to stdout
)

# Batch rename utility using positional SOURCE regex and OUTPUT template.
export extern nomino [
    ...nomino-common-flags
    --max-depth: int                                # Maximum subdirectory traversal depth in regex mode
    --depth: int                                    # Override inferred subdirectory depth in regex mode
    source: string                                  # Regex pattern matched against filenames
    output: string                                  # Output template with {G:P} capture/padding placeholders
]

# Batch rename utility using --regex(-r) pattern and OUTPUT template.
export extern nomino [
    ...nomino-common-flags
    --max-depth: int                                # Maximum subdirectory traversal depth in regex mode
    --depth: int                                    # Override inferred subdirectory depth in regex mode
    (--regex(-r): string)                           # Regex pattern matched against filenames
    output: string                                  # Output template with {G:P} capture/padding placeholders
]

# Batch rename utility using natural --sort(-s) enumeration and OUTPUT template.
export extern nomino [
    ...nomino-common-flags
    (--sort(-s): string@$NOMINO_ORDERS)             # Natural filename sort order for enumeration
    output: string                                  # Output template using {} or {1:P} index placeholder
]

# Batch rename utility applying an existing JSON rename map file.
export extern nomino [
    ...nomino-common-flags
    (--map(-m --from-file): path)                   # JSON map file of output-to-input rename pairs
    output?: string                                 # Optional output template
]

# Print nomino help or version information.
export extern nomino [
    (
        --help(-h)                                  # Print help information
        | --version(-V)                             # Print version information
    )
]
