# Completions for racket, the Racket language interpreter, compiler, and VM.
#
# Modeled directly from racket/src/bc/cmdline.inc and racket/src/start/parse_cmdl.inc.

const RACKET_LOG_LEVELS = {
    none: "Suppress all log events at this destination"
    fatal: "Log only fatal unrecoverable errors"
    error: "Log fatal and error events"
    warning: "Log fatal, error, and warning events"
    info: "Log up to informational events"
    debug: "Log all events including verbose debug output"
}

const RACKET_INIT_LIBS = {
    racket: "Full standard Racket language environment"
    "racket/base": "Minimal fast-loading Racket base language"
    "racket/gui": "Racket GUI toolkit environment"
    "typed/racket": "Statically typed Racket language"
    "typed/racket/base": "Minimal statically typed Racket base"
    scheme: "Legacy PLT Scheme compatibility language"
    r5rs: "Revised^5 Report on Scheme standard language"
    r6rs: "Revised^6 Report on Scheme standard language"
}

type racket-log-item = [level: string@$RACKET_LOG_LEVELS ("@" topic: text)?]

# Evaluation, module loading, configuration, and logging flags in cmdline.inc.
type racket-common-flags = (
    --help(-h)                                                              # Print Racket command-line help and exit
    --eval(-e)*: string                                                     # Evaluate expression string
    --load(-f)*: path                                                       # Load top-level expressions from file
    --require(-t)*: path                                                    # Require module from file path
    --lib(-l)*: string                                                      # Require module library from collection path
    --package(-p)*: string                                                  # Require PLaneT package specification
    --main(-m)                                                              # Call main function with command-line arguments
    --repl(-i)                                                              # Enter interactive read-eval-print loop
    --no-lib(-n)                                                            # Skip requiring an initial language library
    --version(-v)                                                           # Display Racket version banner
    --no-yield(-V)                                                          # Show version and skip yield before exit
    -I: string@$RACKET_INIT_LIBS | string                                   # Set initial language library (<lib>)
    --collects(-X): directory                                               # Set main collects directory path
    --search(-S)*: directory                                                # Add extra directory to library collection search
    --config(-G): directory                                                 # Set configuration directory (etc) path
    --addon(-A): directory                                                  # Set user addon and package directory path
    --no-user-path(-U)                                                      # Ignore user-specific collects and package paths
    --compiled(-R)*: directory                                              # Set compiled bytecode (.zo) root directory paths
    --cross(-C)                                                             # Cross-build mode using host collects/compiled
    --no-compiled(-c)                                                       # Disable loading of compiled .zo bytecode files
    --no-init-file(-q)                                                      # Skip loading user ~/.racketrc init file
    --make(-y)                                                              # Automatically update compiled .zo files on load
    --compile-any(-M)                                                       # Compile to machine-independent bytecode format
    --no-jit(-j)                                                            # Disable native JIT compilation (BC runtime)
    --no-delay(-d)                                                          # Disable on-demand syntax/bytecode loading delay
    --binary(-b)                                                            # Read stdin and write stdout/stderr in binary mode
    --warn(-W): racket-log-item                                             # Set stderr logging level (level or level@topic)
    -O: racket-log-item                                                     # Set stdout logging level (level or level@topic)
    --syslog(-L): racket-log-item                                           # Set syslog logging level (level or level@topic)
    --name(-N): string                                                      # Set reported program name (find-system-path)
    --exec(-E): path                                                        # Set reported executable run-file path
    -k: (start: int, end1: int, end2: int)                                  # Load embedded code from executable byte offsets
    -Y: (file: path, start: int, end1: int, end2: int)                      # Load embedded code from external file offsets
    -Z: string                                                              # Ignore one following argument (launcher helper)
    --stdio(-z)                                                             # Prefer stdio console interaction (GRacket)
    --back(-K)                                                              # Do not bring application window to foreground
    --wm-class(-J): string                                                  # Set X11 WM_CLASS window manager class name
)

# Run Racket REPL, evaluate modules/expressions, or run a script file with arguments.
@options-first
@example "Execute a Racket script" "racket <path_to_script_rkt>"
@example "Execute a Racket expression" 'racket -e "<expression>"'
@example "Run module as a script (terminates option list)" "racket -l <module_name> -m <arguments>"
@example "Start a REPL (interactive shell) for the `typed/racket` hashlang" "racket -I typed/racket"
export extern racket [
    ...racket-common-flags
    --script(-r): (script: path, --, ...args: string)                       # Load script and end options, passing it the remaining words
    --require-script(-u): (script: path, --, ...args: string)               # Require script and end options, passing it the remaining words
    script?: path                                                           # Racket module/script file to require and run
    --
    ...args: string                                                         # Arguments passed to current-command-line-arguments
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
