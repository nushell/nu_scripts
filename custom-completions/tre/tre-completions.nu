# Completions for tre (dduan/tre), in the completion language.

const TRE_COLOR_WHEN = {
    automatic: "Colorize when printing to a terminal (default)"
    always: "Always include ANSI colors"
    never: "Disable ANSI colors"
}

# Tree command, improved with shell editor aliases and gitignore awareness.
@example "Print directories only" "tre -d"
@example "Print JSON containing files in the tree hierarchy instead of the normal tree diagram" "tre -j"
@example "Print files and directories up to the specified depth limit (where 1 means the current directory)" "tre -l <depth>"
@example "Print all hidden files and directories using the specified colorization mode" "tre -a -c <automatic_always_never>"
@example "Print files within the tree hierarchy, assigning a shell alias to each file that, when called, will open the associated file using the provided `command` (or in `$EDITOR` by default)" "tre -e <command>"
@example "Print files within the tree hierarchy, excluding all paths that match the provided `regex`" "tre -E <regex>"
@example "Display help" "tre -h"
@example "Display version" "tre -V"
export extern tre [
    --all(-a)                                       # Print all files and directories, including hidden ones
    --simple(-s)                                    # Ignore gitignore rules and print normal tree
    --directories(-d)                               # List only directories in output
    --editor(-e)?: [cmd: string@command]            # Create e<N> editor aliases using COMMAND or $EDITOR
    --json(-j)                                      # Output JSON instead of a tree diagram
    --limit(-l): int                                # Maximum depth of the tree to display
    --exclude(-E)*: string                          # Exclude paths matching regex pattern
    --color(-c): string@$TRE_COLOR_WHEN             # When to colorize tree output
    --portable(-p)                                  # Use absolute paths in generated editor aliases
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
    path?: path                                     # Root directory or file to display (default .)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
