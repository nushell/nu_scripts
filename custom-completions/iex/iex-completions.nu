# Completions for iex, Elixir's interactive shell.
#
# Modeled directly from Elixir bin/iex, bin/iex.bat, bin/elixir,
# lib/iex/lib/iex/config.ex, and lib/iex/lib/iex/server.ex.

const IEX_DBG_BACKENDS = {
    pry: "Set Kernel.dbg/2 backend to interactive IEx.pry/0"
}

# Discover OTP application names in the current Mix/Elixir workspace.
@refresh --watch [mix.exs mix.lock apps]
def iex-apps []: nothing -> table<value: string, description: string> {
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

# IEx-specific flags plus all Elixir VM, distribution, and release switches.
type iex-flags = (
    --dot-iex: path                                                         # Evaluate FILE line by line to set up IEx session
    --dbg: string@$IEX_DBG_BACKENDS                                         # Set backend for Kernel.dbg/2 (pry)
    --remsh: string                                                         # Connect to a remote node using a remote shell
    +iex                                                                    # Explicitly enable IEx interactive shell mode
    --eval(-e)*: string                                                     # Evaluate the given Elixir expression on startup
    -r*: path                                                               # Require given files or glob patterns before session
    -pr*: path                                                              # Require given files or glob patterns in parallel
    -pa*: directory                                                         # Prepend directory to Erlang code path
    -pz*: directory                                                         # Append directory to Erlang code path
    --app*: string@iex-apps | string                                        # Start the given OTP app and its dependencies
    --[no-]color                                                            # Enable or disable ANSI terminal coloring
    --erl*: string                                                          # Raw switches passed down to the Erlang runtime
    --logger-otp-reports: bool                                              # Enable or disable OTP logger report forwarding
    --logger-sasl-reports: bool                                             # Enable or disable SASL logger report forwarding
    --no-halt                                                               # Do not halt the Erlang VM after execution
    --cookie: string                                                        # Set magic cookie for this distributed node
    --hidden                                                                # Start as a hidden distributed node
    --name: string                                                          # Assign a long FQDN name to the distributed node
    --sname: string                                                         # Assign a short name to the distributed node
    --rpc-eval*: (node: string, expr: string)                               # Evaluate Elixir command on a remote node
    --boot: path                                                            # Use the given FILE.boot to start the system
    --boot-var*: (var: string, value: directory | string)                   # Expand $VAR to VALUE inside FILE.boot
    --erl-config*: path                                                     # Load Erlang configuration from FILE.config
    --pipe-to: (pipedir: path, logdir: directory)                           # Run detached via run_erl with PIPEDIR and LOGDIR
    --vm-args: path                                                         # Pass file contents as VM arguments (-args_file)
    --detached                                                              # Start the Erlang VM detached from console
    --werl                                                                  # Use Windows GUI console emulator (werl)
)

# Start Interactive Elixir (IEx), evaluate a script, or run a command such as mix via -S.
@at-most-one [--name --sname]
@options-first
@example "Start a session that remembers history" 'iex --erl "-kernel shell_history enabled"'
@example "Start and load Mix project files" "iex -S mix"
export extern iex [
    ...iex-flags
    -S: ...string@command                                                   # Find and execute given script on PATH inside IEx
    script?: path                                                           # Elixir script (.exs) to evaluate before prompt
    --
    ...args: string                                                         # Arguments passed down to the executed code
]

# Print standalone Elixir/IEx version or usage help.
export extern iex [
    (
        --version(-v)                                                       # Print Erlang/OTP and Elixir versions and exit
        | --short-version                                                   # Print Elixir version number only and exit
        | --help(-h)                                                        # Print IEx usage help message and exit
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
