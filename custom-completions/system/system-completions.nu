# Completions for the system's account and process tools, written in the completion language.
#
# chown, chgrp, su, id, groups, killall, pkill and pgrep. Users and groups come from the engine's
# `users` and `groups` sources, pids from `processes`; process names from the running processes.
# `chown` reads `owner[:group]` with users before the colon and groups after it.

# The names of the running processes, with how many run under each name.
@refresh 2sec
def process-names []: nothing -> table<value: string, description: string> {
    ps | group-by name | items {|name, procs|
        let n = $procs | length
        {value: $name, description: (if $n == 1 { $"pid ($procs.0.pid)" } else { $"($n) processes" })}
    }
}

# An owner: `user`, `user:group` or `:group`.
type system-owner = [(user: string@users)? (":" (group: string@groups)?)?]

# Change the owner and group of files.
export extern chown [
    (
        -H                    # With -R, follow symlinks named on the command line
        | -L                  # With -R, follow every symlink to a directory
        | -P                  # With -R, follow no symlinks (default)
    )?
    (
        --from: system-owner  # Only change files with this owner[:group]
        | --reference: path   # Use the owner and group of this file
    )?
    --recursive(-R)           # Change directories and their contents
    --[no-]dereference        # Change the symlink's target (default), or the symlink itself
    -h                        # Change symlinks themselves (--no-dereference)
    --changes(-c)             # Report only files that change
    --verbose(-v)             # Report every file processed
    --silent(-f)              # Suppress most error messages
    --quiet                   # Suppress most error messages
    --[no-]preserve-root      # Refuse to work recursively on /
    -n                        # Owner and group are numeric ids (BSD)
    -x                        # Don't cross mount points (BSD)
    owner: system-owner       # The new owner: owner, owner:group or :group
    ...files: path            # Files to change
]

# Change the group of files.
export extern chgrp [
    (
        -H                    # With -R, follow symlinks named on the command line
        | -L                  # With -R, follow every symlink to a directory
        | -P                  # With -R, follow no symlinks (default)
    )?
    (
        --from: system-owner  # Only change files with this owner[:group]
        | --reference: path   # Use the group of this file
    )?
    --recursive(-R)           # Change directories and their contents
    --[no-]dereference        # Change the symlink's target (default), or the symlink itself
    -h                        # Change symlinks themselves (--no-dereference)
    --changes(-c)             # Report only files that change
    --verbose(-v)             # Report every file processed
    --silent(-f)              # Suppress most error messages
    --quiet                   # Suppress most error messages
    --[no-]preserve-root      # Refuse to work recursively on /
    -x                        # Don't cross mount points (BSD)
    group: string@groups      # The new group
    ...files: path            # Files to change
]

# Run a shell as another user.
export extern su [
    --login(-l)                 # Start a login shell
    -f                          # Start csh without reading its startup file
    --preserve-environment(-m)  # Keep the environment and the current shell
    --shell(-s): path           # Shell to run
    --command(-c): string@none  # Command for the shell to run
    login?: string@users        # User to become (default root)
    ...shell_arguments: string@none  # Arguments for the shell, like -c COMMAND
]

# Print user and group ids.
export extern id [
    (
        --user(-u)       # Print only the effective user id
        | --group(-g)    # Print only the effective group id
        | --groups(-G)   # Print every group id
        | -p             # Readable output (BSD)
        | -P             # Print as a password file entry (BSD)
        | -A             # Print the process audit properties (BSD)
    )?
    --name(-n)           # Print names instead of numbers
    --real(-r)           # Print the real id, not the effective one
    --zero(-z)           # Separate entries with NUL
    --context(-Z)        # Print the security context
    -a                   # Ignored, for compatibility
    user?: string@users  # User to describe (default you)
]

# Print the groups users are in.
export extern groups [
    ...users: string@users  # Users to describe (default you)
]

# Signal processes by name.
export extern killall [
    -d                              # Print what would be done, send nothing
    -s                              # Print what would be done, send nothing
    -e                              # Match the effective user id, not the real one
    -I                              # Confirm before signalling each process
    -m                              # The names are case-sensitive regular expressions
    -v                              # Report what is done
    -q                              # Be quiet when nothing matches
    -z                              # Include zombies
    -u: string@users                # Only processes of this user
    -t: string@none                 # Only processes on this terminal
    -c: string@process-names        # Only processes with this name
    "-<signal>": string@signals     # Signal to send (default TERM)
    ...names: string@process-names  # Processes to signal
]

# List the signal names.
export extern killall [
    (-l)  # List the signal names and exit
]

# Signal processes by name or attributes.
export extern pkill [
    (
        -n                             # Only the newest matching process
        | -o                           # Only the oldest matching process
    )?
    -a                                 # Include the ancestors of matched processes
    -f                                 # Match the whole argument list
    -i                                 # Ignore case
    -I                                 # Confirm before signalling each process
    -l                                 # Print each process's name with its pid
    -q                                 # Print nothing
    -v                                 # Select the processes that don't match
    -x                                 # Require an exact match
    -L                                 # The -F pid file must be locked
    -F: path                           # Only the pid in this file
    -G: list<string@groups>            # Only these real groups
    -g: list<int>                      # Only these process groups
    -P: list<int@processes>            # Only children of these parent pids
    -s: list<int>                      # Only these session ids
    -t: list<string@none>              # Only processes on these terminals
    -U: list<string@users>             # Only these real users
    -u: list<string@users>             # Only these effective users
    "-<signal>": string@signals        # Signal to send (default TERM)
    ...patterns: string@process-names  # Patterns of process names
]

# Find processes by name or attributes.
export extern pgrep [
    (
        -n                             # Only the newest matching process
        | -o                           # Only the oldest matching process
    )?
    -a                                 # Include the ancestors of matched processes
    -f                                 # Match the whole argument list
    -i                                 # Ignore case
    -l                                 # Print each process's name with its pid
    -q                                 # Print nothing
    -v                                 # Select the processes that don't match
    -x                                 # Require an exact match
    -L                                 # The -F pid file must be locked
    -d: string@none                    # Delimiter between pids
    -F: path                           # Only the pid in this file
    -G: list<string@groups>            # Only these real groups
    -g: list<int>                      # Only these process groups
    -P: list<int@processes>            # Only children of these parent pids
    -s: list<int>                      # Only these session ids
    -t: list<string@none>              # Only processes on these terminals
    -U: list<string@users>             # Only these real users
    -u: list<string@users>             # Only these effective users
    ...patterns: string@process-names  # Patterns of process names
]
