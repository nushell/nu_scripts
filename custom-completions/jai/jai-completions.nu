# Completions for Jonathan Blow's Jai compiler (`jai`), modeling compiler & Default_Metaprogram CLI options.

# Standard `Metaprogram_Plugins` shipped with the Jai compiler distribution and ecosystem.
const JAI_BUILTIN_PLUGINS = {
    Check: "Static analysis checks (e.g. print format-string argument checking)"
    Autorun: "Automatically run the compiled executable when compilation succeeds"
    IProf: "Instrument procedures for runtime call profiling"
    Polymorph_Report: "Report polymorphic procedure deduplication and instantiation counts"
    Program_Print: "Pretty-print AST declarations during compilation"
    TestRunner: "Discover and run test procedures after compilation"
    tracy: "Instrument procedures for Tracy real-time frame/zone profiling"
    Example_Plugin: "Reference metaprogram plugin template"
}

# Standard distribution plugins merged with plugin modules discovered in `modules/` or `$env.JAI_PATH`.
@refresh --watch [modules local_modules]
export def jai-plugins []: nothing -> table<name: string, description: string> {
    let search_dirs = (
        [
            "modules"
            "local_modules"
            (if ("JAI_PATH" in $env) and (($env.JAI_PATH | str trim) != "") { [$env.JAI_PATH "modules"] | path join } else { "" })
        ]
        | where {|d| ($d != "") and ($d | path exists) }
    )
    let discovered = ($search_dirs | each {|dir|
        try {
            %ls $dir
            | each {|entry|
                let base = ($entry.name | path basename)
                if $entry.type == dir {
                    {name: $base, description: $"Module in ($dir)/"}
                } else if ($base | str ends-with ".jai") {
                    {name: ($base | str replace --regex '\.jai$' ''), description: $"Module file in ($dir)/"}
                }
            }
            | compact
        } catch { [] }
    } | flatten)
    $discovered | append ($JAI_BUILTIN_PLUGINS | transpose name description) | uniq-by name
}

# Preset Jai plugin module name with open fallback for external `-import_dir` plugins.
type jai-open-plugin = string@jai-plugins.name | [custom: string]

# Core Jai compiler flags parsed before workspace creation.
type jai-compiler-flags = (
    -version  # Print Jai compiler version and build date
    -help  # Print compiler and Default_Metaprogram command-line options
    --help  # Print compiler and Default_Metaprogram command-line options
    -?  # Print compiler and Default_Metaprogram command-line options
    (
        -x64  # Use fast native x64 machine-code backend without LLVM optimizations
        | -llvm  # Use optimizing LLVM codegen backend (default)
    )?
    -import_dir*: directory  # Append directory to module #import search path
    -debugger  # Launch built-in interactive bytecode debugger on compile-time crash
    -natvis  # Emit Visual Studio Natvis-friendly type names in debug symbols
    -backtrace_on_crash  # Enable runtime crash handler printing stack traces
    -no_dce  # Disable compile-time dead-code elimination
    -no_check  # Skip running the built-in Check plugin pass
    -no_check_bindings  # Skip checking foreign C/C++ binding struct layouts
    -no_inline  # Disable procedure inlining
    -no_split_modules  # Compile into a single LLVM module instead of split object files
    -add*: string  # Inject a literal Jai source string into the target workspace
    -meta: string  # Select custom metaprogram module instead of Default_Metaprogram
    -print_statistical_profiler  # Print compile-time statistical profiler breakdown
)

# `Default_Metaprogram.jai` workspace & plugin options (accepted directly or after Jai's `-` separator).
type jai-metaprogram-flags = (
    (
        -release  # Compile with LLVM optimizations enabled and debug info tuned for release
        | -very_debug  # Compile with maximum runtime debug checks and unoptimized debug info
    )?
    -quiet  # Suppress compiler banner, linker command, and workspace timing stats
    -verbose  # Print detailed workspace and metaprogram diagnostics
    -no_color  # Disable ANSI colored compiler diagnostics
    -no_cwd  # Do not switch compiler working directory to entry source file's folder
    -plug*: jai-open-plugin  # Load and attach a Metaprogram_Plugins module (e.g. Check, Autorun, IProf)
    -plugin*: jai-open-plugin  # Alias for -plug
    -modules  # Instruct loaded plugins (such as tracy/IProf) to instrument imported modules too
    -exe: string  # Set output executable base name (without platform .exe suffix)
    -output_path: directory  # Directory where output executable and build artifacts are written
    -run  # Execute target binary after successful compilation
    -tracy  # Enable compile-time Tracy profiler instrumentation
    -macos_minimum_os_version: string  # Minimum macOS deployment target version (e.g. 11.0, 13.0)
)

# Compile Jai source files and metaprograms (`jai [options] <files.jai>... [- metaprogram-options...]`).
export extern jai [
    ...jai-compiler-flags
    ...jai-metaprogram-flags
    ...files: path  # Jai source files (.jai) and optional '-' separator for Default_Metaprogram args
    --
    ...plugin_args: string  # Plugin-specific arguments forwarded after `--`
]
