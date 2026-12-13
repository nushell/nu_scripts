# Completions for xgettext, written in the completion language.
#
# xgettext extracts translatable strings from source files; languages, location styles, keyword
# specifications and format flags are typed. Checked against gettext 1.0.

const xgettext_languages = [
    C "C++" ObjectiveC PO Python Java JavaProperties "C#" JavaScript TypeScript TSX Scheme Guile
    Lisp EmacsLisp librep Rust Go Ruby Shell awk Lua Modula-2 D OCaml Smalltalk Vala Tcl Perl PHP
    GCC-source YCP NXStringTable RST RSJ Glade GSettings AppData Desktop
]

const xgettext_locations = {
    full: "Write #: filename:line lines (default)"
    file: "Write #: filename lines, without line numbers"
    never: "Write no #: lines"
}

const xgettext_checks = {
    ellipsis-unicode: "Prefer the Unicode ellipsis to '...'"
    space-ellipsis: "No space before an ellipsis"
    quote-unicode: "Prefer Unicode quotation marks"
    bullet-unicode: "Prefer Unicode bullets"
    url: "No URLs in messages"
    email: "No email addresses in messages"
}

# Common encodings for --from-code; any name iconv knows is taken.
const xgettext_encodings = [
    UTF-8 ASCII ISO-8859-1 ISO-8859-2 ISO-8859-15 CP1252 KOI8-R EUC-JP SHIFT_JIS EUC-KR GB18030 BIG5
]

# The format string types of --flag and --tag.
const xgettext_formats = {
    c-format: "C"
    objc-format: "Objective-C"
    "c++-format": "C++"
    python-format: "Python"
    python-brace-format: "Python, with braces"
    java-format: "Java MessageFormat"
    java-printf-format: "Java printf"
    csharp-format: "C#"
    javascript-format: "JavaScript"
    scheme-format: "Scheme"
    lisp-format: "Lisp"
    elisp-format: "Emacs Lisp"
    librep-format: "librep"
    rust-format: "Rust"
    go-format: "Go"
    ruby-format: "Ruby"
    sh-format: "Shell"
    sh-printf-format: "Shell printf"
    awk-format: "awk"
    lua-format: "Lua"
    object-pascal-format: "Object Pascal"
    modula2-format: "Modula-2"
    d-format: "D"
    ocaml-format: "OCaml"
    smalltalk-format: "Smalltalk"
    qt-format: "Qt"
    qt-plural-format: "Qt plural forms"
    kde-format: "KDE"
    kde-kuit-format: "KDE KUIT"
    boost-format: "Boost"
    tcl-format: "Tcl"
    perl-format: "Perl"
    perl-brace-format: "Perl, with braces"
    php-format: "PHP"
    gcc-internal-format: "GCC internal"
    gfc-internal-format: "GNU Fortran internal"
    ycp-format: "YCP"
}

# `word[:args]`, where args are argument numbers (`2c` for the context, `3t` for the total) or a
# "comment".
type xgettext-keyword = [word: string (":" args: list<[(arg: int ("c" | "t")?) | ("'" text "'" | '"' text '"')]>)?]

# `word:arg:[no-|pass-]format`
type xgettext-flag = [word: string ":" arg: int ":" ("no-" | "pass-")? format: string@$xgettext_formats]

# Extract translatable strings from source files.
@example "Scan file and output strings to `messages.po`" "xgettext <path_to_input_file>"
@example "Use a different output filename" "xgettext -o <path_to_output_file> <path_to_input_file>"
@example "Append new strings to an existing file" "xgettext -j -o <path_to_output_file> <path_to_input_file>"
@example "Don't add a header containing metadata to the output file" "xgettext --omit-header <path_to_input_file>"
@example "Display help" "xgettext -h"
export extern xgettext [
    --files-from(-f): path  # Read the list of input files from this file
    --directory(-D)*: directory  # Add this directory to the input search path
    --default-domain(-d): string  # Use NAME.po for output (instead of messages.po)
    --output(-o): path  # Write output to this file
    --output-dir(-p): directory  # Place output files in this directory
    (
        --language(-L): string@$xgettext_languages  # Source language
        | --c++(-C)  # Shorthand for --language=C++
    )*
    --from-code: string@$xgettext_encodings  # Encoding of input files
    --join-existing(-j)  # Join messages with the existing file
    --exclude-file(-x): path  # Skip entries listed in this .po file
    --add-comments[=]: string  # Copy comment blocks preceding keyword lines (only those starting with TAG)
    -c  # Copy comment blocks preceding keyword lines
    -c<tag>: string  # Copy comment blocks starting with this tag
    --check*: string@$xgettext_checks  # Check the syntax of messages
    --no-check*: string@$xgettext_checks  # Do not check the syntax of messages
    --sentence-end: string@[single-space double-space]  # What ends a sentence
    --extract-all(-a)  # Extract all strings
    --keyword[=]*: xgettext-keyword  # Additional keyword to look for (without one: drop the default keywords)
    -k  # Drop the default keywords
    -k<keyword>*: xgettext-keyword  # Additional keyword to look for
    --flag*: xgettext-flag  # Format flag for the strings of a keyword's argument
    --tag*: [word: string ":" format: string@$xgettext_formats]  # Format of JavaScript template literals tagged with this word
    --trigraphs(-T)  # Understand ANSI C trigraphs for input
    --its: path  # Apply ITS rules from this file
    --qt  # Recognize Qt format strings
    --kde  # Recognize KDE 4 format strings
    --boost  # Recognize Boost format strings
    --debug  # More detailed format-string recognition result
    --color[=]: string@[always never auto html]  # Use colors and other text attributes
    --style: path  # CSS style rule file for --color
    (
        --no-escape(-e)  # Do not use C escapes in output (default)
        | --escape(-E)  # Use C escapes in output, no extended chars
    )*
    --force-po  # Write a PO file even if empty
    --indent(-i)  # Write the .po file using indented style
    (
        --no-location  # Do not write #: filename:line lines
        | --add-location(-n)[=]: string@$xgettext_locations  # Write #: filename:line lines (default)
    )*
    --strict  # Write out strict Uniforum conforming .po file
    (
        --properties-output  # Write out a Java .properties file
        | --stringtable-output  # Write out a NeXTstep/GNUstep .strings file
    )?
    --itstool  # Write out itstool comments
    --width(-w): int  # Set the output page width
    --no-wrap  # Do not break long message lines
    (
        --sort-output(-s)  # Generate sorted output (deprecated)
        | --sort-by-file(-F)  # Sort output by file location
    )?
    --omit-header  # Do not write the msgid "" header
    --no-git  # Do not use git for a reproducible POT-Creation-Date
    --copyright-holder: string  # Set the copyright holder in the output
    --foreign-user  # Omit the FSF copyright in the output for foreign user
    --package-name: string  # Set the package name in the header of the output
    --package-version: string  # Set the package version in the header of the output
    --msgid-bugs-address: string  # Set the report address for msgid bugs
    --generated*: path  # This file is generated: it does not change POT-Creation-Date
    --reference*: path  # The output depends on this file, for POT-Creation-Date
    --msgstr-prefix(-m)[=]: string  # Use this string (or "") as prefix for msgstr values
    --msgstr-suffix(-M)[=]: string  # Use this string (or "") as suffix for msgstr values
    --verbose(-v)*  # Increase verbosity
    ...files: path  # Input files
]

# Show help or the version.
export extern xgettext [
    (
        --help(-h)  # Display the help and exit
        | --version(-V)  # Output version information and exit
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
