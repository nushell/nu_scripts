# Completions for trash-cli (andreafrancia/trash-cli), in the completion language.

const TRASH_COMPLETION_SHELLS = {
    bash: "Bash completion script"
    zsh: "Zsh completion script"
    tcsh: "Tcsh completion script"
}

const TRASH_RESTORE_SORTS = {
    date: "Sort restore candidates by deletion date (default)"
    path: "Sort restore candidates by original path"
    none: "Keep unsorted discovery order"
}

# Read trashed file entries from FreeDesktop `.trashinfo` metadata files.
def trash-items [--trash-dir: directory]: nothing -> table<path: string, description: string> {
    let xdg = ($env | get -o XDG_DATA_HOME | default ("~/.local/share" | path expand))
    let base_dir = if ($trash_dir | is-not-empty) {
        $trash_dir | path expand
    } else {
        $xdg | path join "Trash"
    }
    let info_dir = ($base_dir | path join "info")
    if not ($info_dir | path exists) {
        return []
    }

    let files = try { %ls $info_dir | where ($it.name | str ends-with ".trashinfo") } catch { return [] }
    $files | each {|f|
        let raw = try { open --raw $f.name } catch { "" }
        if ($raw | is-empty) { return null }
        let p_rows = ($raw | lines | parse "Path={val}")
        let d_rows = ($raw | lines | parse "DeletionDate={val}")
        if ($p_rows | is-empty) { return null }
        let orig = ($p_rows | first | get val | url decode)
        let deleted = if ($d_rows | is-empty) { "trashed item" } else { $"deleted ($d_rows | first | get val)" }
        let base = ($orig | path basename)
        [
            {path: $orig, description: $deleted}
            {path: $base, description: $"($orig) (($deleted))"}
        ]
    } | compact | flatten | uniq-by path
}

# Shared flags for `trash-put` and `trash`.
type trash-put-flags = (
    --directory(-d)                                 # Ignored (GNU rm compatibility)
    (
        --force(-f)                                 # Silently ignore nonexistent files
        | --interactive(-i)                         # Prompt before every removal
    )*
    --recursive(-r)                                 # Ignored (GNU rm compatibility)
    -R                                              # Ignored (GNU rm compatibility)
    --trash-dir: directory                          # Use specified directory as trash folder
    --verbose(-v)*                                  # Explain what is being done
    --force-volume: directory                       # Force volume mount point for trashing
    --home-fallback                                 # Allow falling back to home trash directory
)

# Move files and directories to the FreeDesktop trashcan.
@prefix
export extern trash-put [
    ...trash-put-flags
    file: path                                      # File or directory to move to trash
    ...files: path                                  # Additional files or directories to trash
]

# Print trash-put help, version, or shell completion script.
@prefix
export extern trash-put [
    (
        --help(-h)                                  # Print help information
        | --version                                 # Show program version and exit
        | --print-completion: string@$TRASH_COMPLETION_SHELLS # Print shell completion script
    )
]

# Move files and directories to the FreeDesktop trashcan (alias command of trash-put).
@prefix
@example "Send a file to the trash" "trash <path_to_file>"
@example "Move multiple items or directories to the trash" "trash <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Move files to the trash with verbose output" "trash -v <path_to_file1> <path_to_file2>"
@example "Display help" "trash -h"
export extern trash [
    ...trash-put-flags
    file: path                                      # File or directory to move to trash
    ...files: path                                  # Additional files or directories to trash
]

# Print trash help, version, or shell completion script.
@prefix
export extern trash [
    (
        --help(-h)                                  # Print help information
        | --version                                 # Show program version and exit
        | --print-completion: string@$TRASH_COMPLETION_SHELLS # Print shell completion script
    )
]

# List trashed files with deletion timestamps and original paths.
@prefix
export extern trash-list [
    --trash-dir*: directory                         # Specify trash directory to inspect (repeatable)
    --all-users                                     # List trashcans of all system users
    --volumes                                       # List detected filesystem volumes
    --debug-volumes                                 # Print diagnostic volume mount details
    --trash-dirs                                    # List discovered trash directories
    --size                                          # Print trashed item size instead of deletion date
    --files                                         # Print backing trash file paths
    --python                                        # Print Python interpreter path
    --print-completion: string@$TRASH_COMPLETION_SHELLS # Print shell completion script
    --version                                       # Show program version and exit
    --help(-h)                                      # Print help information
]

# Interactively restore trashed files to their original locations.
@prefix
export extern trash-restore [
    --sort: string@$TRASH_RESTORE_SORTS             # Sort restore candidates by field
    --trash-dir: directory                          # Specify trash directory to restore from
    --overwrite                                     # Overwrite existing destination files when restoring
    --print-completion: string@$TRASH_COMPLETION_SHELLS # Print shell completion script
    --version                                       # Show program version and exit
    --help(-h)                                      # Print help information
    path?: path                                     # Restrict candidates to given path (defaults to CWD)
]

# Purge trashed files from trashcan(s), optionally older than N days.
@prefix
export extern trash-empty [
    --verbose(-v)*                                  # List trashed files as they are purged
    --trash-dir*: directory                         # Specify trash directory to empty (repeatable)
    --all-users                                     # Empty trashcans of all system users
    (
        --interactive(-i)                           # Ask confirmation before emptying trash directories
        | -f                                        # Do not ask confirmation before emptying trash
    )*
    --dry-run                                       # Show which trashed files would be removed
    --print-time                                    # Print current clock timestamp used for age check
    --print-completion: string@$TRASH_COMPLETION_SHELLS # Print shell completion script
    --version                                       # Show program version and exit
    --help(-h)                                      # Print help information
    days?: int                                      # Purge only files trashed at least N days ago
]

# Permanently remove individual trashed items matching an fnmatch pattern.
@prefix
export extern trash-rm [
    --trash-dir: directory                          # Specify trash directory to remove from
    pattern: string@trash-items.path                # fnmatch pattern matched against trashed paths
]

# Print trash-rm help, version, or shell completion script.
@prefix
export extern trash-rm [
    (
        --help(-h)                                  # Print help information
        | --version                                 # Show program version and exit
        | --print-completion: string@$TRASH_COMPLETION_SHELLS # Print shell completion script
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
