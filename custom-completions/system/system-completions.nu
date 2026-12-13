# Completions for the system's account and process tools, written in the completion language.
#
# chown, chgrp, su, id, groups, killall, pkill and pgrep, as GNU/Linux and the BSDs (macOS) spell
# them. Users and groups come from the engine's `users` and `groups` sources, pids from `processes`;
# process names from the running processes. `chown` reads `owner[:group]` with users before the
# colon and groups after it.

# The names of the running processes, with how many run under each name.
@refresh 2sec
def process-names []: nothing -> table<value: string, description: string> {
    ps | group-by name | items {|name, procs|
        let n = $procs | length
        {value: $name, description: (if $n == 1 { $"pid ($procs.0.pid)" } else { $"($n) processes" })}
    }
}

# An owner: `user`, `user:`, `user:group` or `:group`.
type system-owner = [user: string@users (":" (group: string@groups)?)?]
                  | [":" group: string@groups]

const killall_time_units = {
    s: "seconds"
    m: "minutes"
    h: "hours"
    d: "days"
    w: "weeks"
    M: "months"
    y: "years"
}

# A process age for killall's -o and -y, as `15m` or `1.5h`.
type killall-age = [n: int ("." frac: int)? unit: string@$killall_time_units]

const procps_namespaces = {
    ipc: "System V IPC and POSIX message queues"
    mnt: "Mount points"
    net: "Network devices, stacks and ports"
    pid: "Process ids"
    user: "User and group ids"
    uts: "Hostname and NIS domain name"
    cgroup: "Control group root directory"
}

# chown and chgrp shared options
type chown-common-flags = (
    (
        -H                  # With -R, follow symlinks named on the command line
        | -L                # With -R, follow every symlink to a directory
        | -P                # With -R, follow no symlinks (default)
    )*
    --recursive(-R)         # Change directories and their contents
    --[no-]dereference      # Change the symlink's target (default), or the symlink itself
    -h                      # Change symlinks themselves (--no-dereference)
    --changes(-c)           # Report only files that change
    --verbose(-v)           # Report every file processed
    --silent(-f)            # Suppress most error messages
    --quiet                 # Suppress most error messages
    --[no-]preserve-root    # Refuse to work recursively on /
    -x                      # Don't cross mount points (BSD)
)

# pgrep and pkill shared options
type procps-match-flags = (
    (
        --newest(-n)                          # Select only the most recently started process
        | --oldest(-o)                        # Select only the least recently started process
    )?
    --older(-O): int                          # Only processes older than this many seconds
    --full(-f)                                # Match the whole argument list
    --exact(-x)                               # Require an exact match
    --ignore-case(-i)                         # Ignore case
    --inverse(-v)                             # Select the processes that don't match
    --count(-c)                               # Print how many processes match
    --uid(-U): list<string@users>             # Only these real users
    --euid(-u): list<string@users>            # Only these effective users
    --group(-G): list<string@groups>          # Only these real groups
    --pid(-p): list<int@processes>            # Only these pids
    --parent(-P): list<int@processes>         # Only children of these parent pids
    --pgroup(-g): list<int>                   # Only these process groups (0 for its own)
    --session(-s): list<int>                  # Only these session ids (0 for its own)
    --terminal(-t): list<string>              # Only processes on these terminals
    --pidfile(-F): path                       # Only the pid in this file
    --logpidfile(-L)                          # The -F pid file must be locked
    --runstates(-r): string                   # Only processes in these states (D, R, S, T, Z)
    --ignore-ancestors(-A)                    # Leave out itself and its ancestors
    --require-handler(-H)                     # Only processes that handle the signal
    --ns: int@processes                       # Only processes in the namespaces of this pid
    --nslist: list<string@$procps_namespaces> # The namespaces --ns compares
    --cgroup: list<string>                    # Only processes in these cgroup v2 groups
    --env: list<string>                       # Only processes with these NAME or NAME=VALUE variables
)

# Change the owner and group of files.
@example "Change the group of a file to a group that the current user belongs to" "chown :<group> <path_to_file_or_directory>"
@example "Change a file's owner" "chown <user> <file>"
@example "Change a file's owner and group" "chown <user>:<group> <file>"
@example "Set user to match group value" "chown <user>: <file>"
@example "Set group to match user value" "chown :<group> <file>"
@example "Change a directory's owner recursively" "chown -R <user> <directory>"
@example "Change ownership to match another file" "chown --reference=<reference-file> <file>"
export extern chown [
    ...chown-common-flags
    --from: system-owner    # Only change files with this owner[:group]
    -n                      # Owner and group are numeric ids (BSD)
    owner: system-owner     # The new owner: owner, owner:group or :group
    ...files: path          # Files to change
]

# Give files the owner and group of another file.
export extern chown [
    ...chown-common-flags
    --from: system-owner    # Only change files with this owner[:group]
    (--reference: path)     # Use the owner and group of this file
    ...files: path          # Files to change
]

# Print chown's help or version.
export extern chown [
    (--help | --version)
]

# Change the group of files.
@example "Change the owner group of a file/directory" "chgrp <group> <path_to_file_or_directory>"
@example "Recursively change the owner group of a directory and its contents" "chgrp -R <group> <path_to_directory>"
@example "Change the owner group of a symbolic link" "chgrp -h <group> <path_to_symlink>"
@example "Change the owner group of a file/directory to match a reference file" "chgrp --reference <path_to_reference_file> <path_to_file_or_directory>"
@example "Change group" "chgrp <group-name-from> <group-name-to>"
export extern chgrp [
    ...chown-common-flags
    --from: system-owner    # Only change files with this owner[:group]
    -n                      # The group is a numeric id (BSD)
    group: string@groups    # The new group
    ...files: path          # Files to change
]

# Give files the group of another file.
export extern chgrp [
    ...chown-common-flags
    --from: system-owner    # Only change files with this owner[:group]
    (--reference: path)     # Use the group of this file
    ...files: path          # Files to change
]

# Print chgrp's help or version.
export extern chgrp [
    (--help | --version)
]

# su shared options
type su-flags = (
    --preserve-environment(-m)              # Keep the environment and the current shell
    -p                                      # Keep the environment (--preserve-environment)
    --whitelist-environment(-w): list<string@env>  # Keep these variables in a login shell
    --group(-g): string@groups              # Primary group (root only)
    --supp-group(-G)*: string@groups        # Supplementary group (root only)
    --login(-l)                             # Start a login shell
    --command(-c): string@(script sh)       # Command for the shell to run
    --session-command: string@(script sh)   # Command for the shell to run, in the same session
    --fast(-f)                              # Pass -f to the shell (csh, tcsh)
    --shell(-s): path                       # Shell to run
    --pty(-P)                               # Run in a new pseudo-terminal
)

# Run a shell as another user.
@example "Switch to a given user (requires the user's password)" "su <username>"
@example "Switch to a given user and simulate a full login shell" "su - <username>"
@example "Execute a command as another user" 'su - <username> -c "<command>"'
@example "Switch to a given user and use a specific shell (e.g., Zsh, fish, Bash)" "su -s /<path_to_shell> <username>"
@example "Display help" "su -h"
@example "Display version" "su -V"
@example "Switch to another user account" "su <user>"
export extern su [
    ...su-flags
    user?: string@users       # User to become (default root)
    ...args: string           # Arguments for the shell
]

# Run a login shell as another user: `su - user`.
export extern su [
    ...su-flags
    login: string@["-"]       # - starts a login shell, as --login does
    user?: string@users       # User to become (default root)
    ...args: string           # Arguments for the shell
]

# Print su's help or version.
export extern su [
    (--help(-h) | --version(-V))
]

# Print user and group ids.
@example "Display the current user identity" "id -un"
@example "Display the current user identity as a number" "id -u"
@example "Display the current primary group identity" "id -gn"
@example "Display the current primary group identity as a number" "id -g"
@example "Display all groups the current user belongs to" "id -Gn"
@example "Display an arbitrary user's ID (UID), group ID (GID), and groups to which they belong" "id <username>"
@example "Skip name lookup and specify the UID number explicitly" "id +<uid_number>"
export extern id [
    (
        --user(-u)       # Print only the effective user id
        | --group(-g)    # Print only the effective group id
        | --groups(-G)   # Print every group id
        | --context(-Z)  # Print only the security context
        | -p             # Readable output (BSD)
        | -P             # Print as a password file entry (BSD)
        | -A             # Print the process audit properties (BSD)
        | -M             # Print the MAC label (BSD)
        | -c             # Print the login class (BSD)
    )?
    --name(-n)           # Print names instead of numbers
    --real(-r)           # Print the real id, not the effective one
    --zero(-z)           # Separate entries with NUL
    -a                   # Ignored, for compatibility
    ...users: string@users  # Users to describe (default you)
]

# Print id's help or version.
export extern id [
    (--help | --version)
]

# Print the groups users are in.
@example "Print group memberships for a list of users" "groups <username1> <username2>"
export extern groups [
    ...users: string@users  # Users to describe (default you)
]

# Print groups' help or version.
export extern groups [
    (--help | --version)
]

# Signal processes by name (BSD and macOS).
@example "Terminate a process using the default `SIGTERM` (terminate) signal" "killall <process_name>"
@example "List available signal names (to be used without the `SIG` prefix)" "killall -l"
@example "Interactively ask for confirmation before termination" "killall -i <process_name>"
@example "Terminate a process using the `SIGINT` (interrupt) signal, which is the same signal sent by pressing `<Ctrl c>`" "killall -2 <process_name>"
@example "Force kill a process" "killall -9 <process_name>"
@example "Kill a running process" "killall <Process-name>"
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
    -t: string                      # Only processes on this terminal
    -c: string@process-names        # Only processes with this name
    "-<signal>": string@signals     # Signal to send (default TERM)
    ...names: string@process-names  # Processes to signal
]

# Signal processes by name (psmisc, on Linux).
export extern killall [
    --exact(-e)                     # Require an exact match of long names
    --ignore-case(-I)               # Ignore case
    --process-group(-g)             # Signal the process group of each process
    --younger-than(-y): killall-age # Only processes younger than this, as 15m
    --older-than(-o): killall-age   # Only processes older than this, as 2h
    --interactive(-i)               # Confirm before signalling each process
    --quiet(-q)                     # Be quiet when nothing matches
    --regexp(-r)                    # The names are extended regular expressions
    --signal(-s): string@signals    # Signal to send (default TERM)
    --user(-u): string@users        # Only processes of this user
    --verbose(-v)                   # Report what is done
    --wait(-w)                      # Wait for the processes to die
    --ns(-n): int@processes         # Only processes in the namespaces of this pid
    --context(-Z): string           # Only processes whose security context matches this pattern
    "-<signal>": string@signals     # Signal to send (default TERM)
    ...names: string@process-names  # Processes to signal
]

# List the signal names.
export extern killall [
    (
        --list(-l)      # List the signal names
        | --version(-V) # Print the version
        | --help        # Print help
    )
]

# Find processes by name or attributes.
@example "Return PIDs of any running processes with a matching command string" "pgrep <process_name>"
@example "Print the process name in addition to the PID (long output)" "pgrep -l <process_name>"
@example "Match processes against the full argument list instead of just the process name" 'pgrep -f "<process_name> <parameter>"'
@example "Print the PID together with the full argument list for each match" 'pgrep -fl "<process_name>"'
@example "Search for processes run by a specific user (effective UID)" "pgrep -u <username> <process_name>"
@example "Select only the newest (most recently started) matching process" "pgrep -n <process_name>"
@example "Also display the full command" "pgrep -a <process_name>"
@example "Get a list of PIDs matching <pattern>" "pgrep <pattern>"
@example "Kill all PIDs matching <pattern>" "pgrep -f <pattern> | xargs kill"
export extern pgrep [
    ...procps-match-flags
    --lightweight(-w)                 # Print thread ids instead of pids
    --list-name(-l)                   # Print each process's name with its pid
    --list-full(-a)                   # Print each command line with its pid (BSD: include ancestors)
    --delimiter(-d): string           # Delimiter between pids (default a newline)
    --shell-quote(-Q)                 # Quote the command lines for a shell
    --quiet(-q)                       # Print nothing
    ...patterns: string@process-names # Patterns of process names
]

# Print pgrep's help or version.
export extern pgrep [
    (--help(-h) | --version(-V))
]

# Signal processes by name or attributes.
@example "Kill all processes which match" 'pkill "<process_name>"'
@example "Kill all processes which match their full command instead of just the process name" 'pkill -f "<command_name>"'
@example "Force kill matching processes (can't be blocked)" 'pkill -9 "<process_name>"'
@example "Send `SIGUSR1` signal to processes which match" 'pkill -USR1 "<process_name>"'
@example "Kill the main `firefox` process to close the browser" 'pkill -o "<firefox>"'
@example "Kill a process using its full process name" "pkill <process-name>"
@example "Kill a process by its partial name" "pkill -f <string>"
export extern pkill [
    ...procps-match-flags
    --signal: string@signals          # Signal to send (default TERM)
    "-<signal>": string@signals       # Signal to send (default TERM)
    --echo(-e)                        # Print the name and pid of each process signalled
    --queue(-q): int                  # Send the signal with sigqueue and this value
    --mrelease(-m)                    # Release the memory of processes sent KILL
    --quiet                           # Print nothing
    -I                                # Confirm before signalling each process (BSD)
    ...patterns: string@process-names # Patterns of process names
]

# Print pkill's help or version.
export extern pkill [
    (--help(-h) | --version(-V))
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
