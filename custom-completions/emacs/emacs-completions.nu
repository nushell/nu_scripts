# Completions for GNU Emacs (`emacs` and `emacsclient`).

const emacs_color_modes = {
    auto: "Detect terminal color support automatically"
    always: "Force color output on character terminals"
    never: "Disable color output on character terminals"
    no: "Disable color output on character terminals"
    yes: "Enable default 8-color ANSI mode"
    ansi8: "Use standard 8-color ANSI palette"
}

const emacs_dump_modes = {
    pdump: "Dump portable Emacs state file"
    pbootstrap: "Bootstrap portable dumper image"
}

# Line and optional column coordinate for `+LINE[:COLUMN]`
type emacs-line-col = [line: int (":" column: int)?]

# Terminal color mode name or integer color count for `--color[=MODE]`
type emacs-color-mode = string@$emacs_color_modes | int | string

# Active Emacs server sockets discovered via `ls` from `$XDG_RUNTIME_DIR/emacs`
def emacs-sockets []: nothing -> table<value: string, description: string> {
    let dir = if ($env.XDG_RUNTIME_DIR? | default "") != "" {
        $env.XDG_RUNTIME_DIR | path join emacs
    } else {
        ""
    }
    if $dir == "" { return [] }
    try {
        %ls -a $dir
        | where { ($in.name | path basename) !~ '^\.' }
        | each {|entry|
            {
                value: ($entry.name | path basename)
                description: "Emacs server socket"
            }
        }
    } catch {
        []
    }
}

# Run GNU Emacs, the extensible self-documenting text editor
@prefix
@example "Start Emacs and open a file" "emacs <path_to_file>"
@example "Open a file at a specified line number" "emacs +<line_number> <path_to_file>"
@example "Run an Emacs Lisp file as a script" "emacs --script <path_to_file_el>"
@example "Start Emacs in console mode (without an X window)" "emacs -nw"
@example "Start an Emacs server in the background (accessible via `emacsclient`)" "emacs --daemon"
export extern emacs [
    --batch                                     # Non-interactive batch mode (implies -q)
    -batch                                      # Non-interactive batch mode (implies -q)
    --chdir: directory                          # Change working directory before startup
    -chdir: directory                           # Change working directory before startup
    --daemon[=]: string                         # Start (optionally named) server in background
    -daemon[=]: string                          # Start (optionally named) server in background
    --bg-daemon[=]: string                      # Start (optionally named) server in background
    -bg-daemon[=]: string                       # Start (optionally named) server in background
    --fg-daemon[=]: string                      # Start (optionally named) server in foreground
    -fg-daemon[=]: string                       # Start (optionally named) server in foreground
    --debug-init                                # Enable Elisp debugger for init file errors
    -debug-init                                 # Enable Elisp debugger for init file errors
    --display(-d): string                       # Use specified X11 or Wayland display
    -display: string                            # Use specified X11 or Wayland display
    --dump-file: path                           # Load dumped Emacs state from file
    -dump-file: path                            # Load dumped Emacs state from file
    --fingerprint                               # Print pdumper build fingerprint and exit
    -fingerprint                                # Print pdumper build fingerprint and exit
    --module-assertions                         # Enable dynamic module runtime assertions
    -module-assertions                          # Enable dynamic module runtime assertions
    --seccomp: path                             # Load Seccomp BPF syscall filter from file
    -seccomp: path                              # Load Seccomp BPF syscall filter from file
    --no-seccomp                                # Disable default Seccomp sandbox filter
    --no-build-details                          # Omit build timestamps and host details
    -no-build-details                           # Omit build timestamps and host details
    --no-comp-spawn                             # Disable native-compilation subprocesses
    -no-comp-spawn                              # Disable native-compilation subprocesses
    --no-desktop                                # Do not reload saved desktop session
    -no-desktop                                 # Do not reload saved desktop session
    --no-init-file(-q)                          # Load neither ~/.emacs nor default.el
    -no-init-file                               # Load neither ~/.emacs nor default.el
    --no-loadup                                 # Do not load loadup.el into bare Emacs
    -nl                                         # Do not load loadup.el into bare Emacs
    --no-site-file                              # Do not load site-start.el
    -no-site-file                               # Do not load site-start.el
    --no-site-lisp                              # Do not add site-lisp directories to load-path
    -nsl                                        # Do not add site-lisp directories to load-path
    --no-splash                                 # Do not display startup splash screen
    -no-splash                                  # Do not display startup splash screen
    --no-x-resources                            # Do not load X11 resources
    -no-x-resources                             # Do not load X11 resources
    --no-window-system(--no-windows)            # Run in terminal, ignoring $DISPLAY
    -nw                                         # Run in terminal, ignoring $DISPLAY
    --init-directory: directory                 # Directory to search for Emacs init files
    -init-directory: directory                  # Directory to search for Emacs init files
    --quick(-Q)                                 # Bare startup (-q --no-site-file --no-splash)
    -quick                                      # Bare startup (-q --no-site-file --no-splash)
    --script: path                              # Run file non-interactively as Elisp script
    -script: path                               # Run file non-interactively as Elisp script
    -x: path                                    # Shebang script execution (-Q --script)
    --terminal(-t): path                        # Use specified tty device for terminal I/O
    --user(-u): string@users                    # Load ~USER init file instead of your own
    -user: string@users                         # Load ~USER init file instead of your own
    --temacs: string@$emacs_dump_modes          # Internal pdumper dump mode
    -temacs: string@$emacs_dump_modes           # Internal pdumper dump mode
    --directory(-L)*: path                      # Prepend (or :DIR append) directory to load-path
    -directory*: path                           # Prepend (or :DIR append) directory to load-path
    --eval*: string                             # Evaluate Emacs Lisp expression
    -eval*: string                              # Evaluate Emacs Lisp expression
    --execute*: string                          # Evaluate Emacs Lisp expression
    -execute*: string                           # Evaluate Emacs Lisp expression
    --file*: path                               # Visit file using find-file
    -file*: path                                # Visit file using find-file
    --find-file*: path                          # Visit file using find-file
    -find-file*: path                           # Visit file using find-file
    --visit*: path                              # Visit file using find-file
    -visit*: path                               # Visit file using find-file
    --funcall(-f)*: string                      # Call Emacs Lisp function with no arguments
    -funcall*: string                           # Call Emacs Lisp function with no arguments
    --insert*: path                             # Insert contents of file into current buffer
    -insert*: path                              # Insert contents of file into current buffer
    --load(-l)*: path                           # Load Emacs Lisp file via load function
    -load*: path                                # Load Emacs Lisp file via load function
    --kill                                      # Exit without asking for confirmation
    -kill                                       # Exit without asking for confirmation
    --color[=]: emacs-color-mode                # Override color mode for character terminals
    -color[=]: emacs-color-mode                 # Override color mode for character terminals
    --background-color: string                  # Set window background color
    -bg: string                                 # Set window background color
    -background: string                         # Set window background color
    --foreground-color: string                  # Set window foreground color
    -fg: string                                 # Set window foreground color
    -foreground: string                         # Set window foreground color
    --basic-display(-D)                         # Disable display features for debugging
    -basic-display                              # Disable display features for debugging
    --border-color: string                      # Set main frame border color
    -bd: string                                 # Set main frame border color
    --border-width: int                         # Set width of main frame border in pixels
    -bw: int                                    # Set width of main frame border in pixels
    --cursor-color: string                      # Set text cursor color
    -cr: string                                 # Set text cursor color
    --mouse-color: string                       # Set mouse pointer color
    -ms: string                                 # Set mouse pointer color
    --font: string                              # Set default fixed-width font
    -fn: string                                 # Set default fixed-width font
    -font: string                               # Set default fixed-width font
    --fullheight                                # Make initial frame as tall as the screen
    -fh                                         # Make initial frame as tall as the screen
    --fullscreen                                # Make initial frame fullscreen
    -fs                                         # Make initial frame fullscreen
    --fullwidth                                 # Make initial frame as wide as the screen
    -fw                                         # Make initial frame as wide as the screen
    --maximized                                 # Make initial frame maximized
    -mm                                         # Make initial frame maximized
    --geometry(-g): string                      # Set window size and position geometry
    -geometry: string                           # Set window size and position geometry
    --no-bitmap-icon                            # Do not use GNU picture for Emacs icon
    -nbi                                        # Do not use GNU picture for Emacs icon
    --iconic                                    # Start Emacs in iconified/minimized state
    -iconic                                     # Start Emacs in iconified/minimized state
    --internal-border: int                      # Set padding width between text and border
    -ib: int                                    # Set padding width between text and border
    --line-spacing: int                         # Set extra pixel space between text lines
    -lsp: int                                   # Set extra pixel space between text lines
    --name: string                              # Set resource name for initial Emacs frame
    -name: string                               # Set resource name for initial Emacs frame
    --no-blinking-cursor                        # Disable blinking cursor
    -nbc                                        # Disable blinking cursor
    --reverse-video(-r)                         # Swap foreground and background colors
    -rv                                         # Swap foreground and background colors
    -reverse                                    # Swap foreground and background colors
    --title(-T): string                         # Set title for initial Emacs frame
    -title: string                              # Set title for initial Emacs frame
    --vertical-scroll-bars                      # Enable vertical scroll bars
    -vb                                         # Enable vertical scroll bars
    --horizontal-scroll-bars                    # Enable horizontal scroll bars
    -hb                                         # Enable horizontal scroll bars
    --xrm*: string                              # Set additional X resource specification
    -xrm*: string                               # Set additional X resource specification
    --parent-id: string                         # Embed frame inside parent X window ID
    -parent-id: string                          # Embed frame inside parent X window ID
    --help                                      # Display help message and exit
    -help                                       # Display help message and exit
    --version                                   # Output version information and exit
    -version                                    # Output version information and exit
    "+<pos>"*: emacs-line-col                   # Go to LINE[:COLUMN] in next visited file
    --
    ...files: path                              # Files to visit
]

# Shared options for `emacsclient`
type emacsclient-common-flags = (
    --version(-V)                               # Print version info and exit
    --help(-H)                                  # Print usage help message and exit
    --tty(-t)                                   # Open new Emacs frame on current terminal
    --no-window-system                          # Open new Emacs frame on current terminal
    --nw                                        # Open new Emacs frame on current terminal
    -nw                                         # Open new Emacs frame on current terminal
    --create-frame(-c)                          # Create a new frame instead of current frame
    --reuse-frame(-r)                           # Reuse existing frame if any, else create one
    --frame-parameters(-F): string              # Set Elisp alist of parameters for new frame
    --no-wait(-n)                               # Return immediately without waiting for server
    --timeout(-w): int                          # Seconds to wait before timing out (0 = forever)
    --quiet(-q)                                 # Suppress status messages on success
    --suppress-output(-u)                       # Do not display return values from server
    --display(-d): string                       # Visit files on given X11/Wayland display
    --parent-id: string                         # Open in parent X window ID via XEmbed
    --socket-name(-s): string@emacs-sockets.value # Filename of UNIX socket for server IPC
    --server-file(-f): path                     # TCP server authentication file
    --alternate-editor(-a): string              # Fallback editor if server is not running
    --tramp(-T): string                         # Tramp prefix to prepend to visited filenames
    --tramp-prefix: string                      # Tramp prefix to prepend to visited filenames
)

# Tell a running Emacs server to visit files
@prefix
@example "Open a file in an existing Emacs server (using GUI if available)" "emacsclient <path_to_file>"
@example "Open a file in console mode (without an X window)" "emacsclient -nw <path_to_file>"
@example "Open a file in a new Emacs window" "emacsclient -c <path_to_file>"
@example "Evaluate a command, printing the output to `stdout`, and then quit" "emacsclient -e '(<command>)'"
@example "Specify an alternative editor in case no Emacs server is running" "emacsclient -a <editor> <path_to_file>"
@example "Stop a running Emacs server and all its instances, asking for confirmation on unsaved files" "emacsclient -e '(save-buffers-kill-emacs)'"
export extern emacsclient [
    ...emacsclient-common-flags
    "+<pos>"*: emacs-line-col                   # Go to LINE[:COLUMN] in next visited file
    --
    ...files: path                              # Files for the Emacs server to visit
]

# Evaluate Emacs Lisp expressions on a running Emacs server
@prefix
export extern emacsclient [
    ...emacsclient-common-flags
    (--eval(-e))                                # Evaluate arguments as Elisp expressions
    --
    ...expressions: string                      # Emacs Lisp expressions to evaluate
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
