# Completions for runiq v2 (https://github.com/whitfin/runiq), from src/options.rs and src/filters.rs.

# Uniqueness filter engines for -f / --filter
const RUNIQ_FILTERS = {
    quick: "XXH3 64-bit hashed set comparisons (default)"
    simple: "Exact raw byte set comparisons"
    sorted: "Adjacent duplicate removal on pre-sorted input (like Unix uniq)"
    compact: "Scalable Bloom filter with minimal memory footprint"
}

# Print runiq help or version
export extern runiq [
    (
        --help(-h)                              # Print help information
        | --version(-V)                         # Print version information
    )
]

# Filter unique lines from input streams and files efficiently
@options-first
export extern runiq [
    --filter(-f): string@$RUNIQ_FILTERS         # Uniqueness detection filter algorithm
    --invert(-i)                                # Print duplicate lines instead of unique lines
    --statistics(-s)                            # Print duplicate statistics table instead of lines
    ...inputs: path                             # Input files to filter (or '-' for stdin)
]
