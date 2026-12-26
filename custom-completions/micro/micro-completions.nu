# Completions for Micro (`micro`), a modern intuitive terminal text editor.

const micro_bools = {
    true: "Enable option"
    false: "Disable option"
    on: "Enable option"
    off: "Disable option"
}

const micro_plugin_actions = {
    install: "Install one or more plugins from channel"
    remove: "Uninstall one or more installed plugins"
    update: "Update named plugins (or all installed plugins)"
    search: "Search available plugins by keyword"
    list: "List currently installed plugins"
    available: "List all plugins available in configured channels"
}

const micro_clipboards = {
    external: "System clipboard via xclip/xsel/wl-copy/pbcopy"
    terminal: "Terminal OSC 52 clipboard escape sequences"
    internal: "Internal process-local clipboard only"
}

const micro_fileformats = {
    unix: "LF (\\n) Unix line endings"
    dos: "CRLF (\\r\\n) Windows/DOS line endings"
}

const micro_splits = {
    hsplit: "Open help in a horizontal split"
    vsplit: "Open help in a vertical split"
}

const micro_brace_styles = {
    underline: "Underline matching bracket"
    highlight: "Highlight matching bracket background"
}

const micro_multiopen = {
    tab: "Open each startup file in its own tab"
    hsplit: "Open startup files in horizontal splits"
    vsplit: "Open startup files in vertical splits"
}

const micro_reload_modes = {
    prompt: "Ask before reloading externally modified buffer"
    auto: "Automatically reload externally modified buffer"
    disabled: "Ignore external file changes on disk"
}

const micro_truecolor = {
    auto: "Detect 24-bit color support from $COLORTERM"
    on: "Force 24-bit RGB true color output"
    off: "Restrict palette to 256/16 terminal colors"
}

const micro_encodings = {
    "utf-8": "UTF-8 Unicode encoding"
    "utf-16be": "UTF-16 big-endian encoding"
    "utf-16le": "UTF-16 little-endian encoding"
    "iso-8859-1": "Latin-1 Western European encoding"
    "windows-1252": "Windows-1252 Western European encoding"
    "shift_jis": "Shift_JIS Japanese encoding"
    "euc-jp": "EUC-JP Japanese encoding"
    "euc-kr": "EUC-KR Korean encoding"
    "gb18030": "GB18030 Chinese encoding"
    "koi8-r": "KOI8-R Cyrillic encoding"
}

const micro_colorschemes = {
    default: "Default colorscheme (monokai)"
    monokai: "256-color Monokai dark theme"
    zenburn: "256-color Zenburn low-contrast dark theme"
    gruvbox: "256-color Gruvbox retro groove theme"
    darcula: "256-color JetBrains Darcula dark theme"
    twilight: "256-color Twilight dark theme"
    railscast: "256-color Railscasts dark theme"
    bubblegum: "256-color Bubblegum light theme"
    simple: "16-color terminal-palette theme"
    solarized: "16-color Solarized palette theme"
    "cmc-16": "16-color CMC theme"
    geany: "16-color Geany theme"
    "solarized-tc": "True-color Solarized theme"
    "atom-dark": "True-color Atom One Dark theme"
    "cmc-tc": "True-color CMC theme"
    "gruvbox-tc": "True-color Gruvbox theme"
    "material-tc": "True-color Material Design theme"
}

type micro-bool = string@$micro_bools
type micro-autosave = string@$micro_bools | number
type micro-colorscheme = string@$micro_colorschemes | string
type micro-encoding = string@$micro_encodings | string

# Line and optional column coordinate for `+LINE[:COL]`
type micro-line-col = [line: int (":" col: int)?]

# File path with optional `:LINE[:COL]` cursor position
type micro-file-location = [file: path (":" line: int (":" col: int)?)?]

# Edit files or manage plugins in the Micro terminal text editor
@example "Open a file" "micro <path_to_file>"
export extern micro [
    -clean                                          # Clean configuration directory and exit
    --clean                                         # Clean configuration directory and exit
    -config-dir: directory                          # Custom path for configuration directory
    --config-dir: directory                         # Custom path for configuration directory
    -options                                        # Show help for all settings and exit
    --options                                       # Show help for all settings and exit
    -debug                                          # Enable debug logging to ./log.txt
    --debug                                         # Enable debug logging to ./log.txt
    -profile                                        # Write Go CPU profile to ./micro.prof
    --profile                                       # Write Go CPU profile to ./micro.prof
    -version                                        # Print version information and exit
    --version                                       # Print version information and exit
    -help                                           # Print usage help and exit
    --help(-h)                                      # Print usage help and exit
    -plugin: string@$micro_plugin_actions           # Run a plugin manager action
    --plugin: string@$micro_plugin_actions          # Run a plugin manager action
    -exec*: string                                  # Execute an editor command after startup
    --exec*: string                                 # Execute an editor command after startup
    -autoindent: micro-bool                         # Preserve indentation when starting a new line
    --autoindent: micro-bool                        # Preserve indentation when starting a new line
    -autosave: micro-autosave                       # Seconds between automatic background saves (0 disables)
    --autosave: micro-autosave                      # Seconds between automatic background saves (0 disables)
    -autosu: micro-bool                             # Automatically retry saving read-only files with sudo
    --autosu: micro-bool                            # Automatically retry saving read-only files with sudo
    -backup: micro-bool                             # Create automatic crash recovery backups of open buffers
    --backup: micro-bool                            # Create automatic crash recovery backups of open buffers
    -backupdir: directory                           # Directory for recovery backup files
    --backupdir: directory                          # Directory for recovery backup files
    -basename: micro-bool                           # Show only file basename instead of path in statusline
    --basename: micro-bool                          # Show only file basename instead of path in statusline
    -clipboard: string@$micro_clipboards            # Clipboard integration backend
    --clipboard: string@$micro_clipboards           # Clipboard integration backend
    -colorcolumn: int                               # Column index at which to draw vertical ruler (0 disables)
    --colorcolumn: int                              # Column index at which to draw vertical ruler (0 disables)
    -colorscheme: micro-colorscheme                 # Editor syntax and UI colorscheme name
    --colorscheme: micro-colorscheme                # Editor syntax and UI colorscheme name
    -cursorline: micro-bool                         # Highlight the line containing the cursor
    --cursorline: micro-bool                        # Highlight the line containing the cursor
    -detectlimit: int                               # Max header lines scanned for filetype signature regex
    --detectlimit: int                              # Max header lines scanned for filetype signature regex
    -diffgutter: micro-bool                         # Display git modification markers in the line gutter
    --diffgutter: micro-bool                        # Display git modification markers in the line gutter
    -divchars: string                               # Two-character vertical and horizontal split divider pair
    --divchars: string                              # Two-character vertical and horizontal split divider pair
    -divreverse: micro-bool                         # Reverse colors on split divider characters
    --divreverse: micro-bool                        # Reverse colors on split divider characters
    -encoding: micro-encoding                       # Character encoding used to read and write buffer
    --encoding: micro-encoding                      # Character encoding used to read and write buffer
    -eofnewline: micro-bool                         # Ensure trailing newline at end of file on save
    --eofnewline: micro-bool                        # Ensure trailing newline at end of file on save
    -fakecursor: micro-bool                         # Draw reverse-video fake cursor for slow consoles
    --fakecursor: micro-bool                        # Draw reverse-video fake cursor for slow consoles
    -fastdirty: micro-bool                          # Skip hashing unchanged buffers for modified indicator
    --fastdirty: micro-bool                         # Skip hashing unchanged buffers for modified indicator
    -fileformat: string@$micro_fileformats          # Line ending format for buffer
    --fileformat: string@$micro_fileformats         # Line ending format for buffer
    -filetype: string                               # Override syntax and buffer file type
    --filetype: string                              # Override syntax and buffer file type
    -helpsplit: string@$micro_splits                # Split orientation when opening built-in help pages
    --helpsplit: string@$micro_splits               # Split orientation when opening built-in help pages
    -hlsearch: micro-bool                           # Highlight all matches of current search pattern
    --hlsearch: micro-bool                          # Highlight all matches of current search pattern
    -hltaberrors: micro-bool                        # Highlight mixed tab/space indentation errors
    --hltaberrors: micro-bool                       # Highlight mixed tab/space indentation errors
    -hltrailingws: micro-bool                       # Highlight trailing whitespace at end of lines
    --hltrailingws: micro-bool                      # Highlight trailing whitespace at end of lines
    -ignorecase: micro-bool                         # Perform case-insensitive regular expression searches
    --ignorecase: micro-bool                        # Perform case-insensitive regular expression searches
    -incsearch: micro-bool                          # Jump incrementally to matches while typing search
    --incsearch: micro-bool                         # Jump incrementally to matches while typing search
    -indentchar: string                             # Character displayed to visualize indentation
    --indentchar: string                            # Character displayed to visualize indentation
    -infobar: micro-bool                            # Display command and message info bar at bottom
    --infobar: micro-bool                           # Display command and message info bar at bottom
    -keepautoindent: micro-bool                     # Retain auto-inserted whitespace on blank lines
    --keepautoindent: micro-bool                    # Retain auto-inserted whitespace on blank lines
    -keymenu: micro-bool                            # Display nano-style keybinding menu at bottom
    --keymenu: micro-bool                           # Display nano-style keybinding menu at bottom
    -lockbindings: micro-bool                       # Prevent plugins from overriding user keybindings
    --lockbindings: micro-bool                      # Prevent plugins from overriding user keybindings
    -matchbrace: micro-bool                         # Indicate matching bracket near cursor
    --matchbrace: micro-bool                        # Indicate matching bracket near cursor
    -matchbraceleft: micro-bool                     # Match bracket to the left of cursor before right
    --matchbraceleft: micro-bool                    # Match bracket to the left of cursor before right
    -matchbracestyle: string@$micro_brace_styles    # Visual style for matching brackets
    --matchbracestyle: string@$micro_brace_styles   # Visual style for matching brackets
    -mkparents: micro-bool                          # Create missing parent directories automatically on save
    --mkparents: micro-bool                         # Create missing parent directories automatically on save
    -mouse: micro-bool                              # Enable terminal mouse click, drag, and wheel events
    --mouse: micro-bool                             # Enable terminal mouse click, drag, and wheel events
    -multiopen: string@$micro_multiopen             # Layout used when opening multiple files at startup
    --multiopen: string@$micro_multiopen            # Layout used when opening multiple files at startup
    -pageoverlap: int                               # Lines of context kept visible on PageUp/PageDown
    --pageoverlap: int                              # Lines of context kept visible on PageUp/PageDown
    -parsecursor: micro-bool                        # Parse FILE:LINE[:COL] suffixes in file arguments
    --parsecursor: micro-bool                       # Parse FILE:LINE[:COL] suffixes in file arguments
    -paste: micro-bool                              # Treat typed input as literal paste without autoindent
    --paste: micro-bool                             # Treat typed input as literal paste without autoindent
    -permbackup: micro-bool                         # Keep backup files permanently instead of deleting
    --permbackup: micro-bool                        # Keep backup files permanently instead of deleting
    -pluginchannels: string                         # Plugin channel JSON manifest URL
    --pluginchannels: string                        # Plugin channel JSON manifest URL
    -pluginrepos: string                            # Additional third-party plugin repository URL
    --pluginrepos: string                           # Additional third-party plugin repository URL
    -readonly: micro-bool                           # Prevent editing and saving modifications to buffer
    --readonly: micro-bool                          # Prevent editing and saving modifications to buffer
    -relativeruler: micro-bool                      # Display line numbers relative to cursor line
    --relativeruler: micro-bool                     # Display line numbers relative to cursor line
    -reload: string@$micro_reload_modes             # Behavior when open file changes on disk
    --reload: string@$micro_reload_modes            # Behavior when open file changes on disk
    -rmtrailingws: micro-bool                       # Strip trailing whitespace automatically on save
    --rmtrailingws: micro-bool                      # Strip trailing whitespace automatically on save
    -ruler: micro-bool                              # Display line number gutter on left side
    --ruler: micro-bool                             # Display line number gutter on left side
    -savecursor: micro-bool                         # Restore last cursor location when reopening files
    --savecursor: micro-bool                        # Restore last cursor location when reopening files
    -savehistory: micro-bool                        # Persist command and search history across sessions
    --savehistory: micro-bool                       # Persist command and search history across sessions
    -saveundo: micro-bool                           # Persist undo history to disk across sessions
    --saveundo: micro-bool                          # Persist undo history to disk across sessions
    -scrollbar: micro-bool                          # Display vertical scrollbar beside buffer view
    --scrollbar: micro-bool                         # Display vertical scrollbar beside buffer view
    -scrollbarchar: string                          # Character used to draw vertical scrollbar thumb
    --scrollbarchar: string                         # Character used to draw vertical scrollbar thumb
    -scrollmargin: int                              # Minimum context lines kept above and below cursor
    --scrollmargin: int                             # Minimum context lines kept above and below cursor
    -scrollspeed: int                               # Lines scrolled per mouse wheel tick
    --scrollspeed: int                              # Lines scrolled per mouse wheel tick
    -showchars: string                              # Spec of invisible whitespace characters to render
    --showchars: string                             # Spec of invisible whitespace characters to render
    -smartpaste: micro-bool                         # Adjust leading indentation automatically when pasting
    --smartpaste: micro-bool                        # Adjust leading indentation automatically when pasting
    -softwrap: micro-bool                           # Visually wrap long lines without inserting newlines
    --softwrap: micro-bool                          # Visually wrap long lines without inserting newlines
    -splitbottom: micro-bool                        # Open new horizontal splits below active pane
    --splitbottom: micro-bool                       # Open new horizontal splits below active pane
    -splitright: micro-bool                         # Open new vertical splits to right of active pane
    --splitright: micro-bool                        # Open new vertical splits to right of active pane
    -statusformatl: string                          # Left-aligned statusline format template
    --statusformatl: string                         # Left-aligned statusline format template
    -statusformatr: string                          # Right-aligned statusline format template
    --statusformatr: string                         # Right-aligned statusline format template
    -statusline: micro-bool                         # Display statusline at bottom of each pane
    --statusline: micro-bool                        # Display statusline at bottom of each pane
    -sucmd: string                                  # Privilege escalation command used by autosu (e.g. sudo)
    --sucmd: string                                 # Privilege escalation command used by autosu (e.g. sudo)
    -syntax: micro-bool                             # Enable syntax highlighting for buffers
    --syntax: micro-bool                            # Enable syntax highlighting for buffers
    -tabalways: micro-bool                          # Indent with tab key regardless of cursor column
    --tabalways: micro-bool                         # Indent with tab key regardless of cursor column
    -tabhighlight: micro-bool                       # Use reverse highlight for active tab in tabbar
    --tabhighlight: micro-bool                      # Use reverse highlight for active tab in tabbar
    -tabmovement: micro-bool                        # Navigate across leading tab-sized space chunks
    --tabmovement: micro-bool                       # Navigate across leading tab-sized space chunks
    -tabreverse: micro-bool                         # Use reverse video colors for the top tabbar
    --tabreverse: micro-bool                        # Use reverse video colors for the top tabbar
    -tabsize: int                                   # Display width and indent width of a tab stop
    --tabsize: int                                  # Display width and indent width of a tab stop
    -tabstospaces: micro-bool                       # Insert spaces instead of literal tab characters
    --tabstospaces: micro-bool                      # Insert spaces instead of literal tab characters
    -truecolor: string@$micro_truecolor             # 24-bit RGB true-color terminal mode
    --truecolor: string@$micro_truecolor            # 24-bit RGB true-color terminal mode
    -useprimary: micro-bool                         # Mirror selection to X11 primary clipboard
    --useprimary: micro-bool                        # Mirror selection to X11 primary clipboard
    -wordwrap: micro-bool                           # Wrap soft-wrapped lines at word boundaries
    --wordwrap: micro-bool                          # Wrap soft-wrapped lines at word boundaries
    -xterm: micro-bool                              # Assume xterm terminal capabilities ignoring terminfo
    --xterm: micro-bool                             # Assume xterm terminal capabilities ignoring terminfo
    "+/<regex>"*: string                            # Search for regex upon opening buffer
    "+<pos>"*: micro-line-col                       # Start cursor at LINE[:COL] upon opening
    --
    ...files: micro-file-location                   # Files to open (or plugin names with -plugin)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
