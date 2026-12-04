# Completions for xgettext, written in the completion language.
#
# xgettext extracts translatable strings from source files; languages, location styles and keyword
# options are typed.

const xgettext_languages = [
    C "C++" ObjectiveC PO Python Java JavaProperties "C#" JavaScript TypeScript TSX Scheme Guile
    Lisp EmacsLisp librep Rust Go Ruby Shell awk Lua Smalltalk Vala Tcl Perl PHP GCC-source YCP
    NXStringTable RST RSJ Glade AppData Desktop
]

const xgettext_locations = [
    [value description];
    [full "Write #: filename:line lines (default)"]
    [file "Write #: filename lines, without line numbers"]
    [never "Write no #: lines"]
]

# Extract translatable strings from source files.
export extern xgettext [
    --files-from(-f): path                          # Read the list of input files from this file
    --directory(-D)*: directory                     # Add this directory to the input search path
    --default-domain(-d): string                    # Use NAME.po for output (instead of messages.po)
    --output(-o): path                              # Write output to this file
    --output-dir(-p): directory                     # Place output files in this directory
    (
        --language(-L): string@$xgettext_languages  # Source language
        | -C                                        # Shorthand for --language=C++
    )*
    --from-code: string                             # Encoding of input files
    --join-existing(-j)                             # Join messages with the existing file
    --exclude-file(-x): path                        # Skip entries listed in this .po file
    --add-comments(-c)[=]: string                   # Copy comment blocks preceding keyword lines (only those starting with TAG)
    --extract-all(-a)                               # Extract all strings
    --keyword(-k)*[=]: string                       # Additional keyword to look for (without WORD: drop the default keywords)
    --flag*: string                                 # WORD:ARG:FLAG, a format flag for strings of a keyword's argument
    --trigraphs(-T)                                 # Understand ANSI C trigraphs for input
    --qt                                            # Recognize Qt format strings
    --kde                                           # Recognize KDE 4 format strings
    --boost                                         # Recognize Boost format strings
    --debug                                         # More detailed format-string recognition result
    (
        --no-escape(-e)                             # Do not use C escapes in output (default)
        | --escape(-E)                              # Use C escapes in output, no extended chars
    )*
    --force-po                                      # Write a PO file even if empty
    --indent(-i)                                    # Write the .po file using indented style
    (
        --no-location                               # Do not write #: filename:line lines
        | --add-location(-n)[=]: string@$xgettext_locations  # Write #: filename:line lines (default)
    )*
    --strict                                        # Write out strict Uniforum conforming .po file
    (
        --properties-output                         # Write out a Java .properties file
        | --stringtable-output                      # Write out a NeXTstep/GNUstep .strings file
    )?
    --its: path                                     # Apply ITS rules from this file
    --itstool                                       # Write out itstool comments
    --width(-w): int                                # Set the output page width
    --no-wrap                                       # Do not break long message lines
    (
        --sort-output(-s)                           # Generate sorted output
        | --sort-by-file(-F)                        # Sort output by file location
    )?
    --omit-header                                   # Do not write the msgid "" header
    --copyright-holder: string                      # Set the copyright holder in the output
    --foreign-user                                  # Omit the FSF copyright in the output for foreign user
    --package-name: string                          # Set the package name in the header of the output
    --package-version: string                       # Set the package version in the header of the output
    --msgid-bugs-address: string                    # Set the report address for msgid bugs
    --msgstr-prefix(-m)[=]: string                  # Use this string (or "") as prefix for msgstr values
    --msgstr-suffix(-M)[=]: string                  # Use this string (or "") as suffix for msgstr values
    ...files: path                                  # Input files
]

# Show help or the version.
export extern xgettext [
    (
        --help(-h)       # Display the help and exit
        | --version(-V)  # Output version information and exit
    )
]
