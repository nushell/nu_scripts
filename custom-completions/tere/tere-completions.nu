# Completions for tere, in the completion language.

const tere_file_modes = {
    ignore: "List files and folders, but match only folders when searching (default)",
    i: "Short alias for ignore",
    hide: "Hide files and display only folders",
    h: "Short alias for hide",
    match: "List and match both files and folders when searching",
    m: "Short alias for match",
}

const tere_sort_modes = {
    name: "Sort directory listing alphabetically by name (default)",
    created: "Sort directory listing by creation time",
    modified: "Sort directory listing by modification time",
}

const tere_mouse_modes = {
    on: "Enable mouse click navigation",
    off: "Disable mouse navigation (default)",
}

const tere_autocd_modes = {
    off: "Disable automatic directory entry on single match",
}

const tere_contexts = {
    None: "Apply mapping when no more specific context applies",
    Searching: "Apply mapping only while a search query is active",
    NotSearching: "Apply mapping only while not searching",
}

const tere_actions = {
    ChangeDir: "Enter directory under the cursor",
    ChangeDirParent: "Go to the parent directory",
    ChangeDirHome: "Go to the home directory",
    ChangeDirRoot: "Go to the root directory",
    ChangeDirAndExit: "Enter the directory under the cursor and exit",
    CursorUp: "Move the cursor up by one step",
    CursorDown: "Move the cursor down by one step",
    CursorUpScreen: "Move the cursor up by one screenful",
    CursorDownScreen: "Move the cursor down by one screenful",
    CursorTop: "Move the cursor to the first item in the listing",
    CursorBottom: "Move the cursor to the last item in the listing",
    EraseSearchChar: "Erase one character from the search",
    ClearSearch: "Clear the search",
    ChangeFilterSearchMode: "Toggle the filter-search mode",
    ChangeCaseSensitiveMode: "Change the case-sensitive mode",
    ChangeGapSearchMode: "Change the gap-search mode",
    ChangeSortMode: "Change the sorting mode",
    RefreshListing: "Refresh the directory listing",
    Help: "Show the help screen",
    Exit: "Exit the program",
    ExitWithoutCd: "Exit the program without changing the working directory",
    None: "Disable this mapping",
}

# Open provider of common crokey key combinations so arbitrary keys remain valid under `--strict`.
@refresh once
def tere-keys []: nothing -> table<value: string, description: string> {
    [
        {value: "enter", description: "Enter key"}
        {value: "esc", description: "Escape key"}
        {value: "space", description: "Space bar"}
        {value: "backspace", description: "Backspace key"}
        {value: "tab", description: "Tab key"}
        {value: "up", description: "Up arrow"}
        {value: "down", description: "Down arrow"}
        {value: "left", description: "Left arrow"}
        {value: "right", description: "Right arrow"}
        {value: "home", description: "Home key"}
        {value: "end", description: "End key"}
        {value: "pageup", description: "Page Up key"}
        {value: "pagedown", description: "Page Down key"}
        {value: "alt-enter", description: "Alt + Enter"}
        {value: "alt-h", description: "Alt + H"}
        {value: "alt-j", description: "Alt + J"}
        {value: "alt-k", description: "Alt + K"}
        {value: "alt-l", description: "Alt + L"}
        {value: "alt-u", description: "Alt + U"}
        {value: "alt-d", description: "Alt + D"}
        {value: "alt-g", description: "Alt + G"}
        {value: "alt-shift-g", description: "Alt + Shift + G"}
        {value: "alt-f", description: "Alt + F"}
        {value: "alt-c", description: "Alt + C"}
        {value: "alt-s", description: "Alt + S"}
        {value: "alt-r", description: "Alt + R"}
        {value: "alt-q", description: "Alt + Q"}
        {value: "alt-up", description: "Alt + Up arrow"}
        {value: "alt-down", description: "Alt + Down arrow"}
        {value: "ctrl-c", description: "Ctrl + C"}
        {value: "ctrl-d", description: "Ctrl + D"}
        {value: "ctrl-f", description: "Ctrl + F"}
        {value: "ctrl-h", description: "Ctrl + H"}
        {value: "ctrl-j", description: "Ctrl + J"}
        {value: "ctrl-k", description: "Ctrl + K"}
        {value: "ctrl-l", description: "Ctrl + L"}
        {value: "ctrl-r", description: "Ctrl + R"}
        {value: "ctrl-u", description: "Ctrl + U"}
        {value: "ctrl-x", description: "Ctrl + X"}
        {value: "ctrl-space", description: "Ctrl + Space"}
        {value: "ctrl-home", description: "Ctrl + Home"}
        {value: "ctrl-alt-h", description: "Ctrl + Alt + H"}
    ]
}

# One `key:action` or `key:context:action` shortcut mapping.
type tere-keymap = [
    key: string@tere-keys ":" (context: string@$tere_contexts ":")? action: string@$tere_actions
]

# Terminal file explorer for fast directory navigation.
export extern tere [
    (
        --filter-search(-f)              # Show only items matching the search in listing
        | --no-filter-search(-F)         # Show all items in the listing even when searching (default)
    )*
    (
        --files(-l): string@$tere_file_modes  # How to handle files while searching
        | --folders-only(-d)                  # Hide files (deprecated alias for --files hide)
        | --no-folders-only(-D)               # Show files (deprecated alias for --files ignore)
    )*
    (
        --case-sensitive(-s)             # Enable case-sensitive search
        | --ignore-case(-i)              # Ignore case when searching
        | --smart-case(-S)               # Smart case search (default)
    )*
    (
        --gap-search(-g)                 # Match from beginning and allow gaps (default)
        | --gap-search-anywhere(-G)      # Match anywhere in name and allow gaps
        | --normal-search(-n)            # Match consecutive characters from beginning
        | --normal-search-anywhere(-N)   # Match consecutive characters anywhere in name
        | --no-gap-search                # Match consecutive from beginning (deprecated alias)
    )*
    --map(-m)*: list<tere-keymap>                      # Map one or more keyboard shortcuts
    --clear-default-keymap                             # Do not load the default keyboard mapping
    --sort*: string@$tere_sort_modes                   # Select listing sort order
    --autocd-timeout*: [int | string@$tere_autocd_modes]  # Auto-cd timeout in ms or 'off' (default 200)
    --history-file: path                               # Save visited-folder history to this path ('' disables)
    --mouse*: string@$tere_mouse_modes                 # Enable or disable mouse navigation
    --skip-first-run-prompt                            # Skip the first-run shell setup prompt
    --help(-h)                                         # Print help information
    --version(-V)                                      # Print version information
]
