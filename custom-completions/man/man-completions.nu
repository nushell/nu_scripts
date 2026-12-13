# Completions for man, written in the completion language.
#
# man-db flags from `man --help`; most also work with BSD man. Pages come from the whatis index
# (`man -k .`), with their section and one-line description; where no index has been built they
# come from the files along the manual path. A section before the pages (`man 3 printf`, `man 3p
# open`) and `-S`/`-s` narrow them to those sections, and `-M` picks the manual path they are read
# from. `-l` reads local files instead of pages, `-k`/`-K` keywords. `man-pages` stays a
# user-facing command.
#
#   use man-completions.nu *

# The manual sections: the standard ones and the common suffixed ones.
const man_sections = {
    "1": "Executable programs or shell commands"
    "2": "System calls"
    "3": "Library calls"
    "4": "Special files (usually /dev)"
    "5": "File formats and conventions"
    "6": "Games"
    "7": "Miscellaneous"
    "8": "System administration commands"
    "9": "Kernel routines"
    "0p": "POSIX headers"
    "1p": "POSIX utilities"
    "3p": "POSIX library calls"
    "3const": "C constants"
    "3head": "C headers"
    "3type": "C types"
    "3pm": "Perl modules"
    n: "Tcl/Tk commands"
    l: "Local pages"
}

# The preprocessors `-p` can run, as letters.
const man_preprocessors = {
    e: "[n]eqn"
    p: "pic"
    t: "tbl"
    g: "grap"
    r: "refer"
    v: "vgrind"
}

# The manual pages found along `man -w`, one row each: `page` (`ls.1`), `name` (`ls`) and
# `section` (`1`). Reads only.
@example "The pages of section 8" { man-pages | where section == "8" | get name }
export def man-pages [--manpath: string]: nothing -> table<page: string, name: string, section: string> {
    let dirs = if $manpath != null { $manpath } else { try { ^man -w | str trim } catch { '' } }
    $dirs
    | split row (char esep)
    | where {|dir| $dir != '' and ($dir | path exists) }
    | each {|dir| try { glob --no-dir ($dir | path join 'man?*/*') } catch { [] } }
    | flatten
    | path basename
    | str replace --regex '\.(gz|bz2|xz|Z|zst|lz4)$' ''
    | each {|page| let p = $page | path parse; {page: $page, name: $p.stem, section: $p.extension} }
    | where section != ''
}

# A page's row, and for a suffixed section (`3p`) a second row under its number (`3`).
def expand-section-rows [name: string, sec: string, desc: string]: nothing -> list<record<value: string, section: string, description: string>> {
    let base = $sec | parse --regex '^(?<n>\d+)' | get --optional 0.n | default ''
    if $base != '' and $base != $sec {
        [
            {value: $name, section: $sec, description: $desc}
            {value: $name, section: $base, description: $desc}
        ]
    } else {
        [{value: $name, section: $sec, description: $desc}]
    }
}

# The pages of the whatis index, or of the files along the manual path when there is no index,
# that begin with the word being completed (a manual holds more pages than a completion source
# keeps): the name, its section and what the page is about. `-S`/`-s` keep those sections.
@refresh once
def man-page-list [
    token?: record          # The word being completed (`text`), handed in by completion
    --manpath(-M): string   # Set the search path for manual pages
    --sections(-S): string  # Colon-separated list of sections to search
    -s: string              # Same as --sections
]: nothing -> table<value: string, section: string, description: string> {
    let prefix = $token.text? | default ''
    let index = try {
        let args = if $manpath != null { [-M $manpath -k .] } else { [-k .] }
        let out = ^man ...$args | complete
        if $out.exit_code != 0 { [] } else { $out.stdout | lines }
    } catch { [] }
    let parsed = $index
    | parse --regex '^(?<names>.+?)\s+-\s+(?<about>.*)$'
    | each {|entry|
        $entry.names
        | split row ', '
        | parse --regex '^(?<name>\S+?)\s*\((?<section>[^)]+)\)$'
        | where name starts-with $prefix
        | each {|n| expand-section-rows $n.name ($n.section | str lowercase) $"($n.section): ($entry.about)" }
    }
    | flatten
    let rows = if ($parsed | is-not-empty) {
        $parsed | uniq-by value section
    } else {
        try {
            man-pages --manpath $manpath
            | where name starts-with $prefix
            | each {|p| expand-section-rows $p.name ($p.section | str lowercase) $"section ($p.section)" }
            | flatten
            | uniq-by value section
        } catch { [] }
    }
    let sec_filter = if $sections != null { $sections } else { $s }
    if $sec_filter != null and $sec_filter != '' {
        let allowed = $sec_filter | split row --regex '[:,]' | str trim | str lowercase | where $it != ''
        $rows | where section in $allowed
    } else {
        $rows
    }
}

# A colon or comma list of sections (`1:8`, `2,3p`).
type man-section-list = [string@$man_sections ((":" | ",") string@$man_sections)*]

# Preprocessors to run, as letters (`ept`).
type man-preproc-seq = [(string@$man_preprocessors)+]

# Options of man when it displays pages
type man-display-options = (
    --config-file(-C): path                           # Use this user configuration file
    --debug(-d)                                       # Emit debugging messages
    --default(-D)                                     # Reset all options to their default values
    --warnings[=]: list<string>                  # Enable warnings from groff
    (
        --whatis(-f)                                  # Equivalent to whatis
        | --where(-w --path --location)               # Print the location of the man pages
        | --where-cat(-W --location-cat)              # Print the location of the cat files
    )?
    --catman(-c)                                      # Used by catman to reformat out of date cat pages
    --recode(-R): string                         # Output the page source encoded in this encoding
    --locale(-L): string                         # Define the locale for this man search
    --systems(-m): list<string>                  # Use manual pages from other systems
    --manpath(-M): string                        # Set the search path for manual pages
    --sections(-S -s): man-section-list               # Colon-separated list of sections to search
    --extension(-e): string                      # Limit the search to this extension type
    (
        --ignore-case(-i)                             # Look for pages case-insensitively (default)
        | --match-case(-I)                            # Look for pages case-sensitively
    )?
    (
        --regex                                       # Keywords are regular expressions
        | --wildcard                                  # Keywords are shell wildcards
    )?
    --names-only                                      # Make --regex and --wildcard match page names only
    --all(-a)                                         # Find all matching manual pages
    --update(-u)                                      # Force a cache consistency check
    --no-subpages                                     # Don't try subpages (`man foo bar` => `man foo-bar`)
    --pager(-P): string@command                   # Use this program to display output
    --prompt(-r): string                         # Provide the less pager with a prompt
    --ascii(-7)                                       # Display ASCII translation of certain latin1 chars
    --encoding(-E): string                       # Use this output encoding
    --no-hyphenation(--nh)                            # Turn off hyphenation
    --no-justification(--nj)                          # Turn off justification
    --preprocessor(-p): man-preproc-seq               # Preprocessors to run, as letters
    --troff(-t)                                       # Use groff to format pages
    --troff-device(-T)[=]: string@[ascii latin1 utf8 ps pdf html dvi lj4 X75 X75-12 X100 X100-12]  # Use groff with this device
    --html(-H)[=]: string@command                 # Display HTML output with this browser
    --gxditview(-X)[=]: string@[75 75-12 100 100-12]  # Display through gxditview at this resolution
    --ditroff(-Z)                                     # Use groff and force it to produce ditroff
)

# Display the manual page of a command.
@global [
    --config-file --debug --default --warnings --recode --locale --systems --manpath
    --sections --extension --ignore-case --match-case --regex --wildcard --names-only
    --all --update --no-subpages --pager --prompt --ascii --encoding --no-hyphenation
    --no-justification --preprocessor --troff --troff-device --html --gxditview --ditroff
]
@example "Display the man page for a command" "man <command>"
@example "Open the man page for a command in a browser (`=browser_name` can be omitted if `$BROWSER` is set)" "man -H<browser_name> <command>"
@example "Display the man page for a command from section 7" "man 7 <command>"
@example "List all available sections for a command" "man -f <command>"
@example "Display the location of a manpage rather than the manpage itself" "man -w <command>"
@example "Display the man page using a specific locale" "man -L <locale> <command>"
@example "Search for manpages containing a search string" 'man -k "<search_string>"'
@example "Convert a man page to pdf" "man -t bash | ps2pdf - bash.pdf"
@example "View the ascii chart" "man 7 ascii"
@example "Check the existence of a keyword in all of man pages" "man -k <keyword>"
export extern man [
    ...man-display-options
    ...page: string@man-page-list.value  # Pages to display
]

# Display pages of one section (`man 3 printf`, `man 3p open`).
export extern man [
    ...man-display-options
    section: string@$man_sections  # Section of the pages
    ...page: string@man-page-list.value  # Pages of the section to display
]

# Format and display local page files.
export extern man [
    --local-file(-l)                     # Interpret the arguments as local file names
    --config-file(-C): path              # Use this user configuration file
    --debug(-d)                          # Emit debugging messages
    --default(-D)                        # Reset all options to their default values
    --warnings[=]: list<string>     # Enable warnings from groff
    --recode(-R): string            # Output the page source encoded in this encoding
    --locale(-L): string            # Define the locale for this man search
    --pager(-P): string@command      # Use this program to display output
    --prompt(-r): string            # Provide the less pager with a prompt
    --ascii(-7)                          # Display ASCII translation of certain latin1 chars
    --encoding(-E): string          # Use this output encoding
    --no-hyphenation(--nh)               # Turn off hyphenation
    --no-justification(--nj)             # Turn off justification
    --preprocessor(-p): man-preproc-seq  # Preprocessors to run, as letters
    --troff(-t)                          # Use groff to format pages
    --troff-device(-T)[=]: string@[ascii latin1 utf8 ps pdf html dvi lj4 X75 X75-12 X100 X100-12]  # Use groff with this device
    --html(-H)[=]: string@command    # Display HTML output with this browser
    --gxditview(-X)[=]: string@[75 75-12 100 100-12]  # Display through gxditview at this resolution
    --ditroff(-Z)                        # Use groff and force it to produce ditroff
    ...files: path                       # Page files to format
]

# Search the whatis index (-k) or the text of every page (-K).
export extern man [
    (
        --apropos(-k)                    # Equivalent to apropos
        | --global-apropos(-K)           # Search for text in all pages
    )
    --config-file(-C): path              # Use this user configuration file
    --debug(-d)                          # Emit debugging messages
    --default(-D)                        # Reset all options to their default values
    (
        --regex                          # Keywords are regular expressions
        | --wildcard                     # Keywords are shell wildcards
    )?
    --names-only                         # Make --regex and --wildcard match page names only
    --locale(-L): string            # Define the locale for this man search
    --systems(-m): list<string>     # Use manual pages from other systems
    --manpath(-M): string           # Set the search path for manual pages
    --sections(-S -s): man-section-list  # Colon-separated list of sections to search
    (
        --ignore-case(-i)                # Look for pages case-insensitively (default)
        | --match-case(-I)               # Look for pages case-sensitively
    )?
    ...keywords: string             # Keywords or patterns to look for
]

# Print help, usage or the version.
export extern man [
    (
        --help(-?)       # Give the help list
        | --usage        # Give a short usage message
        | --version(-V)  # Print the program version
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
