# Completions for jaq (https://github.com/01mf02/jaq), from jaq/src/cli.rs and jaq-fmts/src/lib.rs.

# Data formats supported by jaq --from and --to
const JAQ_FORMATS = {
    raw: "Raw text strings"
    raw0: "NUL-delimited raw text strings"
    json: "JavaScript Object Notation (default)"
    cbor: "Concise Binary Object Representation"
    yaml: "YAML Ain't Markup Language"
    toml: "Tom's Obvious, Minimal Language"
    xml: "Extensible Markup Language"
    csv: "Comma-Separated Values"
    tsv: "Tab-Separated Values"
}

# Common input, output, module, and variable-binding flags shared across jaq filter readings
type jaq-common-flags = (
    (
        --from: string@$JAQ_FORMATS              # Input data format
        | --raw-input(-R)                        # Read input as raw text lines (same as --from raw)
        | --raw-input0                           # Read NUL-separated raw text strings (same as --from raw0)
    )?
    --null-input(-n)                             # Use null as the single input value
    --slurp(-s)                                  # Read all values per input into an array
    (
        --to: string@$JAQ_FORMATS                # Output data format
        | --raw-output(-r)                       # Write strings without quotes or escapes (same as --to raw)
        | --raw-output0                          # Write NUL-delimited strings (same as --to raw0)
    )?
    (
        --output(-o): path                       # Write output to file (infers output format from extension)
        | --in-place(-i)                         # Overwrite each input file in place
    )?
    --compact-output(-c)                         # Compact output without pretty-printing
    --join-output(-j)                            # Do not print a newline after each value (implies -r)
    --sort-keys(-S)                              # Sort object keys in output
    (
        --color-output(-C)                       # Force colored output
        | --monochrome-output(-M)                # Disable colored output
    )?
    (
        --tab                                    # Use tabs for indentation
        | --indent: int                          # Number of spaces per indentation level
    )?
    --library-path(-L)*: directory               # Search jaq modules from directory
    --arg*: (name: string, value: string)        # Bind $name to string value
    --argjson*: (name: string, json: string)     # Bind $name to parsed JSON value
    --slurpfile*: (name: string, file: path)     # Bind $name to array of values from file
    --rawfile*: (name: string, file: path)       # Bind $name to raw string contents of file
    --exit-status(-e)                            # Set exit status code based on the last output value
)

# Show jaq help or version
export extern jaq [
    (
        --help(-h)                               # Show command help
        | --version(-V)                          # Show jaq version
    )
]

# Run jq/jaq test suite files
export extern jaq [
    --library-path(-L)*: directory               # Search jaq modules from directory
    (--run-tests)                                # Run test suite from remaining file arguments
    ...tests: path                               # Test suite files
]

# A jq clone focused on correctness, speed, and simplicity (inline filter over files)
export extern jaq [
    ...jaq-common-flags
    (filter: string, ...files: path)?            # Optional filter expression followed by input files
]

# A jq clone focused on correctness, speed, and simplicity (filter loaded from file)
export extern jaq [
    ...jaq-common-flags
    (--from-file(-f))                            # Read filter expression from file
    filter_file: path                            # Path to filter script
    ...files: path                               # Input files
]

# A jq clone focused on correctness, speed, and simplicity (inline filter with positional strings)
export extern jaq [
    ...jaq-common-flags
    (--args)                                     # Collect remaining arguments into $ARGS.positional
    filter: string                               # Filter expression
    ...values: string                            # Positional string arguments
]

# A jq clone focused on correctness, speed, and simplicity (filter file with positional strings)
export extern jaq [
    ...jaq-common-flags
    (--from-file(-f))                            # Read filter expression from file
    (--args)                                     # Collect remaining arguments into $ARGS.positional
    filter_file: path                            # Path to filter script
    ...values: string                            # Positional string arguments
]
