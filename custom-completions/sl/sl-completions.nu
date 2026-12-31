# Completions for Sapling SCM (`sl`), modeled in Nushell's completion language.

def --wrapped sl-lines [...args: string]: nothing -> list<string> {
    try {
        let out = ^sl ...$args --color never --pager never | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

const sl_colors = {
    always: "Always colorize output"
    auto: "Colorize when writing to a terminal"
    never: "Never colorize output"
    debug: "Show color labels in output"
}

const sl_pagers = {
    always: "Always paginate output"
    auto: "Paginate when writing to a terminal"
    never: "Disable output pagination"
}

const sl_encoding_modes = {
    strict: "Fail on invalid byte sequences"
    replace: "Replace invalid byte sequences"
    ignore: "Drop invalid byte sequences"
}

const sl_archive_types = {
    files: "Directory of uncompressed files"
    tar: "Uncompressed tar archive"
    tbz2: "Tar archive compressed with bzip2"
    tgz: "Tar archive compressed with gzip"
    uzip: "Uncompressed zip archive"
    zip: "Zip archive compressed with deflate"
}

const sl_bundle_types = {
    none: "Uncompressed bundle"
    bzip2: "Bundle compressed with bzip2"
    gzip: "Bundle compressed with gzip"
    zstd: "Bundle compressed with zstd"
}

const sl_isl_platforms = {
    browser: "Standalone local web browser"
    vscode: "Embedded inside VS Code"
    androidStudio: "Embedded inside Android Studio"
    androidStudioRemote: "Remote Android Studio integration"
}

const sl_pr_states = {
    open: "Open pull requests"
    closed: "Closed pull requests"
    merged: "Merged pull requests"
    all: "All pull requests"
}

const sl_revset_functions = {
    adds: "Commits that add matching files"
    all: "All visible commits"
    ancestor: "Greatest common ancestor of commits"
    ancestors: "Commits and all their ancestors"
    author: "Commits matching author name or email"
    bisect: "Commits matching bisect state"
    bookmark: "Commit pointed to by named bookmark"
    children: "Direct child commits"
    commonancestors: "All common ancestors of commits"
    contains: "Commits whose files match content pattern"
    date: "Commits within the given date spec"
    desc: "Commits matching description text"
    descendants: "Commits and all their descendants"
    destination: "Commits rebased or grafted from source"
    draft: "Commits in the draft phase"
    file: "Commits touching files matching pattern"
    filelog: "Commits modifying the given file"
    first: "First commit of set"
    follow: "History following renames from current file"
    grep: "Commits whose message matches regex"
    heads: "Commits in set with no children in set"
    hidden: "Hidden commits"
    keyword: "Commits matching message, author, or files"
    last: "Last commit of set"
    limit: "First N commits of set"
    max: "Commit with highest revision order"
    merge: "Merge commits"
    min: "Commit with lowest revision order"
    modifies: "Commits modifying matching files"
    obsolete: "Obsolete commits with newer successors"
    only: "Ancestors of first set not in second"
    origin: "Original source commits of grafts"
    p1: "First parent of commits"
    p2: "Second parent of commits"
    parents: "All direct parents of commits"
    precursors: "Immediate mutation predecessors"
    predecessors: "All transitive mutation predecessors"
    present: "Set if valid, or empty on missing rev"
    public: "Commits in the public phase"
    remotenames: "All remote bookmarks"
    removes: "Commits removing matching files"
    rev: "Commit with numeric revision"
    reverse: "Reverse order of commit set"
    roots: "Commits in set with no parent in set"
    secret: "Commits in the secret phase"
    sort: "Sort commits by key"
    stack: "Commits in the current draft stack"
    successors: "All transitive mutation successors"
    user: "Commits authored by matching user"
}

# Local bookmarks with target short hash
@refresh 15sec --watch [.sl/store .hg/store]
def sl-bookmarks []: nothing -> table<value: string, description: string> {
    sl-lines bookmark -T "{bookmark}\t{node|short}\n"
    | parse "{value}\t{description}"
}

# Remote bookmarks known to the repository
@refresh 30sec --watch [.sl/store .hg/store]
def sl-remote-bookmarks []: nothing -> list<string> {
    sl-lines log -r "remotenames()" -T "{remotenames}\n"
    | split words
    | uniq
}

# Repository tags
@refresh 30sec --watch [.sl/store .hg/store]
def sl-tags []: nothing -> list<string> {
    sl-lines tags -T "{tag}\n" | where $it != 'tip'
}

# Revisions: symbols, bookmarks, remote bookmarks, and stack commits
@refresh 15sec --watch [.sl/store .hg/store]
def sl-revisions []: nothing -> table<value: string, description: string> {
    let symbols = [
        {value: '.', description: 'Working copy parent commit'}
        {value: '@', description: 'Current checked-out commit'}
    ]
    let bms = sl-bookmarks
    let rbms = sl-remote-bookmarks | each {|r| {value: $r, description: 'Remote bookmark'} }
    let commits = sl-lines log -r "draft() + parents(draft()) + ." --limit 100 -T "{node|short}\t{desc|firstline}\n"
    | parse "{value}\t{description}"
    $symbols ++ $bms ++ $rbms ++ $commits
}

# Configured remote repository paths
@refresh 30sec --watch [.sl/hgrc .hg/hgrc]
def sl-paths []: nothing -> table<value: string, description: string> {
    sl-lines paths | parse --regex '^(?<value>\S+)\s*=\s*(?<description>.*)$'
}

# Shelved changes in the repository
@refresh 15sec --watch [.sl/shelved .hg/shelved]
def sl-shelves []: nothing -> table<value: string, description: string> {
    sl-lines shelve --list | parse --regex '^(?<value>\S+)\s+(?<description>.*)$'
}

# Working copy changed files
@refresh 10sec --watch [.sl/dirstate .hg/dirstate]
def sl-changed-files []: nothing -> table<value: string, description: string> {
    let kinds = {M: 'Modified', A: 'Added', R: 'Removed', '!': 'Missing', '?': 'Untracked', C: 'Clean'}
    sl-lines status
    | parse --regex '^(?<code>[MAR!?C])\s+(?<value>.+)$'
    | each {|r| {value: $r.value, description: ($kinds | get --optional $r.code | default $r.code)} }
}

# Tracked files in the current revision
@refresh 30sec --watch [.sl/dirstate .hg/dirstate]
def sl-tracked-files []: nothing -> list<string> {
    sl-lines files
}

# Untracked files in the working copy
@refresh 10sec --watch [.sl/dirstate .hg/dirstate]
def sl-untracked-files []: nothing -> list<string> {
    sl-lines status --unknown --no-status
}

# Active Sapling configuration keys
@refresh 30sec --watch [.sl/hgrc .hg/hgrc]
def sl-config-keys []: nothing -> table<key: string, description: string> {
    let rows = sl-lines config -T "{name}\t{value}\n" | parse "{key}\t{description}"
    if ($rows | is-empty) {
        [
            [key description];
            ["ui.username" "Commit author name and email"]
            ["ui.editor" "Editor command for commit messages"]
            ["ui.merge" "Merge tool for conflict resolution"]
            ["ui.color" "Color output mode"]
            ["ui.paginate" "Pager behavior"]
            ["amend.autorestack" "Auto-restack mode on amend"]
            ["paths.default" "Default remote repository URL"]
        ]
    } else {
        $rows
    }
}

# User command aliases from `sl config alias`
@refresh 30sec --watch [.sl/hgrc .hg/hgrc]
def sl-aliases []: nothing -> table<name: string, expansion: string> {
    sl-lines config alias -T "{name}\t{value}\n"
    | parse "{name}\t{expansion}"
    | update name { str replace --regex '^alias\.' '' }
}

# Sapling revset grammar
type sl-revset-atom = string@sl-revisions
                    | [string@$sl_revset_functions "(" (" ")* (sl-revset ((" ")* "," (" ")* sl-revset)*)? (" ")* ")"]
                    | ["(" (" ")* sl-revset (" ")* ")"]

type sl-revset-term = [("~" | "!" | "::" | "..")? (" ")* sl-revset-atom ("^" | "-" | "+" | "~" n: int)* ((" ")* ("::" | ".." | "%") (" ")* (sl-revset-atom)?)?]

type sl-revset = [(" ")* sl-revset-term ((" ")* ("+" | "-" | "%" | "&" | "|" | "~" | "and" | "or" | "only") (" ")* sl-revset-term)* (" ")*]

# File pattern filtering options
type sl-walk-flags = (
    --include(-I)*: string                     # Include names matching pattern
    --exclude(-X)*: string                     # Exclude names matching pattern
)

# Commit metadata options
type sl-commit-flags = (
    --message(-m): string                      # Use text as commit message
    --logfile(-l): path                        # Read commit message from file
    --date(-d): string                         # Record the specified commit date
    --user(-u): string                         # Record the specified user as committer
)

# Diff whitespace options
type sl-diff-ws-flags = (
    --ignore-all-space(-w)                     # Ignore all whitespace when comparing
    --ignore-space-change(-b)                  # Ignore changes in whitespace amount
    --ignore-blank-lines(-B)                   # Ignore changes whose lines are blank
    --ignore-space-at-eol(-Z)                  # Ignore whitespace changes at end of line
)

# Diff formatting options
type sl-diff-flags = (
    --text(-a)                                 # Treat all files as text
    --git(-g)                                  # Use git extended diff format
    --binary                                   # Generate binary diffs in git mode
    --nodates                                  # Omit dates from diff headers
    --noprefix                                 # Omit a/ and b/ filename prefixes
    --show-function(-p)                        # Show C function containing each change
    --reverse                                  # Produce a diff that undoes the changes
    --unified(-U): int                         # Number of lines of diff context
    --stat                                     # Output diffstat summary of changes
    --root: directory                          # Produce diffs relative to subdirectory
    ...sl-diff-ws-flags
)

# Log output options
type sl-log-flags = (
    --patch(-p)                                # Show patch for each commit
    --git(-g)                                  # Use git extended diff format
    --limit(-l): int                           # Limit number of commits displayed
    --no-merges(-M)                            # Do not show merge commits
    --stat                                     # Output diffstat summary of changes
    --graph(-G)                                # Show the commit DAG as an ASCII graph
    --style: string                            # Display using named template style
    --template(-T): string                     # Display using custom template string
)

# Sapling SCM client
@global
@prefix
@expand sl-aliases
@example "Make the train burn and people scream" "sl -a"
@example "Let the train fly" "sl -F"
@example "Make the train little" "sl -l"
@example "Let the user exit (`<Ctrl c>`)" "sl -e"
export extern sl [
    --repository(-R): directory                # Repository root directory
    --cwd: directory@cwd                       # Change working directory
    --noninteractive(-y)                       # Do not prompt; pick default answers
    --quiet(-q)                                # Suppress informational output
    --verbose(-v)                              # Enable additional detail in output
    --color: string@$sl_colors                 # When to colorize output
    --config*: [key: string@sl-config-keys.key "=" val: text]  # Override config section.name=value
    --configfile*: path                        # Load additional config file
    --debug                                    # Enable debugging output
    --debugger                                 # Start interactive debugger
    --encoding: string                         # Set character encoding name
    --encodingmode: string@$sl_encoding_modes  # Set character encoding failure mode
    --outputencoding: string                   # Set output character encoding
    --insecure                                 # Do not verify TLS server certificates
    --traceback                                # Print traceback on exception
    --trace                                    # Enable detailed execution tracing
    --time                                     # Report command execution time
    --profile                                  # Print command execution profile
    --version                                  # Print version information and exit
    --help(-h)                                 # Display help and exit
    --[no-]hidden                              # Consider hidden commits
    --pager: string@$sl_pagers                 # When to paginate output
    --reason*: string                          # Automation audit reason tag
]

# Intelligently integrate pending changes into current stack
export extern "sl absorb(ab sf)" [
    --apply-changes(-a)                        # Apply changes without confirmation prompt
    --print-changes(-p)                        # Print which commits receive changes
    --interactive(-i)                          # Interactively select chunks to absorb
    --edit-lines(-e)                           # Edit hunks before absorbing
    --date(-d): string                         # Record specified commit date
    --immutable(-P)*: sl-revset                # Treat matching commits as immutable
    --to: sl-revset                            # Absorb selected changes into target rev
    --plan: path                               # Read absorption plan from JSON file
    --dry-run(-n)                              # Preview changes without modifying commits
    --template(-T): string                     # Format output with template
    ...sl-walk-flags
    --
    ...files: path
]

# Start tracking the specified files
export extern "sl add" [
    --dry-run(-n)                              # Preview files without adding them
    ...sl-walk-flags
    --
    ...files: path
]

# Add all new files and remove all missing files
export extern "sl addremove(addrm)" [
    --similarity(-s): int                      # Guess renamed files by similarity 0..100
    --dry-run(-n)                              # Preview actions without modifying state
    ...sl-walk-flags
    --
    ...files: path
]

# Amend the current commit with pending changes
export extern "sl amend(am)" [
    --addremove(-A)                            # Mark new/missing files before amending
    --edit(-e)                                 # Open editor on commit message
    --interactive(-i)                          # Interactively choose changes to amend
    --[no-]rebase                              # Rebase descendant commits after amend
    --fixup                                    # Rebase children from earlier amend
    --to: sl-revset                            # Amend into a specific stack commit
    --no-move-detection                        # Disable automatic file move detection
    --dry-run(-n)                              # Preview changes that would be amended
    --template(-T): string                     # Display using custom template
    ...sl-commit-flags
    ...sl-walk-flags
    --
    ...files: path
]

# Show per-line commit information for tracked files
export extern "sl annotate(blame an)" [
    --rev(-r): sl-revset                       # Annotate the specified revision
    --no-follow                                # Do not follow copies and renames
    --text(-a)                                 # Treat all files as text
    --user(-u)                                 # List the author of each line
    --file(-f)                                 # List the filename at origin
    --date(-d)                                 # List the commit date
    --number(-n)                               # List the revision number
    --changeset(-c)                            # List the commit hash
    --line-number(-l)                          # Show original line number
    --short-date                               # Show compact date format
    --template(-T): string                     # Display using custom template
    ...sl-diff-ws-flags
    ...sl-walk-flags
    --
    ...files: string@sl-tracked-files
]

# Create an unversioned archive of a repository revision
export extern "sl archive" [
    --no-decode                                # Do not pass files through decoders
    --prefix(-p): string                       # Directory prefix for files in archive
    --rev(-r): sl-revset                       # Revision to archive
    --type(-t): string@$sl_archive_types       # Archive format to create
    ...sl-walk-flags
    destination: path                          # Output archive file or directory
]

# Reverse the effects of an earlier commit
export extern "sl backout" [
    --merge                                    # Merge pending changes with backout
    --no-commit                                # Leave reversed changes uncommitted
    --parent: sl-revset                        # Parent to choose when backing out merge
    --rev(-r): sl-revset                       # Revision to back out
    --edit(-e)                                 # Open editor on commit message
    --tool(-t): string                         # Specify merge tool
    ...sl-commit-flags
    ...sl-walk-flags
    rev?: sl-revset                            # Revision to back out
]

# Binary search of commits to find a regression
@at-most-one [--reset --good --bad --skip --extend]
export extern "sl bisect(bi)" [
    --reset(-r)                                # Reset bisect state
    --good(-g)                                 # Mark revision as good
    --bad(-b)                                  # Mark revision as bad
    --skip(-s)                                 # Skip testing current revision
    --extend(-e)                               # Extend the bisect range
    --command(-c): string                      # Shell command to test each revision
    --noupdate(-U)                             # Do not check out next test revision
    --nosparseskip(-S)                         # Test commits outside sparse profile
    rev?: sl-revset                            # Target revision to mark
]

# View recent internal repository events
export extern "sl blackbox" [
    --start(-s): int                           # Start time in minutes ago
    --end(-e): int                             # End time in minutes ago
    --pattern(-p): string                      # JSON event pattern filter
    --[no-]timestamp                           # Show event timestamps
    --[no-]sid                                 # Show session identifiers
]

# Create, update, delete, or list bookmarks
@at-most-one [--delete --strip --rename --inactive]
export extern "sl bookmark(bo book bookmarks)" [
    --force(-f)                                # Move bookmark even across branches
    --rev(-r): sl-revset                       # Target revision for bookmark
    --delete(-d)                               # Delete the specified bookmark
    --strip(-D)                                # Delete bookmark and hide commits
    --rename(-m): string@sl-bookmarks          # Old bookmark name to rename
    --inactive(-i)                             # Create or mark bookmark inactive
    --list-subscriptions                       # List remote bookmark subscriptions
    --template(-T): string                     # Display using custom template
    ...names: string@sl-bookmarks              # Bookmark names
]

# Show or manage deprecated branch name (use bookmark)
export extern "sl branch" [
    --force(-f)                                # Deprecated force switch
    --clean(-C)                                # Deprecated clean switch
    --new                                      # Deprecated new switch
    name?: string                              # Branch name
]

# Create a portable commit bundle file
export extern "sl bundle" [
    --force(-f)                                # Run even if destination is unrelated
    --rev(-r)*: sl-revset                      # Target commit to bundle
    --base*: sl-revset                         # Base commit assumed at destination
    --all(-a)                                  # Bundle all commits in repository
    --type(-t): string@$sl_bundle_types        # Bundle compression format
    file: path                                 # Output bundle file
    dest?: string@sl-paths                     # Destination repository for base discovery
]

# Output the current or given revision of files
export extern "sl cat" [
    --output(-o): path                         # Write output using formatted filename
    --rev(-r): sl-revset                       # Print files from given revision
    --template(-T): string                     # Display using custom template
    ...sl-walk-flags
    --
    ...files: string@sl-tracked-files
]

# Terminal curses interface for interactive history editing
export extern "sl chistedit" [
    --keep(-k)                                 # Keep old nodes after edit finishes
    --rev(-r)*: sl-revset                      # First revision in stack to edit
    ancestor?: sl-revset                       # Base ancestor commit to edit from
]

# Delete untracked files and directories from working copy
export extern "sl clean(purge)" [
    --abort-on-err(-a)                         # Abort immediately on deletion error
    --all                                      # Delete ignored files as well
    --ignored                                  # Delete ignored files too
    --dirs                                     # Delete empty directories
    --files                                    # Delete untracked files
    --print(-p)                                # Print paths instead of deleting
    --print0(-0)                               # Terminate printed paths with NUL
    ...sl-walk-flags
    --
    ...dirs: directory
]

# Make a copy of an existing repository
export extern "sl clone" [
    --noupdate(-U)                             # Create repository without checkout
    --updaterev(-u): string                    # Revision or bookmark to check out
    --[no-]shallow                             # Use shallow remotefilelog storage
    --git                                      # Clone using Git wire protocol
    --eden                                     # Mount working copy using EdenFS
    --enable-profile*: string                  # Sparse profile to enable on clone
    source: string                             # Source repository URL or path
    dest?: directory                           # Destination directory
]

# Synchronize draft stacks via Commit Cloud
export extern "sl cloud" []

# Authenticate with Commit Cloud service
export extern "sl cloud authenticate" [
    --token: string                            # Explicit authentication token
]

# Check whether commits are backed up in Commit Cloud
export extern "sl cloud check(isbackedup)" [
    --rev(-r)*: sl-revset                      # Revisions to check backup status
    --remote                                   # Query remote Commit Cloud server
    --json                                     # Output machine-readable JSON
]

# Join a Commit Cloud workspace
export extern "sl cloud join(connect)" [
    --workspace(-w): string                    # Workspace name to join
    --user(-u): string                         # Workspace owner username
    --switch                                   # Switch from current workspace
    --merge                                    # Merge into target workspace
    --create                                   # Create workspace if missing
    --full                                     # Pull full workspace history
    --force                                    # Force workspace transition
]

# Disconnect from the active Commit Cloud workspace
export extern "sl cloud leave(disconnect)" []

# List Commit Cloud workspaces
export extern "sl cloud list" [
    --user: string                             # Filter by owner username or email
    --all(-a)                                  # Include archived workspaces
]

# Show smartlog for the Commit Cloud workspace
export extern "sl cloud smartlog(sl)" [
    --workspace(-w): string                    # Target workspace name
    --date(-d): string                         # Show workspace state on date
    --workspace-version: int                   # Show specific workspace version
    --history(-H)                              # Interactive workspace version view
    --template(-T): string                     # Display using custom template
]

# Show status of Commit Cloud connection
export extern "sl cloud status" []

# Switch to another Commit Cloud workspace
export extern "sl cloud switch" [
    --workspace(-w): string                    # Target workspace name
    --create                                   # Create workspace if missing
    --full                                     # Pull full workspace history
    --force                                    # Force workspace switch
]

# Synchronize local draft stack with Commit Cloud
export extern "sl cloud sync" [
    --full                                     # Perform full workspace pull
    --best-effort                              # Skip repo lock if busy
    --workspace-version: int                   # Sync up to specific version
]

# Upload local commits to Commit Cloud
export extern "sl cloud upload(backup)" [
    --rev(-r)*: sl-revset                      # Revisions to upload
    --force(-f)                                # Re-upload without server check
    ...revs: sl-revset
]

# Save pending changes or specified files in a new commit
export extern "sl commit(ci)" [
    --addremove(-A)                            # Mark new/missing files before commit
    --amend                                    # Amend parent of working copy
    --edit(-e)                                 # Open editor on commit message
    --interactive(-i)                          # Interactively select hunks to commit
    --reuse-message(-M): sl-revset             # Reuse commit message from revision
    --no-automv                                # Disable automatic move detection
    --no-move-detection                        # Disable automatic move detection
    --dry-run                                  # Preview files that would be committed
    ...sl-commit-flags
    ...sl-walk-flags
    --
    ...files: string@sl-changed-files
]

# Show or modify combined configuration settings
export extern "sl config(conf)" [
    --edit(-e)                                 # Open config file in editor
    --user(-u)                                 # Target user configuration file
    --local(-l)                                # Target repository configuration file
    --system(-s)                               # Target system configuration file
    --global(-g)                               # Target global configuration file
    --delete(-d)                               # Delete specified configuration keys
    --source                                   # Show file and line for each setting
    --template(-T): string                     # Display using custom template
    ...names: string@sl-config-keys.key        # Config section or section.name
]

# Resume an interrupted operation after resolving conflicts
export extern "sl continue(cont)" []

# Mark files as copied for the next commit
export extern "sl copy(cp)" [
    --mark                                     # Record copy that already took place
    --amend                                    # Amend current commit with copy mark
    --after(-A)                                # Record copy after moving file
    --force(-f)                                # Overwrite existing tracked destination
    --dry-run(-n)                              # Preview copy actions without running
    ...sl-walk-flags
    --
    ...paths: path
]

# Show differences between commits or working copy
@at-most-one [--rev --change]
export extern "sl diff(d)" [
    --rev(-r)*: sl-revset                      # Revision or pair of revisions to diff
    --change(-c): sl-revset                    # Show change introduced by revision
    ...sl-diff-flags
    ...sl-walk-flags
    --
    ...files: path
]

# Check for and repair common repository issues
export extern "sl doctor" []

# Remove commits from the middle of a stack
@at-most-one [--continue --abort]
export extern "sl drop" [
    --rev(-r)*: sl-revset                      # Revisions to drop from stack
    --tool(-t): string                         # Merge tool for rebasing descendants
    --continue                                 # Continue an interrupted drop
    --abort                                    # Abort an interrupted drop
    ...revs: sl-revset
]

# Dump the commit header and diffs for one or more commits
export extern "sl export" [
    --output(-o): path                         # Write patches using formatted filename
    --switch-parent                            # Diff against second merge parent
    --rev(-r)*: sl-revset                      # Revisions to export
    --pattern*: string                         # Restrict diff to matching file patterns
    ...sl-diff-flags
    ...sl-walk-flags
    ...revs: sl-revset
]

# Use an external diff program to compare revisions
export extern "sl extdiff" [
    --program(-p): string                      # External comparison program to run
    --option(-o)*: string                      # Pass argument to comparison program
    --rev(-r)*: sl-revset                      # Revisions to compare
    --change(-c): sl-revset                    # Change made by revision
    --patch                                    # Compare patches of two revisions
    ...sl-walk-flags
    --
    ...files: path
]

# List tracked files in working copy or revision
export extern "sl files" [
    --rev(-r): sl-revset                       # Search repository as of revision
    --print0(-0)                               # Terminate filenames with NUL
    --template(-T): string                     # Display using custom template
    ...sl-walk-flags
    --
    ...files: path
]

# Combine multiple commits into a single commit
@at-most-one [--exact --from]
export extern "sl fold(squash)" [
    --rev(-r)*: sl-revset                      # Revisions to fold together
    --exact                                    # Fold only the specified revisions
    --from                                     # Fold linearly from working copy to rev
    --no-rebase                                # Do not rebase descendants after fold
    --reuse-message(-M): sl-revset             # Reuse commit message from revision
    --template(-T): string                     # Display using custom template
    ...sl-commit-flags
    ...revs: sl-revset
]

# Stop tracking specified files on the next commit
export extern "sl forget" [
    ...sl-walk-flags
    --
    ...files: string@sl-tracked-files
]

# Garbage collect local client caches
export extern "sl gc" []

# Submit and manage stacked GitHub PRs with ghstack
export extern "sl ghstack" []

# Submit stack commits as GitHub pull requests via ghstack
export extern "sl ghstack submit" [
    --message(-m): string                      # Update message for modified PRs
    --update-fields(-u)                        # Overwrite PR summary from commit
    --short                                    # Print only latest PR URL
    --force                                    # Force push even if stale
    --skip                                     # Push even when tree is unchanged
    --draft                                    # Open new pull requests as drafts
]

# Remove ghstack PR metadata from commits
export extern "sl ghstack unlink" [
    ...commits: sl-revset
]

# Land a ghstack pull request
export extern "sl ghstack land" [
    pr: string                                 # Pull request URL or number
]

# Check out a ghstack pull request
export extern "sl ghstack checkout" [
    pr: string                                 # Pull request URL or number
]

# Perform an action on a ghstack pull request
export extern "sl ghstack action" [
    --close                                    # Close the specified pull request
    pr: string                                 # Pull request URL or number
]

# Suggest the Sapling equivalent of a Git command
export extern "sl githelp(git)" [
    --
    ...git_args: string
]

# Check out a specific commit or bookmark
@at-most-one [--clean --check --merge]
export extern "sl goto(go up update co checkout)" [
    --clean(-C)                                # Discard uncommitted changes
    --check(-c)                                # Require a clean working copy
    --merge(-m)                                # Carry uncommitted changes across goto
    --date(-d): string                         # Check out tipmost commit matching date
    --rev(-r): sl-revset                       # Target revision or bookmark
    --inactive                                 # Do not activate target bookmark
    --continue                                 # Resume interrupted goto --merge
    --tool(-t): string                         # Specify merge tool
    rev?: sl-revset                            # Target revision or bookmark
]

# Copy commits from another branch onto current commit
@at-most-one [--continue --abort]
export extern "sl graft" [
    --rev(-r)*: sl-revset                      # Revisions to cherry-pick
    --continue(-c)                             # Resume interrupted graft
    --abort                                    # Abort interrupted graft
    --edit(-e)                                 # Open editor on commit messages
    --log                                      # Append graft source hash to message
    --force(-f)                                # Graft even if already grafted
    --currentdate(-D)                          # Record current date as commit date
    --currentuser(-U)                          # Record current user as committer
    --tool(-t): string                         # Specify merge tool
    --dry-run(-n)                              # Preview graft without committing
    ...sl-commit-flags
    ...revs: sl-revset
]

# Search tracked files for lines matching a regex pattern
export extern "sl grep" [
    --print0(-0)                               # Terminate fields with NUL
    --text(-a)                                 # Treat all files as text
    --ignore-case(-i)                          # Ignore case when matching
    --files-with-matches(-l)                   # Print only matching filenames
    --line-number(-n)                          # Print 1-based line numbers
    --rev(-r): sl-revset                       # Search files in given revision
    --after-context(-A): int                   # Print N trailing context lines
    --before-context(-B): int                  # Print N leading context lines
    --context(-C): int                         # Print N leading and trailing lines
    --extended-regexp(-E)                      # Interpret pattern as extended regex
    --fixed-strings(-F)                        # Interpret pattern as literal string
    --perl-regexp(-P)                          # Interpret pattern as PCRE regex
    --invert-match(-v)                         # Select non-matching lines
    --word-regexp(-w)                          # Match whole words only
    --template(-T): string                     # Display using custom template
    ...sl-walk-flags
    pattern: string                            # Search pattern
    ...files: path
]

# Show repository or branch heads
export extern "sl heads" [
    --rev(-r): sl-revset                       # Show heads descended from revision
    --topo(-t)                                 # Show topological heads only
    --active(-a)                               # Show active heads only
    --closed(-c)                               # Include closed heads
    --style: string                            # Display using named template style
    --template(-T): string                     # Display using custom template
    ...revs: sl-revset
]

# Display help for a topic, command, or extension
export extern "sl help" [
    --extension(-e)                            # Show help for extensions only
    --command(-c)                              # Show help for commands only
    --keyword(-k)                              # Search help topics for keyword
    --system(-s)*: string                      # Filter platform-specific sections
    topic?: string                             # Command or help topic name
]

# Hide commits and their descendants from smartlog
export extern "sl hide" [
    --rev(-r)*: sl-revset                      # Revisions to hide
    --cleanup(-c)                              # Hide obsolete commits and stale refs
    --bookmark(-B)*: string@sl-bookmarks       # Delete bookmark and hide exclusive revs
    ...revs: sl-revset
]

# Acknowledge and silence interactive hints
export extern "sl hint" [
    --ack                                      # Acknowledge and silence named hints
    ...names: string
]

# Interactively reorder, fold, or drop commits in a stack
@at-most-one [--continue --abort --edit-plan]
export extern "sl histedit" [
    --commands: path                           # Read histedit rules from file
    --plan*: string                            # Inline histedit rule string
    --continue(-c)                             # Resume histedit after resolving conflicts
    --edit-plan                                # Edit remaining action plan
    --keep(-k)                                 # Keep original commits unstripped
    --abort                                    # Abort histedit in progress
    --outgoing(-o)                             # Edit all outgoing commits
    --force(-f)                                # Allow outgoing check on unrelated repo
    --rev(-r)*: sl-revset                      # Base revision to start editing from
    --template(-T): string                     # Display using custom template
    ancestor?: sl-revset                       # Base revision to edit from
]

# Search backwards through commit history for a pattern
export extern "sl histgrep" [
    --print0(-0)                               # Terminate output fields with NUL
    --all                                      # Print every matching revision
    --text(-a)                                 # Treat all files as text
    --follow(-f)                               # Follow history across renames
    --ignore-case(-i)                          # Ignore case when matching
    --files-with-matches(-l)                   # Print only matching filenames and revs
    --line-number(-n)                          # Print matching line numbers
    --rev(-r)*: sl-revset                      # Search within revision range
    --user(-u)                                 # Include commit author in output
    --date(-d)                                 # Include commit date in output
    --template(-T): string                     # Display using custom template
    ...sl-walk-flags
    pattern: string                            # Regex search pattern
    ...files: path
]

# Identify the working directory or specified revision
export extern "sl identify(id)" [
    --rev(-r): sl-revset                       # Identify specified revision
    --num(-n)                                  # Print local revision number
    --id(-i)                                   # Print global commit hash
    --branch(-b)                               # Print branch name
    --tags(-t)                                 # Print tags on revision
    --bookmarks(-B)                            # Print bookmarks on revision
    --template(-T): string                     # Display using custom template
    source?: string                            # Repository path or URL
]

# Import an ordered set of patch files
export extern "sl import(patch)" [
    --strip(-p): int                           # Directory prefix components to strip
    --base(-b): directory                      # Base directory for patch files
    --edit(-e)                                 # Open editor on commit messages
    --force(-f)                                # Skip check for uncommitted changes
    --no-commit                                # Apply to working copy without committing
    --bypass                                   # Record commit without touching checkout
    --partial                                  # Commit applied hunks even if some fail
    --exact                                    # Verify parent matches patch header
    --prefix: directory                        # Apply patch under subdirectory
    --similarity(-s): int                      # Guess renames by similarity 0..100
    ...sl-commit-flags
    ...patches: path
]

# Create a new Sapling repository in the given directory
export extern "sl init" [
    --git                                      # Use Git storage format backend
    dest?: directory                           # Destination repository directory
]

# Show historical locations of working copy or bookmarks
export extern "sl journal(jo)" [
    --all                                      # Show history for all tracked names
    --commits(-c)                              # Show full commit metadata
    ...sl-log-flags
    bookmark?: string@sl-bookmarks             # Bookmark or '.' to inspect
]

# Lint files modified by commits and apply formatting fixes
export extern "sl lint" [
    --rev(-r)*: sl-revset                      # Revisions whose changed files to lint
    --[no-]fix                                 # Apply linter fixes and rewrite commits
    --clear-cache                              # Clear lint clean-content cache first
]

# Locate tracked files matching patterns
export extern "sl locate" [
    --rev(-r): sl-revset                       # Search repository at given revision
    --print0(-0)                               # Terminate filenames with NUL
    --fullpath(-f)                             # Print full paths from filesystem root
    ...sl-walk-flags
    ...patterns: string
]

# Show commit history matching revisions or files
@requires [--show-missing] [--mutation]
export extern "sl log" [
    --mutation(-t)                             # Traverse mutation history graph
    --show-missing                             # Show missing predecessors with --mutation
    --follow(-f)                               # Follow file history across copies/renames
    --follow-first                             # Follow only first merge parent
    --date(-d): string                         # Filter commits matching date spec
    --copies(-C)                               # Show file copy sources
    --keyword(-k)*: string                     # Case-insensitive search in metadata
    --rev(-r)*: sl-revset                      # Revisions or revsets to display
    --line-range(-L)*: string                  # Follow FILE,FROM:TO line range
    --removed                                  # Include commits where file was deleted
    --only-merges(-m)                          # Show merge commits only
    --user(-u)*: string                        # Filter by commit author
    --branch(-b)*: string                      # Filter by branch name
    --prune(-P)*: sl-revset                    # Exclude revision and its ancestors
    ...sl-log-flags
    ...sl-walk-flags
    --
    ...files: path
]

# Output file manifest of current or given revision
export extern "sl manifest" [
    --rev(-r): sl-revset                       # Revision whose manifest to display
    --all                                      # List files across all revisions
    --template(-T): string                     # Display using custom template
]

# Merge another revision into the working directory
export extern "sl merge" [
    --force(-f)                                # Force merge with uncommitted changes
    --rev(-r): sl-revset                       # Revision to merge
    --preview(-P)                              # Preview commits to merge without merging
    --noconflict                               # Commit conflict-free merge or abort
    --parent*: sl-revset                       # Explicit merge parents
    --tool(-t): string                         # Specify merge tool
    ...sl-commit-flags
    rev?: sl-revset                            # Revision to merge
]

# Edit commit message and metadata without changing files
export extern "sl metaedit(meta me)" [
    --rev(-r)*: sl-revset                      # Revisions whose metadata to edit
    --fold                                     # Fold specified commits into one
    --batch                                    # Edit multiple commit messages in one file
    --json-input-file: path                    # Read updated messages from JSON file
    --reuse-message(-M): sl-revset             # Copy commit message from revision
    --template(-T): string                     # Display using custom template
    ...sl-commit-flags
    ...revs: sl-revset
]

# Move up the stack to a descendant commit
export extern "sl next" [
    --newest                                   # Pick newest child on divergence
    --rebase                                   # Rebase each step if needed
    --top                                      # Jump directly to stack head
    --bookmark                                 # Stop at next commit with a bookmark
    --no-activate-bookmark                     # Do not activate bookmark at target
    --towards: sl-revset                       # Move linearly toward specified head
    --clean(-C)                                # Discard uncommitted changes
    --check(-c)                                # Require clean working copy
    --merge(-m)                                # Carry local changes onto child
    steps?: int                                # Number of commits to advance
]

# Show parent commits of working copy or revision
export extern "sl parents" [
    --rev(-r): sl-revset                       # Inspect parents of given revision
    --style: string                            # Display using named template style
    --template(-T): string                     # Display using custom template
    file?: path                                # Show last commit modifying file
]

# Show configured aliases for remote repositories
export extern "sl paths" [
    --template(-T): string                     # Display using custom template
    name?: string@sl-paths                     # Specific remote alias name
]

# Show or update commit phase (public, draft, secret)
@at-most-one [--public --draft --secret]
export extern "sl phase" [
    --public(-p)                               # Set commit phase to public
    --draft(-d)                                # Set commit phase to draft
    --secret(-s)                               # Set commit phase to secret
    --force(-f)                                # Allow moving phase boundary backward
    --rev(-r)*: sl-revset                      # Target revisions
    ...revs: sl-revset
]

# Exchange local commits with GitHub pull requests
export extern "sl pr" []

# Create or update GitHub pull requests for stack commits
export extern "sl pr submit(s)" [
    --stack(-s)                                # Include draft ancestors in stack
    --message(-m): string                      # Update comment on modified PRs
    --draft(-d)                                # Open new pull requests as drafts
    --open(-o)                                 # Open pull requests in web browser
]

# Import a GitHub pull request into the local repository
export extern "sl pr pull" [
    --goto(-g)                                 # Check out the imported pull request
    pull_request: string                       # Pull request number or URL
]

# Associate a local commit with a GitHub pull request
export extern "sl pr link" [
    --rev(-r): sl-revset                       # Local revision to link
    pull_request: string                       # Pull request number or URL
]

# Remove GitHub pull request link from commits
export extern "sl pr unlink" [
    --rev(-r)*: sl-revset                      # Revisions to unlink
    ...revs: sl-revset
]

# Link local commits to follow an existing pull request
export extern "sl pr follow" [
    --rev(-r)*: sl-revset                      # Revisions to follow next PR
    ...revs: sl-revset
]

# List GitHub pull requests via gh CLI integration
export extern "sl pr list" [
    --app: string                              # Filter by GitHub App author
    --assignee(-a): string                     # Filter by assignee username
    --author(-A): string                       # Filter by author username
    --base(-B): string                         # Filter by base branch
    --draft(-d)                                # Show draft pull requests only
    --head(-H): string                         # Filter by head branch
    --jq(-q): string                           # Filter JSON output with jq expression
    --json: string                             # Comma-separated JSON fields
    --label(-l)*: string                       # Filter by label name
    --limit(-L): int                           # Maximum number of PRs to fetch
    --search(-S): string                       # GitHub search query string
    --state(-s): string@$sl_pr_states          # Filter by pull request state
    --web(-w)                                  # Open pull request list in browser
]

# Prefetch file contents from remote storage
export extern "sl prefetch" [
    --rev(-r)*: sl-revset                      # Revisions to prefetch
    --base(-b): sl-revset                      # Base revision already available locally
    ...sl-walk-flags
    --
    ...files: path
]

# Move down the stack to an ancestor commit
export extern "sl previous(prev)" [
    --newest                                   # Pick newest parent on merge
    --bottom                                   # Jump to lowest draft ancestor
    --bookmark                                 # Stop at first ancestor with bookmark
    --no-activate-bookmark                     # Do not activate bookmark at target
    --clean(-C)                                # Discard uncommitted changes
    --check(-c)                                # Require clean working copy
    --merge(-m)                                # Carry local changes onto parent
    steps?: int                                # Number of commits to step back
]

# Pull commits and remote bookmarks from a remote repository
export extern "sl pull" [
    --update(-u)                               # Update working copy to pulled head
    --force(-f)                                # Pull even if repository is unrelated
    --rev(-r)*: string                         # Specific remote commit or ref to pull
    --bookmark(-B)*: string                    # Remote bookmark to pull
    --dest(-d): sl-revset                      # Rebase current stack onto destination
    --rebase                                   # Rebase local commits onto pulled head
    source?: string@sl-paths                   # Remote repository alias or URL
]

# Push commits to a remote repository
export extern "sl push" [
    --force(-f)                                # Force non-fast-forward remote update
    --rev(-r)*: sl-revset                      # Commit to push
    --bookmark(-B)*: string@sl-bookmarks       # Bookmark to push
    --to: string                               # Remote bookmark or branch destination
    --create                                   # Create new remote bookmark if absent
    --delete: string                           # Delete named remote bookmark
    --allow-anon                               # Allow pushing anonymous head
    --non-forward-move                         # Allow moving remote bookmark non-linearly
    --pushvars*: [key: string "=" val: text]   # Server hook variable KEY=VALUE
    --publish                                  # Mark pushed commits as public
    --dry-run(-n)                              # Simulate push without updating server
    dest?: string@sl-paths                     # Remote repository alias or URL
]

# Collect diagnostic logs for troubleshooting
export extern "sl rage" [
    --preview(-p)                              # Print diagnostics without uploading
]

# Move commits from one base commit to another
@at-most-one [--source --base --rev]
@at-most-one [--continue --abort --quit]
export extern "sl rebase" [
    --source(-s): sl-revset                    # Rebase commit and all its descendants
    --base(-b): sl-revset                      # Rebase branch containing commit
    --rev(-r)*: sl-revset                      # Rebase strictly these revisions
    --dest(-d)*: sl-revset                     # Destination commit(s) to rebase onto
    --collapse                                 # Fold rebased commits into one
    --message(-m): string                      # Commit message for collapsed commit
    --edit(-e)                                 # Open editor on commit messages
    --logfile(-l): path                        # Read collapse message from file
    --keep(-k)                                 # Keep original source commits
    --tool(-t): string                         # Specify merge tool
    --continue(-c)                             # Continue an interrupted rebase
    --abort(-a)                                # Abort an interrupted rebase
    --quit                                     # Stop rebase keeping completed steps
    --noconflict                               # Cancel if any conflict arises
    --restack                                  # Rebase orphaned stack descendants
    --template(-T): string                     # Display using custom template
]

# Interactively select hunks to commit
export extern "sl record" [
    --addremove(-A)                            # Mark new/missing files before record
    --amend                                    # Amend working copy parent interactively
    --secret(-s)                               # Commit in secret phase
    --edit(-e)                                 # Open editor on commit message
    ...sl-commit-flags
    ...sl-diff-ws-flags
    ...sl-walk-flags
    --
    ...files: string@sl-changed-files
]

# Roll back an interrupted repository transaction
export extern "sl recover" []

# Re-apply the most recently undone operation
export extern "sl redo" [
    --preview(-p)                              # Show smartlog preview of redo target
]

# Delete specified tracked files on next commit
export extern "sl remove(rm)" [
    --mark                                     # Record deletion of already removed files
    --after(-A)                                # Alias of --mark for missing files
    --force(-f)                                # Forget added and delete modified files
    ...sl-walk-flags
    --
    ...files: string@sl-tracked-files
]

# Rename tracked files (equivalent to copy + remove)
export extern "sl rename(move mv)" [
    --mark(--after -A)                         # Record rename that already happened
    --amend                                    # Amend current commit with rename
    --force(-f)                                # Overwrite existing tracked destination
    --dry-run(-n)                              # Preview renames without modifying files
    ...sl-walk-flags
    --
    ...paths: path
]

# Move active bookmark and working copy parent to revision
export extern "sl reset" [
    --clean(-C)                                # Wipe working copy changes on reset
    --keep(-k)                                 # Keep old commits visible after reset
    --rev(-r): sl-revset                       # Target revision to reset to
    rev?: sl-revset                            # Target revision to reset to
]

# Redo merges or manage conflict resolution state of files
@at-most-one [--list --mark --unmark]
export extern "sl resolve" [
    --all(-a)                                  # Select all unresolved files
    --list(-l)                                 # List merge state of conflicted files
    --mark(-m)                                 # Mark files as resolved
    --unmark(-u)                               # Mark files as unresolved
    --no-status(-n)                            # Omit status letter prefix
    --root-relative                            # Print paths relative to repository root
    --tool(-t): string                         # Merge tool to re-run
    --template(-T): string                     # Display using custom template
    ...sl-walk-flags
    --
    ...files: string@sl-changed-files
]

# Rebase orphaned stack descendants onto rewritten predecessors
export extern "sl restack" [
    --rev(-r)*: sl-revset                      # Revisions to restack
    --tool(-t): string                         # Specify merge tool
]

# Restore working copy files from a revision (alias of revert)
export extern "sl restore" [
    --all(-a)                                  # Restore all modified files
    --rev(-r): sl-revset                       # Revision to restore files from
    --no-backup(-C)                            # Do not write .orig backup files
    --interactive(-i)                          # Interactively select hunks to restore
    --dry-run(-n)                              # Preview actions without modifying files
    ...sl-walk-flags
    --
    ...files: path
]

# Restore files in working directory to match a commit
export extern "sl revert" [
    --all(-a)                                  # Revert all uncommitted changes
    --date(-d): string                         # Revert to tipmost commit matching date
    --rev(-r): sl-revset                       # Revision to revert files to
    --no-backup(-C)                            # Do not save .orig backup files
    --interactive(-i)                          # Interactively choose changes to revert
    --dry-run(-n)                              # Preview actions without modifying files
    ...sl-walk-flags
    --
    ...files: string@sl-changed-files
]

# Roll back the last transaction (deprecated; prefer undo)
export extern "sl rollback" [
    --dry-run(-n)                              # Check rollback without executing
    --force(-f)                                # Ignore safety checks
]

# Print the root directory of the current repository
export extern "sl root" [
    --shared                                   # Print shared source repository root
    --dotdir                                   # Print internal metadata directory (.sl)
]

# Start a stand-alone Sapling wire/HTTP server
export extern "sl serve" [
    --accesslog(-A): path                      # File to write HTTP access log
    --daemon(-d)                               # Run server in background
    --errorlog(-E): path                       # File to write error log
    --port(-p): int                            # TCP port to listen on
    --address(-a): string                      # Interface address to bind
    --prefix: string                           # URL path prefix to serve under
    --name(-n): string                         # Repository display name
    --pid-file: path                           # Write server PID to file
    --port-file: path                          # Write bound port number to file
    --stdio                                    # Run wire protocol over stdio
    --cmdserver: string                        # Run command server mode
    --templates(-t): directory                 # Web template directory
    --style: string                            # Web template style name
    --ipv6(-6)                                 # Listen on IPv6 in addition to IPv4
    --certificate: path                        # TLS server certificate file
]

# Create a new working copy sharing storage with another repo
export extern "sl share" [
    --noupdate(-U)                             # Do not populate working copy
    --bookmarks(-B)                            # Share bookmarks with source repo
    --relative                                 # Store relative path to shared store
    source: directory                          # Source repository directory
    dest?: directory                           # Destination directory
]

# Save pending working copy changes aside and clean checkout
@at-most-one [--cleanup --delete --list --patch]
export extern "sl shelve" [
    --addremove(-A)                            # Include new and missing files
    --unknown(-u)                              # Include untracked files in shelf
    --cleanup                                  # Delete all shelved changes
    --date: string                             # Record explicit commit date on shelf
    --delete(-d)                               # Delete named shelved change(s)
    --edit(-e)                                 # Open editor on shelf description
    --list(-l)                                 # List existing shelves
    --message(-m): string                      # Description for new shelf
    --name(-n): string                         # Explicit name for new shelf
    --patch(-p)                                # Display diff of named shelves
    --interactive(-i)                          # Interactively select hunks to shelve
    --stat                                     # Show diffstat for named shelves
    ...sl-walk-flags
    --
    ...args: string
]

# Show commit header and diff in detail
export extern "sl show" [
    --nodates                                  # Omit dates from diff headers
    --noprefix                                 # Omit a/ and b/ filename prefixes
    --stat                                     # Show diffstat summary
    --git(-g)                                  # Use git extended diff format
    --unified(-U): int                         # Number of context lines
    --rev(-r)*: sl-revset                      # Revision to display
    --mutation(-t)                             # Diff against mutation predecessor
    --style: string                            # Display using named template style
    --template(-T): string                     # Display using custom template
    ...sl-diff-ws-flags
    ...sl-walk-flags
    rev?: sl-revset                            # Revision to display
    ...files: path
]

# Show a graph of commits relevant to you
@requires [--show-missing] [--mutation]
export extern "sl smartlog(sl slog)" [
    --master: string@sl-bookmarks              # Override main/trunk bookmark name
    --rev(-r)*: sl-revset                      # Show specified revisions or range
    --all                                      # Do not hide old local draft stacks
    --commit-info                              # Include changed-file summary on `.`
    --interactive(-i)                          # Launch terminal interactive smartlog
    --mutation(-t)                             # Display mutation graph
    --show-missing                             # Include missing predecessors
    ...sl-log-flags
    rev?: sl-revset                            # Optional target revset
]

# Create and restore remote working-copy snapshots
export extern "sl snapshot" []

# Upload a new working-copy snapshot
export extern "sl snapshot create(createremote)" [
    --lifetime(-L): string                     # Retention duration (e.g. 90d, 6h)
    --labels: list<string>                     # Comma-separated snapshot labels
    --max-file-count: int                      # Maximum allowed file count
    --template(-T): string                     # Display using custom template
    ...sl-walk-flags
]

# Restore working copy to a snapshot ID
export extern "sl snapshot update(restore checkout co up goto)" [
    --clean(-C)                                # Discard uncommitted and untracked files
    id: string                                 # Snapshot identifier
]

# Display metadata and changes of a snapshot
export extern "sl snapshot show(info)" [
    --json                                     # Output machine-readable JSON
    --stat                                     # Output diffstat summary
    id: string                                 # Snapshot identifier
]

# List recent snapshots
export extern "sl snapshot list" [
    --limit(-l): int                           # Maximum snapshots to list
    --since(-s): string                        # Filter snapshots created since date
    --template(-T): string                     # Display using custom template
]

# Print the latest snapshot created from this checkout
export extern "sl snapshot latest" [
    --template(-T): string                     # Display using custom template
]

# Attach labels to an existing snapshot
export extern "sl snapshot add-labels" [
    --labels: list<string>                     # Comma-separated labels to add
    id: string                                 # Snapshot identifier
]

# Remove labels from an existing snapshot
@at-most-one [--labels --all]
export extern "sl snapshot remove-labels" [
    --labels: list<string>                     # Comma-separated labels to remove
    --all                                      # Remove all labels from snapshot
    id: string                                 # Snapshot identifier
]

# Manage sparse checkout profiles and path rules
export extern "sl sparse" [
    --force(-f)                                # Allow rule updates with dirty checkout
    --template(-T): string                     # Display using custom template
]

# Show currently active sparse profiles and rules
export extern "sl sparse show" [
    --template(-T): string                     # Display using custom template
]

# List available sparse profiles in repository
export extern "sl sparse list" [
    --rev(-r): sl-revset                       # Inspect profiles at revision
    --with-field*: string                      # Require metadata field on profile
    --without-field*: string                   # Exclude profiles with metadata field
    --template(-T): string                     # Display using custom template
]

# Explain why files or profiles are included in sparse checkout
export extern "sl sparse explain" [
    --rev(-r): sl-revset                       # Evaluate against specified revision
    --template(-T): string                     # Display using custom template
    ...profiles: string
]

# List files matched by a sparse profile
export extern "sl sparse files" [
    --rev(-r): sl-revset                       # Inspect files at revision
    --template(-T): string                     # Display using custom template
    profile: string                            # Sparse profile path
    ...files: path
]

# Enable sparse profiles
export extern "sl sparse enable(enableprofile)" [
    --force(-f)                                # Allow changing rules with local edits
    ...profiles: path
]

# Disable sparse profiles
export extern "sl sparse disable(disableprofile)" [
    --force(-f)                                # Allow changing rules with local edits
    ...profiles: path
]

# Replace active sparse profiles with given set
export extern "sl sparse switch(switchprofile)" [
    --force(-f)                                # Allow changing rules with local edits
    ...profiles: path
]

# Add explicit include rules to sparse checkout
export extern "sl sparse include" [
    --force(-f)                                # Allow changing rules with local edits
    ...rules: path
]

# Remove explicit include rules from sparse checkout
export extern "sl sparse uninclude" [
    --force(-f)                                # Allow changing rules with local edits
    ...rules: path
]

# Add explicit exclude rules to sparse checkout
export extern "sl sparse exclude" [
    --force(-f)                                # Allow changing rules with local edits
    ...rules: path
]

# Remove explicit exclude rules from sparse checkout
export extern "sl sparse unexclude" [
    --force(-f)                                # Allow changing rules with local edits
    ...rules: path
]

# Clear all ad-hoc sparse include/exclude rules
export extern "sl sparse clear" [
    --force(-f)                                # Allow changing rules with local edits
]

# Re-apply sparse profile rules to working copy
export extern "sl sparse refresh" [
    --force(-f)                                # Allow refreshing with local edits
]

# Reset sparse configuration completely
export extern "sl sparse reset" [
    --force(-f)                                # Allow resetting with local edits
]

# Include current working directory in sparse profile
export extern "sl sparse cwd" []

# Split a commit into multiple smaller commits
export extern "sl split(spl)" [
    --rev(-r)*: sl-revset                      # Commit to split
    --no-rebase                                # Do not rebase descendants after split
    --dry-run                                  # Preview split parts without rewriting
    --plan: path                               # Read split specification from JSON file
    ...sl-commit-flags
    rev?: sl-revset                            # Commit to split
    ...files: path
]

# Show changed files in the working directory
export extern "sl status(st)" [
    --all(-A)                                  # Show status of all files
    --modified(-m)                             # Show only modified files
    --added(-a)                                # Show only added files
    --removed(-r)                              # Show only removed files
    --deleted(-d)                              # Show only missing tracked files
    --clean(-c)                                # Show only unmodified files
    --unknown(-u)                              # Show only untracked files
    --ignored(-i)                              # Show only ignored files
    --no-status(-n)                            # Hide status prefix column
    --terse(-t): string                        # Collapse clean/untracked directories
    --copies(-C)                               # Show origin of copied files
    --print0(-0)                               # Terminate filenames with NUL
    --rev*: sl-revset                          # Compare against given revision(s)
    --change: sl-revset                        # Show files changed in given revision
    --root-relative                            # Show paths relative to repository root
    --template(-T): string                     # Display using custom template
    ...sl-walk-flags
    --
    ...files: path
]

# Subtree directory branching and merging operations
export extern "sl subtree" []

# Copy a directory subtree to a new path
export extern "sl subtree copy" [
    --rev(-r): sl-revset                       # Source revision to copy from
    --from-path*: path                         # Source subtree directory
    --to-path*: path                           # Destination subtree directory
    --force(-f)                                # Overwrite existing destination path
    ...sl-commit-flags
]

# Graft commits across directory subtrees
export extern "sl subtree graft" [
    --rev(-r)*: sl-revset                      # Revisions to graft across subtrees
    --from-path*: path                         # Source subtree directory
    --to-path*: path                           # Destination subtree directory
    --tool(-t): string                         # Specify merge tool
    --dry-run(-n)                              # Preview subtree graft
    ...sl-commit-flags
]

# Merge changes between two directory subtrees
export extern "sl subtree merge" [
    --rev(-r): sl-revset                       # Source revision for subtree merge
    --from-path*: path                         # Source subtree directory
    --to-path*: path                           # Destination subtree directory
    --tool(-t): string                         # Specify merge tool
]

# Diff two directory subtrees
export extern "sl subtree diff" [
    --rev(-r)*: sl-revset                      # Revisions to compare
    --from-path*: path                         # Source subtree directory
    --to-path*: path                           # Destination subtree directory
    ...sl-diff-flags
    ...sl-walk-flags
]

# Summarize working directory parent and status
export extern "sl summary(sum)" [
    --remote                                   # Check remote for incoming/outgoing
]

# Add or remove a repository tag
export extern "sl tag" [
    --force(-f)                                # Replace existing tag
    --local(-l)                                # Store tag in local .sl/localtags
    --rev(-r): sl-revset                       # Revision to tag
    --remove                                   # Remove named tag(s)
    --edit(-e)                                 # Open editor on tag commit message
    ...sl-commit-flags
    ...names: string@sl-tags
]

# List repository tags
export extern "sl tags" [
    --template(-T): string                     # Display using custom template
]

# Show the tip revision
export extern "sl tip" [
    --patch(-p)                                # Show commit diff
    --git(-g)                                  # Use git extended diff format
    --style: string                            # Display using named template style
    --template(-T): string                     # Display using custom template
]

# Undo the most recent amend on the current commit
export extern "sl unamend(una)" []

# Apply one or more bundle files to the repository
export extern "sl unbundle" [
    --update(-u)                               # Update working copy to new head
    ...files: path
]

# Uncommit part or all of the current commit back to working copy
export extern "sl uncommit(unc)" [
    --keep                                     # Leave empty commit instead of pruning
    --interactive(-i)                          # Interactively select changes to uncommit
    --dry-run(-n)                              # Preview changes that would be uncommitted
    ...sl-walk-flags
    --
    ...files: path
]

# Unmark files recorded as copied for the next commit
export extern "sl uncopy" [
    --dry-run(-n)                              # Preview without modifying copy state
    ...sl-walk-flags
    --
    ...files: string@sl-changed-files
]

# Undo the last local Sapling command
export extern "sl undo" [
    --absolute(-a)                             # Interpret step as absolute history index
    --branch(-b): sl-revset                    # Undo local branch movement only
    --force(-f)                                # Undo across missing history gaps
    --interactive(-i)                          # Choose target state interactively
    --keep(-k)                                 # Preserve uncommitted working copy files
    --step(-n): int                            # Number of operations to undo
    --preview(-p)                              # Show smartlog preview of undo result
]

# Unhide hidden commits and their ancestors
export extern "sl unhide" [
    --rev(-r)*: sl-revset                      # Revisions to unhide
    ...revs: sl-revset
]

# Convert a shared working copy into a standalone repository
export extern "sl unshare" []

# Restore a shelved change to the working copy
@at-most-one [--abort --continue]
export extern "sl unshelve" [
    --abort(-a)                                # Abort an interrupted unshelve
    --continue(-c)                             # Resume an interrupted unshelve
    --keep(-k)                                 # Keep shelf entry after unshelving
    --name(-n): string@sl-shelves              # Shelved change name to restore
    --tool(-t): string                         # Specify merge tool
    --date: string                             # Override temporary commit date
    shelved?: string@sl-shelves                # Shelved change name to restore
]

# Print web URL for repository files or revision
export extern "sl url" [
    --rev(-r): sl-revset                       # Revision for URL generation
    ...sl-walk-flags
    ...files: path
]

# Verify repository storage integrity
export extern "sl verify" [
    --rev(-r)*: sl-revset                      # Specific revisions to check
    --dag                                      # Perform full commit graph check
]

# Output Sapling version and build details
export extern "sl version(vers)" [
    --template(-T): string                     # Display using custom template
]

# Launch Interactive Smartlog (ISL) web interface
@requires [--cert] [--key]
@requires [--key] [--cert]
export extern "sl web(isl)" [
    --port(-p): int                            # Local TCP port for ISL server
    --json                                     # Output connection details as JSON
    --[no-]open                                # Open ISL automatically in browser
    --foreground(-f)                           # Run server in foreground
    --kill                                     # Stop running ISL server process
    --force                                    # Restart any running ISL server
    --platform: string@$sl_isl_platforms       # Host platform embedding mode
    --app                                      # Open in standalone app mode
    --browser: string                          # Browser command to launch
    --dev                                      # Use development frontend bundle
    --session: string                          # Session identifier for analytics
    --bind: string                             # Hostname or IP address to bind
    --cert: path                               # TLS certificate file (requires --key)
    --key: path                                # TLS private key file (requires --cert)
    --persist                                  # Keep server running after disconnect
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
