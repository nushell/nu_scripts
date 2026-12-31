# Completions for xmake and xrepo, in the completion language.

const XMAKE_CONFIRMS = {
    yes: "Automatically answer yes to prompts"
    no: "Automatically answer no to prompts"
    def: "Use each prompt's default answer"
}

const XMAKE_PLATS = {
    linux: "Linux native or cross target"
    macosx: "Apple macOS target"
    windows: "Microsoft Windows (MSVC) target"
    mingw: "MinGW-w64 GCC/Clang Windows target"
    msys: "MSYS2 POSIX runtime target"
    cygwin: "Cygwin POSIX runtime target"
    android: "Android NDK target"
    iphoneos: "Apple iOS / iPadOS target"
    watchos: "Apple watchOS target"
    appletvos: "Apple tvOS target"
    applexros: "Apple visionOS target"
    harmony: "OpenHarmony / HarmonyOS NDK target"
    bsd: "FreeBSD / OpenBSD / NetBSD target"
    haiku: "Haiku OS target"
    wasm: "Emscripten / WASI WebAssembly target"
    cross: "Generic embedded or cross-compilation target"
}

const XMAKE_ARCHS = {
    x86_64: "64-bit x86_64"
    x64: "64-bit x86 (Windows/MSVC naming)"
    x86: "32-bit x86"
    i386: "32-bit i386"
    arm64: "64-bit ARM (Apple/Windows/Android)"
    arm64-v8a: "64-bit ARMv8-A (Android ABI)"
    aarch64: "64-bit ARM AArch64"
    arm: "32-bit ARM"
    armv7: "32-bit ARMv7"
    armeabi-v7a: "32-bit ARMv7-A (Android ABI)"
    riscv64: "64-bit RISC-V"
    riscv: "32-bit RISC-V"
    loong64: "64-bit LoongArch"
    wasm32: "32-bit WebAssembly"
    wasm64: "64-bit WebAssembly"
    mips64: "64-bit MIPS"
    ppc64: "64-bit PowerPC"
    s390x: "64-bit IBM Z"
}

const XMAKE_MODES = {
    debug: "Debug symbols enabled, optimizations disabled (`mode.debug`)"
    release: "Release optimizations enabled, symbols stripped (`mode.release`)"
    minsizerel: "Optimize for smallest binary size (`mode.minsizerel`)"
    releasedbg: "Release optimizations with debug symbols (`mode.releasedbg`)"
    asan: "AddressSanitizer memory error instrumentation (`mode.asan`)"
    tsan: "ThreadSanitizer data-race instrumentation (`mode.tsan`)"
    lsan: "LeakSanitizer memory leak detection (`mode.lsan`)"
    ubsan: "UndefinedBehaviorSanitizer instrumentation (`mode.ubsan`)"
    valgrind: "Valgrind-friendly debug build (`mode.valgrind`)"
    coverage: "Code coverage instrumentation (`mode.coverage`)"
    profile: "Profiler frame-pointer and symbol build (`mode.profile`)"
    check: "Assertions and runtime safety checks (`mode.check`)"
}

const XMAKE_KINDS = {
    static: "Static archive library (`libfoo.a` / `foo.lib`)"
    shared: "Dynamic shared library (`libfoo.so` / `.dylib` / `.dll`)"
    binary: "Executable binary program"
}

const XMAKE_XREPO_KINDS = {
    static: "Static package library build"
    shared: "Shared package library build"
}

const XMAKE_TOOLCHAINS = {
    gcc: "GNU Compiler Collection"
    clang: "LLVM Clang toolchain"
    llvm: "Full LLVM + Clang + LLD toolchain"
    msvc: "Microsoft Visual C++ toolchain"
    clang-cl: "LLVM Clang MSVC-compatible driver"
    mingw: "MinGW-w64 GCC/Clang toolchain"
    ndk: "Android NDK LLVM toolchain"
    xcode: "Apple Xcode Clang toolchain"
    emcc: "Emscripten WebAssembly toolchain"
    wasi: "WASI SDK WebAssembly toolchain"
    zig: "Zig C/C++/Zig toolchain"
    rust: "Rust `rustc` toolchain"
    go: "Go compiler toolchain"
    gfortran: "GNU Fortran toolchain"
    cuda: "NVIDIA CUDA `nvcc` toolchain"
    cross: "Custom prefix cross-compilation toolchain"
    sdcc: "Small Device C Compiler embedded toolchain"
    armcc: "Keil ARM Compiler 5"
    armclang: "ARM Compiler 6 (Clang-based)"
}

const XMAKE_RUNTIMES = {
    MT: "MSVC static multithreaded C/C++ runtime"
    MTd: "MSVC static debug multithreaded runtime"
    MD: "MSVC DLL multithreaded C/C++ runtime"
    MDd: "MSVC DLL debug multithreaded runtime"
    c++_static: "LLVM libc++ static runtime"
    c++_shared: "LLVM libc++ shared runtime"
    stdc++_static: "GNU libstdc++ static runtime"
    stdc++_shared: "GNU libstdc++ shared runtime"
}

const XMAKE_TRYBUILDS = {
    auto: "Auto-detect third-party build system"
    make: "GNU Make (`Makefile`)"
    autoconf: "GNU Autotools (`./configure`)"
    cmake: "CMake (`CMakeLists.txt`)"
    scons: "SCons (`SConstruct`)"
    meson: "Meson (`meson.build`)"
    bazel: "Bazel (`WORKSPACE` / `MODULE.bazel`)"
    ninja: "Ninja (`build.ninja`)"
    msbuild: "Visual Studio MSBuild (`.sln` / `.vcxproj`)"
    xcodebuild: "Apple Xcode (`.xcodeproj`)"
    ndkbuild: "Android `ndk-build` (`Android.mk`)"
    xrepo: "Xmake package repository build"
}

const XMAKE_APPLEDEVS = {
    iphone: "Physical iPhone / iPad device"
    simulator: "iOS / watchOS / tvOS Simulator"
    watchtv: "Apple Watch device"
    appletv: "Apple TV device"
    catalyst: "Mac Catalyst environment"
}

const XMAKE_PROJECT_KINDS = {
    make: "Generate portable Makefile"
    makefile: "Generate portable Makefile"
    xmakefile: "Generate Makefile wrapping `xmake` invocations"
    cmake: "Generate `CMakeLists.txt`"
    cmakelists: "Generate `CMakeLists.txt` (alias)"
    ninja: "Generate `build.ninja`"
    compile_flags: "Generate Clang `compile_flags.txt`"
    compile_commands: "Generate Clang `compile_commands.json` LSP database"
    xcode: "Generate Apple `.xcodeproj` project"
    vs: "Generate Visual Studio solution (auto-detected version)"
    vs2017: "Generate Visual Studio 2017 project"
    vs2019: "Generate Visual Studio 2019 project"
    vs2022: "Generate Visual Studio 2022 project"
    vs2026: "Generate Visual Studio 2026 project"
    vsxmake: "Generate Visual Studio project backed by Xmake rules"
    vsxmake2019: "Generate VS2019 Xmake-integrated project"
    vsxmake2022: "Generate VS2022 Xmake-integrated project"
    vsxmake2026: "Generate VS2026 Xmake-integrated project"
}

const XMAKE_SHOW_LISTS = {
    architectures: "All supported target CPU architectures"
    buildmodes: "Standard Xmake `mode.*` build rules"
    compilers: "Detected and supported language compilers"
    envs: "Xmake runtime environment variables"
    features: "Supported language and compiler features"
    licenses: "Recognized SPDX package license identifiers"
    links: "Configured link libraries across targets"
    modes: "Build modes configured in the current `xmake.lua`"
    options: "Custom options declared in the current `xmake.lua`"
    packages: "Required packages declared in `xmake.lua`"
    platforms: "All supported target operating system platforms"
    policies: "Available `set_policy(...)` configuration policies"
    rules: "Built-in and project-defined build rules"
    targets: "All targets declared in `xmake.lua`"
    templates: "Project templates available to `xmake create`"
    themes: "Color themes available for console output"
    toolchains: "All registered Xmake compiler toolchains"
    tools: "Low-level compiler/linker/archiver tools"
}

const XMAKE_SHOW_INFOS = {
    depgraph: "Target or package dependency graph"
    env: "Resolved build environment variables"
    target: "Detailed configuration of a project target"
    toolchain: "Resolved compiler paths and flags of a toolchain"
    rule: "Hooks and configuration of a build rule"
    option: "Current state and values of a project option"
}

const XMAKE_FORMATS = {
    plain: "Human-readable plain text output"
    json: "Machine-readable JSON output"
    dot: "Graphviz DOT dependency graph output"
}

const XMAKE_CLANG_STYLES = {
    LLVM: "LLVM coding style"
    Google: "Google C++ coding style"
    Chromium: "Chromium coding style"
    Mozilla: "Mozilla coding style"
    WebKit: "WebKit coding style"
}

const XMAKE_PKG_FORMATS = {
    local: "Local Xmake `.pkg` binary package (default)"
    remote: "Remote `xmake-repo` package definition template"
    oldpkg: "Legacy Xmake `.pkg` directory layout"
}

const XMAKE_CREATE_LANGS = {
    "c": "C project"
    "c++": "C++ project (default)"
    rust: "Rust project"
    go: "Go project"
    dlang: "D project"
    zig: "Zig project"
    fortran: "Fortran project"
    vala: "Vala + GLib project"
    objc: "Objective-C project"
    objc++: "Objective-C++ project"
    cuda: "NVIDIA CUDA project"
    swift: "Swift project"
    nim: "Nim project"
    pascal: "Free Pascal project"
}

const XMAKE_CREATE_TEMPLATES = {
    console: "Command-line executable project (default)"
    static: "Static library project"
    shared: "Shared dynamic library project"
    moduleonly: "Header-only or module-only library"
    qt.console: "Qt console application"
    qt.quickapp: "Qt Quick / QML GUI application"
    qt.widgetapp: "Qt Widgets desktop GUI application"
    qt.shared: "Qt shared library"
    qt.static: "Qt static library"
    wxwidgets: "wxWidgets desktop GUI application"
    tbox.console: "TBOX C console application"
}

const XMAKE_CHECKERS = {
    api: "Validate all `xmake.lua` API calls and argument values"
    "api.target": "Validate target-scoped `xmake.lua` API settings"
    "clang.tidy": "Run `clang-tidy` static analysis over C/C++ targets"
}

const XMAKE_BUILTIN_TASKS = [
    build b config f run r package p install i uninstall u clean c
    create check global g lua l macro m plugin project require q
    repo service show test update watch format doxygen
]

# Parse `target("...")`, `option("...")`, and `task("...")` declarations from `xmake.lua`.
@refresh --watch [xmake.lua]
export def xmake-workspace []: nothing -> table<name: string, kind: string, description: string> {
    let files = (
        (["xmake.lua" "*/xmake.lua"] | each {|pat| try { glob $pat } catch { [] } } | flatten)
    )
    if ($files | is-empty) {
        return []
    }
    mut rows = []
    for f in $files {
        let raw = (try { open --raw $f } catch { "" })
        if ($raw | is-empty) {
            continue
        }
        let cleaned = (
            $raw
            | lines
            | each {|l| $l | str replace --regex '--.*$' '' }
            | str join "\n"
        )
        let fname = ($f | path basename)
        for t in ($cleaned | parse --regex '\btarget\s*\(?\s*["\x27](?<name>[^"\x27]+)["\x27]\s*\)?') {
            $rows = ($rows | append {
                name: $t.name
                kind: "target"
                description: $"Target in ($fname)"
            })
        }
        for tk in ($cleaned | parse --regex '\btask\s*\(?\s*["\x27](?<name>[^"\x27]+)["\x27]\s*\)?') {
            if not ($tk.name in $XMAKE_BUILTIN_TASKS) {
                $rows = ($rows | append {
                    name: $tk.name
                    kind: "task"
                    description: $"Custom task in ($fname)"
                })
            }
        }
        let opt_parts = ($cleaned | split row --regex '\boption\s*\(?')
        for seg in ($opt_parts | skip 1) {
            let oname = ($seg | parse --regex '^\s*["\x27](?<name>[^"\x27]+)["\x27]' | get -o 0.name | default "")
            if ($oname | is-empty) {
                continue
            }
            let body = ($seg | split row --regex '\b(?:target|task|rule|package)\s*\(?' | first)
            let desc = ($body | parse --regex 'set_description\s*\(\s*["\x27](?<d>[^"\x27]+)["\x27]' | get -o 0.d | default $"Option in ($fname)")
            let is_bool = (($body =~ 'set_default\s*\(\s*(?:true|false)\s*\)') and not ($body =~ 'set_values\s*\('))
            if $is_bool {
                $rows = ($rows | append {
                    name: $oname
                    kind: "bool_option"
                    description: $"($desc) [y/n/true/false]"
                })
            } else {
                $rows = ($rows | append {
                    name: $oname
                    kind: "option"
                    description: $desc
                })
            }
        }
    }
    $rows | uniq-by name kind
}

# Parse `set_values(...)` inside `option("...")` blocks in `xmake.lua`.
@refresh --watch [xmake.lua]
export def xmake-option-values []: nothing -> table<opt: string, val: string, description: string> {
    if not ("xmake.lua" | path exists) {
        return [
            {opt: "*", val: "y", description: "Enable boolean option"}
            {opt: "*", val: "n", description: "Disable boolean option"}
        ]
    }
    let raw = (try { open --raw xmake.lua } catch { "" })
    let cleaned = ($raw | lines | each {|l| $l | str replace --regex '--.*$' '' } | str join "\n")
    mut rows = []
    for seg in ($cleaned | split row --regex '\boption\s*\(?' | skip 1) {
        let oname = ($seg | parse --regex '^\s*["\x27](?<name>[^"\x27]+)["\x27]' | get -o 0.name | default "")
        if ($oname | is-empty) {
            continue
        }
        let body = ($seg | split row --regex '\b(?:target|task|rule|package)\s*\(?' | first)
        let sv = ($body | parse --regex 'set_values\s*\((?<vals>[^)]+)\)' | get -o 0.vals | default "")
        if ($sv | is-not-empty) {
            for v in ($sv | parse --regex '["\x27](?<v>[^"\x27]+)["\x27]' | get v) {
                $rows = ($rows | append {opt: $oname, val: $v, description: $"Allowed value for --($oname)"})
            }
        } else if ($body =~ 'set_default\s*\(\s*(?:true|false)\s*\)') {
            for v in [y n true false] {
                $rows = ($rows | append {opt: $oname, val: $v, description: $"Boolean setting for --($oname)"})
            }
        }
    }
    $rows | uniq-by opt val
}

type xmake-plat-val = string@$XMAKE_PLATS | [custom: string]
type xmake-arch-val = string@$XMAKE_ARCHS | [custom: string]
type xmake-mode-val = string@$XMAKE_MODES | [custom: string]
type xmake-toolchain-val = string@$XMAKE_TOOLCHAINS | [custom: string]
type xmake-target-val = string@xmake-workspace.name(kind: target) | [custom: string]
type xmake-opt-val = string@xmake-option-values.val | [custom: string]

# Shared package matrix flags across `xrepo` subcommands
type xrepo-matrix-flags = (
    --kind(-k): string@$XMAKE_XREPO_KINDS                 # Package library linkage kind (`static` or `shared`)
    --plat(-p): xmake-plat-val                            # Target operating system platform
    --arch(-a): xmake-arch-val                            # Target CPU architecture
    --mode(-m): string@[release debug]                    # Package build mode (`release` or `debug`)
    --configs(-f): string                                 # Extra Lua package configuration key-values (e.g. `shared=true,ssl=openssl`)
)

# Shared global flags accepted by `xrepo`
type xrepo-common-flags = (
    --quiet(-q)                                           # Suppress non-essential output
    --yes(-y)                                             # Automatically confirm interactive prompts
    --confirm: string@$XMAKE_CONFIRMS                     # Default answer for confirmation prompts (`yes`, `no`, `def`)
    --verbose(-v)                                         # Print verbose execution output
    --root                                                # Allow running `xrepo` as root
    --diagnosis(-D)                                       # Print detailed backtraces and diagnosis logs
    --help(-h)                                            # Print command usage and options
)

# Cross-platform Lua-based build utility (`xmake`, defaults to `build` when no subcommand is given).
@global [--quiet --yes --confirm --verbose --root --diagnosis --help --file --project]
export extern xmake [
    --quiet(-q)                                           # Quiet operation
    --yes(-y)                                             # Automatically answer yes to confirmation prompts
    --confirm: string@$XMAKE_CONFIRMS                     # Default confirmation response (`yes`, `no`, `def`)
    --verbose(-v)                                         # Print verbose build commands and output
    --root                                                # Allow running `xmake` as the root user
    --diagnosis(-D)                                       # Print developer diagnosis info and backtraces
    --help(-h)                                            # Print help message and exit
    --version                                             # Print Xmake version and exit
    --file(-F): path                                      # Read a specific `xmake.lua` project file
    --project(-P): directory@cwd                          # Change to project directory before running
    --build(-b)                                           # Build target explicitly (default mode)
    --rebuild(-r)                                         # Force clean rebuild of selected target(s)
    --all(-a)                                             # Build all targets defined in `xmake.lua`
    --shallow                                             # Rebuild only given targets without rebuilding dependencies
    --group(-g): string                                   # Build targets matching group pattern (e.g. `test_*`)
    --dry-run                                             # Print build commands without executing them
    --jobs(-j): int                                       # Parallel compilation job count
    --linkjobs: int                                       # Parallel link job count
    --warning(-w)                                         # Enable compiler warning output
    --linkonly                                            # Run linking phase only using existing object files
    --files: string                                       # Compile only the specified source file path/glob pattern
    ...targets: string@xmake-workspace.name(kind: target) | string@xmake-workspace.name(kind: task) | string  # Target or custom `task("...")` names
]

# Configure target platform, architecture, build mode, toolchains, and project options (`xmake config|f`).
@example "Configure a project's build targets" "xmake f -p<macosx_linux_iphoneos> -a<x86_64_i386_arm64> -m<debug_release>"
export extern "xmake config(f)" [
    --clean(-c)                                           # Clear cached user configuration and tool detection cache
    --check                                               # Re-run toolchain detection while keeping user settings
    --export: path                                        # Export resolved configuration to a text file
    --import: path                                        # Import project configuration from a saved file
    --menu                                                # Open interactive TUI configuration menu
    --plat(-p): xmake-plat-val                            # Target platform (`linux`, `macosx`, `windows`, `mingw`, `android`, `wasm`, `cross`, ...)
    --arch(-a): xmake-arch-val                            # Target CPU architecture (`x86_64`, `arm64`, `riscv64`, `wasm32`, ...)
    --mode(-m): xmake-mode-val                            # Build mode (`debug`, `release`, `minsizerel`, `releasedbg`, `asan`, `tsan`, ...)
    --kind(-k): string@$XMAKE_KINDS                       # Default library target kind (`static`, `shared`, `binary`)
    --host: string                                        # Override detected host OS environment
    --policies: list<string>                              # Comma-separated project policies (`package.fetch_only`, ...)
    --require: string@[yes no]                            # Enable or skip pulling required packages (`yes` or `no`)
    --pkg_searchdirs: string                              # Local search directories for remote package archives
    --cross: string                                       # Cross-compiler prefix (e.g. `aarch64-linux-gnu-`)
    --target_os: string                                   # Target OS name when `--plat=cross`
    --bin: directory                                      # Cross-toolchain `bin/` directory
    --sdk: directory                                      # Cross-compilation SDK root directory
    --toolchain: xmake-toolchain-val                      # Compiler toolchain (`clang`, `gcc`, `llvm`, `msvc`, `zig`, `ndk`, ...)
    --toolchain_host: xmake-toolchain-val                 # Host compiler toolchain used when building build-time dependencies
    --runtimes: list<string@$XMAKE_RUNTIMES>              # C/C++ runtime library selection
    --ndk: directory                                      # Android NDK root directory
    --ndk_sdkver: string                                  # Android NDK API level (e.g. `26`, `auto`)
    --android_sdk: directory                              # Android SDK root directory
    --build_toolver: string                               # Android SDK build-tools version
    --ndk_stdcxx: bool                                    # Enable standard C++ library under Android NDK
    --ndk_cxxstl: string                                  # Android NDK C++ STL variant (`c++_static`, `c++_shared`, ...)
    --mingw: directory                                    # MinGW SDK root directory
    --xcode: directory                                    # Apple Xcode `.app` bundle directory
    --xcode_sdkver: string                                # Apple Xcode SDK version
    --target_minver: string                               # Minimum deployment OS version on Apple platforms
    --appledev: string@$XMAKE_APPLEDEVS                   # Apple target device class
    --vs: string                                          # Microsoft Visual Studio year version (e.g. `2022`)
    --vs_toolset: string                                  # MSVC toolset version (e.g. `14.40`)
    --vs_sdkver: string                                   # Windows 10/11 SDK version
    --cuda: directory                                     # NVIDIA CUDA Toolkit SDK directory
    --qt: directory                                       # Qt SDK root directory
    --vcpkg: directory                                    # Microsoft vcpkg installation directory
    --emsdk: directory                                    # Emscripten `emsdk` root directory
    --debugger: string                                    # Debugger executable (`gdb`, `lldb`, `auto`)
    --ccache: bool                                        # Enable or disable C/C++ compilation caching
    --ccachedir: directory                                # Directory for compiler cache storage
    --trybuild: string@$XMAKE_TRYBUILDS                   # Build using an external third-party build system
    --tryconfigs: string                                  # Extra flags passed to the `--trybuild` backend
    --builddir(-o): directory                             # Output build directory (default: `build`)
    "--<opt: string@xmake-workspace.name(kind: option)>="*: xmake-opt-val  # Workspace `option("...")` (`--opt=value`)
    "--<opt: string@xmake-workspace.name(kind: option)>*": xmake-opt-val  # Workspace `option("...")` (`--opt value`)
    "--<sw: string@xmake-workspace.name(kind: bool_option)>[=]*": string  # Workspace boolean `option("...")` switch
]

# Build project targets (`xmake build|b`).
export extern "xmake build(b)" [
    --build(-b)                                           # Build target (default)
    --rebuild(-r)                                         # Force full rebuild of targets
    --all(-a)                                             # Build all project targets
    --shallow                                             # Rebuild named targets without rebuilding dependencies
    --group(-g): string                                   # Build targets matching group pattern
    --dry-run                                             # Show compilation commands without running them
    --jobs(-j): int                                       # Parallel compilation job count
    --linkjobs: int                                       # Parallel linker job count
    --warning(-w)                                         # Enable compiler warning output
    --linkonly                                            # Link targets using already compiled object files
    --files: string                                       # Build only matching source files
    ...targets: xmake-target-val                          # Target names from `xmake.lua`
]

# Run or debug a compiled project target (`xmake run|r`, forwarding trailing flags to target).
@options-first
@example "Run a compiled Xmake target directly" "xmake r <target_name>"
export extern "xmake run(r)" [
    --debug(-d)                                           # Launch target under configured debugger (`gdb`/`lldb`/`vsjitdebugger`)
    --all(-a)                                             # Run all runnable project targets
    --group(-g): string                                   # Run all targets matching group pattern
    --workdir(-w): directory                              # Working directory when launching target binary
    --jobs(-j): int                                       # Parallel execution count when running multiple targets
    --detach                                              # Launch target in a detached background process
    target?: xmake-target-val                             # Executable target name from `xmake.lua`
    ...arguments: string                                  # Command-line arguments forwarded to the target binary
]

# Package compiled targets into distributable archives (`xmake package|p`).
export extern "xmake package(p)" [
    --outputdir(-o): directory                            # Output directory for generated packages
    --all(-a)                                             # Package all project targets
    --format(-f): string@$XMAKE_PKG_FORMATS               # Package format (`local`, `remote`, `oldpkg`)
    --homepage: string                                    # Package homepage URL metadata
    --description: string                                 # Package summary description metadata
    --url: string                                         # Download URL template for remote package definition
    --version: string                                     # Version tag for remote package definition
    --shasum: string                                      # SHA-256 checksum or git commit for remote package
    ...targets: xmake-target-val                          # Target names to package
]

# Install compiled binaries, libraries, and headers (`xmake install|i`).
@example "Install the compiled target to a directory" "xmake i -o<path_to_directory>"
export extern "xmake install(i)" [
    --installdir(-o): directory                           # Destination installation prefix directory
    --bindir: directory                                   # Executable subdirectory relative to installdir (`bin`)
    --libdir: directory                                   # Library subdirectory relative to installdir (`lib`)
    --includedir: directory                               # Header subdirectory relative to installdir (`include`)
    --group(-g): string                                   # Install targets matching group pattern
    --all(-a)                                             # Install all project targets
    --binaries: bool                                      # Enable or disable installing binary files
    --headers: bool                                       # Enable or disable installing header files
    --libraries: bool                                     # Enable or disable installing library files
    --packages: bool                                      # Enable or disable installing dependent package files
    --admin                                               # Request administrator/sudo privileges for installation
    ...targets: xmake-target-val                          # Target names to install
]

# Uninstall previously installed target files (`xmake uninstall|u`).
export extern "xmake uninstall(u)" [
    --installdir: directory                               # Installation prefix directory to remove files from
    --bindir: directory                                   # Executable subdirectory relative to installdir
    --libdir: directory                                   # Library subdirectory relative to installdir
    --includedir: directory                               # Header subdirectory relative to installdir
    --group(-g): string                                   # Uninstall targets matching group pattern
    --admin                                               # Request administrator/sudo privileges for uninstallation
    ...targets: xmake-target-val                          # Target names to uninstall
]

# Remove compiled binaries, objects, and temporary build artifacts (`xmake clean|c`).
export extern "xmake clean(c)" [
    --all(-a)                                             # Remove all Xmake caches and auto-generated config files too
    --group(-g): string                                   # Clean targets matching group pattern
    ...targets: xmake-target-val                          # Target names to clean
]

# Create a new project from a language and template (`xmake create`).
@example "Create an Xmake C project, consisting of a hello world and `xmake.lua`" "xmake create -lc <project_name>"
export extern "xmake create" [
    --force(-f)                                           # Create project even if target directory is non-empty
    --list                                                # List all available project templates by language
    --language(-l): string@$XMAKE_CREATE_LANGS | string   # Programming language
    --template(-t): string@$XMAKE_CREATE_TEMPLATES | string # Project template
    target?: path                                         # Destination project directory or target name
]

# Run project configuration and static source checkers (`xmake check`).
export extern "xmake check" [
    --list(-l)                                            # List all available project and code checkers
    --info: string@$XMAKE_CHECKERS | string               # Show documentation for a specific checker
    checker?: string@$XMAKE_CHECKERS | string             # Checker name
    ...arguments: string                                  # Extra arguments passed to the selected checker
]

# Configure global user-level Xmake settings (`xmake global|g`).
export extern "xmake global(g)" [
    --clean(-c)                                           # Clear global config and toolchain detection caches
    --check                                               # Re-probe global toolchains without clearing user settings
    --menu                                                # Configure global settings via interactive TUI menu
    --theme: string@[default dark light plain ninja emoji powershell] | string  # Console color theme
    --debugger: string                                    # Default debugger executable (`auto`, `gdb`, `lldb`)
    --ccache: bool                                        # Enable or disable compiler caching globally
    --cachedir: directory                                 # Global build and detection cache directory
    --policies: list<string>                              # Global default Xmake policies
    --network: string@[public private]                    # Network mode (`public` or offline `private`)
    --downloader: string@[aria2 curl wget powershell pwsh] # Preferred HTTP download tool
    --insecure-ssl: bool                                  # Skip SSL certificate validation when downloading packages
    --proxy(-x): string                                   # HTTP/SOCKS proxy (`[protocol://]host[:port]`)
    --proxy_hosts: string                                 # Comma-separated host patterns routed through `--proxy`
    --proxy_pac: path                                     # Proxy auto-config (`pac.lua`) file path or URL
    --ndk: directory                                      # Default Android NDK directory
    --mingw: directory                                    # Default MinGW SDK directory
    --xcode: directory                                    # Default Apple Xcode bundle directory
    --cuda: directory                                     # Default NVIDIA CUDA SDK directory
    --qt: directory                                       # Default Qt SDK directory
    --vcpkg: directory                                    # Default vcpkg directory
    --emsdk: directory                                    # Default Emscripten SDK directory
]

# Execute a Lua script, module, or interactive REPL inside Xmake (`xmake lua|l`).
export extern "xmake lua(l)" [
    --list(-l)                                            # List all built-in Lua helper scripts
    --command(-c)                                         # Evaluate the `script` argument as inline Lua code
    --deserialize(-d): string                             # Deserialize arguments starting with given prefix
    --stdin                                               # Read and execute Lua script from standard input
    script?: path                                         # Lua file, built-in module name, or inline code (REPL if omitted)
    ...arguments: string                                  # Arguments passed to the Lua script
]

# Record, replay, import, or export Xmake command macros (`xmake macro|m`).
export extern "xmake macro(m)" [
    (
        --begin(-b)                                       # Start recording a command macro
        | --end(-e)                                       # Stop recording and save the macro
    )?
    --show                                                # Print the recorded commands of a macro
    --list(-l)                                            # List all saved macros
    --delete(-d)                                          # Delete the named macro
    --clear(-c)                                           # Delete all saved macros
    --import: path                                        # Import macro script or macro directory
    --export: path                                        # Export macro(s) to file or directory
    name?: string                                         # Macro name (`.` for anonymous macro, `..` for last command)
    ...arguments: string                                  # Arguments forwarded when replaying a parameterized macro
]

# Manage Xmake plugins (`xmake plugin`).
export extern "xmake plugin" [
    (
        --install(-i)                                     # Install one or more Xmake plugins
        | --remove(-r)                                    # Remove an installed plugin
        | --list(-l)                                      # List installed plugins
        | --clear(-c)                                     # Clear all installed plugins
    )?
    ...plugins: string                                    # Plugin names, git URLs, or local paths
]

# Generate IDE projects, Makefiles, CMakeLists, Ninja files, or `compile_commands.json` (`xmake project`).
export extern "xmake project" [
    --kind(-k): string@$XMAKE_PROJECT_KINDS | string      # Generated project format
    --modes(-m): list<xmake-mode-val>                     # Comma-separated build modes to include in generated IDE project
    --archs(-a): list<xmake-arch-val>                     # Comma-separated architectures to include in generated IDE project
    --target(-t): xmake-target-val                        # Restrict generation to a specific target and its dependencies
    --lsp: string@[clangd ccls]                           # Preferred C/C++ LSP server flavor for `compile_commands`
    outputdir?: directory                                 # Output directory for generated project files
]

# Install, inspect, export, or clean `add_requires(...)` packages (`xmake require|q`).
export extern "xmake require(q)" [
    --clean(-c)                                           # Clear package caches and remove unreferenced packages
    --clean_modes: string                                 # Comma-separated clean modes (`cache,package`)
    --force(-f)                                           # Force reinstallation of required packages
    --jobs(-j): int                                       # Parallel package build job count
    --linkjobs: int                                       # Parallel package link job count
    --shallow                                             # Do not reinstall transitive dependencies
    --build                                               # Force building packages from source instead of precompiled binaries
    --addon                                               # Install addon packages from `<repo>/addons/`
    --plugin                                              # Install plugin packages (legacy alias for `--addon`)
    --list(-l)                                            # List all required packages declared in `xmake.lua`
    --scan                                                # Scan installed packages in local repository cache
    --info                                                # Display resolved package configuration details
    --fetch                                               # Print compiler/linker flags (`cflags`/`ldflags`) of required packages
    --fetch_modes: string                                 # Comma-separated fetch modes (`cflags,ldflags,external`)
    --export                                              # Export installed binary packages into `--packagedir`
    --import                                              # Import prebuilt packages from `--packagedir`
    --packagedir: directory                               # Directory used by `--export` and `--import`
    --extra: string                                       # Extra package configuration table string
    ...packages: string                                   # Specific package names or patterns
]

# Manage local and global Xmake package repositories (`xmake repo`).
export extern "xmake repo" [
    (
        --add(-a)                                         # Register a new package repository URL
        | --remove(-r)                                    # Remove a registered package repository
        | --update(-u)                                    # Pull updates for all registered git repositories
        | --clear(-c)                                     # Remove all custom repositories
        | --list(-l)                                      # List all registered package repositories
    )?
    --global(-g)                                          # Apply repository change globally rather than to current project
    name?: string                                         # Repository identifier
    url?: string                                          # Repository git URL or local directory path
    branch?: string                                       # Git branch or tag to track
]

# Manage Xmake remote build, distributed compilation (`distcc`), and remote `ccache` daemons (`xmake service`).
export extern "xmake service" [
    (
        --start                                           # Start background build/cache service daemon
        | --restart                                       # Restart background service daemon
        | --stop                                          # Stop background service daemon
        | --connect                                       # Connect current workspace to remote service daemon
        | --reconnect                                     # Re-establish connection to remote service daemon
        | --disconnect                                    # Disconnect current workspace from remote service
        | --status                                        # Show connection and daemon status
        | --clean                                         # Clean remote workspace files and caches on server
        | --sync                                          # Sync local project files to connected remote server
        | --pull                                          # Pull remote build artifacts back to local directory
        | --logs                                          # Show remote daemon log output
    )?
    --session: string                                     # Named remote session identifier
    --remote                                              # Select remote compilation service
    --distcc                                              # Select distributed C/C++ compilation service
    --ccache                                              # Select remote compilation cache service
    --hosts: list<string>                                 # Remote host `ip:port` addresses to connect to
    --add-user: string                                    # Add authorized user to service configuration
    --rm-user: string                                     # Remove authorized user from service configuration
    --gen-token                                           # Generate a new authentication token
]

# Show project metadata, target info, dependency graphs, or built-in lists (`xmake show`).
export extern "xmake show" [
    --list(-l): string@$XMAKE_SHOW_LISTS                  # List registered items
    --info(-i): string@$XMAKE_SHOW_INFOS                  # Show detailed section
    --target(-t): xmake-target-val                        # Target name from `xmake.lua` to inspect
    --group(-g): string                                   # Filter shown targets by group name
    --json                                                # Format output as JSON (shorthand for `--format=json`)
    --pretty                                              # Pretty-print structured output
    --format: string@$XMAKE_FORMATS                       # Output format (`plain`, `json`, `dot`)
]

# Build and run project unit tests declared via `add_tests(...)` (`xmake test`).
export extern "xmake test" [
    --all(-a)                                             # Run all tests
    --group(-g): string                                   # Run tests matching target group pattern
    --workdir(-w): directory                              # Working directory for test execution
    --jobs(-j): int                                       # Parallel test execution job count
    --rebuild(-r)                                         # Rebuild test targets before running
    --output-on-failure                                   # Print stdout/stderr of failing tests
    ...tests: string                                      # Test target/case patterns (`target/*`, `foo`)
]

# Self-update or uninstall the Xmake installation (`xmake update`).
export extern "xmake update" [
    --uninstall                                           # Uninstall Xmake from the host machine
    --scriptonly(-s)                                      # Update Lua scripts only without recompiling core binary
    --integrate                                           # Install shell integration scripts
    --force(-f)                                           # Force reinstall even if already at target version
    xmakever?: string                                     # Version (`latest`, `dev`, `master`, `~2.9.8`) or git URL
]

# Watch project directories and re-run builds or commands on file changes (`xmake watch`).
export extern "xmake watch" [
    --commands(-c): string                                # Shell/Xmake commands to run on file modification
    --script(-s): path                                    # Lua script executed on file modification events
    --watchdirs(-d): directory                            # Directories to watch recursively
    --plaindirs(-p): directory                            # Directories to watch non-recursively
    --run(-r)                                             # Build and immediately run target on every change
    --target(-t): xmake-target-val                        # Specific target to rebuild/run on change
    --
    ...command: string@command                            # Arbitrary command line executed on file changes
]

# Format project C/C++ sources with `clang-format` (`xmake format`).
export extern "xmake format" [
    --style(-s): string@$XMAKE_CLANG_STYLES | path        # Preset coding style or `.clang-format` path
    --create                                              # Write `.clang-format` config file into project root and exit
    --dry-run(-n)                                         # Preview files requiring formatting without modifying them
    --error(-e)                                           # Exit non-zero on formatting diffs or warnings
    --jobs(-j): int                                       # Parallel formatting job count
    --all(-a)                                             # Format sources across all targets
    --group(-g): string                                   # Format targets matching group pattern
    --files(-f): string                                   # File glob pattern(s) to format
    ...targets: xmake-target-val                          # Specific target names whose sources to format
]

# Generate Doxygen API documentation for the project (`xmake doxygen`).
export extern "xmake doxygen" [
    --outputdir(-o): directory                            # Output directory for generated HTML/LaTeX docs
    srcdir?: directory                                    # Input source directory (default: `src`)
]

# Cross-platform C/C++ package manager powered by Xmake (`xrepo`).
@global [--quiet --yes --confirm --verbose --root --diagnosis --help]
export extern xrepo [
    ...xrepo-common-flags
    --version                                             # Print Xrepo version and exit
]

# Install C/C++ packages from `xmake-repo`, Conan, vcpkg, Homebrew, or pkg-config (`xrepo install`).
export extern "xrepo install" [
    ...xrepo-matrix-flags
    --jobs(-j): int                                       # Parallel package compilation jobs
    --linkjobs: int                                       # Parallel package link jobs
    --includes: path                                      # Extra Lua toolchain/config files to load
    --policies: list<string>                              # Package build/fetch policies
    --addon                                               # Install Xmake addon package
    --plugin                                              # Install Xmake plugin package (deprecated alias for `--addon`)
    --vs: string                                          # Visual Studio version (e.g. `2022`)
    --vs_toolset: string                                  # MSVC toolset version
    --vs_sdkver: string                                   # Windows SDK version
    --ndk: directory                                      # Android NDK directory
    --ndk_sdkver: string                                  # Android NDK API version
    --android_sdk: directory                              # Android SDK directory
    --build_toolver: string                               # Android SDK build-tools version
    --ndk_stdcxx: bool                                    # Enable Android NDK stdc++
    --ndk_cxxstl: string                                  # Android NDK C++ STL (`c++_static`, `c++_shared`, ...)
    --sdk: directory                                      # Cross-toolchain SDK directory
    --toolchain: xmake-toolchain-val                      # Compiler toolchain name
    --toolchain_host: xmake-toolchain-val                 # Host compiler toolchain name
    --mingw: directory                                    # MinGW SDK directory
    --xcode: directory                                    # Apple Xcode bundle directory
    --xcode_sdkver: string                                # Apple Xcode SDK version
    --target_minver: string                               # Minimum Apple target OS version
    --appledev: string@$XMAKE_APPLEDEVS                   # Apple target device
    --debugdir(-d): directory                             # Local package source directory for live debugging
    --force                                               # Force reinstallation of packages and dependencies
    --shallow                                             # Do not reinstall transitive dependencies
    --build                                               # Always build package from source instead of precompiled artifacts
    ...packages: string                                   # Package specs (e.g. `zlib`, `"fmt >=10.0"`, `vcpkg::zlib`, `conan::openssl/3.2.0`)
]

# Remove installed packages from the local `xrepo` cache (`xrepo remove`).
export extern "xrepo remove" [
    ...xrepo-matrix-flags
    --toolchain: xmake-toolchain-val                      # Match packages built with given toolchain
    --toolchain_host: xmake-toolchain-val                 # Match packages built with given host toolchain
    --addon                                               # Remove installed addon packages
    --force                                               # Force removal even when depended on by other addons
    --all                                                 # Remove all matching package configurations/versions
    ...packages: string                                   # Package names or Lua patterns (with `--all`)
]

# Pull latest package definitions from remote repositories (`xrepo update-repo`).
export extern "xrepo update-repo" [
    name?: string                                         # Specific repository name to update (all if omitted)
]

# Register a custom git or local package repository (`xrepo add-repo`).
export extern "xrepo add-repo" [
    name: string                                          # Repository identifier
    url: string                                           # Git URL or directory path of the repository
    branch?: string                                       # Optional git branch or tag name
]

# Unregister one or all added package repositories (`xrepo rm-repo`).
export extern "xrepo rm-repo" [
    --all                                                 # Remove all user-added repositories
    name?: string                                         # Repository name to remove
]

# List all configured `xrepo` package repositories (`xrepo list-repo`).
export extern "xrepo list-repo" []

# Search available packages across registered repositories (`xrepo search`).
export extern "xrepo search" [
    --addon                                               # Search `<repository>/addons/` packages
    ...packages: string                                   # Package names or Lua patterns (e.g. `"pcre*"`, `zlib`)
]

# Display metadata, configs, and dependency graphs of packages (`xrepo info`).
export extern "xrepo info" [
    ...xrepo-matrix-flags
    --depgraph                                            # Print full transitive package dependency graph
    --format: string@$XMAKE_FORMATS                       # Output format (`plain`, `json`, `dot`)
    ...packages: string                                   # Package specs to inspect
]

# Scan installed packages currently stored in the local cache (`xrepo scan`).
export extern "xrepo scan" [
    ...packages: string                                   # Optional package names or Lua patterns to filter scan
]

# Clean downloaded package archives and unreferenced package builds (`xrepo clean`).
export extern "xrepo clean" [
    --cache                                               # Clean only downloaded source/archive caches
    ...packages: string                                   # Optional package names or patterns to clean
]

# Enter or run a command inside an isolated package environment (`xrepo env -- <cmd>`).
export extern "xrepo env" [
    --show                                                # Print resolved environment variables and exit
    --add                                                 # Register a global environment `.lua` profile
    --remove                                              # Remove a registered global environment profile
    --list(-l)                                            # List all registered global environment profiles
    --bind(-b): string                                    # Comma-separated packages or named environment to bind (e.g. `"cmake,ninja,python 3.x"`)
    --
    ...command: string@command                            # Command and arguments to run inside the bound package environment
]

# Run a program or shell inside a bound `xrepo` package environment (`xrepo env [options] [program ...]`).
export extern "xrepo env" [
    --show                                                # Print resolved environment variables and exit
    --add                                                 # Register a global environment `.lua` profile
    --remove                                              # Remove a registered global environment profile
    --list(-l)                                            # List all registered global environment profiles
    --bind(-b): string                                    # Comma-separated packages or named environment to bind
    ...command: string@command                            # Program and arguments to execute
]

# Export installed binary packages to a directory for offline transfer (`xrepo export`).
export extern "xrepo export" [
    ...xrepo-matrix-flags
    --includes: path                                      # Extra Lua configuration files
    --toolchain: xmake-toolchain-val                      # Toolchain used to build exported packages
    --toolchain_host: xmake-toolchain-val                 # Host toolchain name
    --shallow                                             # Export only named packages without dependencies
    --packagedir(-o): directory                           # Destination directory for exported packages (default: `packages`)
    ...packages: string                                   # Package specs to export
]

# Import previously exported binary packages into the local cache (`xrepo import`).
export extern "xrepo import" [
    ...xrepo-matrix-flags
    --packagedir(-i): directory                           # Source directory containing exported packages (default: `packages`)
    ...packages: string                                   # Package specs to import
]

# Query compiler and linker flags (`cflags`/`ldflags`/JSON) for installed packages (`xrepo fetch`).
export extern "xrepo fetch" [
    ...xrepo-matrix-flags
    --system                                              # Query only host system packages (pkg-config, Homebrew, `/usr/lib`)
    --ndk: directory                                      # Android NDK directory
    --sdk: directory                                      # Cross-toolchain SDK directory
    --toolchain: xmake-toolchain-val                      # Compiler toolchain name
    --toolchain_host: xmake-toolchain-val                 # Host compiler toolchain name
    --includes: path                                      # Extra Lua configuration files
    --deps                                                # Include flags of transitive dependencies
    --cflags                                              # Print compiler include and define flags
    --ldflags                                             # Print linker search path and library flags
    --external(-e)                                        # Emit `-isystem` instead of `-I` for include paths
    --json                                                # Emit resolved package library/header metadata as JSON
    ...packages: string                                   # Package specs (e.g. `zlib`, `pkgconfig::glib-2.0`, `brew::openssl`)
]

# Download package source archives without building (`xrepo download`).
export extern "xrepo download" [
    ...xrepo-matrix-flags
    --jobs(-j): int                                       # Parallel download jobs
    --toolchain: xmake-toolchain-val                      # Toolchain context for resolving platform URLs
    --toolchain_host: xmake-toolchain-val                 # Host compiler toolchain name
    --includes: path                                      # Extra Lua configuration files
    --force                                               # Re-download archives even if already cached
    --shallow                                             # Do not download transitive dependency archives
    --outputdir(-o): directory                            # Destination directory for downloaded archives (default: `packages`)
    ...packages: string                                   # Package specs to download
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
