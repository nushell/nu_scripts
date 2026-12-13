# Completions for fend, written in the completion language.
#
# fend (https://github.com/printfn/fend) is an arbitrary-precision unit-aware calculator. It takes
# repeatable `-e`/`--eval` expressions and `-f`/`--file` script files, reads existing file paths
# before `--` as files to evaluate (and everything else as expression tokens), and reads all words
# after `--` as expression tokens.

# Print help, version, or the embedded default configuration file and exit.
export extern fend [
    (
        --help(-h)               # Print help and file locations
        | --version(-v)          # Print the current fend version
        | -V                     # Print the current fend version
        | --default-config       # Print the default config.toml contents
        | --print-default-config # Print the default config.toml contents
    )
]

# Launch the fend REPL or evaluate unit-aware mathematical expressions and files.
export extern fend [
    --eval(-e)*: string  # Evaluate an expression string (may be given multiple times)
    --file(-f)*: path    # Read and evaluate expressions from a file (may be given multiple times)
    ...inputs: path      # Expression tokens or existing script files to evaluate
    --
    ...expr: string      # Literal expression tokens (file auto-detection disabled after `--`)
]

# Print help and configuration/history/cache paths.
export extern "fend help" []
