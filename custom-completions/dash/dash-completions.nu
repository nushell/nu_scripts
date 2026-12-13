# Completions for dash, the Debian Almquist shell, in the completion language.

const dash_options = {
    allexport: "Export all variables assigned to (-a)"
    debug: "Enable internal shell debug tracing"
    emacs: "Enable built-in Emacs command-line editor (-E)"
    errexit: "Exit immediately if any untested command fails (-e)"
    ignoreeof: "Ignore EOF from input when interactive (-I)"
    interactive: "Force interactive shell behavior (-i)"
    monitor: "Enable job control (-m)"
    noclobber: "Prevent overwriting existing files with > (-C)"
    noexec: "Read commands without executing them (-n)"
    noglob: "Disable pathname expansion (-f)"
    nolog: "Prevent saving function definitions in command history"
    notify: "Report background job completion asynchronously (-b)"
    nounset: "Error on expanding unset variables (-u)"
    pipefail: "Return rightmost non-zero exit status in pipelines"
    priv: "Do not read $ENV or import privileged environment (-p)"
    privileged: "Do not read $ENV or import privileged environment (-p)"
    stdin: "Read commands from standard input (-s)"
    verbose: "Write shell input to standard error as read (-v)"
    vi: "Enable built-in vi command-line editor (-V)"
    xtrace: "Trace commands before execution (-x)"
}

# Options shared across dash invocation modes
type dash_common_flags = (
    -a                                      # Export all variables assigned to
    +a                                      # Disable automatic variable export
    -b                                      # Enable asynchronous background job notifications
    +b                                      # Disable asynchronous background job notifications
    -C                                      # Do not overwrite existing files with >
    +C                                      # Allow overwriting existing files with >
    -e                                      # Exit immediately if any untested command fails
    +e                                      # Disable exit on untested command failure
    -E                                      # Enable built-in Emacs command-line editor
    +E                                      # Disable built-in Emacs command-line editor
    -f                                      # Disable pathname expansion (globbing)
    +f                                      # Enable pathname expansion (globbing)
    -I                                      # Ignore EOF from input when interactive
    +I                                      # Exit on EOF when interactive
    -i                                      # Force the shell to run interactively
    +i                                      # Disable forced interactive mode
    -l                                      # Act as if invoked as a login shell
    +l                                      # Act as a login shell
    -m                                      # Enable job control
    +m                                      # Disable job control
    -n                                      # Read commands without executing them
    +n                                      # Execute commands normally
    -p                                      # Enable privileged mode and drop $ENV startup
    +p                                      # Disable privileged mode and drop effective privileges
    -q                                      # Do not ignore SIGQUIT when interactive
    +q                                      # Restore default SIGQUIT handling
    +s                                      # Disable forced reading from standard input
    -u                                      # Error when expanding an unset variable
    +u                                      # Expand unset variables to empty string
    -v                                      # Write shell input to standard error as read
    +v                                      # Disable echoing input lines
    -V                                      # Enable built-in vi command-line editor
    +V                                      # Disable built-in vi command-line editor
    -x                                      # Write each command to standard error before executing
    +x                                      # Disable command execution trace
    -o*: string@$dash_options               # Enable a named shell option
    +o*: string@$dash_options               # Disable a named shell option
)

# Run dash interactively or on a script file.
@options-first
@example "Execute a specific script" "dash <path_to_script_sh>"
@example "Check a specific script for syntax errors" "dash -n <path_to_script_sh>"
@example "Execute a specific script while printing each command before executing it" "dash -x <path_to_script_sh>"
@example "Execute a specific script and stop at the first error" "dash -e <path_to_script_sh>"
export extern dash [
    ...dash_common_flags
    script?: path                           # Shell script file to execute
    ...args: string                         # Positional parameters passed to the script
]

# Run a command string with dash (-c).
@options-first
export extern dash [
    ...dash_common_flags
    (-c)                                    # Read and execute commands from command_string operand
    -s                                      # Accept -s alongside -c
]

# Operands when `dash -c` executes a command string.
@options-first
@example "Execute specific commands" 'dash -c "<echo_dash_is_executed>"'
export extern "dash -c" [
    command_string: string@(script sh)      # Shell command string to execute
    command_name?: string                   # Value assigned to $0
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run dash reading commands from standard input (-s).
@options-first
export extern dash [
    ...dash_common_flags
    (-s)                                    # Read commands from standard input
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
