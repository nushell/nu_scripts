# Completions for CliFM, the command-line file manager.
# Load with `use clifm-completions.nu *`.

const CLIFM_SHOW_HIDDEN = {
    true: "Show hidden dotfiles mixed with regular entries"
    first: "List hidden dotfiles before regular entries"
    last: "List hidden dotfiles after regular entries"
    false: "Hide dotfiles"
}

const CLIFM_GROUP_DIRS = {
    first: "List directories before regular files"
    last: "List directories after regular files"
    false: "Do not group directories separately"
}

const CLIFM_COLORS = {
    auto: "Enable colors when output is a terminal"
    always: "Always enable ANSI colors"
    never: "Disable all colors"
}

const CLIFM_NOTIFICATIONS = {
    system: "Use system desktop notification daemon"
    kitty: "Use Kitty terminal escape notifications"
    false: "Disable desktop notifications"
}

const CLIFM_BELL = {
    "0": "No terminal bell"
    "1": "Audible terminal bell"
    "2": "Visible terminal bell"
    "3": "Screen flash bell"
}

const CLIFM_FUZZY_ALGO = {
    "1": "Fast ASCII-oriented fuzzy matcher (v1)"
    "2": "Unicode-aware fuzzy matcher (v2)"
}

const CLIFM_PAGER_VIEW = {
    auto: "Use current listing mode in pager"
    long: "Force long detail view in pager"
    short: "Force compact view in pager"
}

const CLIFM_TABMODE = {
    fzf: "Interactive completion via fzf"
    fnf: "Interactive completion via fnf"
    smenu: "Interactive completion via smenu"
    standard: "Standard GNU Readline tab completion"
}

const CLIFM_WORKSPACES = {
    "1": "Workspace 1"
    "2": "Workspace 2"
    "3": "Workspace 3"
    "4": "Workspace 4"
    "5": "Workspace 5"
    "6": "Workspace 6"
    "7": "Workspace 7"
    "8": "Workspace 8"
}

const CLIFM_SORT = {
    none: "Unsorted directory order"
    name: "Alphabetical by name (case-sensitive)"
    iname: "Alphabetical by name (case-insensitive)"
    size: "File size"
    atime: "Access time"
    btime: "Birth (creation) time"
    ctime: "Status change time"
    mtime: "Modification time"
    version: "Natural version order (case-sensitive)"
    iversion: "Natural version order (case-insensitive)"
    extension: "File extension (case-sensitive)"
    iextension: "File extension (case-insensitive)"
    inode: "Inode number"
    owner: "Owner UID"
    group: "Group GID"
    blocks: "Allocated filesystem blocks"
    links: "Hard link count"
    type: "File type"
    "0": "Unsorted (none)"
    "1": "Sort by name"
    "2": "Sort by size"
    "3": "Sort by atime"
    "4": "Sort by btime"
    "5": "Sort by ctime"
    "6": "Sort by mtime"
    "7": "Sort by version"
    "8": "Sort by extension"
    "9": "Sort by inode"
    "10": "Sort by owner"
    "11": "Sort by group"
    "12": "Sort by blocks"
    "13": "Sort by links"
    "14": "Sort by type"
    "15": "Sort by iname"
    "16": "Sort by iversion"
    "17": "Sort by iextension"
}

def clifm-base-dir [custom_dir?: string]: nothing -> string {
    if ($custom_dir | default "" | is-not-empty) {
        return ($custom_dir | path expand)
    }
    let xdg = ($env.XDG_CONFIG_HOME? | default "")
    if ($xdg | is-not-empty) {
        return ($xdg | path expand | path join "clifm")
    }
    "~/.config/clifm" | path expand
}

# Color schemes from ~/.config/clifm/colors (`*.clifm`) and built-in themes.
def clifm-color-schemes [--config-dir(-D): directory]: nothing -> table<value: string, description: string> {
    let colors_dir = ((clifm-base-dir $config_dir) | path join "colors")
    let local_schemes = if ($colors_dir | path exists) {
        try {
            %ls $colors_dir
            | each {|e| $e.name | path basename }
            | where ($it | str ends-with ".clifm")
            | each {|n| {value: ($n | str replace --regex '\.clifm$' ''), description: $"User color scheme in ($colors_dir)"} }
        } catch { [] }
    } else {
        []
    }
    let builtins = (
        [default-256 default-16 default-8 nord dracula gruvbox molokai solarized zenburn catppuccin-mocha tokyo-night]
        | each {|n| {value: $n, description: "Built-in CliFM color scheme"} }
    )
    $local_schemes | append $builtins | uniq-by value
}

# User profiles from ~/.config/clifm/profiles.
def clifm-profiles [--config-dir(-D): directory]: nothing -> table<value: string, description: string> {
    let prof_dir = ((clifm-base-dir $config_dir) | path join "profiles")
    let local_profs = if ($prof_dir | path exists) {
        try {
            %ls $prof_dir
            | where $it.type == dir
            | each {|e| {value: ($e.name | path basename), description: $"CliFM profile in ($prof_dir)"} }
        } catch { [] }
    } else {
        []
    }
    $local_profs | append [{value: "default", description: "Default CliFM profile"}] | uniq-by value
}

# Timestamp style presets for --time-style and --ptime-style (custom +FORMAT also allowed).
@refresh once
def clifm-time-styles []: nothing -> table<value: string, description: string> {
    [
        {value: "default", description: "Locale-dependent default timestamp"}
        {value: "relative", description: "Relative age (e.g. 5m, 2d)"}
        {value: "iso", description: "Compact ISO timestamp"}
        {value: "long-iso", description: "YYYY-MM-DD HH:MM"}
        {value: "full-iso", description: "Full ISO timestamp with seconds and timezone"}
        {value: "full-iso-nano", description: "Full ISO timestamp with nanoseconds"}
    ]
}

# Common file openers for --opener.
@refresh once
def clifm-openers []: nothing -> table<value: string, description: string> {
    [
        {value: "lira", description: "CliFM built-in resource opener"}
        {value: "xdg-open", description: "Desktop XDG default opener"}
        {value: "open", description: "macOS system opener"}
        {value: "rifle", description: "Ranger file opener"}
        {value: "handlr", description: "Modern XDG MIME handler"}
    ]
}

# Command-line file manager (getopt_long with + leading option-first stop and unique prefix matching).
@prefix
@options-first
@at-most-one [--stealth-mode --open --preview]
@at-most-one [--pager --no-pager]
@at-most-one [--autols --no-autols]
@at-most-one [--ignore-case --no-ignore-case]
@at-most-one [--unicode --no-unicode]
@at-most-one [--dereference --no-dereference]
export extern clifm [
    --oneline(-1)  # List entries in a single column
    --show-hidden(-a)[=]: string@$CLIFM_SHOW_HIDDEN  # Show hidden dotfiles (optional placement: true, first, last, false)
    --no-hidden(-A)  # Do not show hidden dotfiles
    --bookmarks-file(-b): path  # Use alternative bookmarks file
    --config-file(-c): path  # Use alternative main configuration file
    --cmd(-C): string  # Run CliFM command string on startup
    --config-dir(-D): directory  # Use alternative configuration directory
    --no-eln(-e)  # Do not print Entry List Numbers (ELN)
    --eln-use-workspace-color(-E)  # Color Entry List Numbers using active workspace color
    --group-dirs(-f): string@$CLIFM_GROUP_DIRS  # Group directories first, last, or false
    --pager(-g)  # Enable file list pager
    --no-pager(-G)  # Disable file list pager
    --help(-h)  # Print help information and exit
    --horizontal-list(-H)  # List files horizontally across columns
    --ignore-case(-i)  # Enable case-insensitive sorting and matching
    --no-ignore-case(-I)  # Disable case-insensitive sorting and matching
    --keybindings-file(-k): path  # Use alternative keybindings file
    --long-view(-l)  # Display files in long detail view
    --dereference(-L)  # Follow symbolic links in long view and MIME checks
    --dirhist-map(-m)  # Display directory history map
    --autols(-o)  # List files automatically on directory change
    --no-autols(-O)  # Disable automatic file listing on directory change
    --profile(-P): string@clifm-profiles.value  # Load or create named user profile
    --no-refresh-on-emtpy-line(-r)  # Do not refresh file list on empty Enter press
    --splash(-s)  # Show startup splash screen
    --stealth-mode(-S)  # Run without reading or writing any host files
    --disk-usage-analyzer(-t)  # Run in disk usage analyzer mode
    --trash-dir(-T): directory  # Use alternative trash directory
    --version(-v)  # Print version information and exit
    --workspace(-w): string@$CLIFM_WORKSPACES  # Start in workspace 1-8
    --no-ext-cmds(-x)  # Disallow running external shell commands
    --light-mode(-y)  # Run in fast lightweight mode with minimal metadata checks
    --sort(-z): string@$CLIFM_SORT  # Sort method name or numeric ID (0-17)
    --bell: string@$CLIFM_BELL  # Terminal bell style (0: none, 1: audible, 2: visible, 3: flash)
    --case-sensitive  # Enable case-sensitive listing (deprecated)
    --no-case-sensitive  # Disable case-sensitive listing (deprecated)
    --case-sens-dirjump  # Case-sensitive directory jumper (deprecated)
    --case-sens-path-comp  # Case-sensitive path completion (deprecated)
    --cd-on-quit  # Write last visited directory on exit for shell cd integration
    --color[=]: string@$CLIFM_COLORS  # Colorize output (auto, always, never)
    --color-scheme: string@clifm-color-schemes.value  # Color scheme name from ~/.config/clifm/colors
    --colorize-symlinks-as-target  # Color symbolic links using target file type color
    --color-links-as-target  # Color symbolic links using target color (deprecated alias)
    --cwd-in-title  # Show current directory in terminal title (deprecated)
    --data-dir: directory  # Custom system data directory containing clifm resources
    --desktop-notifications[=]: string@$CLIFM_NOTIFICATIONS  # Desktop notification backend (system, kitty, false)
    --dirs-first  # List directories first (deprecated; use --group-dirs=first)
    --no-dirs-first  # Do not list directories first (deprecated; use --group-dirs=false)
    --disk-usage  # Show disk usage summary of current filesystem
    --follow-symlinks-long  # Deprecated symlink option
    --fnftab  # Use fnf tab completion mode (deprecated; use --tabmode=fnf)
    --full-dir-size(--total-size)  # Compute recursive directory sizes in long view
    --fuzzy-matching  # Enable fuzzy matching for tab completion and quick search
    --fuzzy-algo: string@$CLIFM_FUZZY_ALGO  # Select fuzzy matching algorithm (1 or 2)
    --fzfpreview  # Enable fzf tab completion with file previews
    --fzfpreview-hidden  # Enable fzf tab completion with preview pane hidden initially
    --fzftab  # Use fzf tab completion mode (deprecated; use --tabmode=fzf)
    --icons  # Display file and directory icons
    --icons-use-file-color  # Color icons with the entry's file type color
    --int-vars  # Export internal CliFM variables to shell commands
    --kitty-keys  # Enable Kitty keyboard protocol
    --list-and-quit  # List directory entries once and exit immediately
    --ls  # Non-interactive ls-like single listing and exit
    --lscolors  # Read file colors from LS_COLORS / LSCOLORS environment
    --max-dirhist: int  # Maximum directory history entries to retain
    --max-files: int  # Maximum number of files to list per directory
    --max-path: int  # Maximum prompt path length (deprecated)
    --mimelist-file: path  # Use alternative Lira MIME associations file
    --mime-type  # Print MIME types of positional file arguments and exit
    --mnt-udisks2  # Use udisks2 instead of udevil for mounting
    --mounts  # List system mountpoints on startup
    --names-last  # Print filenames as the last column in long view
    --no-apparent-size  # Use physical block size instead of apparent size (deprecated alias)
    --physical-size  # Use physical block size instead of apparent file size
    --no-bold  # Disable bold text attributes in color schemes
    --no-cd-auto  # Disable automatic cd when typing a directory name
    --no-classify  # Hide file type indicator suffixes and directory file counts
    --no-clear-screen  # Do not clear screen when listing directories
    --no-colors  # Disable colors (deprecated; use --color=never)
    --no-columns  # Disable columned view (deprecated; use --oneline)
    --no-dereference  # Do not follow symbolic links
    --no-dir-jumper  # Disable kangaroo directory jumper database
    --no-file-cap  # Skip file capability checks when coloring files
    --no-file-counter  # Hide subdirectory file count indicators
    --no-files-counter  # Hide subdirectory file count indicators (deprecated alias)
    --no-file-ext  # Ignore file extension rules when coloring files
    --no-fzfpreview  # Disable file previews in fzf tab completion
    --no-highlight  # Disable live command-line syntax highlighting
    --no-history  # Do not record command or directory history
    --no-open-auto  # Disable automatic file opening when typing a filename
    --no-refresh-on-resize  # Do not redraw file list upon terminal resize
    --no-restore-last-path  # Start in current directory instead of last saved session path
    --no-suggestions  # Disable live auto-suggestions
    --no-tips  # Hide startup usage tips
    --no-truncate-names  # Do not abbreviate long filenames
    --no-trim-names  # Do not abbreviate long filenames (deprecated alias)
    --no-unicode  # Disable Unicode decorations and borders
    --no-warning-prompt  # Disable warning prompt indicator on invalid commands
    --no-welcome-message  # Hide startup welcome banner
    --only-dirs  # List directories only
    --open  # Open positional file or URL via Lira and exit
    --opener: string@clifm-openers.value  # Custom file opener command
    --pager-view: string@$CLIFM_PAGER_VIEW  # Listing view mode inside pager (auto, long, short)
    --ptime-style: string@clifm-time-styles.value  # Timestamp format for `p`/`pp` properties command
    --preview  # Preview positional file via Lira and exit
    --print-sel  # Always display the list of currently selected files
    --prop-fields: string  # Property column fields string for long view (e.g. `fpims` or `-`)
    --readonly  # Prevent file modification, deletion, and external shell commands
    --report-cwd  # Report current working directory to terminal via OSC 7
    --rl-vi-mode  # Use vi keybindings in Readline instead of emacs mode
    --secure-cmds  # Sanitize external commands and environment variables
    --secure-env  # Sanitize environment variables before running external commands
    --secure-env-full  # Clear environment and retain only minimal safe variables
    --sel-file: path  # Custom path for shared selection box file
    --share-selbox  # Share selection box across running CliFM instances
    --shotgun-file: path  # Custom Lira preview configuration file
    --si  # Format sizes in powers of 1000 (SI) instead of 1024 (IEC)
    --smenutab  # Use smenu tab completion mode (deprecated; use --tabmode=smenu)
    --sort-reverse  # Reverse sort order
    --stat  # Run `p` properties stat on positional files and exit
    --stat-full  # Run `pp` full properties stat on positional files and exit
    --stdtab  # Use standard Readline tab completion (deprecated; use --tabmode=standard)
    --tabmode: string@$CLIFM_TABMODE  # Tab completion engine
    --time-style: string@clifm-time-styles.value  # Timestamp format in long view
    --trash-as-rm  # Make `r`/`rm` move files to trash instead of permanent removal
    --unicode  # Enable Unicode decorations
    --virtual-dir: directory  # Absolute directory path used for stdin virtual directory
    --virtual-dir-full-paths  # Show full target paths inside virtual directories
    --vt100  # Run in basic VT100 terminal compatibility mode
    ...paths: path  # Initial workspace directories (or target files for --open/--preview/--stat/--mime-type)
]
