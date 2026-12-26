# Completions for ldc2, the LLVM D compiler, in the completion language.

# Upcoming D language previews.
const D_PREVIEWS = {
    all: "Enable all available upcoming language changes"
    dip25: "Implement Sealed References DIP (DIP25)"
    dip1000: "Implement Scoped Pointers lifetime safety DIP (DIP1000)"
    dip1008: "Implement @nogc Throwable exceptions DIP (DIP1008)"
    dip1021: "Implement Mutable Function Arguments borrowing check DIP (DIP1021)"
    bitfields: "Add C-compatible struct bitfields"
    fieldwise: "Use fieldwise comparisons for struct equality instead of memcmp"
    fixAliasThis: "Check alias this scope before searching upper scopes"
    intpromote: "C-conforming integral promotions for unary +, -, ~ operators"
    dtorfields: "Destruct initialized fields of partially constructed objects"
    rvaluerefparam: "Allow rvalue arguments to bind to ref parameters"
    safer: "Enable additional memory-safety checks by default"
    nosharedaccess: "Disallow unsynchronized direct reads/writes of shared variables"
    in: "Make 'in' parameters mean 'scope const [ref]' and accept rvalues"
    inclusiveincontracts: "Require overriding 'in' contracts to be a superset of base contract"
    shortenedMethods: "Allow '=>' shortened function bodies on methods and top-level functions"
    fixImmutableConv: "Disallow implicit void[] conversions that erase immutable qualifiers"
    systemVariables: "Disallow accessing @system variables from @safe code"
    fastdfa: "Enable experimental fast dataflow analysis engine"
    "?": "List all upcoming language previews"
    h: "List all upcoming language previews"
    help: "List all upcoming language previews"
}

# Revertable D language changes.
const D_REVERTS = {
    all: "Revert all revertable language changes"
    dip25: "Revert DIP25 sealed references enforcement"
    dip1000: "Revert DIP1000 scoped pointers enforcement"
    intpromote: "Revert unary +, -, ~ integral promotions"
    dtorfields: "Do not destruct fields of partially constructed objects"
    "?": "List all revertable language changes"
    h: "List all revertable language changes"
    help: "List all revertable language changes"
}

# Language transition diagnostics.
const D_TRANSITIONS = {
    all: "Enable all language transition diagnostics"
    field: "List all non-mutable fields occupying an object instance"
    complex: "Emit deprecation diagnostics for complex and imaginary types"
    tls: "List all variables placed into thread-local storage"
    in: "List all usages of 'in' storage class on parameters"
    "?": "List all available transition diagnostics"
    h: "List all available transition diagnostics"
    help: "List all available transition diagnostics"
}

# Array bounds checking modes for `-boundscheck`.
const D_BOUNDSCHECK = {
    on: "Enable array bounds checks in all functions (default)"
    safeonly: "Enable array bounds checks in @safe functions only (default with -release)"
    off: "Disable all array bounds checks, even in @safe code"
}

# Runtime failure behaviors for `-checkaction`.
const D_CHECKACTION = {
    D: "Throw standard D AssertError / RangeError (default)"
    C: "Call C runtime assert failure function"
    halt: "Execute lightweight CPU halt/trap instruction"
    context: "Throw D AssertError formatted with operand values"
    "?": "List available check actions"
    h: "List available check actions"
    help: "List available check actions"
}

# Individual check targets for `-check=<action>[=on|off|safeonly]`.
const D_CHECK_TARGETS = {
    assert: "Assertion checking"
    bounds: "Array bounds checking"
    in: "Function 'in' precondition contracts"
    invariant: "Class and struct invariants"
    nullderef: "Null pointer dereference checks"
    out: "Function 'out' postcondition contracts"
    switch: "Final switch default failure checks"
}

# Check states for `-check=<action>=<state>` or `-check=<state>`.
const D_CHECK_STATES = {
    on: "Enable check for all code"
    off: "Disable check completely"
    safeonly: "Enable check in @safe functions only"
}

# Whole-switch check presets for `-check=<preset>`.
const D_CHECK_GLOBAL = {
    on: "Enable all runtime checks"
    off: "Disable all runtime checks"
    "?": "List all available checks"
    h: "List all available checks"
    help: "List all available checks"
}

# C++ ABI standard revisions for `-extern-std`.
const D_EXTERN_STD = {
    "c++98": "C++98 ABI mangling (cppStd = 199711)"
    "c++11": "C++11 ABI mangling (cppStd = 201103, default)"
    "c++14": "C++14 ABI mangling (cppStd = 201402)"
    "c++17": "C++17 ABI mangling (cppStd = 201703)"
    "c++20": "C++20 ABI mangling (cppStd = 202002)"
    "c++23": "C++23 ABI mangling (cppStd = 202302)"
    "?": "List all supported C++ standards"
    h: "List all supported C++ standards"
    help: "List all supported C++ standards"
}

# Windows DLL symbol import modes for `-dllimport`.
const D_DLLIMPORT = {
    none: "Do not implicitly dllimport external symbols"
    defaultLibsOnly: "Implicitly dllimport druntime/Phobos and -extI symbols"
    externalOnly: "Implicitly dllimport symbols from -extI roots only"
    all: "Implicitly dllimport all unresolved external symbols"
}

# Default symbol visibility modes for `-visibility` / `--fvisibility`.
const D_VISIBILITY = {
    default: "Platform default symbol visibility"
    hidden: "Export only symbols explicitly marked export"
    public: "Export all public symbols"
}

# Diagnostic formatting styles for `-verror-style`.
const D_VERROR_STYLE = {
    digitalmars: "Digital Mars format: file(line[,col]): message"
    gnu: "GNU/GCC format: file:line[:col]: message"
    sarif: "Static Analysis Results Interchange Format (SARIF JSON)"
}

# Unicode identifier character tables for `-identifiers` and `-identifiers-importc`.
const D_IDENTIFIERS = {
    UAX31: "Unicode Standard Annex #31 identifier syntax"
    c99: "ISO C99 Annex D identifier characters"
    c11: "ISO C11 Annex D.1 identifier characters"
    all: "Least restrictive union of identifier tables"
}

# Microsoft C runtime libraries for `-mscrtlib`.
const D_MSCRTLIB = {
    libcmt: "Static release Universal CRT (default)"
    libcmtd: "Static debug Universal CRT"
    msvcrt: "Dynamic DLL release Universal CRT"
    msvcrtd: "Dynamic DLL debug Universal CRT"
}

# The D language option values ldc2 shares with dmd.
type d-preview-name = string@$D_PREVIEWS
type d-revert-name = string@$D_REVERTS
type d-transition-name = string@$D_TRANSITIONS
type d-boundscheck-mode = string@$D_BOUNDSCHECK
type d-checkaction-mode = string@$D_CHECKACTION
type d-extern-std = string@$D_EXTERN_STD
type d-dllimport-mode = string@$D_DLLIMPORT
type d-visibility-mode = string@$D_VISIBILITY
type d-verror-style = string@$D_VERROR_STYLE
type d-identifiers-table = string@$D_IDENTIFIERS

# `-check=<action>[=on|off|safeonly]`, or `on`/`off` for every check.
type d-check-spec = [action: string@$D_CHECK_TARGETS ("=" state: string@$D_CHECK_STATES)?] | string@$D_CHECK_GLOBAL

# `--mv=<package.module>=<filespec>`.
type d-mv-spec = [module: text "=" filespec: path]

# A Microsoft C runtime library, or another one by name.
type d-mscrtlib-val = string@$D_MSCRTLIB | [custom: string]

# Optimization level suffixes for `-O<level>`.
const LDC_O_LEVELS = {
    "0": "No optimizations (default)"
    "1": "Trivial optimizations without slowing compile time"
    "2": "Standard LLVM mid/back-end optimizations"
    "3": "Aggressive optimizations including vectorization and inlining"
    "4": "Same as -O3"
    "5": "Same as -O3"
    s: "Optimize for code size (-O2 with size heuristics)"
    z: "Aggressively optimize for minimum code size"
}

# Relocation models for `--relocation-model`.
const LDC_RELOC_MODELS = {
    static: "Non-relocatable static code"
    pic: "Position-independent code suitable for shared libraries"
    "dynamic-no-pic": "Relocatable external references in non-PIC code"
    ropi: "Read-only position-independent code (ARM)"
    rwpi: "Read-write position-independent data (ARM)"
    "ropi-rwpi": "Combined read-only and read-write position independence"
}

# LLVM code models for `--code-model`.
const LDC_CODE_MODELS = {
    tiny: "Tiny code model (AArch64 +/-1MB)"
    small: "Small code model (addresses within 2GB)"
    kernel: "Kernel address-space code model (x86-64 negative 2GB)"
    medium: "Medium code model (small code, large data sections)"
    large: "Large code model (arbitrary 64-bit symbol distances)"
}

# Floating-point ABIs for `--float-abi`.
const LDC_FLOAT_ABI = {
    default: "Target-default floating-point ABI"
    soft: "Software floating-point ABI and emulated operations"
    softfp: "Register soft-float ABI using hardware FPU instructions"
    hard: "Hardware floating-point registers for arguments and instructions"
}

# Floating-point FMA contraction policies for `--fp-contract`.
const LDC_FP_CONTRACT = {
    fast: "Fuse floating-point ops across statements whenever profitable"
    on: "Fuse floating-point ops according to FP_CONTRACT pragma (default)"
    off: "Never fuse floating-point multiply-add operations"
}

# Link-Time Optimization modes for `--flto`.
const LDC_LTO_MODES = {
    full: "Monolithic LTO merging all bitcode into one module"
    thin: "Parallel scalable ThinLTO importing and codegen"
}

# LLVM sanitizer checks for `--fsanitize`.
const LDC_SANITIZERS = {
    address: "AddressSanitizer (ASan) memory error detector"
    memory: "MemorySanitizer (MSan) uninitialized read detector"
    thread: "ThreadSanitizer (TSan) data-race detector"
    fuzzer: "LibFuzzer coverage-guided fuzzing instrumentation and runtime"
    "fuzzer-no-link": "LibFuzzer instrumentation without linking fuzzing main()"
    leaks: "LeakSanitizer (LSan) heap leak detector"
    undefined: "UndefinedBehaviorSanitizer (UBSan) checks"
}

# Frame pointer retention modes for `--frame-pointer`.
const LDC_FRAME_POINTER = {
    none: "Eliminate frame pointers wherever possible"
    "non-leaf": "Keep frame pointers in functions that call other functions"
    all: "Keep frame pointers in every function"
}

# TLS access models for `--fthread-model`.
const LDC_THREAD_MODELS = {
    "global-dynamic": "General dynamic TLS usable from any dlopen'd shared library"
    "local-dynamic": "Module-local dynamic TLS"
    "initial-exec": "Static TLS offset loaded at process startup"
    "local-exec": "Executable-local static TLS offset"
}

# Coverage counter increment modes for `--cov-increment`.
const LDC_COV_INCREMENT = {
    default: "Target default coverage counter increment"
    atomic: "Thread-safe atomic counter increments"
    "non-atomic": "Fast non-atomic counter increments"
    boolean: "Set coverage flag to 1 without incrementing"
}

# C++ header generation modes for `--HC`.
const LDC_HC_MODES = {
    silent: "Emit only extern(C) and extern(C++) declarations"
    verbose: "Also emit comments for ignored extern(D) declarations"
}

# Tri-state boolean flags in LLVM `cl::boolOrDefault`.
const LDC_BOOL = {
    true: "Enable option"
    false: "Disable option"
}

# Directory argument optionally glued with `=` (`-I=dir` or `-Idir`).
type ldc-opt-eq-dir = [("=")? dir: directory]

# File argument optionally glued with `=` (`-of=app` or `-ofapp`).
type ldc-opt-eq-path = [("=")? file: path]

# String argument optionally glued with `=` (`-L=-lz` or `-L-lz`).
type ldc-opt-eq-str = [("=")? val: string]

# Complete LDC2 double-dash and single-dash option suite.
type ldc2-compiler-flags = (
    -O  # Enable default LLVM optimization (-O2)
    "-O<level>": string@$LDC_O_LEVELS  # Optimization level (-O0..5, -Os, -Oz)
    --O  # Enable default LLVM optimization (-O2)
    --O0  # Disable optimizations
    --O1  # Minimal fast optimizations
    --O2  # Standard optimizations
    --O3  # Aggressive optimizations and vectorization
    --O4  # Same as -O3
    --O5  # Same as -O3
    --Os  # Optimize for code size
    --Oz  # Optimize aggressively for minimum code size
    --march: string  # Architecture to generate code for (e.g. x86-64, arm64, wasm32)
    --mtriple: string  # Override LLVM target triple (e.g. x86_64-unknown-linux-gnu)
    --mcpu: string  # Target specific CPU microarchitecture (e.g. native, znver4, apple-m3)
    --mattr*: list<string>  # Comma-separated target CPU feature attributes (e.g. +avx2,-fma)
    --mabi: string  # Target backend ABI name
    --m32  # Target 32-bit architecture
    -m32  # Target 32-bit architecture
    --m64  # Target 64-bit architecture
    -m64  # Target 64-bit architecture
    --relocation-model: string@$LDC_RELOC_MODELS  # Relocation model
    --code-model: string@$LDC_CODE_MODELS  # LLVM code model
    --float-abi: string@$LDC_FLOAT_ABI  # Floating-point ABI mode
    --fp-contract: string@$LDC_FP_CONTRACT  # FMA floating-point contraction policy (fast, on, off)
    --ffast-math  # Enable aggressive unsafe fast-math optimizations
    --flto: string@$LDC_LTO_MODES  # Enable Link-Time Optimization (full or thin)
    --flto-binary: path  # Custom path to LLVM gold/LTO linker plugin binary
    --ffat-lto-objects  # Emit both LLVM bitcode and machine code in object files
    --fsanitize*: list<string@$LDC_SANITIZERS>  # Enable LLVM runtime sanitizers
    --fsanitize-blacklist*: path  # Add sanitizer suppression blacklist file
    --fsanitize-coverage*: string  # Configure sanitizer coverage instrumentation
    --fsanitize-recover*: list<string@$LDC_SANITIZERS>  # Allow recovery from specified sanitizers
    --fvisibility: d-visibility-mode  # Default symbol export visibility (default, hidden, public)
    --frame-pointer: string@$LDC_FRAME_POINTER  # Frame pointer elimination mode (none, non-leaf, all)
    --disable-red-zone  # Do not emit x86-64 red-zone stack accesses
    --fthread-model: string@$LDC_THREAD_MODELS  # Thread-local storage model
    --pgo-instr-generate[=]: path  # Instrument binary to write PGO profile data
    --pgo-instr-use: path  # Apply PGO profile data file during optimization
    --fprofile-instr-generate[=]: path  # Instrument binary for AST/LLVM PGO profiling
    --fprofile-instr-use: path  # Optimize using LLVM PGO profdata file
    --fprofile-generate[=]: path  # Instrument binary for IR-level PGO profiling
    --fprofile-use: path  # Optimize using IR-level PGO profile data
    --fprofile-sample-use: path  # Optimize using sample-based AutoFDO profile
    --finstrument-functions  # Emit __cyg_profile_func_enter/exit instrumentation calls
    --fdmd-trace-functions  # Enable DMD-compatible runtime trace.log function profiler
    --fxray-instrument  # Emit LLVM XRay function entry/exit sleds
    --fxray-instruction-threshold: int  # Minimum instruction count for XRay instrumentation
    --ftime-trace  # Record Chrome Trace JSON compile-time performance profile
    --ftime-trace-granularity: int  # Minimum traced duration in microseconds for --ftime-trace
    --ftime-trace-file: path  # Destination filename for --ftime-trace JSON output
    --fsave-optimization-record[=]: path  # Write YAML record of LLVM optimization remarks
    --fwarn-stack-size: int  # Warn when a function's stack frame exceeds byte threshold
    --d-version*: list<string>  # Enable conditional version(ident) identifiers or level
    --d-debug[=]*: list<string>  # Enable debug blocks (all, level, or comma-separated idents)
    --preview*: list<d-preview-name>  # Enable upcoming D language previews (shared with dmd)
    -preview*=: list<d-preview-name>  # Single-dash alias for --preview
    --revert*: list<d-revert-name>  # Revert D language changes (shared with dmd)
    -revert*=: list<d-revert-name>  # Single-dash alias for --revert
    --transition*: list<d-transition-name>  # Enable D language transition diagnostics (shared with dmd)
    -transition*=: list<d-transition-name>  # Single-dash alias for --transition
    --boundscheck: d-boundscheck-mode  # Array bounds check policy (on, safeonly, off)
    -boundscheck=: d-boundscheck-mode  # Single-dash alias for --boundscheck
    -check*=: d-check-spec  # Enable or disable individual runtime checks
    --checkaction: d-checkaction-mode  # Failure behavior on assert/bounds/switch error
    -checkaction=: d-checkaction-mode  # Single-dash alias for --checkaction
    --extern-std: d-extern-std  # C++ ABI standard compatibility (c++98..c++23)
    -extern-std=: d-extern-std  # Single-dash alias for --extern-std
    --identifiers: d-identifiers-table  # Non-ASCII identifier table for D modules
    --identifiers-importc: d-identifiers-table  # Non-ASCII identifier table for ImportC modules
    --edition*: string  # Set D language edition year (NNNN[filename])
    --of: path  # Output executable, library, or object filename
    "-of<file>": ldc-opt-eq-path  # Single-dash output filename (-of=file or -offile)
    --od: directory  # Output directory for object files
    "-od<dir>": ldc-opt-eq-dir  # Single-dash object output directory (-od=dir or -oddir)
    --oq  # Write object files using fully qualified module names
    -oq  # Single-dash alias for --oq
    --op  # Preserve relative source directory paths for object files
    -op  # Single-dash alias for --op
    --o-  # Do not write object files to disk
    -o-  # Single-dash alias for --o-
    --singleobj  # Compile all input modules into a single object file
    --cache: directory  # Enable incremental object caching in directory
    --c  # Compile only; do not link
    -c  # Compile only; do not link
    --lib  # Create static archive library
    -lib  # Create static archive library
    --shared  # Create shared dynamic library (DLL/.so/.dylib)
    -shared  # Create shared dynamic library
    --static[=]: string@$LDC_BOOL  # Link a fully static executable
    --dllimport: d-dllimport-mode  # Windows implicit dllimport mode
    --soname: string  # Set ELF DT_SONAME on generated shared library
    --betterC  # Omit D runtime ModuleInfo, TypeInfo, and GC dependencies
    -betterC  # Single-dash alias for --betterC
    --fno-exceptions  # Omit exception stack-unwinding tables
    --fno-moduleinfo  # Omit ModuleInfo generation
    --fno-rtti  # Omit runtime TypeInfo generation
    --fno-plt  # Avoid PLT indirection on external function calls
    --fno-builtin  # Disable LLVM implicit C builtin library recognition
    --fno-discard-value-names  # Retain LLVM IR value names in release builds
    --fsplit-stack  # Enable segmented split stacks
    --allinst  # Emit code for all template instantiations
    --linkonce-templates  # Emit templates with discardable linkonce_odr linkage
    --linkonce-templates-aggressive  # Aggressively use linkonce_odr template linkage
    --template-depth: int  # Maximum nested template instantiation recursion depth
    --hash-threshold: int  # Hash mangled symbol names exceeding byte threshold
    --unittest  # Compile in unittest blocks
    -unittest  # Single-dash alias for --unittest
    --main  # Add synthesized empty main() if none is defined
    -main  # Single-dash alias for --main
    --release  # Disable contracts/asserts and keep bounds checks in @safe only
    -release  # Single-dash alias for --release
    --cov[=]: int | string@[ctfe]  # Compile in code coverage analysis (ctfe or min %)
    --cov-increment: string@$LDC_COV_INCREMENT  # Coverage counter increment strategy
    --g  # Emit symbolic debug information
    -g  # Single-dash alias for --g
    --gc  # Emit symbolic debug info tuned for C/C++ debuggers
    --gdwarf  # Emit DWARF debug info instead of CodeView on Windows targets
    --gline-tables-only  # Emit line-number debug tables only
    --fdebug-prefix-map: [old: text "=" new: text]  # Remap source directory prefixes in DWARF debug info
    --output-ll  # Write textual LLVM IR (.ll) file
    --output-bc  # Write binary LLVM bitcode (.bc) file
    --output-s  # Write target native assembly (.s) file
    --output-o[=]: string@$LDC_BOOL  # Write native object (.o/.obj) file
    --output-mlir  # Write MLIR representation
    --D  # Generate Ddoc HTML documentation
    -D  # Single-dash alias for --D
    --Dd: directory  # Write Ddoc files to directory
    "-Dd<dir>": ldc-opt-eq-dir  # Single-dash Ddoc directory
    --Df: path  # Write Ddoc output to filename
    "-Df<file>": ldc-opt-eq-path  # Single-dash Ddoc filename
    --H  # Generate D interface (.di) header file
    -H  # Single-dash alias for --H
    --Hd: directory  # Write D interface (.di) files to directory
    "-Hd<dir>": ldc-opt-eq-dir  # Single-dash .di header directory
    --Hf: path  # Write D interface (.di) output to filename
    "-Hf<file>": ldc-opt-eq-path  # Single-dash .di header filename
    --Hkeep-all-bodies  # Retain all function bodies inside generated .di files
    --HC[=]: string@$LDC_HC_MODES  # Write C++ header equivalent to stdout
    --HCd: directory  # Write C++ header files to directory
    --HCf: path  # Write C++ header output to filename
    --X  # Write JSON module description file
    -X  # Single-dash alias for --X
    --Xf: path  # Write JSON module description to filename
    "-Xf<file>": ldc-opt-eq-path  # Single-dash JSON filename
    --mixin: path  # Expand and save mixins to file
    --deps[=]: path  # Print module dependencies or write import graph to file
    --makedeps[=]: path  # Write Makefile-compatible module dependencies
    --I*: directory  # Add module import search directory
    "-I<dir>"*: ldc-opt-eq-dir  # Single-dash import search directory (-I=dir or -Idir)
    --extI*: directory  # Add external dllimport module root directory
    --i[=]*: string  # Include imported modules matching pattern in compilation
    --mv*: d-mv-spec  # Map package.module name to source filespec
    --J*: directory  # Add string import("file") search directory
    "-J<dir>"*: ldc-opt-eq-dir  # Single-dash string import directory (-J=dir or -Jdir)
    --L*: string  # Pass flag directly to underlying linker
    "-L<flag>"*: ldc-opt-eq-str  # Single-dash linker flag (-L=flag or -Lflag)
    --P*: string  # Pass flag to C preprocessor for ImportC
    --Xcc*: string  # Pass flag to GCC/Clang linker/preprocessor driver
    --gcc: path  # C compiler driver binary used for linking and preprocessing
    --linker: string  # Underlying linker name or path passed via -fuse-ld=... (e.g. lld, mold, gold)
    --link-internally  # Use built-in LLVM LLD directly for linking
    --link-defaultlib-shared[=]: string@$LDC_BOOL  # Link against shared druntime/Phobos libraries
    --link-defaultlib-debug  # Link against debug builds of druntime/Phobos
    --defaultlib: list<string>  # Override default libraries to link with
    --debuglib: list<string>  # Override debug default libraries to link with
    --platformlib: list<string>  # Override platform system libraries to link with
    --disable-linker-strip-dead  # Do not instruct linker to strip unreferenced sections
    --mscrtlib: d-mscrtlib-val  # Windows MS C runtime library (libcmt, libcmtd, msvcrt, msvcrtd)
    --conf: path  # Path to ldc2.conf configuration file
    --v  # Verbose front-end pass output
    -v  # Single-dash alias for --v
    --vv  # Extra-verbose codegen and tool invocation trace
    --v-cg  # Verbose LLVM codegen diagnostics
    --vcolumns  # Print character column numbers in diagnostics
    --vgc  # List all explicit and implicit GC allocations
    --vtemplates[=]: string@[list-instances]  # Print template instantiation statistics
    --verrors: int  # Maximum error messages before stopping (0 = unlimited)
    --verrors-spec  # Show gagged errors from speculative __traits(compiles, ...)
    --verrors-context  # Show source line context and caret in diagnostics
    --verror-style: d-verror-style  # Diagnostic output format (digitalmars, gnu, sarif)
    --verror-supplements: int  # Max supplemental messages per error
    --w  # Enable warnings as fatal compilation errors
    -w  # Single-dash alias for --w
    --wi  # Enable informational warnings without halting compilation
    -wi  # Single-dash alias for --wi
    --de  # Issue errors when deprecated features or symbols are used
    --dw  # Issue deprecation warnings when deprecated symbols are used (default)
    --d  # Silently allow deprecated features and symbols
    --ignore  # Ignore unsupported pragmas
    --noasm  # Disallow inline D assembly blocks
    --lowmem  # Enable front-end garbage collector to reduce peak memory
    --enable-color[=]: string@$LDC_BOOL  # Force ANSI colored diagnostics on or off
    --mdcompute-targets*: list<string>  # Comma-separated DCompute OpenCL/CUDA targets (e.g. ocl-220,cuda-800)
    --mdcompute-file-prefix: string  # Filename prefix for generated DCompute kernels
    --fembed-dcompute[=]: string@$LDC_BOOL  # Embed compiled DCompute kernels into host binary
    --enable-dynamic-compile  # Enable runtime JIT dynamic compilation support
    --help(-h)  # Display LDC2 option summary and exit
    --help-hidden  # Display full option help including hidden LLVM options
    --version  # Display LDC2 and LLVM version info and exit
)

# Compile and link D modules via the LLVM D Compiler (`ldc2`).
export extern ldc2 [
    ...ldc2-compiler-flags
    --run(-run): (srcfile: path, --, ...args: string)  # Compile, link, and execute the resulting binary, passing it the remaining words
    ...files: path  # D sources (.d, .di), ImportC (.c, .i), bitcode (.bc), objects, or @response
]
