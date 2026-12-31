# Completions for es, the extensible shell, in the completion language.

# Flags shared across es invocation modes
type es_common_flags = (
    -d                                      # Do not trap SIGQUIT or SIGTERM
    -e                                      # Exit if any untested command exits non-zero
    -i                                      # Force interactive shell mode
    -l                                      # Run $home/.esrc on startup as a login shell
    -n                                      # Parse input without executing commands
    -o                                      # Keep closed fds 0, 1, and 2 closed instead of opening /dev/null
    -p                                      # Protected mode: do not import functions from environment
    -v                                      # Echo all input to standard error
    -x                                      # Print commands to standard error before execution
    -G                                      # Print verbose garbage collector information (GCVERBOSE build)
    -I                                      # Print garbage collector summary statistics (GCINFO build)
    -L                                      # Print parsed syntax trees in LISP format (LISPTREES build)
    -P                                      # Enable execution profiling / protected environment extension
)

# Run es interactively or on a script file.
@options-first
@example "Search for a file or folder by name" "es <search_term>"
@example "Search using a `regex`" "es -r <regex>"
@example "Match whole words" "es -w <search_term>"
@example "Limit the number of results shown" "es -n <10> <search_term>"
@example "Search within a specific folder" "es -path <path_to_folder> <search_term>"
@example "List folders only" "es /ad"
@example "List files only" "es /a-d"
@example "Sort results (e.g., by name)" "es -sort <name-ascending>"
export extern es [
    ...es_common_flags
    -s?: (--, ...args: string)              # Read commands from standard input and stop option parsing
    script?: path                           # Script file to execute
    ...args: string                         # Arguments placed in $*
]

# Run a command string with es (-c; incompatible with -s).
@options-first
export extern es [
    ...es_common_flags
    (-c: string@(script sh))                # Execute command string
    ...args: string                         # Arguments placed in $*
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
