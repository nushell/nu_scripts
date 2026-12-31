# Completions for fzf and fzf-tmux, in the completion language.

const fzf_algos = {
    v1: "Fuzzy matching algorithm v1 (faster)"
    v2: "Fuzzy matching algorithm v2 (optimal scoring, default)"
}

const fzf_schemes = {
    default: "Generic scoring scheme"
    path: "Scoring scheme tailored for file paths"
    history: "Scoring scheme tailored for command history"
}

const fzf_tiebreaks = {
    length: "Prefers line with shorter length"
    chunk: "Prefers line with shorter matched chunk"
    pathname: "Prefers line with matched substring in file name"
    begin: "Prefers line with matched substring closer to beginning"
    end: "Prefers line with matched substring closer to end"
    index: "Prefers line that appeared earlier in input stream"
}

const fzf_layouts = {
    default: "Display from the bottom of the screen"
    reverse: "Display from the top of the screen"
    "reverse-list": "Display from the top with prompt at the bottom"
}

const fzf_wrap_modes = {
    char: "Wrap lines at character boundaries"
    word: "Wrap lines at word boundaries"
}

const fzf_info_modes = {
    default: "Display finder info on a dedicated line above input"
    right: "Display finder info on the right end of the dedicated line"
    hidden: "Hide finder info"
    inline: "Display finder info inline next to prompt"
    "inline-right": "Display finder info inline at right end of input line"
}

const fzf_style_presets = {
    default: "Default UI style preset"
    minimal: "Minimal UI style preset without extra decorations"
    full: "Full bordered multi-panel UI style preset"
}

const fzf_borders = {
    rounded: "Border with rounded corners"
    sharp: "Border with sharp corners"
    bold: "Bold line border"
    block: "Filled block border"
    thinblock: "Thin block border"
    double: "Double-line border"
    horizontal: "Top and bottom horizontal border lines"
    vertical: "Left and right vertical border lines"
    top: "Top border line only"
    bottom: "Bottom border line only"
    left: "Left border line only"
    right: "Right border line only"
    line: "Single separator line border"
    inline: "Inline border sharing header/footer line"
    dashed: "Dashed line border"
    none: "No border"
}

const fzf_borders_no_inline = {
    rounded: "Border with rounded corners"
    sharp: "Border with sharp corners"
    bold: "Bold line border"
    block: "Filled block border"
    thinblock: "Thin block border"
    double: "Double-line border"
    horizontal: "Top and bottom horizontal border lines"
    vertical: "Left and right vertical border lines"
    top: "Top border line only"
    bottom: "Bottom border line only"
    left: "Left border line only"
    right: "Right border line only"
    line: "Single separator line border"
    dashed: "Dashed line border"
    none: "No border"
}

const fzf_list_borders = {
    rounded: "Border with rounded corners"
    sharp: "Border with sharp corners"
    bold: "Bold line border"
    block: "Filled block border"
    thinblock: "Thin block border"
    double: "Double-line border"
    horizontal: "Top and bottom horizontal border lines"
    vertical: "Left and right vertical border lines"
    top: "Top border line only"
    bottom: "Bottom border line only"
    left: "Left border line only"
    right: "Right border line only"
    dashed: "Dashed line border"
    none: "No border"
}

const fzf_label_sides = {
    top: "Place label on top border edge"
    bottom: "Place label on bottom border edge"
}

const fzf_popup_tokens = {
    center: "Center popup window"
    top: "Align popup window to top edge"
    up: "Align popup window to top edge"
    bottom: "Align popup window to bottom edge"
    down: "Align popup window to bottom edge"
    left: "Align popup window to left edge"
    right: "Align popup window to right edge"
    "border-native": "Draw popup border natively via tmux"
}

const fzf_walker_opts = {
    file: "Include regular files in built-in directory walker"
    dir: "Include directories in built-in directory walker"
    follow: "Follow symbolic links while walking"
    hidden: "Include hidden files and directories"
}

const fzf_color_themes = {
    dark: "Color scheme for dark 256-color terminal"
    light: "Color scheme for light 256-color terminal"
    base16: "Color scheme for 16-color terminal"
    "16": "Color scheme for 16-color terminal"
    bw: "Black-and-white monochrome scheme"
    no: "Disable all colors"
}

const fzf_color_elements = {
    fg: "Text foreground"
    bg: "Background"
    "list-fg": "List section foreground"
    "list-bg": "List section background"
    "preview-fg": "Preview window text foreground"
    "preview-bg": "Preview window background"
    "current-fg": "Current line text foreground"
    "fg+": "Current line text foreground"
    "current-bg": "Current line background"
    "bg+": "Current line background"
    "alt-bg": "Alternating line background"
    "selected-fg": "Selected line text foreground"
    "selected-bg": "Selected line background"
    nth: "Matched --nth region attributes"
    nomatch: "Non-matching --nth text style"
    hl: "Highlighted matching substrings"
    "current-hl": "Highlighted substrings on current line"
    "hl+": "Highlighted substrings on current line"
    "selected-hl": "Highlighted substrings on selected lines"
    query: "Query string foreground"
    input: "Input query string foreground"
    "input-fg": "Input query string foreground"
    "input-bg": "Input section background"
    ghost: "Ghost placeholder text foreground"
    disabled: "Query foreground when search is disabled"
    info: "Finder info foreground"
    prompt: "Prompt foreground"
    pointer: "Pointer to current line"
    marker: "Multi-select marker"
    spinner: "Streaming input indicator"
    header: "Header foreground"
    "header-fg": "Header foreground"
    "header-bg": "Header background"
    footer: "Footer foreground"
    "footer-fg": "Footer foreground"
    "footer-bg": "Footer background"
    gutter: "Gutter column on the left"
    "alt-gutter": "Gutter column in raw/alt mode"
    border: "Outer border color"
    "list-border": "List section border color"
    "preview-border": "Preview window border color"
    "input-border": "Input section border color"
    "header-border": "Header section border color"
    "footer-border": "Footer section border color"
    separator: "Horizontal info separator line color"
    scrollbar: "List scrollbar color"
    "preview-scrollbar": "Preview scrollbar color"
    "gap-line": "Item gap line color"
    label: "Outer border label color"
    "list-label": "List border label color"
    "preview-label": "Preview border label color"
    "input-label": "Input border label color"
    "header-label": "Header border label color"
    "footer-label": "Footer border label color"
}

const fzf_colors_and_attrs = {
    black: "ANSI black (0)"
    red: "ANSI red (1)"
    green: "ANSI green (2)"
    yellow: "ANSI yellow (3)"
    blue: "ANSI blue (4)"
    magenta: "ANSI magenta (5)"
    cyan: "ANSI cyan (6)"
    white: "ANSI white (7)"
    "bright-black": "ANSI bright black (8)"
    gray: "ANSI bright black / gray (8)"
    grey: "ANSI bright black / grey (8)"
    "bright-red": "ANSI bright red (9)"
    "bright-green": "ANSI bright green (10)"
    "bright-yellow": "ANSI bright yellow (11)"
    "bright-blue": "ANSI bright blue (12)"
    "bright-magenta": "ANSI bright magenta (13)"
    "bright-cyan": "ANSI bright cyan (14)"
    "bright-white": "ANSI bright white (15)"
    regular: "Clear previously set style attributes"
    bold: "Bold text attribute"
    strong: "Bold text attribute (alias)"
    dim: "Dimmed text attribute"
    italic: "Italic text attribute"
    underline: "Single underline attribute"
    "underline-double": "Double underline attribute"
    "underline-curly": "Curly underline attribute"
    "underline-dotted": "Dotted underline attribute"
    "underline-dashed": "Dashed underline attribute"
    blink: "Blinking text attribute"
    reverse: "Reverse video attribute"
    strikethrough: "Strikethrough text attribute"
    strip: "Strip ANSI colors from element"
}

const fzf_preview_tokens = {
    up: "Display preview pane above list"
    top: "Display preview pane above list"
    down: "Display preview pane below list"
    bottom: "Display preview pane below list"
    left: "Display preview pane to the left of list"
    right: "Display preview pane to the right of list"
    next: "Cycle to next preview layout preset"
    default: "Reset preview window options to defaults"
    hidden: "Hide preview window initially"
    nohidden: "Show preview window initially"
    wrap: "Enable character line wrapping in preview"
    "wrap-word": "Enable word line wrapping in preview"
    nowrap: "Disable line wrapping in preview"
    cycle: "Enable cyclic scrolling in preview"
    nocycle: "Disable cyclic scrolling in preview"
    follow: "Automatically scroll preview output to bottom"
    nofollow: "Disable automatic preview follow scrolling"
    info: "Show scroll offset header in preview window"
    noinfo: "Hide scroll offset header in preview window"
    rounded: "Rounded preview border"
    sharp: "Sharp preview border"
    border: "Rounded preview border"
    noborder: "No preview border"
    "border-rounded": "Rounded preview border"
    "border-sharp": "Sharp preview border"
    "border-bold": "Bold preview border"
    "border-block": "Block preview border"
    "border-thinblock": "Thin block preview border"
    "border-double": "Double-line preview border"
    "border-dashed": "Dashed preview border"
    "border-line": "Single dividing line preview border"
    "border-horizontal": "Top and bottom preview border lines"
    "border-vertical": "Left and right preview border lines"
    "border-up": "Top preview border line only"
    "border-top": "Top preview border line only"
    "border-down": "Bottom preview border line only"
    "border-bottom": "Bottom preview border line only"
    "border-left": "Left preview border line only"
    "border-right": "Right preview border line only"
    "border-none": "No preview border"
}

const fzf_actions = {
    abort: "Cancel and exit fzf with non-zero status"
    accept: "Accept current selection and exit"
    "accept-non-empty": "Accept selection only if non-empty or item matched"
    "accept-or-print-query": "Accept match or print query when no match"
    "backward-char": "Move query cursor backward one character"
    "backward-delete-char": "Delete character before cursor"
    "backward-delete-char/eof": "Delete char before cursor or exit when query is empty"
    "backward-kill-subword": "Delete subword before cursor"
    "backward-kill-word": "Delete word before cursor"
    "backward-subword": "Move cursor backward one subword"
    "backward-word": "Move cursor backward one word"
    become: "Replace fzf process with specified command"
    bell: "Ring terminal bell"
    best: "Move cursor to highest-scoring match"
    "bg-cancel": "Cancel currently running background transform"
    "bg-transform": "Run command asynchronously to emit fzf actions"
    "bg-transform-border-label": "Asynchronously transform outer border label"
    "bg-transform-footer": "Asynchronously transform footer text"
    "bg-transform-footer-label": "Asynchronously transform footer border label"
    "bg-transform-ghost": "Asynchronously transform ghost placeholder text"
    "bg-transform-header": "Asynchronously transform header text"
    "bg-transform-header-label": "Asynchronously transform header border label"
    "bg-transform-header-lines": "Asynchronously transform header-lines count"
    "bg-transform-info-command": "Asynchronously transform info command"
    "bg-transform-input-label": "Asynchronously transform input border label"
    "bg-transform-list-label": "Asynchronously transform list border label"
    "bg-transform-nth": "Asynchronously transform --nth expression"
    "bg-transform-pointer": "Asynchronously transform pointer string"
    "bg-transform-preview-label": "Asynchronously transform preview border label"
    "bg-transform-prompt": "Asynchronously transform prompt string"
    "bg-transform-query": "Asynchronously transform query string"
    "bg-transform-search": "Asynchronously transform and trigger search query"
    "bg-transform-with-nth": "Asynchronously transform --with-nth expression"
    "beginning-of-line": "Move cursor to beginning of query line"
    cancel: "Cancel async process or clear query/exit"
    "change-border-label": "Change outer border label text"
    "change-footer": "Change footer text"
    "change-footer-label": "Change footer border label text"
    "change-ghost": "Change ghost placeholder text"
    "change-header": "Change sticky header text"
    "change-header-label": "Change header border label text"
    "change-header-lines": "Change number of sticky header lines"
    "change-info-command": "Change info line shell command"
    "change-input-label": "Change input border label text"
    "change-list-label": "Change list border label text"
    "change-multi": "Enable/toggle multi-select or set max limit"
    "change-nth": "Change --nth field expression dynamically"
    "change-pointer": "Change current-line pointer string"
    "change-preview": "Change --preview command dynamically"
    "change-preview-label": "Change preview border label text"
    "change-preview-window": "Change or cycle --preview-window layout"
    "change-prompt": "Change prompt string dynamically"
    "change-query": "Change query string explicitly"
    "change-with-nth": "Change --with-nth expression dynamically"
    "clear-multi": "Clear all multi-selected items"
    "clear-query": "Clear current query string"
    "clear-screen": "Redraw terminal screen"
    "clear-selection": "Clear all multi-selected items"
    close: "Close preview window if open, otherwise exit fzf"
    "delete-char": "Delete character under cursor"
    "delete-char/eof": "Delete char under cursor or exit when query is empty"
    deselect: "Deselect current item"
    "deselect-all": "Deselect all matched items"
    "disable-raw": "Disable raw display of non-matching items"
    "disable-search": "Pause live fuzzy searching (--disabled)"
    down: "Move cursor down one item"
    "down-match": "Move cursor down to next matching item (in raw mode)"
    "down-selected": "Move cursor down to next selected item"
    "enable-raw": "Enable raw display of non-matching items"
    "enable-search": "Resume live fuzzy searching"
    "end-of-line": "Move cursor to end of query line"
    exclude: "Hide current item from result list"
    "exclude-multi": "Hide selected items (or current item) from list"
    execute: "Run external command in foreground without leaving fzf"
    "execute-multi": "Run command with multi-selection"
    "execute-silent": "Run external command silently in background"
    first: "Move cursor to first item in list"
    "forward-char": "Move cursor forward one character"
    "forward-subword": "Move cursor forward one subword"
    "forward-word": "Move cursor forward one word"
    "half-page-down": "Scroll list down by half a page"
    "half-page-up": "Scroll list up by half a page"
    "hide-header": "Hide header panel"
    "hide-input": "Hide input panel"
    "hide-preview": "Hide preview panel"
    ignore: "Do nothing on this key or event"
    jump: "Enter EasyMotion-style single-key jump mode"
    "jump-accept": "Jump to labeled item and immediately accept"
    "kill-line": "Delete from cursor to end of query line"
    "kill-subword": "Delete subword after cursor"
    "kill-word": "Delete word after cursor"
    last: "Move cursor to last item in list"
    "line-discard": "Discard query text before cursor"
    "next-history": "Load next query from history"
    "next-selected": "Move cursor to next selected item"
    "offset-down": "Scroll list viewport down one line keeping cursor"
    "offset-middle": "Center current item vertically in viewport"
    "offset-up": "Scroll list viewport up one line keeping cursor"
    "page-down": "Scroll list down by one full page"
    "page-up": "Scroll list up by one full page"
    pos: "Move list cursor to 1-based numeric position"
    "prev-history": "Load previous query from history"
    "prev-selected": "Move cursor to previous selected item"
    preview: "Display one-off command output in preview window"
    "preview-bottom": "Scroll preview window to bottom"
    "preview-down": "Scroll preview window down one line"
    "preview-half-page-down": "Scroll preview window down half a page"
    "preview-half-page-up": "Scroll preview window up half a page"
    "preview-page-down": "Scroll preview window down one page"
    "preview-page-up": "Scroll preview window up one page"
    "preview-top": "Scroll preview window to top"
    "preview-up": "Scroll preview window up one line"
    "previous-history": "Load previous query from history"
    print: "Queue arbitrary string to print on exit"
    "print-query": "Print current query string and exit"
    put: "Insert character or string at query cursor"
    rebind: "Restore previously unbound key bindings"
    "refresh-preview": "Re-execute current preview command"
    reload: "Re-run command and replace candidate list asynchronously"
    "reload-sync": "Re-run command and replace candidate list synchronously"
    "replace-query": "Replace query string with current item text"
    search: "Trigger explicit search with given query"
    select: "Select current item"
    "select-all": "Select all matched items"
    "show-header": "Show header panel"
    "show-input": "Show input panel"
    "show-preview": "Show preview panel"
    toggle: "Toggle selection status of current item"
    "toggle-all": "Toggle selection status of all matched items"
    "toggle-bind": "Toggle specified key bindings on or off"
    "toggle-down": "Toggle current item selection and move down"
    "toggle-header": "Toggle header visibility"
    "toggle-hscroll": "Toggle horizontal scrolling"
    "toggle-in": "Toggle selection and move toward prompt"
    "toggle-input": "Toggle input bar visibility"
    "toggle-multi-line": "Toggle multi-line item display"
    "toggle-out": "Toggle selection and move away from prompt"
    "toggle-preview": "Toggle preview window visibility"
    "toggle-preview-wrap": "Toggle preview character line wrapping"
    "toggle-preview-wrap-word": "Toggle preview word line wrapping"
    "toggle-raw": "Toggle raw display of non-matching items"
    "toggle-search": "Toggle live fuzzy searching on or off"
    "toggle-sort": "Toggle result sorting on or off"
    "toggle-track": "Toggle global item tracking across filter changes"
    "toggle-track-current": "Toggle tracking of current item"
    "toggle-up": "Toggle current item selection and move up"
    "toggle-wrap": "Toggle list character line wrapping"
    "toggle-wrap-word": "Toggle list word line wrapping"
    top: "Move cursor to first item in list"
    track: "Track current item across query updates"
    "track-current": "Track current item across query updates"
    transform: "Run command synchronously to emit fzf actions"
    "transform-border-label": "Transform outer border label via command output"
    "transform-footer": "Transform footer text via command output"
    "transform-footer-label": "Transform footer border label via command output"
    "transform-ghost": "Transform ghost placeholder via command output"
    "transform-header": "Transform header text via command output"
    "transform-header-label": "Transform header border label via command output"
    "transform-header-lines": "Transform header-lines count via command output"
    "transform-info-command": "Transform info command via command output"
    "transform-input-label": "Transform input border label via command output"
    "transform-list-label": "Transform list border label via command output"
    "transform-nth": "Transform --nth expression via command output"
    "transform-pointer": "Transform pointer string via command output"
    "transform-preview-label": "Transform preview border label via command output"
    "transform-prompt": "Transform prompt string via command output"
    "transform-query": "Transform query string via command output"
    "transform-search": "Transform and search query via command output"
    "transform-with-nth": "Transform --with-nth expression via command output"
    trigger: "Fire bindings attached to specified key or event"
    unbind: "Unbind specified keys or events"
    "unix-line-discard": "Discard query text before cursor"
    "unix-word-rubout": "Delete whitespace-delimited word before cursor"
    "untrack-current": "Stop tracking current item"
    up: "Move cursor up one item"
    "up-match": "Move cursor up to previous matching item (in raw mode)"
    "up-selected": "Move cursor up to previous selected item"
    wait: "Wait for background transform or stream completion"
    "word-rubout": "Delete whitespace-delimited word before cursor"
    yank: "Paste previously killed text at cursor"
}

const fzf_tmux_pos_letters = {
    C: "Center of terminal"
    R: "Right / bottom of pane"
    P: "Pane origin"
    M: "Mouse position"
    W: "Window status position"
    S: "Status line position"
}

@refresh once
def fzf-bind-triggers [] {
    [
        {value: "start", description: "Triggered once when fzf starts"}
        {value: "load", description: "Triggered when input stream finishes loading"}
        {value: "resize", description: "Triggered when terminal size changes"}
        {value: "result", description: "Triggered when filtering for current query finishes"}
        {value: "result-final", description: "Triggered when final result after stream load finishes"}
        {value: "change", description: "Triggered whenever query string changes"}
        {value: "focus", description: "Triggered when focused item changes"}
        {value: "multi", description: "Triggered when multi-selection changes"}
        {value: "one", description: "Triggered when there is exactly one match"}
        {value: "zero", description: "Triggered when there are zero matches"}
        {value: "backward-eof", description: "Triggered on backspace when query is empty"}
        {value: "jump", description: "Triggered when jump mode selects an item"}
        {value: "jump-cancel", description: "Triggered when jump mode is cancelled"}
        {value: "click-header", description: "Triggered when clicking inside header"}
        {value: "click-footer", description: "Triggered when clicking inside footer"}
        {value: "enter", description: "Enter / Return key"}
        {value: "tab", description: "Tab key"}
        {value: "btab", description: "Shift+Tab (BackTab) key"}
        {value: "shift-tab", description: "Shift+Tab key"}
        {value: "esc", description: "Escape key"}
        {value: "space", description: "Space key"}
        {value: "bs", description: "Backspace key"}
        {value: "bspace", description: "Backspace key"}
        {value: "backspace", description: "Backspace key"}
        {value: "del", description: "Delete key"}
        {value: "delete", description: "Delete key"}
        {value: "insert", description: "Insert key"}
        {value: "up", description: "Up arrow key"}
        {value: "down", description: "Down arrow key"}
        {value: "left", description: "Left arrow key"}
        {value: "right", description: "Right arrow key"}
        {value: "home", description: "Home key"}
        {value: "end", description: "End key"}
        {value: "pgup", description: "Page Up key"}
        {value: "page-up", description: "Page Up key"}
        {value: "pgdn", description: "Page Down key"}
        {value: "page-down", description: "Page Down key"}
        {value: "left-click", description: "Left mouse button click"}
        {value: "right-click", description: "Right mouse button click"}
        {value: "double-click", description: "Double left mouse click"}
        {value: "scroll-up", description: "Mouse wheel scroll up"}
        {value: "scroll-down", description: "Mouse wheel scroll down"}
        {value: "preview-scroll-up", description: "Mouse wheel scroll up in preview"}
        {value: "preview-scroll-down", description: "Mouse wheel scroll down in preview"}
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
        {value: "ctrl-space", description: "Ctrl+Space"}
        {value: "ctrl-/", description: "Ctrl+/"}
        {value: "ctrl-^", description: "Ctrl+^"}
        {value: "ctrl-\\", description: "Ctrl+\\"}
        {value: "ctrl-]", description: "Ctrl+]"}
        {value: "alt-a", description: "Alt+A"}
        {value: "alt-b", description: "Alt+B"}
        {value: "alt-c", description: "Alt+C"}
        {value: "alt-d", description: "Alt+D"}
        {value: "alt-f", description: "Alt+F"}
        {value: "alt-h", description: "Alt+H"}
        {value: "alt-j", description: "Alt+J"}
        {value: "alt-k", description: "Alt+K"}
        {value: "alt-l", description: "Alt+L"}
        {value: "alt-enter", description: "Alt+Enter"}
        {value: "alt-space", description: "Alt+Space"}
        {value: "alt-bs", description: "Alt+Backspace"}
        {value: "alt-up", description: "Alt+Up"}
        {value: "alt-down", description: "Alt+Down"}
        {value: "shift-up", description: "Shift+Up"}
        {value: "shift-down", description: "Shift+Down"}
        {value: "shift-left", description: "Shift+Left"}
        {value: "shift-right", description: "Shift+Right"}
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
    ]
}

@refresh once
def fzf-empty [] {
    []
}

type fzf-height-spec = [("~")? val: number ("%")?]
type fzf-min-height-spec = [rows: int ("+")?]
type fzf-size-item = [val: number ("%")?]

type fzf-popup-spec = [
    (tok: string@$fzf_popup_tokens | sz: number ("%")?)
    (("," | ":") (tok: string@$fzf_popup_tokens | sz: number ("%")?))*
]

type fzf-style-spec = [
    (preset: string@$fzf_style_presets | "full:" border: string@$fzf_borders_no_inline)
]

type fzf-info-spec = [
    (mode: string@$fzf_info_modes | ("inline" | "inline-right") ":" sep: string)
]

type fzf-label-pos = [
    (("center" | col: int) ((":" | ",") side: string@$fzf_label_sides)? | side: string@$fzf_label_sides ((":" | ",") ("center" | col: int))?)
]

type fzf-listen-spec = [
    (port: int | host: string@hosts ":" port: int)
]

type fzf-color-item = [
    (theme: string@$fzf_color_themes | elem: string@$fzf_color_elements ":" ("#" hex: string | c: string@$fzf_colors_and_attrs | idx: int)? (":" (attr: string@$fzf_colors_and_attrs | idx: int))*)
]

type fzf-preview-window = [
    (tok: string@$fzf_preview_tokens | "+" scroll: string | "~" hdr: int | "<" thresh: int "(" alt: string ")" | sz: number ("%")?)
    (("," | ":") (tok: string@$fzf_preview_tokens | "+" scroll: string | "~" hdr: int | "<" thresh: int "(" alt: string ")" | sz: number ("%")?))*
]

type fzf-bind-spec = [
    key: string@fzf-bind-triggers ":" ("+")?
    act: string@$fzf_actions ("(" arg: string@fzf-empty ")" | "{" brace_arg: string@fzf-empty "}" | "[" bracket_arg: string@fzf-empty "]" | "<" angle_arg: string@fzf-empty ">" | ":" colon_arg: string@fzf-empty)?
    ("+" act: string@$fzf_actions ("(" arg: string@fzf-empty ")" | "{" brace_arg: string@fzf-empty "}" | "[" bracket_arg: string@fzf-empty "]" | "<" angle_arg: string@fzf-empty ">" | ":" colon_arg: string@fzf-empty)?)*
    ("," key: string@fzf-bind-triggers ":" ("+")? act: string@$fzf_actions ("(" arg: string@fzf-empty ")" | "{" brace_arg: string@fzf-empty "}" | "[" bracket_arg: string@fzf-empty "]" | "<" angle_arg: string@fzf-empty ">" | ":" colon_arg: string@fzf-empty)? ("+" act: string@$fzf_actions ("(" arg: string@fzf-empty ")" | "{" brace_arg: string@fzf-empty "}" | "[" bracket_arg: string@fzf-empty "]" | "<" angle_arg: string@fzf-empty ">" | ":" colon_arg: string@fzf-empty)?)*)*
]

type fzf-tmux-dim = [val: int ("%")?]
type fzf-tmux-popup = [width: int ("%")? ("," height: int ("%")?)?]
type fzf-tmux-pos = [(letter: string@$fzf_tmux_pos_letters | coord: int ("%")?)]

# Shared fzf flags (excluding -d and -h short aliases that fzf-tmux intercepts before --)
type fzf-common-flags = (
    --extended*(-x) # Extended-search mode (enabled by default)
    +x* # Do not use extended-search mode
    --no-extended* # Do not use extended-search mode
    --exact*(-e) # Enable exact-match
    +e* # Disable exact-match
    --no-exact* # Disable exact-match
    --extended-exact* # Exact-match by default in extended-search mode
    --ignore-case*(-i) # Case-insensitive match
    +i* # Case-sensitive match
    --no-ignore-case* # Case-sensitive match
    --smart-case* # Case-insensitive unless query contains uppercase
    --literal* # Do not normalize latin script letters before matching
    --no-literal* # Normalize latin script letters before matching
    --scheme*: string@$fzf_schemes # Scoring scheme preset
    --algo*: string@$fzf_algos # Fuzzy matching algorithm
    --nth*(-n): string # Comma-separated list of field index expressions for limiting search scope
    -n<nth>*: string # Comma-separated list of field index expressions (attached)
    --with-nth*: string # Transform presentation of each line using field index expressions
    --accept-nth*: string # Define which fields to print on accept
    --id-nth*: string # Define item identity fields for tracking across reloads
    --no-id-nth* # Clear --id-nth field transformation
    --delimiter*: string # Field delimiter regex (default: AWK-style)
    --freeze-left*: int # Number of fields to freeze on the left
    --freeze-right*: int # Number of fields to freeze on the right
    --sort?*(-s): int # Sort results (optional max rank threshold)
    -s<max>*: int # Sort results up to max threshold (attached)
    +s* # Do not sort the result
    --no-sort* # Do not sort the result
    --toggle-sort*: string@fzf-bind-triggers # Key to toggle sort
    --track* # Track current selection when the result list is updated
    --no-track* # Disable result tracking
    --tac* # Reverse the order of the input
    --no-tac* # Do not reverse the order of the input
    --tail*: int # Maximum number of items to keep in memory
    --no-tail* # Keep all items in memory without ring-buffer limit
    --disabled* # Do not perform search (act as simple selector)
    --phony* # Do not perform search (alias for --disabled)
    --enabled* # Perform live fuzzy search (counterpart to --disabled)
    --no-phony* # Perform live fuzzy search (alias for --enabled)
    --tiebreak*: list<string@$fzf_tiebreaks> # Comma-separated list of sort criteria when scores are tied

    --read0* # Read input delimited by ASCII NUL characters
    --no-read0* # Read newline-delimited input
    --print0* # Print output delimited by ASCII NUL characters
    --no-print0* # Print newline-delimited output
    --ansi* # Enable processing of ANSI color codes
    --no-ansi* # Disable processing of ANSI color codes
    --sync* # Synchronous search for multi-staged filtering
    --no-sync* # Asynchronous streaming search
    --async* # Asynchronous streaming search (alias for --no-sync)
    --no-tty-default* # Disable default TTY device fallback
    --tty-default*: path # Default TTY device path when stdin is piped
    --force-tty-in* # Force reading keyboard input from TTY
    --no-force-tty-in* # Disable forced TTY keyboard input
    --proxy-script*: path # Internal proxy script path
    --no-winpty* # Disable winpty wrapper on Windows
    --query*(-q): string # Start the finder with the given query
    -q<query>*: string # Start the finder with the given query (attached)
    --select-1*(-1) # Automatically select the only match
    +1* # Do not automatically select the only match
    --no-select-1* # Do not automatically select the only match
    --exit-0*(-0) # Exit immediately when there is no match
    +0* # Do not exit immediately when there is no match
    --no-exit-0* # Do not exit immediately when there is no match
    --filter*(-f): string # Filter mode (do not start interactive finder)
    -f<filter>*: string # Filter mode query (attached)
    --print-query* # Print query as the first line
    --no-print-query* # Do not print query as the first line
    --expect*: list<string@fzf-bind-triggers> # Comma-separated list of keys to complete fzf
    --no-expect* # Clear --expect keys

    --multi?*(-m): int # Enable multi-select with tab/shift-tab (optional max count)
    -m<max>*: int # Enable multi-select with max item limit (attached)
    +m* # Disable multi-select
    --no-multi* # Disable multi-select
    --no-mouse* # Disable mouse interaction
    --bind*: fzf-bind-spec # Custom key and event bindings
    --cycle* # Enable cyclic scroll
    --no-cycle* # Disable cyclic scroll
    --keep-right* # Keep the right end of the line visible on overflow
    --no-keep-right* # Do not keep the right end visible
    --scroll-off*: int # Number of screen lines to keep above or below cursor
    --no-hscroll* # Disable horizontal scroll
    --hscroll* # Enable horizontal scroll
    --hscroll-off*: int # Number of screen columns to keep to the right of highlighted substring
    --filepath-word* # Make word-wise movements respect path separators
    --no-filepath-word* # Use standard word boundaries for word-wise movements
    --jump-labels*: string # Label characters for jump and jump-accept

    --style*: fzf-style-spec # Apply a style preset (default, minimal, full[:BORDER])
    --color?*: list<fzf-color-item> # Base scheme and/or custom element:color:attr mappings
    +c* # Disable colors (monochrome)
    --no-color* # Disable colors (monochrome)
    +2* # Disable 256-color palette (use 16 colors)
    --no-256* # Disable 256-color palette (use 16 colors)
    --black* # Use black background
    --no-black* # Use terminal default background
    --bold* # Enable bold text rendering
    --no-bold* # Do not use bold text
    --height*: fzf-height-spec # Display fzf window below cursor with given height ([~]HEIGHT[%])
    --no-height* # Use full-screen alternate buffer instead of --height
    --min-height*: fzf-min-height-spec # Minimum height when --height is given as percent (HEIGHT[+])
    --tmux?*: fzf-popup-spec # Start fzf in a tmux popup ([center|top|bottom|left|right][,SIZE[%]][,SIZE[%]][,border-native])
    --popup?*: fzf-popup-spec # Alias for --tmux popup specification
    --no-tmux* # Disable --tmux popup mode
    --no-popup* # Disable --popup mode
    --layout*: string@$fzf_layouts # Choose finder layout
    --reverse* # Synonym for --layout=reverse
    --no-reverse* # Reset layout to --layout=default
    --margin*: list<fzf-size-item> # Screen margin (TRBL | TB,RL | T,RL,B | T,R,B,L)
    --no-margin* # Reset screen margin to zero
    --padding*: list<fzf-size-item> # Padding inside border (TRBL | TB,RL | T,RL,B | T,R,B,L)
    --no-padding* # Reset inner border padding to zero
    --border?*: string@$fzf_borders_no_inline # Draw border around finder
    --no-border* # Remove outer border
    --border-label*: string # Label to print on outer border
    --no-border-label* # Clear outer border label
    --border-label-pos*: fzf-label-pos # Position of outer border label
    --list-border?*: string@$fzf_list_borders # Draw border around list section
    --no-list-border* # Remove list section border
    --list-label*: string # Label to print on list border
    --no-list-label* # Clear list border label
    --list-label-pos*: fzf-label-pos # Position of list border label
    --input-border?*: string@$fzf_borders_no_inline # Draw border around input section
    --no-input-border* # Remove input section border
    --input-label*: string # Label to print on input border
    --no-input-label* # Clear input border label
    --input-label-pos*: fzf-label-pos # Position of input border label
    --no-input* # Disable and hide the input section
    --info*: fzf-info-spec # Finder info style (default|right|hidden|inline[:SEP]|inline-right[:SEP])
    --no-info* # Hide finder info (synonym for --info=hidden)
    --inline-info* # Display finder info inline (synonym for --info=inline)
    --no-inline-info* # Reset inline info to default info line
    --info-command*: string@(script sh) # Shell command to generate the finder info line
    --no-info-command* # Clear custom --info-command
    --separator*: string # Draw horizontal separator on info line using given string
    --no-separator* # Hide info line horizontal separator
    --scrollbar?*: string # Scrollbar character(s) for list and preview
    --no-scrollbar* # Hide scrollbar
    --prompt*: string # Input prompt string
    --pointer*: string # Pointer string for the current line
    --marker*: string # Multi-select marker string
    --marker-multi-line*: string # Multi-select marker for multi-line entries (3 chars: top/mid/bot)
    --gutter*: string # Gutter character on the left column
    --gutter-raw*: string # Gutter character in raw mode
    --ghost*: string # Ghost text displayed when the input is empty
    --ellipsis*: string # Ellipsis string for truncated lines
    --tabstop*: int # Number of spaces for a tab character
    --highlight-line* # Highlight the whole current line
    --no-highlight-line* # Highlight only text on the current line
    --wrap?*: string@$fzf_wrap_modes # Enable line wrap (char or word)
    --no-wrap* # Disable line wrap
    --wrap-word* # Enable word-boundary line wrap
    --no-wrap-word* # Disable word-boundary line wrap
    --wrap-sign*: string # Indicator string for wrapped lines
    --multi-line* # Display multi-line items across multiple rows
    --no-multi-line* # Flatten items onto single lines
    --raw* # Enable raw mode (show non-matching items dimmed)
    --no-raw* # Disable raw mode
    --gap?*: int # Render empty gap lines between items
    --no-gap* # Remove empty gap lines between items
    --gap-line?*: string # Draw horizontal divider string on each gap line
    --no-gap-line* # Clear gap line divider string
    --clear* # Clear finder interface on exit
    --no-clear* # Do not clear finder interface on exit
    --unicode* # Use Unicode box-drawing characters and spinner
    --no-unicode* # Use ASCII characters instead of Unicode
    --ambidouble* # Treat East Asian ambiguous-width characters as double-width
    --no-ambidouble* # Treat East Asian ambiguous-width characters as single-width

    --header*: string # Sticky header string printed next to info
    --no-header* # Clear sticky header string
    --header-lines*: int # Treat the first N lines of input as sticky header
    --no-header-lines* # Reset --header-lines to 0
    --header-first* # Print header before the prompt line
    --no-header-first* # Print header in standard position
    --header-border?*: string@$fzf_borders # Draw border around header section
    --no-header-border* # Remove header section border
    --header-lines-border?*: string@$fzf_borders # Draw border around --header-lines section
    --no-header-lines-border* # Remove separate --header-lines border
    --header-label*: string # Label to print on header border
    --no-header-label* # Clear header border label
    --header-label-pos*: fzf-label-pos # Position of header border label
    --footer*: string # Sticky footer string
    --no-footer* # Clear sticky footer string
    --footer-border?*: string@$fzf_borders # Draw border around footer section
    --no-footer-border* # Remove footer section border
    --footer-label*: string # Label to print on footer border
    --no-footer-label* # Clear footer border label
    --footer-label-pos*: fzf-label-pos # Position of footer border label

    --preview*: string@(script sh) # Shell command to preview highlighted line ({})
    --no-preview* # Disable preview command
    --preview-window*: fzf-preview-window # Preview window layout, size, border, wrap, and scroll offset
    --preview-border?*: string@$fzf_borders_no_inline # Short for --preview-window=border-STYLE
    --no-preview-border* # Remove preview window border
    --preview-label*: string # Label to print on preview window border
    --no-preview-label* # Clear preview window border label
    --preview-label-pos*: fzf-label-pos # Position of preview border label
    --preview-wrap-sign*: string # Indicator string for wrapped preview lines

    --history*: path # History file path
    --no-history* # Disable query history file
    --history-size*: int # Maximum number of entries in history file
    --with-shell*: string # Shell command and flags used to run child processes
    --listen?*: fzf-listen-spec # Start HTTP server to receive actions ([ADDR:]PORT)
    --listen-unsafe?*: fzf-listen-spec # Start HTTP server allowing remote process execution ([ADDR:]PORT)
    --no-listen* # Disable HTTP action server
    --no-listen-unsafe* # Disable unsafe HTTP action server
    --walker*: list<string@$fzf_walker_opts> # Built-in directory walker options
    --walker-root*: ...directory # List of directories to walk
    --walker-skip*: list<string> # Comma-separated list of directory names to skip
    --threads*: int # Number of worker threads to use
    --bench*: duration # Run non-interactive benchmark for given duration
    --profile-cpu*: path # Write Go CPU profile to file
    --profile-mem*: path # Write Go memory profile to file
    --profile-block*: path # Write Go blocking profile to file
    --profile-mutex*: path # Write Go mutex profile to file

    --bash # Set up bash key bindings and fuzzy completion
    --zsh # Set up zsh key bindings and fuzzy completion
    --fish # Set up fish key bindings and fuzzy completion
    --nushell # Set up nushell key bindings and integration
    --man # Print embedded man page to stdout
    --version # Display version information
)

# Command-line fuzzy finder
@example "Start `fzf` with a specified query" 'fzf -q "<query>"'
@example "Start `fzf` on entries that start with `core` and end with either `go`, `rb`, or `py`" 'fzf -q "^core go$ | rb$ | py$"'
@example "Start `fzf` on entries that do not match `pyc` and contain `travis`" "fzf -q '!pyc travis'"
@example "Case sensitive search" "fzf +i"
@example "Case insensitve search" "fzf -i"
@example "Run a preview command with fzf, specifiy a command inside the double quotes" 'fzf --preview "file {}"'
@example "Display border around fzf output" "fzf --border sharp"
export extern fzf [
    ...fzf-common-flags
    -d*: string # Field delimiter regex (default: AWK-style)
    -d<delim>*: string # Field delimiter regex (attached)
    --help(-h) # Display help message
]

# Run fzf in a tmux popup or split pane
export extern fzf-tmux [
    ...fzf-common-flags
    -p?: fzf-tmux-popup # Open in tmux popup window ([WIDTH[%][,HEIGHT[%]]])
    -p<popup>: fzf-tmux-popup # Open in tmux popup window (attached)
    -w?: fzf-tmux-dim # Popup window width (WIDTH[%])
    -w<width>: fzf-tmux-dim # Popup window width (attached)
    -h?: fzf-tmux-dim # Popup window height (HEIGHT[%])
    -h<height>: fzf-tmux-dim # Popup window height (attached)
    -x?: fzf-tmux-pos # Popup horizontal column position
    -x<col>: fzf-tmux-pos # Popup horizontal column position (attached)
    -y?: fzf-tmux-pos # Popup vertical row position
    -y<row>: fzf-tmux-pos # Popup vertical row position (attached)
    -u?: fzf-tmux-dim # Split tmux pane above ([HEIGHT[%]])
    -u<height>: fzf-tmux-dim # Split tmux pane above (attached)
    -d?: fzf-tmux-dim # Split tmux pane below ([HEIGHT[%]])
    -d<height>: fzf-tmux-dim # Split tmux pane below (attached)
    -l?: fzf-tmux-dim # Split tmux pane to the left ([WIDTH[%]])
    -l<width>: fzf-tmux-dim # Split tmux pane to the left (attached)
    -r?: fzf-tmux-dim # Split tmux pane to the right ([WIDTH[%]])
    -r<width>: fzf-tmux-dim # Split tmux pane to the right (attached)
    --help # Display fzf-tmux usage help
    --
    ...fzf_args: string@(argv-of fzf) # Arguments forwarded directly to fzf
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
