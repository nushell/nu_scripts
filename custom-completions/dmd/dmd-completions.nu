# Completions for the Digital Mars D compiler (`dmd`), modeled from `dmd/cli.d` and `dmd/mars.d`.

# Boolean switch values for DMD `-check` and `-checkactionfinally`.
const D_ON_OFF = {
    on: "Enable switch"
    off: "Disable switch"
}

# Upcoming D language previews from `compiler/src/dmd/cli.d` (`Usage.previews`).
export const D_PREVIEWS = {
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

# Revertable D language changes from `compiler/src/dmd/cli.d` (`Usage.reverts`).
export const D_REVERTS = {
    all: "Revert all revertable language changes"
    dip25: "Revert DIP25 sealed references enforcement"
    dip1000: "Revert DIP1000 scoped pointers enforcement"
    intpromote: "Revert unary +, -, ~ integral promotions"
    dtorfields: "Do not destruct fields of partially constructed objects"
    "?": "List all revertable language changes"
    h: "List all revertable language changes"
    help: "List all revertable language changes"
}

# Language transition diagnostics from `compiler/src/dmd/cli.d` (`Usage.transitions`).
export const D_TRANSITIONS = {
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
export const D_BOUNDSCHECK = {
    on: "Enable array bounds checks in all functions (default)"
    safeonly: "Enable array bounds checks in @safe functions only (default with -release)"
    off: "Disable all array bounds checks, even in @safe code"
}

# Runtime failure behaviors for `-checkaction`.
export const D_CHECKACTION = {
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
export const D_EXTERN_STD = {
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
export const D_DLLIMPORT = {
    none: "Do not implicitly dllimport external symbols"
    defaultLibsOnly: "Implicitly dllimport druntime/Phobos and -extI symbols"
    externalOnly: "Implicitly dllimport symbols from -extI roots only"
    all: "Implicitly dllimport all unresolved external symbols"
}

# Default symbol visibility modes for `-visibility` / `--fvisibility`.
export const D_VISIBILITY = {
    default: "Platform default symbol visibility"
    hidden: "Export only symbols explicitly marked export"
    public: "Export all public symbols"
}

# Diagnostic formatting styles for `-verror-style`.
export const D_VERROR_STYLE = {
    digitalmars: "Digital Mars format: file(line[,col]): message"
    gnu: "GNU/GCC format: file:line[:col]: message"
    sarif: "Static Analysis Results Interchange Format (SARIF JSON)"
}

# Unicode identifier character tables for `-identifiers` and `-identifiers-importc`.
export const D_IDENTIFIERS = {
    UAX31: "Unicode Standard Annex #31 identifier syntax"
    c99: "ISO C99 Annex D identifier characters"
    c11: "ISO C11 Annex D.1 identifier characters"
    all: "Least restrictive union of identifier tables"
}

# C++ header emission modes for `-HC`.
export const D_HC_MODES = {
    silent: "Emit only extern(C) and extern(C++) declarations (default)"
    verbose: "Include comments for ignored extern(D) declarations"
    "?": "List C++ header generation modes"
    h: "List C++ header generation modes"
    help: "List C++ header generation modes"
}

# Console color modes for `-color`.
const D_COLOR = {
    auto: "Enable ANSI colors when connected to a terminal"
    on: "Always emit ANSI colored diagnostics"
    off: "Never emit ANSI colored diagnostics"
}

# Target CPU microarchitectures for DMD `-mcpu`.
const D_MCPU = {
    baseline: "Minimum baseline architecture for target platform"
    avx: "Generate AVX instructions instead of SSE"
    avx2: "Generate AVX2 instructions"
    native: "Optimize for the host CPU microarchitecture"
    "?": "List supported CPU architectures"
    h: "List supported CPU architectures"
    help: "List supported CPU architectures"
}

# Target operating systems for DMD `-os`.
const D_OS = {
    host: "Target the host operating system (default)"
    linux: "GNU/Linux target"
    windows: "Microsoft Windows target"
    osx: "Apple macOS / OS X target"
    freebsd: "FreeBSD target"
    openbsd: "OpenBSD target"
    dragonflybsd: "DragonFly BSD target"
    solaris: "Solaris / illumos target"
    hurd: "GNU Hurd target"
}

# DWARF debug format versions for `-gdwarf`.
const D_GDWARF = {
    "3": "Emit DWARF v3 debug information (default)"
    "4": "Emit DWARF v4 debug information"
    "5": "Emit DWARF v5 debug information"
}

# Microsoft C runtime libraries for `-mscrtlib`.
export const D_MSCRTLIB = {
    libcmt: "Static release Universal CRT (default)"
    libcmtd: "Static debug Universal CRT"
    msvcrt: "Dynamic DLL release Universal CRT"
    msvcrtd: "Dynamic DLL debug Universal CRT"
}

# Diagnostic modes for `-verrors`.
const D_VERRORS = {
    context: "Display offending source line and caret with errors"
    simple: "Omit offending source line context"
    spec: "Display gagged errors from speculative __traits(compiles, ...)"
}

# Exported preview feature name type shared with `ldc2`.
export type d-preview-name = string@$D_PREVIEWS

# Exported revert feature name type shared with `ldc2`.
export type d-revert-name = string@$D_REVERTS

# Exported transition diagnostic name type shared with `ldc2`.
export type d-transition-name = string@$D_TRANSITIONS

# Exported bounds-check mode type shared with `ldc2`.
export type d-boundscheck-mode = string@$D_BOUNDSCHECK

# Exported check-action mode type shared with `ldc2`.
export type d-checkaction-mode = string@$D_CHECKACTION

# Exported C++ standard mode type shared with `ldc2`.
export type d-extern-std = string@$D_EXTERN_STD

# Exported Windows dllimport mode type shared with `ldc2`.
export type d-dllimport-mode = string@$D_DLLIMPORT

# Exported symbol visibility mode type shared with `ldc2`.
export type d-visibility-mode = string@$D_VISIBILITY

# Exported diagnostic format style type shared with `ldc2`.
export type d-verror-style = string@$D_VERROR_STYLE

# Exported identifier character table type shared with `ldc2`.
export type d-identifiers-table = string@$D_IDENTIFIERS

# Exported `-check=<action>[=on|off|safeonly]` specification shared with `ldc2`.
export type d-check-spec = [action: string@$D_CHECK_TARGETS ("=" state: string@$D_CHECK_STATES)?] | string@$D_CHECK_GLOBAL

# Exported `-mv=<package.module>=<filespec>` module path mapping shared with `ldc2`.
export type d-mv-spec = [module: text "=" filespec: path]

# Exported `-mscrtlib` preset or custom CRT library name shared with `ldc2`.
export type d-mscrtlib-val = string@$D_MSCRTLIB | [custom: string]

# `-verrors=<count|context|simple|spec>` value type.
type dmd-verrors-val = [limit: int] | string@$D_VERRORS

# Directory argument optionally glued with `=` (`-I=dir` or `-Idir`).
type dmd-opt-eq-dir = [("=")? dir: directory]

# File path argument optionally glued with `=` (`-Df=file` or `-Dffile`).
type dmd-opt-eq-path = [("=")? file: path]

# String argument optionally glued with `=` (`-L=-lz` or `-L-lz`).
type dmd-opt-eq-str = [("=")? val: string]

# Complete DMD single-dash option suite from `compiler/src/dmd/cli.d`.
type dmd-compiler-flags = (
    -allinst  # Generate code for all template instantiations
    -betterC  # Compile in D betterC subset without druntime/TypeInfo
    -boundscheck=: d-boundscheck-mode  # Configure array bounds checks (on, safeonly, off)
    -c  # Compile source files to object code without linking
    -check*=: d-check-spec  # Enable or disable individual runtime checks
    -checkaction=: d-checkaction-mode  # Runtime behavior on assert/bounds/switch failure
    -checkactionfinally=: string@$D_ON_OFF  # Emit finally blocks when try body is nothrow
    -color[=]: string@$D_COLOR  # Enable or disable colored console diagnostics
    -conf=: path  # Use specified dmd.conf / sc.ini configuration file
    -cov[=]: int | string@[ctfe]  # Enable code coverage analysis (ctfe or required % integer)
    -cpp=: path  # C preprocessor executable to invoke for ImportC files
    -D  # Generate Ddoc HTML documentation from source comments
    "-Dd<dir>": dmd-opt-eq-dir  # Write generated Ddoc documentation files to directory
    "-Df<file>": dmd-opt-eq-path  # Write generated Ddoc documentation to filename
    -d  # Silently allow deprecated language features and symbols
    -de  # Treat usage of deprecated features or symbols as errors
    -dw  # Emit deprecation messages when deprecated symbols are used (default)
    -debug[=]*: int@[1 2] | string  # Compile in debug blocks (optionally by level or identifier)
    -debuglib=: string  # Default library linked when compiling with debug symbols
    -defaultlib=: string  # Default library linked in non-debug builds
    -deps[=]: path  # Print module dependencies or write import graph to file
    -dllimport=: d-dllimport-mode  # Select Windows implicit dllimport symbol mode
    -edition[=]*: string  # Set D language edition year (e.g. 2024[file.d])
    -extern-std=: d-extern-std  # Set C++ name mangling and ABI compatibility standard
    -extI*=: directory  # External import search directory for dllimport modules
    -fIBT  # Generate Intel CET Indirect Branch Tracking instructions
    -fPIC  # Generate position-independent shared library code
    -fPIE  # Generate position-independent executable code
    -pic  # Generate position-independent code
    -pie  # Generate position-independent executable
    -ftime-trace  # Record Chrome Trace JSON compile-time profiling report
    -ftime-trace-granularity=: int  # Minimum event duration in microseconds for -ftime-trace
    -ftime-trace-file=: path  # Output destination path for -ftime-trace JSON
    -g  # Emit native DWARF or CodeView symbolic debug info
    -gdwarf=: string@$D_GDWARF  # Emit DWARF symbolic debug info of version 3, 4, or 5
    -gf  # Emit debug info for all referenced types across imported modules
    -gs  # Always emit function stack frames
    -gx  # Emit stack-stomp overwrite code on function exit
    -H  # Generate D interface (.di) header file
    -HC[=]: string@$D_HC_MODES  # Emit C++ header equivalent to stdout (silent or verbose)
    -HCd=: directory  # Directory for generated C++ header file
    -HCf=: path  # Write generated C++ header to filename instead of stdout
    "-Hd<dir>": dmd-opt-eq-dir  # Write generated D interface (.di) files to directory
    "-Hf<file>": dmd-opt-eq-path  # Write generated D interface (.di) header to filename
    "-I<dir>"*: dmd-opt-eq-dir  # Add module import search directory (-I=dir or -Idir)
    -i[=]*: string  # Automatically compile imported modules matching pattern
    -identifiers=: d-identifiers-table  # Non-ASCII identifier table for D code
    -identifiers-importc=: d-identifiers-table  # Non-ASCII identifier table for ImportC code
    -ignore  # Ignore unsupported pragmas (legacy compatibility flag)
    -inline  # Perform function inlining optimization
    "-J<dir>"*: dmd-opt-eq-dir  # Add directory searched by import("file") expressions
    "-L<flag>"*: dmd-opt-eq-str  # Pass flag directly to the system linker (-L=flag or -Lflag)
    -lib  # Generate static archive library instead of object/executable
    -lowmem  # Enable garbage collection inside the compiler to reduce RAM usage
    -m32  # Compile 32-bit x86 code
    -m32mscoff  # Compile 32-bit Windows MS-COFF object files
    -m64  # Compile 64-bit x86-64 code
    -marm64  # Compile 64-bit ARM64 macOS code
    -main  # Synthesize an empty default main() entry point (e.g. with -unittest)
    -makedeps[=]: path  # Emit Makefile-format dependencies to file or stdout
    -man  # Open online DMD manual page in default browser
    -map  # Generate linker .map symbol map file
    -mcpu=: string@$D_MCPU  # Target CPU instruction set architecture
    -mixin=: path  # Expand string/template mixins into debug file
    -mscrtlib=: d-mscrtlib-val  # Reference specified Windows MS CRT library
    -mv*=: d-mv-spec  # Map package.module name directly to source filespec
    -noboundscheck  # Disable all array bounds checking (deprecated alias for -boundscheck=off)
    -nothrow  # Assume no Exceptions are thrown and omit stack unwinding tables
    -nothrow-optimizations  # Allow skipping finally destructors when Error unwinds nothrow
    -O  # Enable backend code optimizations
    -o-  # Suppress writing object files to disk
    -od=: directory  # Directory for generated object and library files
    -of=: path  # Output executable, shared library, or object filename
    -op  # Preserve relative source directory hierarchy for output files
    -oq  # Name output object files using fully qualified module names
    -os=: string@$D_OS  # Override target operating system
    "-P<flag>"*: dmd-opt-eq-str  # Pass flag to C preprocessor for ImportC
    -preview*=: d-preview-name  # Enable upcoming D language DIP or preview feature
    -profile[=]: string@[gc]  # Instrument code for runtime call profiling or GC allocation profiling
    -release  # Disable contracts/asserts and keep bounds checks in @safe only
    -revert*=: d-revert-name  # Revert a previously enabled D language change
    -shared  # Generate shared dynamic library (.so, .dylib, .dll)
    -target=: string  # Cross-compilation target triple (<arch>-<vendor>-<os>-<cenv>)
    -transition*=: d-transition-name  # Emit diagnostics assisting with a language transition
    -unittest  # Compile in unittest blocks and enable assertions
    -unittest-roots  # Compile in unittest blocks for root command-line modules only
    -v  # Print verbose compiler pass trace
    -vasm[=]: string  # Disassemble generated machine code for functions (optional filter)
    -vcolumns  # Include character column numbers in diagnostic locations
    -verror-style=: d-verror-style  # Set diagnostic message format (digitalmars, gnu, sarif)
    -verror-supplements=: int  # Maximum supplemental notes shown per error (0 = unlimited)
    -verrors*=: dmd-verrors-val  # Max error count or diagnostic mode (context, simple, spec)
    -version*=: int@[1 2] | string  # Enable conditional version(ident) blocks
    -vgc  # Report all hidden and explicit GC heap allocations
    -visibility=: d-visibility-mode  # Set default symbol export visibility
    -vtls  # List all variables allocated in thread-local storage
    -vtemplates[=]: string@[list-instances]  # Print template instantiation statistics
    -w  # Enable warnings and treat them as fatal errors
    -wi  # Enable informational warnings without halting compilation
    -wo  # Warn on usage of obsolete features
    -X  # Emit JSON symbol description file (.json)
    -Xf=: path  # Write JSON symbol description to specified path
    -Xcc*=: string  # Pass driver flag to C compiler linker driver
    --help(-h)  # Display DMD command-line help and exit
    --version  # Print DMD compiler version and exit
)

# Compile and link D source, interface, ImportC, object, or response files.
@example "Build a D source file" "dmd <path_to_source_d>"
@example "Generate code for all template instantiations" "dmd -allinst"
@example "Control bounds checking" "dmd -boundscheck=<on_safeonly_off>"
@example "List information on all available checks" "dmd -check=<h_help>"
@example "Turn on colored console output" "dmd -color"
export extern dmd [
    ...dmd-compiler-flags
    -run: (srcfile: path, --, ...args: string)  # Compile, link, and run the program without leaving artifacts, passing it the remaining words
    ...files: path  # D sources (.d, .di), ImportC (.c, .i), objects, libraries, or @cmdfile
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
