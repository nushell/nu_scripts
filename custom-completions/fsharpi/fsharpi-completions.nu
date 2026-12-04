# Completions for fsharpi, F# Interactive, in the completion language.
#
# Valued options are spelled `--option:value`; `--option+`/`--option-` switch an option on or off.
#
# Load with `use fsharpi-completions.nu *`.

# The sign that switches an option on or off.
const FS_SIGN = [[value description]; ["+" "on"] ["-" "off"]]

# Run F# Interactive: a REPL, or scripts.
export extern fsharpi [
    ...scripts: path  # Script files (.fsx) and their arguments
    # Input files
    "--use:<use>"*: path  # Use the file on startup as initial input
    "--load:<load>"*: path  # #load the file on startup
    "--reference:<reference>"*: path  # Reference an assembly
    -r*: path  # Same as --reference:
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
    --nologo  # Suppress the copyright message
    # Advanced
    "--codepage:<codepage>": string@none  # Codepage used to read source files
    --utf8output  # Output messages in UTF-8
    --fullpaths  # Output messages with fully qualified paths
    "--lib:<lib>"*: directory  # Directory to search for sources and assemblies
    -I*: directory  # Same as --lib:
    --simpleresolution  # Resolve references with directory-based rules
    "--targetprofile:<targetprofile>": string@[mscorlib netcore netstandard]  # Target framework profile
    --noframework  # Do not reference the default CLI assemblies
    --exec  # Exit after loading the files or running the script
    "--gui<sign>": string@$FS_SIGN  # Run interactions on a Windows Forms event loop (`--gui-` turns it off)
    --quiet  # Do not write to stdout
    "--readline<sign>": string@$FS_SIGN  # Support TAB completion in the console (`--readline-` turns it off)
    "--quotations-debug<sign>": string@$FS_SIGN  # Emit debug information in quotations (`--quotations-debug-` turns it off)
    "--shadowcopyreferences<sign>": string@$FS_SIGN  # Do not lock referenced assemblies (`--shadowcopyreferences-` turns it off)
    --help  # Display the usage message
]
