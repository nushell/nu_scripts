# Completions for lfe, the Lisp Flavoured Erlang REPL and script runner.
#
# Modeled directly from lfe/bin/lfe, lfe/src/lfe_init.erl, and lfe/doc/src/lfe.1.md.
# Note: bin/lfe normalizes any `--flag` to `-flag`, so both single- and double-dash
# spellings are accepted for LFE and pass-through Erlang VM flags.

const LFE_PROMPTS = {
    classic: "Use classic '>' prompt instead of 'lfe>'"
    "~node": "Include distributed Erlang node name in prompt"
}

const LFE_REPLS = {
    lfe_shell: "Standard LFE interactive REPL (default)"
    shell: "Standard Erlang OTP shell"
}

const LFE_MODES = {
    interactive: "Load modules dynamically on demand (default)"
    embedded: "Preload all boot script modules without autoloading"
}

const LFE_SMP = {
    auto: "Enable SMP automatically when >1 logical processor exists"
    enable: "Force SMP scheduler support on"
    disable: "Disable SMP support"
}

const LFE_PROTO_DIST = {
    inet_tcp: "IPv4 TCP Erlang distribution (default)"
    inet_tls: "TLS-encrypted TCP Erlang distribution"
    inet6_tcp: "IPv6 TCP Erlang distribution"
}

const LFE_TIME_WARP = {
    no_time_warp: "Freeze monotonic clock frequency adjustments"
    single_time_warp: "Allow one monotonic time warp jump"
    multi_time_warp: "Full multi-time-warp monotonic mode"
}

const LFE_BREAK_MODES = {
    c: "Ctrl+C opens the BEAM break handler"
    d: "Disable the BEAM break handler"
    i: "Ignore break signals"
}

type lfe-sched-pair = [total: int (":" online: int)? | ":" online: int]

# LFE shell options and pass-through Erlang/OTP runtime switches.
type lfe-common-flags = (
    --help(-h -help)                                                        # Print LFE usage help and exit
    --nobanner(-nobanner)                                                   # Start LFE REPL without printing startup banner
    --eval(-e -eval --e -lfe_eval --lfe_eval -lfe-eval --lfe-eval)*: string # Evaluate LFE s-expression string
    --erl_eval(-erl_eval)*: string                                          # Evaluate raw Erlang expression during VM init
    --repl(-repl): string@$LFE_REPLS | string                               # Select REPL module to start (default lfe_shell)
    --prompt(-prompt)?: string@$LFE_PROMPTS | string                        # Override REPL prompt (omit value to hide prompt)
    -pa(--pa)*: directory                                                   # Prepend directory to Erlang/LFE code path
    -pz(--pz)*: directory                                                   # Append directory to Erlang/LFE code path
    -sname(--sname): string                                                 # Assign short name to distributed BEAM node
    -name(--name): string                                                   # Assign long FQDN name to distributed BEAM node
    -setcookie(--setcookie): string                                         # Set magic cookie for distributed Erlang node
    -cookie(--cookie): string                                               # Alias for -setcookie
    -nocookie(--nocookie)                                                   # Start node without a distribution cookie
    -remsh(--remsh): string                                                 # Connect remote LFE shell to target Erlang node
    -hidden(--hidden)                                                       # Start distributed node as hidden
    -detached(--detached)                                                   # Run BEAM VM detached from controlling terminal
    -noshell(--noshell)                                                     # Start BEAM VM without an interactive shell
    -noinput(--noinput)                                                     # Ensure BEAM VM never reads from standard input
    -heart(--heart)                                                         # Enable heartbeat monitoring of the Erlang runtime
    -mode(--mode): string@$LFE_MODES                                        # Select code-loading mode (interactive or embedded)
    -smp(--smp)?: string@$LFE_SMP                                           # Configure SMP runtime mode
    -config(--config)*: path                                                # Load OTP application configuration file (.config)
    -args_file(--args_file)*: path                                          # Read additional VM command-line flags from file
    -boot(--boot): path                                                     # Specify boot script file (.boot)
    -boot_var(--boot_var)*: (var: string, dir: directory)                   # Bind boot script path variable VAR to DIR
    -env(--env)*: (var: string@env, value: string)                          # Set host OS environment variable for BEAM VM
    -proto_dist(--proto_dist): string@$LFE_PROTO_DIST | string              # Select Erlang distribution transport protocol
    -epmd_port(--epmd_port): int                                            # Configure TCP port used to contact epmd
    -no_epmd(--no_epmd)                                                     # Do not start or contact epmd daemon
    -emu_args(--emu_args)                                                   # Print resolved BEAM emulator arguments for debug
    -s(--s)*: ...string                                                     # Call Erlang Module [Func [Args...]] at init
    -run(--run)*: ...string                                                 # Call Erlang Module [Func [Args...]] with strings
    +A: int                                                                 # Number of async I/O threads
    +B?: string@$LFE_BREAK_MODES                                            # Configure Ctrl+C break handler mode
    +c?: bool                                                               # Enable or disable OS time correction
    +C: string@$LFE_TIME_WARP                                               # Configure BEAM monotonic time warp mode
    +K: bool                                                                # Enable or disable kernel poll
    +P: int                                                                 # Maximum number of concurrent processes
    +Q: int                                                                 # Maximum number of concurrent ports
    +S: lfe-sched-pair                                                      # Total and online scheduler threads (Total:Online)
    +SP: lfe-sched-pair                                                     # Scheduler thread percentages (Total%:Online%)
    +pc: string@[latin1 unicode]                                            # Printable character range heuristic
    +W: string@[w i e]                                                      # Map error_logger warnings to warning/info/error
)

# Start the LFE interactive REPL, evaluate s-expressions, or run an LFE script.
@at-most-one [-sname -name]
@options-first
export extern lfe [
    ...lfe-common-flags
    -extra(--extra)?: (--, ...args: string)                                 # End VM flags and pass remaining words verbatim
    script?: path                                                           # LFE script file to execute
    --
    ...args: string                                                         # Script arguments
]
