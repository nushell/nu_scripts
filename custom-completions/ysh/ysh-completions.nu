# Completions for YSH, the Oils shell, in the completion language.

# AST output formats accepted by `--ast-format`.
const ysh_ast_formats = {
    text: "Full multi-line ASDL text tree"
    "abbrev-text": "Abbreviated ASDL text tree (default)"
    none: "Parse without printing AST"
    __perf: "Internal performance benchmark AST sink"
    __dumpdoc: "Internal HTML doc AST dump"
}

# Interactive completion display modes accepted by `--completion-display`.
const ysh_completion_displays = {
    minimal: "Compact multi-column completion display (default)"
    nice: "Rich multi-line completion display with descriptions"
}

# Built-in frontend tools accepted by `--tool`.
const ysh_tools = {
    tokens: "Lex input and print token stream"
    "syntax-tree": "Parse input in lossless mode and print CST/AST"
    "cat-em": "Print embedded standard library or help resource files"
    fmt: "Format YSH source code"
    lint: "Run static lint pass over parsed AST"
    "ysh-ify": "Translate OSH/POSIX shell syntax toward YSH"
    deps: "Analyze command and file dependencies of a script"
    test: "Internal parser/tool test runner"
    "find-lhs-array": "Find array left-hand-side assignments"
    "lossless-cat": "Verify lossless round-trip lexing and printing"
}

# `set -o` / `ysh -o` / `ysh +o` options.
const ysh_set_options = {
    allexport: "Export all assigned variables automatically (-a)"
    emacs: "Use Emacs-style readline keybindings"
    errexit: "Exit immediately if a command exits non-zero (-e, default on in YSH)"
    errtrace: "Inherit ERR trap in functions and subshells (-E)"
    hashall: "Cache resolved command locations in PATH (-h)"
    noclobber: "Prevent > redirection from overwriting existing files (-C)"
    noexec: "Parse commands for syntax errors without executing (-n)"
    noglob: "Disable filename wildcard globbing (-f)"
    nounset: "Treat unset variables as an error during expansion (-u, default on in YSH)"
    pipefail: "Return exit status of rightmost failing pipeline command (default on in YSH)"
    posix: "Enable strict POSIX special-builtin behavior"
    verbose: "Print raw input lines as they are read (-v)"
    vi: "Use Vi-style readline keybindings"
    xtrace: "Print expanded commands before execution (-x)"
}

# `shopt` / `ysh -O` / `ysh +O` options and option groups.
const ysh_shopt_options = {
    # Option groups and their aliases
    "strict:all": "Enable all strict_* error-catching options"
    "ysh:upgrade": "Enable gradual OSH-to-YSH upgrade parse and runtime options"
    "ysh:all": "Enable the full YSH language and runtime option set (default on in ysh)"
    "oil:upgrade": "Deprecated alias for ysh:upgrade"
    "oil:all": "Deprecated alias for ysh:all"
    # `set` options (also accepted by SetAnyOption / -O / +O)
    allexport: "Export all assigned variables automatically (-a)"
    emacs: "Use Emacs-style readline keybindings"
    errexit: "Exit immediately if a command exits non-zero (-e)"
    errtrace: "Inherit ERR trap in functions and subshells (-E)"
    hashall: "Cache resolved command locations in PATH (-h)"
    noclobber: "Prevent > redirection from overwriting existing files (-C)"
    noexec: "Parse commands for syntax errors without executing (-n)"
    noglob: "Disable filename wildcard globbing (-f)"
    nounset: "Treat unset variables as an error during expansion (-u)"
    pipefail: "Return exit status of rightmost failing pipeline command"
    posix: "Enable strict POSIX special-builtin behavior"
    verbose: "Print raw input lines as they are read (-v)"
    vi: "Use Vi-style readline keybindings"
    xtrace: "Print expanded commands before execution (-x)"
    # YSH parse options (`_UPGRADE_PARSE_OPTS` + `_YSH_PARSE_OPTS`)
    parse_at: "Parse @array and @[expr] splice syntax"
    parse_at_all: "Treat @ as an operator everywhere (@[], @{}, @@, @_)"
    parse_brace: "Parse brace block arguments on commands (cd /tmp { ... })"
    parse_bracket: "Parse [expr] boolean expression arguments"
    parse_equals: "Parse bare top-level x = expr assignments in Hay blocks"
    parse_func: "Parse YSH func f(x) { ... } declarations"
    parse_paren: "Parse parenthesized conditions in if (x > 0) / while (cond)"
    parse_proc: "Parse YSH proc p { ... } declarations"
    parse_triple_quote: "Parse triple-quoted ''' and \"\"\" multi-line strings"
    parse_ysh_expr_sub: "Parse $[expr] as YSH expression substitution"
    parse_ysh_string: "Parse r'', u'', and b'' YSH string literals"
    no_parse_backslash: "Disallow unquoted backslash escapes in YSH words"
    no_parse_backticks: "Disallow legacy `cmd` backtick command substitution"
    no_parse_bare_word: "Disallow unquoted bare words in YSH case/for headers"
    no_parse_dbracket: "Disallow legacy [[ ... ]] conditional syntax"
    no_parse_dollar: "Disallow legacy $var where YSH expression is required"
    no_parse_dparen: "Disallow legacy (( ... )) shell arithmetic statements"
    no_parse_ignored: "Reject ignored legacy syntax constructs"
    no_parse_osh: "Disallow legacy OSH-only $'' quoting and redirects"
    no_parse_sh_arith: "Disallow $(( ... )) legacy shell arithmetic"
    no_parse_word_join: "Disallow pitfall of joining --flag=r'value' tokens"
    # YSH runtime options (`_UPGRADE_RUNTIME_OPTS` + `_YSH_RUNTIME_OPTS`)
    command_sub_errexit: "Check errexit after every command substitution"
    env_obj: "Expose exported environment via YSH ENV dictionary"
    expand_aliases: "Expand command aliases during parsing (disabled in ysh:all)"
    for_loop_frames: "Create per-iteration lexical scope frames in for loops"
    inherit_errexit: "Inherit errexit inside command substitutions"
    init_ysh_globals: "Initialize YSH ARGV and global objects at startup"
    no_dash_glob: "Prevent globs from returning filenames starting with '-'"
    no_exported: "Do not initialize or read exported shell variables"
    no_init_globals: "Skip initializing legacy Bash globals (COMP_WORDBREAKS, etc.)"
    no_osh_builtins: "Disable legacy OSH builtins such as set/unset"
    no_xtrace_osh: "Disable legacy PS4 xtrace formatting"
    nullglob: "Expand non-matching globs to zero arguments"
    process_sub_fail: "Propagate non-zero exit status from <(...) process substitutions"
    sigpipe_status_ok: "Treat exit status 141 (SIGPIPE) as 0 in pipelines"
    simple_echo: "Restrict echo builtin to 0 or 1 arguments without flags"
    simple_eval_builtin: "Require eval builtin to take exactly 1 argument"
    simple_test_builtin: "Restrict test builtin to file tests without [ alias"
    simple_trap_builtin: "Require block arguments rather than code strings in trap"
    simple_word_eval: "Disable word splitting and dynamic globbing on substitutions"
    verbose_errexit: "Print detailed diagnostic message when errexit triggers"
    verbose_warn: "Print detailed warnings for runtime deprecations"
    xtrace_rich: "Emit hierarchical PID-annotated execution traces"
    ysh_rewrite_extern: "Run private builtin cat/rm in main process where safe"
    # Strict options (`_STRICT_OPTS`)
    strict_arg_parse: "Disallow extra arguments to builtins"
    strict_arith: "Disallow implicit string-to-integer conversion in arithmetic"
    strict_array: "Disallow implicit conversions between strings and arrays"
    strict_argv: "Disallow empty argv commands"
    strict_control_flow: "Make top-level break/continue fatal errors"
    strict_env_binding: "Require FOO=bar prefix bindings to be valid env names"
    strict_errexit: "Disallow disabling errexit in compound command conditions"
    strict_glob: "Reject malformed glob patterns"
    strict_nameref: "Reject invalid target variable names in namerefs"
    strict_parse_equals: "Disallow ambiguous =x as first word"
    strict_parse_slice: "Require explicit length in slice expressions"
    strict_tilde: "Error when ~user does not exist"
    strict_word_eval: "Fail on negative slice indices and invalid UTF-8 in word ops"
    # General shopt options
    _allow_command_sub: "Internal: permit command substitution"
    _allow_process_sub: "Internal: permit process substitution"
    _no_debug_trap: "Internal: suppress DEBUG trap during frame"
    _no_err_trap: "Internal: suppress ERR trap inside pipeline parts"
    _running_hay: "Internal: evaluating Hay declarative block"
    _running_trap: "Internal: executing signal/exit trap handler"
    dotglob: "Include leading-dot filenames in glob expansions"
    dynamic_scope: "Allow dynamic variable lookup up call stack"
    eval_unsafe_arith: "Allow recursive dynamic arithmetic parsing"
    extdebug: "Enable extended debugging metadata for stack/source inspection"
    extglob: "Accept extended @(pat) / +(pat) glob syntax"
    failglob: "Fail command when a glob pattern matches no files"
    globskipdots: "Never match . or .. in glob patterns"
    hostcomplete: "Bash-compatibility stub for @host tab completion"
    ignore_flags_not_impl: "Ignore unimplemented builtin flags instead of erroring"
    ignore_shopt_not_impl: "Ignore unimplemented Bash shopt names instead of erroring"
    lastpipe: "Run last pipeline command in current shell process"
    nocasematch: "Perform case-insensitive matching in case and [["
    progcomp: "Enable programmable completion"
    redefine_const: "Allow redefining const bindings (interactive)"
    redefine_source: "Allow re-sourcing guarded modules (interactive)"
    rewrite_extern: "Optimize simple external invocations without fork"
}

# Oils structured shell with typed data (`ysh`, equivalent to `osh -O ysh:all`)
@options-first
export extern ysh [
    --help                                                      # Display YSH help message and exit
    --version(-V)                                               # Display Oils/YSH version and exit
    -c: string                                                  # Execute YSH command string
    +c: string                                                  # Execute YSH command string (+c form)
    -i                                                          # Run as an interactive YSH shell
    --login(-l)                                                 # Run as a login shell
    -s                                                          # Read commands from standard input
    --headless                                                  # Run in headless FANOS protocol loop
    --eval*: path                                               # Evaluate YSH file at startup before main script or -c
    --eval-pure*: path                                          # Evaluate YSH file in pure mode (no I/O) at startup
    --tool: string@$ysh_tools                                   # Run built-in static analysis, formatting, or AST tool
    --ast-format: string@$ysh_ast_formats                       # AST output format when used with -n or --tool syntax-tree
    --completion-display: string@$ysh_completion_displays       # Interactive completion menu style
    --completion-demo                                           # Register built-in slowc demo completions
    --do-lossless                                               # Preserve lossless tokens during parsing (requires -n)
    --one-pass-parse                                            # Parse in a single lossless pass (requires -n)
    --parser-mem-limit: int                                     # Memory limit for parser arena
    --print-status                                              # Print exit status after each command
    --debug-file: path                                          # Write internal debug messages to file
    --xtrace-to-debug-file                                      # Route xtrace output to --debug-file
    --rcfile: path                                              # Execute custom startup rc file instead of ~/.config/oils/yshrc
    --rcdir: directory                                          # Execute startup scripts from directory instead of yshrc.d
    --norc                                                      # Do not load startup yshrc or yshrc.d
    --location-str: string                                      # Override filename shown in diagnostic locations
    --location-start-line: int                                  # Line number offset for diagnostic locations
    -a*                                                         # Enable allexport
    +a*                                                         # Disable allexport
    -C*                                                         # Enable noclobber
    +C*                                                         # Disable noclobber
    -e*                                                         # Enable errexit
    +e*                                                         # Disable errexit
    -E*                                                         # Enable errtrace
    +E*                                                         # Disable errtrace
    -f*                                                         # Enable noglob
    +f*                                                         # Disable noglob
    -h*                                                         # Enable hashall
    +h*                                                         # Disable hashall
    -n*                                                         # Enable noexec (parse only and print AST)
    +n*                                                         # Disable noexec
    -u*                                                         # Enable nounset
    +u*                                                         # Disable nounset
    -v*                                                         # Enable verbose
    +v*                                                         # Disable verbose
    -x*                                                         # Enable xtrace
    +x*                                                         # Disable xtrace
    -o?*: string@$ysh_set_options                               # Enable set -o option (or list options if omitted)
    +o?*: string@$ysh_set_options                               # Disable set -o option
    -O?*: string@$ysh_shopt_options                             # Enable YSH/shopt option or group (strict:all, ysh:upgrade, ysh:all)
    +O?*: string@$ysh_shopt_options                             # Disable YSH/shopt option or group (e.g. +O no_osh_builtins)
    script?: path                                               # YSH script file to execute
    ...args: string                                             # Arguments passed in ARGV to the YSH script or -c
]
