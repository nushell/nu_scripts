# Completions for zig and zvm, written in the completion language.
#
# Checked against Zig 0.17.1. zig's compiler options are single-dash words (`-target`,
# `-femit-bin=…`). `zig build` completes the steps and `-D` options of build.zig (from
# `zig build -l` and `zig build -h`), `-target` the targets of `zig targets`; zvm, the Zig version
# manager, completes the installed versions, and `zvm run` completes the zig command it runs.

# --- Sources --------------------------------------------------------------------------------------

# The installed Zig versions.
@refresh 10sec
export def zvm-versions []: nothing -> list<string> {
    let out = try { ^zvm list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | each { str trim | str trim --left --char '*' | str trim } | where $it != ''
}

# Common targets, for when `zig targets` can't be run.
const ZIG_FALLBACK_TARGETS = [
    native
    x86_64-linux-gnu x86_64-linux-musl aarch64-linux-gnu aarch64-linux-musl
    riscv64-linux-gnu riscv64-linux-musl arm-linux-gnueabihf loongarch64-linux-gnu
    x86_64-macos aarch64-macos
    x86_64-windows-gnu x86_64-windows-msvc aarch64-windows-gnu aarch64-windows-msvc
    x86_64-freebsd aarch64-freebsd
    wasm32-wasi wasm32-freestanding wasm64-freestanding
]

# -O modes: the names `zig build-exe --help` lists, and the older ones it still reads.
const ZIG_OPTIMIZE = {
    debug: "Safety checks on, fast compilation (default)"
    safe: "Optimizations and safety checks"
    fast: "Optimizations, no safety checks"
    small: "Optimize for size, no safety checks"
    Debug: "Same as debug"
    ReleaseSafe: "Same as safe"
    ReleaseFast: "Same as fast"
    ReleaseSmall: "Same as small"
}

const ZIG_OFMT = {
    elf: "Executable and Linking Format"
    c: "C source code"
    wasm: "WebAssembly"
    coff: "Common Object File Format (Windows)"
    macho: "macOS relocatables"
    spirv: "SPIR-V"
    plan9: "Plan 9 object format"
    hex: "Intel IHEX"
    raw: "Machine code, dumped directly"
}

const ZIG_MCMODEL = [default extreme kernel large medany medium medlow medmid normal small tiny]

# Zig target triples (`zig targets`), with common ones as fallback.
@refresh once
export def zig-targets []: nothing -> list<string> {
    let out = try { ^zig targets | complete } catch { return $ZIG_FALLBACK_TARGETS }
    if $out.exit_code != 0 { return $ZIG_FALLBACK_TARGETS }
    # `zig targets` prints ZON: take the strings of its `.libc = .{ ... }` list.
    let parsed = $out.stdout | lines
        | skip until {|l| $l =~ '^\s*\.libc\s*=' } | skip 1 | take while {|l| $l !~ '^\s*\},?$' }
        | str trim | str trim --char ',' | str trim --char '"' | where $it != ''
    if ($parsed | is-empty) { $ZIG_FALLBACK_TARGETS } else { $parsed | prepend native | uniq }
}

# The steps of build.zig, described: from `zig build -l` (which runs build.zig), else read from
# its `b.step("name", "description")` calls when it doesn't build.
@refresh --watch [build.zig build.zig.zon]
export def zig-build [--build-file: path]: nothing -> table<value: string, description: string> {
    let file = if ($build_file | is-empty) { [] } else { [--build-file $build_file] }
    let out = try { ^zig build ...$file -l | complete } catch { null }
    if $out != null and $out.exit_code == 0 {
        return ($out.stdout | lines
            | parse --regex '^\s+(?<value>\S+?)(?:\s+\(default\))?\s{2,}(?<description>.+)$'
            | update description { str trim })
    }
    let text = try { open --raw ($build_file | default build.zig) } catch { return [] }
    [[value description]; [install 'Copy build artifacts to prefix path'] [uninstall 'Remove build artifacts from prefix path']]
    | append ($text | parse --regex '\.step\(\s*"(?<value>[^"]+)"\s*,\s*"(?<description>[^"]*)"')
    | uniq-by value
}

# The `-D` options of build.zig, from `zig build -h` (which runs build.zig): each with its type,
# description and the values listed for it.
def zig-build-help [build_file?: path]: nothing -> table<option: string, type: string, description: string, values: list<string>> {
    let file = if ($build_file | is-empty) { [] } else { [--build-file $build_file] }
    let out = try { ^zig build ...$file -h | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    let section = $out.stdout | lines
        | skip until {|l| $l starts-with 'Project-Specific Options:' } | skip 1
        | take until {|l| $l != '' and not ($l starts-with ' ') }
    mut rows = []
    mut listing = false
    for line in $section {
        let option = $line | parse --regex '^\s+-D(?<option>[^=\s]+)=\[(?<type>[^\]]*)\]\s*(?<description>.*)$'
        if ($option | is-not-empty) {
            $rows = $rows | append ($option.0 | insert values [])
            $listing = false
        } else if ($line | str trim) == 'Supported Values:' {
            $listing = true
        } else if $listing and ($line | str trim) != '' {
            let value = $line | str trim
            $rows = $rows | drop | append ($rows | last | update values { append $value })
        }
    }
    $rows
}

# The `-D` options of build.zig, described.
@refresh --watch [build.zig build.zig.zon]
def zig-build-options [--build-file: path]: nothing -> table<value: string, description: string> {
    zig-build-help $build_file | each {|o| {value: $o.option, description: $o.description} }
}

# The values of build.zig's `-D` options: the listed ones, true and false for a bool, the targets
# for `-Dtarget` and the object formats for `-Dofmt`.
@refresh --watch [build.zig build.zig.zon]
def zig-build-option-values [--build-file: path]: nothing -> table<option: string, value: string, description: string> {
    zig-build-help $build_file | each {|o|
        let values = if $o.type == bool {
            [true false]
        } else if $o.option == target {
            zig-targets
        } else if $o.option == ofmt {
            $ZIG_OFMT | columns
        } else {
            $o.values
        }
        $values | each {|v| {option: $o.option, value: $v, description: $o.description} }
    } | flatten
}

# A module: -M<name>[=<src>].
type zig-module = [name: string ("=" src: path)?]

# An entry of the next module's import table: [<import>=]<name>.
type zig-dep = [(import: string "=")? name: string]

# A C macro: <name>[=<value>].
type zig-macro = [name: string ("=" value: string)?]

# A build.zig option: -D<option>[=<value>].
type zig-build-option = [option: string@zig-build-options ("=" value: string@zig-build-option-values.value)?]

# Compiler options
type zig-compile-flags = (
    --color: string@[auto off on]  # Enable or disable colored error messages
    "-j<jobs>": int  # Limit concurrent jobs (default: all CPU cores)
    (-fincremental | -fno-incremental)*  # Enable or disable incremental compilation
    (-femit-bin[=]: path | -fno-emit-bin)*  # Output machine code (default), or don't
    (-femit-asm[=]: path | -fno-emit-asm)*  # Output .s (assembly code)
    (-femit-llvm-ir[=]: path | -fno-emit-llvm-ir)*  # Produce a .ll file with optimized LLVM IR
    (-femit-llvm-bc[=]: path | -fno-emit-llvm-bc)*  # Produce an optimized LLVM module as a .bc file
    (-femit-h[=]: path | -fno-emit-h)*  # Generate a C header file (.h)
    (-femit-docs[=]: directory | -fno-emit-docs)*  # Create a docs/ dir with html documentation
    (-femit-implib[=]: path | -fno-emit-implib)*  # Produce an import .lib when building a Windows DLL
    --show-builtin  # Output the source of @import("builtin") then exit
    --cache-dir: directory  # Override the local cache directory
    --global-cache-dir: directory  # Override the global cache directory
    --zig-lib-dir: directory  # Override path to Zig installation lib directory
    --build-root: directory  # Override path to project source files
    --name: string  # Compilation unit name (not a file path)
    "-M<module>*": zig-module  # Create a module from the per-module settings so far
    --libc: path  # Provide a file which specifies libc paths
    -x: string@[zig c "c++" assembler assembler-with-cpp objective-c "objective-c++" none]  # Treat subsequent input files as having this type
    --error-limit: int  # Set the maximum amount of distinct error values
    (-fllvm | -fno-llvm)*  # Force or prevent LLVM as the codegen backend
    (-flibllvm | -fno-libllvm)*  # Force or prevent the LLVM API in the codegen backend
    (-fclang | -fno-clang)*  # Force or prevent Clang as the C/C++ compilation backend
    (-fPIE | -fno-PIE)*  # Force-enable or disable Position Independent Executable
    (-flto | -fno-lto)*  # Force-enable or disable Link Time Optimization
    (-fdll-export-fns | -fno-dll-export-fns)*  # Mark exported functions as DLL exports (Windows)
    (-freference-trace[=]: int | -fno-reference-trace)*  # Lines of reference trace per compile error
    (-ffunction-sections | -fno-function-sections)*  # Place each function in a separate section
    (-fdata-sections | -fno-data-sections)*  # Place each data in a separate section
    -fpatchable-function-entry=: int  # Add this many NOPs of padding in function prologues
    -mexec-model=: string@[command reactor]  # Execution model (WASI)
    -municode  # Use wmain/wWinMain as entry point (Windows)
    --time-report  # Send timing diagnostics to --listen clients
    --dep*: zig-dep  # Add an entry to the next module's import table
    -target: string@zig-targets  # <arch><sub>-<os>-<abi>, see `zig targets`
    -O: string@$ZIG_OPTIMIZE  # Choose what to optimize for
    "-O<mode>": string@$ZIG_OPTIMIZE  # Choose what to optimize for
    -ofmt=: string@$ZIG_OFMT  # Override target object format
    -mcpu: string  # Specify target CPU and feature set
    -mcmodel=: string@$ZIG_MCMODEL  # Limit range of code and data virtual addresses
    (-mred-zone | -mno-red-zone)*  # Force-enable or disable the red zone
    (-fomit-frame-pointer | -fno-omit-frame-pointer)*  # Omit or store the stack frame pointer
    (-fPIC | -fno-PIC)*  # Force-enable or disable Position Independent Code
    (-fstack-check | -fno-stack-check)*  # Enable stack probing in unsafe builds, or disable it in safe ones
    (-fstack-protector | -fno-stack-protector)*  # Enable stack protection in unsafe builds, or disable it in safe ones
    (-fvalgrind | -fno-valgrind)*  # Include valgrind client requests in release builds, or omit them in debug ones
    (-fsanitize-c[=]: string@[full trap] | -fno-sanitize-c)*  # C undefined behavior detection
    (-fsanitize-thread | -fno-sanitize-thread)*  # Enable or disable Thread Sanitizer
    (-ffuzz | -fno-fuzz)*  # Enable or disable fuzz testing instrumentation
    (-fbuiltin | -fno-builtin)*  # Enable or disable implicit builtin knowledge of functions
    (-funwind-tables | -fasync-unwind-tables | -fno-unwind-tables)*  # Which unwind table entries to produce
    (-ferror-tracing | -fno-error-tracing)*  # Enable error tracing in release builds, or disable it in debug ones
    (-fsingle-threaded | -fno-single-threaded)*  # Whether code may assume there is only one thread
    (-fstrip | -fno-strip)*  # Omit or keep debug symbols
    -idirafter*: directory  # Add directory to AFTER include search path
    -isystem*: directory  # Add directory to SYSTEM include search path
    -I*: directory  # Add directory to include search path
    -I<dir>*: directory  # Add directory to include search path
    --embed-dir*=: directory  # Add directory to embed search path
    "-D<macro>*": zig-macro  # Define a C macro (1 if no value is given)
    -rcincludes=: string@[any msvc gnu none]  # Include paths for .rc source files
    -fopt-bisect-limit=: int  # Only run this many first LLVM optimization passes
    -fstack-report  # Print stack size diagnostics
    --verbose-link  # Display linker invocations
    --verbose-cc  # Display C compiler invocations
    --verbose-air  # Compiler debug output for Zig AIR
    --verbose-intern-pool  # Compiler debug output for InternPool
    --verbose-generic-instances  # Compiler debug output for generic instance generation
    --verbose-llvm-ir[=]: path  # Compiler debug output for unoptimized LLVM IR
    --verbose-llvm-bc=: path  # Compiler debug output for unoptimized LLVM BC
    --verbose-cimport  # Compiler debug output for C imports
    --verbose-llvm-cpu-features  # Compiler debug output for LLVM CPU features
    --debug-log*: string  # Print debug/info log messages for this scope
    --debug-compile-errors  # Crash with helpful diagnostics at the first compile error
    --debug-link-snapshot  # Dump linker state and output file information
    --debug-rt[=]: string@$ZIG_OPTIMIZE  # Build compiler runtime libraries with this optimization (default: debug)
    --debug-incremental  # Enable incremental compilation debug features
)

# Linker options
type zig-link-flags = (
    (-T<script>: path | --script: path)?  # Use a custom linker script
    --version-script: path  # Provide a version .map file
    (--undefined-version | --no-undefined-version)*  # Whether version scripts may refer to undefined symbols
    (--enable-new-dtags | --disable-new-dtags)*  # New (RUNPATH) or old (RPATH) dynamic tags
    (--dynamic-linker: path | --no-dynamic-linker)?  # Set the dynamic interpreter path, or set none
    --sysroot: directory  # Set the system root directory
    --version: string  # Dynamic library semver
    (-fentry[=]: string | -fno-entry)*  # Entry point: default, named, or none
    --force_undefined*: string  # The symbol must be defined for the link to succeed
    (-fsoname[=]: string | -fno-soname)*  # Override the default SONAME, or emit none
    (-flld | -fno-lld)*  # Force or prevent LLD as the linker
    (-fcompiler-rt | -fno-compiler-rt)*  # Always or never include compiler-rt symbols
    (-fubsan-rt | -fno-ubsan-rt)*  # Always or never include ubsan-rt symbols
    -rdynamic  # Add all symbols to the dynamic symbol table
    (-feach-lib-rpath | -fno-each-lib-rpath)*  # Whether to add an rpath for each used dynamic library
    (-fallow-shlib-undefined | -fno-allow-shlib-undefined)*  # Whether to allow undefined symbols in shared libraries
    (-fallow-so-scripts | -fno-allow-so-scripts)*  # Whether .so files may be GNU ld scripts
    --build-id[=]: string@[fast sha1 tree md5 uuid none]  # Embed a build ID in binaries
    (--eh-frame-hdr | --no-eh-frame-hdr)*  # Whether to pass --eh-frame-hdr to the linker
    --emit-relocs  # Output relocation sections for post-build tools
    -z*: string@[nodelete notext defs undefs origin nocopyreloc now lazy relro norelro "common-page-size=" "max-page-size="]  # Linker extension flag
    (-dynamic | -static)?  # Force output to be dynamically or statically linked
    -Bsymbolic  # Bind global references locally
    --compress-debug-sections=: string@[none zlib zstd]  # Compress debug sections
    (--gc-sections | --no-gc-sections)*  # Whether to remove unreachable functions and data
    --sort-section=: string@[name alignment]  # Sort wildcard section patterns
    --subsystem: string@[console windows posix native efi_application efi_boot_service_driver efi_rom efi_runtime_driver]  # /SUBSYSTEM for the linker (Windows)
    --stack: int  # Override default stack size
    --image-base: string  # Set base address for executable image
    -install_name=: string  # Add the dylib's install name (Darwin)
    --entitlements: path  # Entitlements file to embed in the code signature (Darwin)
    -pagezero_size: string  # Size of the __PAGEZERO segment, in hex (Darwin)
    -headerpad: string  # Minimum space for future load commands, in hex (Darwin)
    -headerpad_max_install_names  # Space as if all paths were MAXPATHLEN (Darwin)
    -dead_strip  # Remove unreachable functions and data (Darwin)
    -dead_strip_dylibs  # Remove unreachable dylibs (Darwin)
    -ObjC  # Load all members of static archives with Objective-C classes (Darwin)
    --import-memory  # Import memory from the environment (WebAssembly)
    --export-memory  # Export memory to the host (WebAssembly)
    --import-symbols  # Import missing symbols from the host environment (WebAssembly)
    --import-table  # Import function table from the host environment (WebAssembly)
    --export-table  # Export function table to the host environment (WebAssembly)
    --growable-table  # Let the function table grow (WebAssembly)
    --initial-memory=: int  # Initial size of the linear memory (WebAssembly)
    --max-memory=: int  # Maximum size of the linear memory (WebAssembly)
    --shared-memory  # Use shared linear memory (WebAssembly)
    --global-base=: int  # Where to start to place global data (WebAssembly)
    -l*: string  # Link against system library (only if actually used)
    -l<lib>*: string  # Link against system library (only if actually used)
    --library*: string  # Link against system library (only if actually used)
    -needed-l<lib>*: string  # Link against system library (even if unused)
    --needed-library*: string  # Link against system library (even if unused)
    -weak-l<lib>*: string  # Link against system library, marking its symbols weak
    -weak_library*: string  # Link against system library, marking its symbols weak
    -L*: directory  # Add a directory to the library search path
    -L<dir>*: directory  # Add a directory to the library search path
    --library-directory*: directory  # Add a directory to the library search path
    (
        -search_paths_first  # Per search path, dynamic lib then static lib
        | -search_paths_first_static  # Per search path, static lib then dynamic lib
        | -search_dylibs_first  # Dynamic libs in all search paths, then static libs
        | -search_static_first  # Static libs in all search paths, then dynamic libs
        | -search_dylibs_only  # Only search for dynamic libs
        | -search_static_only  # Only search for static libs
    )*
    -rpath*: directory  # Add directory to the runtime library search path
    -framework*: string  # Link against framework (Darwin)
    -needed_framework*: string  # Link against framework, even if unused (Darwin)
    -needed_library*: string  # Link against system library, even if unused (Darwin)
    -weak_framework*: string  # Link against framework, marking its symbols weak (Darwin)
    -F<dir>*: directory  # Add search path for frameworks (Darwin)
    --export*=: string  # Force a symbol to be exported (WebAssembly)
)

# Test options
type zig-test-flags = (
    --test-filter*: string  # Skip tests that do not match any filter
    --test-cmd*: string  # Test execution command, one argument at a time
    --test-cmd-bin  # Append the test binary path to the test command
    --test-runner: path  # Use a custom test runner
)

# Clang options
type zig-cc-flags = (
    -target: string@zig-targets  # Target triple
    -mcpu=: string  # Target CPU and features
    -march=: string  # Target architecture
    -mtune=: string  # Tune for this CPU
    -o: path  # Output file
    (-c | -S | -E)?  # Stop after compiling, after generating assembly, or after preprocessing
    -I*: directory  # Add directory to include search path
    -I<dir>*: directory  # Add directory to include search path
    -isystem*: directory  # Add directory to SYSTEM include search path
    -idirafter*: directory  # Add directory to AFTER include search path
    -L*: directory  # Add directory to library search path
    -L<dir>*: directory  # Add directory to library search path
    -l*: string  # Link against a library
    -l<lib>*: string  # Link against a library
    -D*: zig-macro  # Define a macro
    "-D<macro>*": zig-macro  # Define a macro
    -U*: string  # Undefine a macro
    -U<macro>*: string  # Undefine a macro
    "-O<level>": string@[0 1 2 3 s z fast g]  # Optimization level
    -g  # Generate debug information
    -std=: string@[c89 c99 c11 c17 c23 gnu89 gnu99 gnu11 gnu17 gnu23 "c++11" "c++14" "c++17" "c++20" "c++23" "c++26" "gnu++11" "gnu++14" "gnu++17" "gnu++20" "gnu++23"]  # Language standard
    -W<warning>*: string  # Enable or configure a warning (-Wall, -Wextra, -Werror)
    -fPIC  # Generate position-independent code
    -fPIE  # Generate position-independent executable code
    -flto  # Enable Link Time Optimization
    -pthread  # Support POSIX threads
    -fsanitize=: list<string@[address thread undefined memory leak cfi]>  # Turn on runtime checks
    --sysroot: directory  # Root directory for headers and libraries
    (-shared | -static)?  # Build a shared library, or link statically
    -v  # Show the commands to run
    --help(-h)  # Print help
)

# --- zvm ------------------------------------------------------------------------------------------

# Manage Zig versions.
export extern zvm [
    --silent  # Don't print logs and notices
    --skill  # Print zvm's agent skill and command reference
    --color: string@[on off toggle]  # Turn colored output on or off
]

# Print help or the version.
export extern zvm [
    (
        --help(-h)       # Print help
        | --version(-v)  # Print the version
    )
]

# Install a Zig version.
export extern "zvm install(i)" [
    version: string  # The version to install (master, or a release such as 0.13.0)
    --zls  # Also install the matching ZLS
    --full  # Install ZLS in full compatibility mode
    --force(-f)  # Install even if it is installed
    --skip-shasum(-s)  # Don't verify the download's checksum
    --skip-use(-k)  # Don't switch to the version
    --keep-and-rename(-n): string  # Keep the previous master build under this alias
    --keep: string  # Keep the previous master build under this alias
    --nomirror  # Download from ziglang.org instead of the mirrors
    --target-os: string@[linux macos windows freebsd]  # Install for this OS (ZVM_TARGET_OS)
    --target-arch: string@[x86_64 aarch64 arm riscv64]  # Install for this architecture (ZVM_TARGET_ARCH)
    "--http.timeout": int  # HTTP timeout in seconds (ZVM_HTTP_TIMEOUT)
    --help(-h)  # Print help
]

# Switch to an installed Zig version.
export extern "zvm use" [
    version?: string@zvm-versions  # The version or alias to use (default: build.zig.zon's)
    --sync  # Use the version the repository's build.zig.zon asks for
    --global(-g)  # Change the global default, even inside a `zvm env` shell
    --help(-h)  # Print help
]

# Run zig with a Zig version, without switching to it.
export extern "zvm run(exec)" [
    version: string@zvm-versions  # The version to run with
    ...command: string@(argv-of zig)  # The zig arguments
]

# List the installed Zig versions.
export extern "zvm list(ls)" [
    --all(-a)  # List the versions available to install too
    --vmu  # List the version map sources
    --help(-h)  # Print help
]

# List the Zig versions available to install.
export extern "zvm list-remote(ls-remote)" [
    --json  # Print them as JSON
    --help(-h)  # Print help
]

# Name installed Zig versions, or list and delete the names.
export extern "zvm alias(kv)" [
    name?: string  # The alias to show, set or delete
    version?: string@zvm-versions  # The version it names
    --clear  # Delete all aliases
    --delete(-d)  # Delete the alias
    --help(-h)  # Print help
]

# Remove an installed Zig version.
export extern "zvm uninstall(rm)" [
    version: string@zvm-versions  # The version to remove
    --help(-h)  # Print help
]

# Remove old downloads and unused versions.
export extern "zvm clean" [
    --help(-h)  # Print help
]

# Print the shell code that gives each shell its own Zig version.
export extern "zvm env" [
    --shell: string@[bash zsh fish powershell]  # The shell to print the code for
    --use-on-cd  # Switch versions when changing directory
    --help(-h)  # Print help
]

# Hard-link the files installed versions share.
export extern "zvm dedupe" [
    ...versions: string@zvm-versions  # The versions to deduplicate (default: all)
    --auto: string@[on off]  # Deduplicate after every install
    --help(-h)  # Print help
]

# Update zvm itself.
export extern "zvm upgrade" [
    --help(-h)  # Print help
]

# Show or change zvm's settings.
export extern "zvm settings" [
    key?: string  # The setting, as a .key path
    value?: string  # Its new value
    --check  # Report invalid settings
    --json  # Print the settings as JSON instead of opening the editor
    --raw-output(-r)  # Print strings without quotes
    --help(-h)  # Print help
]

# Set the mirror list to download from.
export extern "zvm mirrorlist" [
    url: string  # URL of the mirror list, default or disabled
    --help(-h)  # Print help
]

# Open a bug report, filled in.
export extern "zvm bug" [
    --print  # Print the report's URL instead of opening it
    --help(-h)  # Print help
]

# Print zvm's version.
export extern "zvm version" []

# Set the version maps to read releases from.
export extern "zvm vmu" [
    --help(-h)  # Print help
]

# Set the version map of Zig.
export extern "zvm vmu zig" [
    url: string  # URL of the version map, default or mach
]

# Set the version map of ZLS.
export extern "zvm vmu zls" [
    url: string  # URL of the version map, or default
]

# Print a completion script for a shell.
export extern "zvm completion" [
    shell: string@[bash zsh fish pwsh]  # The shell
]

# Print help for a command.
export extern "zvm help" [
    command?: string@[install use run list list-remote alias uninstall clean env dedupe upgrade settings mirrorlist bug version vmu completion]  # The command to describe
]

# --- zig ------------------------------------------------------------------------------------------

# Compile and build Zig, C and C++ code.
export extern zig [
    --help(-h)  # Print help
]

# Build project from build.zig.
@example "Compile and run the project in the current directory" "zig build run"
@example "Cross compile, build, and run a project for `x86_64` architecture and `windows` operating system" "zig build run -fwine -Dtarget=x86_64-windows"
export extern "zig build" [
    ...steps: string@zig-build  # Build steps (default: install)
    "-D<option>*": zig-build-option  # Set an option of build.zig
    --search-prefix*: directory  # Add a path to look for binaries, libraries, headers
    --sysroot: directory  # Set the system root directory
    --libc: path  # Provide a file which specifies libc paths
    --system: directory  # Disable package fetching; enable all integrations
    -fsys*=: string  # Enable a system integration
    -fno-sys*=: string  # Disable a system integration
    (-fdarling | -fno-darling)*  # Run macOS programs on Linux with Darling
    (-fqemu | -fno-qemu)*  # Run foreign-architecture programs on Linux with QEMU
    --libc-runtimes: directory  # Dynamic libcs for foreign architectures, for QEMU
    (-frosetta | -fno-rosetta)*  # Run x86_64 programs on ARM64 macOS with Rosetta
    (-fwasmtime | -fno-wasmtime)*  # Run WASI binaries with wasmtime
    (-fwine | -fno-wine)*  # Run Windows programs on Linux with Wine
    --list-steps(-l)  # Print available steps
    --prefix(-p): directory  # Where to install files (default: zig-out)
    --prefix-lib-dir: directory  # Where to install libraries
    --prefix-exe-dir: directory  # Where to install executables
    --prefix-include-dir: directory  # Where to install C header files
    --release[=]: string@[fast safe small]  # Request release mode, optionally with a preferred optimization
    --verbose  # Print commands before executing them
    --color: string@[auto off on]  # Enable or disable colored error messages
    --error-style: string@[verbose minimal verbose_clear minimal_clear]  # How build errors are printed
    --multiline-errors: string@[indent newline none]  # How multi-line error messages are printed
    --summary: string@[all new failures line none]  # Control the printing of the build summary
    "-j<jobs>": int  # Limit concurrent jobs (default: all CPU cores)
    --maxrss: string  # Limit memory usage (default: available memory)
    --skip-oom-steps  # Skip steps that would exceed --maxrss instead of failing
    --test-timeout: string  # Limit execution time of unit tests (with a unit: ns, us, ms, s, m, h)
    --watch  # Continuously rebuild when source files are modified
    --debounce: int  # Delay in ms before rebuilding after a change
    --webui[=]: string  # Enable the web interface on this IP address
    --fuzz[=]: string  # Continuously search for unit test failures, up to this many iterations
    --listen=: string@["-"]  # Enable the build server protocol on stdio
    --time-report  # Report compilation time of Zig code (implies --webui)
    (-fincremental | -fno-incremental)*  # Enable or disable incremental compilation
    --fetch[=]: string@[needed all]  # Fetch dependency tree and exit
    --fork*: directory  # Override a project of the dependency tree
    (-freference-trace[=]: int | -fno-reference-trace)*  # Lines of reference trace per compile error
    (-fallow-so-scripts | -fno-allow-so-scripts)*  # Whether .so files may be GNU ld scripts
    --error-limit: int  # Set the maximum amount of distinct error values
    --build-file: path  # Override path to build.zig
    --cache-dir: directory  # Override path to local Zig cache directory
    --zig-lib=: directory  # Override path to Zig lib directory
    --seed: int  # Seed for shuffling dependency traversal order
    --cache-poison[=]: string@[pure poisoned disallowed ignored]  # Override configuration caching behavior
    --print-configuration  # Render configuration as .zon
    --print-configuration-path  # Print the path to the binary configuration file
    --build-id[=]: string@[fast sha1 tree md5 uuid none]  # Embed a build ID in binaries
    --debug-log*: string  # Enable debugging the compiler for this scope
    --debug-pkg-config  # Fail if unknown pkg-config flags are encountered
    --verbose-link  # Compiler debug output for linking
    --verbose-air  # Compiler debug output for Zig AIR
    --verbose-llvm-ir  # Compiler debug output for LLVM IR
    --verbose-cimport  # Compiler debug output for C imports
    --verbose-cc  # Compiler debug output for C compilation
    --verbose-llvm-cpu-features  # Compiler debug output for LLVM CPU features
    --help(-h)  # Print help, with the options of build.zig
    --
    ...args: string  # Arguments for the steps that run programs
]

# Copy a package into the global cache and print its hash.
export extern "zig fetch" [
    url: string  # Package URL or path
    (
        --save[=]: string  # Add the fetched package to build.zig.zon (optionally as <name>)
        | --save-exact[=]: string  # Add the fetched package to build.zig.zon, storing the URL verbatim
    )?
    --cache-dir: directory  # Override path to local cache directory
    --pkg-dir: directory  # Override path to local package directory
    --debug-hash  # Print verbose hash information to stdout
    --debug-log*: string  # Print debug/info log messages for this scope
    --help(-h)  # Print help
]

# Initialize a Zig package in the working directory.
export extern "zig init" [
    --minimal(-m)  # Use minimal init template
    --help(-h)  # Print help
]

# Create executable from source or object files.
export extern "zig build-exe" [
    ...files: path  # Zig, C, C++, assembly or object files
    ...zig-compile-flags
    ...zig-link-flags
    --help(-h)  # Print help
]

# Create library from source or object files.
export extern "zig build-lib" [
    ...files: path  # Zig, C, C++, assembly or object files
    ...zig-compile-flags
    ...zig-link-flags
    --help(-h)  # Print help
]

# Create object from source or object files.
export extern "zig build-obj" [
    ...files: path  # Zig, C, C++, assembly or object files
    ...zig-compile-flags
    ...zig-link-flags
    --help(-h)  # Print help
]

# Perform unit testing.
@example "Create and run a test build" "zig test <path_to_file_zig>"
export extern "zig test" [
    ...files: path  # Files containing tests
    ...zig-compile-flags
    ...zig-link-flags
    ...zig-test-flags
    --test-no-exec  # Compile the test binary without running it
    --test-execve  # Run the test binary with execve instead of as a child process
    --help(-h)  # Print help
    --
    ...args: string  # Arguments for the test binary
]

# Create object for unit testing.
export extern "zig test-obj" [
    ...files: path  # Files containing tests
    ...zig-compile-flags
    ...zig-link-flags
    ...zig-test-flags
    --help(-h)  # Print help
]

# Create executable and run immediately.
export extern "zig run" [
    ...files: path  # Zig, C, C++, assembly or object files
    ...zig-compile-flags
    ...zig-link-flags
    --help(-h)  # Print help
    --
    ...args: string  # Arguments for the program
]

# Convert C code to Zig code.
@example "Translate a C file to `zig`" "zig translate-c -lc <path_to_file_c>"
export extern "zig translate-c" [
    file: path  # The C header or source file
    ...zig-compile-flags
    --help(-h)  # Print help
]

# Look for simple compile errors in a file.
export extern "zig ast-check" [
    file?: path  # The .zig or .zon file to check (standard input when left out)
    --zon  # Treat the input file as ZON, regardless of file extension
    -t  # Output ZIR in text form (debug option)
    --color: string@[auto off on]  # Enable or disable colored error messages
    --help(-h)  # Print help
]

# Reformat Zig source into canonical form.
@example "Reformat Zig source into canonical form" "zig fmt <path_to_file_zig>"
export extern "zig fmt" [
    ...paths: path  # Files or directories to format
    (
        --stdin  # Format code from stdin; output to stdout
        | --check  # List non-conforming files and exit with an error if the list is non-empty
    )?
    --ast-check  # Run zig ast-check on every file
    --exclude*: path  # Exclude file or directory from formatting
    --zon  # Treat all input files as ZON, regardless of file extension
    --complexity  # Print a complexity report for each file and in total
    --color: string@[auto off on]  # Enable or disable colored error messages
    --help(-h)  # Print help
]

# Minimize a bug report.
export extern "zig reduce" [
    checker: path  # Executable that exits 0 when a reduction is still interesting
    root_source_file: path  # The source file to reduce, relative to --main-mod-path
    --seed: int  # The random seed (default: 0)
    --skip-smoke-test  # Skip checking that the checker finds the input interesting
    --main-mod-path: directory  # The directory of the root module
    --mod*: [name: string ":" deps: string ":" src: path]  # Make a module available as a dependency
    --deps: list<zig-dep>  # The dependencies of the root module
    --help(-h)  # Print help
    --
    ...checker_arguments: string  # Arguments for the checker
]

# View standard library documentation in a browser.
export extern "zig std" [
    --port(-p): int  # Port to listen on (default: an ephemeral one)
    --[no-]open-browser  # Open a browser tab (default: unless a port is given)
    --help(-h)  # Print help
]

# Use Zig as a drop-in C compiler.
export extern "zig cc" [
    ...files: path  # C sources and objects
    ...zig-cc-flags
]

# Use Zig as a drop-in C++ compiler.
@example "Use Zig as a drop-in C++ compiler" "zig c++ <path_to_file_cpp>"
export extern "zig c++" [
    ...files: path  # C++ sources and objects
    ...zig-cc-flags
]

# Combine object files into a static archive.
export extern "zig ar" [
    operation?: string  # The operation and its modifiers (rcs, t, x, ...)
    archive?: path  # The archive
    ...files: path  # Its members
    --format: string@[default gnu darwin bsd bigarchive coff]  # Archive format to create
    --thin  # Create a thin archive
    --output: directory  # The directory to extract members to
    --help(-h)  # Print help
]

# Use Zig as a drop-in ranlib.
export extern "zig ranlib" [
    ...archives: path  # The archives to index
    (-D | -U)?  # Zero or actual timestamps and ids
    --help(-h)  # Print help
]

# Use Zig as a drop-in dlltool.exe.
export extern "zig dlltool" [
    ...files: path  # Input files
    --input-def(-d): path  # The .def file to read
    --output-lib(-l): path  # The import library to write
    --dllname(-D): string  # The DLL name
    --machine(-m): string@[i386 "i386:x86-64" arm arm64 arm64ec r4000]  # Target machine
    --kill-at(-k)  # Kill @n symbols from exports
    --no-leading-underscore  # Don't add leading underscores on symbols
    --temp-prefix(-t): path  # Prefix for temporary files (ignored)
    -I: path  # Identify the DLL name of an import library
    --identify-strict  # Fail when -I finds more than one DLL
    --help(-h)  # Print help
]

# Use Zig as a drop-in lib.exe.
export extern "zig lib" [
    ...files: path  # Object files and libraries to combine (options are /out:FILE style)
]

# Manipulate executables and relocatables.
export extern "zig objcopy" [
    input: path  # The input file
    output: path  # The output file
    --output-target(-O): string@[binary elf c wasm coff macho spirv plan9 hex raw]  # Format of the output file
    --only-section(-j): string  # Remove all but this section
    --pad-to: int  # Pad the last section up to this address
    --strip-debug(-g)  # Remove all debug sections
    --strip-all(-S)  # Remove all debug sections and the symbol table
    --only-keep-debug  # Keep only the debugging sections
    --add-gnu-debuglink: path  # Add a .gnu_debuglink section referring to this file
    --extract-to: path  # Extract the removed sections into this file
    --compress-debug-sections  # Compress DWARF debug sections with zlib
    --set-section-alignment: [name: string "=" alignment: int]  # Set the alignment of a section
    --set-section-flags: [name: string "=" flags: list<string@[alloc contents load noload readonly code data rom exclude shared debug large merge strings]>]  # Set the flags of a section
    --add-section: [name: string "=" file: path]  # Add a section with a file's content
    --help(-h)  # Print help
]

# Print information about executables and relocatables.
export extern "zig objdump" [
    file: path  # The file to inspect
    --all-headers  # File headers, linker member 2, member and section headers, relocations, symbols
    --exports[=]: string@[sort]  # Display exported symbols (=sort sorts import headers)
    --file-headers  # Display file-format specific headers
    --imports  # Display imported symbols
    --linker-member[=]: string@[1 2 longnames]  # Display an archive linker member (COFF)
    --member-headers  # Display archive member headers
    --elements=: list<string@[file-type header-name member-path newlines table-header all]>  # Formatting elements to display (-name removes one)
    --only-member*=: string  # Only archive members whose names contain this
    --only-section*=: string  # Only sections whose names contain this
    --only-symbol*=: string  # Only symbols whose names contain this
    --redact*=: string@[rva va ord size all]  # Redact a field kind
    --relocs  # Display relocations
    --snapshot(-s)  # Same as --redact=all --elements=-all
    --section-headers  # Display section headers
    --strings  # Display string tables
    --symbols  # Display symbol tables
    --tls  # Display TLS information
    --help(-h)  # Print help
]

# Use Zig as a drop-in rc.exe.
export extern "zig rc" [
    input: path  # The .rc file to compile
    output?: path  # The .res file to write (default: the input with .res)
    /v  # Print progress messages
    /d*: zig-macro  # Define a symbol
    /u*: string  # Undefine a symbol
    /fo: path  # The output file
    /l: string  # Default language, as a hexadecimal id (409)
    /ln: string  # Default language, as a name (en-us)
    /i*: directory  # Add an include path
    /x  # Ignore the INCLUDE environment variable
    /c: int  # Default code page (65001)
    /w  # Warn on an invalid code page instead of failing
    /y  # Suppress warnings for duplicate control IDs
    /n  # Null-terminate all strings in string tables
    /sl: int  # String literal length limit, in percent of 8192
    /p  # Only run the preprocessor, writing a .rcpp file
    "/:no-preprocess"  # Don't run the preprocessor
    "/:debug"  # Output the preprocessed file and the parsed AST
    "/:auto-includes": string@[any msvc gnu none]  # How to detect include paths
    "/:depfile": path  # Write the files the .rc depends on to this file
    "/:depfile-fmt": string@[json]  # Format of the depfile
    "/:input-format": string@[rc res rcpp]  # Format of the input
    "/:output-format": string@[res coff rcpp]  # Format of the output
    "/:target": string  # Target machine of COFF objects (X64, ARM64, x86_64, aarch64)
]

# Print the lib path, std path, cache directory and version.
export extern "zig env" []

# Print a zig-cache manifest file as ZON.
export extern "zig cache-cat" [
    ...manifests: path  # .zig-cache/h/* manifest files
    --help(-h)  # Print help
]

# Print the native libc paths file, or validate one.
export extern "zig libc" [
    file?: path  # A libc paths file to validate
    -target: string@zig-targets  # The target, for -includes
    -includes  # Print the libc include directories of the target
    --help(-h)  # Print help
]

# List the available compilation targets.
export extern "zig targets" []

# Print the version.
export extern "zig version" []

# Print the Zen of Zig.
export extern "zig zen" []

# Print help.
export extern "zig help" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
