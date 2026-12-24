# Completions for `nb` (CLI and local web plain-text note-taking, bookmarking, archiving
# and knowledge base), written in the completion language.
#
# Notebooks, notes and installed plugins come from `$NB_DIR` (default `~/.nb`).
# Load with `use nb-completions.nu *`.

const NB_ITEM_TYPES = {
    bookmark: "Bookmark notes (`.bookmark.md`)"
    document: "Text and Markdown documents"
    folder: "Folders inside the notebook"
    image: "Image attachments"
    audio: "Audio attachments"
    video: "Video attachments"
    archive: "Compressed archive files"
    todo: "Todo items with task checkboxes (`.todo.md`)"
    pinned: "Pinned items"
}

const NB_SETTINGS_KEYS = {
    auto_sync: "Automatically sync git changes with remote (`0` or `1`)"
    color_primary: "Primary 256-color ANSI palette number"
    color_secondary: "Secondary 256-color ANSI palette number"
    color_theme: "Active nb color theme name"
    default_extension: "Default file extension for new notes (default `md`)"
    editor: "Preferred text editor command (`$NB_EDITOR`)"
    encryption_tool: "Encryption backend (`openssl` or `gpg`)"
    footer: "Show footer bar in `nb ls` (`0` or `1`)"
    header: "Show header bar in `nb ls` (`0` or `1`)"
    limit: "Default item count limit in listings"
    syntax_theme: "Syntax highlighting theme for `bat` / `highlight`"
    template: "Default template file for new notes"
}

const NB_SUBCOMMAND_NAMES = {
    add: "Add a note, folder, bookmark or todo"
    archive: "Archive a notebook"
    bookmark: "Add, open, list and search bookmarks"
    browse: "Browse notes in terminal or local web UI"
    completions: "Check, install or uninstall shell completions"
    copy: "Copy or duplicate a note"
    count: "Count items in a notebook or folder"
    delete: "Delete one or more notes"
    do: "Mark a todo or task number as completed"
    edit: "Edit an existing note"
    env: "Print nb environment variables"
    export: "Export a note or notebook via Pandoc"
    folders: "List, add or delete folders"
    git: "Run git commands inside the active notebook"
    help: "View help for nb or a subcommand"
    history: "View git commit history of a notebook or note"
    import: "Import files, URLs or notebooks"
    index: "Inspect or reconcile folder `.index` ID mappings"
    init: "Initialize the default notebook"
    list: "List notes in the current notebook"
    move: "Move or rename a note or folder"
    notebooks: "List, create, switch and manage notebooks"
    open: "Open a note, bookmark URL or notebook folder"
    peek: "Preview a note or web page in the terminal"
    pin: "Pin an item to the top of listings"
    plugins: "List, install or uninstall nb plugins and themes"
    remote: "Configure the git remote URL and branch"
    run: "Run a shell command inside the active notebook directory"
    search: "Full-text and tag search across notes"
    settings: "Inspect and update nb configuration settings"
    shell: "Start the interactive nb REPL shell"
    show: "Display or render a note or notebook"
    status: "Display git and notebook status"
    subcommands: "List or register custom nb subcommands"
    sync: "Commit and sync active notebook with remote git repository"
    tasks: "Manage todos and individual checklist tasks"
    unarchive: "Unarchive an archived notebook"
    undo: "Mark a completed todo or task as open"
    unpin: "Unpin a pinned item"
    unset: "Reset a configuration setting to its default"
    update: "Self-update nb script in place"
    use: "Switch the active notebook"
    version: "Print nb version"
}

# Resolve `$NB_DIR` (defaults to `~/.nb`).
def nb-dir []: nothing -> path {
    $env.NB_DIR? | default ($nu.home-dir | path join ".nb") | path expand
}

# Live notebooks found inside `$NB_DIR` (excluding hidden dot-directories like `.cache`, `.plugins`).
@refresh 5sec
export def nb-notebooks []: nothing -> table<name: string, description: string> {
    let root = (nb-dir)
    try {
        %ls $root
        | where type == dir
        | each {|d| $d.name | path basename }
        | where not ($it | str starts-with ".")
        | each {|name| {name: $name, description: $"Notebook in ($root)"} }
    } catch { [] }
}

# Live note selectors (`<filename>` in `home`/current notebook and `<notebook>:<filename>` across `$NB_DIR`).
@refresh 5sec
export def nb-selectors []: nothing -> table<selector: string, description: string> {
    let root = (nb-dir)
    let current = (try { open ($root | path join ".current") | str trim } catch { "home" })
    try {
        nb-notebooks
        | each {|nb|
            let nb_path = ($root | path join $nb.name)
            let prefix_row = [{selector: $"($nb.name):", description: $"Notebook ($nb.name)"}]
            let files = (try {
                %ls $nb_path
                | where type == file
                | each {|f| $f.name | path basename }
                | where not ($it | str starts-with ".")
                | first 100
                | each {|fname|
                    if $nb.name == $current {
                        [
                            {selector: $fname, description: $"Note in current notebook \(($current)\)"}
                            {selector: $"($nb.name):($fname)", description: $"Note in ($nb.name)"}
                        ]
                    } else {
                        [{selector: $"($nb.name):($fname)", description: $"Note in ($nb.name)"}]
                    }
                }
                | flatten
            } catch { [] })
            $prefix_row ++ $files
        }
        | flatten
    } catch { [] }
}

# Installed plugins and themes in `$NB_DIR/.plugins`.
@refresh 5sec
export def nb-plugins []: nothing -> table<name: string, description: string> {
    let pdir = (nb-dir | path join ".plugins")
    try {
        %ls $pdir
        | where type == file
        | each {|f|
            let base = ($f.name | path basename)
            let stem = ($base | str replace --regex '\.nb-(plugin|theme)$' '')
            {name: $stem, description: $"Installed plugin \(($base)\)"}
        }
    } catch { [] }
}

# Listing flags shared by root `nb`, `nb list` / `nb ls`, `nb folders` and `nb bookmark`.
type nb-list-flags = (
    --all(-a)                           # List all items including archived or unfiltered items
    --browse(-b)                        # Open listing in terminal or web browser
    --excerpt(-e)?: int                 # Display N-character text excerpts beneath titles
    --filenames                         # Show filenames instead of titles
    --folders-first(-f)                 # Group folders before regular notes
    --gui(-g)                           # Open listing in a graphical web browser
    --limit(-n): int                    # Limit number of displayed items
    --no-footer                         # Hide the listing footer bar
    --no-header                         # Hide the listing header bar
    --no-id                             # Omit numeric item IDs
    --no-indicator                      # Omit pin/todo/bookmark status icons
    --page(-p): int                     # Display a specific pagination page
    --pager                             # Pipe listing output through the pager
    --paths                             # Show filesystem paths for listed items
    --sort(-s)                          # Sort items alphabetically or by modification date
    --reverse(-r)                       # Reverse the listing sort order
    --tags                              # List distinct `#tags` found in the notebook
    --type(-t): string@$NB_ITEM_TYPES   # Filter items by note/media type
)

# Command-line and local web plain-text note-taking, bookmarking, and archiving.
@global [--no-color]
export extern nb [
    --help(-h)                          # Display help information
    --version                           # Display version information
    --interactive(-i)                   # Start the interactive nb shell
    --no-color                          # Disable ANSI color output
    ...nb-list-flags
    selector?: string@nb-selectors.selector # Optional item selector, notebook name, or URL to bookmark
]

# Add a note, folder, bookmark or todo to a notebook.
@example "Create a new note in your `$EDITOR`" 'nb a "<note_title>"'
export extern "nb add(a create new)" [
    --help(-h)                          # Display help for add
    --browse(-b)                        # Open in browser after adding
    --content(-c): string               # Note body content
    --edit                              # Open in $EDITOR even when content is passed
    --encrypt(-e)                       # Encrypt the new note
    --filename(-f): string              # Explicit target filename
    --folder: string                    # Folder path within the notebook
    --no-template                       # Skip applying default template
    --tags: string                      # Comma-separated `#tags` (`tag1,tag2`)
    --template: string                  # Template selector or path
    --title(-t): string                 # Explicit note title
    --type: string@$NB_ITEM_TYPES       # Item type
    ...args: string@nb-selectors.selector # Target `[notebook:][folder/][filename]` and optional content
]

# Archive a notebook so it is hidden from default listings.
export extern "nb archive(ar)" [
    --help(-h)                          # Display help for archive
    notebook?: string@nb-notebooks.name # Notebook to archive (defaults to current)
]

# Unarchive an archived notebook.
export extern "nb unarchive(unar)" [
    --help(-h)                          # Display help for unarchive
    notebook?: string@nb-notebooks.name # Notebook to unarchive
]

# Add, open, list, peek, edit, delete and search bookmarks.
export extern "nb bookmark(bm bk bookmarks)" [
    --help(-h)                          # Display help for bookmark
    --comment(-c): string               # Comment note attached to the bookmark
    --edit                              # Open bookmark Markdown in $EDITOR
    --encrypt(-e)                       # Encrypt the saved bookmark file
    --filename(-f): string              # Explicit `.bookmark.md` filename
    --no-request                        # Save URL without fetching remote page HTML
    --quote(-q): string                 # Quoted excerpt from the bookmarked page
    --save-source                       # Archive full page source alongside the bookmark
    --related(-r)*: string              # Related URL or item selector
    --tags(-t): string                  # Comma-separated `#tags`
    --title: string                     # Override page title
    ...args: string@nb-selectors.selector # URL(s), sub-action, or selector
]

# Browse notes and notebooks in a terminal browser or local web UI (`--serve` / `--gui`).
export extern "nb browse(b br browser)" [
    --help(-h)                          # Display help for browse
    --daemon                            # Run local web server in background daemon mode
    --gui(-g)                           # Open in GUI web browser instead of terminal browser
    --notebooks(-n)                     # Browse top-level notebooks view
    --print(-p)                         # Print rendered HTML to stdout and exit
    --query(-q): string                 # Filter browsed items by search query
    --serve(-s)                         # Serve local HTTP web app without opening browser
    --tag(-t): string                   # Filter browsed items by `#tag`
    --tags: string                      # Filter browsed items by comma-separated `#tags`
    --content(-c): string               # Content when calling `nb browse add`
    --title: string                     # Title when calling `nb browse add`
    ...args: string@nb-selectors.selector # Optional `add`/`edit`/`delete` action and item selector
]

# Check, install or uninstall shell completion scripts.
export extern "nb completions" [
    --help(-h)                          # Display help for completions
    --download(-d)                      # Download latest completion scripts from GitHub
    action?: string@[check install uninstall] # Completion maintenance action
]

# Copy or duplicate a note into the same or another notebook/folder.
export extern "nb copy(cp duplicate)" [
    --help(-h)                          # Display help for copy
    source: string@nb-selectors.selector # Source item selector
    destination?: string@nb-selectors.selector # Destination `[notebook:][folder/][filename]`
]

# Print the count of items in a notebook or folder.
export extern "nb count" [
    --help(-h)                          # Display help for count
    selector?: string@nb-selectors.selector # Optional notebook or folder selector
]

# Delete one or more notes or items.
export extern "nb delete(rm d trash)" [
    --help(-h)                          # Display help for delete
    --force(-f)                         # Delete without interactive confirmation
    ...selectors: string@nb-selectors.selector # Item selectors to delete
]

# Mark a todo item or specific task number within an item as done.
export extern "nb do(done close)" [
    --help(-h)                          # Display help for do
    selector: string@nb-selectors.selector # Todo item selector
    task_number?: int                   # Optional 1-based checklist task number
]

# Mark a completed todo item or task number as not done.
export extern "nb undo(undone)" [
    --help(-h)                          # Display help for undo
    selector: string@nb-selectors.selector # Todo item selector
    task_number?: int                   # Optional 1-based checklist task number
]

# Edit an existing note in $EDITOR or modify its content non-interactively.
@example "Edit a note in your `$EDITOR`" "nb e <note_id>"
export extern "nb edit(e)" [
    --help(-h)                          # Display help for edit
    --content(-c): string               # Content to append (or write with --overwrite / --prepend)
    --edit                              # Force opening $EDITOR even when --content is provided
    --editor(-e): string                # Override editor binary for this invocation
    --last(-l)                          # Edit the most recently added or modified note
    --overwrite                         # Replace existing note contents with --content
    --prepend                           # Prepend --content above existing note body
    selector?: string@nb-selectors.selector # Note selector to edit
]

# Print `nb` environment paths or install optional web viewer assets.
export extern "nb env" [
    --help(-h)                          # Display help for env
    --long(-l)                          # Include extended tool and dependency diagnostics
    --ace                               # Target Ace editor asset bundle
    --mathjax                           # Target MathJax rendering asset bundle
    action?: string@[install update]    # Optional dependency action
]

# Export a note (via Pandoc) or notebook archive to an external destination path.
export extern "nb export" [
    --help(-h)                          # Display help for export
    --force(-f)                         # Overwrite destination file if it exists
    ...args: string@nb-selectors.selector # `<selector> <dest_path>` or `notebook <name> [path]` or `pandoc <selector> ...`
]

# Add, delete or list folders inside a notebook.
export extern "nb folders(f folder)" [
    --help(-h)                          # Display help for folders
    ...nb-list-flags
    ...args: string@nb-selectors.selector # Optional `add` / `delete` action and folder path
]

# Run `git` commands or `checkpoint` / `dirty` checks inside the active notebook.
export extern "nb git" [
    --help(-h)                          # Display help for git
    ...args: string                     # `checkpoint [msg]`, `dirty`, or git arguments
]

# Display help for `nb` or a specific subcommand.
export extern "nb help(h)" [
    --pager                             # Pipe help output through pager
    --print(-p)                         # Print help directly to stdout without pager
    --readme(-r)                        # Display the full nb README
    --colors(-c)                        # Display color theme configuration guide
    --short(-s)                         # Display compact synopsis only
    --shell                             # Format help for interactive nb shell
    subcommand?: string@$NB_SUBCOMMAND_NAMES | string # Subcommand to view documentation for
]

# View git commit history log for a notebook or individual note.
export extern "nb history" [
    --help(-h)                          # Display help for history
    selector?: string@nb-selectors.selector # Optional note or notebook selector
]

# Import external files, bookmarks, URLs or notebook archives.
@example "Import a file" "nb import <path_to_file_url>"
export extern "nb import(i)" [
    --help(-h)                          # Display help for import
    --convert                           # Convert imported document to Markdown via Pandoc
    ...args: path                       # Optional mode (`bookmarks`, `copy`, `download`, `move`, `notebook`), source paths/URL, and target
]

# Inspect, verify or reconcile `.index` numeric ID files inside a notebook folder.
@global [--ancestors --commit]
export extern "nb index" [
    --help(-h)                          # Display help for index
    --ancestors                         # Apply across ancestor folders in the notebook
    --commit                            # Commit `.index` updates to git
]

# Add a filename entry to the folder `.index`.
export extern "nb index add" [
    --help(-h)                          # Display help for index add
    filename: string                    # Filename to register
    folder_path?: string                # Optional folder path inside the notebook
]

# Remove a filename entry from the folder `.index`.
export extern "nb index delete" [
    --help(-h)                          # Display help for index delete
    filename: string                    # Filename to remove
    folder_path?: string                # Optional folder path inside the notebook
]

# Open the folder `.index` file in `$EDITOR`.
export extern "nb index edit" [
    --help(-h)                          # Display help for index edit
    folder_path?: string                # Optional folder path inside the notebook
]

# Print the filename associated with a numeric `.index` ID.
export extern "nb index get_basename" [
    --help(-h)                          # Display help for index get_basename
    id: int                             # Numeric 1-based index ID
    folder_path?: string                # Optional folder path inside the notebook
]

# Print the numeric `.index` ID for a filename.
export extern "nb index get_id" [
    --help(-h)                          # Display help for index get_id
    filename: string                    # Filename in the folder
    folder_path?: string                # Optional folder path inside the notebook
]

# Print the highest numeric ID in the folder `.index`.
export extern "nb index get_max_id" [
    --help(-h)                          # Display help for index get_max_id
    folder_path?: string                # Optional folder path inside the notebook
]

# Rebuild the folder `.index` ordered by modification time.
export extern "nb index rebuild" [
    --help(-h)                          # Display help for index rebuild
    folder_path?: string                # Optional folder path inside the notebook
]

# Reconcile `.index` entries with added and deleted files on disk.
export extern "nb index reconcile" [
    --help(-h)                          # Display help for index reconcile
    folder_path?: string                # Optional folder path inside the notebook
]

# Print raw contents of the folder `.index`.
export extern "nb index show" [
    --help(-h)                          # Display help for index show
    folder_path?: string                # Optional folder path inside the notebook
]

# Replace an existing filename in `.index` with a new filename.
export extern "nb index update" [
    --help(-h)                          # Display help for index update
    existing_filename: string           # Existing filename in `.index`
    new_filename: string                # Replacement filename
    folder_path?: string                # Optional folder path inside the notebook
]

# Verify that the folder `.index` matches files on disk.
export extern "nb index verify" [
    --help(-h)                          # Display help for index verify
    folder_path?: string                # Optional folder path inside the notebook
]

# Initialize the primary `home` notebook (optionally cloning a remote git repo).
export extern "nb init" [
    --help(-h)                          # Display help for init
    --author                            # Prompt interactively for git author details
    --email: string                     # Git author email for commits in this notebook
    --name: string                      # Git author name for commits in this notebook
    remote_url?: string                 # Optional remote git repository URL to clone
    branch?: string                     # Optional git branch name
]

# List notes and notebooks in the active or specified notebook.
export extern "nb list(ls)" [
    --help(-h)                          # Display help for list
    ...nb-list-flags
    selector?: string@nb-selectors.selector # Optional notebook, folder or query filter
]

# Move, rename or convert the type of a note or folder.
export extern "nb move(mv rename)" [
    --help(-h)                          # Display help for move
    --force(-f)                         # Overwrite destination without prompting
    --reset                             # Reset note filename to its numeric timestamp default
    --to-bookmark                       # Convert note into a `.bookmark.md` item
    --to-note                           # Convert item into a plain Markdown note
    --to-title                          # Rename file slug to match the current `# Title`
    --to-todo                           # Convert note into a `.todo.md` item
    source: string@nb-selectors.selector # Source note or folder selector
    destination?: string@nb-selectors.selector # Target `[notebook:][folder/][filename]`
]

# List, create, switch, archive, export and manage notebooks.
export extern "nb notebooks(notebook nbs ns n)" [
    --help(-h)                          # Display help for notebooks
    --archived(--ar)                    # List only archived notebooks
    --unarchived(--unar)                # List only unarchived notebooks
    --global                            # Restrict to global notebooks in `$NB_DIR`
    --local                             # Restrict to local directory notebooks
    --names                             # Print bare notebook names only
    --paths                             # Print full notebook directory paths
    --author                            # Configure git author on `add` / `init`
    --email: string                     # Git author email for notebook commits
    --name: string                      # Git author name (or output name on `show`)
    --path                              # Print active/target notebook path
    --selected                          # Show notebook selected via selector prefix
    --escaped                           # Escape notebook name output
    --filename?: string                 # Resolve filename inside notebook
    --all                               # Fetch all branches on `notebooks add`
    --force(-f)                         # Force `notebooks delete` without prompt
    ...args: string@nb-notebooks.name   # Sub-action or notebook name
]

# Open a note in $EDITOR, launch a bookmarked URL, or open a notebook folder.
export extern "nb open(o)" [
    --help(-h)                          # Display help for open
    selector?: string@nb-selectors.selector # Item or notebook selector to open
]

# Preview a note, bookmarked webpage, or notebook in the terminal.
export extern "nb peek(p preview)" [
    --help(-h)                          # Display help for peek
    selector?: string@nb-selectors.selector # Item or notebook selector to preview
]

# Pin an item so it sorts at the top of listings.
export extern "nb pin" [
    --help(-h)                          # Display help for pin
    ...selectors: string@nb-selectors.selector # Item selector(s) to pin
]

# Unpin a previously pinned item.
export extern "nb unpin" [
    --help(-h)                          # Display help for unpin
    ...selectors: string@nb-selectors.selector # Item selector(s) to unpin
]

# List, install or uninstall `nb` plugins and `.nb-theme` color themes.
export extern "nb plugins(plugin)" [
    --help(-h)                          # Display help for plugins
    --paths                             # Print filesystem paths to installed plugins
    --force(-f)                         # Overwrite or remove without confirmation
    action?: string@[install uninstall list] # Plugin management action
    target?: string@nb-plugins.name     # Installed plugin name (or URL/path for `install`)
]

# Configure or inspect the git remote repository and branch of the active notebook.
export extern "nb remote" [
    --help(-h)                          # Display help for remote
    action?: string@[branches delete remove rename reset set] # Remote management action
    remote_or_branch?: string                       # Remote URL or branch name
    branch?: string                       # Target branch name
]

# Execute an external shell command inside the active notebook directory.
export extern "nb run(r)" [
    --help(-h)                          # Display help for run
    ...cmd: string@command              # Command and arguments to run in notebook working tree
]

# Search notes by full-text query, boolean operators, tags and item type.
@example "Search for notes containing a keyword" 'nb q "<keyword>"'
export extern "nb search(q grep)" [
    --help(-h)                          # Display help for search
    --all(-a)                           # Search across all notebooks in `$NB_DIR`
    --and*: string                      # Additional query terms that must also match
    --not*: string                      # Query terms to exclude
    --or*: string                       # Alternative query terms
    --list(-l)                          # Format matches as an `nb list` table
    --path                              # Print matching file paths only
    --tag(-t)*: string                  # Filter by `#tag` (or comma-separated tags)
    --tags                              # List matching tags
    --type: string@$NB_ITEM_TYPES       # Filter matches by item type
    --utility: string@[ack ag git-grep grep rg rga] # Search backend executable
    ...queries: string                  # Search query patterns or leading notebook selector
]

# Inspect and modify `nb` configuration settings in `.nbrc`.
export extern "nb settings(config set)" [
    --help(-h)                          # Display help for settings
    --long(-l)                          # Show detailed descriptions in `settings list`
    action?: string@[colors edit get list set show unset] | string@$NB_SETTINGS_KEYS | string # Sub-action or setting name (when invoked via `nb set`)
    key?: string@$NB_SETTINGS_KEYS | string # Setting name or color number
    value?: string                      # New value to assign
]

# Reset a setting in `.nbrc` back to its default value.
export extern "nb unset(reset)" [
    --help(-h)                          # Display help for unset
    key: string@$NB_SETTINGS_KEYS | string # Setting name (or `remote`) to reset
]

# Launch the interactive `nb` shell REPL.
export extern "nb shell" [
    --help(-h)                          # Display help for shell
    --clear-history                     # Clear interactive nb shell command history
    ...initial_command: string          # Optional initial nb subcommand and arguments
]

# Display, render or inspect metadata of a note or notebook.
export extern "nb show(s view)" [
    --help(-h)                          # Display help for show
    --added(-a)                         # Print timestamp when the item was first added
    --authors                           # Print git commit authors of the item
    --browse(-b)                        # Render and open item in browser
    --filename                          # Print item filename only
    --id                                # Print numeric item ID only
    --info-line                         # Print single-line summary row
    --path                              # Print absolute filesystem path of the item
    --print(-p)                         # Print raw unpaged note contents to stdout
    --relative-path                     # Print path relative to the notebook root
    --render(-r)                        # Render Markdown/document via Pandoc
    --title                             # Print extracted item title only
    --type?: string@$NB_ITEM_TYPES      # Print or test item type
    --updated(-u)                       # Print last-modified timestamp from git history
    selector?: string@nb-selectors.selector # Note or notebook selector to display
]

# Print git repository and sync status of the active or named notebook.
export extern "nb status(st stat)" [
    --help(-h)                          # Display help for status
    notebook?: string@nb-notebooks.name # Optional notebook name
]

# List, add, alias or describe custom `nb` subcommands.
export extern "nb subcommands(commands)" [
    --help(-h)                          # Display help for subcommands
    action?: string@[add alias describe list] # Subcommand registry operation
    ...args: string                     # Subcommand name and alias/description
]

# Commit local edits and synchronize with the remote git repository.
export extern "nb sync" [
    --help(-h)                          # Display help for sync
    --all(-a)                           # Synchronize all git-backed notebooks in `$NB_DIR`
]

# List and manage `.todo.md` items and individual `[ ]` / `[x]` checklist tasks.
@example "Add a todo" "nb to a <title>"
export extern "nb tasks(task todo todos t to)" [
    --help(-h)                          # Display help for tasks / todo
    --description: string               # Body description when adding a new todo
    --due: string                       # Due date timestamp when adding a new todo
    --pager                             # Pipe task list through pager
    --related(-r)*: string              # Related URL or item selector
    --tags: string                      # Comma-separated `#tags` filter or assignment
    --task*: string                     # Add checklist subtasks when creating a todo
    ...args: string@[add closed do open tasks undo] | string@nb-selectors.selector # Action, selector, or title
]

# Update `nb` in place to the latest upstream version.
export extern "nb update(upgrade)" [
    --help(-h)                          # Display help for update
]

# Switch the active notebook in `$NB_DIR/.current`.
export extern "nb use(u)" [
    --help(-h)                          # Display help for use
    notebook: string@nb-notebooks.name  # Notebook name to make active
]

# Display the installed `nb` version.
export extern "nb version" [
    --help(-h)                          # Display help for version
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
