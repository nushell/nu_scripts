# Completions for nnn, the unorthodox terminal file manager.
# Load with `use nnn-completions.nu *`.

const NNN_FIFO_MODES = {
    "0": "Preview mode"
    "1": "Explore mode"
}

const NNN_SORT_KEYS = {
    a: "Apparent size"
    d: "Disk usage (blocks)"
    e: "File extension"
    r: "Reverse sort order"
    s: "File size"
    t: "Modification time"
    v: "Version number"
}

def nnn-config-dir []: nothing -> string {
    let base = ($env.XDG_CONFIG_HOME? | default "")
    if ($base | is-not-empty) {
        $base | path expand | path join "nnn"
    } else {
        "~/.config/nnn" | path expand
    }
}

# Bookmark keys from $NNN_BMS ("key:path;...") and ~/.config/nnn/bookmarks.
def nnn-bookmarks []: nothing -> table<value: string, description: string> {
    let from_env = (
        $env.NNN_BMS?
        | default ""
        | split row ";"
        | where ($it | is-not-empty)
        | parse "{value}:{description}"
    )
    let bm_dir = ((nnn-config-dir) | path join "bookmarks")
    let from_dir = if ($bm_dir | path exists) {
        try {
            %ls -a $bm_dir
            | where ($it.name | path basename) not-in ["." ".."]
            | each {|e| {value: ($e.name | path basename), description: $"Bookmark in ($bm_dir)"} }
        } catch { [] }
    } else {
        []
    }
    $from_env | append $from_dir | uniq-by value
}

# Plugin keys from $NNN_PLUG ("key:plugin;...") and ~/.config/nnn/plugins.
def nnn-plugins []: nothing -> table<value: string, description: string> {
    let plug_dir = ((nnn-config-dir) | path join "plugins")
    let installed = if ($plug_dir | path exists) {
        try {
            %ls $plug_dir | each {|e| $e.name | path basename }
        } catch { [] }
    } else {
        []
    }
    let from_env = (
        $env.NNN_PLUG?
        | default ""
        | split row ";"
        | where ($it | is-not-empty)
        | parse "{value}:{plugin}"
        | each {|row|
            let clean = ($row.plugin | str trim --left --char "!" | str trim --left --char "-" | str trim --left --char "*")
            let status = if ($clean in $installed) { $"Plugin ($row.plugin)" } else { $"Plugin ($row.plugin) [NNN_PLUG]" }
            {value: $row.value, description: $status}
        }
    )
    if ($from_env | is-not-empty) {
        $from_env
    } else {
        $installed | each {|name| {value: $name, description: $"Plugin in ($plug_dir)"} }
    }
}

# Saved session names from ~/.config/nnn/sessions.
def nnn-sessions []: nothing -> table<value: string, description: string> {
    let ssn_dir = ((nnn-config-dir) | path join "sessions")
    if not ($ssn_dir | path exists) {
        return []
    }
    try {
        %ls -a $ssn_dir
        | each {|e| $e.name | path basename }
        | where $it not-in ["." ".."]
        | each {|name|
            let desc = if $name == "@" { "Last persistent auto-session" } else { "Saved nnn session" }
            {value: $name, description: $desc}
        }
    } catch { [] }
}

# Selection output destination: `-` for stdout or a file path.
type nnn-picker-out = ["-" | file: path]

# Fast, unorthodox terminal file manager.
@at-most-one [-g -z]
@example "Start in detailed mode" "nnn -d"
@example "Show Hidden files" "nnn -H"
@example "Open an existing bookmark (defined in the `$NNN_BMS` environment variable)" "nnn -b <bookmark_name>"
@example "Sort files on apparent disk usage / disk usage / extension / reverse / size / time / version" "nnn -T <a_d_e_r_s_t_v>"
@example "Open a file you have selected" "nnn -o"
export extern nnn [
    -a  # Auto-create a temporary NNN_FIFO preview pipe
    -A  # Disable directory auto-enter during filter
    -b: string@nnn-bookmarks.value  # Open bookmark key on startup (overrides -s/-S)
    -B  # Use bsdtar for archive handling
    -c  # Confirm NNN_OPENER is a CLI-only opener (overrides -e)
    -C  # Use 8-color scheme by context
    -d  # Start in detail mode
    -D  # Display directories in context color
    -e  # Open text files in $VISUAL / $EDITOR / vi
    -E  # Use $EDITOR for internal undetectable/rename edits
    -f  # Use readline history file
    -F: string@$NNN_FIFO_MODES  # FIFO notification mode (0: preview, 1: explore)
    -g  # Use regex filters instead of substring match
    -G  # Disable GUI opener fallback (legacy compatibility flag)
    -h  # Print help information and exit
    -H  # Show hidden dotfiles
    -i  # Show current file information bar
    -J  # Disable cursor auto-advance on selection
    -K  # Test for keybinding collisions and exit
    -l: int  # Number of lines to move per mouse wheel scroll
    -n  # Start in type-to-nav mode
    -N  # Use built-in native line prompt instead of readline
    -o  # Open files only on Enter key
    -p: nnn-picker-out  # Write picked file paths to file, or `-` for stdout
    -P: string@nnn-plugins.value  # Run plugin bound to key on startup
    -Q  # Disable confirmation on quit with multiple contexts
    -r  # Use advcpmv patched cp/mv for progress bars
    -R  # Disable cursor rollover at list edges
    -s: string@nnn-sessions.value  # Load named session on startup
    -S  # Enable persistent session mode
    -t: int  # Idle timeout in seconds before locking terminal
    -T: string@$NNN_SORT_KEYS  # Initial sort order key
    -u  # Prefer current selection over hovered entry without prompting
    -U  # Display user and group names in status bar
    -V  # Print version and exit
    -x  # Enable desktop notifications, clipboard sync, and xterm title
    -z  # Use in-order fuzzy filters
    -0  # Use NUL byte separator in picker mode
    target?: path  # Initial directory or file to open
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
