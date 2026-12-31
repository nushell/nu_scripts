# Completions for sbcl, the Steel Bank Common Lisp compiler and runtime.
#
# Modeled directly from sbcl/src/runtime/runtime.c (parse_size_arg, main)
# and sbcl/src/code/toplevel.lisp (process-init-file, toplevel-init).

# Size suffixes, read in any case (runtime.c compares them with strcasecmp).
const SBCL_SIZE_UNITS = {options: {case_sensitive: false}, completions: {
    KB: "Kibibytes (2^10 bytes)"
    KiB: "Kibibytes (2^10 bytes)"
    MB: "Mebibytes (2^20 bytes, default)"
    MiB: "Mebibytes (2^20 bytes)"
    GB: "Gibibytes (2^30 bytes)"
    GiB: "Gibibytes (2^30 bytes)"
    TB: "Tebibytes (2^40 bytes)"
    TiB: "Tebibytes (2^40 bytes)"
}}

type sbcl-mem-size = [size: int (unit: string@$SBCL_SIZE_UNITS)?]

# Low-level SBCL C runtime startup switches processed before toplevel options.
type sbcl-runtime-flags = (
    --core: path                                                            # Run using specified Lisp core image file
    --dynamic-space-size: sbcl-mem-size                                     # Size of reserved dynamic heap space (default MB)
    --control-stack-size: sbcl-mem-size                                     # Per-thread control stack size (default MB)
    --tls-limit: int                                                        # Maximum number of thread-local special bindings
    --[no-]merge-core-pages                                                 # Let the OS merge identical core pages or not
    --noinform                                                              # Suppress startup banner and informational notices
    --disable-ldb                                                           # Disable low-level C lossage debugger (LDB)
    --lose-on-corruption                                                    # Abort immediately on serious runtime corruption
    --debug-environment                                                     # Print argv and environment diagnostics at startup
    --help                                                                  # Print SBCL command-line help and exit
    --version                                                               # Print SBCL version and exit
    --end-runtime-options                                                   # End C runtime options and pass rest to Lisp
)

# Common Lisp toplevel initialization and evaluation options in toplevel.lisp.
type sbcl-toplevel-flags = (
    (
        --sysinit: path                                                     # Load specified system-wide init file
        | --no-sysinit                                                      # Skip loading default system-wide sbclrc file
    )?
    (
        --userinit: path                                                    # Load specified user init file
        | --no-userinit                                                     # Skip loading user ~/.sbclrc init file
    )?
    --eval*: string                                                         # Evaluate Common Lisp form in sequence
    --load*: path                                                           # Load Common Lisp source or FASL file in sequence
    --noprint                                                               # Suppress printing prompt and toplevel results
    --disable-debugger                                                      # Call sb-ext:disable-debugger during startup
    --quit                                                                  # Terminate SBCL after processing --eval/--load
    --non-interactive                                                       # Implies --disable-debugger and --quit
)

# Start Steel Bank Common Lisp REPL or batch evaluation session.
@example "Execute a Lisp script" "sbcl --script <path_to_script_lisp>"
export extern sbcl [
    ...sbcl-runtime-flags
    ...sbcl-toplevel-flags
    --script?: (script: path, --, ...args: string)                          # Run file (or stdin) non-interactively as a script; the rest go to *posix-argv*
    --end-toplevel-options?: (--, ...args: string)                          # Pass all remaining arguments to *posix-argv*
    --
    ...args: string                                                         # User arguments placed in sb-ext:*posix-argv*
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
