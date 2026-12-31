# Completions for ttyper, written in the completion language.
#
# ttyper is a terminal typing test; languages come from `ttyper --list-languages`. Original author:
# David Telenko.

# The languages ttyper has installed (`ttyper --list-languages`).
@refresh once
export def ttyper-languages []: nothing -> list<string> {
    try {
        ^ttyper --list-languages | complete
        | if $in.exit_code == 0 { $in.stdout | lines | str trim | where $it != '' } else { [] }
    } catch { [] }
}

# Terminal-based typing test.
export extern ttyper [
    --debug(-d)                                  # Print debug information
    --words(-w): int                             # Word count [default: 50]
    --config(-c): path                           # Use this config file
    (
        --language(-l): string@ttyper-languages  # Test language
        | --language-file: path                  # Read the test language from this file
    )?
    --no-backtrack                               # Disable backtracking to completed words
    --sudden-death                               # Restart on the first error
    contents?: path                              # File to type instead of a word list, or `-` for stdin
]

# Print help, the version, or the installed languages.
export extern ttyper [
    (
        --help(-h)          # Print help
        | --version(-V)     # Print version
        | --list-languages  # List installed languages
    )
]
