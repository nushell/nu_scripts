# Completions for zsh, in the completion language.

const zsh_emulations = {
    zsh: "Native Z shell mode"
    sh: "Bourne / POSIX sh emulation"
    ksh: "Korn shell emulation"
    csh: "C shell emulation"
    bash: "Bourne-Again shell emulation (sh mode)"
    rzsh: "Restricted native Z shell mode"
    rsh: "Restricted Bourne sh emulation"
    rksh: "Restricted Korn shell emulation"
    rcsh: "Restricted C shell emulation"
}

const zsh_options = {
    aliases: "Expand command aliases"
    aliasfuncdef: "Allow defining functions named after existing aliases"
    allexport: "Automatically export subsequently defined parameters (-a)"
    alwayslastprompt: "Return cursor to last prompt after listing completions"
    alwaystoend: "Move cursor to end of word after inserting a full completion"
    appendcreate: "Allow >> to create missing files even under NO_CLOBBER"
    appendhistory: "Append session history to HISTFILE rather than replacing it"
    autocd: "cd into a directory when executed as a command name (-J)"
    autocontinue: "Send SIGCONT to stopped jobs removed from job table by disown"
    autolist: "Automatically list choices on ambiguous completion (-9)"
    automenu: "Start menu completion on repeated completion keystrokes"
    autonamedirs: "Register parameter holding absolute directory path as named dir"
    autoparamkeys: "Remove auto-inserted trailing space before delimiter after param"
    autoparamslash: "Append trailing / when completing a parameter holding a directory"
    autopushd: "Make cd push the old directory onto the directory stack (-N)"
    autoremoveslash: "Remove auto-completed trailing / before delimiter or newline"
    autoresume: "Treat single-word simple commands as job resume candidates (-W)"
    badpattern: "Print an error on malformed filename generation patterns (+2)"
    banghist: "Perform textual !-style csh history expansion (+K)"
    bareglobqual: "Treat trailing parenthesized group in pattern as glob qualifiers"
    bashautolist: "List ambiguous completions only on the third Tab press"
    bashrematch: "Store =~ regex match and captures in BASH_REMATCH array"
    beep: "Beep on error in ZLE (+B)"
    bgnice: "Run all background jobs at lower scheduling priority (-6)"
    braceccl: "Expand single-character class expressions inside {...} braces"
    braceexpand: "Enable brace expansion (alias for NO_IGNORE_BRACES)"
    bsdecho: "Make builtin echo disable backslash escape expansion without -e"
    caseglob: "Perform case-sensitive filename generation"
    casematch: "Perform case-sensitive matching in case and [[ =~ ]]"
    casepaths: "Treat only globbed path components according to NO_CASE_GLOB"
    cbases: "Output hexadecimal as 0xFF and octal as 077 in arithmetic"
    cdablevars: "Try expanding missing cd argument as a directory variable (-T)"
    cdsilent: "Suppress printing target directory after cd to CDPATH/ablevar"
    chasedots: "Resolve .. physically when crossing a symlink in cd"
    chaselinks: "Resolve symbolic links to true filesystem paths on cd (-w)"
    checkjobs: "Report running and suspended jobs before exiting interactive shell"
    checkrunningjobs: "Check running jobs as well as suspended jobs under CHECK_JOBS"
    clobber: "Allow > redirection to truncate existing files (+C)"
    clobberempty: "Allow > redirection to overwrite existing zero-length files"
    combiningchars: "Display zero-width combining Unicode characters properly in ZLE"
    completealiases: "Prevent aliases from expanding internally before completion"
    completeinword: "Complete inside word keeping text on both sides of cursor"
    continueonerror: "Continue script execution on certain fatal errors"
    correct: "Offer spelling correction for command names (-0)"
    correctall: "Offer spelling correction for all arguments on a line (-O)"
    cprecedences: "Use C operator precedences in arithmetic evaluations"
    cshjunkiehistory: "Reference last history event when ! lacks an event specifier"
    cshjunkieloops: "Allow csh-style loop bodies terminated by end without do/done"
    cshjunkiequotes: "Error on unescaped newlines inside single or double quotes"
    cshnullcmd: "Report error when redirections are used with no command"
    cshnullglob: "Allow unmatched globs when at least one pattern on line matches"
    debugbeforecmd: "Run DEBUG trap before each command rather than after"
    dotglob: "Match leading . in globs (bash alias for GLOB_DOTS)"
    dvorak: "Use Dvorak keyboard layout distances for spelling correction"
    emacs: "Select Emacs keymap in ZLE"
    equals: "Perform =cmd filename expansion to command path"
    errexit: "Exit immediately if a command exits with non-zero status (-e)"
    errreturn: "Return from enclosing function if a command exits non-zero"
    evallineno: "Number lines inside evaluated strings relative to eval call"
    exec: "Execute read commands (+n)"
    extendedglob: "Treat #, ~, and ^ as extended filename generation patterns"
    extendedhistory: "Record start timestamp and elapsed seconds in history file"
    flowcontrol: "Enable ^S/^Q output flow control in shell editor"
    forcefloat: "Promote integer constants to floating point in arithmetic"
    functionargzero: "Set $0 temporarily to function or sourced script name"
    glob: "Perform filename generation (+F)"
    globalexport: "Keep global export attribute when typeset runs in a function"
    globalrcs: "Source system-wide /etc/z* startup files (+d)"
    globassign: "Perform filename generation on right-hand side of scalar var=pat"
    globcomplete: "Match current glob pattern during completion instead of literal"
    globdots: "Match leading . in filenames without explicit dot (-4)"
    globstarshort: "Allow ** and *** as shorthand for **/* and ***/*"
    globsubst: "Treat characters from parameter expansion as eligible for globbing"
    hashall: "Hash external commands (bash alias for HASH_CMDS)"
    hashcmds: "Hash external command locations when first executed"
    hashdirs: "Hash entire containing directory whenever a command is hashed"
    hashexecutablesonly: "Hash only regular executable files in command hash table"
    hashlistall: "Hash entire command search path before first command completion"
    histallowclobber: "Record >| instead of > in history so re-execution succeeds"
    histappend: "Append history on exit (bash alias for APPEND_HISTORY)"
    histbeep: "Beep in ZLE on attempting to access nonexistent history entry"
    histexpand: "Enable !-history expansion (bash alias for BANG_HIST)"
    histexpiredupsfirst: "Trim duplicate history entries first when HISTSIZE overflows"
    histfcntllock: "Use system fcntl() locking on history file writes"
    histfindnodups: "Skip duplicate lines during interactive history search"
    histignorealldups: "Remove older duplicate entries when adding new history line"
    histignoredups: "Skip recording command line identical to previous event (-h)"
    histignorespace: "Omit command lines beginning with space from history list (-g)"
    histlexwords: "Split words loaded from history file with full shell lexer"
    histnofunctions: "Omit function definitions from history list"
    histnostore: "Omit history/fc listing commands from history list"
    histreduceblanks: "Collapse superfluous unquoted blanks before recording history"
    histsavebycopy: "Write updated history to temporary file and rename atomically"
    histsavenodups: "Omit older duplicate commands when writing history file"
    histsubstpattern: "Allow pattern modifiers :s and :& to match shell glob patterns"
    histverify: "Reload history-expanded line into ZLE buffer before execution"
    hup: "Send SIGHUP to running jobs when shell exits"
    ignorebraces: "Do not perform brace expansion (-I)"
    ignoreclosebraces: "Treat standalone } as ordinary arg unless opening { matches"
    ignoreeof: "Do not exit interactive shell on end-of-file (-7)"
    incappendhistory: "Append new history lines to HISTFILE immediately as entered"
    incappendhistorytime: "Append history lines to HISTFILE after command finishes with duration"
    interactive: "Run as an interactive shell (-i)"
    interactivecomments: "Allow #-prefixed comments in interactive shells (-k)"
    ksharrays: "Use 0-based array indexing and require ${arr[i]} braces"
    kshautoload: "Execute autoloaded file directly to define and invoke function"
    kshglob: "Enable ksh-style @(...), *(...), +(...), ?(...), !(...) globs"
    kshoptionprint: "Print all options on setopt with on/off status columns"
    kshtypeset: "Legacy ksh word-splitting mode for typeset arguments"
    kshzerosubscript: "Treat array subscript 0 as element 1 when KSH_ARRAYS is unset"
    listambiguous: "Complete unambiguous prefix before showing completion list"
    listbeep: "Beep on ambiguous completion"
    listpacked: "Pack completion list columns with variable widths"
    listrowsfirst: "Lay out completion list horizontally row-by-row"
    listtypes: "Show file-type indicator suffix when listing file completions (-X)"
    localloops: "Warn or scope break/continue from crossing function boundaries"
    localoptions: "Restore all shell options upon returning from a shell function"
    localpatterns: "Restore disable -p pattern state upon returning from function"
    localtraps: "Restore signal traps upon returning from a shell function"
    log: "Record function definitions in history (ksh alias for NO_HIST_NO_FUNCTIONS)"
    login: "Run as a login shell (-l)"
    longlistjobs: "Print PIDs in job status notifications by default (-R)"
    magicequalsubst: "Perform ~ and = file expansion after any unquoted = in args"
    mailwarn: "Warn on accessed mail file (bash alias for MAIL_WARNING)"
    mailwarning: "Print warning if a mail file was accessed since last check (-U)"
    markdirs: "Append trailing / to directory names generated by globbing (-8)"
    menucomplete: "Insert first match immediately on ambiguous completion (-Y)"
    monitor: "Allow job control (-m)"
    multibyte: "Respect multibyte characters in strings and ZLE according to locale"
    multifuncdef: "Allow defining multiple functions at once with f1 f2 () {...}"
    multios: "Perform implicit tee or cat on multiple redirections"
    nomatch: "Print an error when a filename generation pattern has no match (+3)"
    notify: "Report status of background jobs immediately (-5)"
    nullglob: "Delete unmatched glob patterns from argument list (-G)"
    numericglobsort: "Sort numeric filenames numerically rather than lexicographically"
    octalzeroes: "Interpret leading-0 integer constants as octal per IEEE POSIX"
    onecmd: "Exit after one command (bash alias for SINGLE_COMMAND)"
    overstrike: "Start ZLE in overwrite mode rather than insert mode"
    pathdirs: "Perform PATH search even on command names containing / (-Q)"
    pathscript: "Search PATH for script filename argument when it contains no /"
    physical: "Resolve symlinks physically on cd (ksh/bash alias for CHASE_LINKS)"
    pipefail: "Return rightmost non-zero status in pipelines"
    posixaliases: "Prevent aliases from expanding to reserved words"
    posixargzero: "Keep initial invocation $0 inside functions and sourced scripts"
    posixbuiltins: "Follow POSIX special-builtin and command-search rules"
    posixcd: "Follow POSIX cd and CDPATH directory resolution rules"
    posixidentifiers: "Restrict identifiers and module names to Portable Character Set"
    posixjobs: "Disable job control in subshells and make wait/bg POSIX-strict"
    posixstrings: "Disable $'...' NUL truncation and follow POSIX string quoting"
    posixtraps: "Use POSIX EXIT trap semantics inside shell functions"
    printeightbit: "Print raw 8-bit characters in completion lists instead of escapes"
    printexitvalue: "Print diagnostic message when command exits non-zero (-1)"
    privileged: "Disable user startup files and privileged env imports (-p)"
    promptbang: "Perform !-history replacements inside prompt strings"
    promptcr: "Print carriage return before printing prompt in ZLE (+V)"
    promptpercent: "Expand %-sequences inside prompt strings"
    promptsp: "Preserve partial output lines lacking trailing newline before prompt"
    promptsubst: "Perform parameter, command, and arithmetic expansion in prompts"
    promptvars: "Expand variables in prompts (bash alias for PROMPT_SUBST)"
    pushdignoredups: "Do not push multiple copies of same directory onto stack"
    pushdminus: "Exchange meanings of + and - counts in pushd and popd"
    pushdsilent: "Do not print directory stack after pushd or popd (-E)"
    pushdtohome: "Have pushd with no arguments act like pushd $HOME (-D)"
    rcexpandparam: "Expand array substitutions like foo${arr}bar rc-style (-P)"
    rcquotes: "Allow '' inside single-quoted strings to represent literal '"
    rcs: "Source ~/.zshenv, ~/.zprofile, ~/.zshrc, and ~/.zlogin (+f)"
    recexact: "Accept exact prefix match immediately during completion (-S)"
    rematchpcre: "Use zsh/pcre Perl-compatible regex engine for [[ =~ ]]"
    restricted: "Run in restricted shell mode (-r)"
    rmstarsilent: "Do not prompt for confirmation before executing rm * (-H)"
    rmstarwait: "Wait 10 seconds ignoring input before confirming rm *"
    sharehistory: "Import new commands from HISTFILE and append typed commands live"
    shfileexpansion: "Perform filename expansion before parameter expansion sh-style"
    shglob: "Disable (, |, <, > bare grouping in filename generation"
    shinstdin: "Read commands from standard input (-s)"
    shnullcmd: "Use : instead of $NULLCMD for bare redirections"
    shoptionletters: "Interpret single-letter options ksh/sh-style instead of zsh-style"
    shortloops: "Allow short loop forms like for i in *; cmd"
    shortrepeat: "Allow short repeat syntax without do/done"
    shwordsplit: "Perform field splitting on unquoted parameter expansions (-y)"
    singlecommand: "Exit after executing one command (-t)"
    singlelinezle: "Use single-line command editing instead of multi-line (-M)"
    sourcetrace: "Print trace notice for every file zsh sources during execution"
    stdin: "Read commands from standard input (ksh alias for SHIN_STDIN)"
    sunkeyboardhack: "Ignore trailing accidental ` character on command lines (-L)"
    trackall: "Hash external commands (ksh alias for HASH_CMDS)"
    transientrprompt: "Remove right prompt from prior lines after accepting command"
    trapsasync: "Run caught signal traps immediately while waiting for children"
    typesetsilent: "Do not print existing variable value on bare typeset var"
    typesettounset: "Leave newly declared parameters unset until assigned a value"
    unset: "Allow expanding unset parameters as empty strings (+u)"
    verbose: "Print shell input lines as they are read (-v)"
    vi: "Select vi keymap in ZLE"
    warncreateglobal: "Warn when a function creates a global scalar/array by assignment"
    warnnestedvar: "Warn when a function modifies an enclosing scope's variable"
    xtrace: "Print commands and arguments as they are executed (-x)"
    zle: "Use the Zsh Line Editor (-Z)"
    auto_cd: "cd into a directory when executed as a command name (-J)"
    auto_pushd: "Make cd push old directory onto directory stack (-N)"
    extended_glob: "Enable #, ~, and ^ extended globbing operators"
    glob_dots: "Match leading . in filenames without explicit dot (-4)"
    hist_ignore_all_dups: "Remove older duplicate entries when adding history line"
    hist_ignore_dups: "Skip recording command line identical to previous event (-h)"
    hist_ignore_space: "Omit space-prefixed command lines from history (-g)"
    inc_append_history: "Append new history lines to HISTFILE immediately"
    interactive_comments: "Allow #-prefixed comments in interactive shells (-k)"
    no_beep: "Disable beeping on error in ZLE (-B)"
    no_clobber: "Prevent > redirection from overwriting existing files (-C)"
    no_exec: "Read commands and check syntax without executing (-n)"
    no_glob: "Disable filename generation (-F)"
    no_nomatch: "Leave unmatched glob patterns unchanged (-3)"
    no_rcs: "Skip personal .zshenv/.zprofile/.zshrc/.zlogin startup files (-f)"
    no_unset: "Error when expanding unset parameters (-u)"
    nobeep: "Disable beeping on error in ZLE (-B)"
    noclobber: "Prevent > redirection from overwriting existing files (-C)"
    noexec: "Read commands and check syntax without executing (-n)"
    noglob: "Disable filename generation (-F)"
    noglobalrcs: "Skip system-wide /etc/z* startup files (-d)"
    nolog: "Omit function definitions from history (HIST_NO_FUNCTIONS)"
    nonomatch: "Leave unmatched glob patterns unchanged (-3)"
    norcs: "Skip all startup files except /etc/zshenv when also -d (-f)"
    nounset: "Error when expanding unset parameters (-u)"
    null_glob: "Delete unmatched glob patterns from argument list (-G)"
    pipe_fail: "Return rightmost non-zero status in pipelines"
    prompt_subst: "Perform parameter and command expansion inside prompts"
    sh_word_split: "Perform field splitting on unquoted parameter expansions (-y)"
    share_history: "Share history live across concurrent zsh sessions"
}

# Named --[no-]<option> flags
type zsh_long_options = (
    --help                                  # Show usage message and option list, then exit
    --version                               # Show zsh version number, then exit
    --emulate: string@$zsh_emulations       # Initialize shell in specified emulation mode
    --[no-]aliases                         # Expand command aliases
    --[no-]aliasfuncdef                    # Allow defining functions named after existing aliases
    --[no-]allexport                       # Automatically export subsequently defined parameters (-a)
    --[no-]alwayslastprompt                # Return cursor to last prompt after listing completions
    --[no-]alwaystoend                     # Move cursor to end of word after inserting a full completion
    --[no-]appendcreate                    # Allow >> to create missing files even under NO_CLOBBER
    --[no-]appendhistory                   # Append session history to HISTFILE rather than replacing it
    --[no-]autocd                          # cd into a directory when executed as a command name (-J)
    --[no-]autocontinue                    # Send SIGCONT to stopped jobs removed from job table by disown
    --[no-]autolist                        # Automatically list choices on ambiguous completion (-9)
    --[no-]automenu                        # Start menu completion on repeated completion keystrokes
    --[no-]autonamedirs                    # Register parameter holding absolute directory path as named dir
    --[no-]autoparamkeys                   # Remove auto-inserted trailing space before delimiter after param
    --[no-]autoparamslash                  # Append trailing / when completing a parameter holding a directory
    --[no-]autopushd                       # Make cd push the old directory onto the directory stack (-N)
    --[no-]autoremoveslash                 # Remove auto-completed trailing / before delimiter or newline
    --[no-]autoresume                      # Treat single-word simple commands as job resume candidates (-W)
    --[no-]badpattern                      # Print an error on malformed filename generation patterns (+2)
    --[no-]banghist                        # Perform textual !-style csh history expansion (+K)
    --[no-]bareglobqual                    # Treat trailing parenthesized group in pattern as glob qualifiers
    --[no-]bashautolist                    # List ambiguous completions only on the third Tab press
    --[no-]bashrematch                     # Store =~ regex match and captures in BASH_REMATCH array
    --[no-]beep                            # Beep on error in ZLE (+B)
    --[no-]bgnice                          # Run all background jobs at lower scheduling priority (-6)
    --[no-]braceccl                        # Expand single-character class expressions inside {...} braces
    --[no-]braceexpand                     # Enable brace expansion (alias for NO_IGNORE_BRACES)
    --[no-]bsdecho                         # Make builtin echo disable backslash escape expansion without -e
    --[no-]caseglob                        # Perform case-sensitive filename generation
    --[no-]casematch                       # Perform case-sensitive matching in case and [[ =~ ]]
    --[no-]casepaths                       # Treat only globbed path components according to NO_CASE_GLOB
    --[no-]cbases                          # Output hexadecimal as 0xFF and octal as 077 in arithmetic
    --[no-]cdablevars                      # Try expanding missing cd argument as a directory variable (-T)
    --[no-]cdsilent                        # Suppress printing target directory after cd to CDPATH/ablevar
    --[no-]chasedots                       # Resolve .. physically when crossing a symlink in cd
    --[no-]chaselinks                      # Resolve symbolic links to true filesystem paths on cd (-w)
    --[no-]checkjobs                       # Report running and suspended jobs before exiting interactive shell
    --[no-]checkrunningjobs                # Check running jobs as well as suspended jobs under CHECK_JOBS
    --[no-]clobber                         # Allow > redirection to truncate existing files (+C)
    --[no-]clobberempty                    # Allow > redirection to overwrite existing zero-length files
    --[no-]combiningchars                  # Display zero-width combining Unicode characters properly in ZLE
    --[no-]completealiases                 # Prevent aliases from expanding internally before completion
    --[no-]completeinword                  # Complete inside word keeping text on both sides of cursor
    --[no-]continueonerror                 # Continue script execution on certain fatal errors
    --[no-]correct                         # Offer spelling correction for command names (-0)
    --[no-]correctall                      # Offer spelling correction for all arguments on a line (-O)
    --[no-]cprecedences                    # Use C operator precedences in arithmetic evaluations
    --[no-]cshjunkiehistory                # Reference last history event when ! lacks an event specifier
    --[no-]cshjunkieloops                  # Allow csh-style loop bodies terminated by end without do/done
    --[no-]cshjunkiequotes                 # Error on unescaped newlines inside single or double quotes
    --[no-]cshnullcmd                      # Report error when redirections are used with no command
    --[no-]cshnullglob                     # Allow unmatched globs when at least one pattern on line matches
    --[no-]debugbeforecmd                  # Run DEBUG trap before each command rather than after
    --[no-]dotglob                         # Match leading . in globs (bash alias for GLOB_DOTS)
    --[no-]dvorak                          # Use Dvorak keyboard layout distances for spelling correction
    --[no-]emacs                           # Select Emacs keymap in ZLE
    --[no-]equals                          # Perform =cmd filename expansion to command path
    --[no-]errexit                         # Exit immediately if a command exits with non-zero status (-e)
    --[no-]errreturn                       # Return from enclosing function if a command exits non-zero
    --[no-]evallineno                      # Number lines inside evaluated strings relative to eval call
    --[no-]exec                            # Execute read commands (+n)
    --[no-]extendedglob                    # Treat #, ~, and ^ as extended filename generation patterns
    --[no-]extendedhistory                 # Record start timestamp and elapsed seconds in history file
    --[no-]flowcontrol                     # Enable ^S/^Q output flow control in shell editor
    --[no-]forcefloat                      # Promote integer constants to floating point in arithmetic
    --[no-]functionargzero                 # Set $0 temporarily to function or sourced script name
    --[no-]glob                            # Perform filename generation (+F)
    --[no-]globalexport                    # Keep global export attribute when typeset runs in a function
    --[no-]globalrcs                       # Source system-wide /etc/z* startup files (+d)
    --[no-]globassign                      # Perform filename generation on right-hand side of scalar var=pat
    --[no-]globcomplete                    # Match current glob pattern during completion instead of literal
    --[no-]globdots                        # Match leading . in filenames without explicit dot (-4)
    --[no-]globstarshort                   # Allow ** and *** as shorthand for **/* and ***/*
    --[no-]globsubst                       # Treat characters from parameter expansion as eligible for globbing
    --[no-]hashall                         # Hash external commands (bash alias for HASH_CMDS)
    --[no-]hashcmds                        # Hash external command locations when first executed
    --[no-]hashdirs                        # Hash entire containing directory whenever a command is hashed
    --[no-]hashexecutablesonly             # Hash only regular executable files in command hash table
    --[no-]hashlistall                     # Hash entire command search path before first command completion
    --[no-]histallowclobber                # Record >| instead of > in history so re-execution succeeds
    --[no-]histappend                      # Append history on exit (bash alias for APPEND_HISTORY)
    --[no-]histbeep                        # Beep in ZLE on attempting to access nonexistent history entry
    --[no-]histexpand                      # Enable !-history expansion (bash alias for BANG_HIST)
    --[no-]histexpiredupsfirst             # Trim duplicate history entries first when HISTSIZE overflows
    --[no-]histfcntllock                   # Use system fcntl() locking on history file writes
    --[no-]histfindnodups                  # Skip duplicate lines during interactive history search
    --[no-]histignorealldups               # Remove older duplicate entries when adding new history line
    --[no-]histignoredups                  # Skip recording command line identical to previous event (-h)
    --[no-]histignorespace                 # Omit command lines beginning with space from history list (-g)
    --[no-]histlexwords                    # Split words loaded from history file with full shell lexer
    --[no-]histnofunctions                 # Omit function definitions from history list
    --[no-]histnostore                     # Omit history/fc listing commands from history list
    --[no-]histreduceblanks                # Collapse superfluous unquoted blanks before recording history
    --[no-]histsavebycopy                  # Write updated history to temporary file and rename atomically
    --[no-]histsavenodups                  # Omit older duplicate commands when writing history file
    --[no-]histsubstpattern                # Allow pattern modifiers :s and :& to match shell glob patterns
    --[no-]histverify                      # Reload history-expanded line into ZLE buffer before execution
    --[no-]hup                             # Send SIGHUP to running jobs when shell exits
    --[no-]ignorebraces                    # Do not perform brace expansion (-I)
    --[no-]ignoreclosebraces               # Treat standalone } as ordinary arg unless opening { matches
    --[no-]ignoreeof                       # Do not exit interactive shell on end-of-file (-7)
    --[no-]incappendhistory                # Append new history lines to HISTFILE immediately as entered
    --[no-]incappendhistorytime            # Append history lines to HISTFILE after command finishes with duration
    --[no-]interactive                     # Run as an interactive shell (-i)
    --[no-]interactivecomments             # Allow #-prefixed comments in interactive shells (-k)
    --[no-]ksharrays                       # Use 0-based array indexing and require ${arr[i]} braces
    --[no-]kshautoload                     # Execute autoloaded file directly to define and invoke function
    --[no-]kshglob                         # Enable ksh-style @(...), *(...), +(...), ?(...), !(...) globs
    --[no-]kshoptionprint                  # Print all options on setopt with on/off status columns
    --[no-]kshtypeset                      # Legacy ksh word-splitting mode for typeset arguments
    --[no-]kshzerosubscript                # Treat array subscript 0 as element 1 when KSH_ARRAYS is unset
    --[no-]listambiguous                   # Complete unambiguous prefix before showing completion list
    --[no-]listbeep                        # Beep on ambiguous completion
    --[no-]listpacked                      # Pack completion list columns with variable widths
    --[no-]listrowsfirst                   # Lay out completion list horizontally row-by-row
    --[no-]listtypes                       # Show file-type indicator suffix when listing file completions (-X)
    --[no-]localloops                      # Warn or scope break/continue from crossing function boundaries
    --[no-]localoptions                    # Restore all shell options upon returning from a shell function
    --[no-]localpatterns                   # Restore disable -p pattern state upon returning from function
    --[no-]localtraps                      # Restore signal traps upon returning from a shell function
    --[no-]log                             # Record function definitions in history (ksh alias for NO_HIST_NO_FUNCTIONS)
    --[no-]login                           # Run as a login shell (-l)
    --[no-]longlistjobs                    # Print PIDs in job status notifications by default (-R)
    --[no-]magicequalsubst                 # Perform ~ and = file expansion after any unquoted = in args
    --[no-]mailwarn                        # Warn on accessed mail file (bash alias for MAIL_WARNING)
    --[no-]mailwarning                     # Print warning if a mail file was accessed since last check (-U)
    --[no-]markdirs                        # Append trailing / to directory names generated by globbing (-8)
    --[no-]menucomplete                    # Insert first match immediately on ambiguous completion (-Y)
    --[no-]monitor                         # Allow job control (-m)
    --[no-]multibyte                       # Respect multibyte characters in strings and ZLE according to locale
    --[no-]multifuncdef                    # Allow defining multiple functions at once with f1 f2 () {...}
    --[no-]multios                         # Perform implicit tee or cat on multiple redirections
    --[no-]nomatch                         # Print an error when a filename generation pattern has no match (+3)
    --[no-]notify                          # Report status of background jobs immediately (-5)
    --[no-]nullglob                        # Delete unmatched glob patterns from argument list (-G)
    --[no-]numericglobsort                 # Sort numeric filenames numerically rather than lexicographically
    --[no-]octalzeroes                     # Interpret leading-0 integer constants as octal per IEEE POSIX
    --[no-]onecmd                          # Exit after one command (bash alias for SINGLE_COMMAND)
    --[no-]overstrike                      # Start ZLE in overwrite mode rather than insert mode
    --[no-]pathdirs                        # Perform PATH search even on command names containing / (-Q)
    --[no-]pathscript                      # Search PATH for script filename argument when it contains no /
    --[no-]physical                        # Resolve symlinks physically on cd (ksh/bash alias for CHASE_LINKS)
    --[no-]pipefail                        # Return rightmost non-zero status in pipelines
    --[no-]posixaliases                    # Prevent aliases from expanding to reserved words
    --[no-]posixargzero                    # Keep initial invocation $0 inside functions and sourced scripts
    --[no-]posixbuiltins                   # Follow POSIX special-builtin and command-search rules
    --[no-]posixcd                         # Follow POSIX cd and CDPATH directory resolution rules
    --[no-]posixidentifiers                # Restrict identifiers and module names to Portable Character Set
    --[no-]posixjobs                       # Disable job control in subshells and make wait/bg POSIX-strict
    --[no-]posixstrings                    # Disable $'...' NUL truncation and follow POSIX string quoting
    --[no-]posixtraps                      # Use POSIX EXIT trap semantics inside shell functions
    --[no-]printeightbit                   # Print raw 8-bit characters in completion lists instead of escapes
    --[no-]printexitvalue                  # Print diagnostic message when command exits non-zero (-1)
    --[no-]privileged                      # Disable user startup files and privileged env imports (-p)
    --[no-]promptbang                      # Perform !-history replacements inside prompt strings
    --[no-]promptcr                        # Print carriage return before printing prompt in ZLE (+V)
    --[no-]promptpercent                   # Expand %-sequences inside prompt strings
    --[no-]promptsp                        # Preserve partial output lines lacking trailing newline before prompt
    --[no-]promptsubst                     # Perform parameter, command, and arithmetic expansion in prompts
    --[no-]promptvars                      # Expand variables in prompts (bash alias for PROMPT_SUBST)
    --[no-]pushdignoredups                 # Do not push multiple copies of same directory onto stack
    --[no-]pushdminus                      # Exchange meanings of + and - counts in pushd and popd
    --[no-]pushdsilent                     # Do not print directory stack after pushd or popd (-E)
    --[no-]pushdtohome                     # Have pushd with no arguments act like pushd $HOME (-D)
    --[no-]rcexpandparam                   # Expand array substitutions like foo${arr}bar rc-style (-P)
    --[no-]rcquotes                        # Allow '' inside single-quoted strings to represent literal '
    --[no-]rcs                             # Source ~/.zshenv, ~/.zprofile, ~/.zshrc, and ~/.zlogin (+f)
    --[no-]recexact                        # Accept exact prefix match immediately during completion (-S)
    --[no-]rematchpcre                     # Use zsh/pcre Perl-compatible regex engine for [[ =~ ]]
    --[no-]restricted                      # Run in restricted shell mode (-r)
    --[no-]rmstarsilent                    # Do not prompt for confirmation before executing rm * (-H)
    --[no-]rmstarwait                      # Wait 10 seconds ignoring input before confirming rm *
    --[no-]sharehistory                    # Import new commands from HISTFILE and append typed commands live
    --[no-]shfileexpansion                 # Perform filename expansion before parameter expansion sh-style
    --[no-]shglob                          # Disable (, |, <, > bare grouping in filename generation
    --[no-]shinstdin                       # Read commands from standard input (-s)
    --[no-]shnullcmd                       # Use : instead of $NULLCMD for bare redirections
    --[no-]shoptionletters                 # Interpret single-letter options ksh/sh-style instead of zsh-style
    --[no-]shortloops                      # Allow short loop forms like for i in *; cmd
    --[no-]shortrepeat                     # Allow short repeat syntax without do/done
    --[no-]shwordsplit                     # Perform field splitting on unquoted parameter expansions (-y)
    --[no-]singlecommand                   # Exit after executing one command (-t)
    --[no-]singlelinezle                   # Use single-line command editing instead of multi-line (-M)
    --[no-]sourcetrace                     # Print trace notice for every file zsh sources during execution
    --[no-]stdin                           # Read commands from standard input (ksh alias for SHIN_STDIN)
    --[no-]sunkeyboardhack                 # Ignore trailing accidental ` character on command lines (-L)
    --[no-]trackall                        # Hash external commands (ksh alias for HASH_CMDS)
    --[no-]transientrprompt                # Remove right prompt from prior lines after accepting command
    --[no-]trapsasync                      # Run caught signal traps immediately while waiting for children
    --[no-]typesetsilent                   # Do not print existing variable value on bare typeset var
    --[no-]typesettounset                  # Leave newly declared parameters unset until assigned a value
    --[no-]unset                           # Allow expanding unset parameters as empty strings (+u)
    --[no-]verbose                         # Print shell input lines as they are read (-v)
    --[no-]vi                              # Select vi keymap in ZLE
    --[no-]warncreateglobal                # Warn when a function creates a global scalar/array by assignment
    --[no-]warnnestedvar                   # Warn when a function modifies an enclosing scope's variable
    --[no-]xtrace                          # Print commands and arguments as they are executed (-x)
    --[no-]zle                             # Use the Zsh Line Editor (-Z)
)

# Single-letter -/+ flags and -o/+o shared across zsh invocation modes
type zsh_common_flags = (
    ...zsh_long_options
    -0                                      # Enable CORRECT command spelling correction
    +0                                      # Disable CORRECT command spelling correction
    -1                                      # Enable PRINT_EXIT_VALUE for non-zero exit codes
    +1                                      # Disable PRINT_EXIT_VALUE
    -2                                      # Set NO_BAD_PATTERN (keep malformed globs literal)
    +2                                      # Unset NO_BAD_PATTERN (error on malformed globs)
    -3                                      # Set NO_NOMATCH (keep unmatched globs literal)
    +3                                      # Unset NO_NOMATCH (error on unmatched globs)
    -4                                      # Enable GLOB_DOTS (match leading . in globs)
    +4                                      # Disable GLOB_DOTS
    -5                                      # Enable NOTIFY (immediate background job reports)
    +5                                      # Disable NOTIFY
    -6                                      # Enable BG_NICE (lower priority for background jobs)
    +6                                      # Disable BG_NICE
    -7                                      # Enable IGNORE_EOF (do not exit on EOF)
    +7                                      # Disable IGNORE_EOF
    -8                                      # Enable MARK_DIRS (append / to globbed directories)
    +8                                      # Disable MARK_DIRS
    -9                                      # Enable AUTO_LIST (list ambiguous completions)
    +9                                      # Disable AUTO_LIST
    -B                                      # Set NO_BEEP (silence ZLE error bell)
    +B                                      # Unset NO_BEEP (enable ZLE error bell)
    -C                                      # Set NO_CLOBBER (disallow > overwriting existing files)
    +C                                      # Unset NO_CLOBBER (allow > overwriting files)
    -D                                      # Enable PUSHD_TO_HOME (pushd with no args goes to $HOME)
    +D                                      # Disable PUSHD_TO_HOME
    -E                                      # Enable PUSHD_SILENT (suppress stack print on pushd/popd)
    +E                                      # Disable PUSHD_SILENT
    -F                                      # Set NO_GLOB (disable filename generation)
    +F                                      # Unset NO_GLOB (enable filename generation)
    -G                                      # Enable NULL_GLOB (remove unmatched glob patterns)
    +G                                      # Disable NULL_GLOB
    -H                                      # Enable RM_STAR_SILENT (skip confirmation on rm *)
    +H                                      # Disable RM_STAR_SILENT
    -I                                      # Enable IGNORE_BRACES (disable brace expansion)
    +I                                      # Disable IGNORE_BRACES (enable brace expansion)
    -J                                      # Enable AUTO_CD (execute directory names as cd)
    +J                                      # Disable AUTO_CD
    -K                                      # Set NO_BANG_HIST (disable !-history expansion)
    +K                                      # Unset NO_BANG_HIST (enable !-history expansion)
    -L                                      # Enable SUN_KEYBOARD_HACK (ignore trailing accidental `)
    +L                                      # Disable SUN_KEYBOARD_HACK
    -M                                      # Enable SINGLE_LINE_ZLE (single-line command editor)
    +M                                      # Disable SINGLE_LINE_ZLE
    -N                                      # Enable AUTO_PUSHD (cd pushes old directory onto stack)
    +N                                      # Disable AUTO_PUSHD
    -O                                      # Enable CORRECT_ALL (correct all arguments on line)
    +O                                      # Disable CORRECT_ALL
    -P                                      # Enable RC_EXPAND_PARAM (rc-style array expansion)
    +P                                      # Disable RC_EXPAND_PARAM
    -Q                                      # Enable PATH_DIRS (search PATH even for commands with /)
    +Q                                      # Disable PATH_DIRS
    -R                                      # Enable LONG_LIST_JOBS (show PIDs in job listings)
    +R                                      # Disable LONG_LIST_JOBS
    -S                                      # Enable REC_EXACT (accept exact prefix in completion)
    +S                                      # Disable REC_EXACT
    -T                                      # Enable CDABLE_VARS (or TRAPS_ASYNC in sh/ksh emulation)
    +T                                      # Disable CDABLE_VARS / TRAPS_ASYNC
    -U                                      # Enable MAIL_WARNING (warn if mail file was accessed)
    +U                                      # Disable MAIL_WARNING
    -V                                      # Set NO_PROMPT_CR (omit carriage return before prompt)
    +V                                      # Unset NO_PROMPT_CR
    -W                                      # Enable AUTO_RESUME (single-word commands resume jobs)
    +W                                      # Disable AUTO_RESUME
    -X                                      # Enable LIST_TYPES (or MARK_DIRS in sh/ksh emulation)
    +X                                      # Disable LIST_TYPES / MARK_DIRS
    -Y                                      # Enable MENU_COMPLETE (insert first match immediately)
    +Y                                      # Disable MENU_COMPLETE
    -Z                                      # Enable ZLE (use Zsh Line Editor)
    +Z                                      # Disable ZLE
    -a                                      # Enable ALL_EXPORT (auto-export defined parameters)
    +a                                      # Disable ALL_EXPORT
    +b                                      # Enable/reset option break or disable NOTIFY in sh/ksh
    -d                                      # Set NO_GLOBAL_RCS (skip /etc/z* startup files)
    +d                                      # Unset NO_GLOBAL_RCS (read /etc/z* startup files)
    -e                                      # Enable ERR_EXIT (exit immediately on non-zero status)
    +e                                      # Disable ERR_EXIT
    -f                                      # Set NO_RCS (skip ~/.z* files; NO_GLOB in sh/ksh emulation)
    +f                                      # Unset NO_RCS / NO_GLOB
    -g                                      # Enable HIST_IGNORE_SPACE (omit space-led lines from history)
    +g                                      # Disable HIST_IGNORE_SPACE
    -h                                      # Enable HIST_IGNORE_DUPS (skip consecutive duplicate history)
    +h                                      # Disable HIST_IGNORE_DUPS
    -i                                      # Enable INTERACTIVE shell mode
    +i                                      # Disable forced INTERACTIVE shell mode
    -k                                      # Enable INTERACTIVE_COMMENTS (allow # comments interactively)
    +k                                      # Disable INTERACTIVE_COMMENTS
    -l                                      # Enable LOGIN shell mode
    +l                                      # Disable LOGIN shell mode
    -m                                      # Enable MONITOR (job control)
    +m                                      # Disable MONITOR (job control)
    -n                                      # Set NO_EXEC (parse commands without executing)
    +n                                      # Unset NO_EXEC (execute commands)
    -p                                      # Enable PRIVILEGED mode (skip user startup files)
    +p                                      # Disable PRIVILEGED mode and drop privileges
    -r                                      # Enable RESTRICTED shell mode
    +r                                      # Disable RESTRICTED shell mode at startup
    -t                                      # Enable SINGLE_COMMAND (exit after one command)
    +t                                      # Disable SINGLE_COMMAND
    -u                                      # Set NO_UNSET (error on unset parameter expansion)
    +u                                      # Unset NO_UNSET (expand unset params to empty)
    -v                                      # Enable VERBOSE (print input lines as read)
    +v                                      # Disable VERBOSE
    -w                                      # Enable CHASE_LINKS (resolve symlinks in cd)
    +w                                      # Disable CHASE_LINKS
    -x                                      # Enable XTRACE (print commands before execution)
    +x                                      # Disable XTRACE
    -y                                      # Enable SH_WORD_SPLIT (split unquoted parameter expansions)
    +y                                      # Disable SH_WORD_SPLIT
    +s                                      # Disable SHIN_STDIN (do not force stdin)
    -o*: string@$zsh_options                # Enable a named zsh option
    +o*: string@$zsh_options                # Disable a named zsh option
)

# Run zsh interactively or on a script file.
@options-first
@example "Execute a specific script" "zsh <path_to_script_zsh>"
@example "Check a specific script for syntax errors without executing it" "zsh -n <path_to_script_zsh>"
@example "Execute a specific script, printing each command in the script before executing it" "zsh -x <path_to_script_zsh>"
@example "Start an interactive shell session in verbose mode, printing each command before executing it" "zsh -v"
@example "Start Zsh without loading user level configuration (e.g. `~/.zshrc`)" "zsh -f"
export extern zsh [
    ...zsh_common_flags
    -b: (--, script: path, ...args: string) # End option processing: the next word is the script file
    script?: path                           # Shell script file to execute
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run a command string with zsh (-c).
@options-first
export extern zsh [
    ...zsh_common_flags
    (-c)                                    # Read and execute commands from command_string operand
    -s                                      # Also set SHIN_STDIN
]

# Operands when `zsh -c` executes a command string.
@options-first
@example "Execute specific commands" 'zsh -c "<echo_zsh_is_executed>"'
export extern "zsh -c" [
    command_string: string@(script sh)      # Shell command string to execute
    command_name?: string                   # Value assigned to $0
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Run zsh reading commands from standard input (-s).
@options-first
export extern zsh [
    ...zsh_common_flags
    (-s)                                    # Read commands from standard input
    ...args: string                         # Positional parameters ($1, $2, ...)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
