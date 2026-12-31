# Completions for Elvish, in the completion language. Elvish reads Go-style flags: each takes
# `-flag` or `--flag`, `-c` makes the first argument code, and options end at the first argument.

# Common Elvish CLI flags shared across script/interactive and `-c` code modes.
type elvish-common-flags = (
    (-allocsprofile: path | --allocsprofile: path)?                 # Write memory allocation profile to file (withpprof build)
    (-buildinfo | --buildinfo)?                                     # Output Elvish build information and quit
    (-compileonly | --compileonly)?                                 # Parse and compile Elvish code without executing it
    (-cpuprofile: path | --cpuprofile: path)?                       # Write CPU profile to file (withpprof build)
    (-daemon | --daemon)?                                           # Run internal storage daemon instead of Elvish shell
    (-db: path | --db: path)?                                       # Path to internal storage daemon database file
    (-deprecation-level: int | --deprecation-level: int)?           # Show warnings for features deprecated as of version 0.X
    (-help | --help)?                                               # Show usage help and quit
    (-i | --i)?                                                     # Compatibility no-op interactive flag
    (-json | --json)?                                               # Show output from -buildinfo, -compileonly, or -version in JSON
    (-l | --l)?                                                     # Compatibility no-op login shell flag
    (-log: path | --log: path)?                                     # Path to file for writing debug logs
    (-lsp | --lsp)?                                                 # Run the built-in Elvish Language Server
    (-norc | --norc)?                                               # Do not read RC file when running interactively
    (-rc: path | --rc: path)?                                       # Path to RC file when running interactively
    (-sock: path | --sock: path)?                                   # Path to internal storage daemon Unix socket
    (-version | --version)?                                         # Output the Elvish version and quit
)

# Expressive programming language and versatile interactive shell (script or REPL mode)
@options-first
@example "Execute specific commands" 'elvish -c "<echo_elvish_is_executed>"'
@example "Execute a specific script" "elvish <path_to_script_elv>"
export extern elvish [
    ...elvish-common-flags
    script?: path                                                   # Elvish script file to execute
    ...args: string                                                 # Arguments passed to the script
]

# Evaluate code passed as the first positional argument (`elvish -c <code> [args...]`)
@options-first
export extern elvish [
    ...elvish-common-flags
    (
        -c                                                          # Treat first positional argument as Elvish code to execute
        | --c                                                       # Treat first positional argument as Elvish code to execute
    )
    code: string                                                    # Elvish code snippet to evaluate
    ...args: string                                                 # Arguments exposed to the evaluated code
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
