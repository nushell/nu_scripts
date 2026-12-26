# Completions for rargs (https://github.com/lotabout/rargs), from src/main.rs.

# Print rargs help or version
export extern rargs [
    (
        --help(-h)                              # Print help information
        | --version(-V)                         # Print version information
    )
]

# xargs + awk with regex pattern matching and capture-group substitution
export extern rargs [
    --read0(-0)                                 # Read input delimited by ASCII NUL (\0) characters
    --threads(-j --worker -w): int              # Number of worker threads to run concurrently (default 1)
    (
        --pattern(-p): string                   # Regex pattern with capture groups applied to each input line
        | --delimiter(-d): string               # Regex delimiter used to split each input line into fields
    )?
    --separator(-s): string                     # Output separator used when joining ranged fields like {1..3}
    --startnum(-n): int                         # Starting value for {LINENUM} / {LN} counter (default 1)
    --dry-run(-e)                               # Print expanded commands without executing them
    ...cmd: string@command                      # Command and template arguments ({0}, {1}, {name}, {1..3}) to run
]
