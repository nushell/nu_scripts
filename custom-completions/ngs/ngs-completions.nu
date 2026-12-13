# Completions for NGS, the Next Generation Shell, and nd, in the completion language.

# Next Generation Shell — modern programming language and shell for DevOps
@options-first
@requires [--verbose] [--test]
@example "Execute a code snippet" 'ngs -e "<echo_ngs_is_executed>"'
@example "Execute a script" "ngs <path_to_script_ngs>"
@example "Display version" "ngs --version"
export extern ngs [
    --help(-h)                                  # Show CLI usage help and exit
    --version                                   # Print NGS version and exit
    --verbose                                   # Print full exception and backtrace on test failure (requires --test)
    (
        --test                                  # Run Test(...) suites in the given test files
        | -e?: string                           # Evaluate expression (defaults to fetch() on stdin if omitted)
        | -E?: string                           # Evaluate expression without loading stdlib.ngs
        | -p?: string                           # Evaluate expression and print result in human-readable NGS format
        | -pi?: string                          # Evaluate expression and print detailed inspect() output
        | -pil?: string                         # Evaluate expression and print inspect() of each element one per line
        | -pj?: string                          # Evaluate expression and print result encoded as JSON
        | -ppj?: string                         # Evaluate expression and print result as pretty-formatted JSON
        | -pjl?: string                         # Evaluate expression and print each element as JSON Lines
        | -pl?: string                          # Evaluate expression and print each result element on its own line
        | -pc?: string                          # Evaluate expression and print result serialized as NGS code()
        | -pt?: string                          # Evaluate expression and print result formatted as a table
        | -f: path                              # Execute specified NGS script file
    )?
    script?: path                               # NGS script file to execute (use '.' for ./ngsfile)
    ...args: string                             # Arguments forwarded to main() or namespace subcommands
]

# Additional test files when `ngs --test` is active
export extern "ngs --test" [
    ...test_files: path                         # Additional NGS test files to execute
]

# NGS Data (`nd`) — stream and AWS CLI JSON data manipulation tool (`bin/nd`)
@options-first
export extern nd [
    --help(-h)                                  # Show nd help message and exit
    --examples                                  # Print usage examples and exit
    -a                                          # Parse AWS CLI output, unwrap top-level resource array, and normalize Tags
    -n                                          # Do not print final result
    -r                                          # Print raw Str result instead of JSON
    ...code: string                             # NGS expressions operating on parsed input `d` (leading `.field` implies `d.field`)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
