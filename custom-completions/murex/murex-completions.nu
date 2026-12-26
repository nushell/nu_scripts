# Completions for Murex, in the completion language. Murex reads Go-style flags, as `-flag` or
# `--flag`.

# Shared Murex CLI flags across script, REPL, `-c`, and `--execute` modes.
type murex-common-flags = (
    (--config: path | -config: path)?                   # Path to alternate Murex profile configuration
    (--debug(-d) | -debug)?                             # Enable Murex code debugging mode
    (--echo | -echo)?                                   # Echo executed shell functions
    (--help(-h) | -help)?                               # Display Murex help and exit
    (--ignore-whatsnew | -ignore-whatsnew)?             # Suppress the What's New message on version upgrade
    (--interactive(-i))?                                # Start interactive shell after -c execution
    (--load-modules | -load-modules)?                   # Load modules and profile in non-interactive mode
    (--murex | -murex)?                                 # Internal shell invocation marker flag
    --no-module-autoload(-f)                            # Do not autoload Murex modules at startup
    --no-profile(-n)                                    # Do not load user profile at startup
    (--quiet | -quiet)?                                 # Suppress startup messages about loading profiles and modules
    (--run-tests | -run-tests)?                         # Run all built-in Murex unit tests and exit
    (--setsid | -setsid)?                               # Create new POSIX session ID for job control
    (--source(-s): path | -source: path)?               # Source Murex script file
    (--try | -try)?                                     # Enable a global `try` error-checking block
    (--tryerr | -tryerr)?                               # Enable a global `tryerr` block checking stderr and exit code
    (--trypipe(-t) | -trypipe)?                         # Enable a global `trypipe` pipeline error-checking block
    (--trypipeerr(-T) | -trypipeerr)?                   # Enable a global `trypipeerr` pipeline stderr/exit-code block
    (--version(-v) | -version)?                         # Print Murex version, license, and copyright then exit
)

# Content-aware, typed-pipeline DevOps shell and scripting environment
@options-first
export extern murex [
    ...murex-common-flags
    (
        -c: string                                      # Run Murex code block string
        | --c: string                                   # Run Murex code block string
        | --execute(-e): ...string@command                 # Execute command from tokenized argv[] parameters
        | -execute: ...string@command                      # Execute command from tokenized argv[] parameters
    )?
    script?: path                                       # Murex script file to execute
    ...args: string                                     # Arguments forwarded to the script
]
