# Completions for rc, the Plan 9 shell (Byron Rakitzis' port), in the completion language.

# Flags shared across rc invocation modes
type rc_common_flags = (
    -d                                      # Do not ignore SIGQUIT or SIGTERM
    -e                                      # Exit if any untested command exits non-zero
    -i                                      # Force interactive mode
    -I                                      # Force non-interactive mode
    -l                                      # Act as a login shell and read $home/.rcrc
    -n                                      # Parse input without executing commands
    -o                                      # Do not open /dev/null on closed fds 0, 1, or 2
    -p                                      # Protected mode: do not import functions from environment
    -v                                      # Echo input to standard error as it is read
    -x                                      # Print each command to standard error before execution
)

# Run rc interactively or on a script file.
@at-most-one [-i -I]
@options-first
export extern rc [
    ...rc_common_flags
    script?: path                           # Script file to execute
    ...args: string                         # Arguments placed in $*
]

# Run a command string with rc (-c).
@at-most-one [-i -I]
@options-first
export extern rc [
    ...rc_common_flags
    (-c: string@(script sh))                # Execute commands from argument string
    -s                                      # Also read commands from standard input
    ...args: string                         # Arguments placed in $*
]

# Run rc reading commands from standard input (-s).
@at-most-one [-i -I]
@options-first
export extern rc [
    ...rc_common_flags
    (-s)                                    # Read commands from standard input
    ...args: string                         # Arguments placed in $*
]
