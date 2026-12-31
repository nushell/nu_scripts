# Completions for raku, the Raku programming language compiler and runtime (Rakudo src/main.nqp).
# Load with `use raku-completions.nu *`.

const RAKU_TARGETS = {
    start: "Initial source input stage"
    parse: "Grammar parse tree (Raku::Grammar)"
    syntaxcheck: "Syntax verification stage (runs BEGIN and CHECK blocks)"
    ast: "RakuAST abstract syntax tree"
    optimize: "Optimized AST stage"
    qast: "NQP QAST intermediate tree"
    mast: "MoarVM MAST assembly stage"
    mbc: "MoarVM precompiled bytecode (.moarvm)"
    moar: "Execute on the MoarVM backend"
    js: "Emit JavaScript output (JS backend)"
    jar: "Emit JVM archive output (JVM backend)"
}

const RAKU_OPTIMIZE_LEVELS = {
    "0": "Disable optimization passes"
    "1": "Basic local optimizations"
    "2": "Default optimizations (inlining and type specialization)"
    "3": "Aggressive optimizations"
    off: "Turn off the optimizer completely"
}

const RAKU_PROFILE_KINDS = {
    instrumented: "Performance and call-graph measurements (default)"
    heap: "Record heap snapshots after every garbage collector run"
}

const RAKU_REPL_MODES = {
    tty: "Start REPL only when STDIN is a TTY (default)"
    process: "Force interactive REPL even outside a TTY (e.g. subprocess)"
    disabled: "Disable REPL machinery and evaluate STDIN until EOF"
    interactive: "Force interactive REPL mode"
    non-interactive: "Evaluate STDIN non-interactively"
}

const RAKU_DOC_MODULES = {
    Text: "Plain-text documentation renderer (default)"
    Markdown: "Markdown documentation renderer"
    HTML: "HTML documentation renderer"
    BigPage: "Single-page HTML documentation renderer"
    Man: "roff manual page renderer"
}

const RAKU_ENCODINGS = [
    utf8
    utf8-c8
    utf16
    utf16le
    utf16be
    ascii
    iso-8859-1
    latin1
    windows-1251
    windows-1252
    shiftjis
    gb2312
    gb18030
]

# Shared Raku compiler options from Rakudo src/main.nqp and NQP HLL::Compiler
type raku-common-flags = (
    -c  # Check syntax only (runs BEGIN and CHECK blocks)
    (
        -n  # Run program once for each line of input
        | -p  # Run program once for each line of input and print $_ at the end
    )?
    -I*: directory  # Prepend directory to the module search path
    -M*: string  # Load module prior to running the program
    --doc[=]: string@$RAKU_DOC_MODULES | string  # Extract inline Pod documentation (default Text, or Pod::To::<module>)
    --rakudoc[=]: string@$RAKU_DOC_MODULES | string  # Extract inline RakuDoc documentation (default Text, or RakuDoc::To::<module>)
    --target: string@$RAKU_TARGETS  # Specify compilation stage to emit
    --optimize[=]: string@$RAKU_OPTIMIZE_LEVELS  # Set optimization level (0..3 or off)
    --encoding: string@$RAKU_ENCODINGS | string  # Character encoding of input source files
    --output(-o): path  # Output file path for compiled target or documentation
    --source-name: string  # Logical source file name used in error messages
    --setting: string  # Core setting to load (e.g. CORE.d, CORE.e, NULL)
    --rakudo-home: directory  # Override path of the Rakudo runtime files
    --disable-rakudo-opt  # Ignore options set in the RAKUDO_OPT environment variable
    --repl-mode: string@$RAKU_REPL_MODES  # Control REPL behavior when no program file or -e is given
    --combine  # Combine all source files into a single compilation unit
    --ll-exception  # Display a low-level VM backtrace on uncaught exceptions
    --stagestats[=]: string  # Display time spent in each compilation stage
    --profile[=]: path  # Write runtime profile to file (.html, .json, or .sql)
    --profile-compile[=]: path  # Write compile-time profile to file (.html, .json, or .sql)
    --profile-kind: string@$RAKU_PROFILE_KINDS  # Choose profiler mode (instrumented or heap)
    --profile-filename: path  # Output filename for profile data
    --profile-stage: string@$RAKU_TARGETS  # Write profile data for a specific compilation stage
    --debug-port: int  # Listen on TCP port for incoming MoarVM debugger connections
    --debug-suspend  # Pause execution at entry point until debugger attaches
    --full-cleanup  # Attempt to free all VM memory cleanly before exit
    --tracing  # Print every MoarVM interpreter instruction to stderr (if enabled)
    --trace(-t): string  # Enable compiler/regex tracing flags
    --confprog: path  # MoarVM dynamic optimization configuration program
    --nqpevent: string  # Log internal NQP compiler events
    --version(-v)  # Display Rakudo and Raku language version information
    --verbose-config(-V --show-config)  # Print full build and VM configuration summary
    --help(-h)  # Display help text
)

# Run a Raku program file, read from STDIN ('-'), or start an interactive REPL.
@options-first
@example "Execute a Raku script" "raku <path_to_script_raku>"
@example "Execute a single Raku command" 'raku -e "<command>"'
@example "Check syntax only (runs BEGIN and CHECK blocks)" "raku -c <path_to_script_raku>"
@example "Load a module before running the program" "raku -M <module_name> <path_to_script_raku>"
@example "Add a path to the module search path" "raku -I <path_to_module_directory> <path_to_script_raku>"
@example "Extract and display documentation from a script" "raku --doc <path_to_script_raku>"
export extern raku [
    ...raku-common-flags
    -e: (code: string, --, ...args: string)  # One line of Raku code to compile and execute (strict enabled); the words after it go to @*ARGS
    script?: path | string@["-"]  # Raku script to execute, or '-' for STDIN (omit for REPL)
    ...args: string  # Arguments passed to the Raku program in @*ARGS / MAIN
]

export alias perl6 = raku
export alias rakudo = raku
export alias rakudo-m = raku

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
