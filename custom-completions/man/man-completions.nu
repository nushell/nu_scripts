# Completions for man, written in the completion language.
#
# man-db flags from `man --help`; most also work with BSD man. Pages come from the whatis index (`man -k .`), with their section and one-line description;
# where no index has been built they come from the files along the manual path. A section
# before the pages (`man 3 printf`) narrows them to that section, and `-M` picks the manual path
# they are read from. `-l` reads local files instead of pages, `-k`/`-K` keywords; `-S` reads a
# colon list of sections. `man-pages` stays a user-facing command.
#
#   use man-completions.nu *

# The standard manual sections.
const man_sections = [
    [value description];
    [1 "Executable programs or shell commands"]
    [2 "System calls"]
    [3 "Library calls"]
    [4 "Special files (usually /dev)"]
    [5 "File formats and conventions"]
    [6 "Games"]
    [7 "Miscellaneous"]
    [8 "System administration commands"]
    [9 "Kernel routines"]
]

# The preprocessors `-p` can run, as letters.
const man_preprocessors = [
    [value description];
    [e "[n]eqn"] [p "pic"] [t "tbl"] [g "grap"] [r "refer"] [v "vgrind"]
]

# The manual pages found along `man -w`, one row each: `page` (`ls.1`), `name` (`ls`) and
# `section` (`1`). Reads only.
@example "The pages of section 8" { man-pages | where section == "8" | get name }
export def man-pages [--manpath: string]: nothing -> table<page: string, name: string, section: string> {
    let dirs = if $manpath != null { $manpath } else { try { ^man -w | str trim } catch { '' } }
    $dirs
    | split row (char esep)
    | where {|dir| $dir != '' and ($dir | path exists) }
    | each {|dir| glob ($dir | path join 'man?*/*') }
    | flatten
    | path basename
    | str replace --regex '\.(gz|bz2|xz|Z|zst)$' ''
    | each {|page| let p = $page | path parse; {page: $page, name: $p.stem, section: $p.extension} }
    | where section != ''
}

# The leading number of a section (`3p` is in 3), or nothing for `n`, `l` ….
def section-number [section: string]: nothing -> any {
    $section | parse --regex '^(?<n>\d+)' | get --optional 0.n | if $in != null { $in | into int }
}

# The pages of the whatis index, or of the files along the manual path when there is no index:
# the name, its section (as a number, so `3p` pages are in 3) and what the page is about.
@refresh once
def man-page-list [--manpath: string]: nothing -> table<value: string, section: int, description: string> {
    let index = try {
        let args = if $manpath != null { [-M $manpath -k .] } else { [-k .] }
        let out = ^man ...$args | complete
        if $out.exit_code != 0 { [] } else { $out.stdout | lines }
    } catch { [] }
    let rows = $index
    | parse --regex '^(?<names>.+?)\s+-\s+(?<about>.*)$'
    | each {|entry|
        $entry.names | split row ', ' | parse --regex '^(?<name>\S+?)\s*\((?<section>[^)]+)\)$'
        | each {|n| {value: $n.name, section: (section-number $n.section), description: $'($n.section): ($entry.about)'} }
    }
    | flatten
    if ($rows | is-not-empty) { return ($rows | uniq-by value section) }
    try {
        man-pages --manpath $manpath
        | each {|p| {value: $p.name, section: (section-number $p.section), description: $'section ($p.section)'} }
        | uniq-by value section
    } catch { [] }
}

# A colon list of sections (`1:8`).
type man-section-list = [string@$man_sections (":" string@$man_sections)*]

# Display the manual page of a command.
export extern man [
    --config-file(-C): path                           # Use this user configuration file
    --debug(-d)                                       # Emit debugging messages
    --default(-D)                                     # Reset all options to their default values
    --warnings[=]: string@none                        # Enable warnings from groff
    (
        --whatis(-f)                                  # Equivalent to whatis
        | --where(-w)                                 # Print the location of the man pages
        | --path                                      # Same as --where
        | --location                                  # Same as --where
        | --where-cat(-W)                             # Print the location of the cat files
        | --location-cat                              # Same as --where-cat
    )?
    --catman(-c)                                      # Used by catman to reformat out of date cat pages
    --recode(-R): string@none                         # Output the page source encoded in this encoding
    --locale(-L): string@none                         # Define the locale for this man search
    --systems(-m): list<string@none>                  # Use manual pages from other systems
    --manpath(-M): string@none                        # Set the search path for manual pages
    --sections(-S): man-section-list                  # Colon-separated list of sections to search
    -s: man-section-list                              # Same as --sections
    --extension(-e): string@none                      # Limit the search to this extension type
    (
        --ignore-case(-i)                             # Look for pages case-insensitively (default)
        | --match-case(-I)                            # Look for pages case-sensitively
    )?
    --all(-a)                                         # Find all matching manual pages
    --update(-u)                                      # Force a cache consistency check
    --no-subpages                                     # Don't try subpages (`man foo bar` => `man foo-bar`)
    --pager(-P): string@command                       # Use this program to display output
    --prompt(-r): string@none                         # Provide the less pager with a prompt
    --ascii(-7)                                       # Display ASCII translation of certain latin1 chars
    --encoding(-E): string@none                       # Use this output encoding
    --no-hyphenation                                  # Turn off hyphenation
    --no-justification                                # Turn off justification
    --preprocessor(-p): string@$man_preprocessors     # Preprocessors to run, as letters
    --troff(-t)                                       # Use groff to format pages
    --troff-device(-T)[=]: string@[ascii latin1 utf8 ps pdf html dvi lj4 X75 X100]  # Use groff with this device
    --html(-H)[=]: string@command                     # Display HTML output with this browser
    --gxditview(-X)[=]: string@[75 75-12 100 100-12]  # Display through gxditview at this resolution
    --ditroff(-Z)                                     # Use groff and force it to produce ditroff
    ...page: string@man-page-list                     # Pages to display
]

# Display pages of one section (`man 3 printf`).
export extern "man <section: int@$man_sections>" [
    ...page: string@man-page-list  # Pages of the section to display
]

# Format and display local page files.
export extern man [
    --local-file(-l)                               # Interpret the arguments as local file names
    --pager(-P): string@command                    # Use this program to display output
    --prompt(-r): string@none                      # Provide the less pager with a prompt
    --ascii(-7)                                    # Display ASCII translation of certain latin1 chars
    --encoding(-E): string@none                    # Use this output encoding
    --no-hyphenation                               # Turn off hyphenation
    --no-justification                             # Turn off justification
    --preprocessor(-p): string@$man_preprocessors  # Preprocessors to run, as letters
    --troff(-t)                                    # Use groff to format pages
    --troff-device(-T)[=]: string@[ascii latin1 utf8 ps pdf html dvi lj4 X75 X100]  # Use groff with this device
    --html(-H)[=]: string@command                  # Display HTML output with this browser
    --ditroff(-Z)                                  # Use groff and force it to produce ditroff
    ...files: path                                 # Page files to format
]

# Search the whatis index (-k) or the text of every page (-K).
export extern man [
    (
        --apropos(-k)                 # Equivalent to apropos
        | --global-apropos(-K)        # Search for text in all pages
    )
    (
        --regex                       # Keywords are regular expressions
        | --wildcard                  # Keywords are shell wildcards
    )?
    --names-only                      # Make --regex and --wildcard match page names only
    --manpath(-M): string@none        # Set the search path for manual pages
    --sections(-S): man-section-list  # Colon-separated list of sections to search
    -s: man-section-list              # Same as --sections
    (
        --ignore-case(-i)             # Search case-insensitively (default)
        | --match-case(-I)            # Search case-sensitively
    )?
    ...keywords: string@none          # Keywords or patterns to look for
]

# Print help, usage or the version.
export extern man [
    (
        --help           # Give the help list
        | --usage        # Give a short usage message
        | --version(-V)  # Print the program version
    )
]
