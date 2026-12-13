# Completions for fsharpc, the F# compiler, in the completion language.
#
# Valued options are spelled `--option:value`; `--option+`/`--option-` switch an option on or off.
#
# Load with `use fsharpc-completions.nu *`.

# The sign that switches an option on or off.
const FS_SIGN = {
    "+": "on"
    "-": "off"
}

const FS_TARGETS = {
    exe: "Console executable"
    winexe: "Windows executable"
    library: "Library"
    module: "Module to add to another assembly"
}

const FS_PLATFORMS = {
    anycpu: "Any platform (default)"
    anycpu32bitpreferred: "Any platform, as 32-bit where possible"
    x86: "32-bit x86"
    x64: "64-bit x86"
    Arm: "32-bit ARM"
    Arm64: "64-bit ARM"
    Itanium: "Itanium"
}

const FS_DEBUG_TYPES = {
    full: "Full debug information"
    pdbonly: "A PDB file, to attach a debugger to a running program"
    portable: "A portable PDB file"
    embedded: "A portable PDB, embedded in the output file"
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

# A source file, or `@file` to read more options from.
type fsharpc-input = path | ["@" file: path]

# `file[,name[,public|private]]`
type fsharpc-resource = [file: path ("," name: string ("," access: string@[public private])?)?]

# `path=sourcePath`
type fsharpc-pathmap = [path: directory "=" source: string]

# A warning number, as `3370` or `FS3370`.
type fsharp-warning = [("FS")? code: int]

# Help or version instead of compiling.
export extern fsharpc [
    (
        --help(-?)  # Display the usage message
        | --version  # Display the compiler version and exit
    )
]

# Compile F# source files into an assembly.
export extern fsharpc [
    ...sources: fsharpc-input  # F# source files
    "--out:": path  # Name of the output file
    -o: path  # Same as --out:
    "--target:": string@$FS_TARGETS  # Kind of assembly to build
    -a  # Same as --target:library
    (
        --delaysign  # Delay-sign the assembly with the public key only
        | "--delaysign<sign>": string@$FS_SIGN  # Delay-sign the assembly with the public key only
    )*
    (
        --publicsign  # Public-sign the assembly with the public key only
        | "--publicsign<sign>": string@$FS_SIGN  # Public-sign the assembly with the public key only
    )*
    "--doc:": path  # Write the assembly's xmldoc to this file
    "--keyfile:": path  # Strong name key file
    "--keycontainer:": string  # Strong name key container
    "--platform:": string@$FS_PLATFORMS  # Platforms the code can run on
    (
        --compressmetadata  # Compress the interface and optimization data
        | "--compressmetadata<sign>": string@$FS_SIGN  # Compress the interface and optimization data
    )*
    --nooptimizationdata  # Only include optimization data for inlined constructs
    --nointerfacedata  # Do not add the F#-specific metadata resource
    "--sig:": path  # Print the inferred interface to this file
    --allsigs  # Print the inferred interface of each file to its signature file
    --nocopyfsharpcore  # Do not copy FSharp.Core.dll beside the output
    (
        --refonly  # Produce a reference assembly as the output
        | "--refonly<sign>": string@$FS_SIGN  # Produce a reference assembly as the output
    )*
    "--refout:": path  # Also produce a reference assembly, here
    "--reference:"*: path  # Reference an assembly
    -r*: path  # Same as --reference:
    "--compilertool:"*: path  # Reference a design-time tool, or a directory of them
    -t*: path  # Same as --compilertool:
    "--win32icon:": path  # Win32 icon file (.ico)
    "--win32res:": path  # Win32 resource file (.res)
    "--win32manifest:": path  # Win32 manifest file
    --nowin32manifest  # Do not include the default Win32 manifest
    "--resource:"*: fsharpc-resource  # Embed a managed resource
    "--linkresource:"*: fsharpc-resource  # Link a resource to this assembly
    (
        --debug(-g)  # Emit debug information
        | "--debug<sign>": string@$FS_SIGN  # Emit debug information
        | "-g<sign>": string@$FS_SIGN  # Emit debug information
        | "--debug:": string@$FS_DEBUG_TYPES  # Kind of debug information to emit
    )*
    (
        --embed  # Embed all source files in the portable PDB
        | "--embed<sign>": string@$FS_SIGN  # Embed all source files in the portable PDB
    )*
    "--embed:"*: list<path>  # Embed these source files in the portable PDB
    "--sourcelink:": path  # Source Link file to embed in the portable PDB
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
    "--pathmap:"*: list<fsharpc-pathmap>  # Map physical paths to the source paths the compiler writes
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
    --nologo  # Suppress the compiler copyright message
    "--codepage:": int  # Codepage used to read source files
    --utf8output  # Output messages in UTF-8
    "--preferreduilang:": string  # Language of the messages, as en-US
    --fullpaths  # Output messages with fully qualified paths
    "--lib:"*: list<directory>  # Directories to search for sources and assemblies
    -I*: list<directory>  # Same as --lib:
    --simpleresolution  # Resolve references with directory-based rules
    "--targetprofile:": string@$FS_TARGET_PROFILES  # Target framework profile
    "--baseaddress:": string  # Base address of the library
    "--checksumalgorithm:": string@[SHA1 SHA256]  # Checksum of the source files in the PDB
    --noframework  # Do not reference the default CLI assemblies
    --standalone  # Statically link FSharp.Core and referenced DLLs
    "--staticlink:"*: string  # Statically link an assembly and its dependents
    "--pdb:": path  # Name of the output debug file
    (
        --highentropyva  # Enable high-entropy ASLR
        | "--highentropyva<sign>": string@$FS_SIGN  # Enable high-entropy ASLR
    )*
    "--subsystemversion:": string  # Subsystem version of the assembly
    (
        --quotations-debug  # Emit debug information in quotations
        | "--quotations-debug<sign>": string@$FS_SIGN  # Emit debug information in quotations
    )*
    "--maxerrors:": int  # Most errors to report
]
