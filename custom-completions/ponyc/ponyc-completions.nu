# Completions for `ponyc`, the Pony language compiler, written in the completion language.
# Checked against ponylang/ponyc main (`src/libponyc/options/options.c`, `src/libponyc/pass/pass.c`,
# and `src/libponyrt/sched/start.c`).
# Load with `use ponyc-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const PONYC_VERBOSITY = {
    "0": "Only print errors"
    "1": "Print info on compiler stages (default)"
    "2": "More detailed compilation information"
    "3": "External tool command lines"
    "4": "Very low-level detail"
}

const PONYC_PASSES = {
    parse: "Parse Pony source files into raw AST"
    syntax: "Validate syntactic restrictions on the AST"
    sugar: "Desugar syntactic constructs"
    scope: "Build lexical symbol tables"
    import: "Resolve `use` package and FFI imports"
    name: "Resolve type and identifier references"
    typealias_recursion: "Check type aliases for illegal recursion"
    flatten: "Flatten intersections, unions, and nominal constraints"
    traits: "Populate inherited methods from traits and interfaces"
    refer: "Track variable definitions, captures, and consumption"
    expr: "Type-check expressions and reference capabilities"
    completeness: "Verify match exhaustiveness and constructor field initialization"
    verify: "Verify capability safety and FFI invariants"
    final: "Check finaliser constraints (`_final` methods)"
    c: "Emit C header/shim declarations"
    reach: "Compute reachable types and methods from Main"
    paint: "Assign compact vtable colors to selector methods"
    ir: "Emit textual LLVM IR (.ll)"
    bitcode: "Emit LLVM bitcode (.bc)"
    all: "Run all passes through native object generation and linking (default)"
}

const PONYC_MUTATE_OPERATORS = {
    aor: "Arithmetic operator replacement"
    bor: "Bitwise operator replacement"
    ror: "Relational operator replacement"
    sor: "Shift operator replacement"
    uoi: "Unary operator insertion/deletion"
    cr: "Constant replacement"
    rvr: "Return value replacement"
    vcr: "Variable/capability replacement"
    amr: "Actor/method call replacement"
}

const PONYRT_TRACING_FORMATS = {
    chrome: "Chrome Trace Event JSON format"
}

const PONYRT_TRACING_MODES = {
    stream: "Stream trace events directly to output"
    flight-recorder: "Buffer recent trace events in a ring buffer"
}

type ponyc-cpu-feature = [("+" | "-") feature: string]
type ponyc-mutate-scope = [
    file: path (":" start: int ("-" end: int)?)?
    | ":" start: int ("-" end: int)?
]

# Pony runtime options printed under `PONYRT_HELP` and accepted by `ponyc`.
type ponyc-runtime-flags = (
    --ponymaxthreads: int  # Maximum number of scheduler threads
    --ponyminthreads: int  # Minimum active scheduler threads when scaling
    --ponynoscale  # Disable scheduler thread scaling
    --ponysuspendthreshold: int  # Idle scheduler loops before thread suspension
    --ponycdinterval: int  # Cycle-detector interval in milliseconds
    --ponygcinitial: int  # Initial actor heap GC threshold exponent (2^N bytes)
    --ponygcfactor: float  # Heap growth factor after actor garbage collection
    --ponynoyield  # Do not yield CPU timeslice during scheduler loop
    --ponynoblock  # Disable cycle-detector block messages
    --ponypin  # Pin scheduler threads to CPU cores
    --ponypinasio  # Pin the ASIO event thread to a dedicated CPU core
    --ponypinpinnedactorthread  # Pin the dedicated pinned-actor thread to a CPU core
    --ponyprintstatsinterval: int  # Interval in seconds for printing runtime statistics
    --ponymemoryprofile: path  # Write runtime memory profile to FILE
    --ponyversion  # Print Pony runtime version and exit
    --ponysystematictestingseed: int  # Seed for systematic concurrency testing
    --ponyhelp  # Print Pony runtime options help and exit
    --ponytracingformat: string@$PONYRT_TRACING_FORMATS | string  # Runtime tracing output format
    --ponytracingoutput: path  # Output path for runtime trace events
    --ponytracingcategories: list<string>  # Comma-separated runtime tracing category patterns
    --ponytracingmode: string@$PONYRT_TRACING_MODES | string  # Runtime tracing buffering mode
    --ponytracingflightrecorderbuffer: int  # Flight-recorder ring buffer capacity in events
    --ponytracingflightrecorderhandletermint  # Dump flight-recorder trace on SIGTERM/SIGINT
    --ponypintracingthread  # Pin the runtime tracing thread to a CPU core
)

# --- ponyc ----------------------------------------------------------------------------------------

# Compile a Pony module directory into a native executable or intermediate representation.
export extern ponyc [
    --version(-v)  # Print the compiler version and defaults, then exit
    --help(-h)  # Print compiler and plugin help text, then exit
    --debug(-d)  # Disable optimizations and retain debug build configuration
    --define(-D)*: string  # Define a compile-time `ifdef` user build flag
    --strip(-s)  # Strip debug symbols from generated output
    --path(-p)*: directory  # Add an additional package/library search directory
    --output(-o): directory  # Directory to write compiled output into (default: `.`)
    --bin-name(-b): string  # Name of the generated executable binary
    --static  # Compile a statically linked binary (musl libc targets)
    --[no]pic*  # Compile with (`--pic`) or without (`--nopic`) position-independent code
    --safe?*: list<string>  # Restrict C FFI usage to listed modules (only `builtin` when omitted)
    --abi: string  # Target ABI name (defaults to LLVM target default)
    --cpu: string  # Target CPU model name
    --features: list<ponyc-cpu-feature>  # Comma-separated target CPU features (`+feat,-feat`)
    --triple: string  # LLVM target triple
    --stats  # Print compiler name and capability statistics to stderr
    --pass-timings  # Print table of compilation pass timings to stderr
    --pass-timings-json: path  # Write compilation pass timings as JSON to FILE
    --link-arch: string  # Runtime library architecture subdirectory (`lib/<arch>`)
    --sysroot: directory  # Target system root directory for embedded LLD linker
    --lib-path(-L)*: directory  # Extra linker library search directory (repeatable)
    --plugin*: path | string  # Load compiler plugin shared library(ies)
    --fat-lto  # Use full LLVM LTO (default; maximum optimization)
    --thin-lto  # Use LLVM ThinLTO (faster linking)
    --mutate  # Enable mutation testing instrumentation
    --mutate-operators: list<string@$PONYC_MUTATE_OPERATORS>  # Mutation operator categories to instrument
    --mutate-scope*: ponyc-mutate-scope  # Restrict mutation to `file[:start[-end]]` or `:line[-end]`
    --llvm-args: string  # Extra arguments forwarded to LLVM (debug compiler builds)
    --verbose(-V): int@$PONYC_VERBOSITY  # Compiler verbosity level (`0`..`4`)
    --pass(-r): string@$PONYC_PASSES  # Stop compilation after the specified pass
    --ast(-a)  # Print abstract syntax tree for the whole program
    --astmodule  # Print abstract syntax tree for the main module only
    --trace(-t)  # Enable parser trace output
    --width(-w): int  # Target column width when pretty-printing the AST
    --immerr  # Report errors immediately rather than deferring
    --noverify  # Skip LLVM IR verification pass
    --files  # Print each source filename as it is processed
    --checktree  # Verify internal AST well-formedness invariants
    --lint-llvm  # Run LLVM IR lint pass on generated code
    --bnf  # Print Pony grammar as human-readable BNF and exit
    --antlr  # Print Pony grammar as an ANTLR grammar and exit
    --antlrraw  # Print unformatted raw ANTLR Pony grammar and exit
    ...ponyc-runtime-flags
    package_dir?: directory  # Pony module directory to compile (default: `.`)
]
