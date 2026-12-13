# Completions for GNU Bash 5.2 and bashbug, in the completion language.

const bash_set_options = {
    allexport: "Export all modified or newly created variables (-a)"
    braceexpand: "Perform brace expansion (-B)"
    emacs: "Use Emacs-style command-line editing"
    errexit: "Exit immediately when a command exits non-zero (-e)"
    errtrace: "Inherit ERR trap in shell functions and subshells (-E)"
    functrace: "Inherit DEBUG and RETURN traps in functions and subshells (-T)"
    hashall: "Cache command locations as they are looked up (-h)"
    histexpand: "Enable !-style history substitution (-H)"
    history: "Enable command history recording"
    ignoreeof: "Do not exit interactive shell on EOF"
    interactive-comments: "Allow #-prefixed comments in interactive commands"
    keyword: "Place all assignment arguments in command environment (-k)"
    monitor: "Enable job control (-m)"
    noclobber: "Disallow overwriting regular files with > redirection (-C)"
    noexec: "Read commands without executing them (-n)"
    noglob: "Disable pathname expansion (-f)"
    nolog: "Accepted for POSIX compatibility (ignored)"
    notify: "Report background job termination immediately (-b)"
    nounset: "Treat unset variables and parameters as errors (-u)"
    onecmd: "Exit after reading and executing one command (-t)"
    physical: "Do not follow symbolic links in cd and pwd (-P)"
    pipefail: "Return rightmost non-zero status in pipelines"
    posix: "Match POSIX standard behavior where defaults differ"
    privileged: "Disable $ENV/BASH_ENV and shell function import (-p)"
    verbose: "Print shell input lines as they are read (-v)"
    vi: "Use vi-style command-line editing"
    xtrace: "Print expanded commands before execution (-x)"
}

const bash_shopt_options = {
    assoc_expand_once: "Evaluate associative array subscripts only once"
    autocd: "Execute a directory name as if passed to cd"
    cdable_vars: "Treat missing cd target as variable holding directory path"
    cdspell: "Autocorrect minor spelling errors in cd directory names"
    checkhash: "Verify hashed command paths exist before executing"
    checkjobs: "List running and stopped jobs before exiting interactive shell"
    checkwinsize: "Update LINES and COLUMNS after each external command"
    cmdhist: "Save multi-line commands in a single history entry"
    compat31: "Enable Bash 3.1 compatibility behavior"
    compat32: "Enable Bash 3.2 compatibility behavior"
    compat40: "Enable Bash 4.0 compatibility behavior"
    compat41: "Enable Bash 4.1 compatibility behavior"
    compat42: "Enable Bash 4.2 compatibility behavior"
    compat43: "Enable Bash 4.3 compatibility behavior"
    compat44: "Enable Bash 4.4 compatibility behavior"
    compat50: "Enable Bash 5.0 compatibility behavior"
    compat51: "Enable Bash 5.1 compatibility behavior"
    complete_fullquote: "Quote all shell metacharacters during filename completion"
    direxpand: "Replace directory names with expanded variables during completion"
    dirspell: "Autocorrect directory spelling during filename completion"
    dotglob: "Include dotfiles in pathname expansion results"
    execfail: "Do not exit non-interactive shell if exec cannot run target"
    expand_aliases: "Expand command aliases"
    extdebug: "Enable extended debugging behavior for shell debuggers"
    extglob: "Enable extended ksh-style pattern matching operators"
    extquote: "Allow $'...' and $\"...\" quoting inside ${...} expansions"
    failglob: "Report expansion error when glob patterns match no files"
    force_fignore: "Always apply FIGNORE suffixes during word completion"
    globasciiranges: "Use C-locale ASCII ordering in glob bracket ranges"
    globskipdots: "Never match . or .. in pathname expansion"
    globstar: "Enable recursive ** directory globbing"
    gnu_errfmt: "Print shell error messages in standard GNU file:line format"
    histappend: "Append history list to HISTFILE on exit instead of overwriting"
    histreedit: "Allow re-editing a failed history substitution line"
    histverify: "Load history expansion into Readline buffer before running"
    hostcomplete: "Perform hostname completion on words containing @"
    huponexit: "Send SIGHUP to all jobs when an interactive login shell exits"
    inherit_errexit: "Inherit errexit setting inside command substitutions"
    interactive_comments: "Allow #-prefixed comments in interactive commands"
    lastpipe: "Run last pipeline element in current shell when job control is off"
    lithist: "Preserve embedded newlines in multi-line history entries"
    localvar_inherit: "Inherit value and attributes from variable of same name at outer scope"
    localvar_unset: "Mark unset local variables so outer values remain masked"
    login_shell: "Read-only indicator set when shell is started as a login shell"
    mailwarn: "Print warning if a checked mail file was accessed since last check"
    no_empty_cmd_completion: "Do not search PATH for completions on an empty line"
    nocaseglob: "Perform case-insensitive pathname expansion"
    nocasematch: "Perform case-insensitive pattern matching in case and [["
    noexpand_translation: "Do not expand variables in translated $\"...\" strings"
    nullglob: "Expand non-matching glob patterns to zero arguments"
    patsub_replacement: "Expand & in ${var/pat/rep} replacement to the matched text"
    progcomp: "Enable programmable completion facilities"
    progcomp_alias: "Allow programmable completion look-up for expanded aliases"
    promptvars: "Perform parameter and command expansion on prompt strings"
    restricted_shell: "Read-only indicator set when running in restricted mode"
    shift_verbose: "Print error when shift count exceeds positional parameter count"
    sourcepath: "Use PATH to locate files read by source / ."
    syslog_history: "Log shell history lines to syslog"
    varredir_close: "Automatically close file descriptors allocated via {var}>redir"
    xpg_echo: "Expand backslash-escape sequences in echo by default"
}

# Options shared across bash invocation modes
type bash_common_flags = (
    --debug                                 # Enable internal debugging mode
    --debugger                              # Read debugger profile and enable extdebug
    --dump-po-strings                       # Output translatable $"..." strings in PO format and exit
    --dump-strings                          # Output translatable $"..." strings and exit
    --help                                  # Display usage message and exit
    --init-file: path                       # Execute startup commands from file instead of ~/.bashrc
    --login(-l)                             # Act as if invoked as a login shell
    --noediting                             # Do not use GNU Readline in interactive mode
    --noprofile                             # Skip /etc/profile and login startup files
    --norc                                  # Skip /etc/bash.bashrc and ~/.bashrc in interactive mode
    --posix                                 # Match POSIX standard behavior where defaults differ
    --pretty-print                          # Pretty-print shell script without executing it
    --rcfile: path                          # Execute startup commands from file instead of ~/.bashrc
    --restricted(-r)                        # Start a restricted shell
    --verbose(-v)                           # Print shell input lines as they are read
    --version                               # Display version information and exit
    -a                                      # Export all modified or created variables
    +a                                      # Disable automatic export of modified variables
    -b                                      # Notify of background job termination immediately
    +b                                      # Disable immediate background job notifications
    -e                                      # Exit immediately if a command exits non-zero
    +e                                      # Disable immediate exit on command failure
    -f                                      # Disable pathname expansion (globbing)
    +f                                      # Enable pathname expansion (globbing)
    -h                                      # Remember command locations as they are looked up
    +h                                      # Disable command location hashing
    -i                                      # Run in interactive mode
    -k                                      # Place all assignment arguments in command environment
    +k                                      # Only place leading assignments in command environment
    -m                                      # Enable job control
    +m                                      # Disable job control
    -n                                      # Read commands without executing them
    +n                                      # Execute commands normally
    -p                                      # Run in privileged mode without reading $ENV
    +p                                      # Drop effective privilege and restore normal $ENV handling
    -t                                      # Exit after reading and executing one command
    +t                                      # Do not exit after a single command
    -u                                      # Treat unset variables as an error during expansion
    +u                                      # Expand unset variables to empty string
    +v                                      # Stop printing shell input lines as they are read
    -x                                      # Print commands and arguments as they are executed
    +x                                      # Disable command execution trace
    -B                                      # Enable brace expansion
    +B                                      # Disable brace expansion
    -C                                      # Disallow overwriting existing files via > redirection
    +C                                      # Allow overwriting existing files via > redirection
    -D                                      # Output translatable $"..." strings and exit
    +D                                      # Reset dump-strings invocation flag
    -E                                      # Inherit ERR trap in shell functions and subshells
    +E                                      # Do not inherit ERR trap in shell functions
    -H                                      # Enable !-style history substitution
    +H                                      # Disable !-style history substitution
    -P                                      # Use physical directory structure without following symlinks
    +P                                      # Follow symbolic links in directory builtins
    -T                                      # Inherit DEBUG and RETURN traps in functions and subshells
    +T                                      # Do not inherit DEBUG and RETURN traps
    -o*: string@$bash_set_options           # Enable a set -o shell option
    +o*: string@$bash_set_options           # Disable a set -o shell option
    -O*: string@$bash_shopt_options         # Enable a shopt shell option
    +O*: string@$bash_shopt_options         # Disable a shopt shell option
)

# Run GNU Bash interactively or on a script file.
@options-first
@example "Start an interactive shell session without loading startup configs" "bash --norc"
@example "Execute a specific script" "bash <path_to_script_sh>"
@example "Execute a specific script, printing each command before executing it" "bash -x <path_to_script_sh>"
@example "Execute a specific script and stop at the first error" "bash -e <path_to_script_sh>"
@example "Start a restricted shell session" "bash -r"
export extern bash [
    ...bash_common_flags
    script?: path                           # Shell script file to execute
    ...args: string                         # Positional parameters passed to the script
]

# Run a command string with GNU Bash (-c).
@options-first
export extern bash [
    ...bash_common_flags
    (-c)                                    # Read and execute commands from command_string operand
    -s                                      # Accept -s alongside -c
]

# Operands when `bash -c` executes a command string.
@options-first
@example "Execute specific commands" 'bash -c "<echo_bash_is_executed>"'
export extern "bash -c" [
    command_string: string@(script sh)      # Shell command string to execute
    command_name?: string                   # Value assigned to $0
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run GNU Bash reading commands from standard input (-s).
@options-first
export extern bash [
    ...bash_common_flags
    (-s)                                    # Read commands from standard input
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Report a bug in GNU Bash via formatted mail template.
export extern bashbug [
    --help                                  # Display usage help and exit
    --version                               # Display bashbug version and exit
    --
    bug_report_email_address?: string       # Recipient email address(es) for the bug report
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
