# Completions for Google Carbon Language (`carbon` busybox toolchain driver and `carbon-explorer`),
# modeled from `carbon-language/carbon-lang` (`toolchain/driver/*.cpp`, `toolchain/base/llvm_tools.bzl`).

const CARBON_COLORS = {
    auto: "Detect terminal color support automatically (default)"
    always: "Always emit ANSI color codes"
    never: "Never emit ANSI color codes"
}

const CARBON_BACKGROUNDS = {
    auto: "Detect dark or light terminal background automatically"
    dark: "Optimize diagnostic palette for a dark terminal background"
    light: "Optimize diagnostic palette for a light terminal background"
}

const CARBON_DIAG_LINES = {
    all: "Number every source line in diagnostic snippets"
    first: "Number only the first line of each diagnostic snippet"
}

const CARBON_PHASES = {
    lex: "Tokenize Carbon source into lexical token buffer"
    parse: "Build syntactic parse tree from lexed tokens"
    check: "Perform semantic analysis and build SemIR"
    lower: "Lower SemIR to unoptimized LLVM IR"
    optimize: "Run LLVM optimization pipeline over lowered IR"
    codegen: "Emit target assembly or object code (default)"
}

const CARBON_OPTIMIZE = {
    none: "No optimizations (-O0)"
    debug: "Light optimizations preserving debuggability (-O1)"
    size: "Optimize for smaller binary size (-O2/size)"
    speed: "Optimize for maximum execution speed (-O3)"
}

const CARBON_OPT_LEVELS = {
    "0": "No optimization"
    "1": "Debug-friendly optimization"
    "2": "Standard optimization"
    "3": "Aggressive speed optimization"
    s: "Size optimization"
    z: "Minimum code size optimization"
}

const CARBON_PARSE_DUMP_FORMATS = {
    pretty: "Visualize postorder parse tree with tree connectors (default)"
    yaml-postorder: "Emit flat postorder YAML node list"
    yaml-preorder: "Emit hierarchical preorder YAML tree"
}

const CARBON_SEM_IR_RANGES = {
    if-present: "Dump marked ranges when present, otherwise full SemIR (default)"
    only: "Dump only files containing explicit SemIR dump range markers"
    ignore: "Ignore range markers and always dump complete SemIR"
}

const CARBON_LLD_PLATFORMS = {
    elf: "ELF linker flavor (ld.lld)"
    gnu: "GNU/ELF linker flavor alias"
    unix: "Unix/ELF linker flavor alias"
    macho: "Apple Mach-O linker flavor (ld64.lld)"
    darwin: "Darwin/Mach-O linker flavor alias"
}

const CARBON_TARGETS = {
    x86_64-unknown-linux-gnu: "64-bit x86 Linux GNU"
    aarch64-unknown-linux-gnu: "64-bit ARM Linux GNU"
    x86_64-apple-darwin: "macOS x86_64"
    arm64-apple-darwin: "macOS Apple Silicon"
    riscv64-unknown-linux-gnu: "64-bit RISC-V Linux GNU"
    wasm32-unknown-wasi: "32-bit WebAssembly WASI"
}

const CARBON_SUBCOMMANDS = {
    build: "Compile and link Carbon and C++ sources into an executable"
    build-runtimes: "Prebuild Carbon and Clang target runtime libraries"
    clang: "Invoke the bundled Clang C/C++ driver"
    compile: "Compile Carbon sources through a selected phase"
    config: "Display toolchain paths, sysroot, and Clang include dirs"
    format: "Format Carbon source files"
    language-server: "Run the Carbon LSP language server"
    link: "Link compiled Carbon object files into an executable"
    lld: "Invoke the bundled LLVM LLD linker"
    llvm: "Invoke bundled LLVM binary utilities (ar, nm, objdump, etc.)"
}

const CARBON_LLVM_TOOLS = {
    ar: "LLVM archive manager (llvm-ar)"
    ranlib: "Generate archive symbol index (llvm-ranlib)"
    lib: "Windows-compatible static library manager (llvm-lib)"
    dlltool: "Create Windows DLL import libraries (llvm-dlltool)"
    cgdata: "Codegen data profile utility (llvm-cgdata)"
    cxxfilt: "Demangle C++/Carbon symbol names (llvm-cxxfilt)"
    debuginfod-find: "Query debuginfod servers for debug info (llvm-debuginfod-find)"
    dsymutil: "Manipulate archived Mach-O DWARF debug symbol bundles"
    dwp: "Merge split DWARF `.dwo` files into a `.dwp` package (llvm-dwp)"
    gsymutil: "Convert debug info to GSYM format (llvm-gsymutil)"
    ifs: "Interface stub merging and ELF stub generation (llvm-ifs)"
    libtool-darwin: "Darwin static/universal library creator (llvm-libtool-darwin)"
    lipo: "Create and inspect Mach-O universal fat binaries (llvm-lipo)"
    ml: "Microsoft MASM-compatible assembler (llvm-ml)"
    mt: "Windows side-by-side manifest tool (llvm-mt)"
    nm: "List symbol table entries of object files and archives (llvm-nm)"
    objcopy: "Copy and translate object files (llvm-objcopy)"
    bitcode-strip: "Strip LLVM bitcode sections from object/Mach-O files"
    install-name-tool: "Modify dynamic shared library install names on macOS"
    strip: "Discard symbols and debug sections from binaries (llvm-strip)"
    objdump: "Disassemble and inspect object file sections (llvm-objdump)"
    otool: "Mach-O object file display tool (llvm-otool)"
    rc: "Windows `.rc` resource script compiler (llvm-rc)"
    windres: "GNU windres-compatible Windows resource compiler"
    readobj: "Display low-level ELF/Mach-O/COFF object metadata (llvm-readobj)"
    readelf: "GNU readelf-formatted ELF header and section inspector"
    sancov: "SanitizerCoverage trace and report analyzer"
    size: "Print section sizes and total binary size (llvm-size)"
    symbolizer: "Convert addresses into source file, function, and line numbers"
    addr2line: "GNU addr2line-compatible address symbolizer"
}

const CARBON_EXPLORER_PHASES = {
    source_program: "Trace parsed AST declarations of the source program"
    name_resolution: "Trace lexical scope and identifier name binding"
    control_flow_resolution: "Trace control-flow graph wiring and return checks"
    type_checking: "Trace static type inference, impl lookup, and checking"
    unformed_variables_resolution: "Trace definite-initialization / unformed-variable analysis"
    declarations: "Trace top-level declaration elaboration before Main"
    execution: "Trace step-by-step abstract machine evaluation (default)"
    timing: "Trace elapsed wall-clock time spent in each explorer phase"
    all: "Enable tracing across all Carbon Explorer phases"
}

type carbon-target-val = string@$CARBON_TARGETS | [custom: string]

# Shared target triple and CPU codegen options (`CodegenOptions::Build`)
type carbon-codegen-flags = (
    --target: carbon-target-val                           # LLVM target triple (e.g. `x86_64-unknown-linux-gnu`)
    --target-cpu: string                                  # Target CPU or microarchitecture level (e.g. `znver4`, `x86-64-v3`, `apple-m1`)
    --target-cpu-tune: string                             # Target CPU for instruction scheduling tune (`-mtune`)
    --target-cpu-features: list<string>                   # Comma-separated target CPU features (`+avx2,-fma`)
)

# Shared Carbon frontend and C++ interop options (`CompileOptions` shared subset)
type carbon-shared-compile-flags = (
    ...carbon-codegen-flags
    --clang-arg*: string                                  # Forward flag to Clang when compiling imported C++ headers
    --optimize: string@$CARBON_OPTIMIZE                   # Optimization goal
    --opt-level: string@$CARBON_OPT_LEVELS                # Optimization level (`0`..`3`, `s`, `z`)
    (-O0 | -O1 | -O2 | -O3 | -Os | -Oz)?                  # Shorthand optimization level flag
    --[no-]debug-info                                     # Emit or omit DWARF debug information (enabled by default)
    --[no-]verify-llvm-ir                                 # Run LLVM IR module verifier after lowering (enabled by default)
    --[no-]prelude-import                                 # Enable or disable implicit Carbon Core prelude import
)

# Google Carbon Language unified toolchain driver (`carbon`).
@global
export extern carbon [
    --verbose(-v)                                         # Enable verbose driver and phase logging to stderr
    --help(-h)                                            # Show command usage and option summary
    --install-dir: directory                              # Override Carbon toolchain installation root directory
    --runtimes-cache: directory                           # Custom directory for on-demand built runtime caches
    --prebuilt-runtimes: directory                        # Use prebuilt target runtime libraries from directory
    --[no-]build-runtimes                                 # Enable or disable building target runtimes on demand
    --[no-]diagnostic-snippets                            # Include or omit source code snippets in diagnostics
    --diagnostic-line-numbers: string@$CARBON_DIAG_LINES  # Line numbering mode for diagnostic snippets (`all`, `first`)
    --terminal-background: string@$CARBON_BACKGROUNDS     # Terminal background hint for diagnostic colors (`auto`, `dark`, `light`)
    --color: string@$CARBON_COLORS                        # Control colored diagnostic rendering (`auto`, `always`, `never`)
    --terminal-unicode: string@$CARBON_COLORS             # Control Unicode box-drawing characters in diagnostics (`auto`, `always`, `never`)
    --fuzzing                                             # Restrict external library calls for fuzzer harness execution
    --include-diagnostic-kind                             # Include diagnostic identifier kind in emitted messages
    --[no-]threads                                        # Enable or disable multi-threaded runtime compilation
]

# Compile Carbon source files up to a chosen compiler phase (`lex`..`codegen`).
export extern "carbon compile" [
    ...carbon-shared-compile-flags
    --phase: string@$CARBON_PHASES                        # Compilation phase to stop after
    --output(-o): path                                    # Output object/assembly filename (or `-` for stdout)
    --asm-output                                          # Emit textual assembly instead of a binary object file
    --force-obj-output                                    # Force binary object emission even when `--output=-`
    --stream-errors                                       # Stream diagnostics as emitted instead of sorting in source order
    --dump-shared-values                                  # Dump interned shared value stores (identifiers, ints, strings)
    --dump-tokens                                         # Dump lexed token stream to stdout
    --omit-file-boundary-tokens                           # Omit file start/end boundary tokens in `--dump-tokens`
    --dump-parse-tree                                     # Dump syntactic parse tree to stdout
    --parse-dump-format: string@$CARBON_PARSE_DUMP_FORMATS # Format for `--dump-parse-tree` (`pretty`, `yaml-postorder`, `yaml-preorder`)
    --dump-raw-sem-ir                                     # Dump raw SemIR structure to stdout
    --dump-sem-ir                                         # Dump formatted SemIR instructions to stdout
    --dump-cpp-ast                                        # Dump imported Clang C++ AST to stdout
    --dump-sem-ir-ranges: string@$CARBON_SEM_IR_RANGES    # Control handling of `//@dump-sem-ir-begin/end` markers
    --builtin-sem-ir                                      # Include builtin SemIR declarations in `--dump-sem-ir`
    --dump-llvm-ir                                        # Dump LLVM IR to stdout after lowering/optimization
    --dump-asm                                            # Dump generated target assembly to stdout
    --dump-mem-usage                                      # Dump per-phase memory usage statistics
    --dump-timings                                        # Dump wall-clock durations of each compiler phase
    --custom-core                                         # Use explicitly supplied `Core` package files on the command line
    --exclude-dump-file-prefix*: string                   # Exclude files matching path prefix from IR/tree dumps
    --sem-ir-crash-dump: path                             # Write partial raw SemIR to path if semantic checking crashes
    --mangle-string-fingerprint                           # Emit readable string fingerprints instead of hashes when mangling
    --[no-]include-carbon-core                            # Automatically compile standard Carbon `Core` library units
    --share-cpp-ast                                       # Share a single Clang `ASTContext` across all compiled units
    --output-last-input-only                              # Emit codegen output only for the final input file
    ...files: path                                        # Input `.carbon` source files to compile
    --
    ...clang_args: string                                 # Trailing Clang flags for C++ interop
]

# Compile and link Carbon and C++ sources directly into an executable binary.
export extern "carbon build" [
    ...carbon-shared-compile-flags
    --output(-o): path                                    # Output executable binary path
    --[no-]use-temp-dir                                   # Store intermediate `.o` files in a temporary directory (default: true)
    ...files: path                                        # Input `.carbon` source files to build
    --
    ...clang_link_args: string                            # Extra arguments forwarded to Clang compilation/linking
]

# Prebuild Carbon Core and Clang runtime libraries for a target triple.
export extern "carbon build-runtimes" [
    ...carbon-codegen-flags
    --output-directory: directory                         # Destination directory to populate with built runtime libraries
    --force                                               # Wipe and rebuild existing output runtime directory from scratch
]

# Print Carbon toolchain installation paths, version, sysroot, and Clang include directories.
export extern "carbon config" [
    ...carbon-codegen-flags
    --json                                                # Render configuration values as formatted JSON
]

# Link compiled Carbon object files and runtimes into an executable.
export extern "carbon link" [
    ...carbon-codegen-flags
    --output(-o): path                                    # Output linked executable path
    --[no-]link_prelude_files                             # Automatically link Carbon Core prelude objects (default: true)
    ...objects: path                                      # Input `.o` object files and archives to link
    --
    ...extra_clang_link_args: string                      # Extra linker flags passed through the Clang link driver
]

# Format Carbon source files into canonical style.
export extern "carbon format" [
    --output(-o): path                                    # Write formatted source to file (or `-` for stdout)
    ...files: path                                        # Input `.carbon` source files to format
]

# Run the Carbon Language Server Protocol (LSP) stdio server.
export extern "carbon language-server" [
    --[no-]prelude-import                                 # Enable or disable implicit prelude import in workspace files
]

# Run the bundled Clang C/C++ compiler driver (`carbon clang -- ARGS...`).
export extern "carbon clang" [
    --
    ...args: string                                       # Arguments forwarded directly to the bundled Clang driver
]

# Run the bundled Clang C/C++ compiler driver with positional files/arguments.
export extern "carbon clang" [
    ...args: path                                         # Source files or arguments forwarded to Clang
]

# Run the bundled LLVM LLD platform linker (`carbon lld [--platform=...] -- ARGS...`).
export extern "carbon lld" [
    --platform: string@$CARBON_LLD_PLATFORMS              # LLD platform driver flavor
    --
    ...args: string                                       # Linker arguments forwarded directly to LLD
]

# Run the bundled LLVM LLD platform linker with direct object arguments.
export extern "carbon lld" [
    --platform: string@$CARBON_LLD_PLATFORMS              # LLD platform driver flavor
    ...args: path                                         # Object files and archives forwarded to LLD
]

# Run a bundled LLVM binary utility (`carbon llvm <tool> [--] [args...]`).
export extern "carbon llvm" [
    tool: string@$CARBON_LLVM_TOOLS                       # Bundled LLVM command-line tool name
    --
    ...args: string                                       # Arguments forwarded directly to the selected LLVM tool
]

# Run a bundled LLVM binary utility without `--` separator.
export extern "carbon llvm" [
    tool: string@$CARBON_LLVM_TOOLS                       # Bundled LLVM command-line tool name
    ...args: path                                         # Files or arguments forwarded to the selected LLVM tool
]

# Display help for a `carbon` subcommand.
export extern "carbon help" [
    subcommand?: string@$CARBON_SUBCOMMANDS               # Subcommand to display detailed usage for
]

# Reference Carbon AST interpreter and phase tracer (`carbon-explorer`).
export extern carbon-explorer [
    --prelude: path                                       # Path to `prelude.carbon` library file
    --trace_file: path                                    # Destination file path for trace output (or `-` for stdout)
    --trace_phase*: list<string@$CARBON_EXPLORER_PHASES>  # Explorer phase(s) to include in trace output
    --parser_debug                                        # Enable Bison/Flex parser state debug output
    --help(-h)                                            # Display `carbon-explorer` help and exit
    file?: path                                           # Input `.carbon` source file to interpret
]
