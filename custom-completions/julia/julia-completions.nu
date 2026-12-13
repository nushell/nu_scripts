# Completions for julia (from JuliaLang/julia src/jloptions.c).
# Load with `use julia-completions.nu *`.

# Shared Julia environments discovered in JULIA_DEPOT_PATH or ~/.julia/environments.
@refresh --watch [~/.julia/environments]
def julia-environments []: nothing -> table<value: string, description: string> {
    try {
        let sep = if $nu.os-info.name == "windows" { ";" } else { ":" }
        let depots = if ($env.JULIA_DEPOT_PATH? | default "" | is-not-empty) {
            $env.JULIA_DEPOT_PATH | split row $sep | where $it != ""
        } else {
            ["~/.julia"]
        }
        $depots
        | each {|d| $d | path expand | path join "environments" }
        | where {|d| $d | path exists }
        | each {|env_dir|
            try {
                glob --no-file ($env_dir | path join "*")
                | each {|p|
                    let name = ($p | path basename)
                    {value: $name, description: $"Shared Julia environment in ($env_dir)"}
                }
            } catch { [] }
        }
        | flatten
        | uniq-by value
        | sort-by value
    } catch { [] }
}

const JULIA_YES_NO = {
    yes: "Enable option"
    no: "Disable option"
}

const JULIA_YES_NO_AUTO = {
    yes: "Always enable"
    no: "Always disable"
    auto: "Automatic default behavior"
}

const JULIA_BANNERS = {
    yes: "Always display startup banner"
    no: "Suppress startup banner"
    short: "Display compact startup banner"
    auto: "Display banner only in interactive TTY sessions"
}

const JULIA_PROJECTS = {
    "@.": "Search parent directories for Project.toml or JuliaProject.toml"
    "@": "Activate default shared global environment (@v#.#)"
    "@temp": "Create and activate an isolated temporary environment"
    "@script": "Search parent directories starting from the script directory"
}

const JULIA_COMPILED_MODULES = {
    yes: "Enable reading and creating precompiled module caches (default)"
    no: "Disable precompiled module caches"
    existing: "Use existing precompiled caches without creating new ones"
    strict: "Require existing precompiled caches and error if missing"
}

const JULIA_PKGIMAGES = {
    yes: "Enable native code caching via pkgimages (default)"
    no: "Disable native code pkgimages"
    existing: "Use existing pkgimages without creating new ones"
}

const JULIA_DEPWARN = {
    no: "Suppress syntax and method deprecation warnings (default)"
    yes: "Emit syntax and method deprecation warnings"
    error: "Treat deprecation warnings as errors"
}

const JULIA_MATH_MODES = {
    user: "Respect @fastmath annotations in source code (default)"
    ieee: "Enforce strict IEEE 754 floating-point semantics"
    fast: "Alias for user mode respecting @fastmath"
}

const JULIA_COMPILE_MODES = {
    yes: "Enable JIT compilation (default)"
    no: "Disable JIT compiler and use interpreter"
    all: "Request exhaustive compilation"
    min: "Minimize compilation work"
}

const JULIA_TRACK_MODES = {
    none: "Disable instrumentation (default)"
    user: "Instrument user code outside Julia base and stdlib"
    all: "Instrument all executed Julia code including base"
}

const JULIA_COVERAGE_MODES = {
    hit: "Record whether each line executed (default)"
    count: "Count exact or approximate line execution frequency"
}

const JULIA_TRIM_MODES = {
    no: "Do not trim unreachable code from sysimage (default)"
    safe: "Trim to entrypoints and error on unresolvable dynamic calls"
    unsafe: "Trim to entrypoints allowing runtime errors on missing code"
    "unsafe-warn": "Trim to entrypoints and warn on dynamic call sites"
}

const JULIA_TRACE_EVAL = {
    loc: "Print source location before evaluating top-level expressions"
    full: "Print full expression AST before evaluation"
    no: "Disable evaluation tracing (default)"
}

const JULIA_SANITIZERS = {
    memory: "Instrument generated output code for MemorySanitizer"
    thread: "Instrument generated output code for ThreadSanitizer"
    address: "Instrument generated output code for AddressSanitizer"
}

const JULIA_BUG_REPORTS = {
    rr: "Record execution trace with Mozilla rr and upload report"
    "rr-local": "Record execution trace locally with Mozilla rr"
    help: "List available BugReporting.jl session types"
}

const JULIA_CPU_TARGETS = {
    native: "Optimize for the host CPU architecture"
    generic: "Baseline portable architecture target"
    help: "List all supported LLVM CPU targets and features"
}

const JULIA_HEAP_UNITS = {options: {case_sensitive: false}, completions: {
    B: "Bytes"
    K: "Kibibytes (KiB)"
    KB: "Kibibytes (KiB)"
    M: "Mebibytes (MiB)"
    MB: "Mebibytes (MiB)"
    G: "Gibibytes (GiB)"
    GB: "Gibibytes (GiB)"
    T: "Tebibytes (TiB)"
    TB: "Tebibytes (TiB)"
}}

const JULIA_HEAP_PCT_UNITS = {options: {case_sensitive: false}, completions: {
    B: "Bytes"
    K: "Kibibytes (KiB)"
    KB: "Kibibytes (KiB)"
    M: "Mebibytes (MiB)"
    MB: "Mebibytes (MiB)"
    G: "Gibibytes (GiB)"
    GB: "Gibibytes (GiB)"
    T: "Tebibytes (TiB)"
    TB: "Tebibytes (TiB)"
    "%": "Percentage of physical or cgroup memory"
}}

type julia-project = directory | string@$JULIA_PROJECTS | ["@script" rel: text] | ["@" env: oneof<string@julia-environments, string>]
type julia-threads = [(string@["auto"] | default_threads: int) ("," (string@["auto"] | interactive_threads: int))?]
type julia-gcthreads = [mark_threads: int ("," sweep_threads: int)?]
type julia-procs = int | string@["auto"]
type julia-code-coverage = string@$JULIA_TRACK_MODES | ["@" (paths: text)?] | ["-" paths: text] | [file: text ".info"]
type julia-track-allocation = string@$JULIA_TRACK_MODES | ["@" (paths: text)?]
type julia-heap-bytes = [size: int ("." frac: int)? (unit: string@$JULIA_HEAP_UNITS)?]
type julia-heap-pct = [size: int ("." frac: int)? (unit: string@$JULIA_HEAP_PCT_UNITS)?]
type julia-trace-dest = string@["stderr"] | path

# High-level, high-performance dynamic language for technical computing.
@options-first
@example "Execute a Julia program and exit" "julia <program_jl>"
@example "Execute a Julia program that takes arguments" "julia <program_jl> <arguments>"
@example "Evaluate a string containing Julia code" "julia -e '<julia_code>'"
@example "Evaluate a string of Julia code, passing arguments to it" "julia -e '<for_x_in_ARGS_println_x_end>' <arguments>"
@example "Evaluate an expression and print the result" "julia -E '<1_-_cos_pi_4_2>'"
@example "Start Julia in multithreaded mode, using `n` threads" "julia -t <n>"
@example "Execute script from the file; pass additional arguments" "julia script.jl arg1 arg2"
@example "Execute command like arguments like script" "julia -e 'for x in ARGS; println(x); end' foo bar"
export extern julia [
    --version(-v)  # Display version information
    --help(-h)  # Print command-line options
    --help-hidden  # Print uncommon and compiler-debugging options
    --project(-P)[=]: julia-project  # Set active project directory or @environment
    --sysimage(-J): path  # Start up with the given system image file
    --home(-H): directory  # Set location of the julia executable directory
    --startup-file: string@$JULIA_YES_NO  # Load ~/.julia/config/startup.jl
    --handle-signals: string@$JULIA_YES_NO  # Enable or disable Julia's default signal handlers
    --sysimage-native-code: string@$JULIA_YES_NO  # Use native code from system image if available
    --compiled-modules: string@$JULIA_COMPILED_MODULES  # Control incremental precompilation of modules
    --pkgimages: string@$JULIA_PKGIMAGES  # Control native code caching via pkgimages
    --eval(-e)*: string  # Evaluate Julia expression
    --print(-E)*: string  # Evaluate Julia expression and print the result
    --module(-m): string  # Run @main entry point of the specified package
    --load(-L)*: path  # Load source file immediately on all processors
    --threads(-t): julia-threads  # Enable N[,M] or auto[,auto|M] default and interactive threads
    --gcthreads: julia-gcthreads  # Set N[,M] mark and concurrent sweep GC threads
    --procs(-p): julia-procs  # Launch N or auto additional local worker processes
    --machine-file: path  # Run worker processes on hosts listed in file
    --interactive(-i)  # Enter interactive REPL mode (`isinteractive() == true`)
    --quiet(-q)  # Quiet startup without banner or REPL warnings
    --banner: string@$JULIA_BANNERS  # Control startup banner display
    --color: string@$JULIA_YES_NO_AUTO  # Enable or disable ANSI colored output
    --history-file: string@$JULIA_YES_NO  # Load and save REPL history file
    --depwarn: string@$JULIA_DEPWARN  # Control syntax and method deprecation warnings
    --warn-overwrite: string@$JULIA_YES_NO  # Enable or disable method overwrite warnings
    --warn-scope: string@$JULIA_YES_NO  # Enable or disable ambiguous top-level scope warnings
    --cpu-target(-C): string@$JULIA_CPU_TARGETS | string  # Limit CPU feature usage to target (`help` lists targets)
    --optimize(-O)[=]: int@[0 1 2 3]  # Set LLVM optimization level (3 if given without value)
    --min-optlevel[=]: int@[0 1 2 3]  # Set lower bound on module optimization level
    --debug-info(-g)[=]: int@[0 1 2]  # Set DWARF debug info level (2 if given without value)
    --inline: string@$JULIA_YES_NO  # Permit or forbid function inlining
    --check-bounds: string@$JULIA_YES_NO_AUTO  # Emit bounds checks always, never, or per @inbounds
    --math-mode: string@$JULIA_MATH_MODES  # Enforce IEEE 754 floating point or respect @fastmath
    --polly: string@$JULIA_YES_NO  # Enable or disable the LLVM Polly polyhedral optimizer
    --code-coverage[=]: julia-code-coverage  # Record line execution coverage (`none`, `user`, `all`, `@path`, `-path`, or `*.info`)
    --code-coverage-mode: string@$JULIA_COVERAGE_MODES  # Coverage collection mode (`hit` or `count`)
    --track-allocation[=]: julia-track-allocation  # Count bytes allocated per source line (`none`, `user`, `all`, or `@path`)
    --bug-report: string@$JULIA_BUG_REPORTS | string  # Launch a BugReporting.jl diagnostic session
    --heap-size-hint: julia-heap-pct  # Soft memory threshold triggering eager GC (e.g. `4G`, `50%`)
    --hard-heap-limit: julia-heap-bytes  # Hard upper limit on heap memory before aborting
    --heap-target-increment: julia-heap-bytes  # Upper bound on heap target growth between collections
    --gc-sweep-always-full  # Force full heap sweeps on every garbage collection
    --compile: string@$JULIA_COMPILE_MODES  # Control JIT compilation policy
    --output-o: path  # Generate an object file (including system image data)
    --output-ji: path  # Generate a system image data file (.ji)
    --output-unopt-bc: path  # Generate unoptimized LLVM bitcode (.bc)
    --output-jit-bc: path  # Dump all JIT LLVM bitcode IR
    --output-bc: path  # Generate optimized LLVM bitcode (.bc)
    --output-asm: path  # Generate native assembly output (.s)
    --output-incremental: string@$JULIA_YES_NO  # Generate an incremental rather than complete output file
    --strip-metadata  # Remove docstrings and source locations from system image
    --strip-ir  # Remove compiled function IR from system image
    --compress-sysimage: string@$JULIA_YES_NO  # Compress sysimage or pkgimage heap data
    --permalloc-pkgimg: string@$JULIA_YES_NO  # Copy package image data sections into permanent memory
    --image-codegen  # Force code generation while in imaging mode
    --trace-compile: julia-trace-dest  # Print precompile statements for compiled methods to stderr or file
    --trace-compile-timing  # Include compilation duration in milliseconds in --trace-compile output
    --trace-dispatch: julia-trace-dest  # Print runtime dynamic dispatch statements to stderr or file
    --trace-eval[=]: string@$JULIA_TRACE_EVAL  # Trace expressions prior to evaluation
    --task-metrics: string@$JULIA_YES_NO  # Enable collection of per-task timing metrics
    --timeout-for-safepoint-straggler: int  # Seconds before dumping backtrace of thread stuck at safepoint
    --experimental  # Enable experimental alpha features
    --trim[=]: string@$JULIA_TRIM_MODES  # Trim unreachable code when building a sysimage (requires --experimental)
    --target-sanitize: string@$JULIA_SANITIZERS  # Instrument generated --output-* code with sanitizer
    --worker[=]: string  # Launch as cluster worker process with optional cookie
    --bind-to: string  # Bind worker network socket to host:port address
    --rr-detach  # Detach from controlling terminal under rr
    --lisp  # Run internal FemtoLisp interpreter (must be first argument)
    --
    programfile?: path  # Julia script file to execute
    ...args: string  # Command-line arguments passed to ARGS
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
