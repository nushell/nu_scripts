# Completions for tcsh, in the completion language.

# Environment macro definition for -Dname[=value]
type tcsh_macro = [name: string@env ("=" value: string)?]

# General execution flags accepted by tcsh
type tcsh_common_flags = (
    -d                                      # Load directory stack from ~/.cshdirs
    -D<macro>*: tcsh_macro                  # Define environment variable name[=value]
    -e                                      # Exit if any invoked command exits non-zero
    -f                                      # Start faster by ignoring startup files
    -F                                      # Use fork() instead of vfork() when spawning
    -m                                      # Load ~/.tcshrc even if not owned by effective user
    -n                                      # Parse commands without executing them (syntax check)
    -q                                      # Accept SIGQUIT for debugging and disable job control
    -v                                      # Set verbose variable to echo input after history expansion
    -V                                      # Set verbose variable before reading startup files
    -x                                      # Set echo variable to print commands before execution
    -X                                      # Set echo variable before reading startup files
)

# Run tcsh interactively or on a script file.
@no-terminator
@options-first
@example "Start an interactive shell session without loading startup configs" "tcsh -f"
@example "Execute specific commands" 'tcsh -c "<echo_tcsh_is_executed>"'
@example "Execute a specific script" "tcsh <path_to_script_tcsh>"
@example "Check a specific script for syntax errors" "tcsh -n <path_to_script_tcsh>"
export extern tcsh [
    ...tcsh_common_flags
    -b: (--, script: path, ...args: string) # Break option processing and treat next argument as script file
    script?: path                           # Script file to execute
    ...args: string                         # Arguments placed in argv
]

# Run a command string with tcsh (-c).
@no-terminator
@options-first
export extern tcsh [
    ...tcsh_common_flags
    (-c: string@(script sh))                # Read and execute command from argument string
    -i                                      # Interactive shell mode
    -s                                      # Read commands from standard input
    -t                                      # Read and execute a single line of input
    ...args: string                         # Arguments placed in argv
]

# Run tcsh interactively (-i), from standard input (-s), or for one line (-t).
@no-terminator
@options-first
export extern tcsh [
    ...tcsh_common_flags
    (-i | -s | -t)+                         # Interactive, stdin, or single-line input mode
    ...args: string                         # Arguments placed in argv
]

# Start tcsh as a login shell (-l must be the sole option).
@no-terminator
export extern tcsh [
    (-l)                                    # Act as a login shell (must be the only option)
]

# Display tcsh usage help or version and exit.
@no-terminator
export extern tcsh [
    (--help | --version)                    # Print help message or version variable and exit
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
