# Completions for Vim (`vim` and `vimdiff`), Vi IMproved text editor.
# NOTE: Exports `vim` and `vimdiff` only; intentionally does NOT export `view`
# so Nushell's built-in `view` command is never shadowed.

const vim_vimrc_specials = {
    NONE: "Skip all initializations and plugins"
    DEFAULTS: "Load defaults.vim without user vimrc"
    NORC: "Skip vimrc while still loading plugins"
}

const vim_viminfo_specials = {
    NONE: "Disable reading and writing .viminfo"
}

const vim_clientserver_backends = {
    socket: "Communicate via Unix domain socket server"
    x11: "Communicate via X11 window properties"
    mswin: "Communicate via Win32 window messages"
}

# Verbose level and/or log file glued to `-V[N][fname]`
type vim-verbose-spec = [level: int (file: path)? | file: path]

# Vimrc target path or special `NONE` / `DEFAULTS` / `NORC` keyword
type vim-rc-target = string@$vim_vimrc_specials | path

# Complete CLI option set shared by `vim` and `vimdiff`
type vim-common-flags = (
    -A                                            # Start in Arabic right-to-left mode
    -b                                            # Edit files in binary mode
    -c*: string                                   # Execute Ex command after loading first file
    "-c<cmd>"*: string                            # Execute glued Ex command after first file
    --cmd*: string                                # Execute Ex command before loading any vimrc
    -C                                            # Vi-compatible mode ('compatible')
    -d                                            # Start in diff mode (compare 2 to 8 files)
    -dev: string                                  # Open specified terminal I/O device
    -D                                            # Enter debugging mode on first startup command
    -e                                            # Start in Ex mode
    -E                                            # Start in improved Ex mode
    -es                                           # Start in silent batch Ex mode
    -Es                                           # Start in silent improved Ex mode
    -f                                            # Run GUI in foreground without forking
    -F                                            # Legacy Farsi flag (removed upstream)
    -g                                            # Start graphical gvim user interface
    --help(-h)                                    # Print help message and exit
    -?                                            # Print help message and exit
    -H                                            # Start in Hebrew right-to-left mode
    -i: string@$vim_viminfo_specials | path       # Use specified viminfo file (or NONE)
    -l                                            # Lisp mode ('lisp' and 'showmatch' enabled)
    -L                                            # List swap files or recover crashed session
    -m                                            # Disable writing modifications to files
    -M                                            # Disable buffer modifications and file writes
    -n                                            # Disable swap file (use memory only)
    -nb                                           # Connect to NetBeans external editor interface
    "-nb:": string                          # Connect to NetBeans at host:port:password
    -N                                            # Not fully Vi-compatible ('nocompatible')
    -o<count>?: int                               # Open N horizontal split windows (default 1/file)
    -O<count>?: int                               # Open N vertical split windows (default 1/file)
    -p<count>?: int                               # Open N tab pages (default 1/file)
    -P: string                                    # Open GUI inside MDI parent window title
    -q?: path                                     # QuickFix mode with optional error file
    "-q<errorfile>": path                         # QuickFix mode with glued error file
    -r?: path                                     # List swap files or recover specified file
    -R                                            # Read-only mode (like view)
    -s?: path                                     # Read Normal keys from script (or Ex silent mode)
    -S?: path                                     # Source session file after first file (Session.vim)
    -t: string                                    # Jump to file and position of ctags tag
    "-t<tag>": string                             # Jump to glued ctags tag
    -T: string                                    # Override terminal type ($TERM)
    -u: vim-rc-target                             # Use specified vimrc file (or NONE/DEFAULTS/NORC)
    -U: vim-rc-target                             # Use specified gvimrc file (or NONE)
    -v                                            # Start in Vi mode (prevent GUI startup)
    -V<spec>?: vim-verbose-spec                   # Verbose level and optional log file (-V[N][fname])
    -w: oneof<int, path>                          # Append recorded keys to file or set window height
    "-w<height>": int                             # Set initial window height
    -W: path                                      # Overwrite file with recorded typed keys
    -x                                            # Prompt for encryption key when reading/writing
    -X                                            # Do not connect to X11 server
    -Y                                            # Do not connect to Wayland compositor
    -y                                            # Start in modeless Easy mode (like evim)
    -Z                                            # Restricted mode (disable shell commands)
    --clean                                       # Factory defaults: skip vimrc, plugins, viminfo
    --clientserver: string@$vim_clientserver_backends # Select client-server IPC backend
    --display: string                             # Run GTK GUI on specified X11 display
    --echo-wid                                    # Echo GTK window ID on stdout
    --gui-dialog-file: path                       # Write GUI dialog text to file instead
    --literal                                     # Do not expand wildcards in file arguments
    --log: path                                   # Start channel/internal logging early to file
    --nofork                                      # Start GUI in foreground without forking
    --no-fork                                     # Start GUI in foreground without forking
    --noplugin                                    # Skip loading plugin scripts
    --not-a-term                                  # Suppress warning when stdio is not a tty
    --prg-name: string                            # Set GTK4 application program name
    --role: string                                # Set unique X11 window manager role
    --socketid: string                            # Embed GTK GUI inside XEmbed socket ID
    --windowid: string                            # Embed Win32 GUI inside parent HWND
    --startuptime: path                           # Write startup timing messages to file
    --stdio-channel                               # Use stdin and stdout as a Vim job channel
    --ttyfail                                     # Exit immediately if stdio is not a terminal
    --version                                     # Print version information and exit
    --serverlist                                  # List available Vim servers and exit
    --servername: string                          # Target or register as named Vim server
    --serversend: string                          # Send message to named Vim server
    --remote                                      # Edit files in target Vim server if running
    --remote-silent                               # Edit files in Vim server without warning
    --remote-wait                                 # Edit files in Vim server and wait for completion
    --remote-wait-silent                          # Edit files in Vim server and wait quietly
    --remote-tab                                  # Edit each file in a new tab on Vim server
    --remote-tab-silent                           # Edit files in tabs on Vim server quietly
    --remote-tab-wait                             # Edit files in tabs on Vim server and wait
    --remote-tab-wait-silent                      # Edit files in tabs on Vim server and wait quietly
    --remote-send: string                         # Send key sequence to Vim server and exit
    --remote-expr: string                         # Evaluate expression on Vim server and print result
    -display: string                              # Connect GUI or clipboard to X11 display
    -iconic                                       # Start GUI window minimized/iconified
    -background: string                           # Set GUI background color
    -bg: string                                   # Set GUI background color
    -foreground: string                           # Set GUI normal text foreground color
    -fg: string                                   # Set GUI normal text foreground color
    -font: string                                 # Set GUI normal text font
    -fn: string                                   # Set GUI normal text font
    -boldfont: string                             # Set GUI bold text font
    -italicfont: string                           # Set GUI italic text font
    -geometry: string                             # Set initial GUI window geometry (WxH+X+Y)
    -geom: string                                 # Set initial GUI window geometry (WxH+X+Y)
    -borderwidth: int                             # Set GUI window border width
    -bw: int                                      # Set GUI window border width
    -scrollbarwidth: int                          # Set GUI scrollbar width
    -sw: int                                      # Set GUI scrollbar width
    -reverse                                      # Enable reverse video in GUI
    -rv                                           # Enable reverse video in GUI
    +reverse                                      # Disable reverse video in GUI
    +rv                                           # Disable reverse video in GUI
    -xrm*: string                                 # Set X11 resource specification
    -register                                     # Register gvim for Windows OLE automation
    -unregister                                   # Unregister gvim from Windows OLE
    +*                                            # Position cursor on last line of first file
    "+/<pattern>"*: string                        # Position cursor on first match of pattern
    "+<cmd>"*: string                             # Jump to line number or execute Ex command
)

# Edit files in Vim (Vi IMproved)
@example "Open a file" "vim <path_to_file>"
@example "Open a file at a specified line number" "vim +<line_number> <path_to_file>"
export extern vim [
    ...vim-common-flags
    --
    ...files: path                                # Files to edit (or - to read text from stdin)
]

# Compare and merge 2 to 8 files side by side in Vim diff mode
@example "Open two files and show the differences" "vimdiff <path_to_file1> <path_to_file2>"
export extern vimdiff [
    ...vim-common-flags
    --
    ...files: path                                # Files to compare in diff mode
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
