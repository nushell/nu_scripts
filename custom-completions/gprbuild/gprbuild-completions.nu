# Completions for AdaCore GPRbuild (`gprbuild`), `gprclean`, and `gprinstall`, modeled from
# `AdaCore/gprbuild` (`src/gprbuild-main.adb`, `src/gprclean-main.adb`, `src/gprinstall-main.adb`).

const GPR_LANGS = {
    Ada: "Ada source units"
    C: "C source units"
    "C++": "C++ source units"
    Fortran: "Fortran source units"
    Asm: "Assembly source units"
    Asm2: "Preprocessor assembly units"
    Asm_Cpp: "C-preprocessed assembly units"
}

const GPR_TARGETS = {
    x86_64-linux-gnu: "64-bit x86 Linux GNU toolchain"
    aarch64-linux-gnu: "64-bit ARM Linux GNU toolchain"
    arm-eabi: "Bare-metal 32-bit ARM EABI toolchain"
    aarch64-elf: "Bare-metal 64-bit ARM ELF toolchain"
    riscv64-elf: "Bare-metal 64-bit RISC-V ELF toolchain"
    riscv32-elf: "Bare-metal 32-bit RISC-V ELF toolchain"
    avr: "Bare-metal 8-bit AVR toolchain"
    xtensa-esp32-elf: "ESP32 Xtensa bare-metal toolchain"
    x86_64-w64-mingw32: "64-bit Windows MinGW toolchain"
    x86_64-apple-darwin: "macOS x86_64 toolchain"
    aarch64-apple-darwin: "macOS Apple Silicon toolchain"
}

const GPR_RUNTIMES = {
    native: "Full standard native Ada runtime"
    zfp: "Zero Footprint Profile minimal bare-metal runtime"
    light: "Light bare-metal Ada runtime (formerly ZFP)"
    light-tasking: "Light-Tasking Ravenscar subset runtime"
    embedded: "Full Ravenscar embedded bare-metal runtime"
    ravenscar-sfp: "Ravenscar Small Footprint Profile runtime"
    ravenscar-full: "Ravenscar full embedded runtime"
    cert: "Certifiable safety-critical Ada runtime"
}

const GPRINSTALL_MODES = {
    dev: "Install sources, ALI files, libraries, and binaries for development (default)"
    usage: "Install shared libraries and executables for runtime deployment only"
}

const GPR_STDS = {
    c89: "ISO C90 / ANSI C89 standard"
    c99: "ISO C99 standard"
    c11: "ISO C11 standard"
    c17: "ISO C17 standard"
    c23: "ISO C23 standard"
    gnu99: "ISO C99 with GNU extensions"
    gnu11: "ISO C11 with GNU extensions"
    gnu17: "ISO C17 with GNU extensions"
    gnu23: "ISO C23 with GNU extensions"
    "c++11": "ISO C++11 standard"
    "c++14": "ISO C++14 standard"
    "c++17": "ISO C++17 standard"
    "c++20": "ISO C++20 standard"
    "c++23": "ISO C++23 standard"
    "c++26": "ISO C++26 working draft"
    "gnu++17": "ISO C++17 with GNU extensions"
    "gnu++20": "ISO C++20 with GNU extensions"
    "gnu++23": "ISO C++23 with GNU extensions"
    f95: "ISO Fortran 95 standard"
    f2003: "ISO Fortran 2003 standard"
    f2008: "ISO Fortran 2008 standard"
    f2018: "ISO Fortran 2018 standard"
    f2023: "ISO Fortran 2023 standard"
    gnu: "GNU Fortran dialect with extensions"
    legacy: "Legacy Fortran compiler extensions"
}

const GPR_OPT_LEVELS = {
    "0": "Disable optimizations (fastest compilation, full debuggability)"
    "1": "Basic optimizations"
    "2": "Standard release optimizations"
    "3": "Aggressive optimizations including vectorization and inlining"
    s: "Optimize for binary size"
    z: "Aggressively optimize for minimum code size"
    fast: "Aggressive optimizations disregarding strict standards compliance"
    g: "Optimize debugging experience"
}

# Parse `type <T> is ("v1", "v2");` and `<VAR> : <T> := external ("<VAR>", ...);` from `.gpr` files.
export def gpr-scenarios []: nothing -> table<var: string, val: string, description: string> {
    let gpr_files = (
        (["*.gpr" "*/*.gpr"] | each {|pat| try { glob $pat } catch { [] } } | flatten)
    )
    if ($gpr_files | is-empty) {
        return []
    }
    mut rows = []
    for f in $gpr_files {
        let raw = (try { open --raw $f } catch { "" })
        if ($raw | is-empty) {
            continue
        }
        let cleaned = (
            $raw
            | lines
            | each {|l| $l | str replace --regex '--.*$' '' }
            | str join ' '
        )
        let type_defs = (
            $cleaned
            | parse --regex '(?i)\btype\s+(?<tname>[A-Za-z][A-Za-z0-9_]*)\s+is\s*\((?<vals>[^)]+)\)\s*;'
        )
        mut type_map = {}
        for td in $type_defs {
            let key = ($td.tname | str lowercase)
            let vals = (
                $td.vals
                | parse --regex '"(?<v>[^"]+)"'
                | get v
            )
            $type_map = ($type_map | upsert $key $vals)
        }
        let typed_exts = (
            $cleaned
            | parse --regex '(?i)\b(?<decl>[A-Za-z][A-Za-z0-9_]*)\s*:\s*(?<tname>[A-Za-z][A-Za-z0-9_.]*)\s*:=\s*external\s*\(\s*"(?<var>[^"]+)"(?:\s*,\s*"(?<defval>[^"]*)")?\s*\)'
        )
        let fname = ($f | path basename)
        mut seen_vars = []
        for ext in $typed_exts {
            let tkey = ($ext.tname | split row '.' | last | str lowercase)
            let enum_vals = ($type_map | get -o $tkey | default [])
            $seen_vars = ($seen_vars | append $ext.var)
            if ($enum_vals | is-not-empty) {
                for v in $enum_vals {
                    let is_def = if $v == ($ext.defval? | default "") { " [default]" } else { "" }
                    $rows = ($rows | append {
                        var: $ext.var
                        val: $v
                        description: $"Scenario ($ext.var): ($ext.tname)($is_def) in ($fname)"
                    })
                }
            } else if (($ext.defval? | default "") | is-not-empty) {
                $rows = ($rows | append {
                    var: $ext.var
                    val: $ext.defval
                    description: $"Scenario ($ext.var) default in ($fname)"
                })
            }
        }
        let untyped_exts = (
            $cleaned
            | parse --regex '(?i)\bexternal\s*\(\s*"(?<var>[^"]+)"(?:\s*,\s*"(?<defval>[^"]*)")?\s*\)'
        )
        for uext in $untyped_exts {
            if not ($uext.var in $seen_vars) {
                let dval = ($uext.defval? | default "")
                if ($dval | is-not-empty) {
                    $rows = ($rows | append {
                        var: $uext.var
                        val: $dval
                        description: $"External ($uext.var) default in ($fname)"
                    })
                }
            }
        }
    }
    $rows | uniq-by var val
}

type gpr-scenario = [var: string@gpr-scenarios.var "=" val: string@gpr-scenarios.val] | [var: text "=" val: text]
type gpr-lang-val = string@$GPR_LANGS | [custom: string]
type gpr-target-val = string@$GPR_TARGETS | [custom: string]
type gpr-rts-val = string@$GPR_RUNTIMES | [custom: string]

# Shared GPR project, target, runtime, relocation, and verbosity flags
type gpr-project-flags = (
    -P: path                                              # Use specified `.gpr` project file
    "-P<project>": path                                   # Use glued `.gpr` project file (`-Papp.gpr`)
    -aP*: directory                                       # Add directory to GPR project search path
    "-aP<dir>"*: directory                                # Add glued directory to GPR project search path (`-aPdir`)
    "-X<scenario>"*: gpr-scenario                         # Override GPR external scenario variable (`-XVAR=VALUE`)
    --no-project                                          # Operate without a `.gpr` project file
    --target: gpr-target-val                              # Cross-compilation target triplet or architecture
    --RTS: gpr-rts-val                                    # Select Ada runtime library (`--RTS=zfp`, `--RTS=light`, etc.)
    "--RTS:<lang: string@$GPR_LANGS>": gpr-rts-val        # Select runtime library for a specific language
    --subdirs: directory                                  # Append subdirectory suffix to obj, lib, and exec directories
    --relocate-build-tree[=]: directory                   # Relocate out-of-tree obj/lib/exec root (defaults to CWD)
    --root-dir: directory                                 # Root source directory used with `--relocate-build-tree`
    --src-subdirs: directory                              # Prepend `<obj>/<dir>` to project source directories
    --db*: directory                                      # Parse directory as an additional gprconfig knowledge base
    --db-                                                 # Do not load the standard gprconfig knowledge base
    --config: path                                        # Use existing main configuration project file (`.cgpr`)
    --autoconf: path                                      # Use or auto-generate configuration project file (`.cgpr`)
    -eL                                                   # Follow symbolic links when processing project files
    -F                                                    # Display full project path name in brief error diagnostics
    (-vP0 | -vP1 | -vP2)?                                 # Project parser verbosity level (0=default, 1=medium, 2=high)
    --help(-h)                                            # Display usage summary and exit
    --version                                             # Display GPR tool version and exit
)

# Shared compiler switches used inside `-cargs` and `-cargs:<lang>` sections
type gpr-cargs-common = (
    "-O<level>"*: string@$GPR_OPT_LEVELS                  # Compiler optimization level (`-O0`..`-O3`, `-Os`, `-Oz`, `-Ofast`, `-Og`)
    -g*                                                   # Emit debugging symbols
    "-g<gdb>"*: string                                    # Debug symbol format/level (`-ggdb`, `-gdwarf-4`, `-g3`)
    -Wall                                                 # Enable standard compiler warnings
    -Wextra                                               # Enable extra compiler warnings
    -Werror                                               # Treat all compiler warnings as errors
    -pedantic                                             # Issue strict ISO language conformance warnings
    -pipe                                                 # Use pipes rather than temporary files between compiler stages
    -fPIC                                                 # Generate position-independent code suitable for shared libraries
    -fpie                                                 # Generate position-independent executable code
    -fstack-check                                         # Generate stack overflow checking probes
    -fdata-sections                                       # Place each data item into its own section
    -ffunction-sections                                   # Place each function into its own section
    -I*: directory                                        # Add directory to header/module include search path
    "-I<dir>"*: directory                                 # Add glued directory to include search path
    -D*: string                                           # Define preprocessor macro
    "-D<macro>"*: string                                  # Define glued preprocessor macro
    "-W<warn>"*: string                                   # Specific compiler warning control flag
    "-f<flag>"*: string                                   # Specific compiler codegen or language feature flag
    "-m<mach>"*: string                                   # Target machine/ISA flag (`-march=native`, `-mcpu=...`)
)

# Multi-language GNAT/GPR project builder (`gprbuild`).
@example "Build a specific Project file" "gprbuild -P <project_name>"
export extern gprbuild [
    ...gpr-project-flags
    -b                                                    # Bind only
    -c                                                    # Compile only
    -l                                                    # Link only
    (
        -u                                                # Unique compilation: compile only the specified files
        | -U                                              # Unique compilation across all sources of all projects
    )?
    -f                                                    # Force recompilations of all selected sources
    -d                                                    # Display compilation progress percentages
    --create-missing-dirs(-p)                             # Create missing `obj`, `lib`, and `exec` directories
    (-q | -v | -vl | -vm | -vh)?                          # Quiet (`-q`) or low/medium/high verbose build output
    "-j<jobs>": int                                       # Parallel processes for compile, bind, and link (`-j0` = CPU cores)
    "-jc<jobs>": int                                      # Parallel processes for compilation phase
    "-jb<jobs>": int                                      # Parallel processes for binding phase
    "-jl<jobs>": int                                      # Parallel processes for linking phase
    -k                                                    # Keep going after compilation errors
    (
        -m                                                # Minimal Ada recompilation mode
        | -m2                                             # Checksum-based minimal Ada recompilation mode
    )?
    -s                                                    # Recompile if compiler switches changed since last build
    "-eI<idx>": int                                       # Index of main unit inside a multi-unit source file
    -eS                                                   # Compatibility switch accepted for `gnatmake` scripts
    -o: path                                              # Choose an alternate output executable name
    -r                                                    # Recursive build across imported projects
    -R                                                    # Do not pass runtime library path (`rpath`) option to linker
    (
        -we                                               # Treat all GPRbuild project warnings as errors
        | -wn                                             # Treat GPRbuild project warnings normally
        | -ws                                             # Suppress all GPRbuild-specific project warnings
    )?
    -x                                                    # Always create include path file
    -z                                                    # Build without a main subprogram (zero main)
    --implicit-with*: path                                # Implicitly add given `.gpr` project as dependency of all projects
    --create-map-file[=]: path                            # Generate linker map file (optional custom filename)
    --single-compile-per-obj-dir                          # Disallow simultaneous compilations writing to the same object directory
    --build-script: path                                  # Write reproducible shell build script to file
    (
        --complete-output                                 # Replay saved errors and warnings from skipped up-to-date units
        | --no-complete-output(-n)                        # Do not save compilation stderr/stdout logs in object directories
    )?
    --no-object-check                                     # Skip object file existence/timestamp checks
    --unchecked-shared-lib-imports                        # Allow shared library projects to import static library projects
    (
        --indirect-imports                                # Allow sources to import units from transitive project dependencies
        | --no-indirect-imports                           # Restrict imports strictly to directly `with`ed projects
        | --direct-import-only                            # Alias restricting imports strictly to direct dependencies
    )?
    --no-sal-binding                                      # Reuse existing binder files when linking Stand-Alone Libraries
    --restricted-to-languages: list<gpr-lang-val>         # Comma-separated list of languages to restrict build to
    --source-info: path                                   # Read or write project source location cache file
    --keep-temp-files                                     # Preserve temporary response and configuration files
    --autodetect-jobserver                                # Detect GNU Make jobserver pipe and share parallel job slots
    --distributed: list<string>                           # Enable distributed compilation across specified build hosts
    --hash: string                                        # Environment hash string for distributed compilation verification
    --slave-env[=]: string                                # Remote worker environment identifier for distributed builds
    --getrusage: path                                     # Write `getrusage` resource consumption report to file
    --compiler-subst: [lang: gpr-lang-val "," tool: string] # Substitute alternate compiler driver for `lang,tool`
    --compiler-pkg-subst: string                          # Substitute alternate GPR compiler configuration package
    -nostdlib                                             # Do not link standard Ada runtime library (`gnatmake` compatibility)
    -nostdinc                                             # Do not search standard Ada runtime source dirs (`gnatmake` compatibility)
    -fstack-check                                         # Enable stack checking (`gnatmake` compatibility)
    -cargs*                                               # Open section forwarding switches to all compilers
    "-cargs:Ada"*                                         # Open section forwarding switches to the Ada compiler
    "-cargs:C"*                                           # Open section forwarding switches to the C compiler
    "-cargs:C++"*                                         # Open section forwarding switches to the C++ compiler
    "-cargs:Fortran"*                                     # Open section forwarding switches to the Fortran compiler
    -bargs*                                               # Open section forwarding switches to all binders
    "-bargs:Ada"*                                         # Open section forwarding switches to the Ada binder
    -largs*                                               # Open section forwarding switches to the linker
    -kargs*                                               # Open section forwarding switches to `gprconfig`
    -gargs*                                               # Return to switches interpreted directly by `gprbuild`
    -margs*                                               # Return to `gprbuild` switches (`gnatmake` alias for `-gargs`)
    ...mains: path                                        # Optional project file (`.gpr`) or main unit source filenames
]

# Compiler switches passed to all compilers (`gprbuild -cargs ...`).
export extern "gprbuild -cargs" [
    ...gpr-cargs-common
    "-gnat<opt>"*: string                                 # GNAT Ada compiler mode/warning/validity switch (`-gnatwa`, `-gnat2022`, `-gnato`)
    -std*: string                                         # C/C++/Fortran language standard (`-std=c17`, `-std=c++20`, `-std=f2018`)
    ...opts: string                                       # Additional compiler arguments
]

# Ada compiler switches (`gprbuild -cargs:Ada ...`).
export extern "gprbuild -cargs:Ada" [
    ...gpr-cargs-common
    "-gnat<opt>"*: string                                 # GNAT Ada compiler switch (`-gnatwa`, `-gnatwe`, `-gnat2022`, `-gnatp`, `-gnato`)
    ...opts: string                                       # Additional Ada compiler arguments
]

# C compiler switches (`gprbuild -cargs:C ...`).
export extern "gprbuild -cargs:C" [
    ...gpr-cargs-common
    -std*: string@$GPR_STDS                               # C language standard
    ...opts: string                                       # Additional C compiler arguments
]

# C++ compiler switches (`gprbuild -cargs:C++ ...`).
export extern "gprbuild -cargs:C++" [
    ...gpr-cargs-common
    -std*: string@$GPR_STDS                               # C++ language standard
    ...opts: string                                       # Additional C++ compiler arguments
]

# Fortran compiler switches (`gprbuild -cargs:Fortran ...`).
export extern "gprbuild -cargs:Fortran" [
    ...gpr-cargs-common
    -ffree-form                                           # Assume free-form Fortran source layout
    -ffixed-form                                          # Assume fixed-form Fortran source layout
    -std*: string@$GPR_STDS                               # Fortran language standard
    ...opts: string                                       # Additional Fortran compiler arguments
]

# Binder switches passed to `gnatbind` / language binders (`gprbuild -bargs ...`).
export extern "gprbuild -bargs" [
    -E                                                    # Store exception tracebacks in exception occurrences
    -Ea                                                   # Store tracebacks and symbolic stack backtraces
    -Es                                                   # Store symbolic exception tracebacks
    -r                                                    # Generate list of restrictions applicable to unit closure
    -shared                                               # Link against shared GNAT runtime
    -static                                               # Link against static GNAT runtime
    -v                                                    # Verbose binder diagnostics
    -we                                                   # Treat binder warnings as errors
    -ws                                                   # Suppress binder warnings
    "-d<stack>"*: string                                  # Default secondary/task stack size (`-d32k`, `-D64k`)
    "-D<secstack>"*: string                               # Default secondary stack size
    "-gnatb<opt>"*: string                                # Extra GNAT binder switch
    ...opts: string                                       # Additional binder arguments
]

# Ada binder switches (`gprbuild -bargs:Ada ...`).
export extern "gprbuild -bargs:Ada" [
    -E                                                    # Store exception tracebacks in exception occurrences
    -Ea                                                   # Store tracebacks and symbolic backtraces
    -Es                                                   # Store symbolic exception tracebacks
    -shared                                               # Bind against shared GNAT runtime
    -static                                               # Bind against static GNAT runtime
    -v                                                    # Verbose binder mode
    ...opts: string                                       # Additional Ada binder arguments
]

# Linker switches passed to the linker (`gprbuild -largs ...`; note `-o` is forbidden inside `-largs`).
export extern "gprbuild -largs" [
    -L*: directory                                        # Add directory to library search path
    "-L<dir>"*: directory                                 # Add glued directory to library search path
    "-l<lib>"*: string                                    # Link against library `lib<lib>`
    "-Wl,<arg>"*: string                                  # Forward comma-separated options directly to `ld`
    -s                                                    # Strip symbol table from linked executable
    -static                                               # Force static linking
    -shared                                               # Produce shared object
    -pie                                                  # Produce position-independent executable
    -no-pie                                               # Disable position-independent executable
    -pthread                                              # Link POSIX threads library
    "-T<script>"*: path                                   # Use custom linker script
    -T*: path                                             # Use custom linker script (space-separated)
    ...opts: string                                       # Additional linker arguments or object archives
]

# Configuration switches forwarded to `gprconfig` (`gprbuild -kargs ...`).
export extern "gprbuild -kargs" [
    --batch                                               # Non-interactive `gprconfig` batch mode
    --config*: string                                     # Compiler configuration descriptor (`language[,version[,runtime[,path[,name]]]]`)
    -v                                                    # Verbose `gprconfig` probing
    -q                                                    # Quiet `gprconfig` execution
    ...opts: string                                       # Additional `gprconfig` arguments
]

# Direct `gprbuild` switches resumed after a tool section (`gprbuild -gargs ...`).
export extern "gprbuild -gargs" [
    ...opts: string                                       # Arguments interpreted directly by `gprbuild`
]

# Direct `gprbuild` switches resumed via `gnatmake`-compatible alias (`gprbuild -margs ...`).
export extern "gprbuild -margs" [
    ...opts: string                                       # Arguments interpreted directly by `gprbuild`
]

# Clean compilation, binder, and executable artifacts generated by `gprbuild`.
export extern gprclean [
    ...gpr-project-flags
    -c                                                    # Delete only compiler-generated object/ALI files
    -f                                                    # Force deletion of write-protected files
    -n                                                    # Dry-run: list files to delete without removing them
    -p                                                    # Remove empty object, library, and exec directories after cleaning
    (-q | -v)?                                            # Quiet (`-q`) or verbose (`-v`) output
    -r                                                    # Clean all imported projects recursively
    --distributed: list<string>                           # Clean artifacts across distributed build workers
    --slave-env[=]: string                                # Specific distributed slave environment name to clean
    ...mains: path                                        # Optional project file or main unit filenames to clean
]

# Install or uninstall built GPR projects, libraries, headers, and manifests.
export extern gprinstall [
    ...gpr-project-flags
    --prefix: directory                                   # Root installation directory prefix
    --install-name: string                                # Override installation package/manifest name
    --sources-subdir: directory                           # Subdirectory under prefix for source files
    --ali-subdir: directory                               # Subdirectory under prefix for `.ali`/SID metadata files
    --lib-subdir: directory                               # Subdirectory under prefix for static/shared libraries
    --link-lib-subdir: directory                          # Subdirectory under prefix for library symlinks (e.g. `bin` on Windows)
    --exec-subdir: directory                              # Subdirectory under prefix for executables
    --project-subdir: directory                           # Subdirectory under prefix for generated `.gpr` wrapper projects
    --no-lib-link                                         # Do not copy/symlink shared libraries into the executable directory
    --sources-only                                        # Copy project sources without requiring built objects/libraries
    --side-debug                                          # Strip debug symbols into a separate `.debug` sidecar file
    --dry-run(-d)                                         # Print planned install/uninstall actions without modifying disk
    --build-var: list<string>                             # External scenario variable name(s) identifying the installed build variant
    --no-manifest                                         # Do not write an installation manifest file
    --no-build-var                                        # Omit build variant variable declarations from generated `.gpr` file
    --build-name: string                                  # Name of the current build configuration being installed (default: `default`)
    --mode: string@$GPRINSTALL_MODES                      # Installation mode (`dev` or `usage`)
    --uninstall                                           # Uninstall all files recorded in the named manifest or project
    --list                                                # List all installed packages in the target prefix
    --stat                                                # Display file count and disk usage statistics for installed packages
    --create-missing-dirs(-p)                             # Create destination directories when missing
    (-q | -v)?                                            # Quiet (`-q`) or verbose (`-v`) output
    -r                                                    # Install imported projects recursively
    (
        -a                                                # Copy all project source files (default)
        | -m                                              # Minimal source copy: install only interface specs needed by clients
    )?
    -f                                                    # Force installation, overwriting existing files
    project?: path                                        # Project file (`.gpr`) or installed manifest name
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
