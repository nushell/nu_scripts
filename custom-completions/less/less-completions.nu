# Completions for less, written in the completion language.
#
# Flags follow less(1) for less 5xx/6xx. Bundled short flags (`less -iRN`) and attached values
# (`less -x4`) count for the rules: each upper/lower-case pair of opposites excludes the other.
# `--color`/`-D` reads `xcolor` (the kind of text, then a 4-bit colour pair or an 8-bit
# `fg.bg`), `--tabs`/`-x` a comma list of tab stops, and `+cmd` an initial command (`+G`).

# The kinds of text `--color` can colour.
const less_text_kinds = [
    [value description];
    [B "Binary characters"]
    [C "Control characters"]
    [E "Errors and informational messages"]
    [M "Mark letters in the status column"]
    [N "Line numbers (-N)"]
    [P "Prompts"]
    [R "The rscroll character"]
    [S "Search results"]
    [W "The highlight of -w"]
    [d "Bold text"]
    [k "Blinking text"]
    [s "Standout text"]
    [u "Underlined text"]
]

# The 4-bit colours; upper case is the brighter shade, `-` the colour of normal text.
const less_colors = [
    [value description];
    [b "Blue"] [c "Cyan"] [g "Green"] [k "Black"] [m "Magenta"] [r "Red"] [w "White"] [y "Yellow"]
    [B "Bright blue"] [C "Bright cyan"] [G "Bright green"] [K "Bright black"] [M "Bright magenta"]
    [R "Bright red"] [W "Bright white"] [Y "Bright yellow"] ["-" "Normal text colour"]
]

# Common initial commands for `+cmd`.
const less_commands = [
    [value description];
    [G "Start at the end of the file"]
    [F "Follow the file as it grows (like tail -f)"]
    ["/" "Start at the first match of a pattern"]
    [g "Start at the beginning of the file"]
]

# A `--color` value: the kind of text, `+` to keep its usual format, then the foreground and
# background as 4-bit colours (`Gk`) or 8-bit numbers (`123.45`).
type less-color = [
    string@$less_text_kinds ("+")?
    (string@$less_colors (string@$less_colors)? | int ("." int)?)?
]

# Read files interactively, allowing scrolling and search.
export extern less [
    "+<command>": string@$less_commands  # Run this command on each file opened (+G, +/pattern)
    (
        | --search-skip-screen(-a)       # Start forward searches after the last line displayed
        | --SEARCH-SKIP-SCREEN(-A)       # Start forward searches after the target line
    )?
    --buffers(-b): int                   # Number of buffers (KB) to use for each file
    --auto-buffers(-B)                   # Disable automatic buffer allocation for pipes
    --clear-screen(-c)                   # Repaint by clearing rather than scrolling
    --CLEAR-SCREEN(-C)                   # Same as --clear-screen (compatibility)
    --dumb(-d)                           # Suppress errors for a dumb terminal
    --color(-D)*: less-color             # Set the colour of a kind of text (e.g. --color=NGk)
    (
        | --quit-at-eof(-e)              # Exit the second time end-of-file is reached
        | --QUIT-AT-EOF(-E)              # Exit the first time end-of-file is reached
    )?
    --force(-f)                          # Open non-regular files
    --quit-if-one-screen(-F)             # Exit if the file fits on the first screen
    (
        | --hilite-search(-g)            # Highlight only the last match
        | --HILITE-SEARCH(-G)            # Do not highlight search matches
    )?
    --max-back-scroll(-h): int           # Maximum number of lines to scroll backward
    (
        | --ignore-case(-i)              # Ignore case unless the pattern has upper case letters
        | --IGNORE-CASE(-I)              # Ignore case in all searches
    )?
    --jump-target(-j): string@none       # Screen line (or .N fraction) for target lines
    --status-column(-J)                  # Display a status column on the left
    --lesskey-file(-k): path             # Use this lesskey file
    --quit-on-intr(-K)                   # Exit on an interrupt character
    --no-lessopen(-L)                    # Ignore $LESSOPEN
    (
        | --long-prompt(-m)              # Prompt verbosely, like more, with a percentage
        | --LONG-PROMPT(-M)              # Prompt even more verbosely
    )?
    (
        | --line-numbers(-n)             # Suppress line numbers
        | --LINE-NUMBERS(-N)             # Display a line number at the start of each line
    )?
    (
        | --log-file(-o): path           # Copy the input to this file (when it is a pipe)
        | --LOG-FILE(-O): path           # Like --log-file, overwriting without asking
    )?
    --pattern(-p): string@none           # Start at the first occurrence of this pattern
    --prompt(-P): string@none            # Customize the prompt
    (
        | --quiet(-q)                    # Ring the bell only for some errors
        | --silent                       # Same as --quiet
        | --QUIET(-Q)                    # Never ring the terminal bell
        | --SILENT                       # Same as --QUIET
    )?
    (
        | --raw-control-chars(-r)        # Output raw control characters
        | --RAW-CONTROL-CHARS(-R)        # Output ANSI colour escape sequences in raw form
    )?
    --squeeze-blank-lines(-s)            # Squeeze consecutive blank lines into one
    --chop-long-lines(-S)                # Chop long lines rather than wrapping them
    --tag(-t): string@none               # Edit the file containing this tag
    --tag-file(-T): path                 # Use this tags file
    (
        | --underline-special(-u)        # Send backspaces and carriage returns to the terminal
        | --UNDERLINE-SPECIAL(-U)        # Treat backspaces, tabs and carriage returns as control chars
    )?
    (
        | --hilite-unread(-w)            # Highlight the first new line after a forward page
        | --HILITE-UNREAD(-W)            # Highlight the first new line after any forward move
    )?
    --tabs(-x): list<int>                # Set tab stops (n,...)
    --no-init(-X)                        # Disable termcap initialization and deinitialization
    --max-forw-scroll(-y): int           # Maximum number of lines to scroll forward
    --window(-z): int                    # Scrolling window size in lines
    --quotes: string@none                # Change the file name quoting characters
    --tilde                              # Do not display tildes after end of file
    --shift: int                         # Columns to scroll on left/right arrow
    --follow-name                        # Follow a file that is renamed or replaced (with F)
    --incsearch                          # Search incrementally as the pattern is typed
    --line-num-width: int                # Minimum width of the line number field
    (
        | --mouse                        # Enable mouse input
        | --MOUSE                        # Like --mouse, with the wheel direction reversed
    )?
    --no-keypad                          # Do not send keypad initialization sequences
    --no-histdups                        # Remove duplicates from the command history
    --rscroll: string@none               # Character to mark truncated lines
    --save-marks                         # Save marks in the history file
    --status-col-width: int              # Width of the status column
    --use-backslash                      # Let backslash escape characters in option values
    --use-color                          # Enable coloured text
    --wheel-lines: int                   # Lines to scroll per mouse wheel click
    ...files: path                       # Files to read
]

# Print help or the version.
export extern less [
    (
        | --help         # Display help and exit
        | --version(-V)  # Display the version and exit
    )
]
