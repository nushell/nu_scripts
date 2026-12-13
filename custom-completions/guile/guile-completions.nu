# Completions for guile, the GNU Guile Scheme interpreter, compiler, and VM.
#
# Modeled directly from guile-3.0.12 libguile/script.c, doc/guile.1,
# doc/ref/guile-invoke.texi, module/system/base/message.scm, module/language/,
# and module/srfi/.

const GUILE_LANGUAGES = {
    scheme: "GNU Guile Scheme (R5RS/R6RS/R7RS, default)"
    elisp: "Emacs Lisp on the Guile compiler tower"
    ecmascript: "ECMAScript / JavaScript language frontend"
    wisp: "Whitespace-to-Lisp (SRFI-119) indentation syntax"
    brainfuck: "Brainfuck demonstration compiler frontend"
    tree-il: "Guile Tree Intermediate Language representation"
    cps: "Guile Continuation-Passing Style IR"
    bytecode: "Guile VM bytecode representation"
    value: "Raw Scheme value pass-through representation"
}

const GUILE_WARNINGS = {
    "0": "Disable all compiler warnings"
    "1": "Default compiler warning level"
    "2": "Verbose compiler warning level"
    "3": "Maximum compiler warning level"
    unsupported-warning: "Warn about unknown warning type names"
    unused-variable: "Report unused lexical variables"
    unused-toplevel: "Report unused local top-level bindings"
    unused-module: "Report imported modules that are never used"
    shadowed-toplevel: "Report definitions shadowing top-level bindings"
    unbound-variable: "Report references to possibly unbound variables"
    macro-use-before-definition: "Report macros used prior to their definition"
    use-before-definition: "Report top-levels used prior to definition"
    non-idempotent-definition: "Report module bindings clobbering imports on reload"
    arity-mismatch: "Report calls with wrong number of arguments"
    duplicate-case-datum: "Report duplicate datums in case clauses"
    bad-case-datum: "Report non-eqv?-comparable datums in case clauses"
    format: "Report format string and argument count mismatches"
    no-unused-variable: "Suppress unused lexical variable warnings"
    no-unused-toplevel: "Suppress unused local top-level warnings"
    no-unused-module: "Suppress unused module import warnings"
    no-shadowed-toplevel: "Suppress shadowed top-level warnings"
    no-unbound-variable: "Suppress unbound variable warnings"
    no-arity-mismatch: "Suppress procedure arity mismatch warnings"
    no-format: "Suppress format string argument warnings"
}

const GUILE_STATPROF_STYLES = {
    flat: "Flat cumulative/self sample percentage table"
    tree: "Call-tree hierarchical profile output"
    anomalies: "Statistical anomaly report"
}

const GUILE_EXTENSIONS = {
    ".scm": "Standard Scheme source extension"
    ".sls": "R6RS Scheme library extension"
    ".ss": "Scheme source extension"
    ".sld": "R7RS Scheme library definition extension"
    ".guile": "Guile script extension"
}

const GUILE_SRFIS = [
    1 2 4 6 8 9 10 11 13 14 16 17 18 19 26 27 28 31 34 35
    37 38 39 41 42 43 45 60 64 67 69 71 88 98 111 171 197
    207 235 244 253 273
]

# Shared options processed before REPL entry, script path, -s, -c, or --.
type guile-common-flags = (
    -L*: directory                                                          # Prepend directory to Scheme module %load-path
    -C*: directory                                                          # Prepend directory to compiled .go %load-compiled-path
    -x*: string@$GUILE_EXTENSIONS | string                                  # Add file extension to %load-extensions list
    -l*: path                                                               # Load Scheme source file and continue parsing args
    -e: string                                                              # Apply entry function (e.g. main) after loading script
    -ds                                                                     # Execute -s script at this point in option sequence
    -q                                                                      # Do not load user ~/.guile initialization file
    --[no-]debug                                                            # Run with or without the debugging VM
    (
        --auto-compile                                                      # Compile source files automatically (default)
        | --fresh-auto-compile                                              # Force recompilation ignoring auto-compile cache
        | --no-auto-compile                                                 # Disable automatic compilation of source files
    )?
    --r6rs                                                                  # Adapt initial environment for R6RS compatibility
    --r7rs                                                                  # Adapt initial environment for R7RS compatibility
    --listen[=]: int | path | string                                        # Listen on TCP port (default 37146) or Unix socket
    --use-srfi*=: list<int@$GUILE_SRFIS>                           # Load comma-separated SRFI modules (e.g. 1,13,69)
    --language: string@$GUILE_LANGUAGES                                     # Set source language for subsequent -l/-c or REPL
    --warn(-W)*: string@$GUILE_WARNINGS                                     # Enable or disable compiler warning category/level
    --statprof=: string@$GUILE_STATPROF_STYLES                     # Profile execution with statprof in given display style
    --help(-h)                                                              # Display Guile command-line help and exit
    --version(-v)                                                           # Display Guile version and exit
)

# Run GNU Guile interactively or execute a Scheme script with arguments.
@options-first
@example "Execute the script in a given Scheme file" "guile <script_scm>"
@example "Execute a Scheme expression" 'guile -c "<expression>"'
@example "Listen on a port or a Unix domain socket (the default is port 37146) for remote REPL connections" "guile --listen=<port_or_socket>"
export extern guile [
    ...guile-common-flags
    -s: (script: path, --, ...args: string)                                 # Load Scheme script file and end Guile options
    -c: (expr: string, --, ...args: string)                                 # Evaluate Scheme expression and end Guile options
    script?: path                                                           # Scheme script file to execute
    --
    ...args: string                                                         # Arguments passed to command-line / main
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
