# Completions for sh, the shell of POSIX, in the completion language: what every shell that is
# installed under that name (bash, dash, busybox, zsh) takes.

const sh_options = {
    allexport: "Export every variable that is assigned (-a)"
    errexit: "Exit when a command fails untested (-e)"
    ignoreeof: "Do not exit an interactive shell on Ctrl-D"
    monitor: "Run jobs in process groups of their own (-m)"
    noclobber: "Do not overwrite files with > (-C)"
    noexec: "Read commands without running them (-n)"
    noglob: "Do not expand file names (-f)"
    nounset: "Fail on a variable that is not set (-u)"
    verbose: "Print lines as they are read (-v)"
    xtrace: "Print commands as they are run (-x)"
}

type sh-flags = (
    -a                          # Export every variable that is assigned
    -C                          # Do not overwrite files with >
    -e                          # Exit when a command fails untested
    -f                          # Do not expand file names
    -i                          # Be interactive
    -m                          # Run jobs in process groups of their own
    -n                          # Read commands without running them
    -o*: string@$sh_options     # Set an option by its name
    -u                          # Fail on a variable that is not set
    -v                          # Print lines as they are read
    -x                          # Print commands as they are run
)

# Run a script
@options-first
@example "Check a script for errors of syntax without running it" "sh -n <script>"
@example "Print each command of a script as it is run" "sh -x <script>"
@example "Stop a script at the first command that fails" "sh -eu <script>"
export extern sh [
    ...sh-flags
    script?: path               # Script to run
    ...args: string             # Arguments of the script
]

# Run the commands of a string
@options-first
@example "Run commands of the shell" "sh -c '<command>'"
@example "Run commands with arguments of their own" "sh -c 'echo \"$1\"' sh <argument>"
export extern sh [
    (-c)                        # Run the commands of the first argument
    ...sh-flags
    commands: string@(script sh)  # Commands to run
    name?: string               # What the commands have as $0
    ...args: string             # What the commands have as $1, $2, …
]

# Run what is read from standard input
@options-first
export extern sh [
    (-s)                        # Read commands from standard input
    ...sh-flags
    ...args: string             # What the commands have as $1, $2, …
]
