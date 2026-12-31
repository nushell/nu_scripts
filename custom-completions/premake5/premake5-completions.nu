# Completions for Premake 5, in the completion language.

const PREMAKE5_ACTIONS = {
    clean: "Remove all binaries and generated project files"
    codelite: "Generate CodeLite workspace and project files"
    compilecommands: "Generate Clang `compile_commands.json` database"
    gmake: "Generate GNU Makefiles for POSIX, MinGW, and Cygwin"
    gmake2: "Generate modern GNU Make project files"
    gmakelegacy: "Generate legacy GNU Make project files"
    vs2005: "Generate Visual Studio 2005 project files"
    vs2008: "Generate Visual Studio 2008 project files"
    vs2010: "Generate Visual Studio 2010 project files"
    vs2012: "Generate Visual Studio 2012 project files"
    vs2013: "Generate Visual Studio 2013 project files"
    vs2015: "Generate Visual Studio 2015 project files"
    vs2017: "Generate Visual Studio 2017 project files"
    vs2019: "Generate Visual Studio 2019 project files"
    vs2022: "Generate Visual Studio 2022 project files"
    vs2026: "Generate Visual Studio 2026 project files"
    xcode4: "Generate Apple Xcode 4 workspace and project files"
    ninja: "Generate Ninja `build.ninja` build files"
    cmake: "Generate `CMakeLists.txt` build files"
    android-studio: "Generate Android Studio / Gradle project files"
}

const PREMAKE5_OS = {
    aix: "IBM AIX"
    bsd: "OpenBSD, NetBSD, or FreeBSD"
    emscripten: "Emscripten WebAssembly platform"
    haiku: "Haiku OS"
    hurd: "GNU/Hurd"
    ios: "Apple iOS"
    linux: "Linux"
    macosx: "Apple macOS"
    solaris: "Oracle Solaris / illumos"
    tvos: "Apple tvOS"
    uwp: "Microsoft Universal Windows Platform"
    windows: "Microsoft Windows"
}

const PREMAKE5_CC = {
    clang: "LLVM Clang (clang/clang++)"
    gcc: "GNU Compiler Collection (gcc/g++)"
    msc: "Microsoft Visual C++ (cl)"
    mingw: "MinGW GCC toolchain"
    msc-v80: "MSVC v8.0 (Visual Studio 2005)"
    msc-v90: "MSVC v9.0 (Visual Studio 2008)"
    msc-v100: "MSVC v10.0 (Visual Studio 2010)"
    msc-v110: "MSVC v11.0 (Visual Studio 2012)"
    msc-v120: "MSVC v12.0 (Visual Studio 2013)"
    msc-v140: "MSVC v14.0 (Visual Studio 2015)"
    msc-v141: "MSVC v14.1 (Visual Studio 2017)"
    msc-v142: "MSVC v14.2 (Visual Studio 2019)"
    msc-v143: "MSVC v14.3 (Visual Studio 2022)"
    msc-v145: "MSVC v14.5 (Visual Studio 2026)"
    emcc: "Emscripten C/C++ compiler"
    cosmocc: "Cosmopolitan Libc portable compiler"
}

const PREMAKE5_DC = {
    dmd: "Digital Mars D reference compiler"
    gdc: "GNU D compiler"
    ldc: "LLVM D compiler (ldc2)"
}

const PREMAKE5_DOTNET = {
    msnet: "Microsoft .NET compiler (csc)"
    mono: "Mono C# compiler (mcs)"
    pnet: "Portable.NET C# compiler (cscc)"
}

const PREMAKE5_ARCH = {
    universal: "Universal multi-architecture binary"
    x86: "32-bit x86"
    x86_64: "64-bit x86_64 / AMD64"
    ARM: "32-bit ARM"
    ARM64: "64-bit ARM64 / AArch64"
    AARCH64: "64-bit AArch64"
    RISCV64: "64-bit RISC-V"
    loongarch64: "64-bit LoongArch"
    wasm32: "32-bit WebAssembly"
    wasm64: "64-bit WebAssembly"
    ppc: "32-bit PowerPC"
    ppc64: "64-bit PowerPC"
}

const PREMAKE5_SHELLS = {
    posix: "POSIX Bourne-compatible shell (`sh`)"
    cmd: "Windows Command Prompt (`cmd.exe`)"
}

const PREMAKE5_IMPLICIT_INCLUDES = {
    On: "Include compiler implicit include directories (default)"
    Off: "Omit compiler implicit include directories"
}

def premake5-read-script []: nothing -> string {
    if ("premake5.lua" | path exists) {
        try { open --raw premake5.lua } catch { "" }
    } else if ("premake4.lua" | path exists) {
        try { open --raw premake4.lua } catch { "" }
    } else {
        ""
    }
}

# Extract balanced `{ ... }` blocks following `newaction` or `newoption` in `premake5.lua`.
def premake5-extract-blocks [raw: string, keyword: string]: nothing -> list<string> {
    let cleaned = (
        $raw
        | lines
        | each {|l| $l | str replace --regex '--.*$' '' }
        | str join ' '
    )
    let parts = ($cleaned | split row $keyword)
    if (($parts | length) <= 1) {
        return []
    }
    mut blocks = []
    for seg in ($parts | skip 1) {
        let chars = ($seg | split chars)
        mut depth = 0
        mut started = false
        mut acc = []
        for ch in $chars {
            if $ch == "{" {
                $depth = ($depth + 1)
                $started = true
                $acc = ($acc | append $ch)
            } else if $ch == "}" {
                if $started {
                    $depth = ($depth - 1)
                    $acc = ($acc | append $ch)
                    if $depth == 0 {
                        break
                    }
                }
            } else if $started {
                $acc = ($acc | append $ch)
            }
        }
        if $started {
            $blocks = ($blocks | append ($acc | str join ""))
        }
    }
    $blocks
}

# Parse custom `newaction { trigger = "...", description = "..." }` entries from `premake5.lua`.
@refresh --watch [premake5.lua premake4.lua]
export def premake5-custom-actions []: nothing -> table<name: string, description: string> {
    let raw = (premake5-read-script)
    if ($raw | is-empty) {
        return []
    }
    mut rows = []
    for blk in (premake5-extract-blocks $raw "newaction") {
        let trig = ($blk | parse --regex 'trigger\s*=\s*["\x27](?<v>[^"\x27]+)["\x27]' | get -o 0.v | default "")
        if ($trig | is-not-empty) {
            let desc = ($blk | parse --regex 'description\s*=\s*["\x27](?<v>[^"\x27]+)["\x27]' | get -o 0.v | default "Custom action in premake5.lua")
            $rows = ($rows | append {name: $trig, description: $desc})
        }
    }
    $rows | uniq-by name
}

# Parse custom `newoption { trigger = "...", value = "...", allowed = { ... } }` declarations from `premake5.lua`.
@refresh --watch [premake5.lua premake4.lua]
export def premake5-custom-options []: nothing -> table<name: string, kind: string, description: string> {
    let raw = (premake5-read-script)
    if ($raw | is-empty) {
        return []
    }
    mut rows = []
    for blk in (premake5-extract-blocks $raw "newoption") {
        let trig = ($blk | parse --regex 'trigger\s*=\s*["\x27](?<v>[^"\x27]+)["\x27]' | get -o 0.v | default "")
        if ($trig | is-not-empty) {
            let desc = ($blk | parse --regex 'description\s*=\s*["\x27](?<v>[^"\x27]+)["\x27]' | get -o 0.v | default "Custom option in premake5.lua")
            let has_val = (($blk =~ '\bvalue\s*=') or ($blk =~ '\ballowed\s*='))
            let kind = if $has_val { "value" } else { "switch" }
            $rows = ($rows | append {name: $trig, kind: $kind, description: $desc})
        }
    }
    $rows | uniq-by name
}

# Parse `allowed = { { "val", "desc" }, ... }` candidate values from `newoption` blocks in `premake5.lua`.
@refresh --watch [premake5.lua premake4.lua]
export def premake5-allowed-values []: nothing -> table<opt: string, val: string, description: string> {
    let raw = (premake5-read-script)
    if ($raw | is-empty) {
        return []
    }
    mut rows = []
    for blk in (premake5-extract-blocks $raw "newoption") {
        let trig = ($blk | parse --regex 'trigger\s*=\s*["\x27](?<v>[^"\x27]+)["\x27]' | get -o 0.v | default "")
        if ($trig | is-empty) or not ($blk =~ '\ballowed\s*=') {
            continue
        }
        let allowed_sub = ($blk | parse --regex 'allowed\s*=\s*(?<rest>\{.*\})' | get -o 0.rest | default "")
        let pairs = ($allowed_sub | parse --regex '\{\s*["\x27](?<val>[^"\x27]+)["\x27]\s*(?:,\s*["\x27](?<desc>[^"\x27]*)["\x27])?\s*\}')
        for p in $pairs {
            $rows = ($rows | append {
                opt: $trig
                val: $p.val
                description: ($p.desc? | default $"Allowed value for --($trig)")
            })
        }
    }
    $rows | uniq-by opt val
}

type premake5-opt-val = string@premake5-allowed-values.val | [custom: string]

# Generate project build scripts using Premake 5 (`premake5 [--option=value ...] [action]`).
export extern premake5 [
    --file: path                                          # Read FILE as Premake project script (default: `premake5.lua`)
    --scripts: directory                                  # Search directory for additional Premake modules and scripts
    --systemscript: path                                  # Override default system script (`premake5-system.lua`)
    --systemscripts: path                                 # Alias overriding default system script path
    --os: string@$PREMAKE5_OS | string                    # Generate build files targeting a specific operating system
    --cc: string@$PREMAKE5_CC | string                    # Choose a C/C++ compiler toolset
    --dc: string@$PREMAKE5_DC | string                    # Choose a D compiler toolset
    --dotnet: string@$PREMAKE5_DOTNET | string            # Choose a .NET compiler toolset
    --arch: string@$PREMAKE5_ARCH | string                # Generate build files targeting a specific CPU architecture
    --shell: string@$PREMAKE5_SHELLS                      # Select shell convention for command token substitution
    --cc-config: string                                   # Configuration to emit `compile_commands.json` for
    --cc-platform: string                                 # Platform to emit `compile_commands.json` for
    --cc-output: path                                     # Output path for generated `compile_commands.json`
    --implicit-includes: string@$PREMAKE5_IMPLICIT_INCLUDES # Control implicit include paths in `compile_commands.json`
    --verbose                                             # Emit extra diagnostic output while generating projects
    --debugger                                            # Connect to MobDebug remote Lua debugger (ZeroBrane Studio)
    --fatal                                               # Treat warnings from project scripts as fatal errors
    --insecure                                            # Skip SSL/TLS certificate verification on HTTP downloads
    --interactive                                         # Start interactive Lua REPL inside the Premake runtime
    --help(-h)                                            # Display Premake options and registered actions
    --version                                             # Display Premake version and exit
    "--<opt: string@premake5-custom-options.name(kind: value)>="*: premake5-opt-val  # An option of premake5.lua (`--opt=value`)
    "--<sw: string@premake5-custom-options.name(kind: switch)>[=]*": string  # A switch of premake5.lua (`--flag`)
    action?: string@$PREMAKE5_ACTIONS | string@premake5-custom-actions.name | string  # Built-in or `premake5.lua` `newaction` trigger
]
