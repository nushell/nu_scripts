# Completions for sk (skim), in the completion language.

const sk_algos = {
    arinae: "Arinae typo-resistant and natural fuzzy matching algorithm (default)"
    ari: "Alias for arinae fuzzy matching algorithm"
    clangd: "Clangd keyword-completion fuzzy matching algorithm"
    fzy: "Fzy fuzzy matching algorithm"
    frizbee: "Frizbee SIMD typo-resistant fuzzy matching algorithm"
    skim_v2: "Legacy skim v2 fuzzy matching algorithm"
}

const sk_cases = {
    smart: "Case-insensitive unless query contains uppercase (default)"
    ignore: "Case-insensitive matching"
    respect: "Case-sensitive matching"
}

const sk_typos = {
    smart: "Adaptive typo limit (pattern_length / 4)"
    disabled: "Disable typo-tolerant matching"
}

const sk_schemes = {
    default: "Default scheme without tiebreak or matcher changes"
    path: "Prefer matches in final path component (last-match + pathname tiebreak)"
    history: "Prefer input stream order (index tiebreak)"
}

const sk_tiebreaks = {
    score: "Sort by fuzzy match score (higher score first)"
    "-score": "Sort by fuzzy match score reversed"
    begin: "Sort by beginning char offset of match"
    "-begin": "Sort by beginning char offset of match reversed"
    end: "Sort by ending char offset of match"
    "-end": "Sort by ending char offset of match reversed"
    length: "Sort by item byte length"
    "-length": "Sort by item byte length reversed"
    index: "Sort by ordinal position in input stream"
    "-index": "Sort by ordinal position in input stream reversed"
    pathname: "Prefer matches after last path separator"
    "-pathname": "Prefer matches before last path separator"
}

const sk_layouts = {
    default: "Display from the bottom of the screen"
    reverse: "Display from the top of the screen"
    "reverse-list": "Display from the top of the screen with prompt at bottom"
}

const sk_info_modes = {
    default: "Display info in a dedicated row above input"
    left: "Display info left-aligned in a dedicated row above input"
    right: "Display info right-aligned in a dedicated row above input"
    inline: "Display info inline on the same row as input"
    "inline-right": "Display info right-aligned on the same row as input"
    hidden: "Do not display match count info"
}

const sk_borders = {
    none: "No UI component borders (default)"
    plain: "Single-line plain box-drawing border"
    rounded: "Rounded-corner box-drawing border"
    double: "Double-line box-drawing border"
    thick: "Thick/heavy box-drawing border"
    "force-off": "Disable all borders including tmux/zellij popups"
    "light-double-dashed": "Light double-dashed box border"
    "heavy-double-dashed": "Heavy double-dashed box border"
    "light-triple-dashed": "Light triple-dashed box border"
    "heavy-triple-dashed": "Heavy triple-dashed box border"
    "light-quadruple-dashed": "Light quadruple-dashed box border"
    "heavy-quadruple-dashed": "Heavy quadruple-dashed box border"
    "quadrant-inside": "Inside-quadrant block border"
    "quadrant-outside": "Outside-quadrant block border"
}

const sk_image_protocols = {
    detect: "Auto-detect terminal image protocol at startup"
    halfblocks: "Force Unicode half-block image rendering"
}

const sk_shells = {
    bash: "Bourne Again SHell"
    elvish: "Elvish shell"
    fish: "Friendly Interactive SHell"
    nushell: "Nushell (nu)"
    "power-shell": "PowerShell"
    zsh: "Z shell"
}

const sk_log_levels = {
    off: "Disable all logging"
    error: "Log error messages only"
    warn: "Log warning and error messages"
    info: "Log informational, warning, and error messages"
    debug: "Log debug and higher-severity messages"
    trace: "Log verbose trace messages"
}

const sk_feature_flags = {
    "no-preview-pty": "Disable preview PTY allocation on Linux"
    "show-score": "Display item match score before its value"
    "show-index": "Display item index before its value"
    "single-reader": "Limit reader pipeline to a single thread"
    "single-matcher": "Limit matcher pool to a single thread"
}

const sk_popup_dirs = {
    center: "Center popup pane in tmux or zellij"
    top: "Align popup pane to top edge"
    bottom: "Align popup pane to bottom edge"
    left: "Align popup pane to left edge"
    right: "Align popup pane to right edge"
}

const sk_preview_tokens = {
    up: "Position preview pane at top"
    down: "Position preview pane at bottom"
    left: "Position preview pane on the left"
    right: "Position preview pane on the right"
    hidden: "Hide preview pane initially"
    nohidden: "Show preview pane initially"
    wrap: "Enable line wrapping in preview pane"
    nowrap: "Disable line wrapping in preview pane"
    pty: "Run preview command inside a pseudo-terminal"
    nopty: "Run preview command without a pseudo-terminal"
}

const sk_color_themes = {
    dark: "Default 256-color dark theme"
    default: "Default 256-color dark theme"
    light: "256-color light theme"
    molokai: "256-color Molokai theme"
    "16": "16-color ANSI base theme"
    bw: "Black-and-white underlined/reversed theme"
    none: "Unstyled monochrome theme"
    empty: "Unstyled empty theme (alias for none)"
    "catppuccin-mocha": "Catppuccin Mocha truecolor theme"
    catppuccin_mocha: "Catppuccin Mocha truecolor theme"
    "catppuccin-macchiato": "Catppuccin Macchiato truecolor theme"
    catppuccin_macchiato: "Catppuccin Macchiato truecolor theme"
    "catppuccin-latte": "Catppuccin Latte truecolor theme"
    catppuccin_latte: "Catppuccin Latte truecolor theme"
    "catppuccin-frappe": "Catppuccin Frappe truecolor theme"
    catppuccin_frappe: "Catppuccin Frappe truecolor theme"
}

const sk_color_components = {
    normal: "Normal non-selected item text"
    fg: "Default foreground color"
    bg: "Default background color"
    matched: "Matched characters on non-current lines"
    hl: "Matched characters on non-current lines (fzf alias)"
    current: "Current highlighted line text"
    "fg+": "Current line foreground (fzf alias)"
    "bg+": "Current line background (fzf alias)"
    current_match: "Matched characters on current line"
    "hl+": "Matched characters on current line (fzf alias)"
    query: "Query input text"
    spinner: "Activity spinner indicator"
    info: "Match count status info"
    prompt: "Query prompt prefix"
    cursor: "Current-item pointer icon"
    pointer: "Current-item pointer icon (fzf alias)"
    selected: "Multi-selected item marker icon"
    marker: "Multi-selected item marker icon (fzf alias)"
    header: "Sticky header lines"
    border: "UI component borders"
    separator: "Horizontal status-line separator"
    scrollbar: "Item list scrollbar thumb"
}

const sk_colors_and_modifiers = {
    black: "ANSI black"
    red: "ANSI red"
    green: "ANSI green"
    yellow: "ANSI yellow"
    blue: "ANSI blue"
    magenta: "ANSI magenta"
    cyan: "ANSI cyan"
    gray: "ANSI gray"
    darkgray: "ANSI dark gray"
    "dark-gray": "ANSI dark gray"
    lightred: "ANSI light red"
    "light-red": "ANSI light red"
    lightgreen: "ANSI light green"
    "light-green": "ANSI light green"
    lightyellow: "ANSI light yellow"
    "light-yellow": "ANSI light yellow"
    lightblue: "ANSI light blue"
    "light-blue": "ANSI light blue"
    lightmagenta: "ANSI light magenta"
    "light-magenta": "ANSI light magenta"
    lightcyan: "ANSI light cyan"
    "light-cyan": "ANSI light cyan"
    white: "ANSI white"
    reset: "Terminal default color"
    regular: "Clear style modifiers"
    x: "Clear style modifiers (short)"
    bold: "Bold modifier"
    b: "Bold modifier (short)"
    underlined: "Underlined modifier"
    u: "Underlined modifier (short)"
    "crossed-out": "Strikethrough / crossed-out modifier"
    c: "Crossed-out modifier (short)"
    dim: "Dim modifier"
    d: "Dim modifier (short)"
    italic: "Italic modifier"
    i: "Italic modifier (short)"
    reverse: "Reverse-video modifier"
    r: "Reverse-video modifier (short)"
}

const sk_actions = {
    abort: "Abort and exit with non-zero status"
    accept: "Accept selection and exit (optional key printed)"
    "add-char": "Append character to query"
    "append-and-select": "Append current query as item and select it"
    "backward-char": "Move query cursor backward one character"
    "backward-delete-char": "Delete character before cursor"
    "backward-delete-char/eof": "Delete character before cursor or exit if query is empty"
    "backward-kill-word": "Delete word before cursor"
    "backward-word": "Move cursor backward one word"
    "beginning-of-line": "Move cursor to beginning of query line"
    bind: "Dynamically bind one or more trigger:action chains"
    cancel: "Cancel current operation"
    "clear-screen": "Clear and redraw terminal screen"
    "delete-char": "Delete character under cursor"
    "delete-char/eof": "Delete character under cursor or exit if query is empty"
    "deselect-all": "Deselect all items"
    down: "Move selection down by N items (default 1)"
    "end-of-line": "Move cursor to end of query line"
    execute: "Execute external command in alternate screen"
    "execute-silent": "Execute external command silently without screen switch"
    first: "Jump to first item in list"
    "forward-char": "Move cursor forward one character"
    "forward-word": "Move cursor forward one word"
    "half-page-down": "Scroll list down by half a page"
    "half-page-up": "Scroll list up by half a page"
    "if-non-matched": "Execute action when no items match"
    "if-query-empty": "Execute action when query string is empty"
    "if-query-not-empty": "Execute action when query string is non-empty"
    ignore: "Ignore key or event"
    "kill-line": "Delete from cursor to end of line"
    "kill-word": "Delete word after cursor"
    last: "Jump to last item in list"
    "next-history": "Move to next history entry"
    "page-down": "Scroll list down by a page"
    "page-up": "Scroll list up by a page"
    "preview-down": "Scroll preview pane down"
    "preview-left": "Scroll preview pane left"
    "preview-page-down": "Scroll preview pane down by a page"
    "preview-page-up": "Scroll preview pane up by a page"
    "preview-right": "Scroll preview pane right"
    "preview-up": "Scroll preview pane up"
    "previous-history": "Move to previous history entry"
    redraw: "Redraw terminal UI"
    "refresh-cmd": "Re-run interactive command"
    "refresh-preview": "Re-run preview command"
    reload: "Reload candidate stream (with optional new command)"
    "restart-matcher": "Restart fuzzy matcher on current items"
    "rotate-mode": "Cycle between fuzzy, exact, and regex matching modes"
    "scroll-left": "Scroll item list horizontally left"
    "scroll-right": "Scroll item list horizontally right"
    select: "Select current item"
    "select-all": "Select all items"
    "select-row": "Select item at specific row index"
    "set-cmd": "Set interactive-mode command and re-run it"
    "set-header": "Set or clear sticky header text"
    "set-preview-cmd": "Set preview command and refresh preview"
    "set-query": "Set query string to expanded expression"
    suppress: "Cancel default effect of bound action trigger"
    toggle: "Toggle selection of current item"
    "toggle-all": "Toggle selection of all items"
    "toggle-in": "Toggle selection and move toward prompt"
    "toggle-interactive": "Toggle between filter query and interactive command mode"
    "toggle-out": "Toggle selection and move away from prompt"
    "toggle-preview": "Toggle preview pane visibility"
    "toggle-preview-wrap": "Toggle line wrapping in preview pane"
    "toggle-sort": "Toggle result sorting"
    top: "Jump to first item in list (alias for first)"
    unbind: "Unbind one or more keys or action triggers"
    "unix-line-discard": "Discard query text before cursor"
    "unix-word-rubout": "Delete word backward (Unix-style)"
    up: "Move selection up by N items (default 1)"
    yank: "Paste yanked text into query"
}

@refresh once
def sk-bind-triggers [] {
    [
        {value: "start", description: "Fired once when skim enters event loop"}
        {value: "load", description: "Fired when reader finishes producing items"}
        {value: "change", description: "Fired whenever query string changes"}
        {value: "result", description: "Fired when filtering for current query completes"}
        {value: "focus", description: "Fired when focused item changes"}
        {value: "zero", description: "Fired when search yields zero matches"}
        {value: "one", description: "Fired when search yields exactly one match"}
        {value: "double-click", description: "Fired on double left mouse click"}
        {value: "enter", description: "Enter key"}
        {value: "tab", description: "Tab key"}
        {value: "btab", description: "Shift+Tab (BackTab) key"}
        {value: "esc", description: "Escape key"}
        {value: "space", description: "Space key"}
        {value: "bs", description: "Backspace key"}
        {value: "bspace", description: "Backspace key"}
        {value: "del", description: "Delete key"}
        {value: "delete", description: "Delete key"}
        {value: "up", description: "Up arrow key"}
        {value: "down", description: "Down arrow key"}
        {value: "left", description: "Left arrow key"}
        {value: "right", description: "Right arrow key"}
        {value: "home", description: "Home key"}
        {value: "end", description: "End key"}
        {value: "pgup", description: "Page Up key"}
        {value: "pgdn", description: "Page Down key"}
        {value: "pgdown", description: "Page Down key"}
        {value: "ctrl-a", description: "Ctrl+A"}
        {value: "ctrl-b", description: "Ctrl+B"}
        {value: "ctrl-c", description: "Ctrl+C"}
        {value: "ctrl-d", description: "Ctrl+D"}
        {value: "ctrl-e", description: "Ctrl+E"}
        {value: "ctrl-f", description: "Ctrl+F"}
        {value: "ctrl-g", description: "Ctrl+G"}
        {value: "ctrl-h", description: "Ctrl+H"}
        {value: "ctrl-j", description: "Ctrl+J"}
        {value: "ctrl-k", description: "Ctrl+K"}
        {value: "ctrl-l", description: "Ctrl+L"}
        {value: "ctrl-n", description: "Ctrl+N"}
        {value: "ctrl-o", description: "Ctrl+O"}
        {value: "ctrl-p", description: "Ctrl+P"}
        {value: "ctrl-q", description: "Ctrl+Q"}
        {value: "ctrl-r", description: "Ctrl+R"}
        {value: "ctrl-s", description: "Ctrl+S"}
        {value: "ctrl-t", description: "Ctrl+T"}
        {value: "ctrl-u", description: "Ctrl+U"}
        {value: "ctrl-v", description: "Ctrl+V"}
        {value: "ctrl-w", description: "Ctrl+W"}
        {value: "ctrl-x", description: "Ctrl+X"}
        {value: "ctrl-y", description: "Ctrl+Y"}
        {value: "ctrl-z", description: "Ctrl+Z"}
        {value: "alt-a", description: "Alt+A"}
        {value: "alt-b", description: "Alt+B"}
        {value: "alt-d", description: "Alt+D"}
        {value: "alt-f", description: "Alt+F"}
        {value: "alt-h", description: "Alt+H"}
        {value: "alt-l", description: "Alt+L"}
        {value: "alt-enter", description: "Alt+Enter"}
        {value: "alt-space", description: "Alt+Space"}
        {value: "alt-bs", description: "Alt+Backspace"}
        {value: "shift-up", description: "Shift+Up"}
        {value: "shift-down", description: "Shift+Down"}
        {value: "shift-left", description: "Shift+Left"}
        {value: "shift-right", description: "Shift+Right"}
        {value: "shift-tab", description: "Shift+Tab"}
        {value: "f1", description: "Function key F1"}
        {value: "f2", description: "Function key F2"}
        {value: "f3", description: "Function key F3"}
        {value: "f4", description: "Function key F4"}
        {value: "f5", description: "Function key F5"}
        {value: "f6", description: "Function key F6"}
        {value: "f7", description: "Function key F7"}
        {value: "f8", description: "Function key F8"}
        {value: "f9", description: "Function key F9"}
        {value: "f10", description: "Function key F10"}
        {value: "f11", description: "Function key F11"}
        {value: "f12", description: "Function key F12"}
        {value: "act-up", description: "Follow-up trigger after up action"}
        {value: "act-down", description: "Follow-up trigger after down action"}
        {value: "act-reload", description: "Follow-up trigger after reload action"}
    ]
}

@refresh once
def sk-empty [] {
    []
}

type sk-size-spec = [("-")? rows: int ("%")?]
type sk-margin-item = [rows: int ("%")?]

type sk-info-spec = [
    (mode: string@$sk_info_modes | ("inline" | "inline-right") ":" sep: string)
]

type sk-popup-spec = [
    (dir: string@$sk_popup_dirs | sz: int ("%")?)
    ("," sz: int ("%")?)*
]

type sk-preview-window = [
    (tok: string@$sk_preview_tokens | "+" scroll: string | sz: int ("%")?)
    (":" (tok: string@$sk_preview_tokens | "+" scroll: string | sz: int ("%")?))*
]

type sk-color-item = [
    (
        theme: string@$sk_color_themes
        | elem: string@$sk_color_components ("-fg" | "_fg" | "-bg" | "_bg" | "-u" | "_u" | "-underline" | "_underline")? ":"
          ("#" hex: string | c: string@$sk_colors_and_modifiers | idx: int)?
          (("+" | ":" | "/") ("#" hex: string | attr: string@$sk_colors_and_modifiers | idx: int))*
    )
]

type sk-bind-spec = [
    trigger: string@sk-bind-triggers ":"
    act: string@$sk_actions ("(" arg: string@sk-empty ")" | ":" colon_arg: string@sk-empty)?
    ("+" act: string@$sk_actions ("(" arg: string@sk-empty ")" | ":" colon_arg: string@sk-empty)?)*
    ("," trigger: string@sk-bind-triggers ":" act: string@$sk_actions ("(" arg: string@sk-empty ")" | ":" colon_arg: string@sk-empty)? ("+" act: string@$sk_actions ("(" arg: string@sk-empty ")" | ":" colon_arg: string@sk-empty)?)*)*
]

# Fuzzy finder in Rust (skim)
@requires [--no-strip-ansi] [--ansi]
@requires [--shell-bindings] [--shell]
@example "Start `skim` with a specified query" 'sk --query "<query>"'
export extern sk [
    --tac* # Show results in reverse order
    --min-query-length*: int # Minimum query length to start showing results
    --no-sort* # Do not sort the results
    --tiebreak*(-t): list<string@$sk_tiebreaks> # Comma-separated list of sort criteria when scores are tied
    --nth*(-n): list<string> # Comma-separated field index expressions to match
    --with-nth*: list<string> # Comma-separated field index expressions used to transform display
    --hide-nth*: list<string> # Comma-separated field index expressions hidden from display but kept searchable
    --delimiter*(-d): string # Regex delimiter between fields (default: AWK-style)
    --exact*(-e) # Run in exact matching mode
    --regex* # Start in regex mode instead of fuzzy-match
    --algo*: string@$sk_algos # Fuzzy matching algorithm
    --case*: string@$sk_cases # Case sensitivity mode
    --typos?*: [int | string@$sk_typos] # Enable typo-tolerant matching (smart, disabled, or max count)
    --no-typos* # Disable typo-tolerant matching
    --normalize* # Normalize Unicode accents and diacritics when matching
    --split-match?*: string # Enable split matching with optional delimiter char (default ':')
    --last-match* # Prefer last equally scoring match with Arinae algorithm
    --scheme*: string@$sk_schemes # Matching preset (default, path, or history)

    --bind*(-b): sk-bind-spec # Comma-separated key, event, and action bindings
    --multi*(-m) # Enable multiple selection
    --no-multi* # Disable multiple selection
    --no-mouse* # Disable mouse support
    --cmd*(-c): string@(script sh) # Command to invoke dynamically in interactive mode
    --interactive*(-i) # Start skim in interactive command mode
    -I*: string # Placeholder string replaced with selected item in commands (default '{}')
    --color*: list<sk-color-item> # Color theme and component style overrides
    --highlight-line* # Highlight the entire current line, not just text
    --no-hscroll* # Disable horizontal scroll
    --keep-right* # Keep right end of line visible on overflow
    --skip-to-pattern*: string # Start line display at match of given regex when query is empty
    --no-clear-if-empty* # Do not clear previous items if interactive command returns empty output
    --no-clear-start* # Keep previous items while a reload command starts
    --no-clear* # Do not clear finder interface on exit
    --show-cmd-error* # Display error message if command fails
    --cycle* # Cycle results by wrapping around when scrolling
    --disabled* # Disable matching entirely
    --disable-pattern*: string # Disable items matching this regex pattern

    --layout*: string@$sk_layouts # Set TUI layout
    --reverse* # Shorthand for --layout=reverse
    --height*: sk-size-spec # Height of skim window (rows, -rows, or percent%)
    --no-height* # Disable height limit (force full screen)
    --min-height*: int # Minimum height of skim window as non-negative row count
    --margin*: list<sk-margin-item> # Screen margin (TRBL | TB,RL | T,RL,B | T,R,B,L)
    --prompt*(-p): string # Set query prompt string
    --cmd-prompt*: string # Set prompt string in interactive command mode
    --selector*: string # Set current-item pointer icon
    --pointer*: string # Alias for --selector current-item pointer icon
    --multi-selector*: string # Set multi-selected item marker icon
    --marker*: string # Alias for --multi-selector marker icon

    --ansi* # Parse ANSI color codes in input strings
    --tabstop*: int # Number of spaces that make up a tab
    --ellipsis*: string # Characters used to display truncated lines
    --info*: sk-info-spec # Set matching result count display position
    --no-info* # Alias for --info=hidden
    --inline-info* # Alias for --info=inline
    --header*: string # Sticky header text displayed next to info
    --header-lines*: int # Number of initial input lines treated as sticky header
    --separator*: string # Draw repeating horizontal separator string on status line
    --no-separator* # Disable horizontal status-line separator
    --border?*: string@$sk_borders # Draw borders around UI components
    --border-no-collapse* # Do not collapse adjacent borders into shared line
    --no-border* # Disable all borders including in tmux/zellij popups
    --wrap* # Wrap items in item list
    --multiline?*: string # Split item text into multiple display lines on separator
    --scrollbar*: string # Set scrollbar thumb character for item list
    --no-scrollbar* # Disable scrollbar in item list
    --popup?*: sk-popup-spec # Run in tmux or zellij popup (<center|top|bottom|left|right>[,SIZE[%]][,SIZE[%]])
    --tmux?*: sk-popup-spec # Alias for --popup tmux/zellij popup specification
    --popup-name*: string # Name of Zellij popup pane or title of tmux popup
    --border-label*: string # Alias for --popup-name popup title

    --history*: path # Query history file path
    --history-size*: int # Maximum number of query history entries to keep
    --cmd-history*: path # Command query history file path
    --cmd-history-size*: int # Maximum number of command history entries to keep

    --preview*: string@(script sh) # Shell command used to preview current line
    --preview-window*: sk-preview-window # Preview window layout ([up|down|left|right][:SIZE][:hidden][:[no]wrap][:[no]pty][:+SCROLL[-OFFSET]])
    --image?*: string@$sk_image_protocols # Render preview argument as image instead of command

    --query*(-q): string # Initial search query
    --cmd-query*: string # Initial command query in interactive mode
    --read0* # Read input delimited by ASCII NUL characters
    --print0* # Print output delimited by ASCII NUL characters
    --print-query* # Print query as first output line
    --print-cmd* # Print interactive command line in output
    --print-score* # Print match score after each item
    --print-header* # Print header before selected items
    --print-current* # Print highlighted current item before selected items
    --output-format*: string # Custom expanded output format overriding --print-* flags
    --no-strip-ansi* # Keep ANSI escape codes in output (requires --ansi)
    --select-1*(-1) # Automatically exit with match if initial -q matches single item
    --exit-0*(-0) # Immediately exit without TUI if initial -q matches zero items
    --sync* # Wait for full input stream before launching TUI
    --pre-select-n*: int # Pre-select first N items in multi-selection mode
    --pre-select-pat*: string # Regex pattern of items to pre-select
    --pre-select-items*: string # Newline-separated item strings to pre-select
    --pre-select-file*: path # File containing items to pre-select
    --filter*(-f): string # Run in non-interactive filter mode with query
    --shell*: string@$sk_shells # Generate completion script for given shell
    --shell-bindings* # Append shell key-bindings script (requires --shell)
    --man* # Generate roff man page to stdout
    --listen?*: string # Run IPC local socket server with optional socket name (default 'sk')
    --remote?*: string # Send newline-delimited action chains from stdin to IPC socket
    --log-level*: string@$sk_log_levels # Set logger filter level
    --log-file*: path # Write log output to file
    --flags*: string@$sk_feature_flags # Internal debug/threading feature flags
    --expect*: string # Deprecated compatibility flag (use --bind 'KEY:accept(KEY)')

    --extended*(-x) # Compatibility flag (accepted and ignored)
    --literal* # Compatibility flag (accepted and ignored)
    --hscroll-off*: int # Compatibility flag for horizontal scroll offset
    --filepath-word* # Compatibility flag for filepath word motion
    --jump-labels*: string # Compatibility flag for jump labels
    --no-bold* # Compatibility flag for disabling bold
    --phony* # Compatibility flag for phony mode
    --tail*: int # Compatibility flag for tail buffer limit
    --style*: string # Compatibility flag for style preset
    --no-color* # Compatibility flag for disabling color
    --padding*: string # Compatibility flag for padding
    --border-label-pos*: string # Compatibility flag for border label position
    --wrap-sign*: string # Compatibility flag for wrap sign
    --no-multi-line* # Compatibility flag for disabling multi-line
    --raw* # Compatibility flag for raw mode
    --track* # Compatibility flag for tracking
    --gap*: int # Compatibility flag for item gap
    --gap-line*: string # Compatibility flag for gap line
    --freeze-left*: int # Compatibility flag for frozen left fields
    --freeze-right*: int # Compatibility flag for frozen right fields
    --scroll-off*: int # Compatibility flag for vertical scroll offset
    --gutter*: string # Compatibility flag for gutter character
    --gutter-raw*: string # Compatibility flag for raw gutter character
    --marker-multi-line*: string # Compatibility flag for multi-line marker
    --list-border*: string # Compatibility flag for list border
    --list-label*: string # Compatibility flag for list label
    --list-label-pos*: string # Compatibility flag for list label position
    --no-input* # Compatibility flag for hiding input
    --info-command*: string@(script sh) # Compatibility flag for info command
    --ghost*: string # Compatibility flag for ghost text
    --input-border*: string # Compatibility flag for input border
    --input-label*: string # Compatibility flag for input label
    --input-label-pos*: string # Compatibility flag for input label position
    --preview-label*: string # Compatibility flag for preview label
    --preview-label-pos*: string # Compatibility flag for preview label position
    --header-first* # Compatibility flag for header-first placement
    --header-border*: string # Compatibility flag for header border
    --header-lines-border*: string # Compatibility flag for header-lines border
    --footer*: string # Compatibility flag for footer text
    --footer-border*: string # Compatibility flag for footer border
    --footer-label*: string # Compatibility flag for footer label
    --footer-label-pos*: string # Compatibility flag for footer label position
    --with-shell*: string # Compatibility flag for custom shell

    --help(-h) # Print help information
    --version(-V) # Print version information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
