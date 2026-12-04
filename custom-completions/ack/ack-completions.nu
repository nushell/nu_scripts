# Completions for ack, the grep-like source search tool, in the completion language.
# Load with `use ack-completions.nu *`.

# The file types ack knows (`ack --help-types`): the name, and the extensions or rules that select it.
@refresh once
def ack-types []: nothing -> table<value: string, description: string> {
    let out = try { ^ack --help-types | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | parse --regex '^\s{4}(?<value>\S+)\s+(?<description>.*)$'
}

# The values of --type: each type to include, and `no<type>` to exclude it.
@refresh once
def ack-type-filters []: nothing -> table<value: string, description: string> {
    let types = ack-types
    $types | append ($types | each {|t| {value: $"no($t.value)", description: $"exclude ($t.description)"} })
}

# Term::ANSIColor attributes and colours for the --color-* options.
const ACK_COLORS = [
    bold dark faint underline blink reverse concealed
    black red green yellow blue magenta cyan white
    bright_black bright_red bright_green bright_yellow bright_blue bright_magenta bright_cyan bright_white
    on_black on_red on_green on_yellow on_blue on_magenta on_cyan on_white
]

# Information about ack instead of a search.
export extern ack [
    (
        --help  # Show the help
        | --help-types  # List the file types ack knows
        | --help-colors  # Show the colours ack can use
        | --man  # Show the man page
        | --version  # Show the version and copyright
        | --create-ackrc  # Print a default .ackrc
    )
]

# Search files for lines matching a Perl regular expression.
@at-most-one [--files-with-matches --files-without-matches]
@at-most-one [--with-filename --no-filename]
@at-most-one [--noenv --ackrc]
export extern ack [
    pattern?: string@none  # Perl regular expression to search for
    ...files: path  # Files or directories to search (default: the current directory)
    # Searching
    --ignore-case(-i)  # Ignore case in the pattern
    --[no-]smart-case(-S)  # Ignore case unless the pattern has an uppercase letter
    --invert-match(-v)  # Select lines that do not match
    --word-regexp(-w)  # Match only whole words
    --literal(-Q)  # Quote all metacharacters: the pattern is a literal string
    --match: string@none  # Give the pattern explicitly (useful with a leading dash)
    --and: string@none  # Lines must also match this pattern
    --or: string@none  # Lines may match this pattern instead
    --not: string@none  # Lines must not match this pattern
    --range-start: string@none  # Search only from lines matching this pattern
    --range-end: string@none  # Stop searching at lines matching this pattern
    # Output
    --lines: string@none  # Print only these lines of each file (e.g. 3,7-10)
    --files-with-matches(-l)  # Print only the names of files that contain matches
    --files-without-matches(-L)  # Print only the names of files with no matches
    --output: string@none  # Print this Perl expression for each match, e.g. '$1'
    --passthru  # Print every line, highlighting the matches
    --max-count(-m): int@none  # Stop reading a file after this many matching lines
    --with-filename(-H)  # Print the file name for each match
    --no-filename(-h)  # Do not print file names
    --count(-c)  # Print the number of matching lines of each file
    --[no-]column  # Print the column of the first match on each line
    --after-context(-A): int@none  # Print this many lines after each match
    --before-context(-B): int@none  # Print this many lines before each match
    --context(-C)[=]: int@none  # Print this many lines (default 2) around each match
    --print0  # End file names with NUL instead of a newline
    --show-types  # Show the types of each matching file
    --only-matching(-o)  # Print only the matching part of each line
    # Presentation
    --pager: string@command  # Send the output through this pager
    --no-pager  # Do not send the output through a pager
    --[no-]heading  # Print a file name heading above each file's results
    --[no-]break  # Print a break between the results of different files
    --[no-]group  # Group matches by file: heading and break
    --[no-]color  # Highlight the matching text
    --color-filename: list<string@$ACK_COLORS>  # Colour of file names (e.g. bold,green)
    --color-match: list<string@$ACK_COLORS>  # Colour of matches
    --color-colno: list<string@$ACK_COLORS>  # Colour of column numbers
    --color-lineno: list<string@$ACK_COLORS>  # Colour of line numbers
    --flush  # Flush the output after every line
    # File selection
    --sort-files  # Sort the files found lexically
    --files-from: path  # Read the list of files to search from this file
    -x  # Read the list of files to search from standard input
    --ignore-directory: directory  # Do not descend into this directory
    --no-ignore-directory: directory  # Descend into this directory even if ignored
    --ignore-file: string@none  # Ignore files matching this filter (e.g. ext:bak, is:foo)
    --[no-]recurse(-r)  # Descend into subdirectories (default)
    -n  # Do not descend into subdirectories
    --[no-]follow  # Follow symlinks
    --known-types(-k)  # Search only files of known types
    --type(-t)*: string@ack-type-filters  # Include files of this type (noTYPE excludes it)
    -T*: string@ack-types  # Exclude files of this type
    --type-set: string@none  # Replace the definition of a type: TYPE:FILTER:ARGS
    --type-add: string@none  # Add to the definition of a type: TYPE:FILTER:ARGS
    --type-del: string@ack-types  # Remove all filters of this type
    # Configuration
    --noenv  # Ignore environment variables and .ackrc files
    --ackrc: path  # Read this .ackrc instead of the usual ones
    --ignore-ack-defaults  # Ignore ack's built-in default definitions
    --dump  # Print the options loaded, and where from
    --[no-]filter  # Treat standard input as a pipe (or as a tty)
    --thpppt  # Bill the Cat
    --bar  # The warning admiral
    --cathy  # Chocolate! Chocolate! Chocolate!
]
