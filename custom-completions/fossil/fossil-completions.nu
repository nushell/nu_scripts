# Completions for Fossil SCM (`fossil`), modeled in Nushell's completion language.

def --wrapped fossil-lines [...args: string]: nothing -> list<string> {
    try {
        let out = ^fossil ...$args | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

const fossil_wiki_mimetypes = {
    "text/x-fossil-wiki": "Native Fossil wiki markup"
    "text/x-markdown": "Markdown formatted document"
    "text/plain": "Plain unformatted text"
    fossil: "Shorthand for text/x-fossil-wiki"
    markdown: "Shorthand for text/x-markdown"
    plain: "Shorthand for text/plain"
}

const fossil_tag_artifact_types = {
    ci: "Check-in artifacts"
    w: "Wiki page artifacts"
    e: "Event or technote artifacts"
    f: "Forum post artifacts"
    t: "Ticket change artifacts"
}

const fossil_tag_kinds = {
    cancel: "Cancellation control tags"
    singleton: "Non-propagating single-checkin tags"
    propagated: "Branch-propagating tags"
}

const fossil_config_areas = {
    all: "All transferable configuration areas"
    email: "Email notification configuration"
    interwiki: "Interwiki link prefix map"
    project: "Project name and description"
    shun: "Shunned artifact list"
    skin: "Web UI theme and CSS skin"
    ticket: "Ticket schema and report templates"
    user: "User accounts and capabilities"
    alias: "URL path aliases"
    subscriber: "Alert subscribers"
}

const fossil_fts_types = {
    "check-in": "Check-in commit comments"
    document: "Embedded repository documentation"
    ticket: "Issue tracker tickets"
    wiki: "Wiki articles"
    technote: "Timeline technical notes"
    forum: "Discussion forum posts"
    help: "Built-in help documentation"
    all: "All searchable artifact categories"
}

const fossil_fts_tokenizers = {
    porter: "Porter English stemming tokenizer"
    on: "Enable default Porter tokenizer"
    off: "Disable index tokenization"
    trigram: "Substring 3-gram tokenizer"
    unicode61: "Unicode 6.1 word tokenizer"
}

const fossil_timeline_types = {
    ci: "Check-ins only"
    e: "Technotes / events only"
    f: "Forum posts only"
    t: "Ticket changes only"
    w: "Wiki edits only"
    all: "All timeline artifact types"
}

const fossil_hook_types = {
    "after-receive": "Run after receiving synced artifacts"
    "before-commit": "Validate before local commit completes"
    commit: "Run asynchronously after commit"
    disabled: "Keep hook stored without executing"
}

const fossil_hash_policies = {
    sha1: "160-bit SHA1 artifact hashes"
    auto: "Auto-upgrade to SHA3-256 on need"
    "sha3": "256-bit SHA3 artifact hashes"
    "sha3-only": "Require SHA3-256 exclusively"
    shun-sha1: "Reject incoming SHA1 artifacts"
}

# Branches in the Fossil repository
@refresh 15sec --watch [.fslckout _FOSSIL_]
def fossil-branches []: nothing -> list<string> {
    fossil-lines branch list --all
    | each {|l| $l | str replace --regex '^[#* ]+' '' | str trim }
    | where $it != ''
}

# Tags in the Fossil repository
@refresh 30sec --watch [.fslckout _FOSSIL_]
def fossil-tags []: nothing -> list<string> {
    fossil-lines tag list
}

# Check-in symbolic names, branches, and tags
@refresh 15sec --watch [.fslckout _FOSSIL_]
def fossil-revisions []: nothing -> table<value: string, description: string> {
    let special = [
        {value: 'trunk', description: 'Main trunk branch'}
        {value: 'current', description: 'Current checked-out version'}
        {value: 'next', description: 'Child of current check-in'}
        {value: 'previous', description: 'Primary parent of current check-in'}
        {value: 'root:trunk', description: 'Branch origin of trunk'}
    ]
    let br = fossil-branches | each {|b| {value: $b, description: 'Branch'} }
    let tg = fossil-tags | each {|t| {value: $t, description: 'Tag'} }
    $special ++ $br ++ $tg
}

# Configured named remotes
@refresh 30sec --watch [.fslckout _FOSSIL_]
def fossil-remotes []: nothing -> table<value: string, description: string> {
    let rows = fossil-lines remote list | parse --regex '^(?<value>\S+)\s+(?<description>\S.*)$'
    if ($rows | is-empty) {
        [{value: 'default', description: 'Default sync remote'}]
    } else {
        $rows
    }
}

# Saved stashes in the open checkout
@refresh 15sec --watch [.fslckout _FOSSIL_]
def fossil-stashes []: nothing -> table<value: string, description: string> {
    fossil-lines stash list
    | parse --regex '^\s*(?<value>\d+):\s+\[(?<hash>[^\]]+)\]\s+on\s+(?<description>.*)$'
    | select value description
}

# Repository and global Fossil settings
@refresh 30sec --watch [.fslckout _FOSSIL_]
def fossil-settings []: nothing -> list<string> {
    let live = fossil-lines settings | parse --regex '^(?<name>\S+)' | get name
    if ($live | is-empty) {
        [
            access-log admin-log allow-symlinks auto-captcha auto-hyperlink
            auto-shun autosync autosync-tries binary-glob case-sensitive
            clean-glob cleartext-password-warning crlf-glob default-csp
            default-perms diff-binary diff-command dont-push editor
            empty-dirs encoding-glob gdiff-command gmerge-command hash-digits
            hooks http-port ignore-glob keep-glob localauth main-branch
            manifest max-loadavg max-upload mtime-changes pgp-command
            proxy relative-paths repo-cksum self-register ssh-command
            ssl-ca-location ssl-identity uv-sync web-browser
        ]
    } else {
        $live
    }
}

# Unversioned files stored in the repository
@refresh 30sec --watch [.fslckout _FOSSIL_]
def fossil-uv-files []: nothing -> list<string> {
    fossil-lines uv ls
}

# Repository user logins
@refresh 1min --watch [.fslckout _FOSSIL_]
def fossil-users []: nothing -> list<string> {
    fossil-lines user list | parse --regex '^(?<user>\S+)' | get user
}

# Wiki page titles in the repository
@refresh 30sec --watch [.fslckout _FOSSIL_]
def fossil-wiki-pages []: nothing -> list<string> {
    fossil-lines wiki list --all
}

# Modified/extra files in the current checkout
@refresh 10sec --watch [.fslckout _FOSSIL_]
def fossil-changed-files []: nothing -> table<value: string, description: string> {
    fossil-lines changes
    | parse --regex '^(?<description>\S+)\s+(?<value>\S.*)$'
    | each {|r| {value: ($r.value | str trim), description: $r.description} }
}

# Tracked files in the current checkout
@refresh 30sec --watch [.fslckout _FOSSIL_]
def fossil-tracked-files []: nothing -> list<string> {
    fossil-lines ls
}

# Shared diff options across `diff`, `gdiff`, and `stash diff`
type fossil-diff-flags = (
    --binary: string                           # Glob pattern of files treated as binary
    --branch: string@fossil-branches           # Diff all changes on branch
    --brief                                    # Show file names only
    --browser(-b)                              # Open diff output in web browser
    --by                                       # Open side-by-side diff in web browser
    --checkin: string@fossil-revisions         # Show changes in specific check-in
    -ci: string@fossil-revisions               # Alias of --checkin
    --command: string                          # External diff program
    --context(-c): int                         # Number of context lines
    --dark                                     # Use dark color scheme for Tk/HTML
    --diff-binary: bool                        # Include binary files with external diff
    --exec-abs-paths                           # Pass absolute paths to external diff
    --exec-rel-paths                           # Pass relative paths to external diff
    --from(-r): string@fossil-revisions        # Source check-in or baseline directory
    --ignore-all-space(-w)                     # Ignore all whitespace differences
    --ignore-trailing-space(-Z)                # Ignore end-of-line whitespace changes
    --internal(-i)                             # Force internal Fossil diff engine
    --invert                                   # Swap baseline and target
    --json                                     # Format diff output as JSON
    --linenum(-n)                              # Display line numbers
    --new-file(-N)                             # Output full text of added/deleted files
    --numstat(-s)                              # Show added/deleted line counts per file
    --side-by-side(-y)                         # Side-by-side text diff
    --strip-trailing-cr                        # Strip trailing CR before comparing
    --tcl                                      # Emit internal Tcl diff script
    --tclsh: path                              # Path to tclsh binary for --tk
    --tk                                       # Display diff in Tcl/Tk GUI window
    --to: string@fossil-revisions              # Target check-in version
    --undo                                     # Diff against undo buffer baseline
    --unified                                  # Unified diff output
    --verbose(-v)                              # Output complete text of changed files
    --versions(-h)                             # Show compared versions in diff header
    --webpage                                  # Render standalone HTML diff page
    --width(-W): int                           # Column width for side-by-side diff
)

# Shared web server flags across `server`, `ui`, and `http`
type fossil-server-flags = (
    --baseurl: string                          # Base URL for reverse-proxy deployments
    --cert: path                               # TLS server certificate path
    --chroot: directory                        # Jail server process into directory
    --ckout-alias: string                      # Serve checkout preview tree alias
    --create                                   # Create new repository if missing
    --extpage: string                          # Default external CGI extension page
    --extroot: directory                       # CGI extension document root
    --files: string                            # Comma-separated static file globs
    --files-urlenc: string                     # URL-encoded static file globs
    --fossilcmd: string                        # Remote fossil binary name for SSH ui
    --from: string                             # Source IP restriction
    --host: string                             # Override HTTP Host header
    --https                                    # Assume incoming request used HTTPS
    --ipaddr: string                           # Bind specific local IP address
    --jsmode: string@[inline separate bundled] # JavaScript asset delivery mode
    --localauth                                # Enable automatic admin login on localhost
    --localhost                                # Listen strictly on 127.0.0.1
    --mainmenu: path                           # Custom main menu configuration file
    --max-latency: int                         # Maximum request runtime in seconds
    --nobrowser(-B)                            # Do not launch web browser for ui
    --nocompress                               # Disable HTTP response compression
    --nodelay                                  # Set TCP_NODELAY on listening socket
    --nojail                                   # Do not drop root chroot privileges
    --nossl                                    # Disable outbound/inbound TLS
    --notfound: string                         # Redirect URL for 404 responses
    --page(-p): string                         # Initial web UI page to open
    --pkey: path                               # TLS private key path
    --port(-P): int                            # TCP port or port range to listen on
    --repolist                                 # Allow directory listing of *.fossil repos
    --scgi                                     # Speak SCGI protocol rather than HTTP
    --stopper: path                            # Stop server when this file appears
    --th-trace                                 # Trace TH1 template script execution
)

# Shared database rebuild options
type fossil-rebuild-flags = (
    --analyze                                  # Run SQLite ANALYZE on repository
    --cluster                                  # Recompute artifact delta clusters
    --compress                                 # Aggressively delta-compress blobs
    --compress-only                            # Run delta compression pass only
    --deanalyze                                # Drop SQLite ANALYZE statistics tables
    --force(-f)                                # Force rebuild even when errors occur
    --ifneeded                                 # Rebuild only if schema requires update
    --index                                    # Create full-text and metadata indices
    --noindex                                  # Omit secondary database indices
    --noverify                                 # Skip BLOB table integrity verification
    --pagesize: int                            # Set SQLite database page size
    --randomize                                # Scan artifacts in randomized order
    --stats                                    # Print artifact table size statistics
    --vacuum                                   # Run SQLite VACUUM after rebuild
    --wal                                      # Enable SQLite Write-Ahead Logging
)

# Fossil distributed version control, wiki, forum, and bug tracker
@global [
    --repository
    --user
    --chdir
    --quiet
    --verbose
    --vv
    --vfs
    --sqltrace
    --sqlstats
    --systemtrace
    --httptrace
    --sshtrace
    --cgitrace
    --no-th-hook
    --th-trace
    --utc
    --localtime
    --errorlog
    --nocgi
    --help
]
@prefix
export extern fossil [
    --repository(-R): path                     # Specify path to .fossil repository file
    --user(-U): string@fossil-users            # Override active Fossil user login
    --chdir: directory@cwd                     # Change working directory first
    --quiet(-q)                                # Suppress non-essential output
    --verbose(-v)                              # Enable verbose output
    --vv                                       # Enable extra-verbose output
    --vfs: string                              # Select custom SQLite VFS module
    --sqltrace                                 # Trace all SQLite statements executed
    --sqlstats                                 # Print SQLite performance counters
    --systemtrace                              # Trace external subprocess invocations
    --httptrace                                # Trace HTTP sync wire payloads
    --sshtrace                                 # Trace SSH transport commands
    --cgitrace                                 # Trace CGI request environment
    --no-th-hook                               # Skip TH1 command hooks
    --th-trace                                 # Trace TH1 script execution
    --utc                                      # Display timestamps in UTC
    --localtime                                # Display timestamps in local time
    --errorlog: path                           # Append runtime errors to file
    --nocgi                                    # Force CLI mode even if GATEWAY_INTERFACE set
    --help(-?)                                 # Display help message
    --version                                  # Print Fossil version
]

# Perform a 3-way merge of three individual files
export extern "fossil 3-way-merge" [
    --tk                                       # Launch graphical Tk 3-way merge view
    --debug                                    # Print internal merge pivot debug info
    --tcl                                      # Output Tcl merge script
    --context(-c): int                         # Context lines around conflict hunks
    baseline: path                             # Common ancestor file
    v1: path                                   # First modified file version
    v2: path                                   # Second modified file version
    merged?: path                              # Output file for merged result
]

# Schedule files or directories to be added on next commit
@example "Put a file or directory under version control, so it will be in the current checkout" "fossil add <path_to_file_or_directory>"
@example "Remove all added files from the current checkout" "fossil add --reset"
@example "Stage a new file" "fossil add <path_to_file>"
export extern "fossil add" [
    --case-sensitive: bool                     # Override filename case sensitivity
    --dotfiles                                 # Include files beginning with a dot
    --force(-f)                                # Add files even if matching ignore-glob
    --ignore: string                           # Comma-separated glob patterns to skip
    --clean: string                            # Comma-separated clean-glob patterns
    --reset                                    # Reset ADDED state from pending checkout
    --verbose(-v)                              # List each added file
    --dry-run(-n)                              # Display files that would be added
    --allow-reserved                           # Permit Windows reserved filenames
    --
    ...files: path
]

# Add untracked files and remove missing tracked files
export extern "fossil addremove" [
    --case-sensitive: bool                     # Override filename case sensitivity
    --dotfiles                                 # Include files beginning with a dot
    --ignore: string                           # Comma-separated glob patterns to ignore
    --clean: string                            # Comma-separated clean-glob patterns
    --reset                                    # Reset pending add/remove state
    --verbose(-v)                              # List every added or removed file
    --dry-run(-n --test)                       # Display actions without running
    --
    ...paths: path
]

# Configure and manage repository email alert notifications
export extern "fossil alerts" [
    --force(-f)                                # Force immediate alert processing
    --digest                                   # Send daily digest alerts
    --renewal                                  # Send subscription renewal notices
    --test                                     # Run alert delivery test
    --global                                   # Operate on global alert settings
    subcommand?: string@[pending reset send settings status subscribers test unsubscribe]
    ...args: string
]

# Run maintenance operations across all known user repositories
export extern "fossil all" [
    --showfile                                 # Print repository path before each run
    --dontstop                                 # Continue after a repository error
    --stop-on-error                            # Halt immediately if any repo fails
    --stop(-s)                                 # Shorthand for --stop-on-error
    --dry-run(-n)                              # Display commands without executing
    --ckout(-c)                                # Operate on local checkouts
]

# Register repositories in ~/.fossil global tracking list
export extern "fossil all add" [
    ...repos: path
]

# Back up all tracked repositories into a directory
export extern "fossil all backup" [
    --overwrite                                # Overwrite existing backup files
    directory: directory                       # Destination backup directory
]

# Manage web page caches across all tracked repositories
export extern "fossil all cache" [
    subcommand?: string@[clear init list ls size status]
]

# List all local checkouts with uncommitted changes
export extern "fossil all changes" []

# Remove extra untracked files across all local checkouts
export extern "fossil all clean" [
    --dry-run(-n)                              # Preview deletions without removing
    --whatif                                   # List individual files that would be removed
    --dotfiles                                 # Include dotfiles
    --temp                                     # Remove Fossil temporary files only
]

# Run database statistics across all repositories
export extern "fossil all dbstat" [
    --brief(-b)                                # Show compact summary per repository
]

# List untracked extra files across all local checkouts
export extern "fossil all extras" [
    --dotfiles                                 # Include dotfiles
]

# Exclude repositories or checkouts from future `fossil all` runs
export extern "fossil all ignore" [
    --ckout(-c)                                # Ignore local checkout paths instead
    ...paths: path
]

# List all known Fossil repositories or checkouts
export extern "fossil all list(ls)" [
    --ckout(-c)                                # List local checkout directories
]

# Pull updates across all known repositories
export extern "fossil all pull" [
    --verbose(-v)                              # Show detailed sync output
]

# Push updates across all known repositories
export extern "fossil all push" [
    --verbose(-v)                              # Show detailed sync output
]

# Rebuild database tables across all known repositories
export extern "fossil all rebuild" [
    ...fossil-rebuild-flags
]

# Synchronize all known repositories with their default remotes
export extern "fossil all sync" [
    --verbose(-v)                              # Show detailed sync output
    --unversioned(-u)                          # Also sync unversioned files
]

# Modify tags, comment, branch, or color of an existing check-in
export extern "fossil amend" [
    --author: string                           # Override check-in author name
    --bgcolor: string                          # Set one-time check-in background color
    --branch: string@fossil-branches           # Move check-in onto named branch
    --branchcolor: string                      # Set propagating branch background color
    --cancel*: string@fossil-tags              # Cancel existing symbolic tag
    --close                                    # Mark check-in leaf as closed
    --comment(-m): string                      # Replace check-in comment text
    --date: string                             # Override displayed check-in timestamp
    --date-override: string                    # Set control artifact creation timestamp
    --dry-run(-n)                              # Print control artifact without saving
    --edit-comment(-e)                         # Launch editor to revise check-in comment
    --hide                                     # Hide branch starting at check-in
    --message-file(-M): path                   # Read replacement comment from file
    --no-verify-comment                        # Skip comment wiki syntax check
    --tag*: string                             # Attach propagating/singleton tag
    --user-override: string                    # Record user creating control artifact
    hash: string@fossil-revisions              # Check-in hash or symbolic tag
]

# Show check-in provenance for every line of a file
export extern "fossil annotate(blame praise)" [
    --filevers                                 # Show file version hashes instead of check-ins
    --ignore-all-space(-w)                     # Ignore all whitespace changes
    --ignore-trailing-space(-Z)                # Ignore trailing whitespace changes
    --limit(-n): int                           # Limit number of ancestors traversed
    --log(-l)                                  # List all analyzed file versions
    --origin(-o): string@fossil-revisions      # Oldest check-in to stop tracing at
    --revision(-r): string@fossil-revisions    # Check-in version of file to annotate
    filename: string@fossil-tracked-files      # Tracked file to annotate
]

# Extract raw content of a repository artifact by hash
export extern "fossil artifact" [
    artifact_id: string                        # Artifact SHA1/SHA3 prefix
    output_file?: path                         # Optional destination file
]

# Add file attachments to wiki pages, tickets, or technotes
export extern "fossil attachment" [
    --technote(-t): string                     # Attach to technote ID or timestamp
    subcommand: string@[add]                   # Attachment subcommand
    page_or_tkt?: string                       # Target wiki page or ticket UUID
    filename?: path                            # Local file to attach
]

# Run background maintenance backoffice process
export extern "fossil backoffice" [
    --debug                                    # Run backoffice diagnostics in foreground
    --logfile: path                            # Append backoffice events to log file
    --min: int                                 # Minimum polling interval in seconds
    --nodelay                                  # Do not pause before running work
    --nolease                                  # Ignore backoffice lease table lock
    --poll: int                                # Poll repositories every N seconds
    --trace                                    # Print backoffice trace messages
    ...repos: path
]

# Create an encrypted or consistent hot backup of the repository
export extern "fossil backup" [
    --overwrite                                # Overwrite existing destination file
    dest: path                                 # Output backup file or directory
]

# Binary search check-in history to isolate a regression
export extern "fossil bisect" [
    --all(-a)                                  # Show all versions in status output
]

# Mark a check-in version as non-working (bad)
export extern "fossil bisect bad" [
    version?: string@fossil-revisions          # Bad check-in (default: current)
]

# Show bisect test log ordered by check-in DAG
export extern "fossil bisect chart" []

# Mark a check-in version as working (good)
export extern "fossil bisect good" [
    version?: string@fossil-revisions          # Good check-in (default: current)
]

# Show bisect test log in chronological test order
export extern "fossil bisect log" []

# Check out the next midpoint revision to test
export extern "fossil bisect next" []

# View or modify bisect configuration options
export extern "fossil bisect options" [
    name?: string@[auto-next direct-only display] # Bisect option name
    value?: string                             # New option value
]

# Clear bisect history and start a fresh session
export extern "fossil bisect reset" []

# Automatically bisect by running a test command
export extern "fossil bisect run" [
    --interactive(-i)                          # Prompt interactively after each step
    --ii                                       # Pause after showing status each step
    ...cmd: string@command
]

# Ignore an untestable check-in during bisection
export extern "fossil bisect skip" [
    version?: string@fossil-revisions          # Check-in to skip
]

# Open local web timeline filtered to current bisect range
export extern "fossil bisect ui" [
    ...fossil-server-flags
]

# Undo the most recent good, bad, or skip mark
export extern "fossil bisect undo" []

# List check-in versions remaining between good and bad
export extern "fossil bisect vlist(ls status)" [
    --all(-a)                                  # Show all intermediate check-ins
]

# Manage repository branches
export extern "fossil branch" [
    --all(-a)                                  # Show all branches
    --closed(-c)                               # Show closed branches
    --private                                  # Make branch local only
    --nosign                                   # Do not GPG-sign branch manifest
]

# Mark one or more branches as closed
export extern "fossil branch close" [
    --dry-run(-n)                              # Print artifact without committing
    --verbose(-v)                              # Print extra diagnostic details
    --date-override: string                    # Override timestamp
    --user-override: string                    # Override user login
    ...branches: string@fossil-branches
]

# Print the branch name of the current checkout
export extern "fossil branch current" []

# Hide one or more branches from default timelines
export extern "fossil branch hide" [
    --dry-run(-n)                              # Print artifact without committing
    --verbose(-v)                              # Print extra diagnostic details
    --date-override: string                    # Override timestamp
    --user-override: string                    # Override user login
    ...branches: string@fossil-branches
]

# Print summary details for a branch
export extern "fossil branch info" [
    branch: string@fossil-branches             # Branch name to inspect
]

# List branches in the repository
export extern "fossil branch list(ls)" [
    --all(-a)                                  # List both open and closed branches
    --closed(-c)                               # List closed branches only
    --merged(-m)                               # List branches merged into current
    --unmerged(-M)                             # List branches not merged into current
    -p                                         # List private branches only
    -r                                         # Reverse sort order
    -t                                         # Sort most recently changed first
    --self                                     # Branches with commits by current user
    --username: string@fossil-users            # Branches with commits by user
    --users: int                               # Show up to N participating users
    glob?: string                              # Optional branch name glob
]

# List most recently active branches
export extern "fossil branch lsh" [
    --all(-a)                                  # Include closed branches
    --closed(-c)                               # Closed branches only
    limit?: int                                # Maximum branches to show (default 5)
]

# Create a new branch rooted at a basis check-in
export extern "fossil branch new" [
    --private                                  # Keep branch local without syncing
    --bgcolor: string                          # Branch timeline background color
    --nosign                                   # Do not sign manifest with GPG
    --nosync                                   # Skip autosync before creating branch
    --date-override: string                    # Override timestamp
    --user-override: string                    # Override user login
    branch_name: string                        # Name for new branch
    basis: string@fossil-revisions             # Basis check-in
]

# Re-open closed branches
export extern "fossil branch reopen" [
    --dry-run(-n)                              # Print artifact without committing
    --verbose(-v)                              # Print extra details
    --date-override: string                    # Override timestamp
    --user-override: string                    # Override user login
    ...branches: string@fossil-branches
]

# Unhide hidden branches
export extern "fossil branch unhide" [
    --dry-run(-n)                              # Print artifact without committing
    --verbose(-v)                              # Print extra details
    --date-override: string                    # Override timestamp
    --user-override: string                    # Override user login
    ...branches: string@fossil-branches
]

# Package check-ins into portable standalone bundle files
export extern "fossil bundle" []

# Append raw files directly into a bundle
export extern "fossil bundle append" [
    bundle: path                               # Bundle file
    ...files: path
]

# Extract raw artifacts from a bundle to stdout
export extern "fossil bundle cat" [
    bundle: path                               # Bundle file
    ...hashes: string
]

# Export a branch or check-in range into a bundle file
export extern "fossil bundle export" [
    --branch: string@fossil-branches           # Package all check-ins on branch
    --from: string@fossil-revisions            # Start check-in of range
    --to: string@fossil-revisions              # End check-in of range
    --checkin: string@fossil-revisions         # Package single check-in
    --standalone                               # Do not delta-encode against outside blobs
    bundle: path                               # Output bundle file
]

# Add new descendants and tags to an existing bundle
export extern "fossil bundle extend" [
    bundle: path                               # Existing bundle file
]

# Import check-ins from a bundle into the repository
export extern "fossil bundle import" [
    --publish                                  # Import as public syncable artifacts
    --force(-f)                                # Allow importing across project code mismatch
    bundle: path                               # Input bundle file
]

# List artifacts stored inside a bundle
export extern "fossil bundle ls" [
    bundle: path                               # Bundle file
]

# Manage web archive/page render cache
export extern "fossil cache" []

# Clear all cached web responses
export extern "fossil cache clear" []

# Initialize the repository web cache database
export extern "fossil cache init" []

# List entries currently stored in the web cache
export extern "fossil cache list(ls)" []

# Query or set maximum entry count in the web cache
export extern "fossil cache size" [
    count?: int                                # Maximum cache entries
]

# Show summary statistics for the web cache
export extern "fossil cache status" []

# Print managed file contents from repository to stdout or file
export extern "fossil cat" [
    --revision(-r): string@fossil-revisions    # Read files from specified check-in
    --out(-o): path                            # Write output to file instead of stdout
    ...files: string@fossil-tracked-files
]

# Execute Fossil as a CGI script from a CGI control file
export extern "fossil cgi" [
    script: path                               # CGI configuration script path
]

# List modified, added, or missing files in current checkout
export extern "fossil changes" [
    --abs-paths                                # Display absolute file paths
    --rel-paths                                # Display paths relative to cwd
    --hash                                     # Verify file changes by content hash
    --sha1sum                                  # Legacy alias for --hash
    --header                                   # Print repository header if dirty
    --verbose(-v)                              # Print (none) when checkout is clean
    --brief(-b)                                # Omit summary counts
    --ignore: string                           # Comma-separated glob patterns to ignore
    --differ                                   # Include extra untracked files too
    --edited                                   # Show edited files only
    --updated                                  # Show files updated by merge
    --changed                                  # Show all changed files
    --missing                                  # Show missing tracked files only
    --added                                    # Show added files only
    --deleted                                  # Show deleted files only
    --renamed                                  # Show renamed files only
    --conflict                                 # Show conflicted files only
    --meta                                     # Show metadata/permission changes
    --no-classify                              # Omit status word column
    --
    ...paths: path
]

# Interact with a Fossil repository chat room from CLI
export extern "fossil chat" [
    --remote: string                           # Target remote URL or alias
    --file(-f): path                           # Attach file to chat message
    --as: string                               # Custom attachment filename
    --message(-m): string                      # Chat message text to send
    --unsafe                                   # Allow unencrypted HTTP chat URLs
    subcommand?: string@[poll pull send url]
    ...args: string
]

# Check out a specific version into the working directory
export extern "fossil checkout(co)" [
    --force(-f)                                # Overwrite locally edited files
    --force-missing                            # Ignore missing referenced artifacts
    --keep(-k)                                 # Update manifest only; leave files untouched
    --latest                                   # Update to latest leaf check-in
    --prompt                                   # Prompt before overwriting modified files
    --setmtime                                 # Set file mtimes to check-in timestamp
    version?: string@fossil-revisions          # Version, tag, or branch to check out
]

# Delete all untracked extra files from the working checkout
export extern "fossil clean" [
    --allckouts                                # Clean across all checkouts
    --clean: string                            # Comma-separated globs never prompted for
    --dirsonly                                 # Remove empty directories only
    --disable-undo                             # Do not save deleted files in undo buffer
    --dotfiles                                 # Include untracked dotfiles
    --dry-run(-n --test)                       # Display actions without deleting
    --emptydirs(-d)                            # Remove empty directories too
    --force(-f)                                # Remove files without prompting
    --ignore: string                           # Comma-separated globs to leave alone
    --keep: string                             # Comma-separated globs to preserve
    --no-prompt                                # Skip prompts and leave undecided files
    --prompt(-i)                               # Prompt before removing each file
    --temp                                     # Only remove Fossil merge/undo temp files
    --verbose(-v)                              # Print every removed file
    --verily(-x)                               # Aggressively nuke ignored/dotfiles without prompt
    --whatif                                   # Alias for --dry-run --verbose
    --
    ...paths: path
]

# Clone a remote Fossil repository and optionally open a checkout
@example "Create a local copy of a remote repository" "fossil clone <remote_url>"
export extern "fossil clone" [
    --admin-user(-A): string                   # Set local administrator username
    --httpauth(-B): string                     # Basic HTTP auth USER:PASS
    --nested                                   # Allow opening checkout inside outer checkout
    --no-open                                  # Do not open working directory checkout
    --nocompress                               # Disable HTTP sync compression
    --once                                     # Do not save remote URL as default
    --private                                  # Also clone private branches
    --save-http-password                       # Store HTTP password in database
    --ssh-command: string                      # Custom SSH client command
    --ssl-identity: path                       # Client TLS certificate file
    --unversioned(-u)                          # Also clone unversioned files
    --verbose(-v)                              # Print detailed sync statistics
    --workdir: directory                       # Open working checkout in directory
    uri: string                                # Source repository URL or file path
    filename?: path                            # Local .fossil file path to create
]

# Close the current checkout without deleting working files
export extern "fossil close" [
    --force(-f)                                # Close even with unsaved local changes
]

# Create a new check-in from working checkout modifications
@example "Create a new version containing all the changes in the current checkout; user will be prompted for a comment" "fossil ci"
@example "Create a new version containing all the changes in the current checkout, using the specified message" 'fossil ci -m "<comment>"'
@example "Create a new version containing all the changes in the current checkout with a comment read from a specific file" "fossil ci -M <path_to_commit_message_file>"
@example "Create a new version containing changes from the specified files; user will be prompted for a comment" "fossil ci <path_to_file1> <path_to_file2>"
export extern "fossil commit(ci)" [
    --allow-conflict                           # Allow unresolved merge conflict markers
    --allow-empty                              # Allow check-in with no file changes
    --allow-fork                               # Allow creating a fork from non-leaf
    --allow-older                              # Allow timestamp older than parent
    --baseline                                 # Force baseline manifest encoding
    --bgcolor: string                          # Apply one-time timeline color
    --branch: string@fossil-branches           # Commit onto a new named branch
    --branchcolor: string                      # Apply propagating color to new branch
    --close                                    # Mark committed leaf as closed
    --comment(-m): string                      # Check-in comment string
    --date-override: string                    # Explicit check-in timestamp
    --delta                                    # Force delta manifest encoding
    --dry-run(-n)                              # Show manifest without committing
    --editor: string                           # Editor binary for check-in comment
    --hash                                     # Detect changes via file hashing
    --sha1sum                                  # Legacy alias for --hash
    --if-changes                               # Exit 0 quietly when nothing changed
    --ignore-clock-skew                        # Proceed without prompt on clock skew
    --ignore-oversize                          # Suppress warnings on large files
    --integrate                                # Close all merged-in branches
    --message-file(-M): path                   # Read check-in comment from file
    --no-prompt                                # Never prompt; assume 'No' on warnings
    --no-verify                                # Skip before-commit hooks
    --no-verify-comment                        # Skip wiki formatting check on comment
    --no-warnings                              # Skip binary/CR-LF/encoding warnings
    --nosign                                   # Do not sign manifest with GPG
    --nosync                                   # Skip autosync before and after commit
    --override-lock                            # Commit despite locked parent leaf
    --private                                  # Create private unsynced check-in
    --proxy: string                            # HTTP proxy URL for autosync
    --tag*: string                             # Apply symbolic tag to check-in
    --trace                                    # Print commit debug trace
    --user-override: string                    # Record alternate author login
    --verbose(-v)                              # Include diff in commit editor buffer
    --wiki(-w): path                           # Associate wiki file with check-in
    --wiki-mimetype: string@$fossil_wiki_mimetypes  # MIME type for --wiki content
    --
    ...files: string@fossil-changed-files
]

# Export, import, or synchronize non-versioned repo configuration
export extern "fossil configuration" []

# Export a configuration area to a file
export extern "fossil configuration export" [
    --since: string                            # Export items modified since date
    area: string@$fossil_config_areas          # Configuration area to export
    filename: path                             # Output configuration file
]

# Import and overwrite configuration from a file
export extern "fossil configuration import" [
    filename: path                             # Input configuration file
]

# Merge configuration values from a file
export extern "fossil configuration merge" [
    filename: path                             # Input configuration file
]

# Pull configuration area from remote server
export extern "fossil configuration pull" [
    --overwrite                                # Replace local table completely
    area: string@$fossil_config_areas          # Configuration area to pull
    url?: string                               # Remote server URL
]

# Push local configuration area to remote server
export extern "fossil configuration push" [
    area: string@$fossil_config_areas          # Configuration area to push
    url?: string                               # Remote server URL
]

# Reset a configuration area back to factory defaults
export extern "fossil configuration reset" [
    area: string@$fossil_config_areas          # Configuration area to reset
]

# Synchronize configuration area bidirectionally
export extern "fossil configuration sync" [
    area: string@$fossil_config_areas          # Configuration area to sync
    url?: string                               # Remote server URL
]

# Show repository artifact and SQLite storage statistics
export extern "fossil dbstat" [
    --brief(-b)                                # Show essential summary lines only
    --db-check                                 # Run SQLite PRAGMA quick_check
    --db-verify                                # Run full SQLite PRAGMA integrity_check
    --omit-version-info                        # Omit Fossil and SQLite version rows
]

# Unpack all repository artifacts into a flat directory tree
export extern "fossil deconstruct" [
    --keep-private(-P)                         # Export private artifacts too
    --keep-rid1(-K)                            # Save rid=1 marker file
    --prefixlength(-L): int                    # Subdirectory prefix length (0..9)
    --private                                  # Export private artifacts only
    destination: directory                     # Output directory for raw artifacts
]

# Find all leaf check-ins descended from a check-in
export extern "fossil descendants" [
    --width(-W): int                           # Wrap output lines to N columns
    checkin?: string@fossil-revisions          # Starting check-in (default: current)
]

# Print human-readable tag/distance identifier for a check-in
export extern "fossil describe" [
    --digits: int                              # Hash prefix length
    --dirty(-d)                                # Append -dirty suffix when modified
    --long                                     # Always include commit count and hash
    --match: string                            # Only consider tags matching glob
    version?: string@fossil-revisions          # Target check-in (default: current)
]

# Convert a checkout into an independent detached copy
export extern "fossil detach" [
    repository?: path                          # Target repository file
]

# Show differences between files in checkout or across check-ins
export extern "fossil diff(gdiff)" [
    ...fossil-diff-flags
    --
    ...files: path
]

# Export repository history in Git fast-export stream format
export extern "fossil export" [
    --git                                      # Emit Git fast-export format
    --import-marks: path                       # Read existing mark mappings
    --export-marks: path                       # Save mark table for incremental export
    --rename-trunk: string                     # Export trunk under alternate branch name
    repository?: path                          # Repository file
]

# List untracked files in the working tree
export extern "fossil extras" [
    --abs-paths                                # Display absolute file paths
    --rel-paths                                # Display paths relative to cwd
    --dotfiles                                 # Include untracked dotfiles
    --header                                   # Show repository header line
    --ignore: string                           # Comma-separated glob patterns to skip
    --temp                                     # List Fossil temporary files only
    --tree                                     # Format output as directory tree
    --
    ...paths: path
]

# Compare two repository artifacts by hash
export extern "fossil fdiff" [
    --tk                                       # Show diff in Tcl/Tk window
    --regexp(-e): string                       # Highlight lines matching regex
    hash1: string                              # First artifact hash
    hash2: string                              # Second artifact hash
]

# Print complete change history or status of a single file
@at-most-one [--log --print --status]
export extern "fossil finfo" [
    --brief(-b)                                # One-line summary per check-in
    --id(-i)                                   # Print file artifact hash
    --limit(-n): int                           # Limit history entries shown
    --log(-l)                                  # Select history log mode (default)
    --offset: int                              # Skip first N history entries
    --print(-p)                                # Print file contents at revision
    --revision(-r): string@fossil-revisions    # Revision for --print mode
    --status(-s)                               # Show checkout status of file
    --verbose(-v)                              # Include full check-in details
    --width(-W): int                           # Line wrap width
    filename: string@fossil-tracked-files      # File to inspect
]

# Read and post to Fossil discussion forums from CLI
export extern "fossil forum" [
    --title: string                            # Post subject title
    --markup: string@[plain markdown wiki]     # Forum post markup language
    --content: string                          # Forum post body text
    --moderate                                 # Require moderator approval
    --dry-run                                  # Preview post artifact
    --date-override: string                    # Override post timestamp
    --user-override: string                    # Override author login
    subcommand?: string@[new post reply thread]
    ...args: string
]

# Configure full-text search indexing for the repository
export extern "fossil fts-config" [
    subcommand?: string@[reindex index enable disable tokenizer]
    value?: string
]

# Rebuild the full-text search index
export extern "fossil fts-config reindex" []

# Enable or disable indexed full-text search
export extern "fossil fts-config index" [
    state: string@[on off]                     # Index toggle state
]

# Enable full-text search on artifact categories
export extern "fossil fts-config enable" [
    ...types: string@$fossil_fts_types
]

# Disable full-text search on artifact categories
export extern "fossil fts-config disable" [
    ...types: string@$fossil_fts_types
]

# Select the FTS5 tokenizer implementation
export extern "fossil fts-config tokenizer" [
    tokenizer: string@$fossil_fts_tokenizers   # Tokenizer algorithm
]

# Mount repository check-ins as a read-only FUSE filesystem
export extern "fossil fusefs" [
    --debug(-d)                                # Keep FUSE daemon in foreground
    directory: directory                       # Mountpoint directory
]

# Fetch files from a remote Fossil repository without cloning
export extern "fossil get" [
    --dest: directory                          # Output directory for fetched tree
    --force(-f)                                # Overwrite existing files
    --list                                     # List files without writing
    --sqlar: path                              # Save into SQLite archive file
    --verbose(-v)                              # List each downloaded file
    --debug                                    # Print wire transfer debug info
    url: string                                # Remote Fossil repository URL
    version?: string                           # Check-in tag or branch (default trunk)
]

# Incremental bidirectional Git mirror synchronization
export extern "fossil git" []

# Export new Fossil check-ins into a Git mirror directory
export extern "fossil git export" [
    --autopush: string                         # Remote Git URL to push mirror to
    --debug: string                            # Debug output target
    --force(-f)                                # Force full re-export check
    --limit: int                               # Maximum check-ins to export
    --mainbranch: string                       # Git branch name for Fossil trunk
    --quiet(-q)                                # Suppress progress messages
    --verbose(-v)                              # Verbose export progress
    mirror?: directory                         # Local Git mirror directory
]

# Import check-ins from a Git repository
export extern "fossil git import" [
    mirror?: directory                         # Source Git directory
]

# Show status of configured Git mirror
export extern "fossil git status" []

# Search historical versions of a file for a POSIX/Perl regex
export extern "fossil grep" [
    --count(-c)                                # Print only matching check-in count
    --files-with-matches(-l)                   # Print matching check-in hashes only
    --ignore-case(-i)                          # Case-insensitive matching
    --invert-match(-v)                         # Select non-matching lines
    --no-messages(-s)                          # Suppress missing-file messages
    --once                                     # Stop at first check-in that matches
    --verbose                                  # Show every inspected check-in
    pattern: string                            # Regular expression pattern
    ...files: string@fossil-tracked-files
]

# Query or update the repository artifact hash algorithm policy
export extern "fossil hash-policy" [
    policy?: string@$fossil_hash_policies      # New hash policy
]

# Display built-in help on commands, settings, or web UI routes
export extern "fossil help" [
    --all(-a)                                  # Show main and auxiliary commands
    --aux(-x)                                  # Show auxiliary commands only
    --commands(-c)                             # List commands only
    --everything(-e)                           # List commands, pages, settings, and tests
    --full(-f)                                 # Show full non-abbreviated help
    --html(-h)                                 # Format help output as HTML
    --options(-o)                              # List global CLI options
    --raw                                      # Emit raw unformatted help text
    --setting(-s)                              # Show settings documentation
    --test(-t)                                 # Show internal test-* commands
    --usage(-u)                                # Show usage synopsis line only
    --verbose(-v)                              # Include command aliases and flags
    --www(-w)                                  # List built-in web UI endpoints
    topic?: string                             # Command, setting, or page name
    subcommand?: string                        # Optional subcommand name
]

# Manage repository commit and receive hooks
export extern "fossil hook" []

# Register a new repository hook script
export extern "fossil hook add" [
    --command: string                          # Shell command template to execute
    --type: string@$fossil_hook_types          # Lifecycle trigger type
    --sequence: int                            # Execution priority order
]

# Delete hooks by numeric ID or `all`
export extern "fossil hook delete" [
    ...ids: string
]

# Modify an existing repository hook
export extern "fossil hook edit" [
    --command: string                          # Updated shell command
    --type: string@$fossil_hook_types          # Updated hook trigger type
    --sequence: int                            # Updated priority sequence
    ...ids: string
]

# List all configured hooks in the repository
export extern "fossil hook list" []

# Display internal hook runner state
export extern "fossil hook status" []

# Execute a hook script manually for testing
export extern "fossil hook test" [
    --dry-run                                  # Print expanded script without running
    --base-rcvid: int                          # Simulated starting rcvid
    --new-rcvid: int                           # Simulated latest rcvid
    --aux-file: path                           # Substitute file for %A placeholder
    id: string                                 # Hook numeric identifier
]

# Handle a single HTTP request on stdin/stdout (inetd/SSH mode)
export extern "fossil http" [
    --in: path                                 # Read HTTP request from file
    --out: path                                # Write HTTP response to file
    ...fossil-server-flags
    repository?: path                          # Repository file or directory
]

# Import a repository from a Git fast-export or SVN dump stream
export extern "fossil import" [
    --admin-user(-A): string                   # Initial admin login name
    --attribute*: string                       # Map author attribute
    --base: string                             # SVN path inside repository dump
    --branches: string                         # SVN branches directory name
    --export-marks: path                       # Save marks table to file
    --flat                                     # SVN repository has no trunk/branches
    --force(-f)                                # Overwrite existing target repository
    --git                                      # Input is Git fast-export (default)
    --ignore-tree: string                      # SVN directory prefix to ignore
    --import-marks: path                       # Load prior marks table from file
    --incremental(-i)                          # Import into existing Fossil repository
    --no-rebuild                               # Skip post-import database rebuild
    --no-rev-tags                              # Omit svn-rev-N tags on SVN import
    --no-vacuum                                # Skip post-import SQLite VACUUM
    --rename-master: string                    # Rename Git master branch on import
    --rename-trunk: string                     # Rename trunk branch on import
    --rev-tags                                 # Tag each SVN revision as svn-rev-N
    --svn                                      # Input is Subversion svnadmin dump
    --tags: string                             # SVN tags directory name
    --trunk: string                            # SVN trunk directory name
    --use-author                               # Prefer Git author over committer
    --verbose(-v)                              # Print extra import progress
    new_repository: path                       # Target .fossil repository path
    input_file?: path                          # Fast-export or dump file (default stdin)
]

# Display summary information about a checkout, repository, or artifact
export extern "fossil info" [
    --detail(-l)                               # Show detailed check-in metadata
    --verbose(-v)                              # Show extra structural details
    target?: string@fossil-revisions           # Artifact ID, tag, or .fossil path
]

# Create a new empty Fossil repository file
@example "Create a new repository in a named file" "fossil init <path_to_file>"
@example "Initialize a new empty Fossil repository" "fossil init <repository_name_fossil>"
export extern "fossil init(new)" [
    --admin-user(-A): string                   # Initial admin username
    --date-override: string                    # Initial root check-in timestamp
    --project-desc: string                     # Project description
    --project-name: string                     # Project display name
    --sha1                                     # Initialize with SHA1 hash policy
    --template: path                           # Copy settings/schema from template repo
    filename: path                             # Path of .fossil repository to create
]

# Manage interwiki link prefixes
export extern "fossil interwiki" [
    --base: string                             # Base URL of target wiki
    --hash: string                             # Check-in URL path suffix
    --wiki: string                             # Wiki page URL path suffix
    subcommand?: string@[edit list]
    ...args: string
]

# Execute JSON API commands from the command line
export extern "fossil json" [
    -json-input: path                          # Read JSON request payload from file
    subcommand?: string@[anonymousPassword artifact branch cap config diff dir g HAI login logout query rebuild report resultCodes stat tag timeline user version whoami wiki]
    ...args: string
]

# Find check-ins with no descendants (open or closed branch leaves)
export extern "fossil leaves" [
    --all(-a)                                  # Show both open and closed leaves
    --bybranch                                 # Order output alphabetically by branch
    --closed(-c)                               # Show closed leaves only
    --multiple(-m)                             # Show only branches with multiple leaves
    --recompute                                # Recompute leaf table from scratch
    --width(-W): int                           # Wrap output lines to N columns
]

# Manage shared single-sign-on login groups across repositories
export extern "fossil login-group" [
    --name: string                             # Login group display name
    subcommand?: string@[join leave]
    repo?: path
]

# List files tracked in the current checkout or a specified check-in
export extern "fossil ls" [
    --age                                      # Show time since each file last changed
    --all(-a)                                  # Show all file versions
    --closed(-c)                               # Include closed branches
    --hash                                     # Print artifact hash of each file
    -l                                         # Show detailed status/date columns
    --revision(-r): string@fossil-revisions    # List files as of check-in version
    -t                                         # Sort by modification time
    --tree                                     # Format file listing as tree
    --verbose(-v)                              # Show extra file metadata
    --
    ...paths: path
]

# Compute MD5 checksums of files
export extern "fossil md5sum" [
    ...files: path
]

# Merge another check-in or cherry-pick changes into current checkout
export extern "fossil merge(cherrypick cherry-pick)" [
    --backout                                  # Reverse-apply changes of target version
    --baseline: string@fossil-revisions        # Explicit common ancestor pivot version
    --binary: string                           # Glob pattern of binary files
    --cherrypick                               # Apply single check-in diff only
    --debug                                    # Print detailed pivot/merge trace
    --detail                                   # Show extra merge ancestor info
    --dry-run(-n --nochange)                   # Simulate merge without modifying files
    --force(-f)                                # Allow empty or same-leaf merge
    --force-missing                            # Proceed when historical blobs are missing
    --integrate                                # Close merged branch on next commit
    --keep-merge-files(-K)                     # Retain baseline/original/merge temp files
    --nosync                                   # Do not autosync missing content
    --noundo                                   # Skip recording state in undo buffer
    --verbose(-v)                              # Print extra per-file merge details
    version?: string@fossil-revisions          # Version or branch to merge
]

# Find common ancestor pivot check-in for a merge
export extern "fossil merge-base" [
    --details                                  # Show detailed graph search metrics
    --ignore-merges                            # Traverse primary parent links only
    primary: string@fossil-revisions           # Primary check-in
    ...secondaries: string@fossil-revisions    # Secondary check-ins
]

# Display summary or GUI diagram of the most recent merge
export extern "fossil merge-info" [
    --all(-a)                                  # Include unmodified merged files
    --context(-c): int                         # Diff context lines
    --dark                                     # Dark theme for Tk merge view
    --tcl: path                                # Write Tcl script to file
    --tk                                       # Launch Tk merge inspection GUI
    --verbose(-v)                              # Show full file metadata
]

# Move or rename tracked files in the checkout
@at-most-one [--hard --soft]
export extern "fossil mv(rename)" [
    --case-sensitive: bool                     # Override filename case sensitivity
    --dry-run(-n)                              # Preview move without acting
    --hard                                     # Also move files on disk in filesystem
    --soft                                     # Update Fossil manifest only
    ...paths: path
]

# Open a Fossil repository in the current or specified working directory
export extern "fossil open" [
    --empty                                    # Initialize empty checkout at root
    --force(-f)                                # Overwrite existing files in checkout
    --force-missing                            # Open even if check-in blobs are missing
    --keep(-k)                                 # Do not modify existing files on disk
    --nested                                   # Allow opening inside an outer checkout
    --nosync                                   # Skip initial autosync on URI open
    --repodir: directory                       # Directory to store cloned .fossil file
    --setmtime                                 # Set file mtimes to check-in timestamp
    --verbose                                  # List checked-out files
    --workdir: directory                       # Create working checkout in directory
    repository: path                           # Path or URI of Fossil repository
    version?: string@fossil-revisions          # Initial branch or check-in to open
]

# Create, inspect, push, pull, or apply portable binary checkout patches
export extern "fossil patch" []

# Manage remote-checkout aliases for `fossil patch push/pull`
export extern "fossil patch alias" [
    --all                                      # Remove all patch aliases (with rm)
    action: string@[add list ls rm]            # Alias action
    ...args: string
]

# Apply a Fossil binary patch to a checkout
export extern "fossil patch apply" [
    --dry-run(-n)                              # Preview patch without modifying files
    --force(-f)                                # Discard unsaved local edits first
    --verbose(-v)                              # Explain patch operations
    ...args: path                              # [DIRECTORY] PATCHFILE
]

# Capture uncommitted checkout changes into a binary patch file
export extern "fossil patch create" [
    --force(-f)                                # Overwrite existing output patch file
    ...args: path                              # [DIRECTORY] PATCHFILE
]

# Diff a binary patch file against current checkout
export extern "fossil patch diff(gdiff)" [
    --tk                                       # Show patch diff in Tk GUI
    ...args: path                              # [DIRECTORY] PATCHFILE
]

# Pull uncommitted changes from a remote checkout via SSH
export extern "fossil patch pull" [
    --dry-run(-n)                              # Preview without applying changes
    --force(-f)                                # Overwrite local edits
    --fossilcmd: string                        # Remote fossil executable path
    --verbose(-v)                              # Show detailed transfer progress
    remote_checkout: string                    # [USER@]HOST:DIRECTORY or alias
]

# Push local uncommitted changes to a remote checkout via SSH
export extern "fossil patch push" [
    --dry-run(-n)                              # Preview without modifying remote
    --force(-f)                                # Overwrite remote local edits
    --fossilcmd: string                        # Remote fossil executable path
    --verbose(-v)                              # Show detailed transfer progress
    remote_checkout: string                    # [USER@]HOST:DIRECTORY or alias
]

# Display summary contents of a binary patch file
export extern "fossil patch view" [
    --verbose(-v)                              # Show full file diff details
    patchfile: path                            # Binary patch file
]

# Render Pikchr diagram markup into SVG or HTML
export extern "fossil pikchr" [
    --dark                                     # Render with dark-mode palette
    --div                                      # Wrap SVG inside HTML <div>
    --div-center                               # Center wrapper <div>
    --div-float-left                           # Float wrapper <div> left
    --div-float-right                          # Float wrapper <div> right
    --div-indent                               # Indent wrapper <div>
    --div-source                               # Include Pikchr source toggle block
    --div-toggle                               # Enable click-to-toggle source view
    --src                                      # Store raw source in SVG metadata
    infile?: path                              # Input .pikchr file (default stdin)
    outfile?: path                             # Output .svg/.html file (default stdout)
]

# Make private branches or artifacts public so they sync
export extern "fossil publish" [
    --only                                     # Publish strictly named artifacts only
    --exclusive                                # Publish only if exclusively private
    --test                                     # Dry-run without publishing
    ...tags: string@fossil-revisions
]

# Pull changes from a remote repository into local repository
@example "Pull changes from a remote repository into the local repository" "fossil pull <remote_url>"
export extern "fossil pull" [
    --from-parent-project                      # Allow pulling from parent project code
    --httpauth(-B): string                     # Basic HTTP auth USER:PASS
    --ipv4                                     # Use IPv4 exclusively
    --ipv6                                     # Use IPv6 exclusively
    --once                                     # Do not update default remote URL
    --private                                  # Also pull private branches
    --project-code: string                     # Expected remote project code
    --proxy: string                            # HTTP proxy URL
    --ssh-command: string                      # Custom SSH client command
    --ssl-identity: path                       # TLS client identity file
    --verily                                   # Exchange full artifact catalog
    url?: string@fossil-remotes                # Remote repository URL or named remote
]

# Move unwanted artifacts into the recoverable repository graveyard
export extern "fossil purge" []

# Move specific artifacts by hash into the graveyard
export extern "fossil purge artifacts" [
    --dry-run                                  # Preview without modifying database
    --explain                                  # Show dependent artifacts affected
    ...hashes: string
]

# Print raw content of graveyard artifacts
export extern "fossil purge cat" [
    ...hashes: string
]

# Purge check-ins or branches and their descendants into graveyard
export extern "fossil purge checkins" [
    --dry-run                                  # Preview without modifying database
    --explain                                  # Show full set of purged artifacts
    ...tags: string@fossil-revisions
]

# Purge all historical instances of named files into graveyard
export extern "fossil purge files" [
    --dry-run                                  # Preview without modifying database
    --explain                                  # Show affected artifacts
    ...names: path
]

# List prior purge events stored in the graveyard
export extern "fossil purge list(ls)" [
    -l                                         # Show detailed artifact breakdown
]

# Permanently erase graveyard entries (irreversible)
export extern "fossil purge obliterate" [
    --force(-f)                                # Skip confirmation prompt
    ...ids: string
]

# Restore the most recent purge from the graveyard
export extern "fossil purge undo" []

# Push local changes to a remote repository
@example "Push changes from the local repository to a remote repository" "fossil push <remote_url>"
export extern "fossil push" [
    --httpauth(-B): string                     # Basic HTTP auth USER:PASS
    --ipv4                                     # Use IPv4 exclusively
    --ipv6                                     # Use IPv6 exclusively
    --once                                     # Do not update default remote URL
    --private                                  # Also push private branches
    --proxy: string                            # HTTP proxy URL
    --ssh-command: string                      # Custom SSH client command
    --ssl-identity: path                       # TLS client identity file
    --verily                                   # Exchange full artifact catalog
    url?: string@fossil-remotes                # Remote repository URL or named remote
]

# Reconstruct derived metadata tables from core artifact blobs
export extern "fossil rebuild" [
    ...fossil-rebuild-flags
    repository?: path                          # Repository file (default: open repo)
]

# Assemble a new .fossil repository from a directory of raw artifacts
export extern "fossil reconstruct" [
    --keep-private(-P)                         # Mark imported private blobs private
    --keep-rid1(-K)                            # Honour .rid1 root artifact marker
    filename: path                             # Output .fossil repository file
    directory: directory                       # Input artifact directory
]

# View or manage remote sync server URLs
export extern "fossil remote(remote-url)" [
    --show-passwords                           # Reveal stored passwords in URLs
    ref?: string@fossil-remotes                # Named remote, URL, or `off`
]

# Save a persistent named remote URL
export extern "fossil remote add" [
    name: string                               # Symbolic remote alias
    url: string                                # Remote repository URL
]

# Delete a saved named remote URL
export extern "fossil remote delete" [
    name: string@fossil-remotes                # Symbolic remote alias to delete
]

# Print web URL on remote server for current checkout or file
export extern "fossil remote hyperlink" [
    filename?: string@fossil-tracked-files     # File to link to
    start_line?: int                           # Starting line number
    end_line?: int                             # Ending line number
]

# List all configured remote repository URLs
export extern "fossil remote list(ls)" [
    --show-passwords                           # Reveal stored HTTP passwords
]

# Clear default remote URL and disable autosync (airplane mode)
export extern "fossil remote off" []

# Wipe saved remote passwords while keeping remote URLs
export extern "fossil remote scrub" []

# Open remote repository page for current checkout in browser
export extern "fossil remote ui" [
    filename?: string@fossil-tracked-files     # File to open on remote
    start_line?: int                           # Starting line number
    end_line?: int                             # Ending line number
]

# Improve delta compression of repository blobs in place
export extern "fossil repack" [
    repository?: path                          # Target .fossil repository
]

# Attach new parent lineage tag to a check-in
export extern "fossil reparent" [
    --dry-run(-n --test)                       # Print control artifact without saving
    --date-override: string                    # Override control artifact timestamp
    --user-override: string                    # Override user login
    checkin: string@fossil-revisions           # Check-in to reparent
    ...parents: string@fossil-revisions        # New parent check-in(s)
]

# Revert uncommitted edits on files back to checkout or revision state
export extern "fossil revert" [
    --noundo                                   # Do not save reverted files for undo
    --revision(-r): string@fossil-revisions    # Restore file contents from check-in
    --
    ...files: string@fossil-changed-files
]

# Remove tracked files from the checkout and next check-in
@at-most-one [--hard --soft]
@example "Remove a file or directory from Fossil version control" "fossil rm <path_to_file_or_directory>"
@example "Remove a file or directory from Fossil version control, and also delete it from the disk" "fossil rm --hard <path_to_file_or_directory>"
@example "Re-add all previously removed and uncommitted files to Fossil version control" "fossil rm --reset"
@example "Stage a file for removal" "fossil rm <path_to_file>"
export extern "fossil rm(delete forget)" [
    --case-sensitive: bool                     # Override filename case sensitivity
    --dry-run(-n)                              # Display actions without running
    --hard                                     # Delete files from disk checkout
    --reset                                    # Clear pending DELETED status
    --soft                                     # Keep files on disk; untrack only
    --verbose(-v)                              # Print each removed file
    --
    ...files: string@fossil-tracked-files
]

# Generate an RSS activity feed XML document on stdout
export extern "fossil rss" [
    --limit(-n): int                           # Maximum feed items
    --name: string                             # Filter by ticket or wiki title
    --tag: string@fossil-tags                  # Filter check-ins by tag
    --tkt: string                              # Filter by ticket report
    --type(-y): string@$fossil_timeline_types  # Filter by timeline event kind
    --url: string                              # Base repository URL for item links
    --wiki: string@fossil-wiki-pages           # Filter to single wiki page
]

# Scrub sensitive credentials, logs, and optionally private branches
export extern "fossil scrub" [
    --force(-f)                                # Scrub without interactive confirmation
    --private                                  # Permanently remove private branches only
    --verily                                   # Thoroughly wipe user/config/log tables
    repository?: path                          # Target .fossil repository
]

# Full-text search across check-ins, docs, tickets, wiki, and forum
export extern "fossil search" [
    --all(-a)                                  # Search all artifact types
    --checkins(-c)                             # Search check-in comments
    --debug                                    # Show search scoring details
    --docs                                     # Search embedded documentation
    --forum                                    # Search forum posts
    --fts                                      # Force indexed FTS search
    --legacy                                   # Force unindexed scan search
    --limit(-n): int                           # Maximum search results
    --subject                                  # Print matching subject titles only
    --technotes                                # Search technical notes
    --tickets                                  # Search tickets
    --width(-W): int                           # Line wrap width
    --wiki                                     # Search wiki pages
    ...patterns: string
]

# Start stand-alone HTTP/SCGI web server for repository
export extern "fossil server" [
    ...fossil-server-flags
    repository?: path                          # .fossil file or directory of repos
]

# View or modify Fossil configuration settings
export extern "fossil settings" [
    --changed                                  # Show only non-default settings
    --exact                                    # Require exact setting name match
    --global(-g)                               # Modify global ~/.config/fossil.db
    --value                                    # Print setting value only
    setting?: string@fossil-settings           # Setting name
    value?: string                             # New value to assign
]

# Compute SHA1 checksums of files
export extern "fossil sha1sum" [
    --dereference(-h)                          # Follow symbolic links
    ...files: path
]

# Compute SHA3 checksums of files
export extern "fossil sha3sum" [
    --224                                      # Compute 224-bit SHA3
    --256                                      # Compute 256-bit SHA3 (default)
    --384                                      # Compute 384-bit SHA3
    --512                                      # Compute 512-bit SHA3
    --dereference(-h)                          # Follow symbolic links
    --size: int                                # Hash bit width
    ...files: path
]

# Interactive Fossil command-line shell
export extern "fossil shell" [
    --debug                                    # Print parsed command tokens
]

# Open an interactive SQLite shell attached to the repository DB
export extern "fossil sql(sqlite3)" [
    --no-repository                            # Open in-memory database without repo
    --readonly                                 # Open repository database read-only
    ...sql_args: string
]

# Generate an SQLite Archive (.sqlar) for a check-in
export extern "fossil sqlar" [
    --exclude(-X): string                      # Comma-separated globs to exclude
    --include: string                          # Comma-separated globs to include
    --list(-l)                                 # List archive entries on stdout
    --name: string                             # Top-level archive directory prefix
    version: string@fossil-revisions           # Check-in version to archive
    outputfile: path                           # Output .sqlar file
]

# Save and restore uncommitted working changes in local stashes
export extern "fossil stash" [
    --verbose(-v)                              # Show per-file stash information
    --all(-a)                                  # Forget all stashes (with drop/rm)
]

# Apply a saved stash without removing it from the stash list
export extern "fossil stash apply" [
    stashid?: string@fossil-stashes            # Stash numeric ID (default: latest)
]

# Compare current working tree against applying a stash
export extern "fossil stash diff(gdiff)" [
    ...fossil-diff-flags
    stashid?: string@fossil-stashes            # Stash numeric ID
]

# Delete one or more stashes (or all with `--all`)
export extern "fossil stash drop(rm)" [
    --all(-a)                                  # Delete every saved stash
    ...stashids: string@fossil-stashes
]

# Check out the stash's baseline commit and apply the stash
export extern "fossil stash goto" [
    stashid?: string@fossil-stashes            # Stash numeric ID
]

# List all stashes saved in this checkout
export extern "fossil stash list(ls)" [
    --verbose(-v --detail -l)                  # List changed files per stash
    --width(-W): int                           # Wrap output lines to N columns
]

# Apply the latest (or given) stash and remove it
export extern "fossil stash pop" [
    stashid?: string@fossil-stashes            # Stash numeric ID
]

# Update the description of an existing stash
export extern "fossil stash rename" [
    stashid: string@fossil-stashes             # Stash numeric ID
    new_name: string                           # Updated stash comment
]

# Save working changes into a new stash and revert checkout
export extern "fossil stash save" [
    --comment(-m): string                      # Comment describing stashed changes
    --editor: string                           # Editor to compose stash comment
    --
    ...files: string@fossil-changed-files
]

# Show the diff stored in a stash against its baseline
export extern "fossil stash show(cat gshow gcat)" [
    ...fossil-diff-flags
    stashid?: string@fossil-stashes            # Stash numeric ID
]

# Save working changes into a stash without reverting checkout
export extern "fossil stash snapshot" [
    --comment(-m): string                      # Comment describing snapshot
    --editor: string                           # Editor to compose comment
    --
    ...files: string@fossil-changed-files
]

# Show checkout metadata and changed files summary
export extern "fossil status" [
    --abs-paths                                # Display absolute file paths
    --rel-paths                                # Display paths relative to cwd
    --all(-a)                                  # Show all file status details
    --differ                                   # Include extra untracked files
    --hash                                     # Verify modifications by content hash
    --sha1sum                                  # Legacy alias for --hash
    --ignore: string                           # Comma-separated globs to ignore
    --verbose(-v)                              # Print extra status details
    --
    ...paths: path
]

# Bidirectionally synchronize (pull + push) with a remote server
export extern "fossil sync" [
    --httpauth(-B): string                     # Basic HTTP auth USER:PASS
    --ipv4                                     # Use IPv4 exclusively
    --ipv6                                     # Use IPv6 exclusively
    --once                                     # Do not update default remote URL
    --ping                                     # Test round-trip connectivity only
    --private                                  # Also sync private branches
    --proxy: string                            # HTTP proxy URL
    --ssh-command: string                      # Custom SSH client command
    --ssl-identity: path                       # TLS client identity file
    --unversioned(-u)                          # Also sync unversioned files
    --uv-noop                                  # Dry-run unversioned file sync
    --verily                                   # Exchange full artifact catalog
    remote?: string@fossil-remotes             # Remote URL or named remote
]

# Execute an external command through Fossil's system runner
export extern "fossil system" [
    ...cmd: string@command
]

# Manage symbolic tags and properties on artifacts
export extern "fossil tag" [
    --raw                                      # Operate on raw internal tag names
    --propagate                                # Propagate tag to descendants
]

# Attach a tag or key-value property to an artifact
export extern "fossil tag add" [
    --date-override: string                    # Override control artifact timestamp
    --dry-run(-n)                              # Print control artifact without saving
    --propagate                                # Propagate tag across descendants
    --raw                                      # Treat tag name as raw internal name
    --root                                     # Apply tag to root of forum/wiki thread
    --user-override: string                    # Override user login
    tagname: string                            # Tag name to add
    artifact_id: string@fossil-revisions       # Check-in or artifact identifier
    value?: string                             # Optional tag property value
]

# Cancel an existing tag on an artifact
export extern "fossil tag cancel" [
    --date-override: string                    # Override control artifact timestamp
    --dry-run(-n)                              # Print control artifact without saving
    --raw                                      # Cancel raw internal tag name
    --root                                     # Cancel on root of thread
    --user-override: string                    # Override user login
    tagname: string@fossil-tags                # Tag name to cancel
    artifact_id: string@fossil-revisions       # Check-in or artifact identifier
]

# List artifacts bearing a specified tag
export extern "fossil tag find" [
    --limit(-n): int                           # Maximum matching artifacts to list
    --raw                                      # Match raw tag name across all types
    --type(-t): string@$fossil_tag_artifact_types  # Filter by artifact category
    tagname: string@fossil-tags                # Tag name to search for
]

# List all tags in repository or on a specific artifact
export extern "fossil tag list(ls)" [
    --inverse(-v)                              # Invert --tagtype filter
    --prefix: string                           # Filter tags by raw prefix (e.g. sym-)
    --raw                                      # Show raw internal tag names
    --root                                     # Inspect root of forum/wiki artifact
    --sep: string                              # Value separator string
    --tagtype: string@$fossil_tag_kinds        # Filter by cancel/singleton/propagated
    --values                                   # Also print tag values
    artifact_id?: string@fossil-revisions      # Optional artifact to inspect
]

# Generate a compressed `.tar.gz` archive for a check-in
export extern "fossil tarball" [
    --exclude(-X): string                      # Comma-separated globs to exclude
    --include: string                          # Comma-separated globs to include
    --list(-l)                                 # List archive members on stdout
    --name: string                             # Top-level directory name in archive
    version: string@fossil-revisions           # Check-in version to archive
    outputfile: path                           # Output .tar.gz file path
]

# Query, create, and update issue-tracker tickets
export extern "fossil ticket" []

# Create a new ticket with field-value pairs
export extern "fossil ticket add" [
    --date-override: string                    # Override creation timestamp
    --user-override: string                    # Override author login
    --uuid-override: string                    # Explicit ticket UUID
    ...field_values: string
]

# Update fields on an existing ticket
export extern "fossil ticket change(set)" [
    --date-override: string                    # Override change timestamp
    --quote                                    # Unescape quoted field values
    --user-override: string                    # Override author login
    tkt_uuid: string                           # Ticket UUID or prefix
    ...field_values: string
]

# Show change history of a ticket
export extern "fossil ticket history" [
    tkt_uuid: string                           # Ticket UUID or prefix
]

# List ticket schema fields or report definitions
export extern "fossil ticket list(ls)" [
    what: string@[fields reports]              # List fields or saved reports
]

# Run a saved ticket report and print tabular rows
export extern "fossil ticket show" [
    --limit(-l): string                        # Column delimiter character
    --quote                                    # Escape whitespace in field values
    report: string                             # Report title or number (0 = all cols)
    filter?: string                            # Optional SQL WHERE filter
]

# Display recent repository timeline history
@at-most-one [--oneline --medium --full]
export extern "fossil timeline" [
    --branch(-b): string@fossil-branches       # Restrict timeline to branch
    --current-branch(-c)                       # Restrict to current checkout branch
    --for-user(-u): string@fossil-users        # Filter events by user login
    --format(-F): string                       # Custom output format specification
    --full                                     # Show full check-in comments and hashes
    --limit(-n --count): int                   # Maximum timeline entries (0 = no limit)
    --medium                                   # Medium-verbosity entry format
    --offset: int                              # Skip first N timeline entries
    --oneline                                  # Single compact line per check-in
    --path(-p): path                           # Restrict to file or directory path
    --reverse(-r)                              # Oldest entries first
    --showfiles(-f)                            # Print changed files under each commit
    --sql                                      # Print underlying timeline SQL query
    --type(-t): string@$fossil_timeline_types  # Filter by timeline artifact type
    --verbose(-v)                              # Output list of files changed
    --width(-W): int                           # Line wrap width (0 = unwrapped)
    ...args: string                            # Optional WHEN (before/after/...) & rev
]

# View or modify outbound HTTPS/TLS trust settings
export extern "fossil tls-config(ssl-config)" [
    --force(-f)                                # Omit confirmation when scrubbing
    --verbose(-v)                              # Show detailed TLS explanation
    subcommand?: string@[remove-exception scrub show]
    ...domains: string
]

# Update modification timestamps on checkout files
@at-most-one [--checkin --checkout --now]
export extern "fossil touch" [
    --checkin(-c --check-in)                   # Set mtime to last check-in modifying file
    --checkout(-C)                             # Set mtime to current checkout timestamp
    --dry-run(-n)                              # Preview mtime updates
    --glob(-g): string                         # Comma-separated glob filter
    --globfile(-G): path                       # File of glob filters
    --now                                      # Set mtime to current wall-clock time
    --verbose(-v)                              # List every touched file
    --
    ...files: path
]

# Print tracked repository files as an indented directory tree
export extern "fossil tree" [
    --revision(-r): string@fossil-revisions    # Show tree as of check-in version
    ...paths: path
]

# Open local web UI server and launch web browser
export extern "fossil ui" [
    ...fossil-rebuild-flags
    ...fossil-server-flags
    repository?: path                          # Checkout dir, .fossil file, or HOST:PATH
]

# Undo (or redo) the last update, merge, revert, stash, or clean
export extern "fossil undo(redo)" [
    --dry-run(-n)                              # Display actions without running
    --explain                                  # Describe what operation is undoable
    ...files: path
]

# Clear a configuration setting back to its default
export extern "fossil unset" [
    --global(-g)                               # Unset in global ~/.config/fossil.db
    setting: string@fossil-settings            # Setting name to clear
]

# List private unsynced artifacts in the repository
export extern "fossil unpublished" [
    --all                                      # Include all artifact categories
]

# Manage unversioned synced files (release tarballs, binaries, assets)
export extern "fossil unversioned(uv)" []

# Add or update unversioned files in the repository
export extern "fossil unversioned add" [
    --as: string                               # Custom repository UV path name
    --mtime: string                            # Explicit modification timestamp
    ...files: path
]

# Write unversioned file contents to stdout
export extern "fossil unversioned cat" [
    ...files: string@fossil-uv-files
]

# Edit an unversioned text file in place
export extern "fossil unversioned edit" [
    --editor: string                           # Text editor command
    --mtime: string                            # Explicit modification timestamp
    file: string@fossil-uv-files               # Unversioned file name
]

# Export unversioned file(s) to disk
export extern "fossil unversioned export" [
    --auto(-a)                                 # Export matching UV files to current dir
    --force(-f)                                # Overwrite existing disk files with --auto
    --glob: string                             # Filter UV files by glob
    --like: string                             # Filter UV files by SQL LIKE pattern
    file?: string@fossil-uv-files              # Unversioned file name
    output?: path                              # Destination file path
]

# List unversioned files stored in the repository
export extern "fossil unversioned list(ls)" [
    --glob: string                             # Filter by glob pattern
    --like: string                             # Filter by SQL LIKE pattern
    -l                                         # Show size, mtime, and hash columns
]

# Delete unversioned files from the repository
export extern "fossil unversioned remove(rm delete)" [
    --glob: string                             # Remove UV files matching glob
    --like: string                             # Remove UV files matching LIKE pattern
    --mtime: string                            # Explicit deletion timestamp
    ...files: string@fossil-uv-files
]

# Revert local unversioned files to match remote server
export extern "fossil unversioned revert" [
    --dry-run(-n)                              # Preview revert actions
    --proxy: string                            # HTTP proxy URL
    --verbose(-v)                              # Extra transfer diagnostics
    url?: string@fossil-remotes                # Remote repository URL
]

# Synchronize unversioned files bidirectionally with remote
export extern "fossil unversioned sync" [
    --dry-run(-n)                              # Preview sync actions
    --proxy: string                            # HTTP proxy URL
    --verbose(-v)                              # Extra transfer diagnostics
    url?: string@fossil-remotes                # Remote repository URL
]

# Update timestamps on unversioned files
export extern "fossil unversioned touch" [
    --mtime: string                            # Timestamp to apply (default now)
    ...files: string@fossil-uv-files
]

# Merge changes from latest branch leaf or version into checkout
export extern "fossil update" [
    --case-sensitive: bool                     # Override filename case sensitivity
    --debug                                    # Print internal update trace
    --dry-run(-n --nochange)                   # Display actions without modifying files
    --force-missing                            # Proceed even if content blobs missing
    --httpauth(-B): string                     # Basic HTTP auth USER:PASS
    --keep-merge-files(-K)                     # Preserve merge temporary files
    --latest                                   # Update to latest leaf even across forks
    --nosync                                   # Skip autosync before updating
    --setmtime                                 # Set file mtimes to check-in time
    --verbose(-v)                              # Print status of every tracked file
    --width(-W): int                           # Wrap summary lines to N columns
    version?: string@fossil-revisions          # Target version, tag, or branch
    ...files: path
]

# Manage repository user accounts, permissions, and passwords
export extern "fossil user" []

# Query or assign capability letters for a user
export extern "fossil user capabilities" [
    username: string@fossil-users              # User login
    caps?: string                              # Capability string (e.g. s, a, dei)
]

# Query or set user contact info (email)
export extern "fossil user contact" [
    username: string@fossil-users              # User login
    contact_info?: string                      # Email or contact string
]

# Query or set default local CLI user for repository
export extern "fossil user default" [
    --verbose(-v)                              # Explain how default user was chosen
    username?: string@fossil-users             # User login
]

# List all user accounts in the repository
export extern "fossil user list(ls)" []

# Create a new user account in the repository
export extern "fossil user new" [
    username?: string                          # New user login
    contact_info?: string                      # Email or contact details
    password?: string                          # Initial web password
]

# Change the web login password for a user
export extern "fossil user password" [
    username: string@fossil-users              # User login
    password?: string                          # New password
]

# Print Fossil version and compiled feature flags
export extern "fossil version" [
    --verbose(-v)                              # Show compiled optional features & versions
    --vv                                       # Show extended build configuration
]

# Resolve and describe any symbolic name or artifact hash prefix
export extern "fossil whatis" [
    --file(-f)                                 # Search file artifact names too
    --hash(-h)                                 # Show full artifact hash
    --json                                     # Format output as JSON
    --type: string@$fossil_timeline_types      # Restrict lookup to artifact type
    --verbose(-v)                              # Include full artifact details
    name: string@fossil-revisions              # Symbolic name or hash prefix
]

# View, create, export, and commit Fossil wiki pages and technotes
export extern "fossil wiki" []

# Commit updates to an existing wiki page or technote
export extern "fossil wiki commit" [
    --mimetype(-M): string@$fossil_wiki_mimetypes  # Markup format
    --technote(-t): string                     # Technote timestamp or UUID
    --technote-tags: string                    # Tags for technote
    --technote-bgcolor: string                 # Timeline background color for technote
    pagename: string@fossil-wiki-pages         # Wiki page title or technote comment
    file?: path                                # Input file (default stdin)
]

# Create a new wiki page or timeline technote
export extern "fossil wiki create" [
    --mimetype(-M): string@$fossil_wiki_mimetypes  # Markup format
    --technote(-t): string                     # Create technote at DATETIME
    --technote-tags: string                    # Tags for technote
    --technote-bgcolor: string                 # Timeline background color for technote
    pagename: string                           # New wiki page title or technote comment
    file?: path                                # Input file (default stdin)
]

# Export a wiki page or technote to a file or stdout
export extern "fossil wiki export" [
    --html(-h)                                 # Render body as HTML fragment
    --HTML(-H)                                 # Render complete HTML document
    --pre(-p)                                  # Wrap text/plain HTML output in <pre>
    --technote(-t): string                     # Export technote by DATETIME/ID/TAG
    pagename?: string@fossil-wiki-pages        # Wiki page title
    file?: path                                # Output file path (default stdout)
]

# List all wiki pages or technotes in the repository
export extern "fossil wiki list(ls)" [
    --all                                      # Include deleted wiki pages
    --show-associated(-a)                      # Include check-in/branch wiki pages
    --technote(-t)                             # List technotes instead of wiki pages
    --show-technote-ids(-s)                    # Prefix each technote with its UUID
]

# Compare two arbitrary files on disk using Fossil's diff engine
export extern "fossil xdiff" [
    --tk                                       # Show diff in Tcl/Tk GUI
    --context(-c): int                         # Number of context lines
    --side-by-side(-y)                         # Side-by-side text diff
    --width(-W): int                           # Column width for side-by-side diff
    --regexp(-e): string                       # Highlight lines matching regex
    file1: path                                # First file to compare
    file2: path                                # Second file to compare
]

# Generate a ZIP archive for a check-in
export extern "fossil zip" [
    --exclude(-X): string                      # Comma-separated globs to exclude
    --include: string                          # Comma-separated globs to include
    --list(-l)                                 # List archive entries on stdout
    --name: string                             # Top-level directory name in archive
    version: string@fossil-revisions           # Check-in version to archive
    outputfile: path                           # Output .zip file path
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
