# Completions for janet, the Janet functional/imperative language VM and REPL.
#
# Modeled directly from janet/janet.1 and janet/src/mainclient/shell.c.

const JANET_LINT_LEVELS = {
    ":none": "Suppress all compiler lint messages"
    ":relaxed": "Permissive linting (fewer warnings)"
    ":normal": "Default compiler lint threshold"
    ":strict": "Report all strict compiler lint diagnostics"
    none: "Suppress all compiler lint messages"
    relaxed: "Permissive linting (fewer warnings)"
    normal: "Default compiler lint threshold"
    strict: "Report all strict compiler lint diagnostics"
}

const JANET_BUNDLE_HOOKS = {
    install: "Run bundle install lifecycle hook"
    uninstall: "Run bundle uninstall lifecycle hook"
    clean: "Run bundle clean lifecycle hook"
    build: "Run bundle build lifecycle hook"
    check: "Run bundle test/check lifecycle hook"
}

# Shared flags accepted before script execution, REPL startup, or short-fn modes.
type janet-common-flags = (
    -h                                                                      # Show Janet usage text and exit
    -v                                                                      # Show Janet version and exit
    -s                                                                      # Read raw stdin without built-in line editor
    -e*: string                                                             # Evaluate Janet source code string in order
    -d                                                                      # Enable debugger on errors and debug signals
    -r                                                                      # Enter interactive REPL after executing sources
    -R                                                                      # Skip loading user JANET_PROFILE in REPL
    -p                                                                      # Persistent mode: keep executing after file errors
    -q                                                                      # Hide startup logo banner in REPL
    -k                                                                      # Compile script only to check for errors (lint)
    -m: directory                                                           # Override :syspath directory for system modules
    -c: (source: path, output: path)                                        # Precompile Janet module into .jimage binary file
    -i                                                                      # Treat script file argument as precompiled .jimage
    (
        -n                                                                  # Disable ANSI color output in REPL and errors
        | -N                                                                # Force-enable ANSI color output in REPL
    )?
    -l*: path | string                                                      # Import Janet module before running script or REPL
    -w: string@$JANET_LINT_LEVELS | int                                     # Set compiler warning lint threshold
    -x: string@$JANET_LINT_LEVELS | int                                     # Set compiler error lint threshold
    -b: directory                                                           # Install a Janet bundle from directory
    -B: string                                                              # Reinstall an installed bundle by name
    -u: string                                                              # Uninstall an installed bundle by name
    -U                                                                      # Reinstall all installed bundles
    -P                                                                      # Prune all orphaned bundles
    -L                                                                      # List all installed Janet bundles
    -z: ...string@$JANET_BUNDLE_HOOKS                                       # Execute lifecycle hooks from local ./bundle module
)

# Run the Janet bytecode VM, interactive REPL, or a Janet script with arguments.
@options-first
export extern janet [
    ...janet-common-flags
    -E: (code: string, --, ...arguments: string)                            # Evaluate short-fn expression with the remaining words
    -t: (module: string, --, ...arguments: string)                          # Run module main with the remaining words
    script?: path                                                           # Janet script (.janet) or image (.jimage) to run
    ...args: string                                                         # Arguments passed to (dyn :args) / main
]
