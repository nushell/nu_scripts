# Completions for zig and zvm, written in the completion language.
#
# zig's compiler options are single-dash words (`-target`, `-femit-bin=…`). `zig build` completes the
# steps of build.zig (`zig build -l`), `-target` the targets of `zig targets`; zvm, the Zig version
# manager, completes the installed versions.

# The installed Zig versions.
@refresh 10sec
export def zvm-versions []: nothing -> list<string> {
    try {
        ^zvm list
        | lines
    } catch { [] }
}


# The steps of build.zig, described.
@refresh --watch [build.zig build.zig.zon]
export def zig-build []: nothing -> table<value: string, description: string> {
    try {
        ^zig build -l
        | lines
        | parse --regex '^\s+(\S+)(?:\s+\(default\))?\s{2,}(.+)'
        | rename value description
        | update description { str trim }
    } catch { [] }
}

# Zig target triples (`zig targets`), with a short list of common ones as fallback.
@refresh once
export def zig-targets []: nothing -> list<string> {
    try {
        # `zig targets` prints ZON: take the strings of its `.libc = .{ ... }` list.
        ^zig targets | complete | get stdout | lines | skip until {|l| $l =~ '^\s*\.libc = ' } | skip 1 | take while {|l| $l !~ '^\s*\},?$' } | str trim | str trim --char ',' | str trim --char '"' | prepend native
    } catch {
        [x86_64-linux-gnu x86_64-linux-musl aarch64-linux-gnu aarch64-linux-musl x86_64-macos aarch64-macos x86_64-windows-gnu aarch64-windows-gnu wasm32-wasi wasm32-freestanding riscv64-linux-gnu native]
    }
}

const zig_O = [
    [value description];
    [Debug "Safety on, fast compile"]
    [ReleaseSafe "Optimizations + safety"]
    [ReleaseFast "Optimizations, no safety"]
    [ReleaseSmall "Optimize for size"]
]

# Manage Zig versions.
export extern zvm [
    (
        --help(-h)       # Print help
        | --version(-v)  # Print the version
    )?
]

# Switch to an installed Zig version.
export extern "zvm use" [
    --sync                        # Use the version the repository's build.zig.zon asks for
    version: string@zvm-versions  # The version to use
]

# Install a Zig version.
@alias [i]
export extern "zvm install" [
    --zls                 # Also install the matching ZLS
    --force(-f)           # Install even if it is installed
    version: string@none  # The version to install (master, or a release such as 0.13.0)
]

# Run a command with a Zig version, without switching to it.
export extern "zvm run" [
    version: string@zvm-versions  # The version to run with
    ...command: string@none       # The zig arguments
]

# List the installed Zig versions.
@alias [ls]
export extern "zvm list" [
    --all  # List the versions available to install too
    --vmu  # List the version map sources
]

# Remove an installed Zig version.
@alias [rm]
export extern "zvm uninstall" [
    version: string@zvm-versions  # The version to remove
]

# Remove old downloads and unused versions.
export extern "zvm clean" []

# Update zvm itself.
export extern "zvm upgrade" []

# Set the mirror list to download from.
export extern "zvm mirrorlist" [
    url: string@none  # URL of the mirror list, or default
]

# Set the version map to read releases from.
export extern "zvm vmu" [
    target: string@[zig zls]  # Whose version map to set
    url: string@none          # URL of the version map, or default or mach
]

# Print help for a command.
export extern "zvm help" [
    command?: string@[use install run list uninstall clean upgrade mirrorlist vmu]  # The command to describe
]

# Compile and build Zig, C and C++ code.
export extern zig [
    (
        --help(-h)  # Print help
    )?
]

# Look for simple compile errors in a file.
export extern "zig ast-check" [
    file?: path  # The .zig or .zon file to check (standard input when left out)
]

# Minimize a bug report.
export extern "zig reduce" [
    checker: path                      # Executable that exits 0 when a reduction is still interesting
    root_source_file: path             # The source file to reduce, relative to --main-mod-path
    --rebuild                          # Rebuild after every reduction step
    --
    ...checker_arguments: string@none  # Arguments passed to the checker (after --)
]

# Combine object files into a static archive.
export extern "zig ar" [
    archive: path     # The archive to write
    ...objects: path  # Object files to add
]

# Use Zig as a drop-in dlltool.exe.
export extern "zig dlltool" [
    --input-def: path     # The .def file to read
    --output-lib: path    # The import library to write
    ...files: path        # Input files
]

# Use Zig as a drop-in lib.exe.
export extern "zig lib" [
    ...files: path  # Object files and libraries to combine (options are /out:FILE style)
]

# Use Zig as a drop-in ranlib.
export extern "zig ranlib" [
    archive: path  # The archive to index
]

# Manipulate executables and relocatables.
export extern "zig objcopy" [
    input: path           # The input file
    output: path          # The output file
]

# Print information about executables and relocatables.
export extern "zig objdump" [
    file: path            # The file to inspect
]

# Use Zig as a drop-in rc.exe.
export extern "zig rc" [
    input: path    # The .rc file to compile
    output?: path  # The .res file to write (default: the input with .res)
]

# Print the lib path, std path, cache directory and version.
export extern "zig env" []

# Print help.
export extern "zig help" [
    command?: string@none  # The command to describe
]

# Print a zig-cache manifest file as ZON.
export extern "zig cache-cat" [
    manifest: path  # The manifest file
]

# View the standard library documentation in a browser.
export extern "zig std" []

# Print the native libc paths file, or validate one.
export extern "zig libc" [
    file?: path  # A libc paths file to validate
]

# List the available compilation targets.
export extern "zig targets" []

# Print the version.
export extern "zig version" []

# Print the Zen of Zig.
export extern "zig zen" []

# Create executable from source or object files
export extern "zig build-exe" [
    ...files: path                                       # Zig, C, C++, assembly or object files
    -O: string@$zig_O                                    # Choose what to optimize for
    -target: string@zig-targets                          # <arch><sub>-<os>-<abi>, see `zig targets`
    -mcpu: string@none                                   # Specify target CPU and feature set
    -ofmt: string@[elf c wasm coff macho spirv plan9 hex raw]  # Override target object format
    --name: string@none                                  # Compilation unit name (not a file path)
    -femit-bin[=]: path                                  # (default) Output machine code
    -fno-emit-bin                                        # Do not output machine code
    -femit-asm[=]: path                                  # Output .s (assembly code)
    -femit-llvm-ir[=]: path                              # Produce a .ll file with optimized LLVM IR
    -femit-h[=]: path                                    # Generate a C header file (.h)
    -femit-docs[=]: directory                            # Create a docs/ dir with html documentation
    --color: string@[auto off on]                        # Enable or disable colored error messages
    -fincremental                                        # Enable incremental compilation
    -fno-incremental                                     # Disable incremental compilation
    --cache-dir: directory                               # Override the local cache directory
    --global-cache-dir: directory                        # Override the global cache directory
    --zig-lib-dir: directory                             # Override path to Zig installation lib directory
    -fllvm                                               # Force using LLVM as the codegen backend
    -fno-llvm                                            # Prevent using LLVM as the codegen backend
    -flto                                                # Force-enable Link Time Optimization
    -fno-lto                                             # Force-disable Link Time Optimization
    -fPIC                                                # Force-enable Position Independent Code
    -fno-PIC                                             # Force-disable Position Independent Code
    -fstrip                                              # Omit debug symbols
    -fno-strip                                           # Keep debug symbols
    -fsingle-threaded                                    # Code assumes there is only one thread
    -fno-single-threaded                                 # Code may not assume there is only one thread
    -fsanitize-thread                                    # Enable Thread Sanitizer
    -fno-sanitize-thread                                 # Disable Thread Sanitizer
    -fvalgrind                                           # Include valgrind client requests in release builds
    -fno-valgrind                                        # Omit valgrind client requests in debug builds
    -lc                                                  # Link against system libc
    -lc++                                                # Link against libc++
    -isystem: directory                                  # Add directory to SYSTEM include search path
    -idirafter: directory                                # Add directory to AFTER include search path
    -L: directory                                        # Add a directory to the library search path
    -rpath: directory                                    # Add directory to the runtime library search path
    --sysroot: directory                                 # Set the system root directory
    --libc: path                                         # Provide a file which specifies libc paths
    --dynamic-linker: path                               # Set the dynamic interpreter path
    --script: path                                       # Use a custom linker script
    -x: string@[zig c c++ assembler assembler-with-cpp]  # Treat subsequent input files as having type <language>
    --error-limit: string@none                           # Set the maximum amount of distinct error values
    -j: string@none                                      # Limit concurrent jobs
    --verbose-link                                       # Display linker invocations
    --verbose-cc                                         # Display C compiler invocations
    --help(-h)                                           # Print help and exit
    (
        -dynamic                                         # Force output to be dynamically linked
        | -static                                        # Force output to be statically linked
    )?
]

# Create library from source or object files
export extern "zig build-lib" [
    ...files: path                                       # Zig, C, C++, assembly or object files
    -O: string@$zig_O                                    # Choose what to optimize for
    -target: string@zig-targets                          # <arch><sub>-<os>-<abi>, see `zig targets`
    -mcpu: string@none                                   # Specify target CPU and feature set
    -ofmt: string@[elf c wasm coff macho spirv plan9 hex raw]  # Override target object format
    --name: string@none                                  # Compilation unit name (not a file path)
    -femit-bin[=]: path                                  # (default) Output machine code
    -fno-emit-bin                                        # Do not output machine code
    -femit-asm[=]: path                                  # Output .s (assembly code)
    -femit-llvm-ir[=]: path                              # Produce a .ll file with optimized LLVM IR
    -femit-h[=]: path                                    # Generate a C header file (.h)
    -femit-docs[=]: directory                            # Create a docs/ dir with html documentation
    --color: string@[auto off on]                        # Enable or disable colored error messages
    -fincremental                                        # Enable incremental compilation
    -fno-incremental                                     # Disable incremental compilation
    --cache-dir: directory                               # Override the local cache directory
    --global-cache-dir: directory                        # Override the global cache directory
    --zig-lib-dir: directory                             # Override path to Zig installation lib directory
    -fllvm                                               # Force using LLVM as the codegen backend
    -fno-llvm                                            # Prevent using LLVM as the codegen backend
    -flto                                                # Force-enable Link Time Optimization
    -fno-lto                                             # Force-disable Link Time Optimization
    -fPIC                                                # Force-enable Position Independent Code
    -fno-PIC                                             # Force-disable Position Independent Code
    -fstrip                                              # Omit debug symbols
    -fno-strip                                           # Keep debug symbols
    -fsingle-threaded                                    # Code assumes there is only one thread
    -fno-single-threaded                                 # Code may not assume there is only one thread
    -fsanitize-thread                                    # Enable Thread Sanitizer
    -fno-sanitize-thread                                 # Disable Thread Sanitizer
    -fvalgrind                                           # Include valgrind client requests in release builds
    -fno-valgrind                                        # Omit valgrind client requests in debug builds
    -lc                                                  # Link against system libc
    -lc++                                                # Link against libc++
    -isystem: directory                                  # Add directory to SYSTEM include search path
    -idirafter: directory                                # Add directory to AFTER include search path
    -L: directory                                        # Add a directory to the library search path
    -rpath: directory                                    # Add directory to the runtime library search path
    --sysroot: directory                                 # Set the system root directory
    --libc: path                                         # Provide a file which specifies libc paths
    --dynamic-linker: path                               # Set the dynamic interpreter path
    --script: path                                       # Use a custom linker script
    -x: string@[zig c c++ assembler assembler-with-cpp]  # Treat subsequent input files as having type <language>
    --error-limit: string@none                           # Set the maximum amount of distinct error values
    -j: string@none                                      # Limit concurrent jobs
    --verbose-link                                       # Display linker invocations
    --verbose-cc                                         # Display C compiler invocations
    --help(-h)                                           # Print help and exit
    (
        -dynamic                                         # Force output to be dynamically linked
        | -static                                        # Force output to be statically linked
    )?
]

# Create object from source or object files
export extern "zig build-obj" [
    ...files: path                                       # Zig, C, C++, assembly or object files
    -O: string@$zig_O                                    # Choose what to optimize for
    -target: string@zig-targets                          # <arch><sub>-<os>-<abi>, see `zig targets`
    -mcpu: string@none                                   # Specify target CPU and feature set
    -ofmt: string@[elf c wasm coff macho spirv plan9 hex raw]  # Override target object format
    --name: string@none                                  # Compilation unit name (not a file path)
    -femit-bin[=]: path                                  # (default) Output machine code
    -fno-emit-bin                                        # Do not output machine code
    -femit-asm[=]: path                                  # Output .s (assembly code)
    -femit-llvm-ir[=]: path                              # Produce a .ll file with optimized LLVM IR
    -femit-h[=]: path                                    # Generate a C header file (.h)
    -femit-docs[=]: directory                            # Create a docs/ dir with html documentation
    --color: string@[auto off on]                        # Enable or disable colored error messages
    -fincremental                                        # Enable incremental compilation
    -fno-incremental                                     # Disable incremental compilation
    --cache-dir: directory                               # Override the local cache directory
    --global-cache-dir: directory                        # Override the global cache directory
    --zig-lib-dir: directory                             # Override path to Zig installation lib directory
    -fllvm                                               # Force using LLVM as the codegen backend
    -fno-llvm                                            # Prevent using LLVM as the codegen backend
    -flto                                                # Force-enable Link Time Optimization
    -fno-lto                                             # Force-disable Link Time Optimization
    -fPIC                                                # Force-enable Position Independent Code
    -fno-PIC                                             # Force-disable Position Independent Code
    -fstrip                                              # Omit debug symbols
    -fno-strip                                           # Keep debug symbols
    -fsingle-threaded                                    # Code assumes there is only one thread
    -fno-single-threaded                                 # Code may not assume there is only one thread
    -fsanitize-thread                                    # Enable Thread Sanitizer
    -fno-sanitize-thread                                 # Disable Thread Sanitizer
    -fvalgrind                                           # Include valgrind client requests in release builds
    -fno-valgrind                                        # Omit valgrind client requests in debug builds
    -lc                                                  # Link against system libc
    -lc++                                                # Link against libc++
    -isystem: directory                                  # Add directory to SYSTEM include search path
    -idirafter: directory                                # Add directory to AFTER include search path
    -L: directory                                        # Add a directory to the library search path
    -rpath: directory                                    # Add directory to the runtime library search path
    --sysroot: directory                                 # Set the system root directory
    --libc: path                                         # Provide a file which specifies libc paths
    --dynamic-linker: path                               # Set the dynamic interpreter path
    --script: path                                       # Use a custom linker script
    -x: string@[zig c c++ assembler assembler-with-cpp]  # Treat subsequent input files as having type <language>
    --error-limit: string@none                           # Set the maximum amount of distinct error values
    -j: string@none                                      # Limit concurrent jobs
    --verbose-link                                       # Display linker invocations
    --verbose-cc                                         # Display C compiler invocations
    --help(-h)                                           # Print help and exit
]

# Perform unit testing
export extern "zig test" [
    ...files: path                                       # Files containing tests
    -O: string@$zig_O                                    # Choose what to optimize for
    -target: string@zig-targets                          # <arch><sub>-<os>-<abi>, see `zig targets`
    -mcpu: string@none                                   # Specify target CPU and feature set
    -ofmt: string@[elf c wasm coff macho spirv plan9 hex raw]  # Override target object format
    --name: string@none                                  # Compilation unit name (not a file path)
    -femit-bin[=]: path                                  # (default) Output machine code
    -fno-emit-bin                                        # Do not output machine code
    -femit-asm[=]: path                                  # Output .s (assembly code)
    -femit-llvm-ir[=]: path                              # Produce a .ll file with optimized LLVM IR
    -femit-h[=]: path                                    # Generate a C header file (.h)
    -femit-docs[=]: directory                            # Create a docs/ dir with html documentation
    --color: string@[auto off on]                        # Enable or disable colored error messages
    -fincremental                                        # Enable incremental compilation
    -fno-incremental                                     # Disable incremental compilation
    --cache-dir: directory                               # Override the local cache directory
    --global-cache-dir: directory                        # Override the global cache directory
    --zig-lib-dir: directory                             # Override path to Zig installation lib directory
    -fllvm                                               # Force using LLVM as the codegen backend
    -fno-llvm                                            # Prevent using LLVM as the codegen backend
    -flto                                                # Force-enable Link Time Optimization
    -fno-lto                                             # Force-disable Link Time Optimization
    -fPIC                                                # Force-enable Position Independent Code
    -fno-PIC                                             # Force-disable Position Independent Code
    -fstrip                                              # Omit debug symbols
    -fno-strip                                           # Keep debug symbols
    -fsingle-threaded                                    # Code assumes there is only one thread
    -fno-single-threaded                                 # Code may not assume there is only one thread
    -fsanitize-thread                                    # Enable Thread Sanitizer
    -fno-sanitize-thread                                 # Disable Thread Sanitizer
    -fvalgrind                                           # Include valgrind client requests in release builds
    -fno-valgrind                                        # Omit valgrind client requests in debug builds
    -lc                                                  # Link against system libc
    -lc++                                                # Link against libc++
    -isystem: directory                                  # Add directory to SYSTEM include search path
    -idirafter: directory                                # Add directory to AFTER include search path
    -L: directory                                        # Add a directory to the library search path
    -rpath: directory                                    # Add directory to the runtime library search path
    --sysroot: directory                                 # Set the system root directory
    --libc: path                                         # Provide a file which specifies libc paths
    --dynamic-linker: path                               # Set the dynamic interpreter path
    --script: path                                       # Use a custom linker script
    -x: string@[zig c c++ assembler assembler-with-cpp]  # Treat subsequent input files as having type <language>
    --error-limit: string@none                           # Set the maximum amount of distinct error values
    -j: string@none                                      # Limit concurrent jobs
    --verbose-link                                       # Display linker invocations
    --verbose-cc                                         # Display C compiler invocations
    --help(-h)                                           # Print help and exit
    --test-filter: string@none                           # Skip tests that do not match any filter
    --test-name-prefix: string@none                      # Add prefix to all tests
    --test-cmd: string@none                              # Specify test execution command one arg at a time
    --test-no-exec                                       # Compiles test binary without running it
]

# Create object for unit testing
export extern "zig test-obj" [
    ...files: path                                       # Files containing tests
    -O: string@$zig_O                                    # Choose what to optimize for
    -target: string@zig-targets                          # <arch><sub>-<os>-<abi>, see `zig targets`
    -mcpu: string@none                                   # Specify target CPU and feature set
    -ofmt: string@[elf c wasm coff macho spirv plan9 hex raw]  # Override target object format
    --name: string@none                                  # Compilation unit name (not a file path)
    -femit-bin[=]: path                                  # (default) Output machine code
    -fno-emit-bin                                        # Do not output machine code
    -femit-asm[=]: path                                  # Output .s (assembly code)
    -femit-llvm-ir[=]: path                              # Produce a .ll file with optimized LLVM IR
    -femit-h[=]: path                                    # Generate a C header file (.h)
    -femit-docs[=]: directory                            # Create a docs/ dir with html documentation
    --color: string@[auto off on]                        # Enable or disable colored error messages
    -fincremental                                        # Enable incremental compilation
    -fno-incremental                                     # Disable incremental compilation
    --cache-dir: directory                               # Override the local cache directory
    --global-cache-dir: directory                        # Override the global cache directory
    --zig-lib-dir: directory                             # Override path to Zig installation lib directory
    -fllvm                                               # Force using LLVM as the codegen backend
    -fno-llvm                                            # Prevent using LLVM as the codegen backend
    -flto                                                # Force-enable Link Time Optimization
    -fno-lto                                             # Force-disable Link Time Optimization
    -fPIC                                                # Force-enable Position Independent Code
    -fno-PIC                                             # Force-disable Position Independent Code
    -fstrip                                              # Omit debug symbols
    -fno-strip                                           # Keep debug symbols
    -fsingle-threaded                                    # Code assumes there is only one thread
    -fno-single-threaded                                 # Code may not assume there is only one thread
    -fsanitize-thread                                    # Enable Thread Sanitizer
    -fno-sanitize-thread                                 # Disable Thread Sanitizer
    -fvalgrind                                           # Include valgrind client requests in release builds
    -fno-valgrind                                        # Omit valgrind client requests in debug builds
    -lc                                                  # Link against system libc
    -lc++                                                # Link against libc++
    -isystem: directory                                  # Add directory to SYSTEM include search path
    -idirafter: directory                                # Add directory to AFTER include search path
    -L: directory                                        # Add a directory to the library search path
    -rpath: directory                                    # Add directory to the runtime library search path
    --sysroot: directory                                 # Set the system root directory
    --libc: path                                         # Provide a file which specifies libc paths
    --dynamic-linker: path                               # Set the dynamic interpreter path
    --script: path                                       # Use a custom linker script
    -x: string@[zig c c++ assembler assembler-with-cpp]  # Treat subsequent input files as having type <language>
    --error-limit: string@none                           # Set the maximum amount of distinct error values
    -j: string@none                                      # Limit concurrent jobs
    --verbose-link                                       # Display linker invocations
    --verbose-cc                                         # Display C compiler invocations
    --help(-h)                                           # Print help and exit
    --test-filter: string@none                           # Skip tests that do not match any filter
]

# Create executable and run immediately
export extern "zig run" [
    ...files: path                                       # Source files (arguments after `--` go to the program)
    -O: string@$zig_O                                    # Choose what to optimize for
    -target: string@zig-targets                          # <arch><sub>-<os>-<abi>, see `zig targets`
    -mcpu: string@none                                   # Specify target CPU and feature set
    -ofmt: string@[elf c wasm coff macho spirv plan9 hex raw]  # Override target object format
    --name: string@none                                  # Compilation unit name (not a file path)
    -femit-bin[=]: path                                  # (default) Output machine code
    -fno-emit-bin                                        # Do not output machine code
    -femit-asm[=]: path                                  # Output .s (assembly code)
    -femit-llvm-ir[=]: path                              # Produce a .ll file with optimized LLVM IR
    -femit-h[=]: path                                    # Generate a C header file (.h)
    -femit-docs[=]: directory                            # Create a docs/ dir with html documentation
    --color: string@[auto off on]                        # Enable or disable colored error messages
    -fincremental                                        # Enable incremental compilation
    -fno-incremental                                     # Disable incremental compilation
    --cache-dir: directory                               # Override the local cache directory
    --global-cache-dir: directory                        # Override the global cache directory
    --zig-lib-dir: directory                             # Override path to Zig installation lib directory
    -fllvm                                               # Force using LLVM as the codegen backend
    -fno-llvm                                            # Prevent using LLVM as the codegen backend
    -flto                                                # Force-enable Link Time Optimization
    -fno-lto                                             # Force-disable Link Time Optimization
    -fPIC                                                # Force-enable Position Independent Code
    -fno-PIC                                             # Force-disable Position Independent Code
    -fstrip                                              # Omit debug symbols
    -fno-strip                                           # Keep debug symbols
    -fsingle-threaded                                    # Code assumes there is only one thread
    -fno-single-threaded                                 # Code may not assume there is only one thread
    -fsanitize-thread                                    # Enable Thread Sanitizer
    -fno-sanitize-thread                                 # Disable Thread Sanitizer
    -fvalgrind                                           # Include valgrind client requests in release builds
    -fno-valgrind                                        # Omit valgrind client requests in debug builds
    -lc                                                  # Link against system libc
    -lc++                                                # Link against libc++
    -isystem: directory                                  # Add directory to SYSTEM include search path
    -idirafter: directory                                # Add directory to AFTER include search path
    -L: directory                                        # Add a directory to the library search path
    -rpath: directory                                    # Add directory to the runtime library search path
    --sysroot: directory                                 # Set the system root directory
    --libc: path                                         # Provide a file which specifies libc paths
    --dynamic-linker: path                               # Set the dynamic interpreter path
    --script: path                                       # Use a custom linker script
    -x: string@[zig c c++ assembler assembler-with-cpp]  # Treat subsequent input files as having type <language>
    --error-limit: string@none                           # Set the maximum amount of distinct error values
    -j: string@none                                      # Limit concurrent jobs
    --verbose-link                                       # Display linker invocations
    --verbose-cc                                         # Display C compiler invocations
    --help(-h)                                           # Print help and exit
]

# Convert C code to Zig code
export extern "zig translate-c" [
    file: path                                           # The C header or source file
    -O: string@$zig_O                                    # Choose what to optimize for
    -target: string@zig-targets                          # <arch><sub>-<os>-<abi>, see `zig targets`
    -mcpu: string@none                                   # Specify target CPU and feature set
    -ofmt: string@[elf c wasm coff macho spirv plan9 hex raw]  # Override target object format
    --name: string@none                                  # Compilation unit name (not a file path)
    -femit-bin[=]: path                                  # (default) Output machine code
    -fno-emit-bin                                        # Do not output machine code
    -femit-asm[=]: path                                  # Output .s (assembly code)
    -femit-llvm-ir[=]: path                              # Produce a .ll file with optimized LLVM IR
    -femit-h[=]: path                                    # Generate a C header file (.h)
    -femit-docs[=]: directory                            # Create a docs/ dir with html documentation
    --color: string@[auto off on]                        # Enable or disable colored error messages
    -fincremental                                        # Enable incremental compilation
    -fno-incremental                                     # Disable incremental compilation
    --cache-dir: directory                               # Override the local cache directory
    --global-cache-dir: directory                        # Override the global cache directory
    --zig-lib-dir: directory                             # Override path to Zig installation lib directory
    -fllvm                                               # Force using LLVM as the codegen backend
    -fno-llvm                                            # Prevent using LLVM as the codegen backend
    -flto                                                # Force-enable Link Time Optimization
    -fno-lto                                             # Force-disable Link Time Optimization
    -fPIC                                                # Force-enable Position Independent Code
    -fno-PIC                                             # Force-disable Position Independent Code
    -fstrip                                              # Omit debug symbols
    -fno-strip                                           # Keep debug symbols
    -fsingle-threaded                                    # Code assumes there is only one thread
    -fno-single-threaded                                 # Code may not assume there is only one thread
    -fsanitize-thread                                    # Enable Thread Sanitizer
    -fno-sanitize-thread                                 # Disable Thread Sanitizer
    -fvalgrind                                           # Include valgrind client requests in release builds
    -fno-valgrind                                        # Omit valgrind client requests in debug builds
    -lc                                                  # Link against system libc
    -lc++                                                # Link against libc++
    -isystem: directory                                  # Add directory to SYSTEM include search path
    -idirafter: directory                                # Add directory to AFTER include search path
    -L: directory                                        # Add a directory to the library search path
    -rpath: directory                                    # Add directory to the runtime library search path
    --sysroot: directory                                 # Set the system root directory
    --libc: path                                         # Provide a file which specifies libc paths
    --dynamic-linker: path                               # Set the dynamic interpreter path
    --script: path                                       # Use a custom linker script
    -x: string@[zig c c++ assembler assembler-with-cpp]  # Treat subsequent input files as having type <language>
    --error-limit: string@none                           # Set the maximum amount of distinct error values
    -j: string@none                                      # Limit concurrent jobs
    --verbose-link                                       # Display linker invocations
    --verbose-cc                                         # Display C compiler invocations
    --help(-h)                                           # Print help and exit
]

# Build project from build.zig
export extern "zig build" [
    ...steps: string@zig-build                      # Build steps (and -D<option>=<value> options)
    --prefix(-p): directory                         # Where to install files (default: zig-out)
    --prefix-lib-dir: directory                     # Where to install libraries
    --prefix-exe-dir: directory                     # Where to install executables
    --prefix-include-dir: directory                 # Where to install C header files
    --release[=]: string@[fast safe small]          # Request release mode, optionally specifying a preferred optimization mode
    -fdarling                                       # Integration with system-installed Darling
    -fno-darling                                    # Don't run macOS binaries with Darling
    -fqemu                                          # Integration with system-installed QEMU
    -fno-qemu                                       # Don't run foreign binaries with QEMU
    -fwine                                          # Integration with system-installed Wine
    -fno-wine                                       # Don't run Windows binaries with Wine
    -fincremental                                   # Enable incremental compilation
    -fno-incremental                                # Disable incremental compilation
    --build-file: path                              # Override path to build.zig
    --cache-dir: directory                          # Override path to local Zig cache directory
    --global-cache-dir: directory                   # Override path to global Zig cache directory
    --zig-lib-dir: directory                        # Override path to Zig lib directory
    --build-runner: path                            # Override path to build runner
    --search-prefix: directory                      # Add a path to look for binaries, libraries, headers
    --sysroot: directory                            # Set the system root directory
    --libc: path                                    # Provide a file which specifies libc paths
    --system: directory                             # Disable package fetching; use packages from this directory
    --summary: string@[all new failures line none]  # Control the printing of the build summary
    --color: string@[auto off on]                   # Enable or disable colored error messages
    (
        --watch                                     # Continuously rebuild when source files are modified
        | --fuzz                                    # Continuously search for unit test failures
    )?
    --debounce: string@none                         # Delay before rebuilding after changed file detected
    --verbose                                       # Print commands before executing them
    --prominent-compile-errors                      # Buffer compile errors and display at end
    --fetch[=]: string@[needed all]                 # Fetch dependency tree and exit
    --list-steps(-l)                                # Print available steps
    --maxrss: string@none                           # Limit memory usage
    -j: string@none                                 # Limit concurrent jobs
    --help(-h)                                      # Print this help and exit
]

# Use Zig as a drop-in C compiler
export extern "zig cc" [
    ...files: path               # C sources and objects (clang-compatible flags)
    -target: string@zig-targets  # Target triple
    -o: path                     # Output file
    (
        -c                       # Only run preprocess, compile, and assemble steps
        | -S                     # Only run preprocess and compilation steps
        | -E                     # Only run the preprocessor
    )?
    -I: directory                # Add directory to include search path
    -L: directory                # Add directory to library search path
    -D: string@none              # Define a macro
    -O: string@[0 1 2 3 s z]     # Optimization level
    -g                           # Generate debug information
    -std: string@none            # Language standard
    (
        -shared                  # Build a shared library
        | -static                # Link statically
    )?
]

# Use Zig as a drop-in C++ compiler
export extern "zig "c++"" [
    ...files: path               # C++ sources and objects (clang-compatible flags)
    -target: string@zig-targets  # Target triple
    -o: path                     # Output file
    (
        -c                       # Only run preprocess, compile, and assemble steps
        | -S                     # Only run preprocess and compilation steps
        | -E                     # Only run the preprocessor
    )?
    -I: directory                # Add directory to include search path
    -L: directory                # Add directory to library search path
    -D: string@none              # Define a macro
    -O: string@[0 1 2 3 s z]     # Optimization level
    -g                           # Generate debug information
    -std: string@none            # Language standard
    (
        -shared                  # Build a shared library
        | -static                # Link statically
    )?
]

# Reformat Zig source into canonical form.
export extern "zig fmt" [
    ...paths: path                 # Files or directories to format
    (
        --stdin                    # Format code from stdin; output to stdout
        | --check                  # List non-conforming files and exit with an error if the list is non-empty
    )?
    --ast-check                    # Run zig ast-check on every file
    --exclude: path                # Exclude file or directory from formatting
    --zon                          # Treat all input files as ZON, regardless of file extension
    --color: string@[auto off on]  # Enable or disable colored error messages
    --help(-h)                     # Print this help and exit
]

# Initialize a Zig package in the working directory.
export extern "zig init" [
    --minimal(-m)  # Use minimal init template
    --help(-h)     # Print this help and exit
]

# Copy a package into the global cache and print its hash.
export extern "zig fetch" [
    url: string@none                    # Package URL or path
    (
        --save[=]: string@none          # Add the fetched package to build.zig.zon (optionally as <name>)
        | --save-exact[=]: string@none  # Add the fetched package to build.zig.zon, storing the URL verbatim
    )?
    --global-cache-dir: directory       # Override path to global Zig cache directory
    --debug-hash                        # Print verbose hash information to stdout
    --help(-h)                          # Print this help and exit
]
