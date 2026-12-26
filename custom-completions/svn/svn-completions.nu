# Completions for Apache Subversion (`svn`), modeled in Nushell's completion language.

def --wrapped svn-lines [...args: string]: nothing -> list<string> {
    try {
        let out = ^svn ...$args --non-interactive | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

const svn_cert_failures = {
    "unknown-ca": "Accept unknown certificate authority"
    "cn-mismatch": "Accept server hostname mismatch"
    expired: "Accept expired server certificate"
    "not-yet-valid": "Accept not-yet-valid server certificate"
    other: "Accept other SSL certificate errors"
}

const svn_config_files = {
    config: "Client configuration file"
    servers: "Server network and proxy configuration"
}

const svn_rev_keywords = {
    HEAD: "Latest revision in the repository"
    BASE: "Base revision of working copy item"
    COMMITTED: "Last revision at or before BASE"
    PREV: "Revision immediately before COMMITTED"
}

const svn_accept_actions = {
    postpone: "Leave conflicts to resolve later"
    working: "Accept current working copy file"
    base: "Accept pristine BASE version"
    "mine-conflict": "Prefer local changes on conflict hunks"
    "theirs-conflict": "Prefer incoming changes on conflict hunks"
    "mine-full": "Prefer local file in full"
    "theirs-full": "Prefer incoming file in full"
    edit: "Open conflicted file in text editor"
    launch: "Launch external merge conflict tool"
    recommended: "Apply Subversion's recommended resolution"
    p: "Shorthand for postpone"
    mc: "Shorthand for mine-conflict"
    tc: "Shorthand for theirs-conflict"
    mf: "Shorthand for mine-full"
    tf: "Shorthand for theirs-full"
    e: "Shorthand for edit"
    l: "Shorthand for launch"
    r: "Shorthand for recommended"
}

const svn_depths = {
    empty: "Include only the target itself"
    files: "Target and its immediate file children"
    immediates: "Target and all immediate children"
    infinity: "Target and full directory subtree"
}

const svn_set_depths = {
    exclude: "Remove target from working copy"
    empty: "Include only the target itself"
    files: "Target and its immediate file children"
    immediates: "Target and all immediate children"
    infinity: "Target and full directory subtree"
}

const svn_show_items = {
    kind: "Node kind of target (file or dir)"
    url: "Full repository URL of target"
    "relative-url": "Repository-relative ^/ URL of target"
    "repos-root-url": "Root URL of the repository"
    "repos-uuid": "UUID of the repository"
    "repos-size": "File size in the repository"
    revision: "Revision of target"
    "last-changed-revision": "Most recent revision modifying target"
    "last-changed-date": "Timestamp of last change to target"
    "last-changed-author": "Author of last change to target"
    "wc-root": "Root path of the working copy"
    schedule: "Working copy scheduling state"
    depth: "Recorded checkout depth in working copy"
    changelist: "Changelist associated with target"
    "wc-compatible-version": "Oldest client compatible with WC format"
    "store-pristine": "Whether WC stores local pristine files"
}

const svn_show_revs = {
    merged: "Revisions already merged from source"
    eligible: "Revisions eligible to merge from source"
}

const svn_native_eols = {
    LF: "Unix line feed (\\n)"
    CR: "Classic Mac carriage return (\\r)"
    CRLF: "Windows carriage return + line feed (\\r\\n)"
}

const svn_store_pristines = {
    yes: "Store pristine copies locally in .svn"
    no: "Fetch pristine contents on demand"
}

const svn_props = {
    "svn:ignore": "Newline-separated ignore glob patterns"
    "svn:global-ignores": "Inheritable directory ignore patterns"
    "svn:keywords": "Keyword substitution list (Id, Rev, Date)"
    "svn:executable": "Mark file executable on Unix checkouts"
    "svn:eol-style": "Line-ending normalization mode"
    "svn:mime-type": "MIME content type of file"
    "svn:externals": "External repository checkout definitions"
    "svn:needs-lock": "Require lock before editing file"
    "svn:auto-props": "Inheritable automatic file properties"
    "svn:mergeinfo": "Recorded merge tracking metadata"
}

# Active changelists in the working copy
@refresh 10sec --watch [.svn/wc.db]
def svn-changelists []: nothing -> list<string> {
    svn-lines status
    | parse --regex "^--- Changelist '(?<name>[^']+)':"
    | get name
    | uniq
}

# Working copy files with status descriptions
@refresh 10sec --watch [.svn/wc.db]
def svn-status-files []: nothing -> table<value: string, status: string, description: string> {
    let kinds = {
        M: 'Modified'
        A: 'Added'
        D: 'Deleted'
        C: 'Conflicted'
        R: 'Replaced'
        '!': 'Missing'
        '?': 'Unversioned'
        '~': 'Obstructed'
    }
    svn-lines status
    | where {|l| not ($l starts-with '---') }
    | parse --regex '^(?<code>[MADCR!?~I ])[MC ][L ][+ ][SX ][KOTB ][C ] (?<value>\S.*)$'
    | update code { str trim }
    | where code != ''
    | each {|r|
        let desc = ($kinds | get --optional $r.code | default $r.code)
        {value: ($r.value | str trim), status: $r.code, description: $desc}
    }
}

# Experimental shelves in the working copy
@refresh 15sec --watch [.svn/experimental/shelves .svn/wc.db]
def svn-shelves []: nothing -> list<string> {
    svn-lines x-shelf-list -q
}

# Subversion revision specifier: keyword, number, or `{DATE}`
type svn-revision = string@$svn_rev_keywords
                  | ["{" date: text "}"]
                  | [("r")? rev_num: int]

# Single revision or `R1:R2` range
type svn-revision-range = [start: svn-revision (":" end: svn-revision)?]

# Change revision or reverse change `-M` / `M-N`
type svn-change-item = [("-")? ("r")? rev: int ("-" ("r")? end_rev: int)?]

# Comma-separated list of changes for `-c`/`--change`
type svn-change-spec = list<svn-change-item>

# Path or URL with optional `@PEGREV` suffix
type svn-peg-target = [target: path ("@" peg: svn-revision)?]

# Commit log message options (`SVN_CL__LOG_MSG_OPTIONS`)
type svn-log-msg-flags = (
    --message(-m): string                      # Specify commit log message text
    --file(-F): path                           # Read commit log message from file
    --force-log                                # Force validity of log message source
    --editor-cmd: string                       # External editor command for message
    --encoding: string                         # Character encoding of log message
    --with-revprop*: [prop: string ("=" val: text)?]  # Set revision property on new commit
)

# Apache Subversion command-line client
@global [
    --username
    --password
    --password-from-stdin
    --no-auth-cache
    --non-interactive
    --force-interactive
    --trust-server-cert
    --trust-server-cert-failures
    --config-dir
    --config-option
]
@at-most-one [--non-interactive --force-interactive]
@requires [--trust-server-cert] [--non-interactive]
@requires [--trust-server-cert-failures] [--non-interactive]
export extern svn [
    --username: string                         # Specify authentication username
    --password: string                         # Specify authentication password
    --password-from-stdin                      # Read authentication password from stdin
    --no-auth-cache                            # Do not cache authentication tokens
    --non-interactive                          # Do no interactive prompting
    --force-interactive                        # Force interactive prompting
    --trust-server-cert                        # Accept unknown SSL server certificates
    --trust-server-cert-failures: list<string@$svn_cert_failures>  # Ignored SSL cert failure kinds
    --config-dir: directory                    # Read user configuration files from dir
    --config-option*: [file: string@$svn_config_files ":" section: string ":" opt: string "=" val: text]  # Set FILE:SECTION:OPTION=VALUE
    --version                                  # Show program version information
    --quiet(-q)                                # Print only version number with --version
    --verbose(-v)                              # Print extra system details with --version
    --help(-h)                                 # Show general Subversion help
]

# Put new files and directories under version control
@at-most-one [--auto-props --no-auto-props]
@example "Put files and directories under version control, scheduling them for addition to repository" "svn add <path_to_file_or_directory>"
@example "Add files or folders" 'svn add "path/item"'
export extern "svn add" [
    --targets: path                            # Read additional target paths from file
    --non-recursive(-N)                        # Obsolete; same as --depth=empty
    --depth: string@$svn_depths                # Limit recursion depth
    --quiet(-q)                                # Print nothing or only summary info
    --force                                    # Recurse into already versioned dirs
    --no-ignore                                # Do not disregard default/svn:ignore rules
    --auto-props                               # Enable automatic property assignment
    --no-auto-props                            # Disable automatic property assignment
    --parents                                  # Add intermediate parent directories
    --
    ...paths: path
]

# Manage cached authentication credentials
export extern "svn auth" [
    --remove                                   # Remove matching cached credentials
    --show-passwords                           # Display cached plaintext passwords
    ...patterns: string                        # Credential attribute glob patterns
]

# Show when each line of a file was last (or next) changed
export extern "svn blame(praise annotate ann)" [
    --revision(-r): svn-revision-range         # Revision or M:N range to annotate
    --verbose(-v)                              # Print extra blame timestamps and paths
    --use-merge-history(-g)                    # Use merge history from mergeinfo
    --incremental                              # Give output suitable for concatenation
    --xml                                      # Output in XML format
    --extensions(-x): string                   # Pass arguments to diff engine
    --force                                    # Treat binary files as text
    ...targets: svn-peg-target
]

# Output the content of specified files or URLs
export extern "svn cat" [
    --revision(-r): svn-revision-range         # Revision to read content from
    --ignore-keywords                          # Do not expand svn:keywords
    ...targets: svn-peg-target
]

# Associate (or dissociate) working copy paths with a changelist
@example "Add files to a changelist, creating the changelist if it does not exist" "svn cl <changelist_name> <path_to_file1> <path_to_file2>"
@example "Remove files from a changelist" "svn cl --remove <path_to_file1> <path_to_file2>"
@example "Remove the whole changelist at once" "svn cl --remove -R --changelist <changelist_name> ."
@example "Add the contents of a space-separated list of directories to a changelist" "svn cl -R <changelist_name> <path_to_directory1> <path_to_directory2>"
export extern "svn changelist(cl)" [
    --quiet(-q)                                # Print nothing or only summary
    --recursive(-R)                            # Descend recursively
    --depth: string@$svn_depths                # Limit operation by depth
    --remove                                   # Remove changelist association
    --targets: path                            # Read target paths from file
    --changelist(--cl)*: string@svn-changelists  # Filter targets by existing changelist
    ...args: string
]

# Check out a working copy from a repository
@example "Check out a working copy from a repository" "svn co <file_path_to_repository>"
export extern "svn checkout(co)" [
    --revision(-r): svn-revision-range         # Target revision to check out
    --quiet(-q)                                # Print nothing or only summary
    --non-recursive(-N)                        # Obsolete; same as --depth=files
    --depth: string@$svn_depths                # Limit checkout depth
    --force                                    # Tolerate obstructing unversioned paths
    --ignore-externals                         # Do not check out svn:externals
    --compatible-version: string               # Working copy format version (e.g. 1.15)
    --store-pristine: string@$svn_store_pristines  # Local pristine storage policy
    ...urls_and_path: string                   # Repository URL[@REV]... and optional PATH
]

# Clean up working copy locks, unfinished operations, or unversioned files
export extern "svn cleanup" [
    --remove-unversioned                       # Delete all unversioned items
    --remove-ignored                           # Delete all ignored items
    --vacuum-pristines                         # Remove unreferenced pristine files
    --include-externals                        # Also clean up svn:externals checkouts
    --quiet(-q)                                # Print nothing or only summary
    --diff3-cmd: string                        # Deprecated external merge command
    ...wcpaths: directory
]

# Send changes from your working copy to the repository
@example "Commit a changelist" "svn commit --changelist <changelist_name>"
@example "Send changes from your working copy to the repository" "svn ci -m <commit_log_message> <path_to_directory>"
@example "Commit changes to repo" 'svn commit -m "message" "/path"'
export extern "svn commit(ci)" [
    --quiet(-q)                                # Print nothing or only summary
    --non-recursive(-N)                        # Obsolete; same as --depth=empty
    --depth: string@$svn_depths                # Limit commit recursion depth
    --targets: path                            # Read target paths from file
    --no-unlock                                # Keep working copy locks after commit
    --changelist(--cl)*: string@svn-changelists  # Operate only on members of changelist
    --keep-changelists                         # Do not clear changelists after commit
    --include-externals                        # Commit changes in externals too
    ...svn-log-msg-flags
    --
    ...paths: string@svn-status-files.value
]

# Copy files and directories in a working copy or repository
export extern "svn copy(cp)" [
    --revision(-r): svn-revision-range         # Source revision to copy from
    --quiet(-q)                                # Print nothing or only summary
    --ignore-externals                         # Ignore externals definitions
    --parents                                  # Create intermediate parent directories
    --pin-externals                            # Pin svn:externals to current revisions
    ...svn-log-msg-flags
    ...sources_and_dst: svn-peg-target
]

# Remove files and directories from version control
export extern "svn delete(del remove rm)" [
    --force                                    # Delete locally modified or unversioned
    --quiet(-q)                                # Print nothing or only summary
    --targets: path                            # Read target paths from file
    --keep-local                               # Keep files on disk in working copy
    ...svn-log-msg-flags
    --
    ...targets: path
]

# Display local changes or differences between two revisions or paths
@at-most-one [--internal-diff --diff-cmd]
@at-most-one [--ignore-properties --properties-only]
@example "Show what changed in local file" 'svn diff "/path/filename"'
export extern "svn diff(di)" [
    --revision(-r): svn-revision-range         # Revision or N:M range to compare
    --change(-c): svn-change-spec              # Change made by revision M
    --old: string                              # Use target[@REV] as older diff target
    --new: string                              # Use target[@REV] as newer diff target
    --non-recursive(-N)                        # Obsolete; same as --depth=files
    --depth: string@$svn_depths                # Limit operation by depth
    --diff-cmd: string                         # External diff program
    --internal-diff                            # Override config diff-cmd with built-in
    --extensions(-x): string                   # Options for diff engine (-u, -b, -w, -p)
    --no-diff-added                            # Do not print differences for added files
    --no-diff-deleted                          # Do not print differences for deleted
    --ignore-properties                        # Ignore property changes
    --properties-only                          # Show only property changes
    --show-copies-as-adds                      # Do not diff copied files with source
    --notice-ancestry                          # Notice ancestry when calculating diff
    --summarize                                # Show high-level change summary only
    --changelist(--cl)*: string@svn-changelists  # Operate only on members of changelist
    --force                                    # Diff binary files as text
    --xml                                      # Output summary in XML
    --git                                      # Use git extended diff format
    --patch-compatible                         # Generate diff compatible with patch
    --
    ...targets: svn-peg-target
]

# Create a clean unversioned copy of a tree
export extern "svn export" [
    --revision(-r): svn-revision-range         # Revision to export
    --quiet(-q)                                # Print nothing or only summary
    --non-recursive(-N)                        # Obsolete; same as --depth=files
    --depth: string@$svn_depths                # Limit export depth
    --force                                    # Overwrite existing destination files
    --native-eol: string@$svn_native_eols      # Line-ending marker for native files
    --ignore-externals                         # Do not export svn:externals
    --ignore-keywords                          # Do not expand svn:keywords
    source: svn-peg-target                     # Working copy path or repository URL
    dest?: path                                # Destination path
]

# Describe the usage of Subversion or its subcommands
@example "Show help for 'svn diff'" "svn help diff"
export extern "svn help(? h)" [
    --verbose(-v)                              # Include global options in help output
    ...subcommands: string
]

# Commit an unversioned file or tree into the repository
@at-most-one [--auto-props --no-auto-props]
export extern "svn import" [
    --quiet(-q)                                # Print nothing or only summary
    --non-recursive(-N)                        # Obsolete; same as --depth=files
    --depth: string@$svn_depths                # Limit import depth
    --auto-props                               # Enable automatic property assignment
    --no-auto-props                            # Disable automatic property assignment
    --force                                    # Import files normally skipped
    --no-ignore                                # Do not skip ignored file patterns
    ...svn-log-msg-flags
    source: path                               # Local path (or URL if source is '.')
    url?: string                               # Target repository URL
]

# Display metadata about a local or remote item
export extern "svn info" [
    --revision(-r): svn-revision-range         # Inspect target at revision
    --recursive(-R)                            # Descend recursively
    --human-readable(-H)                       # Format sizes with binary unit suffixes
    --depth: string@$svn_depths                # Limit operation by depth
    --targets: path                            # Read target paths from file
    --incremental                              # Give output suitable for concatenation
    --xml                                      # Output in XML format
    --changelist(--cl)*: string@svn-changelists  # Operate only on members of changelist
    --include-externals                        # Include externals in recursive info
    --show-item: string@$svn_show_items        # Print only the requested metadata field
    --no-newline                               # Omit trailing newline on single item
    --x-viewspec: string@[classic svn11]       # Export experimental WC viewspec
    ...targets: svn-peg-target
]

# List directory entries in the repository
export extern "svn list(ls)" [
    --revision(-r): svn-revision-range         # List entries as of revision
    --verbose(-v)                              # Print author, rev, size, and date
    --recursive(-R)                            # Descend recursively
    --human-readable(-H)                       # Show sizes with base-2 unit suffixes
    --depth: string@$svn_depths                # Limit directory listing depth
    --incremental                              # Give output suitable for concatenation
    --xml                                      # Output in XML format
    --include-externals                        # Also list externals targets
    --search*: string                          # Glob pattern to filter entry names
    ...targets: svn-peg-target
]

# Lock working copy paths or URLs in the repository
export extern "svn lock" [
    --targets: path                            # Read target paths from file
    --message(-m): string                      # Specify lock comment text
    --file(-F): path                           # Read lock comment from file
    --force-log                                # Force validity of lock comment source
    --encoding: string                         # Character encoding of lock comment
    --force                                    # Steal locks from another user or WC
    --quiet(-q)                                # Print nothing or only summary
    ...targets: path
]

# Show the log messages for a set of revisions and/or paths
@at-most-one [--with-all-revprops --with-no-revprops]
@at-most-one [--internal-diff --diff-cmd]
@example "Display changes from the last 10 revisions, showing modified files for each revision" "svn log -vl 10"
export extern "svn log" [
    --revision(-r)*: svn-revision-range        # Revision or range to display
    --change(-c)*: svn-change-spec             # Log entry for specific change M
    --quiet(-q)                                # Omit log message body
    --verbose(-v)                              # Also print all affected paths
    --use-merge-history(-g)                    # Include merged revisions from mergeinfo
    --targets: path                            # Read target paths from file
    --stop-on-copy                             # Do not cross copies while traversing
    --incremental                              # Give output suitable for concatenation
    --xml                                      # Output in XML format
    --limit(-l): int                           # Maximum number of log entries
    --with-all-revprops                        # Retrieve all revision properties
    --with-no-revprops                         # Retrieve no revision properties
    --with-revprop*: string                    # Retrieve specific revision property
    --depth: string@$svn_depths                # Limit --diff output depth
    --diff                                     # Produce diff output for each commit
    --diff-cmd: string                         # External diff command
    --internal-diff                            # Use built-in diff engine
    --extensions(-x): string                   # Pass flags to diff engine
    --search*: string                          # Filter log entries matching pattern
    --search-and*: string                      # Combine pattern with previous --search
    ...targets: svn-peg-target
]

# Merge changes from a branch or revision range into a working copy
export extern "svn merge" [
    --revision(-r)*: svn-revision-range        # Revision range(s) N:M to merge
    --change(-c)*: svn-change-spec             # Specific change(s) M to cherry-pick
    --non-recursive(-N)                        # Obsolete; same as --depth=files
    --depth: string@$svn_depths                # Limit merge depth
    --quiet(-q)                                # Print nothing or only summary
    --force                                    # Force deletions even on local mismatch
    --dry-run                                  # Try operation without making changes
    --diff3-cmd: string                        # External 3-way merge command
    --record-only                              # Record mergeinfo without applying diffs
    --extensions(-x): string                   # Pass flags to merge engine
    --ignore-ancestry                          # Disable merge tracking and ancestry
    --accept: string@$svn_accept_actions       # Automatic conflict resolution action
    --reintegrate                              # Deprecated lump-sum reintegrate merge
    --allow-mixed-revisions                    # Permit merging into mixed-revision WC
    --verbose(-v)                              # Print extra merge progress details
    ...sources_and_wcpath: svn-peg-target
]

# Display merge-related tracking information
export extern "svn mergeinfo" [
    --revision(-r): svn-revision-range         # Restrict source to revision range
    --recursive(-R)                            # Descend recursively
    --quiet(-q)                                # Print minimal output
    --verbose(-v)                              # Print extra merge details
    --depth: string@$svn_depths                # Limit operation by depth
    --show-revs: string@$svn_show_revs         # Show merged or eligible revisions
    --log                                      # Print full log messages for revisions
    --incremental                              # Give output suitable for concatenation
    source: svn-peg-target                     # Source branch URL or path
    target?: svn-peg-target                    # Target working copy path or URL
]

# Create a new directory under version control
export extern "svn mkdir" [
    --quiet(-q)                                # Print nothing or only summary
    --parents                                  # Create intermediate directories
    ...svn-log-msg-flags
    ...targets: path
]

# Move or rename an item in a working copy or repository
export extern "svn move(mv rename ren)" [
    --revision(-r): svn-revision-range         # Deprecated revision option
    --quiet(-q)                                # Print nothing or only summary
    --force                                    # Move even with local modifications
    --parents                                  # Create intermediate parent directories
    --allow-mixed-revisions                    # Allow move across mixed-revision subtree
    ...svn-log-msg-flags
    ...sources_and_dst: path
]

# Apply a unified diff patch file to the working copy
export extern "svn patch" [
    --quiet(-q)                                # Print nothing or only summary
    --dry-run                                  # Preview patch application without edits
    --strip: int                               # Number of leading path components to strip
    --reverse-diff                             # Apply the patch in reverse
    --ignore-whitespace                        # Ignore whitespace when matching context
    patchfile: path                            # Patch file to apply
    wcpath?: directory                         # Target working copy directory
]

# Remove a property from files, directories, or a revision
export extern "svn propdel(pdel pd)" [
    --quiet(-q)                                # Print nothing or only summary
    --recursive(-R)                            # Descend recursively
    --depth: string@$svn_depths                # Limit operation by depth
    --revision(-r): svn-revision               # Target revision (with --revprop)
    --revprop                                  # Operate on unversioned revision property
    --changelist(--cl)*: string@svn-changelists  # Operate only on members of changelist
    propname: string@$svn_props                # Property name to delete
    ...paths: path
]

# Edit a property with an external editor
export extern "svn propedit(pedit pe)" [
    --revision(-r): svn-revision               # Target revision (with --revprop)
    --revprop                                  # Operate on unversioned revision property
    --force                                    # Force potentially unsafe property value
    ...svn-log-msg-flags
    propname: string@$svn_props                # Property name to edit
    ...targets: svn-peg-target
]

# Print the value of a property on files, directories, or revisions
@at-most-one [--verbose --no-newline]
export extern "svn propget(pget pg)" [
    --verbose(-v)                              # Print path, name, and indented value
    --recursive(-R)                            # Descend recursively
    --depth: string@$svn_depths                # Limit operation by depth
    --revision(-r): svn-revision               # Inspect properties at revision
    --revprop                                  # Operate on unversioned revision property
    --no-newline(--strict)                     # Output raw value without trailing newline
    --xml                                      # Output in XML format
    --changelist(--cl)*: string@svn-changelists  # Operate only on members of changelist
    --show-inherited-props                     # Also show properties from parent dirs
    propname: string@$svn_props                # Property name to query
    ...targets: svn-peg-target
]

# List all properties on files, directories, or revisions
export extern "svn proplist(plist pl)" [
    --verbose(-v)                              # Also print property values
    --recursive(-R)                            # Descend recursively
    --depth: string@$svn_depths                # Limit operation by depth
    --revision(-r): svn-revision               # Inspect properties at revision
    --quiet(-q)                                # Do not print path headers
    --revprop                                  # List unversioned revision properties
    --xml                                      # Output in XML format
    --changelist(--cl)*: string@svn-changelists  # Operate only on members of changelist
    --show-inherited-props                     # Include properties inherited from parents
    ...targets: svn-peg-target
]

# Set the value of a property on files, directories, or revisions
export extern "svn propset(pset ps)" [
    --file(-F): path                           # Read property value from file
    --encoding: string                         # Character encoding of property value
    --quiet(-q)                                # Print nothing or only summary
    --revision(-r): svn-revision               # Target revision (with --revprop)
    --targets: path                            # Read target paths from file
    --recursive(-R)                            # Descend recursively
    --depth: string@$svn_depths                # Limit operation by depth
    --revprop                                  # Set unversioned revision property
    --force                                    # Skip standard property value checks
    --changelist(--cl)*: string@svn-changelists  # Operate only on members of changelist
    propname: string@$svn_props                # Property name to set
    ...args: string
]

# Relocate the working copy to point to a different repository root URL
export extern "svn relocate" [
    --ignore-externals                         # Do not relocate svn:externals checkouts
    from_or_to_url: string                     # Old prefix or new target repository URL
    to_prefix?: string                         # New URL prefix
    ...wcpaths: directory
]

# Resolve conflicts on working copy files or directories
export extern "svn resolve" [
    --targets: path                            # Read target paths from file
    --recursive(-R)                            # Descend recursively
    --depth: string@$svn_depths                # Limit operation by depth
    --quiet(-q)                                # Print nothing or only summary
    --accept: string@$svn_accept_actions       # Automatic conflict resolution source
    --
    ...paths: string@svn-status-files.value(status: C)
]

# Remove conflicted state marker on working copy items (deprecated)
export extern "svn resolved" [
    --targets: path                            # Read target paths from file
    --recursive(-R)                            # Descend recursively
    --depth: string@$svn_depths                # Limit operation by depth
    --quiet(-q)                                # Print nothing or only summary
    ...paths: string@svn-status-files.value(status: C)
]

# Restore pristine working copy state and undo local edits
@example "Revert local uncommited changes" 'svn revert "/path/file"'
export extern "svn revert" [
    --targets: path                            # Read target paths from file
    --recursive(-R)                            # Descend recursively
    --depth: string@$svn_depths                # Limit operation by depth
    --quiet(-q)                                # Print nothing or only summary
    --changelist(--cl)*: string@svn-changelists  # Operate only on members of changelist
    --remove-added                             # Also delete newly added files from disk
    --
    ...paths: string@svn-status-files.value
]

# Print the status of working copy files and directories
export extern "svn status(stat st)" [
    --show-updates(-u)                         # Contact server and display out-of-date
    --verbose(-v)                              # Print full revision info on every item
    --non-recursive(-N)                        # Obsolete; same as --depth=immediates
    --depth: string@$svn_depths                # Limit status depth
    --revision(-r): svn-revision               # Compare against specified server revision
    --quiet(-q)                                # Do not print unversioned items
    --no-ignore                                # Include ignored items in status output
    --incremental                              # Give output suitable for concatenation
    --xml                                      # Output in XML format
    --ignore-externals                         # Ignore externals definitions
    --changelist(--cl)*: string@svn-changelists  # Filter by changelist name
    --
    ...paths: path
]

# Update the working copy to a different URL within the same repository
export extern "svn switch(sw)" [
    --revision(-r): svn-revision-range         # Switch to target at revision
    --non-recursive(-N)                        # Obsolete; same as --depth=files
    --depth: string@$svn_depths                # Limit operation by depth
    --set-depth: string@$svn_set_depths        # Set new sticky working copy depth
    --quiet(-q)                                # Print nothing or only summary
    --diff3-cmd: string                        # External 3-way merge command
    --ignore-externals                         # Ignore externals definitions
    --ignore-ancestry                          # Allow switch with no common ancestry
    --force                                    # Handle obstructing unversioned paths
    --accept: string@$svn_accept_actions       # Automatic conflict resolution action
    --relocate                                 # Deprecated alias for svn relocate
    url: string                                # Target branch/tag URL[@PEGREV]
    wcpath?: directory                         # Working copy path
]

# Unlock working copy paths or repository URLs
export extern "svn unlock" [
    --targets: path                            # Read target paths from file
    --force                                    # Break locks owned by another user or WC
    --quiet(-q)                                # Print nothing or only summary
    ...targets: path
]

# Bring changes from the repository into the working copy
@example "Update working copy from repository" 'svn update "/path"'
export extern "svn update(up)" [
    --revision(-r): svn-revision-range         # Update to specified revision
    --non-recursive(-N)                        # Obsolete; same as --depth=files
    --depth: string@$svn_depths                # Limit update depth
    --set-depth: string@$svn_set_depths        # Set new sticky working copy depth
    --quiet(-q)                                # Print nothing or only summary
    --diff3-cmd: string                        # External 3-way merge command
    --force                                    # Handle unversioned obstructions
    --ignore-externals                         # Do not update svn:externals
    --changelist(--cl)*: string@svn-changelists  # Update only members of changelist
    --editor-cmd: string                       # External editor for interactive resolve
    --accept: string@$svn_accept_actions       # Automatic conflict resolution action
    --parents                                  # Create intermediate sparse parents
    --adds-as-modification                     # Treat incoming add obstructions as mod
    --
    ...paths: path
]

# Upgrade the metadata storage format for a working copy
export extern "svn upgrade" [
    --quiet(-q)                                # Print nothing or only summary
    --compatible-version: string               # Target working copy compatibility version
    ...wcpaths: directory
]

# Show shelved changes as a diff (experimental)
export extern "svn x-shelf-diff" [
    --summarize                                # Show high-level change summary only
    shelf: string@svn-shelves                  # Shelf name
    version?: int                              # Shelf checkpoint version
]

# Delete an experimental shelf
export extern "svn x-shelf-drop" [
    shelf: string@svn-shelves                  # Shelf name to delete
    ...paths: directory
]

# List experimental shelves in working copy
export extern "svn x-shelf-list(x-shelves)" [
    --quiet(-q)                                # Print shelf names only
    --verbose(-v)                              # Include detailed shelf metadata
    ...paths: directory
]

# List which experimental shelf affects each path
export extern "svn x-shelf-list-by-paths" [
    ...paths: path
]

# Show checkpoint versions of an experimental shelf
export extern "svn x-shelf-log" [
    --quiet(-q)                                # Compact shelf version output
    --verbose(-v)                              # Detailed shelf version output
    shelf: string@svn-shelves                  # Shelf name
    ...paths: directory
]

# Copy local changes onto a new version of a shelf
export extern "svn x-shelf-save" [
    --quiet(-q)                                # Print nothing or only summary
    --dry-run                                  # Preview without modifying shelf
    --depth: string@$svn_depths                # Limit operation by depth
    --targets: path                            # Read target paths from file
    --changelist*: string@svn-changelists      # Operate only on members of changelist
    ...svn-log-msg-flags
    shelf: string@svn-shelves                  # Shelf name
    ...paths: path
]

# Move local changes onto a shelf and revert working copy
export extern "svn x-shelve" [
    --quiet(-q)                                # Print nothing or only summary
    --dry-run                                  # Preview shelving without reverting
    --keep-local                               # Keep local modifications in WC
    --depth: string@$svn_depths                # Limit operation by depth
    --targets: path                            # Read target paths from file
    --changelist*: string@svn-changelists      # Operate only on members of changelist
    ...svn-log-msg-flags
    shelf: string@svn-shelves                  # Shelf name
    ...paths: path
]

# Copy shelved changes back into the working copy
export extern "svn x-unshelve" [
    --drop                                     # Delete shelf after applying
    --quiet(-q)                                # Print nothing or only summary
    --dry-run                                  # Preview unshelving without edits
    --force                                    # Unshelve even into dirty files
    shelf?: string@svn-shelves                 # Shelf name
    version?: int                              # Shelf checkpoint version
]

# Copy local modifications from one working copy to another
export extern "svn x-wc-copy-mods" [
    src_wc_path: directory                     # Source working copy path
    dst_wc_path: directory                     # Destination working copy path
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
