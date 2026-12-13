# The commands that run another command, written in the completion language: their own
# options, and the command line they run, which completes as a line of its own.

# A duration: a number with an optional unit (`10`, `5.5s`, `2m`, `1h`, `1d`).
type wrapper-duration = [number (string@[s m h d])?]

# A signal, by name or number.
type wrapper-signal = string@signals | int

# --- sudo and doas --------------------------------------------------------------------------------

# Run a command as another user.
@example "Run a command as the superuser" "sudo <less_var_log_syslog>"
@example "Run a command as another user and/or group" "sudo -u <user> -g <group> <id_-a>"
@example "Launch the default shell with superuser privileges and run login-specific files (`.profile`, `.bash_profile`, etc.)" "sudo -i"
@example "Launch the default shell with superuser privileges without changing the environment" "sudo -s"
@example "Launch the default shell as the specified user, loading the user's environment and reading login-specific files (`.profile`, `.bash_profile`, etc.)" "sudo -i -u <user>"
@example "List the allowed (and forbidden) commands for the invoking user in longer format" "sudo -ll"
@example "List contents of directory to which the user otherwise wouldn't have access" "sudo ls /usr/local/scrt"
@example "Edit the given file as the `www` user" "sudo -u www vi /var/www/index.html"
@example "Shut down (halt) the machine when 10 minutes have passed" 'sudo shutdown -h +10 "Cya soon!"'
@example "Note, that the above is the old method" "sudo systemctl reboot"
@example "Reset the current user's sudo(8) timestamp, resulting in the user having to once again enter his or her password when next using sudo(8)" "sudo -K"
@example "List the current user's sudo(8) privileges" "sudo -l"
@example "Run `CMD` as the `root` user, but maintain the current user's environment" "sudo -E [CMD]"
@example "Preserve user environment when running command" "sudo -E <cmd>"
@example "Define custom startup screen" "sudo nano /etc/motd"
@example "For root, list all services installed by brew" "sudo brew services list"
@example "As root, run the service formula without registering to launch at login" "sudo brew services run <brewservice>"
@example "As root, start the service formula immediately and register it to launch at login" "sudo brew services start <brewservice>"
@example "As root, stop the service formula immediately and unregister it from launching at login" "sudo brew services stop <brewservice>"
@example "As root, stop (if necessary) and start the service formula immediately and register it to launch at login" "sudo brew services restart <brewservice>"
@example "As root, remove all unused services" "sudo brew services cleanup"
@example "Install a package(s) by name, equal to `apt install <pkg_name>`" "sudo pacman -S <pkg_name>"
@example "Remove a package(s) by name, equal to `apt remove <pkg_name>`" "sudo pacman -Rs <pkg_name_installed>"
@example "Search for package(s), equal to `apt search <keyword>`" "sudo pacman -Ss <keyword>"
@example "Upgrade Packages, equal to `apt update` and then `apt upgrade <pkg_name>`" "sudo pacman -Syu <pkg_name>"
@example "Remove dependencies that are no longer needed, equal to `apt autoremove`" "sudo pacman -Qdtq | pacman -Rs -"
@example "Remove packages no longer included in any repositories, equal to `aptitude purge ~o`" "sudo pacman -Qmq | pacman -Rs -"
@example "Mark a package previously installed as a dependency as explicitly required, equal to `apt-mark manual <pkg_name>`" "sudo pacman -D --asexplicit <pkg_name>"
@example "Install package(s) as dependency / without marking as explicitly required, equal to `apt-mark auto <pkg_name>`" "sudo pacman -S --asdeps <pkg_name>"
@example "Only downloads the given package(s) without unpacking or installing them, equal to `apt install --download-only <pkg_name>` or `apt download <pkg_name>`" "sudo pacman -Sw <pkg_name>"
@example "Show a log of actions taken by the software management, equal to `less /var/log/dpkg.log`" "sudo less /var/log/pacman.log"
@example "Get a dump of the whole system information, equal to `apt-cache stats`" "sudo less /var/lib/pacman/local"
@example "Show all or most information about a package, equal to `apt show <pkg_name>` or `apt-cache policy <pkg_name>`" "sudo pacman -Si <pkg_name>"
@example "Show all or most information about a package, equal to `apt show <pkg_name>` or `apt-cache policy <pkg_name>`" "sudo pacman -Qi <pkg_name>"
@example "Display files provided by local package, equal to `dpkg -L <pkg_name>`" "sudo pacman -Ql <pkg_name>"
@example "Display files provided by a remote package, equal to `apt-file list <pkg_name>`" "sudo pacman -Fl <pkg_name>"
@example "Query the package which provides file, equal to `dpkg -S <file_name>` or `dlocate <file_name>`" "sudo pacman -Qo <file_name>"
@example "Displays packages which provide the given exp. aka reverse provides, equal to `apt-file search <pkg_name>`" "sudo pacman -F <pkg_name>"
@example "Search all packages to find the one which holds the specified file, equal to `apt-file search <file_name>`" "sudo pacman -F <file_name>"
@example "Show the changelog of a package, equal to `apt-get changelog <pkg_name>`" "sudo pacman -Qc <pkg_name>"
@example "Lists packages which have an update available, equal to `apt-get upgrade <- N`" "sudo pacman -Qu"
@example "Display a list of all packages in all installation sources that are handled by the packages management, equal to `apt-cache dumpavail` or `apt-cache dump`(Cache only) or `apt-cache pkgnames`" "sudo pacman -Sl"
@example "Generates a list of installed packages, equal to `dpkg --list | grep ^i`" "sudo pacman -Q"
@example "List packages that are installed but are not available in any installation source (anymore), equal to `deborphan`" "sudo pacman -Qm"
@example "Search locally installed package for names or descriptions, equal to `aptitude search ~i(~n $name|~d $description)`" "sudo pacman -Qs <keyword>"
@example "List packages not required by any other package, equal to `deborphan -anp1`" "sudo pacman -Qt"
@example "List packages installed explicitly (not as dependencies), equal to `apt-mark showmanual`" "sudo pacman -Qe"
@example "List packages installed automatically (as dependencies), equal to `apt-mark showauto`" "sudo pacman -Qd"
@example "Display packages which require X to be installed, equal to `apt-cache rdepends <pkg_name>` or `aptitude search ~D$pattern`" "sudo pacman -Sii <pkg_name>"
@example "Refresh the information about installation sources, equal to `apt-get update`" "sudo pacman -Sy"
@example "Verify package(s), equal to `debsums`" "sudo pacman -Qk"
@example "Reinstall given package, equal to `apt install --reinstall <pkg_name_installed>`" "sudo pacman -S <pkg_name_installed>"
@example "Verify dependencies of the complete system, equal to `apt-get check`" "sudo pacman -Dk"
@example "Query a package supplied on the command line rather than an entry in the package management database, equal to `dpkg -I <pkg_name>`" "sudo pacman -Qp <pkg_name>"
@example "List the contents of a package file, equal to `dpkg -c <pkg_name>`" "sudo pacman -Qpl <pkg_name>"
@example "Install local package file, equal to `apt install <pkg_file>`" "sudo pacman -U <pkg_file>"
@example "Add a local package to the local package cache mostly for debugging purposes, equal to `apt-cache add <pkg_file>`" "sudo cp <pkg_file> /var/cache/pacman/pkg/"
export extern sudo [
    ...env: [name: string@env "=" text]     # Variables to set for the command, NAME=value
    --askpass(-A)                           # Use a helper program for the password
    --auth-type(-a): string                 # BSD authentication type
    --background(-b)                        # Run the command in the background
    --bell(-B)                              # Ring the bell when prompting for the password
    --close-from(-C): int                   # Close file descriptors >= num
    --login-class(-c): string               # BSD login class
    --chdir(-D): directory@cwd              # Run the command in this directory
    --preserve-env(-E)[=]: list<string@env> # Preserve the user's environment (or these variables)
    --group(-g): string@groups              # Run the command as this group
    --set-home(-H)                          # Set HOME to the target user's home
    --host(-h)[=]: string@hosts             # Run the command on this host
    --login(-i)                             # Run a login shell
    --reset-timestamp(-k)                   # Invalidate cached credentials
    --list(-l)*                             # List the user's privileges (twice: in long form)
    --non-interactive(-n)                   # Avoid prompting for a password
    --preserve-groups(-P)                   # Keep the user's supplementary groups
    --prompt(-p): string                    # Custom password prompt
    --chroot(-R): directory                 # Change the root directory
    --role(-r): string                      # SELinux role
    --stdin(-S)                             # Read the password from standard input
    --shell(-s)                             # Run a shell
    --command-timeout(-T): wrapper-duration # Command timeout
    --type(-t): string                      # SELinux type
    --other-user(-U): string@users          # List another user's privileges
    --user(-u): string@users                # Run the command as this user
    ...command: string@command              # The command to run
]

# Edit files, manage the cached credentials, or print help or the version, instead of running a
# command.
export extern sudo [
    (
        --edit(-e)                          # Edit files instead of running a command
        | --remove-timestamp(-K)            # Remove the cached credentials
        | --validate(-v)                    # Update the cached credentials
        | --version(-V)                     # Print the version
        | --help                            # Print help
    )
    --user(-u): string@users                # Run the command as this user
    --group(-g): string@groups              # Run the command as this group
    --host(-h)[=]: string@hosts             # Run the command on this host
    --prompt(-p): string                    # Custom password prompt
    --non-interactive(-n)                   # Avoid prompting for a password
    --askpass(-A)                           # Use a helper program for the password
    --bell(-B)                              # Ring the bell when prompting for the password
    --stdin(-S)                             # Read the password from standard input
    --auth-type(-a): string                 # BSD authentication type
    --close-from(-C): int                   # Close file descriptors >= num
    --chdir(-D): directory@cwd              # Run the command in this directory
    --chroot(-R): directory                 # Change the root directory
    --role(-r): string                      # SELinux role
    --type(-t): string                      # SELinux type
    --command-timeout(-T): wrapper-duration # Command timeout
]

# The files `sudo -e` edits.
@example "Edit a file as the superuser with your default editor" "sudo -e <etc_fstab>"
export extern "sudo -e" [
    ...files: path                          # The files to edit
]

# Run a command as another user (OpenBSD).
@example "Run a command as root" "doas <command>"
@example "Run a command as another user" "doas -u <user> <command>"
@example "Launch the default shell as root" "doas -s"
@example "Parse a configuration file and check if the execution of a command as another user is allowed" "doas -C <path_to_config_file> <command>"
@example "Make `doas` request a password even after it was supplied earlier" "doas -L"
@example "Execute COMMAND as USER" "doas -u USER COMMAND"
@example "Show the contents of '/etc/shadow' as root" "doas cat /etc/shadow"
export extern doas [
    -a: string                              # BSD authentication style
    -u: string@users                        # Run the command as this user
    -C: path                                # Check a config file
    -L                                      # Clear persisted authorizations
    -n                                      # Non-interactive mode
    -s                                      # Run a shell
    ...command: string@command              # The command to run
]

# --- env ------------------------------------------------------------------------------------------

# Run a command in a modified environment.
@example "Run a program" "env <program>"
@example "Clear the environment and run a program" "env -i <program>"
@example "Remove variable from the environment and run a program" "env -u <variable> <program>"
@example "Set a variable and run a program" "env <variable>=<value> <program>"
@example "Set one or more variables and run a program" "env <variable1_value> <variable2_value> <variable3_value> <program>"
@example "Run a program under a different name" "env -a <custom_name> <program>"
@example "Set an environment variable and run a command" "env <variable>=<value> <command>"
@example "Set multiple environment variables and run a command" "env <variable_1>=<value> <variable_2>=<value> <command>"
@example "Remove an environment variable and run a command" "env -u <variable> <command>"
@example "Clear the environment and run a command" "env -i <command>"
export extern env [
    ("-")?                                  # Start with an empty environment, as -i does
    ...env: [name: string@env "=" text]     # Variables to set, NAME=value (offered as NAME=)
    --unset(-u)*: string@env                # Remove a variable from the environment
    --chdir(-C): directory@cwd              # Change the working directory
    --split-string(-S): string              # Process and split a string into arguments
    --argv0(-a): string                     # Pass this as argv[0]
    --file(-f): path                        # Read the environment from a file
    -P: string                              # Alternate PATH
    --ignore-environment(-i)                # Start with an empty environment
    --null(-0)                              # End each output line with NUL
    --block-signal[=]: list<wrapper-signal>     # Block these signals (all without a list)
    --default-signal[=]: list<wrapper-signal>   # Reset these signals to their default (all)
    --ignore-signal[=]: list<wrapper-signal>    # Ignore these signals (all)
    --list-signal-handling                  # List the signals that aren't handled the default way
    --debug(-v)                             # Print verbose information
    ...command: string@command              # The command to run
]

# Print help or the version.
export extern env [
    (
        --help                              # Print help
        | --version                         # Print the version
    )
]

# --- nice, nohup, time, exec ----------------------------------------------------------------------

# Run a command with a modified scheduling priority.
@example "Increment the current niceness value by 10" "nice nice"
@example "Launch a program with lowered priority" "nice -<niceness_value> <command>"
@example "Define the priority with an explicit option" "nice -n <-20_19> <command>"
export extern nice [
    --adjustment(-n): int                   # Add this to the niceness
    -<adjustment>: int                      # Add this to the niceness (-10)
    ...command: string@command              # The command to run
]

# Print help or the version.
export extern nice [
    (
        --help                              # Print help
        | --version                         # Print the version
    )
]

# Run a command immune to hangups.
@example "Run a process that can live beyond the terminal" "nohup <command> <argument1> <argument2>"
@example "Launch `nohup` in background mode" "nohup <command> <argument1> <argument2> &"
@example "Run a shell script that can live beyond the terminal" "nohup <path_to_script_sh> &"
@example "Run a process and write the output to a specific file" "nohup <command> <argument1> <argument2> ><path_to_output_file> &"
export extern nohup [
    ...command: string@command              # The command to run
]

# Print help or the version.
export extern nohup [
    (
        --help                              # Print help
        | --version                         # Print the version
    )
]

# Time a command.
@example "Run the `command` and print the time measurements to `stdout`" "time <command>"
@example "Create a very simple stopwatch (only works in Bash)" "time read"
@example "Display the current system time without prompting for a new time" "time /t"
export extern time [
    --output(-o): path                      # Write the timing to a file
    --format(-f): string                    # Output format
    --portability(-p)                       # POSIX output format
    --verbose(-v)                           # Verbose output
    --append(-a)                            # Append to the output file
    --quiet(-q)                             # Don't report the command's non-zero exit status
    -l                                      # Print rusage (BSD)
    -h                                      # Human-readable output (BSD)
    ...command: string@command              # The command to time
]

# Replace the shell with a command.
@example "Execute a specific command using the current environment variables" "exec <command_-with_-flags>"
@example "Execute a command with a (mostly) empty environment" "exec -c <command_-with_-flags>"
@example "Execute a command as a login shell" "exec -l <command_-with_-flags>"
@example "Execute a command with a different name" "exec -a <name> <command_-with_-flags>"
@example "Redirect all STDOUT from within a script to the given file" "exec > foo.log"
@example "Or, if on bash(1), this syntax is also viable" "exec &> foo.log"
export extern exec [
    -a: string                              # Pass this as argv[0]
    -c                                      # Run with an empty environment
    -l                                      # Place a dash at the start of argv[0]
    ...command: string@command              # The command to run
]

# --- timeout and watch ----------------------------------------------------------------------------

# Run a command with a time limit.
@example "Run `sleep 10` and terminate it after 3 seconds" "timeout 3s sleep 10"
@example "Send a signal to the command after the time limit expires (`TERM` by default, `kill -l` to list all signals)" "timeout -s <INT_HUP_KILL> <5s> <sleep_10>"
@example "Send verbose output to `stderr` showing signal sent upon timeout" "timeout -v <0_5s_1m_1h_1d> <command>"
@example "Preserve the exit status of the command regardless of timing out" "timeout -p <1s_1m_1h_1d> <command>"
@example "Send a forceful `KILL` signal after certain duration if the command ignores initial signal upon timeout" "timeout -k <5m> <30s> <command>"
export extern timeout [
    --signal(-s): wrapper-signal            # Signal to send on timeout
    --kill-after(-k): wrapper-duration      # Send KILL after this duration
    --foreground                            # Let the command read from the TTY
    --preserve-status                       # Exit with the command's status
    --verbose(-v)                           # Report any signal sent to stderr
    duration: wrapper-duration              # How long the command may run
    ...command: string@command              # The command to run
]

# Print help or the version.
export extern timeout [
    (
        --help                              # Print help
        | --version                         # Print the version
    )
]

# Run a command periodically, showing its output.
@example "Repeatedly run a command and show the result" "watch <command>"
@example "Re-run a command every 60 seconds" "watch -n 60 <command>"
@example "Monitor disk space, highlighting differences as they appear" "watch -d df"
@example "Repeatedly run a pipeline and show the result" 'watch "<command1> | <command2> | <command3>"'
@example "Exit `watch` if the visible output changes" "watch -g <lsblk>"
@example "Interpret terminal control characters" "watch -c <ls_--color_always>"
export extern watch [
    --interval(-n): number                  # Seconds to wait between updates
    --precise(-p)                           # Run the command at exact intervals
    --equexit(-q): int                      # Exit when the output is unchanged for N cycles
    --shotsdir(-s): directory               # Screenshot directory
    --differences(-d)[=]: string@[permanent]  # Highlight the differences between updates
    --no-title(-t)                          # Turn off the header
    --color(-c)                             # Interpret ANSI color sequences
    --no-color(-C)                          # Strip ANSI color sequences
    --beep(-b)                              # Beep when the command exits with an error
    --errexit(-e)                           # Freeze updates on a command error
    --chgexit(-g)                           # Exit when the output changes
    --no-wrap(-w)                           # Truncate long lines instead of wrapping them
    --exec(-x)                              # Pass the command to exec instead of sh -c
    ...command: string@command              # The command to run
]

# Print help or the version.
export extern watch [
    (
        --help(-h)                          # Print help
        | --version(-v)                     # Print the version
    )
]

# --- xargs ----------------------------------------------------------------------------------------

# Build and run command lines from standard input.
@example "Read a file for arguments to be given to a command" "xargs -a <path_to_file> <command>"
export extern xargs [
    --arg-file(-a): path                    # Read the items from a file
    --delimiter(-d): string                 # Input delimiter
    -E: string                              # Logical EOF string
    --eof(-e)[=]: string                    # Logical EOF string (deprecated)
    -I: string                              # Replace this string in the initial arguments
    --replace(-i)[=]: string                # Replace this string, {} by default (deprecated)
    -J: string                              # Replace string (BSD)
    -L: int                                 # At most this many input lines per command
    --max-lines(-l)[=]: int                 # At most this many input lines, 1 by default (deprecated)
    --max-args(-n): int                     # At most this many arguments per command
    --max-procs(-P): int                    # Run up to this many processes at a time
    -R: int                                 # At most this many replacements (BSD)
    --max-chars(-s): int                    # At most this many characters per command
    -S: int                                 # At most this many characters replaced (BSD)
    --process-slot-var: string              # Set this variable to the process slot
    --null(-0)                              # Items are terminated by NUL
    --no-run-if-empty(-r)                   # Do not run the command if the input is empty
    --verbose(-t)                           # Print each command line before running it
    --interactive(-p)                       # Ask before running each command
    --open-tty(-o)                          # Reopen stdin as /dev/tty in the command
    --exit(-x)                              # Exit if a command line is longer than --max-chars
    --show-limits                           # Print the limits on the command line length
    ...command: string@(command --placeholder "{}")  # The command to run
]

# Print help or the version.
export extern xargs [
    (
        --help                              # Print help
        | --version                         # Print the version
    )
]

# --- strace ---------------------------------------------------------------------------------------

# The syscall classes and common syscalls a `-e` expression names.
const strace_syscalls = {
    all: "Every syscall"
    none: "No syscall"
    "%file": "Syscalls that take a file name"
    "%process": "Process management (fork, execve, wait, …)"
    "%net": "Network syscalls"
    "%signal": "Signal syscalls"
    "%ipc": "SysV IPC syscalls"
    "%desc": "Syscalls on file descriptors"
    "%memory": "Memory mapping syscalls"
    "%creds": "Credential syscalls (getuid, setuid, …)"
    "%stat": "The stat family"
    "%lstat": "The lstat family"
    "%fstat": "The fstat family"
    "%statfs": "The statfs family"
    "%fstatfs": "The fstatfs family"
    "%clock": "Clock syscalls"
    "%pure": "Syscalls without arguments that always succeed"
    openat: "Open a file"
    read: "Read from a descriptor"
    write: "Write to a descriptor"
    execve: "Run a program"
    mmap: "Map memory"
    ioctl: "Control a device"
    futex: "Wait on a futex"
}

# The outcomes `-e status=` keeps.
const strace_statuses = {
    successful: "Returned without an error"
    failed: "Returned an error"
    unfinished: "Didn't return (exit, execve)"
    unavailable: "Returned, but strace couldn't read the result"
    detached: "Didn't return because strace detached"
    all: "Every outcome"
    none: "No outcome"
}

# A qualifying expression for `-e`: `trace=%file,openat`, `signal=!SIGIO`, `status=failed`, ….
type strace-expr = [("trace=" | "abbrev=" | "verbose=" | "raw=")? ("!")? list<string@$strace_syscalls>]
    | ["signal=" ("!")? list<wrapper-signal>]
    | ["status=" list<string@$strace_statuses>]
    | [("read=" | "write=") ("!")? list<int>]
    | [("fault=" | "inject=") text]
    | ["kvm=vcpu"]

# Trace the system calls of a command.
@example "Start tracing a program by executing it" "strace <program>"
@example "Start tracing file operations of a program" "strace -e trace=file <program>"
@example "Start tracing network operations of a program as well as all its forked and child processes, saving the output to a file" "strace -f -e trace=network -o <trace_txt> <program>"
@example "Strace a command" "strace <command>"
@example "Save the trace to a file" "strace -o <outfile> <command>"
@example "Follow only the open() system call" "strace -e trace=open <command>"
@example "Follow all the system calls which open a file" "strace -e trace=file <command>"
@example "Follow all the system calls associated with process management" "strace -e trace=process <command>"
@example "Follow child processes as they are created" "strace -f <command>"
@example "Count time, calls and errors for each system call" "strace -c <command>"
@example "Trace a running process (multiple PIDs can be specified)" "strace -p <pid>"
export extern strace [
    --columns(-a): int                      # Align return values at this column
    --output-append-mode(-A)                # Append to the output files
    --detach-on(-b): string@[execve]        # Detach when this syscall is reached
    (
        --summary-only(-c)                  # Count time, calls and errors, and print a summary
        | --summary(-C)                     # Like -c, and also print the trace
    )?
    --daemonize(-D)*                        # Run the tracer as a detached grandchild
    --debug(-d)                             # Print strace's own debug output
    -e*: strace-expr                        # Qualifying expression
    --env(-E)*: [name: string@env ("=" text)?]  # Set (VAR=value) or unset (VAR) a variable
    --follow-forks(-f)*                     # Trace child processes (twice: like --output-separately)
    --output-separately                     # Write each process's trace to its own file
    --interruptible(-I): int@[1 2 3 4]      # When strace can be interrupted by signals
    --instruction-pointer(-i)               # Print the instruction pointer at each syscall
    --stack-trace(-k)                       # Print the stack after each syscall
    --syscall-number(-n)                    # Print the syscall number
    --output(-o): path                      # Write the trace to a file
    --summary-syscall-overhead(-O): int     # Overhead of a syscall in microseconds
    --attach(-p)*: int@processes            # Attach to a process
    --trace-path(-P)*: path                 # Trace only the syscalls that access this path
    --quiet(-q)*                            # Suppress messages about attaching and detaching
    --relative-timestamps(-r)               # Print a relative timestamp with each syscall
    --string-limit(-s): int                 # Longest string to print
    --summary-sort-by(-S): string@[time min-time max-time avg-time calls errors name nothing]  # Sort the summary by this column
    --absolute-timestamps(-t)*              # Prefix each line with the time (twice: with microseconds)
    --syscall-times(-T)                     # Show the time spent in each syscall
    --user(-u): string@users                # Run the command as this user
    --no-abbrev(-v)                         # Print structures and arrays in full
    --summary-wall-clock(-w)                # Summarize the wall-clock time of syscalls
    --strings-in-hex(-x)*                   # Print non-ASCII strings in hex (twice: every string)
    --const-print-style(-X): string@[raw abbrev verbose]  # How to print named constants
    --decode-fds(-y)*                       # Print the paths of file descriptors (twice: more)
    (
        --successful-only(-z)               # Print only the syscalls that succeeded
        | --failed-only(-Z)                 # Print only the syscalls that failed
    )?
    --seccomp-bpf                           # Filter the traced syscalls with seccomp-bpf
    ...command: string@command              # The command to trace
]

# Print help or the version.
export extern strace [
    (
        --help(-h)                          # Print help
        | --version(-V)                     # Print the version
    )
]

# --- valgrind -------------------------------------------------------------------------------------

# A Valgrind yes or no.
type vg-bool = string@[yes no]

# Kinds of leak.
type vg-leak-kinds = list<string@[definite indirect possible reachable all none]>

# Run a command under a Valgrind tool. Valgrind's options take their value after `=` only.
@example "Use the (default) Memcheck tool to show a diagnostic of memory usage by `program`" "valgrind <program>"
@example "Use Memcheck to report all possible memory leaks of `program` in full detail" "valgrind --leak-check=full --show-leak-kinds=all <program>"
@example "Use the Cachegrind tool to profile and log CPU cache operations of `program`" "valgrind --tool=cachegrind <program>"
@example "Use the Massif tool to profile and log heap memory and stack usage of `program`" "valgrind --tool=massif --stacks=yes <program>"
export extern valgrind [
    --tool[=]: string@[memcheck cachegrind callgrind helgrind drd massif dhat lackey none exp-bbv]  # The tool to run (its options open below)
    --leak-check=: string@[no summary yes full]  # How to search for memory leaks
    --leak-resolution=: string@[low med high]   # How alike leak stacks must be to merge
    --show-leak-kinds=: vg-leak-kinds           # Leak kinds to show in full
    --errors-for-leak-kinds=: vg-leak-kinds     # Leak kinds that count as errors
    --leak-check-heuristics=: list<string@[all none stdstring length64 newarray multipleinheritance]>  # Heuristics for interior pointers
    --show-reachable=: vg-bool                   # Show reachable blocks in leak reports
    --show-possibly-lost=: vg-bool               # Show possibly lost blocks in leak reports
    --undef-value-errors=: vg-bool               # Report uses of undefined values
    --track-origins=: vg-bool                    # Track where undefined values come from
    --partial-loads-ok=: vg-bool                 # Allow loads from partly valid addresses
    --keep-stacktraces=: string@[alloc free alloc-and-free alloc-then-free none]  # Stacks to keep for each block
    --freelist-vol=: int                        # Size of the queue of freed blocks
    --xtree-leak=: vg-bool                       # Write leak results to an xtree file
    --xtree-leak-file=: path                     # The xtree leak file
    --trace-children=: vg-bool                   # Follow child processes across exec
    --trace-children-skip=: list<string>     # Programs not to follow
    --child-silent-after-fork=: vg-bool          # Don't print a child's output between fork and exec
    --vgdb=: string@[no yes full]                # Activate the gdbserver
    --vgdb-error=: int                          # Wait for gdb after this many errors
    --track-fds=: string@[no yes all]            # Report open file descriptors at exit
    --time-stamp=: vg-bool                       # Prefix messages with the time since startup
    --log-fd=: int                                 # Write the log to this descriptor
    --log-file=: path                            # Write the log to a file (%p: the pid)
    --log-socket=: string                     # Send the log to ipaddr:port
    --xml=: vg-bool                              # Write the output as XML
    --xml-fd=: int                                 # Write the XML to this descriptor
    --xml-file=: path                            # Write the XML to a file
    --xml-socket=: string                     # Send the XML to ipaddr:port
    --xml-user-comment=: string                  # Copy this comment into the XML
    --demangle=: vg-bool                         # Demangle symbol names
    --num-callers=: int                         # Stack frames to show
    --error-limit=: vg-bool                      # Stop reporting after too many errors
    --error-exitcode=: int                       # Exit code when errors were found
    --error-markers=: list<string>            # Lines to print before and after each error
    --show-error-list=: string@[no yes all]      # List the errors and suppressions at exit
    -s                                                   # Same as --show-error-list=yes
    --keep-debuginfo=: vg-bool                   # Keep the debug info of unloaded code
    --read-inline-info=: vg-bool                 # Read the inlined calls of the debug info
    --read-var-info=: vg-bool                    # Read the variables of the debug info
    --suppressions*=: path                       # Read suppressions from this file
    --gen-suppressions=: string@[no yes all]     # Print a suppression for each error
    --input-fd=: int                               # Read answers from this descriptor
    --dsymutil=: vg-bool                         # Run dsymutil on macOS
    --max-stackframe=: int                      # Largest stack frame
    --main-stacksize=: int                      # Size of the main thread's stack
    --fair-sched=: string@[no yes try]           # Schedule threads fairly
    --smc-check=: string@[none stack all all-non-file]  # Where to detect self-modifying code
    --verbose(-v)*                                       # Be more verbose
    --quiet(-q)                                          # Run silently
    ...command: string@command                           # The command to run
]

# Options of Callgrind.
export extern "valgrind --tool callgrind" [
    --callgrind-out-file=: path      # The profile file (%p: the pid)
    --dump-instr=: vg-bool           # Count costs per instruction
    --dump-line=: vg-bool            # Count costs per source line
    --collect-jumps=: vg-bool        # Count conditional jumps
    --collect-systime=: string@[no yes msec usec nsec]  # Count the time spent in syscalls
    --collect-bus=: vg-bool          # Count global bus events
    --cache-sim=: vg-bool            # Simulate the caches
    --branch-sim=: vg-bool           # Simulate branch prediction
    --instr-atstart=: vg-bool        # Instrument from the start
    --collect-atstart=: vg-bool      # Collect costs from the start
    --toggle-collect*=: string   # Toggle collection on entering and leaving this function
]

# Options of Massif.
export extern "valgrind --tool massif" [
    --massif-out-file=: path         # The profile file (%p: the pid)
    --heap=: vg-bool                 # Profile the heap
    --heap-admin=: int              # Administrative bytes of each block
    --stacks=: vg-bool               # Profile the stacks too
    --pages-as-heap=: vg-bool        # Profile pages instead of the heap
    --depth=: int                   # Depth of the allocation trees
    --alloc-fn*=: string         # Treat this function as an allocator
    --ignore-fn*=: string        # Ignore the allocations in this function
    --threshold=: number          # Smallest share of the heap to show in detail
    --peak-inaccuracy=: number    # How far from the peak a peak snapshot may be
    --time-unit=: string@[i ms B]    # Unit of time: instructions, milliseconds or bytes
    --detailed-freq=: int           # Every how many snapshots one is detailed
    --max-snapshots=: int           # Most snapshots to keep
]

# Options of Cachegrind.
export extern "valgrind --tool cachegrind" [
    --cachegrind-out-file=: path     # The profile file (%p: the pid)
    --cache-sim=: vg-bool            # Simulate the caches
    --branch-sim=: vg-bool           # Simulate branch prediction
    --instr-at-start=: vg-bool       # Instrument from the start
]

# Options of Helgrind.
export extern "valgrind --tool helgrind" [
    --free-is-write=: vg-bool        # Treat freeing memory as writing it
    --track-lockorders=: vg-bool     # Report inconsistent lock orders
    --history-level=: string@[none approx full]  # How much history to keep of conflicting accesses
    --conflict-cache-size=: int     # Size of the cache of conflicting accesses
    --check-stack-refs=: vg-bool     # Check races on stacks
]

# Options of DRD.
export extern "valgrind --tool drd" [
    --check-stack-var=: vg-bool      # Report races on stack variables
    --exclusive-threshold=: int        # Report mutexes held longer than this
    --first-race-only=: vg-bool      # Report only the first race of each variable
    --free-is-write=: vg-bool        # Treat freeing memory as writing it
    --report-signal-unlocked=: vg-bool  # Report signals sent without holding the mutex
    --shared-threshold=: int           # Report reader locks held longer than this
    --show-confl-seg=: vg-bool       # Show conflicting segments
    --trace-alloc=: vg-bool          # Trace memory allocations
    --trace-barrier=: vg-bool        # Trace barriers
    --trace-cond=: vg-bool           # Trace condition variables
    --trace-fork-join=: vg-bool      # Trace thread creation and joins
    --trace-hb=: vg-bool             # Trace happens-before annotations
    --trace-mutex=: vg-bool          # Trace mutexes
    --trace-rwlock=: vg-bool         # Trace reader-writer locks
    --trace-semaphore=: vg-bool      # Trace semaphores
]

# Print help or the version.
export extern valgrind [
    (
        --help(-h)                           # Print help
        | --help-debug                       # Print help, with the debugging options
        | --help-dyn-options                 # Print the options that can change at run time
        | --version                          # Print the version
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
