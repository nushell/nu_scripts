# Completions for yash, in the completion language.

const yash_options = {
    allexport: "Export all variables when assigned (-a)"
    braceexpand: "Enable {a,b} brace expansion"
    caseglob: "Perform case-sensitive filename expansion"
    clobber: "Allow > redirection to overwrite existing files (+C)"
    noclobber: "Disallow overwriting existing files via > redirection (-C)"
    cmdline: "Execute command string from operand (-c)"
    curasync: "Make newly started asynchronous job the current job"
    curbg: "Make job resumed via bg the current job"
    curstop: "Make newly stopped job the current job"
    dotglob: "Allow wildcards to match leading . in filenames"
    emacs: "Use Emacs-like key bindings for line editing"
    emptylastfield: "Preserve empty trailing field during field splitting"
    errexit: "Exit immediately when an untested command exits non-zero (-e)"
    errreturn: "Execute return in functions/scripts on untested non-zero status"
    exec: "Execute parsed commands (+n)"
    noexec: "Parse commands without executing them (-n)"
    extendedglob: "Enable extended recursive pathname expansion"
    forlocal: "Make for-loop iteration variable local by default"
    glob: "Perform filename expansion (+f)"
    noglob: "Disable filename expansion (-f)"
    hashondef: "Hash all command paths inside functions upon definition (-h)"
    histspace: "Omit lines beginning with a space from command history"
    ignoreeof: "Do not exit interactive terminal session on EOF"
    interactive: "Run in interactive shell mode (-i)"
    le-alwaysrp: "Keep right prompt visible even when input reaches it"
    lealwaysrp: "Keep right prompt visible even when input reaches it"
    le-compdebug: "Print debugging details during command completion"
    lecompdebug: "Print debugging details during command completion"
    le-convmeta: "Treat 8th bit of input bytes as Meta key in line editor"
    leconvmeta: "Treat 8th bit of input bytes as Meta key in line editor"
    le-noconvmeta: "Pass 8-bit characters literally without Meta conversion"
    lenoconvmeta: "Pass 8-bit characters literally without Meta conversion"
    le-predict: "Auto-suggest probable command lines while typing"
    lepredict: "Auto-suggest probable command lines while typing"
    le-predictempty: "Display command-line predictions even on empty prompt"
    lepredictempty: "Display command-line predictions even on empty prompt"
    le-promptsp: "Ensure each prompt begins cleanly at column 1"
    lepromptsp: "Ensure each prompt begins cleanly at column 1"
    le-trimright: "Trim trailing cursor space from right prompt when tight"
    letrimright: "Trim trailing cursor space from right prompt when tight"
    le-visiblebell: "Flash terminal instead of ringing audible bell"
    levisiblebell: "Flash terminal instead of ringing audible bell"
    log: "Record function definitions in command history"
    nolog: "Do not record function definitions in command history"
    login: "Run as a login shell (-l)"
    markdirs: "Append trailing / to directories matched by filename expansion"
    monitor: "Enable job control (-m)"
    notify: "Report job status changes immediately (-b)"
    notifyle: "Report job status changes immediately during line editing"
    nullglob: "Remove non-matching glob patterns instead of leaving them literal"
    pipefail: "Use last non-zero command status as pipeline exit status"
    posixly-correct: "Behave strictly as defined by POSIX"
    posixlycorrect: "Behave strictly as defined by POSIX"
    stdin: "Read commands from standard input (-s)"
    traceall: "Keep xtrace enabled during auxiliary prompt/completion commands"
    unset: "Expand unset variables to empty string (+u)"
    nounset: "Error when expanding unset variables (-u)"
    verbose: "Echo shell input lines as they are read (-v)"
    vi: "Use vi-like key bindings for line editing"
    xtrace: "Print trace of command execution and assignments (-x)"
}

# Long --[no-]... and invocation-only startup options for yash
type yash_long_flags = (
    --help                                  # Print usage help and exit
    --version(-V)                           # Print version information and exit
    --noprofile                             # Do not read login profile startup script
    --norcfile                              # Do not read interactive yashrc startup script
    --profile: path                         # Login profile script to source instead of ~/.yash_profile
    --rcfile: path                          # Interactive startup file to source instead of ~/.yashrc
    --[no-]allexport                        # Toggle exporting all variables on assignment
    --[no-]braceexpand                      # Toggle {a,b} brace expansion
    --[no-]caseglob                         # Toggle case-sensitive filename expansion
    --[no-]clobber                          # Toggle allowing > to overwrite existing files
    --[no-]curasync                         # Toggle making backgrounded async jobs current
    --[no-]curbg                            # Toggle making bg-resumed jobs current
    --[no-]curstop                          # Toggle making newly stopped jobs current
    --[no-]dotglob                          # Toggle matching leading . in globs
    --[no-]emacs                            # Toggle Emacs-like line-editing mode
    --[no-]emptylastfield                   # Toggle preserving empty last field on split
    --[no-]errexit                          # Toggle immediate exit on untested non-zero status
    --[no-]errreturn                        # Toggle implicit return on untested non-zero status
    --[no-]exec                             # Toggle executing parsed commands
    --[no-]extendedglob                     # Toggle extended filename expansion
    --[no-]forlocal                         # Toggle local loop variables in for statements
    --[no-]glob                             # Toggle filename expansion
    --[no-]hashondef                        # Toggle hashing commands when functions are defined
    --[no-]histspace                        # Toggle ignoring space-prefixed lines in history
    --[no-]ignoreeof                        # Toggle ignoring EOF in interactive terminals
    --[no-]interactive                      # Toggle interactive shell mode
    ++interactive                           # Explicitly disable interactive shell mode
    --[no-]le-alwaysrp                      # Toggle keeping right prompt always visible
    --[no-]le-compdebug                     # Toggle completion debug output
    --[no-]le-convmeta                      # Toggle 8th-bit Meta conversion in line editor
    --[no-]le-noconvmeta                    # Toggle literal 8-bit input in line editor
    --[no-]le-predict                       # Toggle line-editor command prediction
    --[no-]le-predictempty                  # Toggle prediction on an empty command line
    --[no-]le-promptsp                      # Toggle prompt start-of-line guard sequence
    --[no-]le-trimright                     # Toggle trimming right prompt trailing space
    --[no-]le-visiblebell                   # Toggle visible bell in line editor
    --[no-]log                              # Toggle recording function definitions in history
    --[no-]login                            # Toggle login shell behavior
    ++login                                 # Explicitly disable login shell behavior
    --[no-]markdirs                         # Toggle appending / to globbed directories
    --[no-]monitor                          # Toggle job control
    ++monitor                               # Explicitly disable job control
    --[no-]notify                           # Toggle immediate job status notifications
    --[no-]notifyle                         # Toggle job notifications during line editing
    --[no-]nullglob                         # Toggle removing unmatched glob patterns
    --[no-]pipefail                         # Toggle rightmost non-zero pipeline exit status
    --[no-]posixly-correct                  # Toggle strict POSIX conformance mode
    --[no-]traceall                         # Toggle tracing auxiliary commands under xtrace
    --[no-]unset                            # Toggle expanding unset variables without error
    --[no-]verbose                          # Toggle echoing shell input lines
    --[no-]vi                               # Toggle vi-like line-editing mode
    --[no-]xtrace                           # Toggle tracing command execution and assignments
)

# Short -/+ flags and -o/+o shared across yash invocation modes
type yash_common_flags = (
    ...yash_long_flags
    -a                                      # Export all assigned variables
    +a                                      # Disable automatic variable export
    -b                                      # Notify immediately on background job status change
    +b                                      # Report background job changes only before prompt
    -C                                      # Disallow overwriting existing files with >
    +C                                      # Allow overwriting existing files with >
    -e                                      # Exit immediately when an untested command fails
    +e                                      # Disable immediate exit on command failure
    -f                                      # Disable filename expansion (globbing)
    +f                                      # Enable filename expansion (globbing)
    -h                                      # Hash commands inside functions when defined
    +h                                      # Disable function-definition command hashing
    -i                                      # Run in interactive mode
    +i                                      # Disable interactive mode
    -l                                      # Run as a login shell
    +l                                      # Disable login shell mode
    -m                                      # Enable job control
    +m                                      # Disable job control
    -n                                      # Read commands without executing them
    +n                                      # Execute commands normally
    +s                                      # Disable reading commands from standard input
    ++stdin                                 # Disable reading commands from standard input
    +c                                      # Disable reading commands from operand string
    ++cmdline                               # Disable reading commands from operand string
    -u                                      # Error when expanding unset variables
    +u                                      # Expand unset variables to empty string
    -v                                      # Echo input lines as they are read
    +v                                      # Disable input echoing
    -x                                      # Print trace of executed commands and assignments
    +x                                      # Disable execution tracing
    -o*: string@$yash_options               # Enable a named shell option
    +o*: string@$yash_options               # Disable a named shell option
)

# Run yash interactively or on a script file.
@prefix
@options-first
export extern yash [
    ...yash_common_flags
    script?: path                           # Shell script file to execute
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run a command string with yash (-c / --cmdline; incompatible with -s).
@prefix
@options-first
export extern yash [
    ...yash_common_flags
    (--cmdline(-c))                         # Read and execute commands from command_string operand
]

# Operands for yash -c / --cmdline.
@options-first
export extern "yash -c" [
    command_string: string@(script sh)      # Shell command string to execute
    command_name?: string                   # Value assigned to special parameter $0
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run yash reading commands from standard input (-s / --stdin; incompatible with -c).
@prefix
@options-first
export extern yash [
    ...yash_common_flags
    (--stdin(-s))                           # Read and execute commands from standard input
    ...args: string                         # Positional parameters ($1, $2, ...)
]
