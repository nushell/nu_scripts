# Completions for less, written in the completion language.
#
# Flags follow less(1) for less 5xx/6xx. Bundled short flags (`less -iRN`) and attached values
# (`less -x4`) count for the rules: each upper/lower-case pair of opposites excludes the other.
# `--color`/`-D` reads `xcolor` (the kind of text, then a 4-bit colour pair or an 8-bit
# `fg.bg`, then attributes), `--tabs`/`-x` a comma list of tab stops, `--header` `L[,C[,N]]`,
# and `+cmd` an initial command (`+G`).

# The kinds of text `--color` can colour.
const less_text_kinds = {
    B: "Binary characters"
    C: "Control characters"
    E: "Errors and informational messages"
    H: "Header lines and columns (--header)"
    M: "Mark letters in the status column"
    N: "Line numbers (-N)"
    P: "Prompts"
    R: "The rscroll character"
    S: "Search results"
    W: "The highlight of -w"
    d: "Bold text"
    k: "Blinking text"
    s: "Standout text"
    u: "Underlined text"
    "1": "Sub-pattern 1 of a search"
    "2": "Sub-pattern 2 of a search"
    "3": "Sub-pattern 3 of a search"
    "4": "Sub-pattern 4 of a search"
    "5": "Sub-pattern 5 of a search"
}

# The 4-bit colours; upper case is the brighter shade, `-` the colour of normal text.
const less_colors = {
    b: "Blue"
    c: "Cyan"
    g: "Green"
    k: "Black"
    m: "Magenta"
    r: "Red"
    w: "White"
    y: "Yellow"
    B: "Bright blue"
    C: "Bright cyan"
    G: "Bright green"
    K: "Bright black"
    M: "Bright magenta"
    R: "Bright red"
    W: "Bright white"
    Y: "Bright yellow"
    "-": "Normal text colour"
}

# The attributes that may follow a colour.
const less_attributes = {
    s: "Standout"
    u: "Underline"
    d: "Bold"
    l: "Blink"
}

# Common initial commands for `+cmd`.
const less_commands = {
    G: "Start at the end of the file"
    F: "Follow the file as it grows (like tail -f)"
    "/": "Start at the first match of a pattern"
    "?": "Start at the last match of a pattern"
    g: "Start at the beginning of the file"
}

# A `--color` value: the kind of text, `+` to keep its usual format, the foreground and
# background as 4-bit colours (`Gk`) or 8-bit numbers (`123.45`), then attributes (`Gku`).
type less-color = [
    string@$less_text_kinds ("+")?
    (string@$less_colors (string@$less_colors)? | int ("." int)?)?
    (string@$less_attributes)*
]

# A `--header` value: lines, columns and the first header line, each may be left out (`2`, `,4`).
type less-header = [(lines: int)? ("," (columns: int)? ("," first: int)?)?]

# Read files interactively, allowing scrolling and search.
@example "Open a file for interactive reading" "less <path_to_source_file>"
@example "Start less in follow-mode" "less +F <filename>"
@example "Disable the terminal refresh when exiting" "less -X"
@example "Don't wrap long lines" "less -S <filename>"
@example "Prints a list of all installation sources, equal to `apt-cache policy`" "less /etc/pacman.d/mirrorlist"
@example "Show a listing of all lock rules, equal to `less /etc/apt/preferences`" "less /etc/pacman.conf"
export extern less [
    "+<command>"*: string@$less_commands  # Run this command on each file opened (+G, +/pattern)
    (
        --search-skip-screen(-a)         # Start forward searches after the last line displayed
        | --SEARCH-SKIP-SCREEN(-A)       # Start forward searches after the target line
    )?
    --buffers(-b): int                   # Number of buffers (KB) to use for each file
    --auto-buffers(-B)                   # Disable automatic buffer allocation for pipes
    (
        --clear-screen(-c)               # Repaint by clearing rather than scrolling
        | --CLEAR-SCREEN(-C)             # Same as --clear-screen (compatibility)
    )?
    --dumb(-d)                           # Suppress errors for a dumb terminal
    --color(-D)*: less-color             # Set the colour of a kind of text (e.g. --color=NGk)
    (
        --quit-at-eof(-e)                # Exit the second time end-of-file is reached
        | --QUIT-AT-EOF(-E)              # Exit the first time end-of-file is reached
    )?
    --force(-f)                          # Open non-regular files
    --quit-if-one-screen(-F)             # Exit if the file fits on the first screen
    (
        --hilite-search(-g)              # Highlight only the last match
        | --HILITE-SEARCH(-G)            # Do not highlight search matches
    )?
    --max-back-scroll(-h): int           # Maximum number of lines to scroll backward
    (
        --ignore-case(-i)                # Ignore case unless the pattern has upper case letters
        | --IGNORE-CASE(-I)              # Ignore case in all searches
    )?
    --jump-target(-j): string            # Screen line (or .N fraction) for target lines
    --status-column(-J)                  # Display a status column on the left
    --lesskey-file(-k)*: path            # Use this lesskey file
    --lesskey-src: path                  # Use this lesskey source file
    --lesskey-content: string            # Use these lesskey definitions
    --quit-on-intr(-K)                   # Exit on an interrupt character
    --no-lessopen(-L)                    # Ignore $LESSOPEN
    (
        --long-prompt(-m)                # Prompt verbosely, like more, with a percentage
        | --LONG-PROMPT(-M)              # Prompt even more verbosely
    )?
    (
        --line-numbers(-n)               # Suppress line numbers
        | --LINE-NUMBERS(-N)             # Display a line number at the start of each line
    )?
    (
        --log-file(-o): path             # Copy the input to this file (when it is a pipe)
        | --LOG-FILE(-O): path           # Like --log-file, overwriting without asking
    )?
    --pattern(-p): string                # Start at the first occurrence of this pattern
    --prompt(-P)*: string                # Customize the prompt
    (
        --quiet(-q --silent)             # Ring the bell only for some errors
        | --QUIET(-Q --SILENT)           # Never ring the terminal bell
    )?
    (
        --raw-control-chars(-r)          # Output raw control characters
        | --RAW-CONTROL-CHARS(-R)        # Output ANSI colour escape sequences in raw form
    )?
    --squeeze-blank-lines(-s)            # Squeeze consecutive blank lines into one
    --chop-long-lines(-S)                # Chop long lines rather than wrapping them
    --tag(-t): string                    # Edit the file containing this tag
    --tag-file(-T): path                 # Use this tags file
    (
        --underline-special(-u)          # Send backspaces and carriage returns to the terminal
        | --UNDERLINE-SPECIAL(-U)        # Treat backspaces, tabs and carriage returns as control chars
    )?
    (
        --hilite-unread(-w)              # Highlight the first new line after a forward page
        | --HILITE-UNREAD(-W)            # Highlight the first new line after any forward move
    )?
    --tabs(-x): list<int>                # Set tab stops (n,...)
    --no-init(-X)                        # Disable termcap initialization and deinitialization
    --max-forw-scroll(-y): int           # Maximum number of lines to scroll forward
    --window(-z): int                    # Scrolling window size in lines
    '--quotes(-")': string               # Change the file name quoting characters
    --tilde(-~)                          # Do not display tildes after end of file
    --shift(-#): number                  # Columns (or .N fraction) to scroll on left/right arrow
    --follow-name                        # Follow a file that is renamed or replaced (with F)
    --incsearch                          # Search incrementally as the pattern is typed
    --line-num-width: int                # Minimum width of the line number field
    (
        --mouse                          # Enable mouse input
        | --MOUSE                        # Like --mouse, with the wheel direction reversed
    )?
    --no-keypad                          # Do not send keypad initialization sequences
    --no-histdups                        # Remove duplicates from the command history
    --rscroll: string                    # Character to mark truncated lines
    --save-marks                         # Save marks in the history file
    --status-col-width: int              # Width of the status column
    --use-backslash                      # Let backslash escape characters in option values
    --use-color                          # Enable coloured text
    --wheel-lines: int                   # Lines to scroll per mouse wheel click
    --old-bot                            # Use the old bottom of screen behaviour
    --emouse: string                     # Escape sequence that starts mouse input
    --rmouse                             # Reverse the mouse wheel direction
    --file-size                          # Find the size of each file when it is opened
    --time-file-size: int                # Milliseconds to spend finding a file's size
    --status-line                        # Highlight the whole line of a marked or status line
    --header: less-header                # Lines and columns to keep at the top and left
    --no-paste                           # Ignore pasted input after the first newline
    --form-feed                          # Stop scrolling at form feeds
    --past-eof                           # Allow scrolling past the end of the file
    --no-edit-warn(--no-warn-edit)       # Don't warn when editing a preprocessed file
    --no-number-headers                  # Don't number the header lines
    --no-search-headers                  # Don't search the header lines or columns
    --no-search-header-lines             # Don't search the header lines
    --no-search-header-columns           # Don't search the header columns
    --redraw-on-quit                     # Redraw the screen before quitting with -X
    --search-options: string             # Default search modifiers (E, F, K, N, R, W)
    --exit-follow-on-close               # Leave F mode when the input pipe is closed
    --modelines: int                     # Lines to read for vim modelines
    --no-vbell                           # Disable the visual bell
    --intr: string                       # Use this character as the interrupt character
    --wordwrap                           # Wrap long lines at spaces
    --show-preproc-errors                # Show the errors of the input preprocessor
    (
        --proc-backspace                 # Process backspaces as overstrikes
        | --PROC-BACKSPACE               # Show backspaces as control characters
    )?
    (
        --proc-tab                       # Expand tabs to spaces
        | --PROC-TAB                     # Show tabs as control characters
    )?
    (
        --proc-return                    # Delete a carriage return before a newline
        | --PROC-RETURN                  # Show carriage returns as control characters
    )?
    --match-shift: string                # Columns (or .N fraction) to show left of a match
    --cmd: string                        # Run these commands at startup
    --autosave: string                   # When to save the history file
    --hilite-target                      # Highlight the target line of a search
    --end-prompt: string                 # Prompt to show at the end of the file
    --no-underline-header                # Don't underline the header lines
    --tty: path                          # Read keyboard input from this terminal
    ...files: path                       # Files to read
]

# Print help or the version.
export extern less [
    (
        --help(-?)       # Display help and exit
        | --version(-V)  # Display the version and exit
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
