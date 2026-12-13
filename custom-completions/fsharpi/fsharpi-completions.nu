# Completions for fsharpi, F# Interactive, in the completion language.
#
# Valued options are spelled `--option:value`; `--option+`/`--option-` switch an option on or off.
#
# Load with `use fsharpi-completions.nu *`.

# The sign that switches an option on or off.
const FS_SIGN = {
    "+": "on"
    "-": "off"
}

const FS_DEBUG_TYPES = {
    full: "Full debug information"
    pdbonly: "A PDB file, to attach a debugger to a running program"
    portable: "A portable PDB file"
    embedded: "A portable PDB, embedded in the output"
}

const FS_TARGET_PROFILES = {
    mscorlib: ".NET Framework (default)"
    netcore: ".NET Core and .NET"
    netstandard: ".NET Standard"
}

const FS_LANG_VERSIONS = {
    "?": "List the language versions"
    default: "The default version"
    latest: "The latest version"
    latestmajor: "The latest major version"
    preview: "The latest version, with preview features"
    "4.6": "F# 4.6"
    "4.7": "F# 4.7"
    "5.0": "F# 5"
    "6.0": "F# 6"
    "7.0": "F# 7"
    "8.0": "F# 8"
    "9.0": "F# 9"
    "10.0": "F# 10"
}

# A script, or `@file` to read more options from.
type fsharpi-input = path | ["@" file: path]

# `path=sourcePath`
type fsharpi-pathmap = [path: directory "=" source: string]

# A warning number, as `3370` or `FS3370`.
type fsharp-warning = [("FS")? code: int]

# Help or version instead of running.
export extern fsharpi [
    (
        --help(-?)  # Display the usage message
        | --version  # Display the version and exit
    )
]

# Run F# Interactive: a REPL, or a script. The words after the script are its arguments.
@options-first
export extern fsharpi [
    script?: fsharpi-input  # The script to run (.fsx)
    ...args: string  # Arguments of the script, as fsi.CommandLineArgs
    "--use:"*: path  # Use the file on startup as initial input
    "--load:"*: path  # #load the file on startup
    "--reference:"*: path  # Reference an assembly
    -r*: path  # Same as --reference:
    "--compilertool:"*: path  # Reference a design-time tool, or a directory of them
    -t*: path  # Same as --compilertool:
    (
        --debug(-g)  # Emit debug information
        | "--debug<sign>": string@$FS_SIGN  # Emit debug information
        | "-g<sign>": string@$FS_SIGN  # Emit debug information
        | "--debug:": string@$FS_DEBUG_TYPES  # Kind of debug information to emit
    )*
    (
        --optimize(-O)  # Enable optimizations
        | "--optimize<sign>": string@$FS_SIGN  # Enable optimizations
        | "-O<sign>": string@$FS_SIGN  # Enable optimizations
    )*
    (
        --tailcalls  # Enable tailcalls
        | "--tailcalls<sign>": string@$FS_SIGN  # Enable tailcalls
    )*
    (
        --deterministic  # Produce a deterministic assembly
        | "--deterministic<sign>": string@$FS_SIGN  # Produce a deterministic assembly
    )*
    (
        --realsig  # Give the IL the visibility of the source
        | "--realsig<sign>": string@$FS_SIGN  # Give the IL the visibility of the source
    )*
    "--pathmap:"*: list<fsharpi-pathmap>  # Map physical paths to the source paths the compiler writes
    (
        --crossoptimize  # Enable cross-module optimizations
        | "--crossoptimize<sign>": string@$FS_SIGN  # Enable cross-module optimizations
    )*
    --reflectionfree  # Do not generate constructs that use reflection
    (
        --warnaserror  # Report all warnings as errors
        | "--warnaserror<sign>": string@$FS_SIGN  # Report all warnings as errors
    )*
    "--warnaserror:"*: list<fsharp-warning>  # Report these warnings as errors
    "--warnaserror+:"*: list<fsharp-warning>  # Report these warnings as errors
    "--warnaserror-:"*: list<fsharp-warning>  # Do not report these warnings as errors
    "--warn:": int@[0 1 2 3 4 5]  # Warning level
    "--nowarn:"*: list<fsharp-warning>  # Disable specific warnings
    "--warnon:"*: list<fsharp-warning>  # Enable specific warnings that are off by default
    (
        --checknulls  # Check nullness
        | "--checknulls<sign>": string@$FS_SIGN  # Check nullness
    )*
    (
        --consolecolors  # Color warning and error messages
        | "--consolecolors<sign>": string@$FS_SIGN  # Color warning and error messages
    )*
    "--langversion:": string@$FS_LANG_VERSIONS  # Language version
    (
        --checked  # Generate overflow checks
        | "--checked<sign>": string@$FS_SIGN  # Generate overflow checks
    )*
    "--define:"*: string  # Define a conditional compilation symbol
    -d*: string  # Same as --define:
    --mlcompatibility  # Ignore ML compatibility warnings
    (
        --strict-indentation  # Apply the strict indentation rules
        | "--strict-indentation<sign>": string@$FS_SIGN  # Apply the strict indentation rules
    )*
    --nologo  # Suppress the copyright message
    "--codepage:": int  # Codepage used to read source files
    --utf8output  # Output messages in UTF-8
    "--preferreduilang:": string  # Language of the messages, as en-US
    --fullpaths  # Output messages with fully qualified paths
    "--lib:"*: list<directory>  # Directories to search for sources and assemblies
    -I*: list<directory>  # Same as --lib:
    --simpleresolution  # Resolve references with directory-based rules
    "--targetprofile:": string@$FS_TARGET_PROFILES  # Target framework profile
    --noframework  # Do not reference the default CLI assemblies
    --exec  # Exit after loading the files or running the script
    (
        --gui  # Run interactions on a Windows Forms event loop (default)
        | "--gui<sign>": string@$FS_SIGN  # Run interactions on a Windows Forms event loop
    )*
    --quiet  # Do not write to stdout
    (
        --readline  # Support TAB completion in the console (default)
        | "--readline<sign>": string@$FS_SIGN  # Support TAB completion in the console
    )*
    (
        --quotations-debug  # Emit debug information in quotations
        | "--quotations-debug<sign>": string@$FS_SIGN  # Emit debug information in quotations
    )*
    (
        --shadowcopyreferences  # Do not lock referenced assemblies
        | "--shadowcopyreferences<sign>": string@$FS_SIGN  # Do not lock referenced assemblies
    )*
    (
        --multiemit  # Emit an assembly for each interaction (default)
        | "--multiemit<sign>": string@$FS_SIGN  # Emit an assembly for each interaction
    )*
    --
    ...session_args: string  # Arguments of the session, as fsi.CommandLineArgs
]
