# Completions for Clipboard (`cb`), written in the completion language.
#
# Clipboard (https://github.com/Slackadays/Clipboard) cuts, copies, and pastes files, directories,
# and text across numbered temporary clipboards (`0`, `1`, ...) and `_`-prefixed persistent
# clipboards (`_work`, `_notes`, ...). Actions accept inline clipboard/entry suffixes (`cb copy4`,
# `cb show4-2`, `cb paste_notes`) as well as `-c`/`--clipboard` and `-e`/`--entry`.

const CB_ACTIONS = {
    cut: "Cut items into a clipboard"
    ct: "Cut items into a clipboard"
    copy: "Copy items into a clipboard"
    cp: "Copy items into a clipboard"
    paste: "Paste items from a clipboard"
    p: "Paste items from a clipboard"
    clear: "Clear a clipboard or specific history entries"
    clr: "Clear a clipboard or specific history entries"
    show: "Show the contents of a clipboard"
    sh: "Show the contents of a clipboard"
    edit: "Edit the text contents of a clipboard"
    ed: "Edit the text contents of a clipboard"
    add: "Append items or text to a clipboard"
    ad: "Append items or text to a clipboard"
    remove: "Remove items or text matching regex patterns"
    rm: "Remove items or text matching regex patterns"
    note: "View or set a note attached to a clipboard"
    nt: "View or set a note attached to a clipboard"
    swap: "Swap the contents of two clipboards"
    sw: "Swap the contents of two clipboards"
    status: "Show all clipboards that currently hold content"
    st: "Show all clipboards that currently hold content"
    info: "Show metadata and storage statistics for a clipboard"
    in: "Show metadata and storage statistics for a clipboard"
    load: "Load a clipboard into one or more destination clipboards"
    ld: "Load a clipboard into one or more destination clipboards"
    import: "Import clipboards from a directory"
    imp: "Import clipboards from a directory"
    export: "Export clipboards to ./Exported_Clipboards"
    ex: "Export clipboards to ./Exported_Clipboards"
    history: "Show clipboard history or move entries to the front"
    hs: "Show clipboard history or move entries to the front"
    ignore: "View or set regexes or secret hashes to ignore"
    ig: "View or set regexes or secret hashes to ignore"
    search: "Search clipboard contents by regex or fuzzy query"
    sr: "Search clipboard contents by regex or fuzzy query"
    undo: "Undo the previous clipboard operation"
    u: "Undo the previous clipboard operation"
    redo: "Redo the previously undone clipboard operation"
    r: "Redo the previously undone clipboard operation"
    config: "Display current CB configuration and paths"
    cfg: "Display current CB configuration and paths"
    script: "View or configure a hook script for clipboard actions"
    sc: "View or configure a hook script for clipboard actions"
    share: "Share a clipboard"
    shr: "Share a clipboard"
}

const CB_TIMINGS = {
    before: "Run the hook script before the clipboard action"
    after: "Run the hook script after the clipboard action"
}

const CB_MIMES = {
    "text/plain": "Plain UTF-8 text"
    "text/html": "HTML markup"
    "text/uri-list": "URI / file list"
    "text/markdown": "Markdown text"
    "application/json": "JSON document"
    "application/pdf": "PDF document"
    "image/png": "PNG image"
    "image/jpeg": "JPEG image"
    "image/webp": "WebP image"
    "image/svg+xml": "SVG vector graphic"
}

# Discover existing temporary and persistent clipboards on disk.
def cb-clipboards []: nothing -> table<name: string, description: string> {
    let tmp_base = if ($env.CLIPBOARD_TMPDIR? | default "") != "" {
        $env.CLIPBOARD_TMPDIR
    } else if ($env.XDG_RUNTIME_DIR? | default "") != "" {
        $env.XDG_RUNTIME_DIR
    } else {
        "/tmp"
    }
    let tmp_dir = ($tmp_base | path join "Clipboard")
    let persist_dir = if ($env.CLIPBOARD_PERSISTDIR? | default "") != "" {
        $env.CLIPBOARD_PERSISTDIR
    } else if ($env.XDG_STATE_HOME? | default "") != "" {
        $env.XDG_STATE_HOME | path join "clipboard"
    } else {
        $nu.home-dir | path join ".local" "state" "clipboard"
    }

    let tmp_rows = if ($tmp_dir | path exists) {
        try {
            %ls -s $tmp_dir
            | where type == dir
            | each {|d| {name: $d.name, description: "Temporary clipboard"} }
        } catch { [] }
    } else { [] }

    let persist_rows = if ($persist_dir | path exists) {
        try {
            %ls -s $persist_dir
            | where type == dir
            | each {|d| {name: $d.name, description: "Persistent clipboard"} }
        } catch { [] }
    } else { [] }

    let default_row = [{name: "0", description: "Default system-synced clipboard"}]
    ($default_row | append $tmp_rows | append $persist_rows | uniq-by name)
}

# Generate `<action><persistent_clipboard>` words for live `_`-prefixed persistent clipboards.
def cb-persistent-actions []: nothing -> table<action: string, description: string> {
    let persist = (cb-clipboards | where ($it.name | str starts-with "_"))
    if ($persist | is-empty) { return [] }
    let verbs = [cut ct copy cp paste p clear clr show sh edit ed add ad remove rm note nt swap sw info in load ld history hs ignore ig search sr script sc]
    $persist | each {|c|
        $verbs | each {|v|
            {action: $"($v)($c.name)", description: $"($v) on persistent clipboard ($c.name)"}
        }
    } | flatten
}

# Clipboard name from live temporary/persistent directories or a newly chosen clipboard identifier.
type cb-clipboard-id = string@cb-clipboards.name | string

# Action word suffixed with a numeric clipboard index and optional `-<entry>` (`copy4`, `show4-2`).
type cb-numbered-action = [
    action: string@$CB_ACTIONS
    clipboard: int
    ("-" entry: int)?
]

# History entry index or inclusive range (`0`, `5-9`).
type cb-entry-range = int | [start: int "-" end: int]

# Global options shared across all `cb` invocations.
type cb-common-flags = (
    --clipboard(-c): cb-clipboard-id  # Clipboard name or number to operate on
    --entry(-e): int                  # History entry index (0 is most recent)
    --fast-copy                       # Use hardlinks or copy-on-write when possible
    -fc                               # Use hardlinks or copy-on-write when possible
    --mime(-m): string@$CB_MIMES | string  # Preferred GUI clipboard MIME type
    --no-confirmation                 # Suppress confirmation prompts and notices
    -nc                               # Suppress confirmation prompts and notices
    --no-progress                     # Hide progress indicators
    -np                               # Hide progress indicators
    --secret(-s)                      # Hash ignore patterns with SHA-512 as secrets
    --all(-a)                         # Operate across all clipboards
    --bachata                         # Print bachata music recommendations and exit
    --help(-h)                        # Display the help screen
)

# Cut, copy, and paste anything from the terminal (defaults to status or pipe copy/paste).
@global
@at-most-one [--fast-copy -fc]
@at-most-one [--no-confirmation -nc]
@at-most-one [--no-progress -np]
@example "Pipe out clipboard content" "cb | cat"
export extern cb [
    ...cb-common-flags
]

# Run a `cb` action with an inline clipboard/entry suffix (`copy4`, `show4-2`, `copy_work`) or `--action` flag.
@at-most-one [--fast-copy -fc]
@at-most-one [--no-confirmation -nc]
@at-most-one [--no-progress -np]
export extern cb [
    ...cb-common-flags
    --actions: list<string@$CB_ACTIONS>  # Actions that trigger a clipboard hook script
    --timings: list<string@$CB_TIMINGS>  # Timings (`before`, `after`) for a hook script
    --cut                                # Cut items into a clipboard
    --ct                                 # Cut items into a clipboard
    --copy                               # Copy items into a clipboard
    --cp                                 # Copy items into a clipboard
    --paste                              # Paste items from a clipboard
    --p                                  # Paste items from a clipboard
    --clear                              # Clear a clipboard
    --clr                                # Clear a clipboard
    --show                               # Show clipboard contents
    --sh                                 # Show clipboard contents
    --edit                               # Edit clipboard text contents
    --ed                                 # Edit clipboard text contents
    --add                                # Append items to a clipboard
    --ad                                 # Append items to a clipboard
    --remove                             # Remove matching items from a clipboard
    --rm                                 # Remove matching items from a clipboard
    --note                               # View or set a clipboard note
    --nt                                 # View or set a clipboard note
    --swap                               # Swap two clipboards
    --sw                                 # Swap two clipboards
    --status                             # Check status of clipboards
    --st                                 # Check status of clipboards
    --info                               # Show clipboard metadata
    --in                                 # Show clipboard metadata
    --load                               # Load clipboard into destinations
    --ld                                 # Load clipboard into destinations
    --import                             # Import clipboards from directory
    --imp                                # Import clipboards from directory
    --export                             # Export clipboards to directory
    --ex                                 # Export clipboards to directory
    --history                            # View or reorder clipboard history
    --hs                                 # View or reorder clipboard history
    --ignore                             # View or set clipboard ignore patterns
    --ig                                 # View or set clipboard ignore patterns
    --search                             # Search across clipboard contents
    --sr                                 # Search across clipboard contents
    --config                             # Show CB configuration
    --cfg                                # Show CB configuration
    --script                             # View or set clipboard hook script
    --sc                                 # View or set clipboard hook script
    action?: cb-numbered-action | string@cb-persistent-actions.action | string  # Action with clipboard suffix
    ...items: path                       # Files, directories, or text items
]

# Cut files, directories, or text into a clipboard.
export extern "cb cut(ct)" [
    ...items: path  # Files, directories, or text to cut
]

# Copy files, directories, or text into a clipboard.
@example "Copy a file to the clipboard" "cb copy <path_to_file>"
@example "Copy some text to the clipboard" 'cb copy "<Some_example_text>"'
export extern "cb copy(cp)" [
    ...items: path  # Files, directories, or text to copy
]

# Paste items matching optional regex filters from a clipboard.
export extern "cb paste(p)" [
    ...patterns: string  # Optional regex filters for items to paste
]

# Clear a clipboard, specific entry ranges, or all clipboards (`--all`).
export extern "cb clear(clr)" [
    ...entries: cb-entry-range  # History entry numbers or ranges (`5-9`) to clear
]

# Show the contents of a clipboard matching optional regex filters.
export extern "cb show(sh)" [
    ...patterns: string  # Optional regex filters for items to list
]

# Edit the text contents of a clipboard in an editor.
export extern "cb edit(ed)" [
    editor?: [cmd: string@command]  # Optional editor executable override
]

# Append files, directories, or text to a clipboard.
export extern "cb add(ad)" [
    ...items: path  # Files, directories, or text to append
]

# Remove items or text matching regex patterns from a clipboard.
export extern "cb remove(rm)" [
    ...patterns: string  # Regex patterns of items or text to remove
]

# View or set a descriptive note attached to a clipboard.
export extern "cb note(nt)" [
    ...text: string  # Note text to save (empty string removes the note)
]

# Swap the contents of the active clipboard with another clipboard.
export extern "cb swap(sw)" [
    destination?: cb-clipboard-id  # Target clipboard to swap with (defaults to 0)
]

# Check the status and preview contents of all non-empty clipboards.
export extern "cb status(st)" []

# Show detailed metadata, timestamps, and storage statistics for a clipboard.
export extern "cb info(in)" []

# Load the active clipboard's contents into one or more destination clipboards.
export extern "cb load(ld)" [
    ...destinations: cb-clipboard-id  # Destination clipboards (defaults to 0)
]

# Import clipboards from an export directory.
export extern "cb import(imp)" [
    source_dir?: directory  # Directory containing exported clipboards (defaults to ./Exported_Clipboards)
]

# Export clipboards to `./Exported_Clipboards`.
export extern "cb export(ex)" [
    ...clipboards: cb-clipboard-id  # Clipboards to export (defaults to all)
]

# Display entry history for a clipboard, or move specified entry indices to the front.
export extern "cb history(hs)" [
    ...entries: int  # Optional history entry numbers to move to the latest slot
]

# View or configure regexes (or `--secret` SHA-512 hashes) ignored by a clipboard.
export extern "cb ignore(ig)" [
    ...patterns: string  # Regex patterns or secrets to ignore
]

# Search clipboard entries by regex or fuzzy query.
export extern "cb search(sr)" [
    ...queries: string  # Search queries or regular expressions
]

# Undo the previous clipboard operation.
export extern "cb undo(u)" []

# Redo the previously undone clipboard operation.
export extern "cb redo(r)" []

# Show CB configuration, directories, and active environment settings.
export extern "cb config(cfg)" []

# View or configure a hook script to run before/after clipboard actions.
export extern "cb script(sc)" [
    --actions: list<string@$CB_ACTIONS>  # Comma-separated actions that trigger this script
    --timings: list<string@$CB_TIMINGS>  # Comma-separated timings (`before`, `after`)
    script?: path                        # Script file path or inline command string
]

# Share a clipboard.
export extern "cb share(shr)" []

# Show the CB help screen.
export extern "cb help" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
