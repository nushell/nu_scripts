# Completions for Charmbracelet `gum` (glamorous shell scripts), written in the completion language.
#
# Each component's Lip Gloss style flags (`--cursor.foreground`, …) are a shared type.
# Load with `use gum-completions.nu *`.

const GUM_BORDERS = {
    none: "No border"
    hidden: "Invisible spacing border"
    normal: "Single-line box border"
    rounded: "Rounded-corner box border"
    thick: "Heavy box-drawing border"
    double: "Double-line box border"
}

const GUM_ALIGNS = {
    left: "Align text to the left edge"
    center: "Center text horizontally"
    right: "Align text to the right edge"
    bottom: "Align text to the bottom edge"
    middle: "Center text vertically"
    top: "Align text to the top edge"
}

const GUM_SPIN_ALIGNS = {
    left: "Place spinner to the left of the title"
    right: "Place spinner to the right of the title"
}

const GUM_SPINNERS = {
    line: "Classic rotating ASCII bar (`| / - \\`)"
    dot: "Braille rotating dot spinner (default)"
    minidot: "Compact Braille dot spinner"
    jump: "Bouncing Braille dot spinner"
    pulse: "Fading block pulse spinner"
    points: "Travelling three-dot spinner"
    globe: "Rotating Earth emoji spinner"
    moon: "Waxing and waning moon phases spinner"
    monkey: "See/hear/speak-no-evil monkeys spinner"
    meter: "Filling progress bar spinner"
    hamburger: "Trigram stack spinner"
}

const GUM_FORMAT_TYPES = {
    markdown: "Render Markdown via Glamour (default)"
    template: "Evaluate Go/Termenv template expressions"
    code: "Syntax-highlight source code via Chroma"
    emoji: "Replace `:shortcode:` names with Unicode emoji"
}

const GUM_GLAMOUR_THEMES = {
    pink: "Charm pink Markdown theme (default)"
    dark: "Dark terminal Markdown theme"
    light: "Light terminal Markdown theme"
    dracula: "Dracula Markdown theme"
    "tokyo-night": "Tokyo Night Markdown theme"
    notty: "Unstyled plain text output"
    ascii: "ASCII-only Markdown decorations"
    auto: "Detect dark or light terminal background"
}

const GUM_CURSOR_MODES = {
    blink: "Blinking terminal cursor (default)"
    hide: "Hidden cursor"
    static: "Steady non-blinking cursor"
}

const GUM_LOG_LEVELS = {
    none: "Unleveled message output (default)"
    debug: "Debug diagnostic log level"
    info: "Informational log level"
    warn: "Warning log level"
    error: "Error log level"
    fatal: "Fatal error log level"
}

const GUM_LOG_FORMATTERS = {
    text: "Human-readable colored text log format (default)"
    logfmt: "Key=value logfmt structured output"
    json: "Newline-delimited JSON log objects"
}

const GUM_TIME_FORMATS = {
    ansic: "ANSIC (`Mon Jan _2 15:04:05 2006`)"
    unixdate: "UnixDate (`Mon Jan _2 15:04:05 MST 2006`)"
    rubydate: "RubyDate (`Mon Jan 02 15:04:05 -0700 2006`)"
    rfc822: "RFC822 (`02 Jan 06 15:04 MST`)"
    rfc822z: "RFC822Z (`02 Jan 06 15:04 -0700`)"
    rfc850: "RFC850 (`Monday, 02-Jan-06 15:04:05 MST`)"
    rfc1123: "RFC1123 (`Mon, 02 Jan 2006 15:04:05 MST`)"
    rfc1123z: "RFC1123Z (`Mon, 02 Jan 2006 15:04:05 -0700`)"
    rfc3339: "RFC3339 (`2006-01-02T15:04:05Z07:00`)"
    rfc3339nano: "RFC3339Nano with nanosecond precision"
    kitchen: "Kitchen 12-hour clock (`3:04PM`)"
    stamp: "Syslog timestamp (`Jan _2 15:04:05`)"
    stampmilli: "Timestamp with milliseconds (`Jan _2 15:04:05.000`)"
    stampmicro: "Timestamp with microseconds"
    stampnano: "Timestamp with nanoseconds"
    datetime: "Date and time (`2006-01-02 15:04:05`)"
    dateonly: "ISO date (`2006-01-02`)"
    timeonly: "24-hour time (`15:04:05`)"
}

# Unprefixed Lip Gloss style flags used by `gum style` and `gum pager`.
type gum-unprefixed-style = (
    --foreground: string                # Text foreground color (ANSI index or `#RRGGBB`)
    --background: string                # Text background color (ANSI index or `#RRGGBB`)
    --border: string@$GUM_BORDERS       # Box border line style
    --border-background: string         # Box border background color
    --border-foreground: string         # Box border foreground color
    --align: string@$GUM_ALIGNS         # Text alignment inside the box
    --height: int                       # Minimum block height in rows
    --width: int                        # Block wrap/pad width in columns
    --margin: string                    # Outer margin (`top right bottom left`)
    --padding: string                   # Inner padding (`top right bottom left`)
    --bold                              # Render text in bold
    --faint                             # Render text faint/dim
    --italic                            # Render text in italics
    --strikethrough                     # Render text with strikethrough
    --underline                         # Underline text
)

# Lip Gloss style options for base text area (`--base.*`).
type gum-base-style = (
    --base.foreground: string             # Foreground color for base text area
    --base.background: string             # Background color for base text area
    --base.border: string@$GUM_BORDERS    # Border style for base text area
    --base.border-background: string      # Border background color for base text area
    --base.border-foreground: string      # Border foreground color for base text area
    --base.align: string@$GUM_ALIGNS      # Text alignment for base text area
    --base.height: int                    # Height in cells for base text area
    --base.width: int                     # Width in cells for base text area
    --base.margin: string                 # Outer margin (`top right bottom left`) for base text area
    --base.padding: string                # Inner padding (`top right bottom left`) for base text area
    --base.bold                           # Render base text area in bold
    --base.faint                          # Render base text area faint/dim
    --base.italic                         # Render base text area in italics
    --base.strikethrough                  # Render base text area with strikethrough
    --base.underline                      # Underline base text area
)

# Lip Gloss style options for table border (`--border.*`).
type gum-border-style = (
    --border.foreground: string             # Foreground color for table border
    --border.background: string             # Background color for table border
    --border.border: string@$GUM_BORDERS    # Border style for table border
    --border.border-background: string      # Border background color for table border
    --border.border-foreground: string      # Border foreground color for table border
    --border.align: string@$GUM_ALIGNS      # Text alignment for table border
    --border.height: int                    # Height in cells for table border
    --border.width: int                     # Width in cells for table border
    --border.margin: string                 # Outer margin (`top right bottom left`) for table border
    --border.padding: string                # Inner padding (`top right bottom left`) for table border
    --border.bold                           # Render table border in bold
    --border.faint                          # Render table border faint/dim
    --border.italic                         # Render table border in italics
    --border.strikethrough                  # Render table border with strikethrough
    --border.underline                      # Underline table border
)

# Lip Gloss style options for table cell (`--cell.*`).
type gum-cell-style = (
    --cell.foreground: string             # Foreground color for table cell
    --cell.background: string             # Background color for table cell
    --cell.border: string@$GUM_BORDERS    # Border style for table cell
    --cell.border-background: string      # Border background color for table cell
    --cell.border-foreground: string      # Border foreground color for table cell
    --cell.align: string@$GUM_ALIGNS      # Text alignment for table cell
    --cell.height: int                    # Height in cells for table cell
    --cell.width: int                     # Width in cells for table cell
    --cell.margin: string                 # Outer margin (`top right bottom left`) for table cell
    --cell.padding: string                # Inner padding (`top right bottom left`) for table cell
    --cell.bold                           # Render table cell in bold
    --cell.faint                          # Render table cell faint/dim
    --cell.italic                         # Render table cell in italics
    --cell.strikethrough                  # Render table cell with strikethrough
    --cell.underline                      # Underline table cell
)

# Lip Gloss style options for cursor (`--cursor.*`).
type gum-cursor-style = (
    --cursor.foreground: string             # Foreground color for cursor
    --cursor.background: string             # Background color for cursor
    --cursor.border: string@$GUM_BORDERS    # Border style for cursor
    --cursor.border-background: string      # Border background color for cursor
    --cursor.border-foreground: string      # Border foreground color for cursor
    --cursor.align: string@$GUM_ALIGNS      # Text alignment for cursor
    --cursor.height: int                    # Height in cells for cursor
    --cursor.width: int                     # Width in cells for cursor
    --cursor.margin: string                 # Outer margin (`top right bottom left`) for cursor
    --cursor.padding: string                # Inner padding (`top right bottom left`) for cursor
    --cursor.bold                           # Render cursor in bold
    --cursor.faint                          # Render cursor faint/dim
    --cursor.italic                         # Render cursor in italics
    --cursor.strikethrough                  # Render cursor with strikethrough
    --cursor.underline                      # Underline cursor
)

# Lip Gloss style options for active cursor line (`--cursor-line.*`).
type gum-cursor-line-style = (
    --cursor-line.foreground: string             # Foreground color for active cursor line
    --cursor-line.background: string             # Background color for active cursor line
    --cursor-line.border: string@$GUM_BORDERS    # Border style for active cursor line
    --cursor-line.border-background: string      # Border background color for active cursor line
    --cursor-line.border-foreground: string      # Border foreground color for active cursor line
    --cursor-line.align: string@$GUM_ALIGNS      # Text alignment for active cursor line
    --cursor-line.height: int                    # Height in cells for active cursor line
    --cursor-line.width: int                     # Width in cells for active cursor line
    --cursor-line.margin: string                 # Outer margin (`top right bottom left`) for active cursor line
    --cursor-line.padding: string                # Inner padding (`top right bottom left`) for active cursor line
    --cursor-line.bold                           # Render active cursor line in bold
    --cursor-line.faint                          # Render active cursor line faint/dim
    --cursor-line.italic                         # Render active cursor line in italics
    --cursor-line.strikethrough                  # Render active cursor line with strikethrough
    --cursor-line.underline                      # Underline active cursor line
)

# Lip Gloss style options for active cursor line number (`--cursor-line-number.*`).
type gum-cursor-line-number-style = (
    --cursor-line-number.foreground: string             # Foreground color for active cursor line number
    --cursor-line-number.background: string             # Background color for active cursor line number
    --cursor-line-number.border: string@$GUM_BORDERS    # Border style for active cursor line number
    --cursor-line-number.border-background: string      # Border background color for active cursor line number
    --cursor-line-number.border-foreground: string      # Border foreground color for active cursor line number
    --cursor-line-number.align: string@$GUM_ALIGNS      # Text alignment for active cursor line number
    --cursor-line-number.height: int                    # Height in cells for active cursor line number
    --cursor-line-number.width: int                     # Width in cells for active cursor line number
    --cursor-line-number.margin: string                 # Outer margin (`top right bottom left`) for active cursor line number
    --cursor-line-number.padding: string                # Inner padding (`top right bottom left`) for active cursor line number
    --cursor-line-number.bold                           # Render active cursor line number in bold
    --cursor-line-number.faint                          # Render active cursor line number faint/dim
    --cursor-line-number.italic                         # Render active cursor line number in italics
    --cursor-line-number.strikethrough                  # Render active cursor line number with strikethrough
    --cursor-line-number.underline                      # Underline active cursor line number
)

# Lip Gloss style options for highlighted cursor item text (`--cursor-text.*`).
type gum-cursor-text-style = (
    --cursor-text.foreground: string             # Foreground color for highlighted cursor item text
    --cursor-text.background: string             # Background color for highlighted cursor item text
    --cursor-text.border: string@$GUM_BORDERS    # Border style for highlighted cursor item text
    --cursor-text.border-background: string      # Border background color for highlighted cursor item text
    --cursor-text.border-foreground: string      # Border foreground color for highlighted cursor item text
    --cursor-text.align: string@$GUM_ALIGNS      # Text alignment for highlighted cursor item text
    --cursor-text.height: int                    # Height in cells for highlighted cursor item text
    --cursor-text.width: int                     # Width in cells for highlighted cursor item text
    --cursor-text.margin: string                 # Outer margin (`top right bottom left`) for highlighted cursor item text
    --cursor-text.padding: string                # Inner padding (`top right bottom left`) for highlighted cursor item text
    --cursor-text.bold                           # Render highlighted cursor item text in bold
    --cursor-text.faint                          # Render highlighted cursor item text faint/dim
    --cursor-text.italic                         # Render highlighted cursor item text in italics
    --cursor-text.strikethrough                  # Render highlighted cursor item text with strikethrough
    --cursor-text.underline                      # Underline highlighted cursor item text
)

# Lip Gloss style options for directory entry (`--directory.*`).
type gum-directory-style = (
    --directory.foreground: string             # Foreground color for directory entry
    --directory.background: string             # Background color for directory entry
    --directory.border: string@$GUM_BORDERS    # Border style for directory entry
    --directory.border-background: string      # Border background color for directory entry
    --directory.border-foreground: string      # Border foreground color for directory entry
    --directory.align: string@$GUM_ALIGNS      # Text alignment for directory entry
    --directory.height: int                    # Height in cells for directory entry
    --directory.width: int                     # Width in cells for directory entry
    --directory.margin: string                 # Outer margin (`top right bottom left`) for directory entry
    --directory.padding: string                # Inner padding (`top right bottom left`) for directory entry
    --directory.bold                           # Render directory entry in bold
    --directory.faint                          # Render directory entry faint/dim
    --directory.italic                         # Render directory entry in italics
    --directory.strikethrough                  # Render directory entry with strikethrough
    --directory.underline                      # Underline directory entry
)

# Lip Gloss style options for end-of-buffer tilde (`--end-of-buffer.*`).
type gum-end-of-buffer-style = (
    --end-of-buffer.foreground: string             # Foreground color for end-of-buffer tilde
    --end-of-buffer.background: string             # Background color for end-of-buffer tilde
    --end-of-buffer.border: string@$GUM_BORDERS    # Border style for end-of-buffer tilde
    --end-of-buffer.border-background: string      # Border background color for end-of-buffer tilde
    --end-of-buffer.border-foreground: string      # Border foreground color for end-of-buffer tilde
    --end-of-buffer.align: string@$GUM_ALIGNS      # Text alignment for end-of-buffer tilde
    --end-of-buffer.height: int                    # Height in cells for end-of-buffer tilde
    --end-of-buffer.width: int                     # Width in cells for end-of-buffer tilde
    --end-of-buffer.margin: string                 # Outer margin (`top right bottom left`) for end-of-buffer tilde
    --end-of-buffer.padding: string                # Inner padding (`top right bottom left`) for end-of-buffer tilde
    --end-of-buffer.bold                           # Render end-of-buffer tilde in bold
    --end-of-buffer.faint                          # Render end-of-buffer tilde faint/dim
    --end-of-buffer.italic                         # Render end-of-buffer tilde in italics
    --end-of-buffer.strikethrough                  # Render end-of-buffer tilde with strikethrough
    --end-of-buffer.underline                      # Underline end-of-buffer tilde
)

# Lip Gloss style options for file entry (`--file.*`).
type gum-file-style = (
    --file.foreground: string             # Foreground color for file entry
    --file.background: string             # Background color for file entry
    --file.border: string@$GUM_BORDERS    # Border style for file entry
    --file.border-background: string      # Border background color for file entry
    --file.border-foreground: string      # Border foreground color for file entry
    --file.align: string@$GUM_ALIGNS      # Text alignment for file entry
    --file.height: int                    # Height in cells for file entry
    --file.width: int                     # Width in cells for file entry
    --file.margin: string                 # Outer margin (`top right bottom left`) for file entry
    --file.padding: string                # Inner padding (`top right bottom left`) for file entry
    --file.bold                           # Render file entry in bold
    --file.faint                          # Render file entry faint/dim
    --file.italic                         # Render file entry in italics
    --file.strikethrough                  # Render file entry with strikethrough
    --file.underline                      # Underline file entry
)

# Lip Gloss style options for file size column (`--file-size.*`).
type gum-file-size-style = (
    --file-size.foreground: string             # Foreground color for file size column
    --file-size.background: string             # Background color for file size column
    --file-size.border: string@$GUM_BORDERS    # Border style for file size column
    --file-size.border-background: string      # Border background color for file size column
    --file-size.border-foreground: string      # Border foreground color for file size column
    --file-size.align: string@$GUM_ALIGNS      # Text alignment for file size column
    --file-size.height: int                    # Height in cells for file size column
    --file-size.width: int                     # Width in cells for file size column
    --file-size.margin: string                 # Outer margin (`top right bottom left`) for file size column
    --file-size.padding: string                # Inner padding (`top right bottom left`) for file size column
    --file-size.bold                           # Render file size column in bold
    --file-size.faint                          # Render file size column faint/dim
    --file-size.italic                         # Render file size column in italics
    --file-size.strikethrough                  # Render file size column with strikethrough
    --file-size.underline                      # Underline file size column
)

# Lip Gloss style options for header (`--header.*`).
type gum-header-style = (
    --header.foreground: string             # Foreground color for header
    --header.background: string             # Background color for header
    --header.border: string@$GUM_BORDERS    # Border style for header
    --header.border-background: string      # Border background color for header
    --header.border-foreground: string      # Border foreground color for header
    --header.align: string@$GUM_ALIGNS      # Text alignment for header
    --header.height: int                    # Height in cells for header
    --header.width: int                     # Width in cells for header
    --header.margin: string                 # Outer margin (`top right bottom left`) for header
    --header.padding: string                # Inner padding (`top right bottom left`) for header
    --header.bold                           # Render header in bold
    --header.faint                          # Render header faint/dim
    --header.italic                         # Render header in italics
    --header.strikethrough                  # Render header with strikethrough
    --header.underline                      # Underline header
)

# Lip Gloss style options for help bar (`--help.*`).
type gum-help-style = (
    --help.foreground: string             # Foreground color for help bar
    --help.background: string             # Background color for help bar
    --help.border: string@$GUM_BORDERS    # Border style for help bar
    --help.border-background: string      # Border background color for help bar
    --help.border-foreground: string      # Border foreground color for help bar
    --help.align: string@$GUM_ALIGNS      # Text alignment for help bar
    --help.height: int                    # Height in cells for help bar
    --help.width: int                     # Width in cells for help bar
    --help.margin: string                 # Outer margin (`top right bottom left`) for help bar
    --help.padding: string                # Inner padding (`top right bottom left`) for help bar
    --help.bold                           # Render help bar in bold
    --help.faint                          # Render help bar faint/dim
    --help.italic                         # Render help bar in italics
    --help.strikethrough                  # Render help bar with strikethrough
    --help.underline                      # Underline help bar
)

# Lip Gloss style options for selection indicator (`--indicator.*`).
type gum-indicator-style = (
    --indicator.foreground: string             # Foreground color for selection indicator
    --indicator.background: string             # Background color for selection indicator
    --indicator.border: string@$GUM_BORDERS    # Border style for selection indicator
    --indicator.border-background: string      # Border background color for selection indicator
    --indicator.border-foreground: string      # Border foreground color for selection indicator
    --indicator.align: string@$GUM_ALIGNS      # Text alignment for selection indicator
    --indicator.height: int                    # Height in cells for selection indicator
    --indicator.width: int                     # Width in cells for selection indicator
    --indicator.margin: string                 # Outer margin (`top right bottom left`) for selection indicator
    --indicator.padding: string                # Inner padding (`top right bottom left`) for selection indicator
    --indicator.bold                           # Render selection indicator in bold
    --indicator.faint                          # Render selection indicator faint/dim
    --indicator.italic                         # Render selection indicator in italics
    --indicator.strikethrough                  # Render selection indicator with strikethrough
    --indicator.underline                      # Underline selection indicator
)

# Lip Gloss style options for list item (`--item.*`).
type gum-item-style = (
    --item.foreground: string             # Foreground color for list item
    --item.background: string             # Background color for list item
    --item.border: string@$GUM_BORDERS    # Border style for list item
    --item.border-background: string      # Border background color for list item
    --item.border-foreground: string      # Border foreground color for list item
    --item.align: string@$GUM_ALIGNS      # Text alignment for list item
    --item.height: int                    # Height in cells for list item
    --item.width: int                     # Width in cells for list item
    --item.margin: string                 # Outer margin (`top right bottom left`) for list item
    --item.padding: string                # Inner padding (`top right bottom left`) for list item
    --item.bold                           # Render list item in bold
    --item.faint                          # Render list item faint/dim
    --item.italic                         # Render list item in italics
    --item.strikethrough                  # Render list item with strikethrough
    --item.underline                      # Underline list item
)

# Lip Gloss style options for structured log key (`--key.*`).
type gum-key-style = (
    --key.foreground: string             # Foreground color for structured log key
    --key.background: string             # Background color for structured log key
    --key.border: string@$GUM_BORDERS    # Border style for structured log key
    --key.border-background: string      # Border background color for structured log key
    --key.border-foreground: string      # Border foreground color for structured log key
    --key.align: string@$GUM_ALIGNS      # Text alignment for structured log key
    --key.height: int                    # Height in cells for structured log key
    --key.width: int                     # Width in cells for structured log key
    --key.margin: string                 # Outer margin (`top right bottom left`) for structured log key
    --key.padding: string                # Inner padding (`top right bottom left`) for structured log key
    --key.bold                           # Render structured log key in bold
    --key.faint                          # Render structured log key faint/dim
    --key.italic                         # Render structured log key in italics
    --key.strikethrough                  # Render structured log key with strikethrough
    --key.underline                      # Underline structured log key
)

# Lip Gloss style options for log level badge (`--level.*`).
type gum-level-style = (
    --level.foreground: string             # Foreground color for log level badge
    --level.background: string             # Background color for log level badge
    --level.border: string@$GUM_BORDERS    # Border style for log level badge
    --level.border-background: string      # Border background color for log level badge
    --level.border-foreground: string      # Border foreground color for log level badge
    --level.align: string@$GUM_ALIGNS      # Text alignment for log level badge
    --level.height: int                    # Height in cells for log level badge
    --level.width: int                     # Width in cells for log level badge
    --level.margin: string                 # Outer margin (`top right bottom left`) for log level badge
    --level.padding: string                # Inner padding (`top right bottom left`) for log level badge
    --level.bold                           # Render log level badge in bold
    --level.faint                          # Render log level badge faint/dim
    --level.italic                         # Render log level badge in italics
    --level.strikethrough                  # Render log level badge with strikethrough
    --level.underline                      # Underline log level badge
)

# Lip Gloss style options for line number gutter (`--line-number.*`).
type gum-line-number-style = (
    --line-number.foreground: string             # Foreground color for line number gutter
    --line-number.background: string             # Background color for line number gutter
    --line-number.border: string@$GUM_BORDERS    # Border style for line number gutter
    --line-number.border-background: string      # Border background color for line number gutter
    --line-number.border-foreground: string      # Border foreground color for line number gutter
    --line-number.align: string@$GUM_ALIGNS      # Text alignment for line number gutter
    --line-number.height: int                    # Height in cells for line number gutter
    --line-number.width: int                     # Width in cells for line number gutter
    --line-number.margin: string                 # Outer margin (`top right bottom left`) for line number gutter
    --line-number.padding: string                # Inner padding (`top right bottom left`) for line number gutter
    --line-number.bold                           # Render line number gutter in bold
    --line-number.faint                          # Render line number gutter faint/dim
    --line-number.italic                         # Render line number gutter in italics
    --line-number.strikethrough                  # Render line number gutter with strikethrough
    --line-number.underline                      # Underline line number gutter
)

# Lip Gloss style options for fuzzy match highlight (`--match.*`).
type gum-match-style = (
    --match.foreground: string             # Foreground color for fuzzy match highlight
    --match.background: string             # Background color for fuzzy match highlight
    --match.border: string@$GUM_BORDERS    # Border style for fuzzy match highlight
    --match.border-background: string      # Border background color for fuzzy match highlight
    --match.border-foreground: string      # Border foreground color for fuzzy match highlight
    --match.align: string@$GUM_ALIGNS      # Text alignment for fuzzy match highlight
    --match.height: int                    # Height in cells for fuzzy match highlight
    --match.width: int                     # Width in cells for fuzzy match highlight
    --match.margin: string                 # Outer margin (`top right bottom left`) for fuzzy match highlight
    --match.padding: string                # Inner padding (`top right bottom left`) for fuzzy match highlight
    --match.bold                           # Render fuzzy match highlight in bold
    --match.faint                          # Render fuzzy match highlight faint/dim
    --match.italic                         # Render fuzzy match highlight in italics
    --match.strikethrough                  # Render fuzzy match highlight with strikethrough
    --match.underline                      # Underline fuzzy match highlight
)

# Lip Gloss style options for active search match (`--match-highlight.*`).
type gum-match-highlight-style = (
    --match-highlight.foreground: string             # Foreground color for active search match
    --match-highlight.background: string             # Background color for active search match
    --match-highlight.border: string@$GUM_BORDERS    # Border style for active search match
    --match-highlight.border-background: string      # Border background color for active search match
    --match-highlight.border-foreground: string      # Border foreground color for active search match
    --match-highlight.align: string@$GUM_ALIGNS      # Text alignment for active search match
    --match-highlight.height: int                    # Height in cells for active search match
    --match-highlight.width: int                     # Width in cells for active search match
    --match-highlight.margin: string                 # Outer margin (`top right bottom left`) for active search match
    --match-highlight.padding: string                # Inner padding (`top right bottom left`) for active search match
    --match-highlight.bold                           # Render active search match in bold
    --match-highlight.faint                          # Render active search match faint/dim
    --match-highlight.italic                         # Render active search match in italics
    --match-highlight.strikethrough                  # Render active search match with strikethrough
    --match-highlight.underline                      # Underline active search match
)

# Lip Gloss style options for log message (`--message.*`).
type gum-message-style = (
    --message.foreground: string             # Foreground color for log message
    --message.background: string             # Background color for log message
    --message.border: string@$GUM_BORDERS    # Border style for log message
    --message.border-background: string      # Border background color for log message
    --message.border-foreground: string      # Border foreground color for log message
    --message.align: string@$GUM_ALIGNS      # Text alignment for log message
    --message.height: int                    # Height in cells for log message
    --message.width: int                     # Width in cells for log message
    --message.margin: string                 # Outer margin (`top right bottom left`) for log message
    --message.padding: string                # Inner padding (`top right bottom left`) for log message
    --message.bold                           # Render log message in bold
    --message.faint                          # Render log message faint/dim
    --message.italic                         # Render log message in italics
    --message.strikethrough                  # Render log message with strikethrough
    --message.underline                      # Underline log message
)

# Lip Gloss style options for file permissions column (`--permissions.*`).
type gum-permissions-style = (
    --permissions.foreground: string             # Foreground color for file permissions column
    --permissions.background: string             # Background color for file permissions column
    --permissions.border: string@$GUM_BORDERS    # Border style for file permissions column
    --permissions.border-background: string      # Border background color for file permissions column
    --permissions.border-foreground: string      # Border foreground color for file permissions column
    --permissions.align: string@$GUM_ALIGNS      # Text alignment for file permissions column
    --permissions.height: int                    # Height in cells for file permissions column
    --permissions.width: int                     # Width in cells for file permissions column
    --permissions.margin: string                 # Outer margin (`top right bottom left`) for file permissions column
    --permissions.padding: string                # Inner padding (`top right bottom left`) for file permissions column
    --permissions.bold                           # Render file permissions column in bold
    --permissions.faint                          # Render file permissions column faint/dim
    --permissions.italic                         # Render file permissions column in italics
    --permissions.strikethrough                  # Render file permissions column with strikethrough
    --permissions.underline                      # Underline file permissions column
)

# Lip Gloss style options for placeholder text (`--placeholder.*`).
type gum-placeholder-style = (
    --placeholder.foreground: string             # Foreground color for placeholder text
    --placeholder.background: string             # Background color for placeholder text
    --placeholder.border: string@$GUM_BORDERS    # Border style for placeholder text
    --placeholder.border-background: string      # Border background color for placeholder text
    --placeholder.border-foreground: string      # Border foreground color for placeholder text
    --placeholder.align: string@$GUM_ALIGNS      # Text alignment for placeholder text
    --placeholder.height: int                    # Height in cells for placeholder text
    --placeholder.width: int                     # Width in cells for placeholder text
    --placeholder.margin: string                 # Outer margin (`top right bottom left`) for placeholder text
    --placeholder.padding: string                # Inner padding (`top right bottom left`) for placeholder text
    --placeholder.bold                           # Render placeholder text in bold
    --placeholder.faint                          # Render placeholder text faint/dim
    --placeholder.italic                         # Render placeholder text in italics
    --placeholder.strikethrough                  # Render placeholder text with strikethrough
    --placeholder.underline                      # Underline placeholder text
)

# Lip Gloss style options for log prefix (`--prefix.*`).
type gum-prefix-style = (
    --prefix.foreground: string             # Foreground color for log prefix
    --prefix.background: string             # Background color for log prefix
    --prefix.border: string@$GUM_BORDERS    # Border style for log prefix
    --prefix.border-background: string      # Border background color for log prefix
    --prefix.border-foreground: string      # Border foreground color for log prefix
    --prefix.align: string@$GUM_ALIGNS      # Text alignment for log prefix
    --prefix.height: int                    # Height in cells for log prefix
    --prefix.width: int                     # Width in cells for log prefix
    --prefix.margin: string                 # Outer margin (`top right bottom left`) for log prefix
    --prefix.padding: string                # Inner padding (`top right bottom left`) for log prefix
    --prefix.bold                           # Render log prefix in bold
    --prefix.faint                          # Render log prefix faint/dim
    --prefix.italic                         # Render log prefix in italics
    --prefix.strikethrough                  # Render log prefix with strikethrough
    --prefix.underline                      # Underline log prefix
)

# Lip Gloss style options for prompt (`--prompt.*`).
type gum-prompt-style = (
    --prompt.foreground: string             # Foreground color for prompt
    --prompt.background: string             # Background color for prompt
    --prompt.border: string@$GUM_BORDERS    # Border style for prompt
    --prompt.border-background: string      # Border background color for prompt
    --prompt.border-foreground: string      # Border foreground color for prompt
    --prompt.align: string@$GUM_ALIGNS      # Text alignment for prompt
    --prompt.height: int                    # Height in cells for prompt
    --prompt.width: int                     # Width in cells for prompt
    --prompt.margin: string                 # Outer margin (`top right bottom left`) for prompt
    --prompt.padding: string                # Inner padding (`top right bottom left`) for prompt
    --prompt.bold                           # Render prompt in bold
    --prompt.faint                          # Render prompt faint/dim
    --prompt.italic                         # Render prompt in italics
    --prompt.strikethrough                  # Render prompt with strikethrough
    --prompt.underline                      # Underline prompt
)

# Lip Gloss style options for selected item (`--selected.*`).
type gum-selected-style = (
    --selected.foreground: string             # Foreground color for selected item
    --selected.background: string             # Background color for selected item
    --selected.border: string@$GUM_BORDERS    # Border style for selected item
    --selected.border-background: string      # Border background color for selected item
    --selected.border-foreground: string      # Border foreground color for selected item
    --selected.align: string@$GUM_ALIGNS      # Text alignment for selected item
    --selected.height: int                    # Height in cells for selected item
    --selected.width: int                     # Width in cells for selected item
    --selected.margin: string                 # Outer margin (`top right bottom left`) for selected item
    --selected.padding: string                # Inner padding (`top right bottom left`) for selected item
    --selected.bold                           # Render selected item in bold
    --selected.faint                          # Render selected item faint/dim
    --selected.italic                         # Render selected item in italics
    --selected.strikethrough                  # Render selected item with strikethrough
    --selected.underline                      # Underline selected item
)

# Lip Gloss style options for selected item prefix (`--selected-indicator.*`).
type gum-selected-indicator-style = (
    --selected-indicator.foreground: string             # Foreground color for selected item prefix
    --selected-indicator.background: string             # Background color for selected item prefix
    --selected-indicator.border: string@$GUM_BORDERS    # Border style for selected item prefix
    --selected-indicator.border-background: string      # Border background color for selected item prefix
    --selected-indicator.border-foreground: string      # Border foreground color for selected item prefix
    --selected-indicator.align: string@$GUM_ALIGNS      # Text alignment for selected item prefix
    --selected-indicator.height: int                    # Height in cells for selected item prefix
    --selected-indicator.width: int                     # Width in cells for selected item prefix
    --selected-indicator.margin: string                 # Outer margin (`top right bottom left`) for selected item prefix
    --selected-indicator.padding: string                # Inner padding (`top right bottom left`) for selected item prefix
    --selected-indicator.bold                           # Render selected item prefix in bold
    --selected-indicator.faint                          # Render selected item prefix faint/dim
    --selected-indicator.italic                         # Render selected item prefix in italics
    --selected-indicator.strikethrough                  # Render selected item prefix with strikethrough
    --selected-indicator.underline                      # Underline selected item prefix
)

# Lip Gloss style options for key/value separator (`--separator.*`).
type gum-separator-style = (
    --separator.foreground: string             # Foreground color for key/value separator
    --separator.background: string             # Background color for key/value separator
    --separator.border: string@$GUM_BORDERS    # Border style for key/value separator
    --separator.border-background: string      # Border background color for key/value separator
    --separator.border-foreground: string      # Border foreground color for key/value separator
    --separator.align: string@$GUM_ALIGNS      # Text alignment for key/value separator
    --separator.height: int                    # Height in cells for key/value separator
    --separator.width: int                     # Width in cells for key/value separator
    --separator.margin: string                 # Outer margin (`top right bottom left`) for key/value separator
    --separator.padding: string                # Inner padding (`top right bottom left`) for key/value separator
    --separator.bold                           # Render key/value separator in bold
    --separator.faint                          # Render key/value separator faint/dim
    --separator.italic                         # Render key/value separator in italics
    --separator.strikethrough                  # Render key/value separator with strikethrough
    --separator.underline                      # Underline key/value separator
)

# Lip Gloss style options for spinner (`--spinner.*`).
type gum-spinner-style = (
    --spinner.foreground: string             # Foreground color for spinner
    --spinner.background: string             # Background color for spinner
    --spinner.border: string@$GUM_BORDERS    # Border style for spinner
    --spinner.border-background: string      # Border background color for spinner
    --spinner.border-foreground: string      # Border foreground color for spinner
    --spinner.align: string@$GUM_ALIGNS      # Text alignment for spinner
    --spinner.height: int                    # Height in cells for spinner
    --spinner.width: int                     # Width in cells for spinner
    --spinner.margin: string                 # Outer margin (`top right bottom left`) for spinner
    --spinner.padding: string                # Inner padding (`top right bottom left`) for spinner
    --spinner.bold                           # Render spinner in bold
    --spinner.faint                          # Render spinner faint/dim
    --spinner.italic                         # Render spinner in italics
    --spinner.strikethrough                  # Render spinner with strikethrough
    --spinner.underline                      # Underline spinner
)

# Lip Gloss style options for symlink entry (`--symlink.*`).
type gum-symlink-style = (
    --symlink.foreground: string             # Foreground color for symlink entry
    --symlink.background: string             # Background color for symlink entry
    --symlink.border: string@$GUM_BORDERS    # Border style for symlink entry
    --symlink.border-background: string      # Border background color for symlink entry
    --symlink.border-foreground: string      # Border foreground color for symlink entry
    --symlink.align: string@$GUM_ALIGNS      # Text alignment for symlink entry
    --symlink.height: int                    # Height in cells for symlink entry
    --symlink.width: int                     # Width in cells for symlink entry
    --symlink.margin: string                 # Outer margin (`top right bottom left`) for symlink entry
    --symlink.padding: string                # Inner padding (`top right bottom left`) for symlink entry
    --symlink.bold                           # Render symlink entry in bold
    --symlink.faint                          # Render symlink entry faint/dim
    --symlink.italic                         # Render symlink entry in italics
    --symlink.strikethrough                  # Render symlink entry with strikethrough
    --symlink.underline                      # Underline symlink entry
)

# Lip Gloss style options for normal item text (`--text.*`).
type gum-text-style = (
    --text.foreground: string             # Foreground color for normal item text
    --text.background: string             # Background color for normal item text
    --text.border: string@$GUM_BORDERS    # Border style for normal item text
    --text.border-background: string      # Border background color for normal item text
    --text.border-foreground: string      # Border foreground color for normal item text
    --text.align: string@$GUM_ALIGNS      # Text alignment for normal item text
    --text.height: int                    # Height in cells for normal item text
    --text.width: int                     # Width in cells for normal item text
    --text.margin: string                 # Outer margin (`top right bottom left`) for normal item text
    --text.padding: string                # Inner padding (`top right bottom left`) for normal item text
    --text.bold                           # Render normal item text in bold
    --text.faint                          # Render normal item text faint/dim
    --text.italic                         # Render normal item text in italics
    --text.strikethrough                  # Render normal item text with strikethrough
    --text.underline                      # Underline normal item text
)

# Lip Gloss style options for log timestamp (`--time.*`).
type gum-time-style = (
    --time.foreground: string             # Foreground color for log timestamp
    --time.background: string             # Background color for log timestamp
    --time.border: string@$GUM_BORDERS    # Border style for log timestamp
    --time.border-background: string      # Border background color for log timestamp
    --time.border-foreground: string      # Border foreground color for log timestamp
    --time.align: string@$GUM_ALIGNS      # Text alignment for log timestamp
    --time.height: int                    # Height in cells for log timestamp
    --time.width: int                     # Width in cells for log timestamp
    --time.margin: string                 # Outer margin (`top right bottom left`) for log timestamp
    --time.padding: string                # Inner padding (`top right bottom left`) for log timestamp
    --time.bold                           # Render log timestamp in bold
    --time.faint                          # Render log timestamp faint/dim
    --time.italic                         # Render log timestamp in italics
    --time.strikethrough                  # Render log timestamp with strikethrough
    --time.underline                      # Underline log timestamp
)

# Lip Gloss style options for spinner title (`--title.*`).
type gum-title-style = (
    --title.foreground: string             # Foreground color for spinner title
    --title.background: string             # Background color for spinner title
    --title.border: string@$GUM_BORDERS    # Border style for spinner title
    --title.border-background: string      # Border background color for spinner title
    --title.border-foreground: string      # Border foreground color for spinner title
    --title.align: string@$GUM_ALIGNS      # Text alignment for spinner title
    --title.height: int                    # Height in cells for spinner title
    --title.width: int                     # Width in cells for spinner title
    --title.margin: string                 # Outer margin (`top right bottom left`) for spinner title
    --title.padding: string                # Inner padding (`top right bottom left`) for spinner title
    --title.bold                           # Render spinner title in bold
    --title.faint                          # Render spinner title faint/dim
    --title.italic                         # Render spinner title in italics
    --title.strikethrough                  # Render spinner title with strikethrough
    --title.underline                      # Underline spinner title
)

# Lip Gloss style options for unselected button (`--unselected.*`).
type gum-unselected-style = (
    --unselected.foreground: string             # Foreground color for unselected button
    --unselected.background: string             # Background color for unselected button
    --unselected.border: string@$GUM_BORDERS    # Border style for unselected button
    --unselected.border-background: string      # Border background color for unselected button
    --unselected.border-foreground: string      # Border foreground color for unselected button
    --unselected.align: string@$GUM_ALIGNS      # Text alignment for unselected button
    --unselected.height: int                    # Height in cells for unselected button
    --unselected.width: int                     # Width in cells for unselected button
    --unselected.margin: string                 # Outer margin (`top right bottom left`) for unselected button
    --unselected.padding: string                # Inner padding (`top right bottom left`) for unselected button
    --unselected.bold                           # Render unselected button in bold
    --unselected.faint                          # Render unselected button faint/dim
    --unselected.italic                         # Render unselected button in italics
    --unselected.strikethrough                  # Render unselected button with strikethrough
    --unselected.underline                      # Underline unselected button
)

# Lip Gloss style options for unselected item prefix (`--unselected-prefix.*`).
type gum-unselected-prefix-style = (
    --unselected-prefix.foreground: string             # Foreground color for unselected item prefix
    --unselected-prefix.background: string             # Background color for unselected item prefix
    --unselected-prefix.border: string@$GUM_BORDERS    # Border style for unselected item prefix
    --unselected-prefix.border-background: string      # Border background color for unselected item prefix
    --unselected-prefix.border-foreground: string      # Border foreground color for unselected item prefix
    --unselected-prefix.align: string@$GUM_ALIGNS      # Text alignment for unselected item prefix
    --unselected-prefix.height: int                    # Height in cells for unselected item prefix
    --unselected-prefix.width: int                     # Width in cells for unselected item prefix
    --unselected-prefix.margin: string                 # Outer margin (`top right bottom left`) for unselected item prefix
    --unselected-prefix.padding: string                # Inner padding (`top right bottom left`) for unselected item prefix
    --unselected-prefix.bold                           # Render unselected item prefix in bold
    --unselected-prefix.faint                          # Render unselected item prefix faint/dim
    --unselected-prefix.italic                         # Render unselected item prefix in italics
    --unselected-prefix.strikethrough                  # Render unselected item prefix with strikethrough
    --unselected-prefix.underline                      # Underline unselected item prefix
)

# Lip Gloss style options for structured log value (`--value.*`).
type gum-value-style = (
    --value.foreground: string             # Foreground color for structured log value
    --value.background: string             # Background color for structured log value
    --value.border: string@$GUM_BORDERS    # Border style for structured log value
    --value.border-background: string      # Border background color for structured log value
    --value.border-foreground: string      # Border foreground color for structured log value
    --value.align: string@$GUM_ALIGNS      # Text alignment for structured log value
    --value.height: int                    # Height in cells for structured log value
    --value.width: int                     # Width in cells for structured log value
    --value.margin: string                 # Outer margin (`top right bottom left`) for structured log value
    --value.padding: string                # Inner padding (`top right bottom left`) for structured log value
    --value.bold                           # Render structured log value in bold
    --value.faint                          # Render structured log value faint/dim
    --value.italic                         # Render structured log value in italics
    --value.strikethrough                  # Render structured log value with strikethrough
    --value.underline                      # Underline structured log value
)

# Shared flags for `gum spin` before the command line to execute.
type gum-spin-flags = (
    --help(-h)                              # Show context-sensitive help
    --show-output                           # Stream or print both stdout and stderr of the command
    --show-error                            # Show captured command output only if it exits non-zero
    --show-stdout                           # Show captured stdout when the command finishes
    --show-stderr                           # Show captured stderr when the command finishes
    --spinner(-s): string@$GUM_SPINNERS     # Spinner animation style
    --title: string                         # Status text displayed next to the spinner
    --align(-a): string@$GUM_SPIN_ALIGNS    # Spinner placement relative to the title
    --timeout: duration                     # Abort the command after this timeout (0s disables)
    --padding: string                       # Inner padding (`top right bottom left`)
    ...gum-spinner-style
    ...gum-title-style
)

# A tool for glamorous shell scripts.
export extern gum [
    --help(-h)                              # Show context-sensitive help
    --version(-v)                           # Print the gum version number
]

# Choose one or more options from a list of choices.
@example "Interactively pick a specific option to print to `stdout`" "gum choose <option1> <option2>"
export extern "gum choose" [
    --help(-h)                              # Show context-sensitive help
    --limit: int                            # Maximum number of options to pick (default 1)
    --no-limit                              # Allow picking an unlimited number of options
    --ordered                               # Maintain selection order instead of list order
    --height: int                           # Visible list height in rows (default 10)
    --cursor: string                        # Prefix string shown on the focused row
    --[no-]show-help                        # Show keybinding help footer
    --timeout: duration                     # Timeout before returning current selection
    --header: string                        # Header text above the list
    --cursor-prefix: string                 # Prefix on focused row in multi-select mode
    --selected-prefix: string               # Prefix on selected rows in multi-select mode
    --unselected-prefix: string             # Prefix on unselected rows in multi-select mode
    --selected*: string                     # Pre-selected options (`*` selects all)
    --select-if-one                         # Return immediately if only one option is given
    --input-delimiter: string               # Option delimiter when reading stdin
    --output-delimiter: string              # Option delimiter when writing stdout
    --label-delimiter: string               # Delimiter splitting `label:value` display pairs
    --[no-]strip-ansi                       # Strip ANSI escape sequences from stdin items
    --padding: string                       # Outer padding (`top right bottom left`)
    --[no-]quiet-empty                      # Suppress diagnostic output when no options exist
    ...gum-cursor-style
    ...gum-header-style
    ...gum-item-style
    ...gum-selected-style
    ...options: string                      # Choice items to present
]

# Ask the user to confirm an action via exit status.
@example "Open an interactive confirmation prompt and exit with either `<0>` or `<1>`" 'gum confirm "<Continue>" --default=false --affirmative "<Yes>" --negative "<No>" <echo_Yes_selected_echo_No_selected>'
export extern "gum confirm" [
    --help(-h)                              # Show context-sensitive help
    --default                               # Default selection to affirmative (true by default)
    --show-output                           # Print prompt and chosen action to stdout
    --affirmative: string                   # Label for the affirmative button (default `Yes`)
    --negative: string                      # Label for the negative button (default `No`)
    --[no-]show-help                        # Show keybinding help footer
    --timeout: duration                     # Timeout before returning current or default choice
    --padding: string                       # Outer padding (`top right bottom left`)
    ...gum-prompt-style
    ...gum-selected-style
    ...gum-unselected-style
    prompt?: string                         # Confirmation prompt text
]

# Pick a file or directory from an interactive tree browser.
export extern "gum file" [
    --help(-h)                              # Show context-sensitive help
    --cursor(-c): string                    # Cursor character next to the focused entry
    --all(-a)                               # Show hidden dotfiles
    --[no-]permissions(-p)                  # Show rwx permission column
    --[no-]size(-s)                         # Show human-readable file size column
    --file                                  # Allow selecting regular files
    --directory                             # Allow selecting directories
    --[no-]show-help                        # Show keybinding help footer
    --timeout: duration                     # Timeout before aborting without selection
    --header: string                        # Header label above the file tree
    --height: int                           # Maximum number of visible entries
    --padding: string                       # Outer padding (`top right bottom left`)
    ...gum-cursor-style
    ...gum-symlink-style
    ...gum-directory-style
    ...gum-file-style
    ...gum-permissions-style
    ...gum-selected-style
    ...gum-file-size-style
    ...gum-header-style
    path?: directory                        # Starting directory to browse
]

# Fuzzy-filter items from a list or current directory tree.
export extern "gum filter" [
    --help(-h)                              # Show context-sensitive help
    --indicator: string                     # Selection cursor indicator character
    --limit: int                            # Maximum number of items to pick (default 1)
    --no-limit                              # Allow picking an unlimited number of items
    --select-if-one                         # Return immediately if only one item exists
    --selected*: string                     # Pre-selected items (`*` selects all)
    --[no-]show-help                        # Show keybinding help footer
    --[no-]strict                           # Only return matching items (disable to allow free text)
    --selected-prefix: string               # Prefix on selected rows in multi-select mode
    --unselected-prefix: string             # Prefix on unselected rows in multi-select mode
    --header: string                        # Header label above the filter prompt
    --placeholder: string                   # Placeholder text in the search field
    --prompt: string                        # Prompt prefix before the search input
    --width: int                            # Component width in columns
    --height: int                           # Component height in rows
    --value: string                         # Initial filter query text
    --reverse                               # Render prompt at the bottom of the list
    --[no-]fuzzy                            # Enable subsequence fuzzy matching
    --[no-]fuzzy-sort                       # Rank fuzzy results by match score
    --[no-]sort                             # Deprecated alias for --[no-]fuzzy-sort
    --timeout: duration                     # Timeout before aborting filter
    --input-delimiter: string               # Item delimiter when reading stdin
    --output-delimiter: string              # Item delimiter when writing stdout
    --[no-]strip-ansi                       # Strip ANSI sequences when reading stdin
    --padding: string                       # Outer padding (`top right bottom left`)
    --[no-]quiet-empty                      # Suppress diagnostics when no items are selected
    ...gum-indicator-style
    ...gum-selected-indicator-style
    ...gum-unselected-prefix-style
    ...gum-header-style
    ...gum-text-style
    ...gum-cursor-text-style
    ...gum-match-style
    ...gum-prompt-style
    ...gum-placeholder-style
    ...options: string                      # Candidate strings to filter
]

# Format a string as Markdown, code, Go template, or emoji shortcodes.
@example "Format text to include emojis" 'gum format -t <emoji> "<smile_heart_hello>"'
export extern "gum format" [
    --help(-h)                                      # Show context-sensitive help
    --theme: string@$GUM_GLAMOUR_THEMES | string    # Glamour theme name or JSON style file path
    --language(-l): string                          # Source language for `--type code` syntax highlighting
    --[no-]strip-ansi                               # Strip ANSI sequences when reading stdin
    --type(-t): string@$GUM_FORMAT_TYPES            # Rendering engine
    ...template: string                             # Text or template strings to format
]

# Prompt the user for a single-line text input.
@example "Open an interactive prompt for the user to input a string with a specific placeholder" 'gum input --placeholder "<value>"'
export extern "gum input" [
    --help(-h)                                      # Show context-sensitive help
    --placeholder: string                           # Placeholder text when input is empty
    --prompt: string                                # Prompt prefix string
    --cursor.mode: string@$GUM_CURSOR_MODES       # Cursor display behavior (`blink`, `hide`, `static`)
    --value: string                                 # Initial pre-filled input text
    --char-limit: int                               # Maximum input character length (0 for unlimited)
    --width: int                                    # Input field width in columns (0 for terminal width)
    --password                                      # Mask typed characters for secret entry
    --[no-]show-help                                # Show keybinding help footer
    --header: string                                # Header label above the input line
    --timeout: duration                             # Timeout before aborting input
    --[no-]strip-ansi                               # Strip ANSI sequences from piped initial value
    --padding: string                               # Outer padding (`top right bottom left`)
    ...gum-prompt-style
    ...gum-placeholder-style
    ...gum-cursor-style
    ...gum-header-style
]

# Join multi-line text blocks horizontally or vertically.
@at-most-one [--horizontal --vertical]
export extern "gum join" [
    --help(-h)                              # Show context-sensitive help
    --align: string@$GUM_ALIGNS             # Alignment along the join axis
    --horizontal                            # Place text blocks side by side horizontally
    --vertical                              # Stack text blocks vertically
    ...text: string                         # Text blocks to join
]

# Log structured or formatted messages at a level.
@at-most-one [--format --structured]
export extern "gum log" [
    --help(-h)                                      # Show context-sensitive help
    --file(-o): path                                # Append log output to a file
    --format(-f)                                    # Format message with printf verbs (conflicts with --structured)
    --formatter: string@$GUM_LOG_FORMATTERS         # Output log serializer (`text`, `logfmt`, `json`)
    --level(-l): string@$GUM_LOG_LEVELS             # Log severity level
    --prefix: string                                # Component prefix printed before message
    --structured(-s)                                # Treat trailing args as alternating key/value pairs
    --time(-t): string@$GUM_TIME_FORMATS | string   # Named timestamp preset or Go reference time layout
    --min-level: string@$GUM_LOG_LEVELS             # Drop log messages below this severity level
    ...gum-level-style
    ...gum-time-style
    ...gum-prefix-style
    ...gum-message-style
    ...gum-key-style
    ...gum-value-style
    ...gum-separator-style
    ...text: string                                 # Log message text (and key/value pairs with --structured)
]

# Scroll through text or a file in an interactive viewport pager.
export extern "gum pager" [
    --help(-h)                              # Show context-sensitive help
    --show-line-numbers                     # Display line numbers in the left gutter
    --[no-]soft-wrap                        # Soft-wrap lines wider than the viewport
    --timeout: duration                     # Automatically exit pager after this duration
    ...gum-unprefixed-style
    ...gum-line-number-style
    ...gum-match-style
    ...gum-match-highlight-style
    ...gum-help-style
    content?: path                          # File or text content to view
]

# Display a terminal spinner while running a command.
@example "Show a spinner while a command is taking place with text alongside" 'gum spin -s <dot_line_minidot_jump_pulse_points_globe_moon_monkey_meter_hamburger> --title "<loading>" <command>'
export extern "gum spin" [
    ...gum-spin-flags
    ...cmd: string@command                  # External command and arguments to run
]

# Apply Lip Gloss colors, borders, alignment and spacing to text.
export extern "gum style" [
    --help(-h)                              # Show context-sensitive help
    --trim                                  # Trim leading and trailing whitespace on each line
    --[no-]strip-ansi                       # Strip ANSI sequences when reading stdin
    ...gum-unprefixed-style
    ...text: string                         # Text strings to render
]

# Render and select rows from tabular CSV/TSV data.
export extern "gum table" [
    --help(-h)                              # Show context-sensitive help
    --separator(-s): string                 # Field separator character (default `,`)
    --columns(-c)*: string                  # Explicit column header names
    --widths(-w)*: int                      # Explicit column widths in cells
    --height: int                           # Maximum table viewport height
    --print(-p)                             # Render a static non-interactive table to stdout
    --file(-f): path                        # Read tabular data from a file instead of stdin
    --border(-b): string@$GUM_BORDERS       # Table border style
    --[no-]show-help                        # Show keybinding help footer
    --[no-]hide-count                       # Hide row count in the help footer
    --lazy-quotes                           # Relax CSV quote escaping rules
    --fields-per-record: int                # Expected number of CSV fields per row
    --return-column(-r): int                # 1-based column index to output instead of full row (0 = full row)
    --timeout: duration                     # Timeout before returning current row
    --padding: string                       # Outer padding (`top right bottom left`)
    ...gum-border-style
    ...gum-cell-style
    ...gum-header-style
    ...gum-selected-style
]

# Prompt for multi-line long-form text in a textarea.
@example "Interactively prompt for multi-line text and write the input to a file" "gum write o> <path_to_file>"
export extern "gum write" [
    --help(-h)                                      # Show context-sensitive help
    --width: int                                    # Textarea width in columns (0 for terminal width)
    --height: int                                   # Textarea height in rows (default 5)
    --header: string                                # Header label above the textarea
    --placeholder: string                           # Placeholder text when empty
    --prompt: string                                # Line prompt prefix string
    --show-cursor-line                              # Highlight the active cursor line
    --show-line-numbers                             # Show line numbers in the left gutter
    --value: string                                 # Initial textarea text
    --char-limit: int                               # Maximum character limit (0 for unlimited)
    --max-lines: int                                # Maximum line count (0 for unlimited)
    --[no-]show-help                                # Show keybinding help footer
    --cursor.mode: string@$GUM_CURSOR_MODES       # Cursor display behavior (`blink`, `hide`, `static`)
    --timeout: duration                             # Timeout before returning current buffer
    --[no-]strip-ansi                               # Strip ANSI sequences from piped initial value
    --padding: string                               # Outer padding (`top right bottom left`)
    ...gum-base-style
    ...gum-cursor-line-number-style
    ...gum-cursor-line-style
    ...gum-cursor-style
    ...gum-end-of-buffer-style
    ...gum-line-number-style
    ...gum-header-style
    ...gum-placeholder-style
    ...gum-prompt-style
]

# Check whether the installed gum binary satisfies a semver constraint.
export extern "gum version-check" [
    --help(-h)                              # Show context-sensitive help
    constraint: string                      # Semantic version constraint (e.g. `~> 0.15`, `>= 0.14.0`)
]

# Generate shell completion scripts for gum.
export extern "gum completion" [
    --help(-h)                              # Show context-sensitive help
]

# Generate Bash completion script for gum.
export extern "gum completion bash" [
    --help(-h)                              # Show context-sensitive help
]

# Generate Fish completion script for gum.
export extern "gum completion fish" [
    --help(-h)                              # Show context-sensitive help
]

# Generate Zsh completion script for gum.
export extern "gum completion zsh" [
    --help(-h)                              # Show context-sensitive help
]

# Generate roff manpage for gum.
export extern "gum man" [
    --help(-h)                              # Show context-sensitive help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
