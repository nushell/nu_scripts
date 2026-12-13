# Completions for xonsh, in the completion language.

# Interactive shell backends and their aliases.
const xonsh_shell_types = {
    best: "Choose best available backend (prompt_toolkit if installed, else readline)"
    b: "Short alias for best"
    dumb: "Minimal line-oriented dumb terminal shell"
    d: "Short alias for dumb"
    prompt_toolkit: "Full-featured prompt_toolkit interactive shell"
    "prompt-toolkit": "Hyphenated alias for prompt_toolkit"
    ptk: "Short alias for prompt_toolkit"
    ptk1: "Legacy alias for prompt_toolkit v1"
    ptk2: "Legacy alias for prompt_toolkit v2+"
    random: "Randomly choose between readline and prompt_toolkit"
    rand: "Short alias for random"
    readline: "GNU readline-based interactive shell"
    rl: "Short alias for readline"
}

# Common xonsh environment variables for `-D`.
const xonsh_env_vars = {
    AUTO_CD: "Change directory when entering a bare directory path"
    AUTO_PUSHD: "Automatically push directories onto dirstack on cd"
    AUTO_SUGGEST: "Enable fish-style history auto-suggestions"
    AUTO_SUGGEST_IN_COMPLETIONS: "Include auto-suggestion inside completion menu"
    BOTTOM_TOOLBAR: "Template or callable for bottom prompt_toolkit toolbar"
    CASE_SENSITIVE_COMPLETIONS: "Perform case-sensitive tab completion"
    COLOR_INPUT: "Syntax-highlight interactive input line"
    COLOR_RESULTS: "Syntax-highlight printed Python return values"
    COMPLETIONS_CONFIRM: "Immediately apply single completion match"
    COMPLETIONS_DISPLAY: "Completion menu display style (multi, single, readline, none)"
    FOREIGN_ALIASES_SUPPRESS_SKIP_MESSAGE: "Silence skipped foreign shell alias warnings"
    HISTCONTROL: "History deduplication and filtering flags (ignoredups, ignorespace, erasedups)"
    INDENT: "Indentation string for multiline blocks"
    MULTILINE_PROMPT: "Continuation prompt string or callable"
    PRETTY_PRINT_RESULTS: "Pretty-print interactive Python evaluation results"
    PROMPT: "Primary interactive prompt format string or callable"
    RAISE_SUBPROC_ERROR: "Raise CalledProcessError on non-zero subprocess exit"
    RIGHT_PROMPT: "Right-aligned prompt format string or callable"
    SHELL_TYPE: "Interactive shell backend (best, prompt_toolkit, readline, dumb)"
    THREAD_SUBPROCS: "Run capturable subprocesses in background threads by default"
    UPDATE_OS_ENVIRON: "Mirror Xonsh $env updates into Python os.environ"
    VI_MODE: "Enable Vi keybindings in prompt_toolkit shell"
    XONSHRC: "Colon-separated list of xonshrc files to load"
    XONSHRC_DIR: "Colon-separated list of xonshrc.d directories to load"
    XONSH_AUTOPAIR: "Automatically close brackets and quotes while typing"
    XONSH_CACHE_DIR: "Directory for cached bytecode and completions"
    XONSH_CACHE_EVERYTHING: "Cache compiled bytecode even for interactive commands"
    XONSH_CACHE_SCRIPTS: "Cache compiled bytecode when running xonsh scripts"
    XONSH_CAPTURE_ALWAYS: "Capture stdout/stderr of uncaptured subprocess commands"
    XONSH_COLOR_STYLE: "Pygments color scheme for syntax highlighting"
    XONSH_CONFIG_DIR: "Xonsh user configuration directory"
    XONSH_COPY_ON_DELETE: "Copy killed line text to clipboard on Ctrl-U/Ctrl-K"
    XONSH_DATA_DIR: "Xonsh data and history storage directory"
    XONSH_DEBUG: "Enable Xonsh debug level (0, 1, or 2)"
    XONSH_HISTORY_BACKEND: "History storage backend (json, sqlite, dummy)"
    XONSH_HISTORY_FILE: "Path to Xonsh history file"
    XONSH_HISTORY_SIZE: "Maximum history size (e.g. 8128,cmds)"
    XONSH_INTERACTIVE: "Whether session is running interactively"
    XONSH_LOGIN: "Whether session was started as a login shell"
    XONSH_NO_FG_TAKEOVER: "Disable POSIX controlling-TTY foreground pgrp handshake"
    XONSH_SHOW_TRACEBACK: "Print full Python tracebacks on errors"
    XONSH_SUBPROC_CMD_RAISE_ERROR: "Raise error on failing subprocess command"
    XONSH_SUPPRESS_WELCOME: "Suppress first-run welcome screen"
    XONSH_TRACE_SUBPROC: "Trace executed subprocess commands (1, 2, or 3)"
    XONTRIBS_AUTOLOAD_DISABLED: "Disable automatic entrypoint xontrib loading"
}

type xonsh-define = [name: string@$xonsh_env_vars | string@env | string ("=" (value: text)?)?]

# Python-powered, cross-platform Unix-gazing shell language and command prompt
@options-first
@example "Execute a single command and then exit" 'xonsh -c "<command>"'
@example "Run commands from a script file and then exit" "xonsh <path_to_script_file_xonsh>"
@example "Define environment variables for the shell process" "xonsh -D<name1>=<value1> -D<name2>=<value2>"
@example "Load the specified `.xonsh` or `.json` configuration files" "xonsh --rc <path_to_file1_xonsh> <path_to_file2_json>"
@example "Skip loading the `.xonshrc` configuration file" "xonsh --no-rc"
export extern xonsh [
    --help(-h)                                              # Show help and exit
    --version(-V)                                           # Show version information and exit
    -c: string                                              # Run a single command string and exit
    --no-execute(-n)                                        # Parse and compile code for syntax errors without executing
    --interactive(-i)                                       # Force running in interactive mode
    --login(-l)                                             # Run as a login shell
    --rc: ...path                                           # Xonshrc files or directories to load
    --no-rc                                                 # Do not load any xonsh RC files or autoload xontribs
    --no-env                                                # Do not inherit parent environment variables
    --no-script-cache                                       # Do not cache scripts as they are run
    --cache-everything                                      # Use bytecode cache even for interactive commands
    -D<define>*: xonsh-define                               # Define environment variable (-DVAR=VAL or -DVAR)
    -D*: xonsh-define                                       # Define environment variable (-D VAR=VAL or -D VAR)
    (
        --shell-type: string@$xonsh_shell_types             # Interactive shell backend overriding $SHELL_TYPE
        | -st: string@$xonsh_shell_types                    # Interactive shell backend overriding $SHELL_TYPE
    )?
    --timings                                               # Print startup timing probes before prompt is shown
    --save-origin-env                                       # Save origin environment variables before running xonsh
    --load-origin-env                                       # Load previously saved origin environment variables
    file?: path                                             # Xonsh script file to execute
    ...args: string                                         # Additional arguments passed to script-file
]

# Format xonsh source files in place
export extern "xonsh format" [
    --help(-h)                                              # Show help and exit
    --check                                                 # Do not write files back; exit 1 if any file would change
    --diff                                                  # Print unified diff instead of modifying files in place
    --quiet(-q)                                             # Suppress per-file status messages on stderr
    ...files: path                                          # Xonsh source files to format (use '-' for stdin)
]

# Check xonsh source files for syntax errors without running them
export extern "xonsh check" [
    --help(-h)                                              # Show help and exit
    --quiet(-q)                                             # Only report files with errors; suppress 'OK' lines
    ...files: path                                          # Xonsh source files to syntax-check (use '-' for stdin)
]

# Lint xonsh source files for likely mistakes
export extern "xonsh lint" [
    --help(-h)                                              # Show help and exit
    --quiet(-q)                                             # Only report files with findings; suppress 'clean' lines
    --ignore: list<string>                                  # Comma-separated lint rule codes to silence (e.g. XSH001,XSH101)
    ...files: path                                          # Xonsh source files to lint (use '-' for stdin)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
