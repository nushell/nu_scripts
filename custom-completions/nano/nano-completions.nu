# Completions for GNU nano, written in the completion language.
#
# GNU nano 7/8, flags from `nano --help`. `--syntax` completes the syntax definitions installed (the
# `*.nanorc` files of nano's data directories), `+LINE,COLUMN` before a file jumps to a position,
# and the wrapping and bar options that contradict each other exclude each other. macOS's
# `/usr/bin/nano` is UW Pico, which takes different flags.

# nano's data directories, where its `*.nanorc` syntax definitions live.
const nano_data_dirs = [
    /usr/share/nano
    /usr/share/nano/extra
    /usr/local/share/nano
    /opt/homebrew/share/nano
    /run/current-system/sw/share/nano
]

# The syntax definitions nano can colour with, and `none`.
@refresh once
def nano-syntaxes []: nothing -> table<value: string, description: string> {
    let dirs = $nano_data_dirs | append ($nu.home-dir | path join .nix-profile/share/nano)
    let found = try {
        $dirs
        | where {|dir| $dir | path exists }
        | each {|dir| glob --no-dir ($dir | path join '*.nanorc') }
        | flatten
        | each {|file| {value: ($file | path parse | get stem), description: $file} }
    } catch { [] }
    $found | uniq-by value | sort-by value | append {value: none, description: "No colouring"}
}

# A position to open a file at: `+LINE`, `+LINE,COLUMN` (or `.`/`:` between them), `+,COLUMN`,
# or a search `+/text` (`+c/text` case-sensitive, `+r/text` as a regular expression).
type nano-position = [(int)? (("," | "." | ":") int)?] | [(string@[c r])* ("/" | "?") text]

# A small and friendly text editor.
@example "Open specific files, moving to the next file after closing the previous one" "nano <path_to_file1> <path_to_file2>"
@example "Start the editor without using configuration files" "nano -I"
@example "Open a file and position the cursor at a specific line and column" "nano +<line>,<column> <path_to_file>"
@example "Open a file and enable soft wrapping" "nano -S <path_to_file>"
@example "Open a file and indent new lines to the previous line's indentation" "nano -i <path_to_file>"
@example "Open a file and create a backup file (`path/to/file~`) on save" "nano -B <path_to_file>"
@example "Open a file in restricted mode (i.e. don't read/write to files not specified on the command-line)" "nano -R <path_to_file>"
export extern nano [
    "+<position>"*: nano-position       # Open the next file at this line, column or match
    --smarthome(-A)                     # Enable smart home key
    --backup(-B)                        # Save backups of existing files
    --backupdir(-C): directory          # Directory for saving unique backup files
    --boldtext(-D)                      # Use bold instead of reverse video text
    --tabstospaces(-E)                  # Convert typed tabs to spaces
    --multibuffer(-F --newbuffer)       # Read a file into a new buffer by default
    --locking(-G)                       # Use (vim-style) lock files
    --historylog(-H)                    # Save and reload old search/replace strings
    --ignorercfiles(-I)                 # Don't look at nanorc files
    --guidestripe(-J): int              # Show a guiding bar at this column
    --rawsequences(-K)                  # Fix numeric keypad key confusion problem
    --nonewlines(-L)                    # Don't add an automatic newline
    --trimblanks(-M)                    # Trim tail spaces when hard-wrapping
    --noconvert(-N)                     # Don't convert files from DOS/Mac format
    --bookstyle(-O)                     # Leading whitespace means a new paragraph
    --positionlog(-P)                   # Save and restore the position of the cursor
    --quotestr(-Q): string              # Regular expression to match quoting
    --restricted(-R)                    # Restrict access to the file system
    --softwrap(-S)                      # Display overlong lines on multiple rows
    --tabsize(-T): int                  # Make a tab this number of columns wide
    --quickblank(-U)                    # Wipe the status bar upon the next keystroke
    --wordbounds(-W)                    # Detect word boundaries more accurately
    --wordchars(-X): string             # Which other characters are word parts
    --syntax(-Y): string@nano-syntaxes  # Syntax definition to use for colouring
    --zap(-Z)                           # Let Bsp and Del erase a marked region
    --atblanks(-a)                      # When soft-wrapping, do it at whitespace
    (
        --breaklonglines(-b)            # Automatically hard-wrap overlong lines
        | --nowrap(-w)                  # Don't hard-wrap long lines [default]
    )?
    --constantshow(-c)                  # Constantly show the cursor position
    --rebinddelete(-d)                  # Fix Backspace/Delete confusion problem
    --emptyline(-e)                     # Keep the line below the title bar empty
    --rcfile(-f): path                  # Use only this file for configuring nano
    --showcursor(-g)                    # Show the cursor in the file browser and help text
    --autoindent(-i)                    # Automatically indent new lines
    --jumpyscrolling(-j)                # Scroll per half-screen, not per line
    --cutfromcursor(-k)                 # Cut from the cursor to the end of the line
    --linenumbers(-l)                   # Show line numbers in front of the text
    --mouse(-m)                         # Enable the use of the mouse
    --noread(-n)                        # Do not read the file (only write it)
    --operatingdir(-o): directory       # Set the operating directory
    --preserve(-p)                      # Preserve XON (^Q) and XOFF (^S) keys
    --indicator(-q)                     # Show a position and portion indicator
    --fill(-r): int                     # Set the width for hard-wrap and justify
    --speller(-s): string               # Use this alternative spell checker program
    --saveonexit(-t)                    # Save changes on exit, don't prompt
    --unix(-u)                          # Save a file by default in Unix format
    --view(-v)                          # View mode (read-only)
    --nohelp(-x)                        # Don't show the two help lines
    --afterends(-y)                     # Make Ctrl+Right stop at word ends
    --modernbindings(-/)                # Use better-known key bindings
    --colonparsing(-@)                  # Accept 'filename:linenumber' notation
    --stateflags(-%)                    # Show some states on the title bar
    (
        --minibar(-_)                   # Show a feedback bar at the bottom
        | --zero(-0)                    # Hide all bars, use the whole terminal
    )?
    --solosidescroll(-1)                # Scroll only the current line sideways
    --magic(-!)                         # Also try magic to determine the syntax
    --whitespacedisplay                 # Show tabs and trailing spaces
    ...files: path                      # Files to edit
]

# Print help, the version or the syntaxes.
export extern nano [
    (
        --help(-h)            # Show the help text and exit
        | --version(-V)       # Print version information and exit
        | --listsyntaxes(-z)  # List the names of the available syntaxes
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
