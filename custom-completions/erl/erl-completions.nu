# Completions for erl, the Erlang/OTP runtime system launcher and BEAM emulator.
#
# Modeled directly from OTP erts/etc/common/erlexec.c, erts/doc/references/erl_cmd.md,
# and erts/doc/references/erts_alloc.md. Workspace providers discover local .beam/.erl
# modules, .config files, and .boot scripts in pure Nushell without running erl.

const ERL_MODES = {
    interactive: "Auto-load modules on first reference (default)"
    embedded: "Do not auto-load modules; preload via boot script"
    minimal: "Minimal code-server startup mode"
}

const ERL_EMU_FLAVORS = {
    jit: "BeamAsm JIT native-code emulator flavor"
    emu: "Bytecode interpreter emulator flavor"
    smp: "Alias for the default SMP emulator flavor"
}

const ERL_EMU_TYPES = {
    opt: "Optimized production emulator"
    debug: "Debug-instrumented emulator"
    lcnt: "Lock-counter instrumented emulator"
    valgrind: "Valgrind-aware emulator build"
    asan: "AddressSanitizer instrumented emulator"
    gcov: "Code-coverage instrumented emulator"
    gprof: "gprof-instrumented emulator"
    frmptr: "Frame-pointer enabled emulator"
}

const ERL_SMP_MODES = {
    auto: "Enable SMP automatically when logical processors > 1"
    enable: "Force-enable SMP runtime support"
    disable: "Legacy unsupported value (use +S 1 instead)"
}

const ERL_PROTO_DIST = {
    inet_tcp: "TCP over IPv4 Erlang distribution (default)"
    inet_tls: "TLS/SSL encrypted Erlang distribution"
    inet6_tcp: "TCP over IPv6 Erlang distribution"
}

const ERL_LOADERS = {
    efile: "Load BEAM modules from the local filesystem (default)"
    inet: "Load BEAM modules from a remote erl_boot_server"
}

const ERL_FEATURES = {
    all: "All configurable OTP language features"
    maybe_expr: "EEP-49 value-based error handling (maybe ... end)"
    comprehension_term: "EEP-65 map and tuple comprehensions"
}

const ERL_TIME_WARP = {
    no_time_warp: "Freeze monotonic clock offset at startup"
    single_time_warp: "Allow at most one monotonic clock warp"
    multi_time_warp: "Full dynamic multi-time-warp mode (default)"
}

const ERL_BREAK_MODES = {
    c: "Ctrl-C interrupts the current shell instead of break menu"
    d: "Disable the emulator break handler"
    i: "Ignore all break signals"
}

const ERL_UNICODE_WARN = {
    w: "Log warning to error_logger on invalid UTF-8 filenames"
    i: "Silently ignore invalid UTF-8 filenames"
    e: "Return error when encountering invalid UTF-8 filenames"
}

const ERL_HMQD = {
    on_heap: "Store process message queue data on heap (default)"
    off_heap: "Store process message queue data off-heap"
}

const ERL_JPCOVER = {
    true: "Enable line execution counters (same as line_counters)"
    false: "Disable JIT coverage instrumentation (default)"
    function: "Track which functions have been executed"
    function_counters: "Count number of executions per function"
    line: "Track which executable source lines have run"
    line_counters: "Count number of executions per source line"
}

const ERL_JPPERF = {
    true: "Enable both perf symbol map and line dump"
    false: "Disable Linux perf profiler integration (default)"
    dump: "Emit detailed line info for perf annotate"
    map: "Emit module address map and enable frame pointers"
    fp: "Enable frame pointers independently of map"
    no_fp: "Disable frame pointers added by map"
}

const ERL_PC_RANGE = {
    latin1: "Treat only ISO-Latin-1 codepoints as printable (default)"
    unicode: "Treat all printable Unicode characters as strings"
}

const ERL_BIND_TYPES = {
    u: "Leave schedulers unbound (default)"
    ns: "No spread; bind schedulers close in hardware"
    ts: "Thread spread across hardware threads per core"
    ps: "Processor spread across physical chips and threads"
    s: "Spread schedulers across hardware as much as possible"
    nnts: "Thread spread confined to one NUMA node at a time"
    nnps: "Processor spread confined to one NUMA node at a time"
    tnnps: "Thread spread across NUMA, processor spread within node"
    db: "Default scheduler bind strategy (tnnps)"
}

const ERL_BUSY_WAIT = {
    none: "Disable scheduler busy waiting before sleep"
    very_short: "Very short scheduler busy-wait threshold"
    short: "Short scheduler busy-wait threshold"
    medium: "Medium scheduler busy-wait threshold (default)"
    long: "Long scheduler busy-wait threshold"
    very_long: "Very long scheduler busy-wait threshold"
}

const ERL_WAKE_CLEANUP = {
    very_eager: "Wake idle schedulers very eagerly for cleanup"
    eager: "Wake idle schedulers eagerly for cleanup"
    medium: "Medium scheduler wake cleanup threshold (default)"
    lazy: "Wake idle schedulers lazily for cleanup"
    very_lazy: "Wake idle schedulers very lazily for cleanup"
}

const ERL_WAKE_STRATEGY = {
    default: "Modern R16+ scheduler wakeup strategy"
    legacy: "Legacy OTP R13-R15 scheduler wakeup strategy"
}

const ERL_WAKE_THRESH = {
    very_low: "Wake sleeping schedulers at very low run-queue load"
    low: "Wake sleeping schedulers at low run-queue load"
    medium: "Medium scheduler wakeup threshold (default)"
    high: "Wake sleeping schedulers at high run-queue load"
    very_high: "Wake sleeping schedulers at very high run-queue load"
}

const ERL_WARN_MAP = {
    w: "Map error_logger warnings to warning reports (default)"
    i: "Map error_logger warnings to info reports"
    e: "Map error_logger warnings to error reports"
}

const ERL_ALLOC_STRATEGIES = {
    bf: "Best fit (balanced binary search tree)"
    aobf: "Address-order best fit"
    aoff: "Address-order first fit"
    aoffcbf: "Address-order first-fit carrier, best-fit block"
    aoffcaobf: "Address-order first-fit carrier, addr-order best-fit"
    ageffcaoff: "Age-order first-fit carrier, address-order first-fit"
    ageffcbf: "Age-order first-fit carrier, best-fit block"
    ageffcaobf: "Age-order first-fit carrier, address-order best-fit"
    gf: "Good fit (segregated free lists)"
    af: "A fit (single free-block check, temp_alloc only)"
}

const ERL_CARRIER_POOLS = {
    B: "Carrier pool associated with binary_alloc"
    D: "Carrier pool associated with std_alloc"
    E: "Carrier pool associated with ets_alloc"
    F: "Carrier pool associated with fix_alloc"
    H: "Carrier pool associated with eheap_alloc"
    L: "Carrier pool associated with ll_alloc"
    R: "Carrier pool associated with driver_alloc"
    S: "Carrier pool associated with sl_alloc"
    "@": "Shared system-wide carrier pool"
    ":": "Allocator's own associated carrier pool"
}

# The allocators a `+M<S><P>` flag sets a parameter of: one by its letter, or `u` for all of alloc_util's.
const ERL_ALLOCATORS = {
    u: "Every alloc_util allocator"
    B: "binary_alloc"
    D: "std_alloc"
    E: "ets_alloc"
    F: "fix_alloc"
    H: "eheap_alloc"
    I: "literal_alloc"
    L: "ll_alloc"
    R: "driver_alloc"
    S: "sl_alloc"
    T: "temp_alloc"
    Z: "test_alloc"
}

const ERL_ACUL_DE = {
    de: "Recommended default non-zero utilization limit"
}

const ERL_MEA = {
    min: "Disable all disableable memory allocators"
    max: "Enable all memory allocators (default)"
    config: "Apply default configured allocator settings"
    r9c: "OTP R9C allocator compatibility preset"
    r10b: "OTP R10B allocator compatibility preset"
    r11b: "OTP R11B allocator compatibility preset"
}

const ERL_MLPM = {
    all: "Lock all runtime memory mappings into physical RAM"
    no: "Do not lock physical memory mappings (default)"
}

const ERL_MMLP = {
    on: "Enable huge/large pages for super carrier segments"
    off: "Disable huge/large pages (default)"
}

const ERL_INFINITY = {
    infinity: "Wait indefinitely without timing out"
}

const ERL_DAI_MAX = {
    max: "One dirty allocator instance per dirty CPU scheduler"
}

# Local BEAM and Erlang source modules in the workspace.
@refresh --watch [ebin _build src apps lib]
def erl-beam-modules []: nothing -> table<value: string, description: string> {
    try {
        let beams = (
            (glob "ebin/*.beam") ++ (glob "_build/**/ebin/*.beam")
            | each {|p| {value: ($p | path parse | get stem), description: "Compiled BEAM module"} }
        )
        let srcs = (
            (glob "src/*.erl") ++ (glob "apps/*/src/*.erl") ++ (glob "lib/*/src/*.erl")
            | each {|p| {value: ($p | path parse | get stem), description: "Workspace Erlang module"} }
        )
        ($beams ++ $srcs) | uniq-by value
    } catch { [] }
}

# Erlang .config files in the workspace (stripped of .config as erl -config expects).
@refresh --watch [config]
def erl-config-files []: nothing -> table<value: string, description: string> {
    try {
        (glob "*.config") ++ (glob "config/*.config")
        | where {|p| not (($p | path basename) in ["rebar.config" "relx.config"]) }
        | each {|p|
            let rel = ($p | path relative-to $env.PWD)
            let stem = ($rel | str replace --regex '\.config$' '')
            {value: $stem, description: "OTP application config"}
        }
        | uniq-by value
    } catch { [] }
}

# OTP boot scripts (.boot) in the workspace plus standard ERTS boot scripts.
@refresh --watch [bin releases _build]
def erl-boot-files []: nothing -> table<value: string, description: string> {
    let builtin = [
        {value: "start", description: "Default OTP system boot script"}
        {value: "start_clean", description: "Boot kernel and stdlib only"}
        {value: "start_sasl", description: "Boot kernel, stdlib, and SASL"}
        {value: "no_dot_erlang", description: "Boot clean without loading ~/.erlang"}
    ]
    let local = try {
        (glob "*.boot") ++ (glob "bin/*.boot") ++ (glob "releases/**/*.boot") ++ (glob "_build/**/*.boot")
        | each {|p|
            let rel = ($p | path relative-to $env.PWD)
            let stem = ($rel | str replace --regex '\.boot$' '')
            {value: $stem, description: "Local release boot script"}
        }
    } catch { [] }
    ($builtin ++ $local) | uniq-by value
}

# Scheduler total:online count or percentage pair (e.g. 4:2, 8, :2).
type erl-sched-pair = [total: int (":" online: int)? | ":" online: int]
type erl-config-arg = string@erl-config-files | path
type erl-compile-arg = string@erl-beam-modules | path

# Single-dash init, kernel, distribution, code-path, and runtime flags.
type erl-init-flags = (
    -sname: string                                                          # Start distributed node with short name
    -name: string                                                           # Start distributed node with FQDN long name
    -setcookie*: (cookie_or_node: string, cookie?: string)                  # Set magic cookie for this node or a target node
    -cookie: string                                                         # Obsolete alias for -setcookie
    -nocookie                                                               # Isolate node without reading ~/.erlang.cookie
    -pa*: ...directory                                                      # Prepend directories to the code server path
    -pz*: ...directory                                                      # Append directories to the code server path
    -path*: ...directory                                                    # Replace boot script code paths
    -eval*: string                                                          # Evaluate an Erlang expression during init
    -s*: (mod: string@erl-beam-modules | string, func?: string, ...args: string)   # Call Mod:Func([AtomArgs]) during init
    -run*: (mod: string@erl-beam-modules | string, func?: string, ...args: string) # Call Mod:Func([StringArgs]) during init
    -noshell                                                                # Start runtime without an interactive shell
    -noinput                                                                # Never read standard input (implies -noshell)
    -detached                                                               # Start runtime detached from controlling console
    -nohup                                                                  # Ignore SIGHUP while running
    -keep_window                                                            # Keep console window open after exit (Windows)
    -heart                                                                  # Start heartbeat monitoring of the runtime
    -hidden                                                                 # Connect as a hidden distributed node
    -async_shell_start                                                      # Start shell in parallel with system boot
    -oldshell                                                               # Use legacy Erlang line-oriented shell
    -code_path_cache                                                        # Enable code server path cache
    -nostick                                                                # Disable sticky code directories
    -init_debug                                                             # Print init boot-script debug messages
    -instr                                                                  # Select instrumented runtime emulator
    -config*: ...erl-config-arg                                             # Load application .config files
    -configfd*: ...int                                                      # Read application config from file descriptors
    -args_file*: path                                                       # Read additional CLI arguments from file
    -boot: string@erl-boot-files | path                                     # Specify boot script (.boot) to start system
    -boot_var*: (var: string, dir: directory)                               # Expand boot script path variable $Var to Dir
    -env*: (var: string@env, val: string)                                   # Set host OS environment variable for runtime
    -epmd: path                                                             # Specify path to the epmd daemon executable
    -epmd_module: string@erl-beam-modules | string                          # Override epmd client callback module
    -erl_epmd_port: int                                                     # Deprecated listen port for erl_epmd
    -epmd_port: int                                                         # Set port number used to communicate with epmd
    -start_epmd: bool                                                       # Whether to auto-start epmd for distributed node
    -no_epmd                                                                # Disable epmd completely (requires -proto_dist)
    -dist_listen: bool                                                      # Listen for incoming distribution connections
    -connect_all: bool                                                      # Deprecated full-mesh auto-connect toggle
    -proto_dist: string@$ERL_PROTO_DIST | string                            # Protocol module for Erlang distribution
    -remsh: string                                                          # Connect remote interactive shell to Node
    -rsh: string@command                                                    # Remote shell program for starting slave nodes
    -hosts: ...string                                                       # IPv4 addresses of Erlang boot servers
    -id: string                                                             # Specify identity of the Erlang runtime system
    -loader: string@$ERL_LOADERS | string                                   # Module loading method for erl_prim_loader
    -shutdown_time: int | string@$ERL_INFINITY                              # Max ms allowed for application shutdown
    -mode: string@$ERL_MODES                                                # Code loading mode (interactive or embedded)
    -smp?: string@$ERL_SMP_MODES                                            # Configure SMP emulator support
    -smpenable                                                              # Force-enable SMP support
    -smpauto                                                                # Auto-configure SMP support
    -smpdisable                                                             # Legacy flag (unsupported; use +S 1)
    -emu_type: string@$ERL_EMU_TYPES | string                               # Start emulator build of a specific type
    -emu_flavor: string@$ERL_EMU_FLAVORS                                    # Start emulator of a specific flavor (jit/emu)
    -emu_args                                                               # Print resolved emulator arguments for debugging
    -emu_args_exit                                                          # Print emulator arguments one per line and exit
    -emu_name_exit                                                          # Print resolved emulator binary name and exit
    -emu_qouted_cmd_exit                                                    # Print quoted emulator command line and exit
    -enable-feature*: string@$ERL_FEATURES | string                         # Enable an OTP feature in the runtime
    -disable-feature*: string@$ERL_FEATURES | string                        # Disable a non-permanent OTP feature at runtime
    -compile: ...erl-compile-arg                                            # Batch-compile modules and terminate
    -make                                                                   # Run make:all() in working directory and exit
    -man: string@erl-beam-modules | string                                  # Display Unix manual page for an Erlang module
    -version                                                                # Print emulator version and exit
    -kernel*: (par: string, val: string)                                    # Set kernel application configuration parameter
    -stdlib*: (par: string, val: string)                                    # Set stdlib application configuration parameter
    -sasl*: (par: string, val: string)                                      # Set sasl application configuration parameter
    -ssl*: (par: string, val: string)                                       # Set ssl application configuration parameter
    -mnesia*: (par: string, val: string)                                    # Set mnesia application configuration parameter
    -os_mon*: (par: string, val: string)                                    # Set os_mon application configuration parameter
    -inets*: (par: string, val: string)                                     # Set inets application configuration parameter
)

# BEAM virtual machine + emulator, scheduler, process, JIT, I/O, and misc flags.
type erl-emu-flags = (
    +a: int                                                                 # Suggested stack size (kilowords) for async pool
    +a<size>: int                                                           # Suggested stack size (kilowords) for async pool
    +A: int                                                                 # Number of threads in async driver thread pool
    +A<threads>: int                                                        # Number of threads in async driver thread pool
    +B?: string@$ERL_BREAK_MODES                                            # Configure Ctrl-C / break signal handler mode
    +B<mode>: string@$ERL_BREAK_MODES                                       # Configure Ctrl-C / break signal handler mode
    +c?: bool                                                               # Enable or disable OS time correction
    +C: string@$ERL_TIME_WARP                                               # Set monotonic clock time-warp mode
    +C<mode>: string@$ERL_TIME_WARP                                         # Set monotonic clock time-warp mode
    +d                                                                      # Produce only core dump without erl_crash.dump
    +dcg: int                                                               # Limit decentralized ETS counter groups
    +Dip: bool                                                              # Internal distribution port flag
    +e: int                                                                 # Sizing hint for named ETS table lookup index
    +ec                                                                     # Force compressed option on all ETS tables
    +fnl                                                                    # Interpret filenames as ISO-Latin-1
    +fnu                                                                    # Interpret filenames as UTF-8
    +fnu<warn>: string@$ERL_UNICODE_WARN                                    # UTF-8 filenames with invalid-encoding policy
    +fna                                                                    # Select filename encoding from OS locale
    +fna<warn>: string@$ERL_UNICODE_WARN                                    # Locale filename encoding with warning policy
    +fni                                                                    # Ignore invalid filename encoding warnings
    +fnia                                                                   # Locale filename encoding ignoring bad names
    +h: string                                                              # Legacy heap size configuration option
    +hms: int                                                               # Default initial process heap size in words
    +hmbs: int                                                              # Default process binary virtual heap size
    +hpds: int                                                              # Default initial process dictionary size
    +hmax: int                                                              # Default maximum process heap size in words
    +hmaxk: bool                                                            # Kill processes reaching max heap size
    +hmaxel: bool                                                           # Log error_logger report on max heap size
    +hmaxib: bool                                                           # Include shared off-heap binaries in hmax
    +hmqd: string@$ERL_HMQD                                                 # Default process message_queue_data mode
    +IOp: int                                                               # Number of I/O pollsets to create
    +IOt: int                                                               # Number of I/O poll threads (1..1024)
    +IOPp: int                                                              # I/O pollsets as percentage of poll threads
    +IOPt: int                                                              # I/O poll threads as percentage of schedulers
    +IOs: bool                                                              # Enable scheduler thread I/O poll optimization
    +JMsingle: bool                                                         # Use single-mapped RWX memory for JIT code
    +JPcover: string@$ERL_JPCOVER                                           # Configure BeamAsm JIT coverage instrumentation
    +JPperf*: string@$ERL_JPPERF                                            # Configure Linux perf support for BeamAsm JIT
    +JPperfdirectory: directory                                             # Directory for JIT perf map and dump files
    +K: bool                                                                # Legacy kernel-poll toggle (always on in modern)
    +l                                                                      # Enable auto-load tracing output
    +L                                                                      # Omit source filenames and line numbers on load
    +pad: bool                                                              # Default async_dist flag for spawned processes
    +pc: string@$ERL_PC_RANGE                                               # Printable character range for string heuristics
    +P: int                                                                 # Max simultaneously existing processes
    +P<procs>: int                                                          # Max simultaneously existing processes
    +Q: int                                                                 # Max simultaneously existing ports
    +Q<ports>: int                                                          # Max simultaneously existing ports
    +r                                                                      # Force ETS memory blocks to move on realloc
    +rg: int                                                                # Limit read-optimized RWLock reader groups
    +R: int                                                                 # Backward-compatible distribution release level
    +S*: erl-sched-pair                                                     # Normal scheduler threads (Total:Online)
    +S<sched>*: erl-sched-pair                                              # Normal scheduler threads (Total:Online)
    +SP*: erl-sched-pair                                                    # Normal schedulers as percentages (Total:Online)
    +SP<sched>*: erl-sched-pair                                             # Normal schedulers as percentages (Total:Online)
    +SDcpu*: erl-sched-pair                                                 # Dirty CPU scheduler threads (Total:Online)
    +SDPcpu*: erl-sched-pair                                                # Dirty CPU schedulers as percentages
    +SDio: int                                                              # Number of dirty I/O scheduler threads
    +sbt: string@$ERL_BIND_TYPES                                            # Bind schedulers to logical processors (strict)
    +sbt<bind>: string@$ERL_BIND_TYPES                                      # Bind schedulers to logical processors (strict)
    +stbt: string@$ERL_BIND_TYPES                                           # Try binding schedulers (ignore bind errors)
    +sbwt: string@$ERL_BUSY_WAIT                                            # Normal scheduler busy-wait threshold
    +sbwtdcpu: string@$ERL_BUSY_WAIT                                        # Dirty CPU scheduler busy-wait threshold
    +sbwtdio: string@$ERL_BUSY_WAIT                                         # Dirty I/O scheduler busy-wait threshold
    +scl: bool                                                              # Enable scheduler compaction of load
    +sct: string                                                            # Define custom CPU and NUMA topology
    +secio: bool                                                            # Eager check I/O scheduling toggle
    +sfwi: int                                                              # Forced scheduler wakeup scan interval in ms
    +spp: bool                                                              # Default scheduler port parallelism hint
    +sss: int                                                               # Normal scheduler stack size in kilowords
    +sssdcpu: int                                                           # Dirty CPU scheduler stack size in kilowords
    +sssdio: int                                                            # Dirty I/O scheduler stack size in kilowords
    +ssrct                                                                  # Skip reading host CPU topology at startup
    +sub: bool                                                              # Enable scheduler utilization load balancing
    +swct: string@$ERL_WAKE_CLEANUP                                         # Scheduler wake cleanup eagerness threshold
    +sws: string@$ERL_WAKE_STRATEGY                                         # Scheduler wakeup strategy
    +swt: string@$ERL_WAKE_THRESH                                           # Normal scheduler wakeup threshold
    +swtdcpu: string@$ERL_WAKE_THRESH                                       # Dirty CPU scheduler wakeup threshold
    +swtdio: string@$ERL_WAKE_THRESH                                        # Dirty I/O scheduler wakeup threshold
    +t: int                                                                 # Maximum number of atoms in the atom table
    +T: int                                                                 # Enable modified timing level (0..9)
    +T<level>: int                                                          # Enable modified timing level (0..9)
    +v                                                                      # Verbose debug-emulator system logging
    +vs                                                                     # Debug-emulator DEBUG_SYSTEM logging
    +vg                                                                     # Debug-emulator DEBUG_PRIVATE_GC logging
    +vM                                                                     # Debug-emulator DEBUG_MEMORY logging
    +va                                                                     # Debug-emulator DEBUG_ALLOCATION logging
    +vt                                                                     # Debug-emulator DEBUG_THREADS logging
    +vp                                                                     # Debug-emulator DEBUG_PROCESSES logging
    +vm                                                                     # Debug-emulator DEBUG_MESSAGES logging
    +vc                                                                     # Debug-emulator DEBUG_SHCOPY logging
    +V                                                                      # Print BEAM emulator version and exit
    +w                                                                      # Enable terse emulator warning output
    +W: string@$ERL_WARN_MAP                                                # Map error_logger warnings to w, i, or e
    +W<level>: string@$ERL_WARN_MAP                                         # Map error_logger warnings to w, i, or e
    +zdbbl: int                                                             # Distribution buffer busy limit in KB
    +zdntgc: int | string@$ERL_INFINITY                                     # Delayed node-table GC linger time in seconds
    +zebwt: string                                                          # ETS busy-wait threshold tuning
    +zft: int | string@$ERL_INFINITY                                        # Flush timeout limit in milliseconds
    +zhft: int | string@$ERL_INFINITY                                       # Halt flush timeout limit in milliseconds
    +zosrl: int                                                             # Outstanding system requests limit
    +zmml: int                                                              # Maximum number of loaded modules
    +zmel: int                                                              # Maximum number of exported functions
)

# BEAM erts_alloc memory allocator flags (+M<S><P> <V>).
type erl-alloc-flags = (
    +Mea*: string@$ERL_MEA                                                  # Global allocator configuration preset
    +Mlpm*: string@$ERL_MLPM                                                # Lock physical memory mappings (all or no)
    +Mdai*: int | string@$ERL_DAI_MAX                                       # Number of dirty scheduler allocator instances
    +Mumadtn*: bool                                                         # Use MADV_DONTNEED instead of MADV_FREE on Unix
    +Mummc*: int                                                            # Max mseg_alloc carriers across alloc_util
    +Muycs*: int                                                            # sys_alloc carrier size multiple (KB)
    +Musac*: bool                                                           # Allow alloc_util fallback to sys_alloc carriers
    +Mim*: bool                                                             # Enable memory instrumentation map
    +Mis*: bool                                                             # Enable memory instrumentation status
    +MMamcbf*: int                                                          # mseg_alloc abs max cache bad fit (KB)
    +MMrmcbf*: int                                                          # mseg_alloc relative max cache bad fit (%)
    +MMmcs*: int                                                            # mseg_alloc max cached memory segments (0..30)
    +MMscs*: int                                                            # mseg_alloc super carrier size in MB
    +MMscrfsd*: int                                                         # Super carrier reserved free segment descriptors
    +MMsco*: bool                                                           # Restrict mseg_alloc strictly to super carrier
    +MMscrpm*: bool                                                         # Reserve physical memory for super carrier upfront
    +MMlp*: string@$ERL_MMLP                                                # Use large/huge pages for super carrier
    +MYe*: bool                                                             # Enable sys_alloc (always true)
    +MYm*: string                                                           # sys_alloc underlying malloc implementation
    +MYtp*: int                                                             # sys_alloc sbrk top pad size in KB
    +MYtt*: int                                                             # sys_alloc sbrk trim threshold in KB
    +MIscs*: int                                                            # literal_alloc super carrier size in MB
    +MXscs*: int                                                            # Executable code super carrier size in MB
    "+M<a: string@$ERL_ALLOCATORS>asbcst"*: int                             # Abs singleblock carrier shrink threshold (KB)
    "+M<a: string@$ERL_ALLOCATORS>as"*: string@$ERL_ALLOC_STRATEGIES        # Multiblock allocation strategy
    "+M<a: string@$ERL_ALLOCATORS>atags"*: bool                             # Attach instrumentation tag to allocated blocks
    "+M<a: string@$ERL_ALLOCATORS>acul"*: int | string@$ERL_ACUL_DE         # Abandon carrier utilization limit (% or de)
    "+M<a: string@$ERL_ALLOCATORS>acnl"*: int                               # Max abandoned carriers per instance
    "+M<a: string@$ERL_ALLOCATORS>acfml"*: int                              # Abandon carrier free block min limit (bytes)
    "+M<a: string@$ERL_ALLOCATORS>acful"*: int | string@$ERL_ACUL_DE        # Abandon carrier free utilization limit (% or de)
    "+M<a: string@$ERL_ALLOCATORS>cp"*: string@$ERL_CARRIER_POOLS           # Carrier migration pool
    "+M<a: string@$ERL_ALLOCATORS>e"*: bool                                 # Enable or disable allocator
    "+M<a: string@$ERL_ALLOCATORS>t"*: bool                                 # Enable thread-specific allocator instances
    "+M<a: string@$ERL_ALLOCATORS>lmbcs"*: int                              # Largest mseg multiblock carrier size (KB)
    "+M<a: string@$ERL_ALLOCATORS>mbcgs"*: int                              # Mseg multiblock carrier growth stages
    "+M<a: string@$ERL_ALLOCATORS>mbsd"*: int                               # Max block search depth for good-fit strategy
    "+M<a: string@$ERL_ALLOCATORS>mmbcs"*: int                              # Main multiblock carrier size (KB)
    "+M<a: string@$ERL_ALLOCATORS>mmmbc"*: int                              # Max mseg_alloc multiblock carriers
    "+M<a: string@$ERL_ALLOCATORS>mmsbc"*: int                              # Max mseg_alloc singleblock carriers
    "+M<a: string@$ERL_ALLOCATORS>msbclt"*: int                             # Mseg singleblock carrier largest threshold
    "+M<a: string@$ERL_ALLOCATORS>ramv"*: bool                              # Realloc always moves blocks
    "+M<a: string@$ERL_ALLOCATORS>rmbcmt"*: int                             # Relative multiblock carrier move threshold (%)
    "+M<a: string@$ERL_ALLOCATORS>rsbcmt"*: int                             # Relative singleblock carrier move threshold (%)
    "+M<a: string@$ERL_ALLOCATORS>rsbcst"*: int                             # Relative singleblock shrink threshold (%)
    "+M<a: string@$ERL_ALLOCATORS>sbct"*: int                               # Singleblock carrier threshold (KB)
    "+M<a: string@$ERL_ALLOCATORS>smbcs"*: int                              # Smallest mseg multiblock carrier size (KB)
)

# Start the Erlang/OTP runtime system and interactive shell.
@at-most-one [-sname -name]
@requires [-no_epmd] [-proto_dist]
@options-first
@example "Connect to a running Erlang node" "erl -remsh <nodename>@<hostname> -sname <custom_shortname> -hidden -setcookie <cookie_of_remote_node>"
@example "Tell the Erlang shell to load modules from a directory" "erl -pa <path_to_directory_with_beam_files>"
@example "Execute compiled BEAM file (helloworld.beam)" "erl -noshell -s helloworld start -s init stop"
@example "Run code from the command line" r#'erl -noshell -eval 'io:fwrite("Hello, World!\n"), init:stop().''#
export extern erl [
    ...erl-init-flags
    ...erl-emu-flags
    ...erl-alloc-flags
    -extra?: (--, ...plain: string)                                         # Pass all remaining words as plain arguments for init:get_plain_arguments/0
    -S: (mod: string@erl-beam-modules | string, --, ...args: string)        # Call Mod:Func (default start) with all remaining words as string arguments
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
