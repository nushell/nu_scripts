# Completions for fsharpc, the F# compiler, in the completion language.
#
# Valued options are spelled `--option:value`; `--option+`/`--option-` switch an option on or off.
#
# Load with `use fsharpc-completions.nu *`.

# The sign that switches an option on or off.
const FS_SIGN = [[value description]; ["+" "on"] ["-" "off"]]

# Compile F# source files into an assembly.
export extern fsharpc [
    ...sources: path  # F# source files
    # Output files
    "--out:<out>": path  # Name of the output file
    -o: path  # Same as --out:
    "--target:<target>": string@[exe winexe library module]  # Kind of assembly to build
    "--delaysign<sign>": string@$FS_SIGN  # Delay-sign the assembly with the public key only (`--delaysign-` turns it off)
    "--doc:<doc>": path  # Write the assembly's xmldoc to this file
    "--keyfile:<keyfile>": path  # Strong name key file
    "--keycontainer:<keycontainer>": string@none  # Strong name key container
    "--platform:<platform>": string@[x86 Itanium x64 anycpu32bitpreferred anycpu]  # Platforms the code can run on
    --nooptimizationdata  # Only include optimization data for inlined constructs
    --nointerfacedata  # Do not add the F#-specific metadata resource
    "--sig:<sig>": path  # Print the inferred interface to this file
    # Input files
    "--reference:<reference>"*: path  # Reference an assembly
    -r*: path  # Same as --reference:
    # Resources
    "--win32res:<win32res>": path  # Win32 resource file (.res)
    "--win32manifest:<win32manifest>": path  # Win32 manifest file
    --nowin32manifest  # Do not include the default Win32 manifest
    "--resource:<resource>"*: path  # Embed a managed resource
    "--linkresource:<linkresource>"*: path  # Link a resource to this assembly
    # Code generation
    "--debug<sign>": string@$FS_SIGN  # Emit debug information (`--debug-` turns it off)
    -g  # Same as --debug
    "--optimize<sign>": string@$FS_SIGN  # Enable optimizations (`--optimize-` turns it off)
    -O  # Same as --optimize
    "--tailcalls<sign>": string@$FS_SIGN  # Enable tailcalls (`--tailcalls-` turns it off)
    "--deterministic<sign>": string@$FS_SIGN  # Produce a deterministic assembly (`--deterministic-` turns it off)
    "--crossoptimize<sign>": string@$FS_SIGN  # Enable cross-module optimizations (`--crossoptimize-` turns it off)
    # Errors and warnings
    "--warnaserror<sign>": string@$FS_SIGN  # Report all warnings as errors (`--warnaserror-` turns it off)
    "--warn:<warn>": int@[0 1 2 3 4 5]  # Warning level
    "--nowarn:<nowarn>"*: list<int@none>  # Disable specific warnings
    "--warnon:<warnon>"*: list<int@none>  # Enable specific warnings that are off by default
    "--consolecolors<sign>": string@$FS_SIGN  # Color warning and error messages (`--consolecolors-` turns it off)
    # Language
    "--checked<sign>": string@$FS_SIGN  # Generate overflow checks (`--checked-` turns it off)
    "--define:<define>"*: string@none  # Define a conditional compilation symbol
    -d*: string@none  # Same as --define:
    --mlcompatibility  # Ignore ML compatibility warnings
    # Miscellaneous
    --nologo  # Suppress the compiler copyright message
    # Advanced
    "--codepage:<codepage>": string@none  # Codepage used to read source files
    --utf8output  # Output messages in UTF-8
    --fullpaths  # Output messages with fully qualified paths
    "--lib:<lib>"*: directory  # Directory to search for sources and assemblies
    -I*: directory  # Same as --lib:
    --simpleresolution  # Resolve references with directory-based rules
    "--baseaddress:<baseaddress>": string@none  # Base address of the library
    --noframework  # Do not reference the default CLI assemblies
    --standalone  # Statically link FSharp.Core and referenced DLLs
    "--staticlink:<staticlink>"*: string@none  # Statically link an assembly and its dependents
    "--pdb:<pdb>": path  # Name of the output debug file
    "--highentropyva<sign>": string@$FS_SIGN  # Enable high-entropy ASLR (`--highentropyva-` turns it off)
    "--subsystemversion:<subsystemversion>": string@none  # Subsystem version of the assembly
    "--targetprofile:<targetprofile>": string@[mscorlib netcore netstandard]  # Target framework profile
    "--quotations-debug<sign>": string@$FS_SIGN  # Emit debug information in quotations (`--quotations-debug-` turns it off)
    --help  # Display the usage message
]
