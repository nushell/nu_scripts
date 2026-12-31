# Completions for AT&T KornShell ksh93, in the completion language.

const ksh_options = {
    allexport: "Export all assigned variables (-a)"
    arrowkeysearch: "Enable history prefix search with up/down arrow keys"
    noarrowkeysearch: "Disable history prefix search on arrow keys"
    backslashctrl: "Treat backslash as escape character in line editor"
    nobackslashctrl: "Do not treat backslash as control escape in line editor"
    bgnice: "Run background jobs at lower scheduling priority"
    braceexpand: "Perform {a,b} brace expansion (-B)"
    clobber: "Allow > redirection to overwrite existing files (+C)"
    noclobber: "Prevent > redirection from overwriting existing files (-C)"
    emacs: "Enable Emacs-style inline command editing"
    errexit: "Exit immediately when an untested command fails (-e)"
    exec: "Execute read commands (+n)"
    noexec: "Read and check syntax without executing commands (-n)"
    functrace: "Cause functions to inherit DEBUG/ERR traps and xtrace"
    glob: "Perform pathname expansion (+f)"
    noglob: "Disable pathname expansion (-f)"
    globcasedetect: "Auto-detect case-insensitive filesystems during globbing"
    globex: "Enable extended regular/glob expressions"
    globstar: "Enable recursive ** directory traversal (-G)"
    gmacs: "Enable gmacs-style inline command editing"
    histexpand: "Enable !-style history expansion (-H)"
    histreedit: "Reload failed history substitution into edit buffer"
    histverify: "Load history expansion into edit buffer for verification"
    ignoreeof: "Do not exit interactive shell on EOF (-I)"
    interactive: "Run in interactive shell mode (-i)"
    keyword: "Accept variable=value assignments anywhere in command (-k)"
    letoctal: "Recognize leading-zero octal numbers in let / ((...))"
    log: "Record function definitions in history file"
    nolog: "Do not store function definitions in history file"
    login_shell: "Run as a login shell (-l)"
    login-shell: "Run as a login shell (-l)"
    markdirs: "Append trailing / to directory names matched by globs"
    monitor: "Enable job control (-m)"
    multiline: "Use multi-line editing for long command lines"
    notify: "Notify asynchronously when background jobs complete (-b)"
    pipefail: "Return rightmost non-zero status in pipelines"
    posix: "Enable full IEEE POSIX standard compliance"
    privileged: "Disable $ENV and user profile processing (-p)"
    rc: "Read /etc/ksh.kshrc and ${ENV-$HOME/.kshrc} (-E)"
    norc: "Skip reading kshrc startup files (+E)"
    restricted: "Run shell in restricted mode (-r)"
    showme: "Trace commands prefixed by ; without executing them"
    trackall: "Enable command path tracking aliases (-h)"
    unset: "Allow expanding unset variables without error (+u)"
    nounset: "Treat unset variables as errors during expansion (-u)"
    verbose: "Print shell input lines to standard error as read (-v)"
    vi: "Enable vi-style inline command editing"
    viraw: "Process each character immediately in vi edit mode"
    xtrace: "Print expanded commands and arguments before execution (-x)"
}

# Long --[no-]... and AST self-documentation flags for ksh93
type ksh_long_flags = (
    --help                                  # Display detailed option help and exit
    --version                               # Display ksh93 version string and exit
    --usage                                 # Display compact option usage synopsis and exit
    --man                                   # Display full manual page output and exit
    --html                                  # Display manual page formatted as HTML and exit
    --nroff                                 # Display manual page formatted as nroff and exit
    --dump-strings                          # Output translatable $"..." strings without executing (-D)
    --default                               # Restore all non-command-line options to defaults
    --state                                 # List option state as a reusable set command
    --[no-]allexport                        # Toggle exporting all assigned variables
    --[no-]arrowkeysearch                   # Toggle history search on up/down arrow keys
    --[no-]backslashctrl                    # Toggle backslash escape handling in editor
    --[no-]bgnice                           # Toggle lower priority for background jobs
    --[no-]braceexpand                      # Toggle {a,b} brace expansion
    --[no-]clobber                          # Toggle overwriting existing files with >
    --[no-]emacs                            # Toggle Emacs-style command-line editing
    --[no-]errexit                          # Toggle immediate exit on command failure
    --[no-]exec                             # Toggle command execution
    --[no-]functrace                        # Toggle function trap and xtrace inheritance
    --[no-]glob                             # Toggle pathname expansion
    --[no-]globcasedetect                   # Toggle case-sensitivity auto-detection in globs
    --[no-]globex                           # Toggle extended globbing mode
    --[no-]globstar                         # Toggle recursive ** directory globbing
    --[no-]gmacs                            # Toggle gmacs-style command-line editing
    --[no-]histexpand                       # Toggle !-style history expansion
    --[no-]histreedit                       # Toggle re-editing failed history expansions
    --[no-]histverify                       # Toggle verifying history expansions before running
    --[no-]ignoreeof                        # Toggle ignoring EOF in interactive shells
    --[no-]interactive                      # Toggle interactive shell mode
    --[no-]keyword                          # Toggle recognizing assignments anywhere on line
    --[no-]letoctal                         # Toggle leading-0 octal constants in arithmetic
    --[no-]log                              # Toggle saving function definitions in history
    --[no-]login_shell                      # Toggle login shell startup behavior
    --[no-]markdirs                         # Toggle appending / to globbed directory names
    --[no-]monitor                          # Toggle job control
    --[no-]multiline                        # Toggle multi-line command editing
    --[no-]notify                           # Toggle asynchronous background job notifications
    --[no-]pipefail                         # Toggle pipeline rightmost-failure exit status
    --[no-]posix                            # Toggle strict POSIX standard compliance
    --[no-]privileged                       # Toggle privileged mode
    --[no-]rc                               # Toggle reading kshrc startup files
    --[no-]restricted                       # Toggle restricted shell mode
    --[no-]showme                           # Toggle ;-prefixed dry-run command tracing
    --[no-]trackall                         # Toggle tracked command path aliases
    --[no-]unset                            # Toggle allowing unset variable expansion
    --[no-]verbose                          # Toggle printing shell input lines as read
    --[no-]vi                               # Toggle vi-style command-line editing
    --[no-]viraw                            # Toggle raw character input in vi mode
    --[no-]xtrace                           # Toggle printing commands before execution
)

# Short -/+ flags and -o/+o shared across ksh93 invocation modes
type ksh_common_flags = (
    ...ksh_long_flags
    -?                                      # Display option usage documentation and exit
    -a                                      # Export all assigned variables
    +a                                      # Disable automatic variable export
    -b                                      # Notify asynchronously of background job completion
    +b                                      # Disable asynchronous job completion notification
    -B                                      # Enable {a,b} brace expansion
    +B                                      # Disable {a,b} brace expansion
    -C                                      # Prevent > redirection from overwriting existing files
    +C                                      # Allow > redirection to overwrite existing files
    -D                                      # Output $"..." localization strings without executing
    +D                                      # Disable string dump mode
    -e                                      # Exit immediately when an untested command fails
    +e                                      # Disable immediate exit on command failure
    -E                                      # Read ${ENV-$HOME/.kshrc} startup file
    +E                                      # Skip reading ${ENV-$HOME/.kshrc} startup file
    -f                                      # Disable pathname expansion (globbing)
    +f                                      # Enable pathname expansion (globbing)
    -G                                      # Enable recursive ** globbing
    +G                                      # Disable recursive ** globbing
    -h                                      # Track command locations as aliases
    +h                                      # Disable command location tracking
    -H                                      # Enable !-style history expansion
    +H                                      # Disable !-style history expansion
    -I                                      # Ignore EOF in interactive shells
    +I                                      # Exit on EOF in interactive shells
    -i                                      # Run in interactive mode
    +i                                      # Disable forced interactive mode
    -k                                      # Place all assignment arguments in command environment
    +k                                      # Place only leading assignments in command environment
    -l                                      # Invoke as a login shell
    +l                                      # Disable forced login shell mode
    -m                                      # Enable job control
    +m                                      # Disable job control
    -n                                      # Read commands without executing them
    +n                                      # Execute commands normally
    -p                                      # Run in privileged mode without user profiles
    +p                                      # Drop effective privileges and reset privileged mode
    -P                                      # Use physical filesystem paths / profile execution
    +P                                      # Use logical directory paths
    -r                                      # Invoke in restricted shell mode
    +r                                      # Do not force restricted mode at startup
    +s                                      # Disable forced reading from standard input
    -t                                      # Exit after reading and executing one command
    +t                                      # Do not exit after one command
    -T                                      # Enable function trap and trace inheritance
    +T                                      # Disable function trap and trace inheritance
    -u                                      # Error when expanding unset variables
    +u                                      # Expand unset variables to empty string
    -v                                      # Print shell input lines to standard error as read
    +v                                      # Disable printing shell input lines
    -x                                      # Print commands and arguments as executed
    +x                                      # Disable execution tracing
    -o*: string@$ksh_options                # Enable a named shell option
    +o*: string@$ksh_options                # Disable a named shell option
)

# Run ksh93 interactively or on a script file.
@prefix
@options-first
@example "Execute a specific script" "ksh <path_to_script_ksh>"
@example "Check a specific script for syntax errors without executing it" "ksh -n <path_to_script_ksh>"
@example "Execute a specific script, printing each command in the script before executing it" "ksh -x <path_to_script_ksh>"
export extern ksh [
    ...ksh_common_flags
    -R: path                                # Write CIAO cross-reference database for script without executing
    script?: path                           # Shell script file to execute
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run a command string with ksh93 (-c).
@prefix
@options-first
export extern ksh [
    ...ksh_common_flags
    (-c)                                    # Read and execute commands from command_string operand
    -s                                      # Ignored when combined with -c
]

# Operands when `ksh -c` executes a command string.
@options-first
@example "Execute specific commands" 'ksh -c "<echo_ksh_is_executed>"'
export extern "ksh -c" [
    command_string: string@(script sh)      # Shell command string to execute
    command_name?: string                   # Value assigned to $0
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run ksh93 reading commands from standard input (-s).
@prefix
@options-first
export extern ksh [
    ...ksh_common_flags
    (-s)                                    # Read and execute commands from standard input
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
