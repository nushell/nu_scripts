# Completions for elixir, the Elixir script runner, VM launcher, and CLI compiler.
#
# Modeled directly from Elixir bin/elixir, bin/elixir.bat, bin/elixirc,
# and lib/elixir/src/elixir_config.erl.

const ELIXIR_PROFILES = {
    time: "Profile module compilation times"
}

# Discover OTP application names in the current Mix/Elixir workspace.
@refresh --watch [mix.exs mix.lock apps]
def elixir-apps []: nothing -> table<value: string, description: string> {
    try {
        let umbrella = (
            glob "apps/*/mix.exs"
            | each {|p| {value: ($p | path dirname | path basename), description: "Umbrella application"} }
        )
        let root = (
            if ("mix.exs" | path exists) {
                open --raw mix.exs
                | parse --regex 'app:\s*:(?<value>[a-zA-Z0-9_]+)'
                | each {|r| {value: $r.value, description: "Project application"} }
            } else { [] }
        )
        let locked = (
            if ("mix.lock" | path exists) {
                open --raw mix.lock
                | parse --regex '(?m)^\s*"(?<value>[\w-]+)":'
                | each {|r| {value: $r.value, description: "Locked dependency application"} }
            } else { [] }
        )
        ($root ++ $umbrella ++ $locked) | uniq-by value
    } catch { [] }
}

# General, Erlang VM, node distribution, and release options parsed by bin/elixir.
type elixir-vm-flags = (
    --eval(-e)*: string                                                     # Evaluate the given Elixir code string
    -r*: path                                                               # Require given files or glob patterns before running
    -pr*: path                                                              # Require given files or glob patterns in parallel
    -pa*: directory                                                         # Prepend directory to Erlang code path
    -pz*: directory                                                         # Append directory to Erlang code path
    --app*: string@elixir-apps | string                                     # Start the given OTP app and its dependencies
    --[no-]color                                                            # Enable or disable ANSI terminal coloring
    --erl*: string                                                          # Raw switches passed down to the Erlang runtime
    --logger-otp-reports: bool                                              # Enable or disable OTP logger report forwarding
    --logger-sasl-reports: bool                                             # Enable or disable SASL logger report forwarding
    --no-halt                                                               # Do not halt the Erlang VM after execution
    --cookie: string                                                        # Set magic cookie for this distributed node
    --hidden                                                                # Start as a hidden distributed node
    --name: string                                                          # Assign a long FQDN name to the distributed node
    --sname: string                                                         # Assign a short name to the distributed node
    --remsh: string                                                         # Connect to a remote node shell
    --rpc-eval*: (node: string, expr: string)                               # Evaluate Elixir command on a remote node
    --boot: path                                                            # Use the given FILE.boot to start the system
    --boot-var*: (var: string, value: directory | string)                   # Expand $VAR to VALUE inside FILE.boot
    --erl-config*: path                                                     # Load Erlang configuration from FILE.config
    --pipe-to: (pipedir: path, logdir: directory)                           # Run detached via run_erl with PIPEDIR and LOGDIR
    --vm-args: path                                                         # Pass file contents as VM arguments (-args_file)
    --detached                                                              # Start the Erlang VM detached from console
    --werl                                                                  # Use Windows GUI console emulator (werl)
)

# Run an Elixir script, evaluate expressions, or delegate via -S to a PATH script.
@at-most-one [--name --sname]
@options-first
@example "Run an Elixir file" "elixir <path_to_file>"
@example "Evaluate Elixir code by passing it as an argument" 'elixir -e "<code>"'
export extern elixir [
    ...elixir-vm-flags
    -S: ...string@command                                                   # Find and execute given script on PATH with args
    script?: path                                                           # Elixir script (.exs) to execute
    --
    ...args: string                                                         # Arguments passed down to the executed script
]

# Print standalone Elixir/OTP version or usage help.
export extern elixir [
    (
        --version(-v)                                                       # Print Erlang/OTP and Elixir versions and exit
        | --short-version                                                   # Print Elixir version number only and exit
        | --help(-h)                                                        # Print usage help message and exit
    )
]

# Run Elixir in +elixirc batch compiler mode.
@at-most-one [--name --sname]
export extern elixir [
    ...elixir-vm-flags
    (+elixirc)
]

# Compiler switches accepted when +elixirc is active.
export extern "elixir +elixirc" [
    -o: directory                                                           # Output directory for compiled .beam files
    --ignore-module-conflict                                                # Suppress warnings when redefining loaded modules
    --no-debug-info                                                         # Omit debug_info chunk from compiled BEAM modules
    --no-docs                                                               # Omit documentation chunk from compiled modules
    --profile: string@$ELIXIR_PROFILES                                      # Profile time spent compiling modules
    --verbose                                                               # Print compilation status for each file
    --warnings-as-errors                                                    # Treat compilation warnings as fatal errors
    --
    ...files: path                                                          # Elixir source files (.ex) to compile
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
