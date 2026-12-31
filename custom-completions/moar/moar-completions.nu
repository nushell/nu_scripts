# Completions for moar and moor (nice-to-use terminal pager).
# Load with `use custom-completions/moar/moar-completions.nu *`.

const MOOR_STATUSBAR = {
    inverse: "Inverted foreground/background status bar (default)"
    plain: "Plain unhighlighted status bar"
    bold: "Bold text status bar"
}

const MOOR_COLORS = {options: {case_sensitive: false}, completions: {
    auto: "Detect 16M truecolor or 256-color terminal automatically"
    "8": "8-color basic ANSI palette"
    "16": "16-color bright ANSI palette"
    "256": "256-color xterm palette"
    "16M": "24-bit truecolor RGB palette"
}}

const MOOR_UNPRINTABLE = {
    highlight: "Render unprintable characters as highlighted symbols"
    whitespace: "Render unprintable characters as plain whitespace"
}

const MOOR_MOUSEMODES = {
    auto: "Select text cleanly while supporting wheel scrolling"
    select: "Keep mouse selection handled by terminal"
    mark: "Alias for select mouse mode"
    scroll: "Capture mouse events for scrolling inside pager"
}

const MOOR_CHROMA_STYLES = {
    abap: "ABAP syntax highlighting style"
    algol: "Algol monochrome style"
    algol_nu: "Algol no-underline style"
    arduino: "Arduino IDE syntax style"
    autumn: "Warm autumn light theme"
    average: "Balanced dark syntax theme"
    "base16-snazzy": "Base16 Snazzy dark theme"
    borland: "Classic Borland IDE light theme"
    bw: "Black-and-white monochrome style"
    "catppuccin-frappe": "Catppuccin Frappe medium-dark pastel theme"
    "catppuccin-latte": "Catppuccin Latte light pastel theme"
    "catppuccin-macchiato": "Catppuccin Macchiato deep pastel theme"
    "catppuccin-mocha": "Catppuccin Mocha dark pastel theme"
    colorful: "Vibrant light syntax style"
    "doom-one": "Doom Emacs One dark theme"
    "doom-one2": "Doom Emacs One variant dark theme"
    dracula: "Dracula dark purple theme"
    emacs: "GNU Emacs light syntax style"
    evergarden: "Evergarden forest dark theme"
    friendly: "High-legibility light syntax style"
    fruity: "Fruity high-contrast dark theme"
    github: "GitHub light code theme"
    "github-dark": "GitHub dark code theme"
    gruvbox: "Gruvbox retro warm dark theme"
    "gruvbox-light": "Gruvbox retro warm light theme"
    hr_high_contrast: "HackerRank high-contrast dark theme"
    hrdark: "HackerRank dark syntax theme"
    igor: "Igor Pro light syntax style"
    lovelace: "Ada Lovelace clean light style"
    manni: "Manni soft light syntax style"
    "modus-operandi": "Modus Operandi WCAG AAA light theme"
    "modus-vivendi": "Modus Vivendi WCAG AAA dark theme"
    monokai: "Monokai classic dark theme"
    monokailight: "Monokai light variant theme"
    murphy: "Murphy light syntax style"
    native: "Native dark terminal theme (moor default dark)"
    nord: "Nord arctic bluish dark theme"
    nordic: "Nordic deep arctic dark theme"
    onedark: "Atom One Dark syntax theme"
    onesenterprise: "1C:Enterprise light syntax style"
    "paraiso-dark": "Paraiso warm dark syntax theme"
    "paraiso-light": "Paraiso warm light syntax theme"
    pastie: "Pastie clean light style"
    perldoc: "Perldoc warm light theme"
    pygments: "Default Pygments light style"
    rainbow_dash: "Rainbow Dash bright light theme"
    "rose-pine": "Rose Pine Soho dark theme"
    "rose-pine-dawn": "Rose Pine Dawn light theme"
    "rose-pine-moon": "Rose Pine Moon dark theme"
    rrt: "RRT minimal dark green theme"
    "solarized-dark": "Solarized dark precision theme"
    "solarized-dark256": "Solarized 256-color dark theme"
    "solarized-light": "Solarized light precision theme"
    swapoff: "Swapoff dark cyan/yellow theme"
    tango: "Tango desktop light palette"
    "tokyonight-day": "Tokyo Night Day light theme"
    "tokyonight-moon": "Tokyo Night Moon dark theme"
    "tokyonight-night": "Tokyo Night deep dark theme"
    "tokyonight-storm": "Tokyo Night Storm slate dark theme"
    trac: "Trac wiki light syntax style"
    vim: "Classic Vim dark syntax style"
    vs: "Visual Studio light theme"
    vulcan: "Vulcan dark charcoal theme"
    witchhazel: "Witch Hazel dark purple theme"
    xcode: "Apple Xcode light theme"
    "xcode-dark": "Apple Xcode dark theme"
}

type moor-style = string@$MOOR_CHROMA_STYLES | string

# Go stdlib `flag` options shared by `moar` and `moor` (both `-flag` and `--flag` forms)
type moor-flags = (
    "+<line>"*: int                                             # Start viewing at 1-based line number
    "+/<pattern>"*: string                                      # Start at first line matching pattern
    (
        -style: moor-style           # Chroma syntax highlighting style
        | --style: moor-style        # Chroma syntax highlighting style
    )?
    (
        -lang: string                                           # Syntax lexer name, extension, or MIME type
        | --lang: string                                        # Syntax lexer name, extension, or MIME type
    )?
    (
        -colors: string@$MOOR_COLORS                            # Highlighting color palette size
        | --colors: string@$MOOR_COLORS                         # Highlighting color palette size
    )?
    (
        -statusbar: string@$MOOR_STATUSBAR                      # Status bar visual style
        | --statusbar: string@$MOOR_STATUSBAR                   # Status bar visual style
    )?
    (
        -render-unprintable: string@$MOOR_UNPRINTABLE           # Rendering mode for unprintable chars
        | --render-unprintable: string@$MOOR_UNPRINTABLE        # Rendering mode for unprintable chars
    )?
    (
        -scroll-left-hint: string                               # Single char shown when view can scroll left
        | --scroll-left-hint: string                            # Single char shown when view can scroll left
    )?
    (
        -scroll-right-hint: string                              # Single char shown when view can scroll right
        | --scroll-right-hint: string                           # Single char shown when view can scroll right
    )?
    (
        -shift: int                                             # Horizontal scroll step (>= 1, default 16)
        | --shift: int                                          # Horizontal scroll step (>= 1, default 16)
    )?
    (
        -tab-size: int                                          # Spaces per tab stop (>= 1, default 8)
        | --tab-size: int                                       # Spaces per tab stop (>= 1, default 8)
    )?
    (
        -mousemode: string@$MOOR_MOUSEMODES                     # Mouse selection and wheel scrolling mode
        | --mousemode: string@$MOOR_MOUSEMODES                  # Mouse selection and wheel scrolling mode
    )?
    (
        -no-clear-on-exit-margin: int                           # Prompt margin lines left on exit
        | --no-clear-on-exit-margin: int                        # Prompt margin lines left on exit
    )?
    (
        -terminal-fg[=]: bool                                   # Use terminal foreground color for plain text
        | --terminal-fg[=]: bool                                # Use terminal foreground color for plain text
    )?
    (
        -no-search-line-highlight[=]: bool                      # Do not highlight whole lines with search hits
        | --no-search-line-highlight[=]: bool                   # Do not highlight whole lines with search hits
    )?
    (
        -no-linenumbers[=]: bool                                # Hide line numbers on startup
        | --no-linenumbers[=]: bool                             # Hide line numbers on startup
    )?
    (
        -no-statusbar[=]: bool                                  # Hide bottom status bar on startup
        | --no-statusbar[=]: bool                               # Hide bottom status bar on startup
    )?
    (
        -quit-if-one-screen[=]: bool                            # Do not page if text fits on one screen
        | --quit-if-one-screen[=]: bool                         # Do not page if text fits on one screen
    )?
    (
        -no-clear-on-exit[=]: bool                              # Retain displayed screen contents on exit
        | --no-clear-on-exit[=]: bool                           # Retain displayed screen contents on exit
    )?
    (
        -wrap[=]: bool                                          # Wrap long lines to terminal width
        | --wrap[=]: bool                                       # Wrap long lines to terminal width
    )?
    (
        -follow[=]: bool                                        # Follow growing end of input like tail -f
        | --follow[=]: bool                                     # Follow growing end of input like tail -f
    )?
    (
        -reformat[=]: bool                                      # Pretty-print structured inputs such as JSON
        | --reformat[=]: bool                                   # Pretty-print structured inputs such as JSON
    )?
    (
        -no-reformat[=]: bool                                   # Compatibility no-op (keep raw formatting)
        | --no-reformat[=]: bool                                # Compatibility no-op (keep raw formatting)
    )?
    (
        -debug[=]: bool                                         # Print debug log messages after exiting
        | --debug[=]: bool                                      # Print debug log messages after exiting
    )?
    (
        -trace[=]: bool                                         # Print trace log messages after exiting
        | --trace[=]: bool                                      # Print trace log messages after exiting
    )?
    (
        -version[=]: bool                                       # Print version number and exit
        | --version[=]: bool                                    # Print version number and exit
    )?
    (
        -h                                                      # Print usage help and exit
        | -help                                                 # Print usage help and exit
        | --help                                                # Print usage help and exit
    )?
)

# Terminal pager designed to just do the right thing without configuration (legacy name).
export extern moar [
    ...moor-flags
    ...files: path                                              # Files to view (compressed files supported)
]

# Terminal pager designed to just do the right thing without configuration.
export extern moor [
    ...moor-flags
    ...files: path                                              # Files to view (compressed files supported)
]
