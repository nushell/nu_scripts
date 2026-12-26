# Completions for the Odin programming language compiler (`odin`), written in the completion language.

# Optimization levels accepted by `-o:<mode>`.
const ODIN_OPT_MODES = {
    none: "No optimization (fastest compile)"
    minimal: "Minimal optimization passes"
    size: "Optimize generated binary for small size"
    speed: "Optimize generated binary for execution speed"
    aggressive: "Aggressive optimization passes (use with caution)"
}

# Build output modes accepted by `-build-mode:<mode>`.
const ODIN_BUILD_MODES = {
    exe: "Build an executable binary (default)"
    test: "Build a test runner executable"
    dll: "Build a dynamically linked shared library"
    shared: "Build a dynamically linked shared library (alias)"
    dynamic: "Build a dynamically linked shared library (alias)"
    lib: "Build a statically linked archive library"
    static: "Build a statically linked archive library (alias)"
    obj: "Build a native object file"
    object: "Build a native object file (alias)"
    asm: "Emit target assembly source"
    assembly: "Emit target assembly source (alias)"
    assembler: "Emit target assembly source (alias)"
    "llvm-ir": "Emit LLVM IR (.ll) file"
    llvm: "Emit LLVM IR (.ll) file (alias)"
}

# Targets for `-target:<target>`.
const ODIN_TARGETS = {
    darwin_amd64: "macOS x86-64"
    darwin_arm64: "macOS Apple Silicon (ARM64)"
    linux_i386: "Linux 32-bit x86"
    linux_amd64: "Linux 64-bit x86-64"
    linux_arm64: "Linux 64-bit ARM64"
    linux_arm32: "Linux 32-bit ARM"
    linux_riscv64: "Linux 64-bit RISC-V"
    windows_i386: "Windows 32-bit x86"
    windows_amd64: "Windows 64-bit x86-64"
    freebsd_i386: "FreeBSD 32-bit x86"
    freebsd_amd64: "FreeBSD 64-bit x86-64"
    freebsd_arm64: "FreeBSD 64-bit ARM64"
    netbsd_amd64: "NetBSD 64-bit x86-64"
    netbsd_arm64: "NetBSD 64-bit ARM64"
    openbsd_amd64: "OpenBSD 64-bit x86-64"
    freestanding_wasm32: "Freestanding WebAssembly 32-bit"
    wasi_wasm32: "WASI WebAssembly 32-bit"
    js_wasm32: "JavaScript-hosted WebAssembly 32-bit"
    orca_wasm32: "Orca platform WebAssembly 32-bit"
    freestanding_wasm64p32: "Freestanding WebAssembly 64p32"
    js_wasm64p32: "JavaScript-hosted WebAssembly 64p32"
    wasi_wasm64p32: "WASI WebAssembly 64p32"
    freestanding_amd64_sysv: "Freestanding x86-64 System V ABI"
    freestanding_amd64_win64: "Freestanding x86-64 Windows ABI"
    freestanding_amd64_mingw: "Freestanding x86-64 MinGW ABI"
    freestanding_arm64: "Freestanding 64-bit ARM64"
    freestanding_arm32: "Freestanding 32-bit ARM"
    freestanding_riscv64: "Freestanding 64-bit RISC-V"
}

# Subtargets accepted by `-subtarget:<subtarget>`.
const ODIN_SUBTARGETS = {
    default: "Default platform subtarget"
    ios: "Apple iOS subtarget"
    iossimulator: "Apple iOS Simulator subtarget"
    android: "Android NDK subtarget"
}

# Relocation models accepted by `-reloc-mode:<mode>`.
const ODIN_RELOC_MODES = {
    default: "Target default relocation model"
    static: "Non-relocatable static code"
    pic: "Position-independent code (PIC)"
    "dynamic-no-pic": "Relocatable external references only"
}

# Sanitizer kinds accepted by `-sanitize:<kind>`.
const ODIN_SANITIZERS = {
    address: "AddressSanitizer memory error detector"
    memory: "MemorySanitizer uninitialized read detector"
    thread: "ThreadSanitizer data race detector"
}

# Diagnostic position formatting styles accepted by `-error-pos-style:<style>`.
const ODIN_ERROR_POS = {
    default: "Default Odin diagnostic style (`path(line:col)`)"
    odin: "Odin diagnostic style (`path(line:col)`)"
    unix: "Unix/GCC diagnostic style (`path:line:col:`)"
}

# Source code location privacy modes accepted by `-source-code-locations:<mode>`.
const ODIN_SOURCE_LOCS = {
    normal: "Embed full file paths, procedures, and line numbers"
    obfuscated: "Hash source locations for privacy"
    filename: "Embed base filename without directory prefixes"
    none: "Omit all source location strings"
}

# Integer division-by-zero semantics accepted by `-integer-division-by-zero:<mode>`.
const ODIN_DIV_ZERO = {
    trap: "Trap at runtime on division or remainder by zero"
    zero: "Return 0 for x/0 and x for remainder"
    self: "Return x for x/0 and 0 for remainder"
    "all-bits": "Return ~T(0) all-ones bit pattern"
}

# Stack protector levels accepted by `-stack-protector:<mode>`.
const ODIN_STACK_PROT = {
    none: "Disable stack canaries"
    base: "Protect functions with vulnerable char arrays"
    strong: "Strong stack smash protection heuristic"
    all: "Insert stack protectors on all procedures"
}

# Windows subsystem types accepted by `-subsystem:<option>`.
const ODIN_SUBSYSTEMS = {
    console: "Windows console application subsystem"
    windows: "Windows GUI application subsystem"
}

# Linker choices accepted by `-linker:<name>`.
const ODIN_LINKERS = {
    default: "Platform default system linker"
    lld: "LLVM LLD linker"
    mold: "Mold high-speed ELF linker"
    radlink: "RAD Debugger COFF/PDB linker"
}

# LTO modes accepted by `-lto:<mode>`.
const ODIN_LTO = {
    none: "Disable link-time optimization"
    thin: "ThinLTO parallel link-time optimization"
    "thin-files": "ThinLTO across separate module object files"
}

# Export formats for `-export-timings:<fmt>`.
const ODIN_EXPORT_TIMINGS = {
    json: "Export compile-time statistics as JSON"
    csv: "Export compile-time statistics as CSV"
}

# Export formats for `-export-dependencies:<fmt>`.
const ODIN_EXPORT_DEPS = {
    make: "Export dependency rules in Makefile format"
    json: "Export dependency list in JSON format"
}

# Export formats for `-export-semantics:<fmt>`.
const ODIN_EXPORT_SEM = {
    json: "Export semantic analysis graph in JSON format"
    cbor: "Export semantic analysis graph in CBOR format"
}

# Common microarchitecture presets for `-microarch:<name>`.
const ODIN_MICROARCHS = {
    native: "Tune for the current host CPU"
    "x86-64": "Baseline x86-64"
    "x86-64-v2": "x86-64-v2 (SSE4.2, POPCNT)"
    "x86-64-v3": "x86-64-v3 (AVX2, BMI2, FMA)"
    "x86-64-v4": "x86-64-v4 (AVX-512)"
    sandybridge: "Intel Sandy Bridge"
    haswell: "Intel Haswell"
    skylake: "Intel Skylake"
    znver3: "AMD Zen 3"
    znver4: "AMD Zen 4"
    "apple-m1": "Apple Silicon M1"
    "apple-m2": "Apple Silicon M2"
    "apple-m3": "Apple Silicon M3"
}

# Built-in collections and `ols.json` workspace collection names.
@refresh 5sec
export def odin-collections []: nothing -> table<value: string, description: string> {
    mut rows = [
        {value: "core", description: "Odin standard core library collection"}
        {value: "base", description: "Odin freestanding base library collection"}
        {value: "vendor", description: "Odin bundled vendor library collection"}
        {value: "shared", description: "User shared library collection"}
    ]
    mut dir = $env.PWD
    loop {
        let ols = ($dir | path join "ols.json")
        if ($ols | path exists) {
            let parsed = (try { open $ols } catch { {} })
            let colls = ($parsed.collections? | default [])
            for c in $colls {
                let cname = ($c.name? | default "")
                let cpath = ($c.path? | default "")
                if ($cname | is-not-empty) {
                    $rows = ($rows | append {value: $cname, description: $"ols.json collection (($cpath))"})
                }
            }
            break
        }
        let parent = ($dir | path dirname)
        if $parent == $dir { break }
        $dir = $parent
    }
    $rows | uniq-by value
}

# Microarchitecture preset or custom LLVM CPU name.
type odin-microarch = string@$ODIN_MICROARCHS | [cpu: string]

# `<name>=<dir>` value for `-collection:<name>=<filepath>`.
type odin-collection-spec = [collection: string@odin-collections "=" dir: directory] | [custom: string "=" dir: directory]

# `<name>=<val>` compile-time define for `-define:<name>=<value>`.
type odin-define-spec = [name: string "=" val: text]

# `<old>=<new>` debug path remap for `-path-prefix-map:<old>=<new>`.
type odin-prefix-map = [old: text "=" new: path]

# Shared Odin compiler flags across `build`, `run`, `check`, `test`, `doc`, and `query`.
type odin-common-flags = (
    -file                              # Treat target path as a single self-contained `.odin` file
    "-out:": path                # Output file path for compiled artifact
    "-o:": string@$ODIN_OPT_MODES  # Optimization level
    -show-timings                      # Print high-level compilation phase timings
    -show-more-timings                 # Print detailed per-worker compilation timings
    -show-system-calls                 # Print external linker and assembler commands executed
    -show-defineables                  # Print all `#config` defineables referenced by program
    -show-import-graph                 # Print Graphviz import graph of packages
    -show-unused                       # Report unused package imports and declarations
    -show-unused-with-location         # Report unused items with exact source coordinates
    "-export-timings:": string@$ODIN_EXPORT_TIMINGS  # Export compile timings in JSON or CSV
    "-export-timings-file:": path  # Destination file for exported compile timings
    "-export-dependencies:": string@$ODIN_EXPORT_DEPS  # Export build dependencies in make or json format
    "-export-dependencies-file:": path  # Destination file for exported dependencies
    "-export-semantics:": string@$ODIN_EXPORT_SEM  # Export semantic information as JSON or CBOR
    "-export-semantics-file:": path  # Destination file for semantic dump
    "-export-semantics-for:": path  # Limit semantic dump to a specific source file
    "-export-defineables:": path  # Export referenced `#config` defineables to CSV file
    "-microarch:": odin-microarch  # Specific CPU microarchitecture to tune for
    "-target:": string@$ODIN_TARGETS  # Cross-compilation target platform triple
    "-subtarget:": string@$ODIN_SUBTARGETS  # Target platform subtarget (ios, android, etc.)
    "-target-features:": list<string>  # Comma-separated target CPU ISA features to enable
    -strict-target-features            # Require explicit ISA feature gates on every procedure
    "-build-mode:": string@$ODIN_BUILD_MODES  # Output artifact kind
    -keep-temp-files                   # Keep intermediate LLVM IR, object, and linker files
    "-collection:"*: odin-collection-spec  # Register named package collection (`name=dir`)
    "-define:"*: odin-define-spec  # Set `#config(NAME, default)` constant (`NAME=VAL`)
    "-init-type:": string        # Startup initialization procedure mode
    "-thread-count:": int       # Maximum worker threads for frontend and codegen
    -vet                               # Enable standard Odin code vetting checks
    -vet-unused                        # Flag unused variables, imports, and procedures
    -vet-unused-variables              # Flag unused local variables
    -vet-unused-imports                # Flag unused package imports
    -vet-unused-procedures             # Flag unused private procedures
    -vet-shadowing                     # Flag declarations shadowing outer scope identifiers
    -vet-when-shadowing                # Flag shadowing inside compile-time `when` blocks
    -vet-using-stmt                    # Flag `using` statements
    -vet-using-param                   # Flag `using` on procedure parameters
    -vet-style                         # Enforce Odin formatting and naming conventions
    -vet-semicolon                     # Flag unnecessary trailing semicolons
    -vet-cast                          # Flag redundant or suspicious type casts
    -vet-tabs                          # Require tab indentation in vetted files
    -vet-uninitialized                 # Flag reads of potentially uninitialized locals
    -vet-nil-deref                     # Flag potential nil pointer dereferences
    -vet-atomic-access                 # Flag non-atomic accesses to atomic variables
    "-vet-packages:": list<string>  # Comma-separated package names to restrict vet checks to
    "-custom-attribute:"*: list<string>  # Register user-defined `@(attr)` identifiers
    -ignore-unknown-attributes         # Suppress errors on unrecognized `@(...)` attributes
    -ignore-unused-defineables         # Suppress warnings on unused `-define:` flags
    -no-entry-point                    # Compile without requiring a `main` entry point procedure
    "-minimum-os-version:": string  # Minimum target OS version (macOS/iOS/Android)
    "-extra-linker-flags:": string  # Extra flags forwarded verbatim to the linker
    "-extra-assembler-flags:": string  # Extra flags forwarded verbatim to the assembler
    "-linker:": string@$ODIN_LINKERS  # Select linker backend
    "-lto:": string@$ODIN_LTO    # Configure link-time optimization (`none`, `thin`, `thin-files`)
    "-reloc-mode:": string@$ODIN_RELOC_MODES  # Code relocation model
    -disable-red-zone                  # Disable stack red zone on freestanding x86-64 targets
    -no-bounds-check                   # Disable runtime slice and array bounds checking
    -no-type-assert                    # Disable runtime dynamic type assertion checks
    -no-crt                            # Do not link against the C runtime library
    -no-thread-local                   # Disable thread-local storage (`@(thread_local)`)
    -no-rpath                          # Do not embed default rpath on macOS/Linux
    -lld                               # Link using LLVM LLD
    (
        -use-separate-modules          # Emit one object build unit per Odin package
        | -use-single-module           # Merge entire program into a single codegen build unit
    )?
    -no-threaded-checker               # Run the type checker single-threaded
    -debug                             # Generate DWARF/PDB debug symbols and set `ODIN_DEBUG`
    -disable-assert                    # Strip runtime `assert(...)` checks
    (
        -default-to-nil-allocator      # Initialize `context.allocator` to nil_allocator
        | -default-to-panic-allocator  # Initialize `context.allocator` to panic_allocator
    )?
    -strict-style                      # Enforce strict canonical Odin syntax style
    "-strict-style-packages:": list<string>  # Restrict `-strict-style` checks to named packages
    -disallow-do                       # Disallow single-statement `do` keyword in control flow
    -terse-errors                      # Emit single-line error messages without source snippets
    -json-errors                       # Emit structured diagnostics as JSON on stderr
    -warnings-as-errors                # Upgrade all compiler warnings to hard errors
    -ignore-warnings                   # Suppress all compiler warnings
    "-error-pos-style:": string@$ODIN_ERROR_POS  # Error location format (`odin`, `unix`, `default`)
    "-max-error-count:": int    # Maximum number of errors reported before aborting
    "-did-you-mean-limit:": int  # Maximum fuzzy identifier suggestions shown per error
    -min-link-libs                     # Deduplicate and minimize linked system libraries
    -foreign-error-procedures          # Allow foreign error handling callbacks
    -obfuscate-source-code-locations   # Legacy alias for `-source-code-locations:obfuscated`
    "-source-code-locations:": string@$ODIN_SOURCE_LOCS  # Control embedded `#caller_location` metadata
    "-integer-division-by-zero:": string@$ODIN_DIV_ZERO  # Runtime behavior for integer division by zero
    "-stack-protector:": string@$ODIN_STACK_PROT  # Stack canary protection level
    "-subsystem:": string@$ODIN_SUBSYSTEMS  # Windows PE executable subsystem (`console` or `windows`)
    "-sanitize:"*: list<string@$ODIN_SANITIZERS>  # Enable address, memory, or thread sanitizers
    "-pdb-name:": path           # Custom output file path for Windows `.pdb` symbols
    "-resource:": path           # Windows `.rc` or `.res` resource file to embed
    "-windows-sdk-root:": directory  # Override path to Windows SDK installation
    -ignore-vs-search                  # Skip automatic Visual Studio toolchain discovery
    "-path-prefix-map:"*: odin-prefix-map  # Remap source path prefix in debug info (`old=new`)
    "-overlay:": path            # JSON virtual file overlay mapping
    "-sandbox-root:": directory   # Restrict `#load` paths inside directory
    -webkit-switch-workaround          # Constrain WASM typeid bit-width for WebKit JIT
    -help                              # Show subcommand usage help
)

# Odin programming language compiler and tool driver.
export extern odin [
    (-h | -help | --help)?             # Show Odin usage help
]

# Compile a directory of `.odin` files (or single file with `-file`) into a binary or library.
export extern "odin build" [
    target: path                       # Package directory or `.odin` source file (with `-file`)
    ...odin-common-flags
]

# Compile and immediately run an Odin package or file.
export extern "odin run" [
    target: path                       # Package directory or `.odin` source file (with `-file`)
    -keep-executable                   # Keep compiled temporary executable after running
    ...odin-common-flags
    --
    ...program_args: string            # Arguments passed to the compiled Odin program
]

# Parse and type-check Odin package(s) without generating machine code.
export extern "odin check" [
    ...targets: path                   # Package directory (or multiple directories with `-workspace`)
    -workspace                         # Type-check multiple package directories together
    ...odin-common-flags
]

# Query semantic and AST metadata for tooling.
export extern "odin query" [
    target: path                       # Package directory or `.odin` file to query
    ...odin-common-flags
]

# Print compiler, LLVM, and host platform information for bug reports.
export extern "odin report" []

# Generate documentation from a directory of `.odin` files.
export extern "odin doc" [
    ...targets: path                   # Package directories or `.odin` file (with `-file`)
    -short                             # Show compact one-line declarations
    -all-packages                      # Include all imported packages in generated documentation
    -doc-format                        # Output binary `.odin-doc` format for external documentation tools
    -in-source-order                   # Order declarations as written in source files instead of alphabetically
    ...odin-common-flags
]

# Build and run `@(test)` procedures in the target package.
export extern "odin test" [
    target?: path                      # Package directory or `.odin` test file (defaults to `.`)
    -all-packages                      # Run `@(test)` procedures across all imported user packages
    -keep-executable                   # Keep compiled test runner executable on disk after running
    ...odin-common-flags
    --
    ...test_args: string               # Arguments passed to the Odin test runner (e.g. `-odin-test-names=...`)
]

# Parse, type-check, and strip redundant semicolons across a project.
export extern "odin strip-semicolon" [
    ...targets: path                   # Package directory or `.odin` file
    ...odin-common-flags
]

# Bundle an Odin project into a platform package archive (e.g. Android `.apk` / `.aab`).
export extern "odin bundle" []

# Bundle an Odin directory into an Android `.apk` or `.aab` package.
export extern "odin bundle android" [
    dir: directory                     # Project directory containing sources, `res/`, and `assets/`
    "-android-keystore:": path   # Keystore file used to sign the `.apk` or `.aab`
    "-android-keystore-alias:": string  # Key alias inside the Android keystore
    "-android-keystore-password:": string  # Password for the Android keystore
    ...odin-common-flags
]

# Print the root directory path containing Odin's built-in collections.
export extern "odin root" []

# Print the Odin compiler version string.
export extern "odin version" [
    -nightly                           # Include nightly/commit build identifier
]

# Show help for an Odin subcommand.
export extern "odin help" [
    command?: string@[build run check query report doc test strip-semicolon bundle root version]  # Subcommand to describe
]
