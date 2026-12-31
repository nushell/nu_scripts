# Completions for OSH and the Oils multi-call binary (`oils-for-unix`), in the completion
# language.

# AST output formats accepted by `--ast-format`.
const oils_ast_formats = {
    text: "Full multi-line ASDL text tree"
    "abbrev-text": "Abbreviated ASDL text tree (default)"
    none: "Parse without printing AST"
    __perf: "Internal performance benchmark AST sink"
    __dumpdoc: "Internal HTML doc AST dump"
}

# Interactive completion display modes accepted by `--completion-display`.
const oils_completion_displays = {
    minimal: "Compact multi-column completion display (default)"
    nice: "Rich multi-line completion display with descriptions"
}

# Built-in frontend tools accepted by `--tool`.
const oils_tools = {
    tokens: "Lex input and print token stream"
    "syntax-tree": "Parse input in lossless mode and print CST/AST"
    "cat-em": "Print embedded standard library or help resource files"
    fmt: "Format shell/YSH source code"
    lint: "Run static lint pass over parsed AST"
    "ysh-ify": "Translate OSH/POSIX shell syntax toward YSH"
    deps: "Analyze command and file dependencies of a script"
    test: "Internal parser/tool test runner"
    "find-lhs-array": "Find array left-hand-side assignments"
    "lossless-cat": "Verify lossless round-trip lexing and printing"
}

# Applets dispatched by `oils-for-unix <applet>`.
const oils_applets = {
    osh: "POSIX and Bash-compatible Oils shell"
    ysh: "Structured Oils shell language with typed data"
    sh: "POSIX shell entrypoint (OSH mode)"
    bash: "Bash-compatibility entrypoint (OSH mode)"
    readlink: "Resolve symbolic links"
    true: "Exit immediately with status 0"
    false: "Exit immediately with status 1"
}

# `set -o` / `osh -o` / `osh +o` options.
const oils_set_options = {
    allexport: "Export all assigned variables automatically (-a)"
    emacs: "Use Emacs-style readline keybindings"
    errexit: "Exit immediately if a command exits non-zero (-e)"
    errtrace: "Inherit ERR trap in functions and subshells (-E)"
    hashall: "Cache resolved command locations in PATH (-h, default on)"
    noclobber: "Prevent > redirection from overwriting existing files (-C)"
    noexec: "Parse commands for syntax errors without executing (-n)"
    noglob: "Disable filename wildcard globbing (-f)"
    nounset: "Treat unset variables as an error during expansion (-u)"
    pipefail: "Return exit status of rightmost failing pipeline command"
    posix: "Enable strict POSIX special-builtin behavior"
    verbose: "Print raw input lines as they are read (-v)"
    vi: "Use Vi-style readline keybindings"
    xtrace: "Print expanded commands before execution (-x)"
}

# `shopt` / `osh -O` / `osh +O` options and option groups.
const oils_shopt_options = {
    # Option groups and their aliases
    "strict:all": "Enable all strict_* error-catching options"
    "ysh:upgrade": "Enable gradual OSH-to-YSH upgrade parse and runtime options"
    "ysh:all": "Enable the full YSH language and runtime option set"
    "oil:upgrade": "Deprecated alias for ysh:upgrade"
    "oil:all": "Deprecated alias for ysh:all"
    # `set` options (also accepted by SetAnyOption / -O)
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
    # Standalone implemented shopt options
    _allow_command_sub: "Internal: permit command substitution"
    _allow_process_sub: "Internal: permit process substitution"
    _no_debug_trap: "Internal: suppress DEBUG trap during frame"
    _no_err_trap: "Internal: suppress ERR trap inside pipeline parts"
    _running_hay: "Internal: evaluating Hay declarative block"
    _running_trap: "Internal: executing signal/exit trap handler"
    dotglob: "Include leading-dot filenames in glob expansions"
    dynamic_scope: "Allow dynamic variable lookup up call stack (default on in OSH)"
    eval_unsafe_arith: "Allow recursive dynamic arithmetic parsing"
    expand_aliases: "Expand command aliases during parsing"
    extdebug: "Enable extended debugging metadata for stack/source inspection"
    extglob: "Accept extended @(pat) / +(pat) glob syntax"
    failglob: "Fail command when a glob pattern matches no files"
    globskipdots: "Never match . or .. in glob patterns (default on)"
    hostcomplete: "Bash-compatibility stub for @host tab completion"
    ignore_flags_not_impl: "Ignore unimplemented builtin flags instead of erroring"
    ignore_shopt_not_impl: "Ignore unimplemented Bash shopt names instead of erroring"
    inherit_errexit: "Inherit errexit inside command substitutions"
    lastpipe: "Run last pipeline command in current shell process (always on)"
    nocasematch: "Perform case-insensitive matching in case and [["
    nullglob: "Expand non-matching globs to zero arguments"
    progcomp: "Enable programmable completion (stub, on by default)"
    redefine_const: "Allow redefining const bindings (interactive)"
    redefine_source: "Allow re-sourcing guarded modules (interactive)"
    rewrite_extern: "Optimize simple external invocations without fork"
    verbose_errexit: "Print detailed diagnostic message when errexit triggers"
    verbose_warn: "Print detailed warnings for runtime deprecations"
    # `strict:all` group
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
    # `ysh:upgrade` parse & runtime options
    command_sub_errexit: "Check errexit after every command substitution"
    env_obj: "Expose exported environment via YSH ENV dictionary"
    for_loop_frames: "Create per-iteration lexical scope frames in for loops"
    init_ysh_globals: "Initialize YSH ARGV and global objects at startup"
    no_dash_glob: "Prevent globs from returning filenames starting with '-'"
    no_xtrace_osh: "Disable legacy PS4 xtrace formatting"
    parse_at: "Parse @array and @[expr] splice syntax"
    parse_brace: "Parse brace block arguments on commands (cd /tmp { ... })"
    parse_bracket: "Parse [expr] boolean expression arguments"
    parse_equals: "Parse bare top-level x = expr assignments in Hay blocks"
    parse_func: "Parse YSH func f(x) { ... } declarations"
    parse_paren: "Parse parenthesized conditions in if (x > 0) / while (cond)"
    parse_proc: "Parse YSH proc p { ... } declarations"
    parse_triple_quote: "Parse triple-quoted ''' and \"\"\" multi-line strings"
    parse_ysh_expr_sub: "Parse $[expr] as YSH expression substitution"
    parse_ysh_string: "Parse r'', u'', and b'' YSH string literals"
    process_sub_fail: "Propagate non-zero exit status from <(...) process substitutions"
    sigpipe_status_ok: "Treat exit status 141 (SIGPIPE) as 0 in pipelines"
    simple_word_eval: "Disable word splitting and dynamic globbing on substitutions"
    xtrace_rich: "Emit hierarchical PID-annotated execution traces"
    ysh_rewrite_extern: "Run private builtin cat/rm in main process where safe"
    # `ysh:all` parse & runtime options
    no_exported: "Do not initialize or read exported shell variables"
    no_init_globals: "Skip initializing legacy Bash globals (COMP_WORDBREAKS, etc.)"
    no_osh_builtins: "Disable legacy OSH builtins such as set/unset"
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
    simple_echo: "Restrict echo builtin to 0 or 1 arguments without flags"
    simple_eval_builtin: "Require eval builtin to take exactly 1 argument"
    simple_test_builtin: "Restrict test builtin to file tests without [ alias"
    simple_trap_builtin: "Require block arguments rather than code strings in trap"
    # Bash compatibility shopt names (accepted with ignore_shopt_not_impl)
    assoc_expand_once: "Bash compatibility stub: evaluate associative subscripts once"
    autocd: "Bash compatibility stub: cd into bare directory name"
    cdable_vars: "Bash compatibility stub: treat cd target as variable name"
    cdspell: "Bash compatibility stub: autocorrect minor typos in cd"
    checkhash: "Bash compatibility stub: verify hashed command exists before exec"
    checkjobs: "Bash compatibility stub: list running/stopped jobs before exit"
    checkwinsize: "Bash compatibility stub: update LINES and COLUMNS after commands"
    cmdhist: "Bash compatibility stub: save multi-line command in single history entry"
    complete_fullquote: "Bash compatibility stub: quote metacharacters in completions"
    direxpand: "Bash compatibility stub: expand directory variables on Tab"
    dirspell: "Bash compatibility stub: autocorrect directory typos on Tab"
    execfail: "Bash compatibility stub: do not exit non-interactive shell if exec fails"
    extquote: "Bash compatibility stub: allow $'...' and $\"...\" inside ${...}"
    force_fignore: "Bash compatibility stub: enforce FIGNORE even on sole completion"
    globasciiranges: "Bash compatibility stub: C-locale ordering in bracket ranges"
    globstar: "Bash compatibility stub: recursive ** directory globbing"
    gnu_errfmt: "Bash compatibility stub: print errors in standard GNU file:line format"
    histappend: "Bash compatibility stub: append to history file instead of overwriting"
    histreedit: "Bash compatibility stub: allow re-editing failed history substitutions"
    histverify: "Bash compatibility stub: load history expansion into readline buffer"
    huponexit: "Bash compatibility stub: send SIGHUP to jobs on interactive login exit"
    interactive_comments: "Bash compatibility stub: allow # comments in interactive mode"
    lithist: "Bash compatibility stub: preserve embedded newlines in history"
    localvar_inherit: "Bash compatibility stub: inherit value from same-name variable"
    localvar_unset: "Bash compatibility stub: track unset state on local variables"
    login_shell: "Bash compatibility stub: read-only login shell indicator"
    mailwarn: "Bash compatibility stub: warn when mail file has been accessed"
    no_empty_cmd_completion: "Bash compatibility stub: skip PATH scan on empty line Tab"
    nocaseglob: "Bash compatibility stub: case-insensitive filename globbing"
    progcomp_alias: "Bash compatibility stub: allow programmable completion on aliases"
    promptvars: "Bash compatibility stub: expand variables inside prompt strings"
    restricted_shell: "Bash compatibility stub: read-only restricted mode indicator"
    shift_verbose: "Bash compatibility stub: print error when shift count exceeds $#"
    sourcepath: "Bash compatibility stub: search PATH in source / . builtin"
    xpg_echo: "Bash compatibility stub: expand backslash escapes in echo by default"
}

# Options every Oils shell takes.
type oils-main-flags = (
    --help                                                      # Display help message and exit
    --version(-V)                                               # Display Oils version and exit
    -c: string                                                  # Execute command string
    +c: string                                                  # Execute command string (+c form)
    -i                                                          # Run as an interactive shell
    --login(-l)                                                 # Run as a login shell
    -s                                                          # Read commands from standard input
    --headless                                                  # Run in headless FANOS protocol loop
    --eval*: path                                               # Evaluate file at startup before main script or -c
    --eval-pure*: path                                          # Evaluate file in pure mode (no I/O) at startup
    --tool: string@$oils_tools                                  # Run built-in static analysis, formatting, or AST tool
    --ast-format: string@$oils_ast_formats                      # AST output format when used with -n or --tool syntax-tree
    --completion-display: string@$oils_completion_displays      # Interactive completion menu style
    --completion-demo                                           # Register built-in slowc demo completions
    --do-lossless                                               # Preserve lossless tokens during parsing (requires -n)
    --one-pass-parse                                            # Parse in a single lossless pass (requires -n)
    --parser-mem-limit: int                                     # Memory limit for parser arena
    --print-status                                              # Print exit status after each command
    --debug-file: path                                          # Write internal debug messages to file
    --xtrace-to-debug-file                                      # Route set -x trace output to --debug-file
    --rcfile: path                                              # Execute custom startup rc file instead of ~/.config/oils/oshrc
    --rcdir: directory                                          # Execute startup scripts from directory instead of oshrc.d
    --norc                                                      # Do not load startup rc file or rcdir
    --location-str: string                                      # Override filename shown in diagnostic locations (e.g. stdin)
    --location-start-line: int                                  # Line number offset for diagnostic locations
    -a*                                                         # Enable allexport (export all assigned variables)
    +a*                                                         # Disable allexport
    -C*                                                         # Enable noclobber (prevent > overwriting existing files)
    +C*                                                         # Disable noclobber
    -e*                                                         # Enable errexit (exit on non-zero status)
    +e*                                                         # Disable errexit
    -E*                                                         # Enable errtrace (inherit ERR trap)
    +E*                                                         # Disable errtrace
    -f*                                                         # Enable noglob (disable wildcard expansion)
    +f*                                                         # Disable noglob
    -h*                                                         # Enable hashall (cache PATH lookups)
    +h*                                                         # Disable hashall
    -n*                                                         # Enable noexec (parse only and print AST)
    +n*                                                         # Disable noexec
    -u*                                                         # Enable nounset (error on unset variable)
    +u*                                                         # Disable nounset
    -v*                                                         # Enable verbose (echo raw input lines)
    +v*                                                         # Disable verbose
    -x*                                                         # Enable xtrace (trace expanded commands)
    +x*                                                         # Disable xtrace
    -o?*: string@$oils_set_options                              # Enable set -o option (or list options if omitted)
    +o?*: string@$oils_set_options                              # Disable set -o option (or print set commands if omitted)
    -O?*: string@$oils_shopt_options                            # Enable shopt option or option group (strict:all, ysh:upgrade, ysh:all)
    +O?*: string@$oils_shopt_options                            # Disable shopt option or option group
)

# Oils POSIX- and Bash-compatible shell (`osh`)
@options-first
export extern osh [
    ...oils-main-flags
    script?: path                                               # Shell script file to execute
    ...args: string                                             # Positional parameters ($1, $2, ...) passed to script or -c
]

# Oils multi-call executable (`oils-for-unix`)
export extern oils-for-unix [
    --help(-h)                                                  # Display oils-for-unix usage and exit
    --version(-V)                                               # Display Oils version and exit
    ---caper                                                    # Run in FANOS caper server dispatch mode
    applet?: string@$oils_applets                               # Applet entrypoint to invoke
]

# Run OSH via `oils-for-unix osh`
@options-first
export extern "oils-for-unix osh" [
    ...oils-main-flags
    script?: path                                               # Shell script file to execute
    ...args: string                                             # Positional parameters passed to script or -c
]

# Run YSH via `oils-for-unix ysh`
@options-first
export extern "oils-for-unix ysh" [
    ...oils-main-flags
    script?: path                                               # YSH script file to execute
    ...args: string                                             # Positional parameters passed to script or -c
]

# Run POSIX sh compatibility mode via `oils-for-unix sh`
@options-first
export extern "oils-for-unix sh" [
    ...oils-main-flags
    script?: path                                               # Shell script file to execute
    ...args: string                                             # Positional parameters passed to script or -c
]

# Run Bash compatibility mode via `oils-for-unix bash`
@options-first
export extern "oils-for-unix bash" [
    ...oils-main-flags
    script?: path                                               # Shell script file to execute
    ...args: string                                             # Positional parameters passed to script or -c
]

# Run built-in readlink applet via `oils-for-unix readlink`
export extern "oils-for-unix readlink" [
    -f                                                          # Canonicalize by following every symlink recursively
    ...paths: path                                              # Symbolic link paths to resolve
]

# Exit 0 via `oils-for-unix true`
export extern "oils-for-unix true" []

# Exit 1 via `oils-for-unix false`
export extern "oils-for-unix false" []
