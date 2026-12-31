# Completions for mksh, the MirBSD Korn shell, in the completion language.

const mksh_options = {
    allexport: "Export all parameters assigned while enabled (-a)"
    asis: "Output C1 control characters unescaped when not in UTF-8 mode"
    bgnice: "Run background jobs at reduced scheduling priority"
    braceexpand: "Enable brace expansion {a,b}"
    emacs: "Enable Emacs-like interactive command-line editing"
    errexit: "Exit immediately when an untested command fails (-e)"
    gmacs: "Enable gmacs-like command-line editing (transpose-chars variant)"
    ignoreeof: "Do not exit interactive shell on single EOF"
    inherit-xtrace: "Preserve xtrace flag inside shell functions"
    interactive: "Run as an interactive shell (-i)"
    keyword: "Recognize parameter assignments anywhere in a command (-k)"
    login: "Run as a login shell (-l)"
    markdirs: "Append trailing / to directories during globbing (-X)"
    monitor: "Enable job control (-m)"
    noclobber: "Prevent > redirection from overwriting existing files (-C)"
    noexec: "Parse commands without executing them (-n)"
    noglob: "Disable pathname expansion (-f)"
    nohup: "Do not send SIGHUP to running jobs when login shell exits"
    nolog: "Accepted for Korn shell compatibility (no effect)"
    notify: "Print background job completion notices asynchronously (-b)"
    nounset: "Treat expansion of unset parameters as an error (-u)"
    physical: "Use physical filesystem paths in cd and pwd"
    pipefail: "Use rightmost non-zero exit code as pipeline status"
    posix: "Enable strict POSIX standards conformance"
    privileged: "Run in privileged setuid/setgid mode (-p)"
    restricted: "Run in restricted shell mode (-r)"
    sh: "Enable traditional /bin/sh compatibility mode"
    stdin: "Read commands from standard input (-s)"
    trackall: "Create tracked aliases for all executed commands (-h)"
    utf8-mode: "Enable UTF-8 string and line-editor processing (-U)"
    verbose: "Write shell input to standard error as read (-v)"
    vi: "Enable vi-like interactive command-line editing"
    vi-esccomplete: "Trigger completion on Esc in vi command mode"
    vi-tabcomplete: "Trigger completion on Tab in vi insert mode"
    viraw: "Accepted for Korn shell compatibility (always viraw)"
    xtrace: "Print expanded commands before execution (-x)"
}

const mksh_tty_targets = {
    "0": "Spawn on /dev/ttyC0 or /dev/tty0"
    "1": "Spawn on /dev/ttyC1 or /dev/tty1"
    "/dev/tty": "Spawn on current controlling terminal"
    "/dev/console": "Spawn on system console"
}

# Target specification for mksh -T ([!]tty or - to daemonize)
type mksh_tty = ["-" | ("!")? (tty: string@$mksh_tty_targets | tty: path)]

# Options shared across mksh invocation modes
type mksh_common_flags = (
    -a                                      # Export all assigned parameters
    +a                                      # Disable automatic parameter export
    -b                                      # Print job notifications asynchronously
    +b                                      # Report job notifications only before prompt
    -C                                      # Prevent > redirection from overwriting existing files
    +C                                      # Allow > redirection to overwrite existing files
    -e                                      # Exit immediately on untested command failure
    +e                                      # Disable immediate exit on command failure
    -f                                      # Disable file name pattern expansion
    +f                                      # Enable file name pattern expansion
    -h                                      # Create tracked aliases for executed commands
    +h                                      # Disable automatic tracked aliases
    -i                                      # Interactive shell
    +i                                      # Disable forced interactive mode
    -k                                      # Recognize name=value assignments anywhere in command
    +k                                      # Recognize assignments only before command name
    -l                                      # Login shell
    +l                                      # Disable forced login shell mode
    -m                                      # Enable job control monitoring
    +m                                      # Disable job control monitoring
    -n                                      # Parse commands without executing them
    +n                                      # Execute commands normally
    -p                                      # Run as a privileged shell
    +p                                      # Drop effective user and group privileges
    -r                                      # Run as a restricted shell
    +r                                      # Do not force restricted shell mode
    +s                                      # Do not force reading from standard input
    -U                                      # Enable UTF-8 mode
    +U                                      # Disable UTF-8 mode
    -u                                      # Error when expanding unset parameters
    +u                                      # Expand unset parameters to empty string
    -v                                      # Write shell input to standard error as read
    +v                                      # Disable input echoing
    -X                                      # Mark directories with trailing / during globbing
    +X                                      # Disable trailing / on globbed directories
    -x                                      # Print commands and arguments as executed
    +x                                      # Disable execution tracing
    -T: mksh_tty                            # Detach (-T -) or spawn on tty ([!]tty)
    +T: mksh_tty                            # Detach (+T -) or spawn on tty ([!]tty)
    -o*: string@$mksh_options               # Enable a named shell option
    +o*: string@$mksh_options               # Disable a named shell option
)

# Run mksh interactively or on a script file.
@options-first
export extern mksh [
    ...mksh_common_flags
    script?: path                           # Shell script file to execute
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run a command string with mksh (-c).
@options-first
export extern mksh [
    ...mksh_common_flags
    (-c)                                    # Read and execute commands from command_string operand
    -s                                      # Accept -s alongside -c
]

# Operands when `mksh -c` executes a command string.
@options-first
export extern "mksh -c" [
    command_string: string@(script sh)      # Shell command string to execute
    command_name?: string                   # Value assigned to $0
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run mksh reading commands from standard input (-s).
@options-first
export extern mksh [
    ...mksh_common_flags
    (-s)                                    # Read commands from standard input
    ...args: string                         # Positional parameters ($1, $2, ...)
]
