# Completions for the V programming language (`v`), written in the completion language.

# Compilation backends accepted by `-b` / `-backend`.
const V_BACKENDS = {
    c: "Compile via generated C source (default)"
    fastc: "Fast incremental C backend"
    native: "Direct native machine code generation"
    js: "JavaScript backend (alias for js_node)"
    js_node: "JavaScript backend targeting Node.js"
    js_browser: "JavaScript backend targeting web browsers"
    js_freestanding: "Standalone JavaScript without host runtime assumptions"
    wasm: "WebAssembly backend"
    interpret: "Built-in V AST interpreter"
}

# Target operating systems accepted by `-os`.
const V_OS = {
    linux: "Linux"
    macos: "macOS / Darwin"
    windows: "Microsoft Windows"
    freebsd: "FreeBSD"
    openbsd: "OpenBSD"
    netbsd: "NetBSD"
    dragonfly: "DragonFly BSD"
    solaris: "Solaris / illumos"
    android: "Android"
    ios: "Apple iOS"
    serenity: "SerenityOS"
    vinix: "Vinix OS"
    haiku: "Haiku OS"
    wasm32: "WebAssembly 32-bit freestanding"
    wasm32_emscripten: "WebAssembly via Emscripten"
    wasm32_wasi: "WebAssembly System Interface (WASI)"
    browser: "Web browser target"
    raw: "Freestanding bare-metal raw binary"
    cross: "Portable cross-platform C output"
    all: "All platforms (for v doc)"
}

# Target CPU architectures accepted by `-arch`.
const V_ARCH = {
    amd64: "64-bit x86 (x86_64)"
    arm64: "64-bit ARM (AArch64)"
    i386: "32-bit x86"
    arm32: "32-bit ARM"
    rv64: "64-bit RISC-V"
    rv32: "32-bit RISC-V"
    s390x: "64-bit IBM System z"
    ppc64le: "64-bit little-endian PowerPC"
    loongarch64: "64-bit LoongArch"
    wasm32: "32-bit WebAssembly"
}

# Garbage collector modes accepted by `-gc`.
const V_GC = {
    boehm: "Boehm-Demers-Weiser conservative collector (default)"
    boehm_full: "Full Boehm GC with atomic detection"
    boehm_leak: "Boehm GC configured for leak detection"
    boehm_full_opt: "Size- and speed-optimized full Boehm GC"
    boehm_opt: "Optimized Boehm GC"
    none: "Disable garbage collection completely"
    debug: "Debug GC instrumentation"
}

# Common C compilers accepted by `-cc`.
const V_CC_COMPILERS = {
    tcc: "Tiny C Compiler (fast default dev compiler)"
    tinyc: "Tiny C Compiler alias"
    clang: "LLVM Clang C compiler"
    gcc: "GNU C Compiler"
    msvc: "Microsoft Visual C++ compiler"
    "mingw-w64": "MinGW-w64 cross C compiler"
    "musl-gcc": "musl-libc GCC wrapper"
}

# Sanitizer flags accepted by `-sanitize`.
const V_SANITIZE = {
    address: "AddressSanitizer memory error detector"
    memory: "MemorySanitizer uninitialized read detector"
    thread: "ThreadSanitizer data race detector"
    undefined: "UndefinedBehaviorSanitizer"
}

# Output formats accepted by `v doc -f`.
const V_DOC_FORMATS = {
    html: "HTML documentation pages"
    htm: "HTML documentation alias"
    md: "Markdown documentation"
    markdown: "Markdown documentation alias"
    json: "Structured JSON documentation"
    text: "Plain text documentation"
    ansi: "ANSI colorized terminal output"
    none: "Validate without emitting output"
}

# Version bump levels accepted by `v bump`.
const V_BUMP_KINDS = {
    patch: "Increment patch version (x.y.Z)"
    minor: "Increment minor version (x.Y.0)"
    major: "Increment major version (X.0.0)"
}

# Help topics accepted by `v help`.
const V_HELP_TOPICS = {
    build: "General build flags and compilation workflow"
    "build-c": "C backend flags and C compiler integration"
    "build-js": "JavaScript backend options"
    "build-native": "Native machine-code backend options"
    run: "Compile and run a V program"
    crun: "Compile and cache executable for repeated runs"
    watch: "Recompile or re-run when source files change"
    test: "Run _test.v suites"
    fmt: "Format V source code"
    vet: "Report suspicious constructs"
    verify: "Verify contracts and assertions with Z3/cvc5"
    doc: "Generate module documentation"
    init: "Initialize a V project in current directory"
    new: "Scaffold a new V project directory"
    install: "Install modules from VPM"
    update: "Update installed VPM modules"
    upgrade: "Upgrade outdated VPM modules"
    remove: "Remove installed VPM modules"
    other: "Less frequently used V utilities"
    topics: "List all known help topics"
    vsh: "V shell scripting (.vsh) mode"
}

# Locate an ancestor `v.mod` file walking upward from PWD.
def v-find-vmod []: nothing -> string {
    mut dir = $env.PWD
    loop {
        let candidate = ($dir | path join "v.mod")
        if ($candidate | path exists) {
            return $candidate
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return ""
        }
        $dir = $parent
    }
    ""
}

# Module metadata and dependencies parsed from `v.mod`.
@refresh 5sec
export def v-mod-packages []: nothing -> table<value: string, description: string> {
    let vmod = (v-find-vmod)
    if ($vmod | is-empty) { return [] }
    let raw = (try { open --raw $vmod } catch { return [] })
    mut rows = []
    for m in ($raw | parse --regex "name:\\s*'([^']+)'") {
        $rows = ($rows | append {value: $m.capture0, description: "Current v.mod module"})
    }
    let dep_block = ($raw | parse --regex "(?s)dependencies:\\s*\\[(.*?)\\]")
    if ($dep_block | is-not-empty) {
        for d in ($dep_block.0.capture0 | parse --regex "'([^']+)'") {
            $rows = ($rows | append {value: $d.capture0, description: "v.mod dependency"})
        }
    }
    $rows | uniq-by value
}

# Workspace `.v` / `.vsh` files, module directories, and `v.mod` modules.
@refresh 5sec
export def v-targets []: nothing -> table<value: string, description: string> {
    mut rows = [{value: ".", description: "Current V project directory"}]
    let entries = (try {
        %ls | where {|e|
            ($e.type == dir and not ($e.name | str starts-with ".")) or ($e.name | str ends-with ".v") or ($e.name | str ends-with ".vsh")
        }
        | each {|e|
            let desc = if $e.type == dir { "V module directory" } else { "V source file" }
            {value: $e.name, description: $desc}
        }
    } catch { [] })
    $rows = ($rows | append $entries)
    $rows = ($rows | append (v-mod-packages))
    $rows | uniq-by value
}

# C compiler preset or custom compiler executable name.
type v-cc-val = string@$V_CC_COMPILERS | [compiler: string]

# Compile-time `-d` flag (`ident` or `ident=value`).
type v-define-spec = [ident: string ("=" val: text)?]

# V source file, directory, or module target.
type v-target-arg = string@v-targets | [target: path]

# Options of the V compiler
type v-compiler-flags = (
    -prod                              # Build an optimized production executable
    -g                                 # Emit debug information with V line numbers
    -cg                                # Emit debug information with generated C line numbers
    -o: path                           # Write output executable or translated source to path
    -output: path                      # Alias for -o output path
    -os: string@$V_OS                  # Target operating system for cross-compilation
    -arch: string@$V_ARCH              # Target CPU architecture
    -b: string@$V_BACKENDS             # Select compiler codegen backend
    -backend: string@$V_BACKENDS       # Long alias for -b compiler backend
    -cc: v-cc-val                      # C compiler executable to invoke
    -cflags*: string                   # Pass additional flag through to the C compiler
    -ldflags*: string                  # Pass additional flag to the C linker after object files
    -d*: v-define-spec                 # Define compile-time comptime flag (`$if ident ?`)
    -define*: v-define-spec            # Long alias for -d compile-time flag
    -gc: string@$V_GC                  # Garbage collector implementation to link
    -shared                            # Build a shared dynamic library (.so, .dylib, .dll)
    -enable-globals                    # Allow `__global` variables in the program
    -skip-unused                       # Skip generating code for unused functions and types
    -no-bounds-checking                # Disable runtime array and slice bounds checks
    (
        -autofree                      # Enable deterministic automatic memory freeing
        | -manualfree                  # Disable autofree and rely on manual free calls
    )?
    -W                                 # Treat all compiler warnings as errors
    -N                                 # Treat all compiler notices as errors
    -w                                 # Hide all compiler warnings
    -check                             # Type-check completely without emitting code
    -check-syntax                      # Only lex and parse files without type checking
    -showcc                            # Print the exact C compiler command before running it
    -show-c-output                     # Print all output produced by the C compiler
    -stats                             # Print detailed compilation or test timing statistics
    -prof: path                        # Write function execution profile report to file
    -profile: path                     # Alias for -prof profile output path
    -profile-fns: list<string>         # Comma-separated functions to trace closely during profiling
    (
        -color                         # Force ANSI colorized compiler diagnostics
        | -nocolor                     # Disable ANSI colors in compiler diagnostics
        | -no-color                    # Alias for -nocolor
    )?
    -parallel-cc                       # Split generated C code and compile units in parallel
    (
        -usecache                      # Reuse cached precompiled vlib modules
        | -nocache                     # Force recompiling modules without reading cache
    )?
    -skip-running                      # Compile `.vsh` or `run` target without executing it
    (
        -glibc                         # Pin target C library to GNU libc
        | -musl                        # Pin target C library to musl libc
    )?
    -compress                          # Compress the resulting binary with UPX
    -live                              # Enable hot code reloading for `[live]` functions
    -obf                               # Obfuscate symbols in generated code
    -obfuscate                         # Long alias for -obf symbol obfuscation
    -translated                        # Enable C-to-V translated semantics mode
    -cstrict                           # Pass strict warning flags to the C compiler
    -sanitize: string@$V_SANITIZE      # Enable C compiler sanitizer instrumentation
    -cov                               # Enable coverage instrumentation
    -coverage: directory               # Directory to emit coverage counter files into
    -dump-c-flags: path                # Write all effective C compiler flags to file
    -dump-defines: path                # Write all active compile-time defines to file
    -dump-files: path                  # Write all parsed `.v` file paths to file
    -dump-modules: path                # Write all imported module paths to file
    -memory-limit: string              # Maximum memory budget for the compiler or C backend
    -message-limit: int                # Maximum number of compiler errors to display
    -path: string                      # Custom module lookup path list (`@vlib|@vmodules`)
    -v                                 # Enable verbose compiler logging
)

# Print V help or version information.
@example "Compile a file and output its executable" "v <path_to_file_v>"
@example "Compile the current project or directory" "v ."
export extern v [
    (
        -h                             # Show general V usage help
        | --help                       # Show general V usage help
        | -version                     # Print V compiler version
        | --version                    # Print V compiler version
    )
]

# Direct `.v`, `.vsh`, or `.vv` source path (or `.`) compiled directly by `v`.
type v-direct-target = [stem: text "." ext: string@[v vsh vv]] | ["."]

# V compiler and package tool (`v [options] [command | target]`).
@global
export extern v [
    target?: v-direct-target           # Direct `.v`/`.vsh` file or `.` directory to compile
    ...v-compiler-flags
]

# Compile and immediately run a V program or `.v` file.
@options-first
@example "Compile a file and run it" "v run <path_to_file_v>"
export extern "v run" [
    target: v-target-arg               # `.v` file or project directory to compile and run
    ...args: string                    # Arguments forwarded to the compiled executable
    ...v-compiler-flags
]

# Compile once and run cached executable when sources are unchanged.
@options-first
@example "Compile a file and run it, output its executable" "v crun <path_to_file_v>"
export extern "v crun" [
    target: v-target-arg               # `.v` file or project directory to compile and cache-run
    ...args: string                    # Arguments forwarded to the compiled executable
    ...v-compiler-flags
]

# Recompile or re-run automatically whenever V source files change.
@example "Re-compile on every modification to a file" "v watch <path_to_file_v>"
@example "Re-run on every modification to a file" "v watch run <path_to_file_v>"
export extern "v watch" [
    ...targets: string                 # Optional `run` keyword, flags, and target file or directory
    -clear                             # Clear terminal before each rebuild cycle
    -ignore*: string                   # File or folder glob pattern to ignore when watching
    -only*: string                     # Only watch files matching pattern
    -before: string                    # Shell command to execute before each cycle
    -after: string                     # Shell command to execute after each cycle
    -s                                 # Silent watch mode without status banners
    ...v-compiler-flags
]

# Compile a V source file, `.vsh` script, or directory without running it.
export extern "v build" [
    target?: v-target-arg              # File or directory to build
    ...v-compiler-flags
]

# Precompile a V module into the module cache.
export extern "v build-module" [
    module_dir: directory              # Path to the V module directory to precompile
    ...v-compiler-flags
]

# Compile and run `*_test.v` test files and directories.
export extern "v test" [
    ...targets: v-target-arg           # Test files or directories to execute
    -run-only: list<string>            # Comma-separated glob patterns of `test_*` functions to run
    -timeout: int                      # Per-test execution timeout in seconds (0 disables)
    -retry-timeouts                    # Allow retrying test cases that failed due to timeout
    -fail-fast                         # Stop test suite after the first failing test
    ...v-compiler-flags
]

# Format V source files or directories.
@example "Format a file and write to it" "v fmt -w <path_to_file_v>"
export extern "v fmt" [
    ...targets: v-target-arg           # `.v` files or directories to format
    (
        -w                             # Write formatted code back to source files in place
        | -c                           # Check formatting and exit with code 2 if unformatted
        | -verify                      # Strictly verify formatting without modifying files
        | -diff                        # Display unified diff against formatted output
        | -l                           # List files whose formatting differs from canonical vfmt
    )?
    -no-migrate-json2                  # Skip automatic migration from legacy `json` to `json2`
    -v                                 # Enable verbose formatter logging
]

# Report suspicious or non-idiomatic V code constructs.
export extern "v vet" [
    ...targets: v-target-arg           # `.v` files or directories to inspect
    -W                                 # Exit with non-zero code even when only warnings are found
    -w                                 # Suppress warning messages on stderr
    -hide-warnings                     # Long alias for -w
    -v                                 # Enable verbose vet logging
    -verbose                           # Long alias for -v
    -F                                 # Report empty or overly long function declarations
    -I                                 # Report functions eligible for inlining
    -p                                 # Report undocumented private functions as well as pub fn
    -r                                 # Report repeated expressions in source
]

# Prove scalar contracts, assertions, and arithmetic safety with Z3 or cvc5.
export extern "v verify" [
    ...targets: v-target-arg           # `.v` files or directories to verify
]

# Generate documentation for a V module, directory, or file.
export extern "v doc" [
    target?: v-target-arg              # Module name, directory, or `.v` file
    symbol?: string                    # Optional symbol name within the module
    -all                               # Include private functions, structs, constants, and enums
    (
        -color                         # Force ANSI colorized terminal output
        | -no-color                    # Force plain output without ANSI escape sequences
    )?
    -f: string@$V_DOC_FORMATS          # Output documentation format
    -h                                 # Show help for v doc
    -help                              # Long alias for -h
    -m                                 # Generate docs for all modules inside the folder
    -o: path                           # Output file or directory (`stdout` or `-` for stdout)
    -os: string@$V_OS                  # Target platform (`cross` or `all` for multi-platform symbols)
    -readme                            # Include README.md content when present
    -no-timestamp                      # Omit generation timestamps from output files
    -check-examples                    # Compile doc comment examples to ensure validity
    -open                              # Open generated HTML docs in default web browser
    -serve                             # Serve generated HTML docs over local HTTP
    -p: int                            # HTTP port when serving docs with -serve
    -v                                 # Enable verbose documentation generator logging
]

# Generate and open HTML documentation for the entire V standard library.
export extern "v vlib-docs" []

# Launch the interactive V Read-Eval-Print Loop.
export extern "v repl" [
    ...v-compiler-flags
]

# Update the V toolchain installation from upstream git.
export extern "v up" []

# Recompile the V compiler itself from its own source tree.
export extern "v self" [
    -prod                              # Build an optimized production V compiler binary
    -b: string@$V_BACKENDS             # Compiler backend to use (e.g. c or fastc)
]

# Display system, C compiler, and environment diagnostics for bug reports.
export extern "v doctor" []

# Locate and print declarations across the current V project.
export extern "v where" [
    symbol?: string                    # Symbol or declaration name to locate
    -v                                 # Verbose match output
]

# Initialize a V project (`v.mod` and main file) in the current directory.
export extern "v init" [
    --lib                              # Initialize as a library module instead of an application
]

# Scaffold a new V project in a newly created subdirectory.
export extern "v new" [
    name?: string                      # Name of the new project directory
    description?: string               # Short project description for v.mod
    --web                              # Use the veb web application template
    --lib                              # Scaffold a reusable library module
]

# Install one or more modules from VPM or git URLs.
export extern "v install" [
    ...modules: string@v-mod-packages | string  # VPM module names or git/hg URLs (`--git`, `--hg`)
    --git                              # Install from a Git repository URL
    --hg                               # Install from a Mercurial repository URL
    --once                             # Skip modules that are already installed
    -f                                 # Force reinstallation
    --force                            # Long alias for -f
    -v                                 # Verbose installer output
]

# Update installed VPM modules (or all modules when none are listed).
export extern "v update" [
    ...modules: string@v-mod-packages | string  # Installed module names to update
    -v                                 # Verbose update output
]

# Upgrade all outdated VPM modules.
export extern "v upgrade" []

# List installed VPM modules that have newer upstream versions.
export extern "v outdated" []

# List all VPM modules currently installed locally.
export extern "v list(ls)" []

# Remove installed VPM modules.
export extern "v remove" [
    ...modules: string@v-mod-packages | string  # Installed module names to remove
]

# Search VPM for modules matching keywords.
export extern "v search" [
    ...keywords: string                # Search keywords
]

# Display VPM metadata for a module.
export extern "v show" [
    module: string@v-mod-packages | string  # Module name to inspect
]

# Explain why a module is included in the project's dependency graph.
export extern "v why" [
    module: string@v-mod-packages | string  # Module name to trace
]

# Symlink the current project into `$VMODULES`.
export extern "v link" []

# Remove the `$VMODULES` symlink for the current project.
export extern "v unlink" []

# Increment the project version in `v.mod`.
export extern "v bump" [
    kind?: string@$V_BUMP_KINDS        # Version segment to increment (patch, minor, major)
]

# Translate C/C++ files or compile commands to V source via `c2v`.
export extern "v translate" [
    ...paths: path                     # C header/source files, directories, or compile_commands.json
    -wrapper                           # Generate V wrapper bindings instead of full translation
    -o: path                           # Output V file or directory
]

# Compile GLSL shaders to cross-platform headers via `sokol-shdc`.
export extern "v shader" [
    ...paths: path                     # Shader `.glsl` files or directories
    -f                                 # Force shader tool redownload or rebuild
    -v                                 # Verbose shader compilation output
]

# Report public declarations missing documentation comments.
export extern "v missdoc" [
    ...targets: v-target-arg           # `.v` files or directories to audit
    --private                          # Check private symbols too
    --no-line-numbers                  # Omit line numbers in output
    --exclude*: string                 # Exclude matching paths
    --relative-paths                   # Print workspace-relative paths
    --verify                           # Exit non-zero if undocumented symbols exist
]

# File a pre-filled bug report on V's issue tracker.
export extern "v bug" [
    file?: path                        # Failing `.v` file to include in diagnostic report
    -v                                 # Verbose diagnostic output
    -y                                 # Open browser without interactive confirmation
]

# Create a system-wide symlink for the `v` executable.
export extern "v symlink" [
    --githubci                         # Configure path for GitHub Actions runners
]

# Download a file over HTTP/HTTPS using V's built-in fetcher.
export extern "v download" [
    url: string                        # Source HTTP/HTTPS URL
    -o: path                           # Target file path to save download
    --sha1: string                     # Verify downloaded file against expected SHA-1 hex digest
    --sha256: string                   # Verify downloaded file against expected SHA-256 hex digest
    --continue(-c)                     # Resume an interrupted partial download
    --retries: int                     # Number of download retry attempts
    --delay: string                    # Delay between retry attempts
]

# Export a JSON AST dump for a `.v` source file.
export extern "v ast" [
    file: path                         # `.v` source file to dump
    -w                                 # Watch file and regenerate AST on save
    -c                                 # Compile file alongside AST generation
    -p                                 # Pretty-print AST output to stdout
    -t                                 # Emit compact tree representation
    --terse                            # Omit verbose node metadata fields
    --hide*: string                    # Hide specified AST field names
]

# Compile and run with V compiler internal parser/checker tracing enabled.
export extern "v tracev" [
    target: v-target-arg               # `.v` file or directory to compile under tracev
    ...v-compiler-flags
]

# Remove build artifacts left behind by V compilations.
export extern "v clean" [
    ...targets: directory              # Directories to clean (defaults to current project)
]

# Build coverage reports from `-coverage` counter directories.
export extern "v cover" [
    ...dirs: directory                 # Coverage data directories
    -o: path                           # Output report path
    -f: string@[lcov html text json]   # Coverage report output format
    -filter: string                    # Filter reported source files by substring or pattern
    -hotspots                          # List most frequently executed lines
    -P                                 # Print annotated source lines
]

# Print environment variables that steer V and their effective values.
export extern "v env" []

# Run a WebAssembly module with V's built-in WASM runtime.
@options-first
export extern "v wasm" [
    file: path                         # `.wasm` module file to execute
    ...args: string                    # Arguments passed to the WebAssembly module
    --invoke: string                   # Exported function name to invoke
]

# Wipe V's precompiled module cache directory.
export extern "v wipe-cache" []

# Print the V compiler version and exit.
export extern "v version" []

# Show detailed help for a V command or topic.
export extern "v help" [
    topic?: string@$V_HELP_TOPICS      # Command or topic name
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
