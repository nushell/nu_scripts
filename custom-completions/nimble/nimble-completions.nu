# Completions for Nimble (`nimble`), Nim's package manager and build runner.

# --- The Nim compiler options nimble passes on ------------------------------------------------

# Switch states accepted by Nim boolean compiler options.
const NIM_ON_OFF = {
    on: "Enable compiler switch"
    off: "Disable compiler switch"
}

# Optimization levels for `--opt`.
const NIM_OPT = {
    none: "Disable optimization passes"
    speed: "Optimize generated code for execution speed"
    size: "Optimize generated code for binary size"
}

# Memory management strategies for `--mm` and `--gc`.
const NIM_MM = {
    orc: "Cycle-collecting ARC memory manager (default)"
    arc: "Deterministic reference-counting without cycle collector"
    atomicArc: "Thread-safe atomic reference counting"
    refc: "Deferred thread-local reference counting GC"
    markAndSweep: "Stop-the-world mark-and-sweep GC"
    boehm: "Boehm conservative garbage collector"
    go: "Go runtime garbage collector"
    regions: "Stack/region-based memory manager"
    stack: "Alias for region-based stack memory manager"
    hooks: "Emit destructor hooks only without runtime allocator"
    none: "Manual memory management with no GC"
}

# Exception handling backends for `--exceptions`.
const NIM_EXCEPTIONS = {
    goto: "Deterministic zero-cost goto-based exceptions"
    setjmp: "C setjmp/longjmp exception handling"
    cpp: "Native C++ exception handling"
    quirky: "Quirky lightweight exception mode"
}

# Application output targets for `--app`.
const NIM_APP = {
    console: "Console application executable (default)"
    gui: "GUI application executable without console window"
    lib: "Shared dynamic library (.so, .dylib, .dll)"
    staticlib: "Static archive library (.a, .lib)"
}

# Identifier style checking modes for `--styleCheck`.
const NIM_STYLE_CHECK = {
    off: "Disable identifier style checking"
    hint: "Report style mismatches as compiler hints"
    warning: "Report style mismatches as compiler warnings"
    error: "Reject style mismatches as compile errors"
    usages: "Enforce consistent identifier style across usages"
}

# C and C++ backend compilers for `--cc`.
const NIM_CC = {
    gcc: "GNU Compiler Collection (gcc/g++)"
    clang: "LLVM Clang C/C++ compiler"
    llvm_gcc: "LLVM-GCC compiler frontend"
    clang_cl: "LLVM clang-cl MSVC-compatible compiler"
    vcc: "Microsoft Visual C++ compiler (cl.exe)"
    tcc: "Tiny C Compiler"
    bcc: "Borland C++ compiler"
    dmc: "Digital Mars C/C++ compiler"
    wcc: "Open Watcom C/C++ compiler"
    icc: "Intel C/C++ compiler (Linux/macOS)"
    icl: "Intel C/C++ compiler (Windows)"
    ucc: "Generic POSIX UNIX C compiler"
    nintendoSwitch: "Nintendo Switch DevkitA64 GCC toolchain"
}

# Target operating systems from `compiler/platform.nim`.
const NIM_OS = {
    linux: "GNU/Linux operating system"
    macosx: "Apple macOS / Darwin"
    windows: "Microsoft Windows"
    freebsd: "FreeBSD operating system"
    openbsd: "OpenBSD operating system"
    netbsd: "NetBSD operating system"
    dragonfly: "DragonFly BSD"
    solaris: "Oracle Solaris / SunOS"
    illumos: "illumos UNIX"
    android: "Google Android NDK target"
    ios: "Apple iOS target"
    haiku: "Haiku OS"
    aix: "IBM AIX"
    nintendoswitch: "Nintendo Switch Horizon OS"
    freertos: "FreeRTOS real-time OS"
    zephyr: "Zephyr RTOS"
    nuttx: "Apache NuttX RTOS"
    standalone: "Freestanding bare-metal target (no OS)"
    nimvm: "Nim compile-time VM target"
    js: "JavaScript runtime environment"
    any: "OS-independent target"
    dos: "MS-DOS / FreeDOS"
    os2: "IBM OS/2"
    qnx: "BlackBerry QNX Neutrino"
    vxworks: "Wind River VxWorks"
    genode: "Genode OS Framework"
}

# Target CPU architectures from `compiler/platform.nim`.
const NIM_CPU = {
    amd64: "64-bit x86-64 (Intel/AMD)"
    i386: "32-bit x86 architecture"
    arm64: "64-bit ARMv8 AArch64"
    arm: "32-bit ARM architecture"
    riscv64: "64-bit RISC-V (RV64)"
    riscv32: "32-bit RISC-V (RV32)"
    wasm32: "32-bit WebAssembly"
    wasm64: "64-bit WebAssembly"
    powerpc64el: "64-bit PowerPC little-endian"
    powerpc64: "64-bit PowerPC big-endian"
    powerpc: "32-bit PowerPC"
    loongarch64: "64-bit LoongArch"
    s390x: "64-bit IBM System/390 z/Architecture"
    mips64el: "64-bit MIPS little-endian"
    mips64: "64-bit MIPS big-endian"
    mipsel: "32-bit MIPS little-endian"
    mips: "32-bit MIPS big-endian"
    sparc64: "64-bit SPARCv9"
    sparc: "32-bit SPARC"
    avr: "8/16-bit Microchip AVR microcontroller"
    msp430: "16-bit TI MSP430 microcontroller"
    esp: "Espressif Xtensa ESP32/ESP8266"
    e2k: "64-bit MCST Elbrus 2000"
    alpha: "64-bit DEC Alpha"
    m68k: "32-bit Motorola 68000"
    hppa: "32-bit HP PA-RISC"
    ia64: "64-bit Intel Itanium"
    js: "JavaScript virtual target"
    nimvm: "Nim VM bytecode target"
    vm: "Generic 32-bit VM target"
}

# Verbosity levels for `--verbosity`.
const NIM_VERBOSITY = {
    "0": "Minimal compiler output"
    "1": "Default compiler output"
    "2": "Verbose progress and configuration output"
    "3": "Debug-level compiler diagnostics"
}

# Debugger symbol modes for `--debugger`.
const NIM_DEBUGGER = {
    native: "Emit native DWARF/CodeView debug info"
    gdb: "Emit GDB/LLDB C debug info"
    on: "Enable native debugger symbols"
    off: "Disable debugger symbols"
}

# Incremental compilation modes for `--incremental` and `--symbolFiles`.
const NIM_IC = {
    on: "Enable incremental symbol files"
    off: "Disable incremental symbol files"
    writeonly: "Write symbol files without reading cached ones"
    readonly: "Read cached symbol files without updating"
    v2: "Use v2 incremental compilation engine"
    stress: "Incremental compilation stress-test mode"
}

# Backend targets for `--backend`.
const NIM_BACKEND = {
    c: "Compile via ANSI C backend"
    cpp: "Compile via C++ backend"
    objc: "Compile via Objective-C backend"
    js: "Compile to JavaScript"
}

# File path formatting in diagnostics for `--filenames`.
const NIM_FILENAMES = {
    abs: "Display absolute file paths in diagnostics"
    canonical: "Display canonicalized file paths"
    legacyRelProj: "Display paths relative to project directory"
}

# Progress indicator modes for `--processing`.
const NIM_PROCESSING = {
    dots: "Show progress as dots"
    filenames: "Show each processed filename"
    off: "Hide module processing progress"
}

# Experimental language features for `--experimental`.
const NIM_EXPERIMENTAL = {
    implicitDeref: "Automatic dereferencing of pointer types"
    dotOperators: "User-defined dot field/call operators"
    callOperator: "User-defined () call operators"
    parallel: "Structured parallel spawn blocks"
    destructor: "Custom destructor and move hooks"
    notnil: "Compile-time non-nil pointer checking"
    codeReordering: "Order-independent top-level declarations"
    compiletimeFFI: "Allow FFI calls inside compile-time VM"
    vmopsDanger: "Enable unsafe compile-time VM operations"
    strictFuncs: "Strict deep mutation checks in func routines"
    views: "Borrowed view and openArray types"
    strictNotNil: "Flow-sensitive nil safety analysis"
    overloadableEnums: "Allow identically named enum fields across types"
    strictEffects: "Strict raise and tag effect tracking"
    unicodeOperators: "Allow custom Unicode operator identifiers"
    flexibleOptionalParams: "Allow optional parameters before required ones"
    strictDefs: "Check definite assignment of local variables"
    strictCaseObjects: "Safe case-object branch transitions"
}

# Compiler hint identifiers from `compiler/lineinfos.nim`.
const NIM_HINTS = {
    All: "All compiler hints"
    Success: "Compilation succeeded summary"
    SuccessX: "Detailed build metrics on compilation success"
    CC: "C compiler invocation lines"
    XDeclaredButNotUsed: "Symbol declared but never referenced"
    DuplicateModuleImport: "Module imported more than once"
    XCannotRaiseY: "Routine listed exception it cannot raise"
    ConvToBaseNotNeeded: "Redundant upcast conversion to base object"
    ConvFromXtoItselfNotNeeded: "Redundant self-type conversion"
    ExprAlwaysX: "Expression evaluates to a constant boolean"
    QuitCalled: "Compile-time quit() invocation"
    Processing: "Module compilation progress"
    ProcessingStmt: "Top-level statement compilation progress"
    CodeBegin: "Start of generated code listing"
    CodeEnd: "End of generated code listing"
    Conf: "Loaded configuration file notification"
    Path: "Added module search path notification"
    CondTrue: "Condition is statically always true"
    CondFalse: "Condition is statically always false"
    Name: "Identifier naming convention hint"
    Pattern: "Term-rewriting template pattern match"
    Exec: "External command execution notification"
    Link: "Linker invocation notification"
    Dependency: "Module dependency notification"
    Source: "Echo of the offending source line"
    Performance: "Performance optimization opportunity"
    StackTrace: "Compiler hint stack trace"
    GCStats: "Garbage collector statistics"
    GlobalVar: "Global variable declaration notice"
    ExpandMacro: "Macro expansion trace"
    User: "User pragma {.hint.} message"
    UserRaw: "Unformatted user pragma {.hint.} message"
    ExtendedContext: "Extended instantiation context"
    UnknownRaises: "Forward declaration without explicit .raises"
    MsgOrigin: "Compiler diagnostic origin location"
    DeclaredLoc: "Symbol declaration location note"
}

# Compiler warning identifiers from `compiler/lineinfos.nim`.
const NIM_WARNINGS = {
    All: "All compiler warnings"
    CannotOpenFile: "Unable to open optional file"
    OctalEscape: "Deprecated octal escape prefix"
    XIsNeverRead: "Variable assigned or declared but never read"
    XmightNotBeenInit: "Variable may be read before initialization"
    Deprecated: "Usage of deprecated symbol or pragma"
    ConfigDeprecated: "Deprecated configuration file location"
    DotLikeOps: "Ambiguous dot-like operator spacing"
    SmallLshouldNotBeUsed: "Single-letter 'l' identifier resembles '1'"
    UnknownMagic: "Unrecognized compiler magic name"
    RedefinitionOfLabel: "Duplicate RST documentation label"
    UnknownSubstitutionX: "Unknown RST substitution reference"
    AmbiguousLink: "Ambiguous documentation hyperlink"
    BrokenLink: "Broken documentation hyperlink"
    LanguageXNotSupported: "Unsupported code-block highlight language in docs"
    FieldXNotSupported: "Unsupported RST field list tag"
    UnusedImportdoc: "Unused importdoc reference in documentation"
    warnRstStyle: "RST style conformance warning"
    CommentXIgnored: "Misplaced doc comment ignored"
    UseBase: "Method missing {.base.} pragma"
    WriteToForeignHeap: "Write across thread-local heap boundary"
    UnsafeCode: "Unsafe language construct usage"
    UnusedImport: "Imported module is not used"
    InheritFromException: "Inheriting directly from root Exception"
    EachIdentIsTuple: "Tuple unpacking identifier warning"
    UnsafeSetLen: "setLen on non-default-initializable type"
    UnsafeDefault: "Type lacks safe default initialization value"
    ProveInit: "Cannot statically prove variable initialization"
    ProveField: "Cannot statically prove case-object field validity"
    ProveIndex: "Cannot statically prove array index bounds"
    UnreachableElse: "Exhaustive branches make else unreachable"
    UnreachableCode: "Dead code after return or noReturn call"
    IndexCheck: "Static out-of-bounds index check warning"
    GcUnsafe: "Procedure is not GC-safe"
    GcUnsafe2: "Detailed GC-unsafety reason"
    Uninit: "Recommend explicit initialization"
    GcMem: "Expression allocates GC-managed memory"
    Destructor: "Destructible type in non-destructible context"
    LockLevel: "Lock-level ordering mismatch"
    ResultShadowed: "Local variable shadows implicit result"
    Spacing: "Inconsistent operator whitespace"
    CaseTransition: "Unsafe in-place case-object discriminator change"
    CycleCreated: "Reference cycle detected"
    ObservableStores: "Observable store to shared location"
    StrictNotNil: "Potential nil dereference under strict checking"
    ResultUsed: "Implicit result variable used"
    CannotOpen: "Cannot open target path"
    FileChanged: "Source file changed during compilation"
    EnumConv: "Suspicious integer-to-enum conversion"
    AnyEnumConv: "Enum conversion notice"
    HoleEnumConv: "Conversion to enum with non-contiguous holes"
    CStringConv: "Implicit conversion to cstring"
    PtrToCstringConv: "Unsafe pointer-to-cstring conversion"
    Effect: "Effect system warning"
    AboveMaxSizeSet: "Set type exceeds maximum bitset size"
    ImplicitTemplateRedefinition: "Implicit template redefinition without .redefine"
    UnnamedBreak: "Deprecated unnamed break statement"
    StmtListLambda: "Deprecated statement-list anonymous proc"
    BareExcept: "Bare except clause catching all defects"
    ImplicitDefaultValue: "Implicit default parameter initialization"
    IgnoredSymbolInjection: "Injected symbol ignored in hygiene scope"
    StdPrefix: "Standard library import missing std/ prefix"
    UnknownNotes: "Unknown warning or hint name in pragma"
    LongLiterals: "Oversized numeric literal"
    User: "User pragma {.warning.} message"
    GlobalVarConstructorTemporary: "Global initialization uses temporary"
    ImplicitRangeConversion: "Implicit narrowing range conversion"
    SystemRangeConversion: "System range conversion warning"
    InvalidCmpOp: "Invalid comparison operator definition"
    NotCmp: "Precedence hazard with not before comparison"
}

# Standard conditional defines merged with project `nim.cfg` / `config.nims`.
const NIM_BUILTIN_DEFINES = {
    release: "Enable release build optimizations and disable runtime assertions"
    danger: "Disable all runtime safety checks and assertions"
    ssl: "Enable OpenSSL TLS networking support"
    useMalloc: "Use C stdlib malloc/free instead of Nim TLSF allocator"
    nimPreviewSlimSystem: "Exclude deprecated re-exports from system module"
    nimStrictDefs: "Enable definite-assignment checking"
    noSignalHandler: "Disable Nim built-in crash signal handler"
    checkAbi: "Verify C struct layout sizes against Nim FFI declarations"
    mingw: "Cross-compile for Windows using MinGW-w64 toolchain"
    emscripten: "Compile for WebAssembly/JS via Emscripten"
    nodejs: "Target Node.js in the JavaScript backend"
    nimDebugDlOpen: "Log dynamic library loading errors via dlerror"
}

# Conditional symbols from `nim.cfg`, `config.nims`, `nim.nims` and built-in defines.
@refresh --watch [nim.cfg config.nims nim.nims]
def nim-cfg-defines []: nothing -> table<name: string, description: string> {
    let cfg_files = ([nim.cfg config.nims nim.nims] | where {|f| $f | path exists })
    let local_defs = ($cfg_files | each {|f|
        let content = (try { open --raw $f } catch { "" })
        let d_flags = ($content | parse --regex '(?:--define|-d)[:=]([A-Za-z0-9_]+)' | get capture0 | each {|n| {name: $n, description: $"Defined in ($f)"} })
        let sw_flags = ($content | parse --regex 'switch\s*\(\s*"(?:define|d)"\s*,\s*"([A-Za-z0-9_]+)' | get capture0 | each {|n| {name: $n, description: $"Switch in ($f)"} })
        let cond_flags = ($content | parse --regex 'defined\s*\(\s*([A-Za-z0-9_]+)\s*\)' | get capture0 | each {|n| {name: $n, description: $"Checked in ($f)"} })
        $d_flags | append $sw_flags | append $cond_flags
    } | flatten)
    $local_defs | append ($NIM_BUILTIN_DEFINES | transpose name description) | uniq-by name
}

# Optional `:on|off` or `=on|off` suffix on boolean compiler switches.
type nim-toggle = [((":" | "=") state: string@$NIM_ON_OFF)?]

# Required `:on|off` or `=on|off` suffix.
type nim-on-off-val = [(":" | "=") state: string@$NIM_ON_OFF]

# Glued `:value` or `=value` string argument.
type nim-str-val = [(":" | "=") val: string]

# Glued `:int` or `=int` integer argument.
type nim-int-val = [(":" | "=") count: int]

# Glued `:path` or `=path` file argument.
type nim-path-val = [(":" | "=") file: path]

# Glued `:dir` or `=dir` directory argument.
type nim-dir-val = [(":" | "=") dir: directory]

# Glued `--opt:none|speed|size` or `--opt=...` value.
type nim-opt-val = [(":" | "=") level: string@$NIM_OPT]

# Glued `--mm:orc|arc|...` or `--gc:...` value.
type nim-mm-val = [(":" | "=") gc: string@$NIM_MM]

# Glued `--exceptions:goto|setjmp|cpp|quirky` value.
type nim-exc-val = [(":" | "=") model: string@$NIM_EXCEPTIONS]

# Glued `--app:console|gui|lib|staticlib` value.
type nim-app-val = [(":" | "=") kind: string@$NIM_APP]

# Glued `--styleCheck:off|hint|warning|error|usages` value.
type nim-style-val = [(":" | "=") mode: string@$NIM_STYLE_CHECK]

# Glued `--cc:gcc|clang|vcc|tcc|...` value with open fallback for custom compilers.
type nim-cc-val = [(":" | "=") compiler: string@$NIM_CC] | [(":" | "=") custom: string]

# Glued `--os:...` target OS value.
type nim-os-val = [(":" | "=") os: string@$NIM_OS]

# Glued `--cpu:...` target CPU value.
type nim-cpu-val = [(":" | "=") cpu: string@$NIM_CPU]

# Glued `--verbosity:0..3` value.
type nim-verbosity-val = [(":" | "=") level: string@$NIM_VERBOSITY]

# Glued `--debugger:native|gdb|on|off` value.
type nim-debugger-val = [((":" | "=") mode: string@$NIM_DEBUGGER)?]

# Glued `--incremental` / `--symbolFiles` value.
type nim-ic-val = [(":" | "=") mode: string@$NIM_IC]

# Glued `--backend:c|cpp|objc|js` value.
type nim-backend-val = [(":" | "=") backend: string@$NIM_BACKEND]

# Glued `--filenames:abs|canonical|legacyRelProj` value.
type nim-filenames-val = [(":" | "=") fmt: string@$NIM_FILENAMES]

# Glued `--processing:dots|filenames|off` value.
type nim-processing-val = [(":" | "=") mode: string@$NIM_PROCESSING]

# Glued `--experimental:<feature>` optional value.
type nim-experimental-val = [((":" | "=") feature: string@$NIM_EXPERIMENTAL)?]

# Glued `-d:<symbol>[:<val>]` / `--define:<symbol>[=<val>]` value.
type nim-define-val = [(":" | "=") sym: string@nim-cfg-defines.name ((":" | "=") val: string)?] | [(":" | "=") custom: string ((":" | "=") val: string)?]

# Glued `-u:<symbol>` / `--undef:<symbol>` value.
type nim-undef-val = [(":" | "=") sym: string@nim-cfg-defines.name] | [(":" | "=") custom: string]

# Glued `--hint[<name>]:on|off` or `--hint:on|off` control specifier.
type nim-hint-ctl = ["[" name: string@$NIM_HINTS "]" (":" | "=") state: string@$NIM_ON_OFF] | [(":" | "=") state: string@$NIM_ON_OFF]

# Glued `--warning[<name>]:on|off` or `--warning:on|off` control specifier.
type nim-warning-ctl = ["[" name: string@$NIM_WARNINGS "]" (":" | "=") state: string@$NIM_ON_OFF] | [(":" | "=") state: string@$NIM_ON_OFF]

# Glued `--putenv:KEY=VAL` environment assignment.
type nim-putenv-val = [(":" | "=") key: string@env "=" val: string] | [(":" | "=") raw: string "=" val: string]

# Glued `--track:FILE,LINE,COL` source tracking location.
type nim-track-val = [(":" | "=") file: path "," line: int "," col: int]

# Options of the Nim compiler
type nim-compiler-flags = (
    "--opt<val>": nim-opt-val  # Optimization mode (none, speed, size)
    "--mm<val>": nim-mm-val  # Memory management strategy (orc, arc, refc, none, ...)
    "--gc<val>": nim-mm-val  # Garbage collector / memory manager alias
    "--threads<val>": nim-toggle  # Enable multithreading support
    "--tlsEmulation<val>": nim-toggle  # Emulate thread-local storage
    "--exceptions<val>": nim-exc-val  # Exception handling implementation
    "--os<val>": nim-os-val  # Target operating system for cross-compilation
    "--cpu<val>": nim-cpu-val  # Target CPU architecture for cross-compilation
    "--backend<val>": nim-backend-val  # Code generation backend
    "-b<val>": nim-backend-val  # Short alias for --backend
    "-d<def>"*: nim-define-val  # Define conditional symbol (-d:release, -d:key:val)
    "--define<def>"*: nim-define-val  # Define conditional compilation symbol
    "-u<sym>"*: nim-undef-val  # Undefine conditional compilation symbol
    "--undef<sym>"*: nim-undef-val  # Undefine conditional compilation symbol
    "-p<dir>"*: nim-dir-val  # Add module search path directory
    "--path<dir>"*: nim-dir-val  # Add module search path directory
    "--nimblePath<dir>"*: nim-dir-val  # Add Nimble package search path
    "--noNimblePath<val>": nim-toggle  # Disable Nimble package search path
    "--clearNimblePath<val>": nim-toggle  # Clear all Nimble search paths
    "--excludePath<dir>"*: nim-dir-val  # Exclude directory from module search paths
    "--nimcache<dir>": nim-dir-val  # Directory for generated C/C++ cache artifacts
    "-o<file>": nim-path-val  # Output executable or library filename
    "--out<file>": nim-path-val  # Output executable or library filename
    "--outdir<dir>": nim-dir-val  # Output directory for compiled binary
    "--useNimcache<val>": nim-toggle  # Place output binary inside nimcache
    "--app<val>": nim-app-val  # Output application type (console, gui, lib, staticlib)
    -r  # Run compiled application immediately
    "--run<val>": nim-toggle  # Run compiled application immediately
    "--eval<code_str>": nim-str-val  # Evaluate Nim expression directly
    "--panics<val>": nim-toggle  # Turn recoverable defects into hard panics
    "-x<val>": nim-toggle  # Toggle all runtime safety checks
    "--checks<val>": nim-toggle  # Toggle all runtime safety checks
    "--boundChecks<val>": nim-toggle  # Toggle array/seq bounds checks
    "--staticBoundChecks<val>": nim-toggle  # Toggle compile-time bounds checks
    "--overflowChecks<val>": nim-toggle  # Toggle arithmetic overflow/underflow checks
    "--rangeChecks<val>": nim-toggle  # Toggle range subtype checks
    "--floatChecks<val>": nim-toggle  # Toggle floating-point NaN/Inf checks
    "--nanChecks<val>": nim-toggle  # Toggle floating-point NaN checks
    "--infChecks<val>": nim-toggle  # Toggle floating-point infinity checks
    "--objChecks<val>": nim-toggle  # Toggle object conversion type checks
    "--fieldChecks<val>": nim-toggle  # Toggle case-object variant field checks
    "--refChecks<val>": nim-toggle  # Toggle legacy ref safety checks
    "--nilChecks<val>": nim-toggle  # Toggle nil dereference checks
    "-a<val>": nim-toggle  # Toggle doAssert/assert checks
    "--assertions<val>": nim-toggle  # Toggle runtime assertion checks
    "-w<val>": nim-toggle  # Toggle all compiler warnings
    "--warnings<val>": nim-toggle  # Toggle all compiler warnings
    "--hints<val>": nim-toggle  # Toggle all compiler hints
    "--warning<ctl>"*: nim-warning-ctl  # Toggle specific warning (--warning[Name]:on|off)
    "--warningAsError<ctl>"*: nim-warning-ctl  # Treat specific warning as error
    "--hint<ctl>"*: nim-hint-ctl  # Toggle specific hint (--hint[Name]:on|off)
    "--hintAsError<ctl>"*: nim-hint-ctl  # Treat specific hint as error
    "--styleCheck<val>": nim-style-val  # Identifier spelling style enforcement
    "--showAllMismatches<val>": nim-toggle  # Show every overload mismatch candidate
    "--spellSuggest<val>": nim-int-val  # Limit identifier spelling suggestions
    "--stackTrace<val>": nim-toggle  # Emit runtime stack-trace instrumentation
    "--stackTraceMsgs<val>": nim-toggle  # Include custom messages in stack traces
    "--excessiveStackTrace<val>": nim-toggle  # Use full paths in stack traces
    "--lineTrace<val>": nim-toggle  # Emit line-number tracing info
    "--lineDir<val>": nim-toggle  # Emit #line directives in generated C code
    "--debuginfo<val>": nim-toggle  # Emit C-level debug symbols
    -g  # Emit native debugger information
    "--debugger<val>": nim-debugger-val  # Configure native/GDB debug symbols
    "--embedsrc<val>": nim-toggle  # Embed original Nim source comments in C output
    -c  # Compile only; do not invoke linker
    "--compileOnly<val>": nim-toggle  # Generate C/object files without linking
    "--noLinking<val>": nim-toggle  # Compile generated code without linking
    "--noMain<val>": nim-toggle  # Omit generation of C main() entry point
    -f  # Force full rebuild of all modules
    "--forceBuild<val>": nim-toggle  # Force full rebuild ignoring cached objects
    --project  # Compile entire project directory or package
    "--cc<val>": nim-cc-val  # Select C/C++ compiler driver
    "-t<flags>"*: nim-str-val  # Pass flag string to C compiler
    "--passC<flags>"*: nim-str-val  # Pass flag string to C compiler
    "-l<flags>"*: nim-str-val  # Pass flag string to linker
    "--passL<flags>"*: nim-str-val  # Pass flag string to linker
    "--cincludes<dir>"*: nim-dir-val  # Add C header include directory
    "--clibdir<dir>"*: nim-dir-val  # Add C library search directory
    "--clib<lib>"*: nim-str-val  # Link additional C library
    "--compile<file>"*: nim-path-val  # Compile additional C/C++ file alongside Nim
    "--link<file>"*: nim-path-val  # Link additional object or library file
    "--header<name>": [((":" | "=") hdr: string)?]  # Emit C/C++ header file for exported symbols
    "--dynlibOverride<lib>"*: nim-str-val  # Link static library instead of named dynlib
    --dynlibOverrideAll  # Disable dynamic loading for all {.dynlib.} imports
    "--import<mod>"*: nim-path-val  # Automatically import module into every compiled file
    "--include<mod>"*: nim-path-val  # Automatically include file into every compiled file
    "--nimMainPrefix<pfx>": nim-str-val  # Prefix generated NimMain entry symbol
    "--cppCompileToNamespace<ns>": [((":" | "=") ns: string)?]  # Wrap generated C++ declarations in namespace
    "--noCppExceptions<val>": nim-toggle  # Avoid C++ exceptions on C++ backend
    "--cppDefine<macro>"*: nim-str-val  # Define C preprocessor macro (#define)
    "--jsBigInt64<val>": nim-toggle  # Represent int64 using JS BigInt
    "--sourceMap<val>": nim-toggle  # Emit JavaScript source map (.map)
    "--profiler<val>": nim-toggle  # Enable built-in Nim CPU/memory profiler
    "--memTracker<val>": nim-toggle  # Enable memory write tracking
    "--hotCodeReloading<val>": nim-toggle  # Enable hot code reloading support
    "--incremental<val>": nim-ic-val  # Incremental compilation mode
    "--ic<val>": nim-ic-val  # Short alias for --incremental
    "--symbolFiles<val>": nim-ic-val  # Legacy alias for --incremental
    "--parallelBuild<count>": nim-int-val  # Number of parallel C compilation jobs (0 = auto)
    "--verbosity<val>": nim-verbosity-val  # Compiler diagnostic verbosity (0..3)
    "--errorMax<count>": nim-int-val  # Stop compilation after N errors (0 = unlimited)
    "--colors<val>": nim-toggle  # Enable ANSI colored compiler diagnostics
    "--filenames<val>": nim-filenames-val  # Path style in compiler diagnostics
    "--processing<val>": nim-processing-val  # Progress display style
    "--listCmd<val>": nim-toggle  # Print external C compiler and linker commands
    "--listFullPaths<val>": nim-toggle  # Print full paths in compiler listings
    "--declaredLocs<val>": nim-toggle  # Show symbol declaration locations in messages
    "--genScript<val>": nim-toggle  # Generate standalone C build script in nimcache
    "--genDeps<val>": nim-toggle  # Generate dependency files alongside build script
    "--genCDeps<val>": nim-toggle  # Ask C compiler to emit .d dependency files
    "--genMapping<val>": nim-toggle  # Write nim-to-C symbol mapping file
    "--asm<val>": nim-toggle  # Produce assembler listings
    "--skipCfg<val>": nim-toggle  # Do not read global nim.cfg
    "--skipUserCfg<val>": nim-toggle  # Do not read user ~/.config/nim/nim.cfg
    "--skipParentCfg<val>": nim-toggle  # Do not read parent directory nim.cfg files
    "--skipProjCfg<val>": nim-toggle  # Do not read project directory nim.cfg
    "--putenv<kv>"*: nim-putenv-val  # Set compile-time environment variable
    "--lib<dir>": nim-dir-val  # Override Nim standard library path
    "--stdinfile<file>": nim-path-val  # Virtual filename when reading source from stdin
    "--experimental<val>"*: nim-experimental-val  # Enable experimental language feature
    "--expandMacro<mac>"*: nim-str-val  # Dump expanded AST of named macro
    "--expandArc<proc>"*: nim-str-val  # Dump ARC/ORC destructor expansion of named routine
    "--profileVM<val>": nim-toggle  # Profile compile-time Nim VM execution
    "--benchmarkVM<val>": nim-toggle  # Benchmark compile-time Nim VM execution
    "--maxLoopIterationsVM<n>": nim-int-val  # Maximum loop iterations in compile-time VM
    "--maxCallDepthVM<n>": nim-int-val  # Maximum call recursion depth in compile-time VM
    "--sinkInference<val>": nim-toggle  # Enable automatic sink parameter inference
    "--cursorInference<val>": nim-toggle  # Enable automatic cursor variable inference
    "--multimethods<val>": nim-toggle  # Enable dynamic multi-methods
    "--implicitStatic<val>": nim-toggle  # Enable implicit static[T] conversion
    "--trmacros<val>": nim-toggle  # Enable term-rewriting macros
    "--patterns<val>": nim-toggle  # Alias for term-rewriting patterns
    "--deepCopy<val>": nim-toggle  # Enable runtime deepCopy hook generation
    "--track<loc>"*: nim-track-val  # Track cursor symbol at file,line,col
    "--trackDirty<loc>"*: nim-track-val  # Track modified buffer at file,line,col
)

# --- nimble ---------------------------------------------------------------------------------------

# Dependency solver backends for `--solver`.
const NIMBLE_SOLVERS = {
    sat: "Boolean SAT dependency solver (default)"
    pubgrub: "PubGrub version resolution solver"
}

# Version selection policies for `--resolver`.
const NIMBLE_RESOLVERS = {
    maxver: "Prefer highest compatible package versions (default)"
    minver: "Prefer lowest compatible package versions"
}

# `.nimble` manifest parsers for `--parser`.
const NIMBLE_PARSERS = {
    declarative: "Fast declarative AST manifest parser"
    nimvm: "Full NimVM NimScript manifest evaluator"
}

# Dependency graph formats for `nimble deps --format`.
const NIMBLE_DEPS_FORMATS = {
    plain: "Human-readable dependency tree"
    json: "Machine-readable JSON dependency graph"
}

# Custom `task <name>, "<description>"` declarations parsed from `*.nimble` in CWD.
@refresh --watch [.]
export def nimble-tasks []: nothing -> table<name: string, description: string> {
    try {
        glob *.nimble
        | each {|f|
            open --raw $f
            | lines
            | each {|line|
                $line | parse --regex '^\s*task\s+([A-Za-z0-9_]+)\s*,\s*"([^"]*)"'
            }
            | flatten
            | rename name description
        }
        | flatten
        | uniq-by name
    } catch { [] }
}

# Executable targets parsed from `bin = @[...]` and `namedBin` in `*.nimble`.
@refresh --watch [.]
export def nimble-bins []: nothing -> table<name: string, description: string> {
    try {
        glob *.nimble
        | each {|f|
            let raw = (open --raw $f)
            let list_bins = (
                $raw
                | parse --regex '(?s)\bbin\s*=\s*@\[(.*?)\]'
                | each {|m| $m.capture0 | parse --regex '"([^"]+)"' | get capture0 }
                | flatten
                | each {|b| {name: ($b | path basename), description: $"Binary target in ($f | path basename)"} }
            )
            let named_bins = (
                $raw
                | parse --regex 'namedBin\s*\[[^\]]+\]\s*=\s*"([^"]+)"'
                | get capture0
                | each {|b| {name: $b, description: $"Named binary target in ($f | path basename)"} }
            )
            $list_bins | append $named_bins
        }
        | flatten
        | uniq-by name
    } catch { [] }
}

# Required packages parsed from `requires` in `*.nimble` and `nimble.lock`.
@refresh --watch [. nimble.lock]
export def nimble-packages []: nothing -> table<name: string, description: string> {
    let from_nimble = (try {
        glob *.nimble
        | each {|f|
            open --raw $f
            | lines
            | where {|l| $l =~ '^\s*requires\b' }
            | each {|l|
                $l
                | parse --regex '"([^"]+)"'
                | get capture0
                | each {|spec| $spec | split row "," | each {|item| $item | str trim } }
                | flatten
                | each {|req|
                    let pkg = ($req | parse --regex '^([A-Za-z0-9_\-/.:@]+)' | get -o 0.capture0 | default "")
                    if ($pkg != "") and ($pkg != "nim") {
                        {name: $pkg, description: $"Required in ($f | path basename) (($req))"}
                    }
                }
                | compact
            }
            | flatten
        }
        | flatten
    } catch { [] })
    let from_lock = (try {
        if ("nimble.lock" | path exists) {
            let lock = (open --raw nimble.lock | from json)
            $lock
            | get -o packages
            | default {}
            | transpose name meta
            | each {|r|
                let ver = ($r.meta | get -o version | default "locked")
                {name: $r.name, description: $"Locked in nimble.lock (($ver))"}
            }
        } else { [] }
    } catch { [] })
    $from_nimble | append $from_lock | uniq-by name
}

# Preset binary targets with open fallback for arbitrary binary names inside spreads.
type nimble-open-bin = string@nimble-bins.name | [custom: string]

# Preset package names with open fallback for arbitrary package/URL specs inside spreads.
type nimble-open-pkg = string@nimble-packages.name | [custom: string]

# Dual `:val` / `=val` Nimble path argument.
type nimble-colon-path = [(":" | "=") file: path]

# Dual `:dir` / `=dir` Nimble directory argument.
type nimble-colon-dir = [(":" | "=") dir: directory]

# Dual `:str` / `=str` Nimble string argument.
type nimble-colon-str = [(":" | "=") val: string]

# Global flags accepted by `nimble` and every subcommand.
type nimble-global-flags = (
    --accept(-y)  # Automatically accept all interactive prompts
    --reject(-n)  # Automatically reject all interactive prompts
    --localdeps(-l --local)  # Use project-local nimbledeps directory
    --global(-g)  # Operate on global Nimble workspace
    --noColor  # Disable ANSI colored output
    --debug  # Print debug-level diagnostics
    --verbose  # Print verbose low-priority output
    --info  # Print standard info-level output
    --silent  # Suppress non-error output
    --offline  # Operate offline using cached packages only
    --noSslCheck  # Skip TLS certificate verification
    --noLockfile  # Ignore nimble.lock during resolution
    --useSystemNim  # Prefer system Nim binary over lockfile/solved Nim
    --disableValidation  # Skip package metadata validation checks
    --tarballs(-t)  # Prefer downloading source tarballs over git clones
    --ignoreSubmodules  # Skip cloning git submodules for dependencies
    --lenient  # Allow lenient dependency version matching
    --nim: path  # Path to Nim compiler executable
    "--nim<bin>": nimble-colon-path  # Path to Nim compiler executable (: or =)
    --nimbleDir: directory  # Override ~/.nimble directory root
    "--nimbleDir<dir>": nimble-colon-dir  # Override ~/.nimble directory root (: or =)
    --lock-file: path  # Custom lockfile path instead of nimble.lock
    --lockfile: path  # Alias for --lock-file
    "--lockfile<file>": nimble-colon-path  # Custom lockfile path (: or =)
    --developFile: path  # Custom nimble.develop file path
    "--developFile<file>": nimble-colon-path  # Custom nimble.develop file path (: or =)
    --solver: string@$NIMBLE_SOLVERS  # Dependency resolution engine
    "--solver<kind>": [(":" | "=") kind: string@$NIMBLE_SOLVERS]  # Dependency solver (: or =)
    --resolver: string@$NIMBLE_RESOLVERS  # Version resolution preference
    "--resolver<mode>": [(":" | "=") mode: string@$NIMBLE_RESOLVERS]  # Version preference (: or =)
    --parser: string@$NIMBLE_PARSERS  # Manifest parser engine
    "--parser<kind>": [(":" | "=") kind: string@$NIMBLE_PARSERS]  # Manifest parser (: or =)
    --features*: string  # Enable optional package feature flags
    "--features<feat>"*: nimble-colon-str  # Enable optional package feature (: or =)
    --requires*: string  # Extra ad-hoc package requirement clauses
    "--requires<req>"*: nimble-colon-str  # Extra ad-hoc package requirement (: or =)
    --passNim*: string  # Forward an extra flag string to the Nim compiler
    "--passNim<flag>"*: nimble-colon-str  # Forward flag to Nim compiler (: or =)
    --help(-h)  # Display Nimble help
)

# Nim package manager and project task runner.
export extern nimble [
    ...nimble-global-flags
    --version(-v)  # Display Nimble version
]

# Run a custom `task` defined in the current project's `.nimble` file.
export extern nimble [
    ...nimble-global-flags
    ...nim-compiler-flags
    task: string@nimble-tasks.name  # Custom task defined in *.nimble
    ...args: string  # Positional arguments passed to the custom Nimble task
    --
    ...task_opts: string  # Custom task flags forwarded after `--`
]

# Install packages from the Nimble index, Git URL, or current project `.nimble`.
@example "Install a package" "nimble install <package>"
export extern "nimble install" [
    ...nimble-global-flags
    ...nim-compiler-flags
    --depsOnly(-d --deps)  # Install only dependencies of the current project
    --noRebuild  # Skip rebuilding binaries that are already up to date
    ...packages: nimble-open-pkg  # Package names (`pkg`, `pkg@#head`, or Git URLs)
]

# Uninstall installed packages from the Nimble workspace.
export extern "nimble uninstall(remove delete del rm)" [
    ...nimble-global-flags
    --inclDeps(-i)  # Also remove reverse-dependent packages
    ...packages: nimble-open-pkg  # Installed package names to remove
]

# Put packages into editable development mode (`nimble.develop`).
export extern "nimble develop" [
    ...nimble-global-flags
    --withDependencies  # Also clone dependencies in editable mode
    --path(-p): directory  # Directory where editable clones are placed
    --add(-a)*: directory  # Add existing local package directory to nimble.develop
    --removePath(-r)*: directory  # Remove package by directory from nimble.develop
    --removeName(-n)*: nimble-open-pkg  # Remove package by name from nimble.develop
    --include(-i)*: path  # Include another nimble.develop file
    --exclude(-e)*: path  # Exclude another nimble.develop file
    ...packages: nimble-open-pkg  # Packages or Git URLs to develop
]

# Validate the current package's `.nimble` file and directory layout.
export extern "nimble check" [
    ...nimble-global-flags
]

# Initialize a new `.nimble` package in the current or named directory.
export extern "nimble init" [
    ...nimble-global-flags
    (
        --git  # Initialize Git repository alongside package
        | --hg  # Initialize Mercurial repository alongside package
    )?
    project?: string  # New package name
]

# Publish the current package to the official Nimble package directory.
export extern "nimble publish" [
    ...nimble-global-flags
    --tags  # Push git tags when publishing
]

# Build project binary targets defined in `*.nimble`.
export extern "nimble build" [
    ...nimble-global-flags
    ...nim-compiler-flags
    target?: nimble-open-bin  # Specific binary target or source file to build
]

# Add package dependencies to the project's `.nimble` manifest and lockfile.
export extern "nimble add" [
    ...nimble-global-flags
    ...packages: nimble-open-pkg  # Package requirements to add (e.g. jester@#head)
]

# Compile a source file via the Nim C backend within the project environment.
export extern "nimble c(compile)" [
    ...nimble-global-flags
    ...nim-compiler-flags
    file: path  # Nim source file to compile
    ...args: string  # Arguments passed when -r/--run is enabled
]

# Compile a source file explicitly via Nim's `cc` C backend.
export extern "nimble cc" [
    ...nimble-global-flags
    ...nim-compiler-flags
    file: path  # Nim source file to compile
    ...args: string  # Arguments passed when -r/--run is enabled
]

# Compile a source file via the Nim C++ backend within the project environment.
export extern "nimble cpp" [
    ...nimble-global-flags
    ...nim-compiler-flags
    file: path  # Nim source file to compile
    ...args: string  # Arguments passed when -r/--run is enabled
]

# Compile a source file to JavaScript within the project environment.
export extern "nimble js" [
    ...nimble-global-flags
    ...nim-compiler-flags
    file: path  # Nim source file to compile
    ...args: string  # Arguments passed when -r/--run is enabled
]

# Run the project's test suite (`tests/t*.nim` or custom `test` task).
export extern "nimble test" [
    ...nimble-global-flags
    ...nim-compiler-flags
    --continue(-c)  # Continue running remaining tests after a failure
    ...args: string  # Test filters or runner arguments
]

# Generate HTML documentation for project modules via `nim doc`.
export extern "nimble doc" [
    ...nimble-global-flags
    ...nim-compiler-flags
    file?: path  # Nim module to document
]

# Generate HTML documentation via `nim doc2`.
export extern "nimble doc2" [
    ...nimble-global-flags
    ...nim-compiler-flags
    file?: path  # Nim module to document
]

# Refresh the local copy of the Nimble package list from upstream.
export extern "nimble refresh(update)" [
    ...nimble-global-flags
    --packageListOnly  # Refresh package index JSON without touching git repos
    url_or_name?: string  # Optional custom package list name or URL
]

# Search the Nimble package index by name or tag.
@example "Search for packages" "nimble search <search_string>"
export extern "nimble search" [
    ...nimble-global-flags
    --ver(--versions)  # Query remote Git tags to list available versions
    ...queries: string  # Search keywords or tags
]

# List known or locally installed Nimble packages.
@example "List installed packages" "nimble list -i"
export extern "nimble list" [
    ...nimble-global-flags
    --installed(-i)  # List only locally installed packages
    --nimbinaries(-n)  # List installed Nim toolchain binaries
    --ver(--versions)  # Show available versions for listed packages
    ...packages: nimble-open-pkg  # Optional package filters
]

# List all custom tasks declared in the current `.nimble` file.
export extern "nimble tasks" [
    ...nimble-global-flags
]

# Print the filesystem installation directory of one or more installed packages.
export extern "nimble path" [
    ...nimble-global-flags
    ...packages: nimble-open-pkg  # Installed package names
]

# Dump package metadata as INI or JSON.
export extern "nimble dump" [
    ...nimble-global-flags
    (
        --json  # Format dumped metadata as JSON
        | --ini  # Format dumped metadata as INI key-value pairs
    )?
    --collect  # Include transitive dependency metadata
    --solve  # Run dependency solver before dumping
    package?: path  # Optional package directory, .nimble file, or package name
]

# Generate or update `nimble.lock` for deterministic builds.
export extern "nimble lock" [
    ...nimble-global-flags
    ...packages: nimble-open-pkg  # Optional subset of packages to re-lock
]

# Upgrade locked dependencies in `nimble.lock` to newer compatible versions.
export extern "nimble upgrade" [
    ...nimble-global-flags
    ...packages: nimble-open-pkg  # Specific packages to upgrade (all if omitted)
]

# Synchronize installed local dependencies with `nimble.lock`.
export extern "nimble sync" [
    ...nimble-global-flags
    --listOnly(-l)  # Only display out-of-sync packages without modifying disk
]

# Generate `nimble.paths` and editor configuration for local dependencies.
export extern "nimble setup" [
    ...nimble-global-flags
]

# Remove build artifacts and generated `nimble.paths`.
export extern "nimble clean" [
    ...nimble-global-flags
]

# Display the resolved dependency tree of the current project.
export extern "nimble deps" [
    ...nimble-global-flags
    --tree  # Format output as an ASCII dependency tree
    --inverted  # Invert dependency tree to show reverse dependents
    --format: string@$NIMBLE_DEPS_FORMATS  # Output format (plain or json)
    "--format<fmt>": [(":" | "=") fmt: string@$NIMBLE_DEPS_FORMATS]  # Output format (: or =)
]

# Spawn an interactive subshell configured with the project's PATH and Nimble env.
export extern "nimble shell" [
    ...nimble-global-flags
    ...command: string  # Optional command to execute inside the Nimble environment
]

# Print shell `export` statements for the project's Nimble environment.
export extern "nimble shellenv" [
    ...nimble-global-flags
]

# Build and execute a project binary target with optional runtime arguments.
export extern "nimble run" [
    ...nimble-global-flags
    ...nim-compiler-flags
    target?: nimble-open-bin  # Binary target from *.nimble
    --
    ...run_args: string  # Arguments forwarded to the executed binary
]

# Display the built-in Nimble user guide.
export extern "nimble manual(guide)" [
    ...nimble-global-flags
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
