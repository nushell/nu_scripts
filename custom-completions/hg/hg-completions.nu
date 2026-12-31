# Completions for Mercurial 7.2 (`hg`), modeled in Nushell's completion language.

def --wrapped hg-lines [...args: string]: nothing -> list<string> {
    try {
        let out = ^hg ...$args --color never --pager never | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

const hg_colors = {
    boolean: "Use simple ANSI color toggles"
    always: "Always colorize output"
    auto: "Colorize when writing to a terminal"
    never: "Never colorize output"
    debug: "Print color label names inline"
}

const hg_pagers = {
    boolean: "Boolean toggle for pagination"
    always: "Always paginate output"
    auto: "Paginate when writing to a terminal"
    never: "Never paginate output"
}

const hg_encoding_modes = {
    strict: "Raise error on unencodable bytes"
    replace: "Replace unencodable bytes"
    ignore: "Drop unencodable bytes"
}

const hg_archive_types = {
    files: "Directory of uncompressed files"
    tar: "Uncompressed tar archive"
    tbz2: "Tar archive compressed with bzip2"
    tgz: "Tar archive compressed with gzip"
    uzip: "Uncompressed zip archive"
    zip: "Zip archive compressed with deflate"
}

const hg_bundle_types = {
    none: "Uncompressed bundle (v2)"
    bzip2: "Bundle compressed with bzip2"
    gzip: "Bundle compressed with gzip"
    zstd: "Bundle compressed with zstd"
    "none-v1": "Uncompressed legacy v1 bundle"
    "bzip2-v1": "Legacy v1 bzip2 bundle"
    "gzip-v1": "Legacy v1 gzip bundle"
}

const hg_convert_scm_types = {
    hg: "Mercurial repository"
    git: "Git repository"
    svn: "Subversion repository or dump"
    cvs: "CVS repository"
    bzr: "Bazaar repository"
    darcs: "Darcs repository"
    mtn: "Monotone repository"
    gnuarch: "GNU Arch repository"
    p4: "Perforce depot view"
    subversion: "Subversion repository"
}

const hg_revset_functions = {
    adds: "Changesets that add matching file"
    all: "All visible changesets"
    ancestor: "Greatest common ancestor of changesets"
    ancestors: "Changesets and all their ancestors"
    author: "Changesets matching author name or email"
    bisect: "Changesets matching bisect state"
    bookmark: "Changeset pointed to by bookmark"
    branch: "Changesets belonging to named branch"
    branchpoint: "Changesets with more than one child"
    bundle: "Changesets stored in bundle file"
    children: "Direct child changesets"
    closed: "Changesets that close a branch"
    commonancestors: "All common ancestors of changesets"
    contains: "Changesets with files matching content"
    converted: "Changesets imported by hg convert"
    date: "Changesets within date specification"
    desc: "Changesets matching commit description"
    descendants: "Changesets and all their descendants"
    destination: "Changesets created by graft or rebase"
    divergent: "Content-divergent changesets"
    draft: "Changesets in draft phase"
    extinct: "Obsolete changesets with obsolete descendants"
    extra: "Changesets matching extra metadata key"
    file: "Changesets affecting files matching pattern"
    filelog: "Changesets modifying given file"
    first: "First changeset in set"
    follow: "History following renames from working copy"
    grep: "Changesets whose description matches regex"
    head: "Named branch head changesets"
    heads: "Changesets in set with no child in set"
    hidden: "Hidden changesets"
    keyword: "Changesets matching description, user, or files"
    last: "Last changeset in set"
    limit: "First N changesets of set"
    matching: "Changesets matching metadata fields of rev"
    max: "Changeset with highest revision number"
    merge: "Merge changesets"
    min: "Changeset with lowest revision number"
    modifies: "Changesets modifying matching files"
    named: "Changesets in given namespace"
    obsolete: "Obsolete changesets"
    only: "Ancestors of first set not in second"
    origin: "Source changesets of grafts or transplants"
    outgoing: "Changesets not present in destination repo"
    p1: "First parent of changesets"
    p2: "Second parent of changesets"
    parents: "All direct parents of changesets"
    phase: "Changesets in named phase"
    precursors: "Immediate precursors of changesets"
    present: "Set if valid, or empty when missing"
    public: "Changesets in public phase"
     remote: "Changeset matching remote bookmark/branch"
    removes: "Changesets removing matching files"
    rev: "Changeset with numeric revision number"
    reverse: "Reverse order of changeset set"
    roots: "Changesets in set with no parent in set"
    secret: "Changesets in secret phase"
    sort: "Sort changesets by key"
    stack: "Changesets in current topic or draft stack"
    subrepo: "Changesets modifying matching subrepository"
    successors: "All successors of changesets"
    tag: "Changeset with named tag (or all tagged)"
    tagged: "All tagged changesets"
     unstable: "Orphan/phase-divergent/content-divergent revs"
    user: "Changesets authored by matching user"
    wdir: "Working directory uncommitted pseudo-revision"
}

# Bookmarks in the repository
@refresh 15sec --watch [.hg/bookmarks .hg/store]
def hg-bookmarks []: nothing -> table<value: string, description: string> {
    hg-lines bookmarks -T "{bookmark}\t{node|short}\n"
    | parse "{value}\t{description}"
}

# Named branches in the repository
@refresh 30sec --watch [.hg/cache/branch2-served .hg/store]
def hg-branches []: nothing -> table<value: string, description: string> {
    hg-lines branches -T "{branch}\t{node|short}\n"
    | parse "{value}\t{description}"
}

# Repository tags
@refresh 30sec --watch [.hgtags .hg/localtags .hg/store]
def hg-tags []: nothing -> table<value: string, description: string> {
    hg-lines tags -T "{tag}\t{node|short}\n"
    | parse "{value}\t{description}"
}

# Revisions: symbols, bookmarks, branches, tags, and recent changesets
@refresh 15sec --watch [.hg/dirstate .hg/bookmarks .hg/store]
def hg-revisions []: nothing -> table<value: string, description: string> {
    let symbols = [
        {value: '.', description: 'Working directory parent changeset'}
        {value: 'tip', description: 'Newest changeset in repository'}
        {value: 'null', description: 'Empty root ancestor revision'}
    ]
    let commits = hg-lines log --limit 100 -T "{node|short}\t{desc|firstline}\n"
    | parse "{value}\t{description}"
    $symbols ++ (hg-bookmarks) ++ (hg-branches) ++ (hg-tags) ++ $commits
}

# Configured remote repository paths
@refresh 30sec --watch [.hg/hgrc]
def hg-paths []: nothing -> table<value: string, description: string> {
    hg-lines paths | parse --regex '^(?<value>\S+)\s*=\s*(?<description>.*)$'
}

# Shelved changes in the repository
@refresh 15sec --watch [.hg/shelved]
def hg-shelves []: nothing -> table<value: string, description: string> {
    hg-lines shelve --list | parse --regex '^(?<value>\S+)\s+(?<description>.*)$'
}

# MQ patches in the patch queue
@refresh 15sec --watch [.hg/patches/series .hg/patches/status]
def hg-patches []: nothing -> list<string> {
    hg-lines qseries
}

# Changed files in the working copy
@refresh 10sec --watch [.hg/dirstate]
def hg-changed-files []: nothing -> table<value: string, description: string> {
    let kinds = {M: 'Modified', A: 'Added', R: 'Removed', '!': 'Missing', '?': 'Untracked', I: 'Ignored', C: 'Clean'}
    hg-lines status
    | parse --regex '^(?<code>[MAR!?IC])\s+(?<value>.+)$'
    | each {|r| {value: $r.value, description: ($kinds | get --optional $r.code | default $r.code)} }
}

# Tracked files in the working directory parent
@refresh 30sec --watch [.hg/dirstate]
def hg-tracked-files []: nothing -> list<string> {
    hg-lines files
}

# Active Mercurial configuration keys
@refresh 30sec --watch [.hg/hgrc]
def hg-config-keys []: nothing -> table<key: string, description: string> {
    let rows = hg-lines config -T "{name}\t{value}\n" | parse "{key}\t{description}"
    if ($rows | is-empty) {
        [
            [key description];
            ["ui.username" "Commit author name and email"]
            ["ui.editor" "Editor for commit messages"]
            ["ui.merge" "Merge tool for conflicts"]
            ["ui.color" "Color output mode"]
            ["ui.paginate" "Pager output mode"]
            ["paths.default" "Default remote repository URL"]
            ["extensions.rebase" "Enable rebase extension"]
            ["extensions.shelve" "Enable shelve extension"]
            ["extensions.histedit" "Enable histedit extension"]
            ["extensions.mq" "Enable Mercurial Queues extension"]
        ]
    } else {
        $rows
    }
}

# User aliases from `hg config alias`
@refresh 30sec --watch [.hg/hgrc]
def hg-aliases []: nothing -> table<name: string, expansion: string> {
    hg-lines config alias -T "{name}\t{value}\n"
    | parse "{name}\t{expansion}"
    | update name { str replace --regex '^alias\.' '' }
}

# Mercurial revset grammar
type hg-revset-atom = string@hg-revisions
                    | [string@$hg_revset_functions "(" (" ")* (hg-revset ((" ")* "," hg-revset)*)? (" ")* ")"]
                    | ["(" (" ")* hg-revset (" ")* ")"]

type hg-revset-term = [("~" | "!" | "::" | "..")? (" ")* hg-revset-atom ("^" | "-" | "+" | "~" n: int)* ((" ")* ("::" | ".." | "%") (" ")* (hg-revset-atom)?)?]

type hg-revset = [(" ")* hg-revset-term ((" ")* ("+" | "-" | "%" | "&" | "|" | "~" | "and" | "or" | "only") (" ")* hg-revset-term)* (" ")*]

# File pattern filtering options
type hg-walk-flags = (
    --include(-I)*: string                     # Include names matching pattern
    --exclude(-X)*: string                     # Exclude names matching pattern
)

# Remote SSH transport options
type hg-remote-flags = (
    --ssh(-e): string                          # Specify ssh command to use
    --remotecmd: string                        # Specify hg command to run on remote
    --insecure                                 # Do not verify server certificate
)

# Commit message and author options
type hg-commit-flags = (
    --message(-m): string                      # Use text as commit message
    --logfile(-l): path                        # Read commit message from file
    --date(-d): string                         # Record specified date as commit date
    --user(-u): string                         # Record specified user as committer
)

# Diff whitespace filtering options
type hg-diff-ws-flags = (
    --ignore-all-space(-w)                     # Ignore whitespace when comparing lines
    --ignore-space-change(-b)                  # Ignore changes in amount of whitespace
    --ignore-blank-lines(-B)                   # Ignore changes whose lines are blank
    --ignore-space-at-eol(-Z)                  # Ignore changes in whitespace at EOL
)

# Extended diff output options
type hg-diff-flags = (
    --text(-a)                                 # Treat all files as text
    --git(-g)                                  # Use git extended diff format
    --binary                                   # Generate binary diffs in git mode
    --nodates                                  # Omit dates from diff headers
    --noprefix                                 # Omit a/ and b/ filename prefixes
    --show-function(-p)                        # Show C function containing each change
    --reverse                                  # Produce a diff that undoes changes
    --unified(-U): int                         # Number of lines of context to show
    --stat                                     # Output diffstat-style summary
    --root: directory                          # Produce diffs relative to subdirectory
    ...hg-diff-ws-flags
)

# Log display options
type hg-log-flags = (
    --patch(-p)                                # Show patch for each changeset
    --git(-g)                                  # Use git extended diff format
    --limit(-l): int                           # Limit number of changes displayed
    --no-merges(-M)                            # Do not show merges
    --stat                                     # Output diffstat-style summary
    --graph(-G)                                # Show the revision DAG
    --style: string                            # Display using template map file
    --template(-T): string                     # Display with custom template
)

# Mercurial distributed SCM
@global
@prefix
@expand hg-aliases
export extern hg [
    --repository(-R): directory                # Repository root directory or bundle
    --cwd: directory@cwd                       # Change working directory
    --noninteractive(-y)                       # Do not prompt; pick first choice
    --quiet(-q)                                # Suppress informational output
    --verbose(-v)                              # Enable additional output
    --color: string@$hg_colors                 # When to colorize output
    --config*: [key: string@hg-config-keys.key "=" val: text]  # Set/override config section.name=value
    --debug                                    # Enable debugging output
    --debugger                                 # Start interactive debugger
    --encoding: string                         # Set charset encoding
    --encodingmode: string@$hg_encoding_modes  # Set charset encoding mode
    --traceback                                # Always print traceback on exception
    --time                                     # Time how long the command takes
    --profile                                  # Print command execution profile
    --version                                  # Output version information and exit
    --help(-h)                                 # Display help and exit
    --[no-]hidden                              # Consider hidden changesets
    --pager: string@$hg_pagers                 # When to paginate output
    --mq                                       # Operate on patch repository (MQ)
]

# Abort an unfinished multi-step operation
export extern "hg abort" [
    --dry-run(-n)                              # Do not perform actions, just print
]

# Intelligently integrate pending changes into ancestor commits
export extern "hg absorb" [
    --apply-changes(-a)                        # Apply changes without confirmation
    --print-changes(-p)                        # Print target changesets for hunks
    --interactive(-i)                          # Interactively select chunks to apply
    --edit-lines(-e)                           # Edit lines before committing
    --dry-run(-n)                              # Preview changes without modifying
    --template(-T): string                     # Display with template
    ...hg-walk-flags
    --
    ...files: path
]

# Add the specified files on the next commit
@example "Add files or directories to the staging area" "hg add <path_to_file>"
@example "Add all unstaged files matching a specified pattern" "hg add -I <pattern>"
@example "Add all unstaged files, excluding those that match a specified pattern" "hg add -X <pattern>"
@example "Recursively add sub-repositories" "hg add -S"
@example "Simulate adding files without performing any actions" "hg add -n"
@example "Add files to hg tracker" "hg add <file>"
@example "Add all files in <dir> to hg tracker" "hg add <dir>"
export extern "hg add" [
    --subrepos(-S)                             # Recurse into subrepositories
    --dry-run(-n)                              # Do not perform actions, just print
    ...hg-walk-flags
    --
    ...files: path
]

# Add all new files, delete all missing files
export extern "hg addremove" [
    --similarity(-s): int                      # Guess renamed files by similarity 0..100
    --subrepos(-S)                             # Recurse into subrepositories
    --dry-run(-n)                              # Do not perform actions, just print
    ...hg-walk-flags
    --
    ...files: path
]

# Amend the working copy parent with all or specified changes
export extern "hg amend" [
    --addremove(-A)                            # Mark new/missing files before commit
    --edit(-e)                                 # Invoke editor on commit message
    --interactive(-i)                          # Interactively select hunks to amend
    --close-branch                             # Mark named branch as closed
    --secret(-s)                               # Use secret phase for amended commit
    --note(-n): string                         # Store an obsmarker note
    --currentdate(-D)                          # Record current date as commit date
    --currentuser(-U)                          # Record current user as committer
    ...hg-commit-flags
    ...hg-walk-flags
    --
    ...files: string@hg-changed-files
]

# Show changeset information by line for each file
export extern "hg annotate(blame ann)" [
    --rev(-r): hg-revset                       # Annotate the specified revision
    --follow                                   # Follow copies and renames
    --no-follow                                # Do not follow copies and renames
    --text(-a)                                 # Treat all files as text
    --user(-u)                                 # List the author
    --file(-f)                                 # List the filename
    --date(-d)                                 # List the date
    --number(-n)                               # List the revision number
    --changeset(-c)                            # List the changeset hash
    --line-number(-l)                          # Show line number at first appearance
    --skip*: hg-revset                         # Revision not to display
    --template(-T): string                     # Display with template
    ...hg-diff-ws-flags
    ...hg-walk-flags
    --
    ...files: string@hg-tracked-files
]

# Create an unversioned archive of a repository revision
export extern "hg archive" [
    --no-decode                                # Do not pass files through decoders
    --prefix(-p): string                       # Directory prefix for files in archive
    --rev(-r): hg-revset                       # Revision to distribute
    --type(-t): string@$hg_archive_types       # Type of distribution to create
    --subrepos(-S)                             # Recurse into subrepositories
    ...hg-walk-flags
    destination: path                          # Destination archive path or directory
]

# Reverse effect of an earlier changeset
export extern "hg backout" [
    --merge                                    # Merge with old dirstate parent
    --commit                                   # Commit if no conflicts encountered
    --no-commit                                # Do not commit backout changes
    --parent: hg-revset                        # Parent to choose when backing out merge
    --rev(-r): hg-revset                       # Revision to back out
    --edit(-e)                                 # Invoke editor on commit message
    --tool(-t): string                         # Specify merge tool
    ...hg-commit-flags
    ...hg-walk-flags
    rev?: hg-revset                            # Revision to back out
]

# Subdivision search of changesets to isolate a bug
@at-most-one [--reset --good --bad --skip --extend]
export extern "hg bisect" [
    --reset(-r)                                # Reset bisect state
    --good(-g)                                 # Mark changeset good
    --bad(-b)                                  # Mark changeset bad
    --skip(-s)                                 # Skip testing changeset
    --extend(-e)                               # Extend the bisect range
    --command(-c): string                      # Use shell command to check state
    --noupdate(-U)                             # Do not update to target
    rev?: hg-revset                            # Changeset to mark
]

# View recent repository log events
export extern "hg blackbox" [
    --max(-l): int                             # Maximum number of events to show
]

# Create a new bookmark or list existing bookmarks
@at-most-one [--delete --rename --inactive --list]
export extern "hg bookmarks(bookmark)" [
    --force(-f)                                # Force moving existing bookmark
    --rev(-r): hg-revset                       # Revision for bookmark action
    --delete(-d)                               # Delete a given bookmark
    --rename(-m): string@hg-bookmarks          # Old bookmark name to rename
    --inactive(-i)                             # Mark a bookmark inactive
    --list(-l)                                 # List existing bookmarks
    --template(-T): string                     # Display with template
    ...names: string@hg-bookmarks              # Bookmark names
]

# Set or show the current branch name
@example "Create a new branch for the next commit" "hg branch <branch_name>"
export extern "hg branch" [
    --force(-f)                                # Set branch name even if it shadows
    --clean(-C)                                # Reset branch name to parent branch
    --rev(-r)*: hg-revset                      # Change branch of given revisions
    name?: string@hg-branches                  # Branch name
]

# List repository named branches
export extern "hg branches" [
    --active(-a)                               # Show only branches with unmerged heads
    --closed(-c)                               # Show normal and closed branches
    --rev(-r)*: hg-revset                      # Show branches of given revisions
    --template(-T): string                     # Display with template
]

# Create a bundle file containing changesets
export extern "hg bundle" [
    --exact                                    # Bundle strictly specified revisions
    --force(-f)                                # Run even when destination is unrelated
    --rev(-r)*: hg-revset                      # Changeset intended for destination
    --branch(-b)*: string@hg-branches          # Specific branch to bundle
    --base*: hg-revset                         # Base changeset assumed at destination
    --all(-a)                                  # Bundle all changesets in repository
    --type(-t): string@$hg_bundle_types        # Bundle compression type
    ...hg-remote-flags
    file: path                                 # Output bundle path
    dest?: string@hg-paths                     # Destination repository for discovery
]

# Output the current or given revision of files
export extern "hg cat" [
    --output(-o): path                         # Write output to formatted filename
    --rev(-r): hg-revset                       # Print the given revision
    --decode                                   # Apply any matching decode filter
    --template(-T): string                     # Display with template
    ...hg-walk-flags
    --
    ...files: string@hg-tracked-files
]

# Histogram of changes to the repository
export extern "hg churn" [
    --rev(-r)*: hg-revset                      # Count rate for specified revset
    --date(-d): string                         # Count rate matching date spec
    --template(-T): string                     # Template to group changesets
    --dateformat(-f): string                   # strftime-compatible date grouping
    --changesets(-c)                           # Count rate by number of changesets
    --sort(-s)                                 # Sort key by value rather than count
    --aliases: path                            # File with email alias mappings
    ...hg-walk-flags
    --
    ...files: path
]

# Make a copy of an existing repository
@example "Clone a repository to a specified directory" "hg clone <remote_repository_source> <path_to_destination>"
@example "Clone a repository to the head of a specific branch, ignoring later commits" "hg clone -b <branch> <remote_repository_source>"
@example "Clone a repository with only the `.hg` directory, without checking out files" "hg clone -U <remote_repository_source>"
@example "Clone a repository to a specific revision, tag, or branch, keeping the entire history" "hg clone -u <revision> <remote_repository_source>"
@example "Clone a repository up to a specific revision without any newer history" "hg clone -r <revision> <remote_repository_source>"
@example "Clone a remote Mercurial repository from the internet" "hg clone <https_example_com_repo>"
export extern "hg clone" [
    --noupdate(-U)                             # Clone without populating working copy
    --updaterev(-u): string                    # Revision, tag, or branch to check out
    --rev(-r)*: string                         # Include only this changeset and ancestors
    --branch(-b)*: string                      # Include only named branch and ancestors
    --pull                                     # Use pull protocol to copy metadata
    --stream                                   # Clone with minimal data processing
    ...hg-remote-flags
    source: string                             # Source repository URL or path
    dest?: directory                           # Destination directory
]

# Close the given head changesets without checking them out
export extern "hg close-head(close-heads)" [
    --rev(-r)*: hg-revset                      # Revisions to close
    --currentdate(-D)                          # Record current date as commit date
    --currentuser(-U)                          # Record current user as committer
    ...hg-commit-flags
    ...revs: hg-revset
]

# Commit the specified files or all outstanding changes
@example "Commit a specific file or directory" "hg commit <path_to_file_or_directory>"
@example "Commit with a specific message" "hg commit -m <message>"
@example "Commit all files matching a specified pattern" "hg commit -I <pattern>"
@example "Commit all files, excluding those that match a specified pattern" "hg commit -X <pattern>"
@example "Commit using the interactive mode" "hg commit -i"
@example "Commit changes to version history" "hg commit -m <message_text>"
export extern "hg commit(ci)" [
    --addremove(-A)                            # Mark new/missing files before commit
    --close-branch                             # Mark a branch head as closed
    --amend                                    # Amend the parent of working directory
    --secret(-s)                               # Use the secret phase for committing
    --draft                                    # Use the draft phase for committing
    --edit(-e)                                 # Invoke editor on commit messages
    --interactive(-i)                          # Interactively select changes to commit
    --subrepos(-S)                             # Commit across subrepositories
    ...hg-commit-flags
    ...hg-walk-flags
    --
    ...files: string@hg-changed-files
]

# Show combined config settings from all hgrc files
export extern "hg config(showconfig debugconfig)" [
    --untrusted(-u)                            # Show untrusted configuration options
    --exp-all-known                            # Show all known config options
    --edit(-e)                                 # Edit user config
    --local(-l)                                # Edit repository config
    --global(-g)                               # Edit global config
    --source                                   # Show file and line of each value
    --shared                                   # Edit shared source repository config
    --non-shared                               # Edit local non-shared config
    --template(-T): string                     # Display with template
    ...names: string@hg-config-keys.key        # Config section or section.name
]

# Resume an interrupted multi-step operation
export extern "hg continue" [
    --dry-run(-n)                              # Do not perform actions, just print
]

# Convert a foreign SCM repository into a Mercurial repository
export extern "hg convert" [
    --source-type(-s): string@$hg_convert_scm_types  # Source repository type
    --dest-type(-d): string@$hg_convert_scm_types    # Destination repository type
    --rev(-r)*: string                         # Import up to source revision
    --authormap(-A): path                      # Remap usernames using this file
    --filemap: path                            # Remap or exclude file names
    --splicemap: path                          # Splice synthesized history in
    --branchmap: path                          # Change branch names while converting
    --branchsort                               # Try to sort changesets by branches
    --datesort                                 # Try to sort changesets by date
    --sourcesort                               # Preserve source changesets order
    --closesort                                # Try to move closed revisions closer
    --full                                     # Apply filemap changes across all files
    source: string                             # Source repository path or URL
    dest?: directory                           # Destination Mercurial repository
    revmapfile?: path                          # Revision map state file
]

# Mark files as copied for the next commit
export extern "hg copy(cp)" [
    --forget                                   # Unmark destination file as copied
    --after(-A)                                # Record a copy that has already occurred
    --at-rev: hg-revset                        # Mark or unmark copies in revision
    --force(-f)                                # Forcibly copy over existing tracked file
    --dry-run(-n)                              # Do not perform actions, just print
    ...hg-walk-flags
    --
    ...paths: path
]

# Diff repository (or selected files)
@at-most-one [--change --from]
@at-most-one [--change --to]
export extern "hg diff" [
    --rev(-r)*: hg-revset                      # Revision(s) to diff
    --from: hg-revset                          # Revision to diff from
    --to: hg-revset                            # Revision to diff to
    --change(-c): hg-revset                    # Show change made by revision
    --ignore-changes-from-ancestors            # Compare only selected revision changes
    --subrepos(-S)                             # Recurse into subrepositories
    ...hg-diff-flags
    ...hg-walk-flags
    --
    ...files: path
]

# Send changesets by email as a series of patchbombs
export extern "hg email" [
    --git(-g)                                  # Use git extended diff format
    --plain                                    # Omit hg patch header
    --outgoing(-o)                             # Send changes absent from target repo
    --bundle(-b)                               # Send changes as binary bundle
    --bookmark(-B): string@hg-bookmarks        # Send changes reachable by bookmark
    --bundlename: string                       # Filename for binary bundle attachment
    --rev(-r)*: hg-revset                      # Revisions to send
    --force(-f)                                # Run even when target repo is unrelated
    --base*: hg-revset                         # Base changeset assumed at target
    --intro                                    # Send an introduction email
    --desc                                     # Include patch descriptions in intro
    --attach(-a)                               # Send patches as attachments
    --inline(-i)                               # Send patches as inline attachments
    --bcc*: string                             # Email addresses for blind carbon copy
    --cc(-c)*: string                          # Email addresses for carbon copy
    --confirm                                  # Ask for confirmation before sending
    --diffstat(-d)                             # Add diffstat output to messages
    --date: string                             # Use given date as send timestamp
    --from(-f): string                         # Email address of sender
    --test(-n)                                 # Print messages that would be sent
    --mbox(-m): path                           # Write messages to mbox file
    --reply-to*: string                        # Email addresses for Reply-To header
    --subject(-s): string                      # Subject of first message or intro
    --in-reply-to: string                      # Message identifier to reply to
    --flag*: string                            # Subject tag flag (e.g. RFC, PATCH)
    --to(-t)*: string                          # Email addresses of recipients
    ...hg-remote-flags
    dest?: string@hg-paths                     # Target repository for outgoing check
]

# Use external program to diff repository or selected files
export extern "hg extdiff" [
    --program(-p): string                      # Comparison program to run
    --option(-o)*: string                      # Pass argument to comparison program
    --rev(-r)*: hg-revset                      # Revision to compare
    --change(-c): hg-revset                    # Change made by revision
    --patch                                    # Compare patches for two revisions
    --subrepos(-S)                             # Recurse into subrepositories
    --per-file                                 # Compare each file individually
    --confirm                                  # Prompt user before each invocation
    ...hg-walk-flags
    --
    ...files: path
]

# Dump the header and diffs for one or more changesets
export extern "hg export" [
    --bookmark(-B): string@hg-bookmarks        # Export changes reachable by bookmark
    --output(-o): path                         # Print output to formatted filename
    --switch-parent                            # Diff against the second parent
    --rev(-r)*: hg-revset                      # Revisions to export
    --template(-T): string                     # Display with template
    ...hg-diff-flags
    ...revs: hg-revset
]

# Export changesets to stdout in git fast-import format
export extern "hg fastexport" [
    --rev(-r)*: hg-revset                      # Revisions to export
    --authormap(-A): path                      # Remap usernames using file
    ...revs: hg-revset
]

# Pull, update, and merge changes from a remote in one step
export extern "hg fetch" [
    --rev(-r)*: string                         # Specific revision to pull
    --edit                                     # Invoke editor on merge commit message
    --switch-parent                            # Switch parents when merging
    ...hg-commit-flags
    ...hg-remote-flags
    source?: string@hg-paths                   # Remote repository alias or URL
]

# List tracked files
export extern "hg files" [
    --rev(-r): hg-revset                       # Search repository as it is in revision
    --print0(-0)                               # End filenames with NUL
    --subrepos(-S)                             # Recurse into subrepositories
    --template(-T): string                     # Display with template
    ...hg-walk-flags
    --
    ...files: path
]

# Format modified file contents in changesets or working copy
export extern "hg fix" [
    --all                                      # Fix all non-public non-obsolete commits
    --base*: hg-revset                         # Revisions to diff against
    --rev(-r)*: hg-revset                      # Revisions to format
    --source(-s): hg-revset                    # Fix revision and all its descendants
    --working-dir(-w)                          # Fix uncommitted working directory files
    --whole                                    # Always format entire files
    ...files: path
]

# Forget the specified files on the next commit
export extern "hg forget" [
    --interactive(-i)                          # Interactively select files to forget
    --dry-run(-n)                              # Do not perform actions, just print
    ...hg-walk-flags
    --
    ...files: string@hg-tracked-files
]

# Suggest the Mercurial equivalent of a Git command
export extern "hg githelp(git)" [
    --
    ...git_args: string
]

# Show revision history alongside an ASCII revision graph
export extern "hg glog" [
    --follow(-f)                               # Follow changeset/file history
    --date(-d): string                         # Show revisions matching date spec
    --copies(-C)                               # Show copied files
    --keyword(-k)*: string                     # Case-insensitive search for text
    --rev(-r)*: hg-revset                      # Show specified revision or revset
    --removed                                  # Include revisions where files removed
    --only-merges(-m)                          # Show only merges
    --user(-u)*: string                        # Revisions committed by user
    --branch(-b)*: string@hg-branches          # Changesets within given named branch
    --prune(-P)*: hg-revset                    # Do not display revision or ancestors
    ...hg-log-flags
    ...hg-walk-flags
    --
    ...files: path
]

# Copy changes from other branches onto the current branch
@at-most-one [--continue --stop --abort]
export extern "hg graft" [
    --rev(-r)*: hg-revset                      # Revisions to graft
    --base: hg-revset                          # Base revision for graft merge
    --to: hg-revset                            # Graft onto destination in-memory
    --continue(-c)                             # Resume interrupted graft
    --stop                                     # Stop interrupted graft
    --abort                                    # Abort interrupted graft
    --edit(-e)                                 # Invoke editor on commit messages
    --log                                      # Append graft info to log message
    --no-commit                                # Do not commit grafted changes
    --force(-f)                                # Force graft of already grafted revs
    --currentdate(-D)                          # Record current date as commit date
    --currentuser(-U)                          # Record current user as committer
    --tool(-t): string                         # Specify merge tool
    --dry-run(-n)                              # Preview graft without committing
    ...hg-commit-flags
    ...revs: hg-revset
]

# Search tracked files or revision history for a pattern
export extern "hg grep" [
    --print0(-0)                               # End fields with NUL
    --all                                      # Search all revision diffs (deprecated)
    --diff                                     # Search diffs for when pattern changed
    --text(-a)                                 # Treat all files as text
    --follow(-f)                               # Follow history across copies/renames
    --ignore-case(-i)                          # Ignore case when matching
    --files-with-matches(-l)                   # Print only filenames that match
    --line-number(-n)                          # Print matching line numbers
    --rev(-r)*: hg-revset                      # Only search within revision range
    --user(-u)                                 # List the author
    --date(-d)                                 # List the date
    --template(-T): string                     # Display with template
    ...hg-walk-flags
    pattern: string                            # Regular expression pattern
    ...files: path
]

# Show branch heads
export extern "hg heads" [
    --rev(-r): hg-revset                       # Show heads descended from revision
    --topo(-t)                                 # Show topological heads only
    --active(-a)                               # Show active branch heads only
    --closed(-c)                               # Show normal and closed branch heads
    --style: string                            # Display using template map file
    --template(-T): string                     # Display with template
    ...branches: string@hg-branches
]

# Show help for a given topic or a help overview
export extern "hg help" [
    --extension(-e)                            # Show only help for extensions
    --command(-c)                              # Show only help for commands
    --keyword(-k)                              # Show topics matching keyword
    --system(-s)*: string                      # Show help for specific platform
    topic?: string                             # Command or topic name
]

# Interactively edit changeset history
@at-most-one [--continue --abort --edit-plan]
export extern "hg histedit" [
    --commands: path                           # Read history edits from file
    --continue(-c)                             # Continue an edit already in progress
    --edit-plan                                # Edit remaining actions list
    --keep(-k)                                 # Do not strip old nodes after edit
    --abort                                    # Abort an edit in progress
    --outgoing(-o)                             # Changesets not found in destination
    --force(-f)                                # Allow outgoing on unrelated repo
    --rev(-r)*: hg-revset                      # First revision to be edited
    ancestor?: hg-revset                       # Ancestor revision to edit from
]

# Identify the working directory or specified revision
export extern "hg identify(id)" [
    --rev(-r): hg-revset                       # Identify the specified revision
    --num(-n)                                  # Show local revision number
    --id(-i)                                   # Show global revision id
    --branch(-b)                               # Show branch name
    --tags(-t)                                 # Show tags
    --bookmarks(-B)                            # Show bookmarks
    --template(-T): string                     # Display with template
    ...hg-remote-flags
    source?: string                            # Repository path or URL
]

# Import an ordered set of patches
export extern "hg import(patch)" [
    --strip(-p): int                           # Directory strip count for patch
    --base(-b): directory                      # Base path for patch files
    --secret                                   # Commit imported patches in secret phase
    --edit(-e)                                 # Invoke editor on commit messages
    --force(-f)                                # Skip check for uncommitted changes
    --no-commit                                # Do not commit, just update working copy
    --bypass                                   # Apply patch without touching checkout
    --partial                                  # Commit even if some hunks fail
    --exact                                    # Apply patch to its original parent
    --prefix: directory                        # Apply patch to subdirectory
    --import-branch                            # Use any branch information in patch
    --similarity(-s): int                      # Guess renamed files by similarity 0..100
    ...hg-commit-flags
    ...patches: path
]

# Show new changesets found in source that would be pulled
export extern "hg incoming(in)" [
    --force(-f)                                # Run even if remote repo is unrelated
    --newest-first(-n)                         # Show newest record first
    --bundle: path                             # File to store downloaded bundles into
    --rev(-r)*: string                         # Remote changeset intended to be added
    --bookmarks(-B)                            # Compare bookmarks
    --branch(-b)*: string                      # Specific branch you would like to pull
    --subrepos(-S)                             # Recurse into subrepositories
    ...hg-log-flags
    ...hg-remote-flags
    source?: string@hg-paths                   # Remote repository alias or URL
]

# Create a new repository in the given directory
@example "Initialize a new repository in the specified directory" "hg init <path_to_directory>"
export extern "hg init" [
    ...hg-remote-flags
    dest?: directory                           # Destination repository path
]

# Show previous locations of bookmarks and working copy
export extern "hg journal" [
    --all                                      # Show history for all names
    --commits(-c)                              # Show commit metadata
    ...hg-log-flags
    name?: string@hg-bookmarks                 # Bookmark or '.'
]

# Locate files matching specific patterns
export extern "hg locate" [
    --rev(-r): hg-revset                       # Search repository as it is in revision
    --print0(-0)                               # End filenames with NUL
    --fullpath(-f)                             # Print complete paths from filesystem root
    ...hg-walk-flags
    ...patterns: string
]

# Show revision history of entire repository or files
@example "Display the revision history with an ASCII graph" "hg log -G"
@example "Display the revision history with file names matching a specified pattern" "hg log -I <pattern>"
@example "Display the revision history, excluding file names that match a specified pattern" "hg log -X <pattern>"
@example "Display the log information for a specific revision" "hg log -r <revision>"
@example "Display the revision history for a specific branch" "hg log -b <branch>"
@example "Display the revision history for a specific date" "hg log -d <date>"
@example "Display revisions committed by a specific user" "hg log -u <user>"
export extern "hg log(history)" [
    --follow(-f)                               # Follow changeset or file history
    --follow-first                             # Follow only first merge parent
    --date(-d): string                         # Show revisions matching date spec
    --copies(-C)                               # Show copied files
    --keyword(-k)*: string                     # Case-insensitive search for text
    --rev(-r)*: hg-revset                      # Show specified revision or revset
    --line-range(-L)*: string                  # Follow line range FILE,FROM:TO
    --removed                                  # Include revisions where files removed
    --only-merges(-m)                          # Show only merges
    --user(-u)*: string                        # Revisions committed by user
    --only-branch*: string@hg-branches         # Show changesets on branch
    --branch(-b)*: string@hg-branches          # Show changesets within named branch
    --prune(-P)*: hg-revset                    # Do not display revision or ancestors
    ...hg-log-flags
    ...hg-walk-flags
    --
    ...files: path
]

# Output the current or given revision of the project manifest
export extern "hg manifest" [
    --rev(-r): hg-revset                       # Revision to display
    --all                                      # List files from all revisions
    --template(-T): string                     # Display with template
]

# Merge another revision into working directory
@at-most-one [--preview --abort]
export extern "hg merge" [
    --force(-f)                                # Force merge with uncommitted changes
    --rev(-r): hg-revset                       # Revision to merge
    --preview(-P)                              # Review revisions to merge without merging
    --abort                                    # Abort the ongoing merge
    --tool(-t): string                         # Specify merge tool
    rev?: hg-revset                            # Revision to merge
]

# Show changesets not found in the destination
export extern "hg outgoing(out)" [
    --force(-f)                                # Run even when destination is unrelated
    --rev(-r)*: hg-revset                      # Changeset intended for destination
    --newest-first(-n)                         # Show newest record first
    --bookmarks(-B)                            # Compare bookmarks
    --branch(-b)*: string@hg-branches          # Specific branch to push
    --subrepos(-S)                             # Recurse into subrepositories
    ...hg-log-flags
    ...hg-remote-flags
    dest?: string@hg-paths                     # Destination repository alias or URL
]

# Show the parents of the working directory or revision
export extern "hg parents" [
    --rev(-r): hg-revset                       # Show parents of specified revision
    --style: string                            # Display using template map file
    --template(-T): string                     # Display with template
    file?: path                                # Show last revision file changed in
]

# Show aliases for remote repositories
export extern "hg paths" [
    --template(-T): string                     # Display with template
    name?: string@hg-paths                     # Specific remote alias
]

# Set or show the current phase name
@at-most-one [--public --draft --secret]
export extern "hg phase" [
    --public(-p)                               # Set changeset phase to public
    --draft(-d)                                # Set changeset phase to draft
    --secret(-s)                               # Set changeset phase to secret
    --force(-f)                                # Allow moving phase boundary backward
    --rev(-r)*: hg-revset                      # Target revisions
    ...revs: hg-revset
]

# Pull changes from the specified source
@example "Pull from a specified source repository" "hg pull <path_to_source_repository>"
@example "Update the local repository to the head of the remote" "hg pull -u"
@example "Pull changes even when the remote repository is unrelated" "hg pull -f"
@example "Specify a specific revision changeset to pull up to" "hg pull -r <revision>"
@example "Specify a specific branch to pull" "hg pull -b <branch>"
@example "Specify a specific bookmark to pull" "hg pull -B <bookmark>"
@example "Rebase local commits to disambiguate with remote repository" "hg pull --rebase"
export extern "hg pull" [
    --update(-u)                               # Update to new branch head if pulled
    --force(-f)                                # Run even when remote repo is unrelated
    --confirm                                  # Confirm pull before applying changes
    --rev(-r)*: string                         # Remote changeset intended to be added
    --bookmark(-B)*: string                    # Bookmark to pull
    --branch(-b)*: string                      # Specific branch to pull
    --rebase                                   # Rebase local changesets onto pulled head
    ...hg-remote-flags
    source?: string@hg-paths                   # Remote repository alias or URL
]

# Delete files not known to Mercurial
export extern "hg purge(clean)" [
    --abort-on-err(-a)                         # Abort if an error occurs
    --all                                      # Purge ignored files too
    --ignored(-i)                              # Purge only ignored files
    --dirs                                     # Purge empty directories
    --files                                    # Purge untracked files
    --print(-p)                                # Print filenames instead of deleting
    --print0(-0)                               # End filenames with NUL
    --confirm                                  # Confirm before deleting files
    ...hg-walk-flags
    --
    ...dirs: path
]

# Push changes to the specified destination
@example "Push changes to a specified remote repository" "hg push <path_to_destination_repository>"
@example "Push a new branch if it does not exist (disabled by default)" "hg push --new-branch"
@example "Specify a specific revision changeset to push" "hg push -r <revision>"
@example "Specify a specific branch to push" "hg push -b <branch>"
@example "Specify a specific bookmark to push" "hg push -B <bookmark>"
export extern "hg push" [
    --force(-f)                                # Force push across multiple heads
    --rev(-r)*: hg-revset                      # Changeset to include in push
    --bookmark(-B)*: string@hg-bookmarks       # Bookmark to push
    --all-bookmarks                            # Push all local bookmarks
    --branch(-b)*: string@hg-branches          # Specific branch to push
    --new-branch                               # Allow pushing a new named branch
    --publish                                  # Push commits as public
    --pushvars*: [key: string "=" val: text]   # Variables sent to remote hooks
    ...hg-remote-flags
    dest?: string@hg-paths                     # Destination repository alias or URL
]

# Print the patches already applied (MQ)
export extern "hg qapplied" [
    --last(-1)                                 # Show only the preceding applied patch
    --summary(-s)                              # Print first line of patch header
    patch?: string@hg-patches                  # List up to target patch
]

# Clone main and patch repository at same time (MQ)
export extern "hg qclone" [
    --pull                                     # Use pull protocol to copy metadata
    --noupdate(-U)                             # Do not update working directories
    --uncompressed                             # Use uncompressed transfer
    --patches(-p): string                      # Location of source patch repository
    ...hg-remote-flags
    source: string                             # Source repository
    dest?: directory                           # Destination directory
]

# Commit changes in the queue repository (MQ)
export extern "hg qcommit(qci)" [
    --addremove(-A)                            # Mark new/missing patch files
    --edit(-e)                                 # Invoke editor on commit message
    ...hg-commit-flags
    ...files: path
]

# Remove patches from queue (MQ)
export extern "hg qdelete(qremove qrm)" [
    --keep(-k)                                 # Keep patch file on disk
    --rev(-r)*: hg-revset                      # Stop managing revision
    ...patches: string@hg-patches
]

# Diff of the current patch and subsequent modifications (MQ)
export extern "hg qdiff" [
    ...hg-diff-flags
    ...hg-walk-flags
    --
    ...files: path
]

# Move applied patches into repository history (MQ)
export extern "hg qfinish" [
    --applied(-a)                              # Finish all applied changesets
    ...revs: hg-revset
]

# Fold the named patches into the current patch (MQ)
export extern "hg qfold" [
    --edit(-e)                                 # Invoke editor on combined message
    --keep(-k)                                 # Keep folded patch files
    --message(-m): string                      # Set combined patch description
    --logfile(-l): path                        # Read patch description from file
    ...patches: string@hg-patches
]

# Push or pop patches until named patch is at top of stack (MQ)
export extern "hg qgoto" [
    --keep-changes                             # Tolerate non-conflicting local changes
    --force(-f)                                # Overwrite any local changes
    --no-backup                                # Do not save backup copies of files
    patch: string@hg-patches                   # Target patch name
]

# Set or print guards for a patch (MQ)
export extern "hg qguard" [
    --list(-l)                                 # List all patches and guards
    --none(-n)                                 # Drop all guards
    patch?: string@hg-patches                  # Target patch name
    ...guards: string
]

# Print the header of the topmost or specified patch (MQ)
export extern "hg qheader" [
    patch?: string@hg-patches                  # Patch name
]

# Import third-party patches into queue (MQ)
export extern "hg qimport" [
    --existing(-e)                             # Import file already in patch directory
    --name(-n): string                         # Name of imported patch file
    --force(-f)                                # Overwrite existing patch files
    --rev(-r)*: hg-revset                      # Place existing revisions under MQ
    --git(-g)                                  # Use git extended diff format
    --push(-P)                                 # qpush immediately after import
    ...files: path
]

# Initialize a new queue repository (MQ)
export extern "hg qinit" [
    --create-repo(-c)                          # Create versioned queue repository
]

# Create a new patch (MQ)
export extern "hg qnew" [
    --edit(-e)                                 # Invoke editor on commit message
    --force(-f)                                # Import uncommitted changes
    --git(-g)                                  # Use git extended diff format
    --currentuser(-U)                          # Add From header with current user
    --user(-u): string                         # Add From header with specified user
    --currentdate(-D)                          # Add Date header with current date
    --date(-d): string                         # Add Date header with specified date
    --interactive(-i)                          # Interactively record new patch
    --message(-m): string                      # Use text as commit message
    --logfile(-l): path                        # Read commit message from file
    ...hg-walk-flags
    patch: string                              # New patch name
    ...files: path
]

# Print the name of the next pushable patch (MQ)
export extern "hg qnext" [
    --summary(-s)                              # Print first line of patch header
]

# Pop the current patch off the stack (MQ)
export extern "hg qpop" [
    --all(-a)                                  # Pop all applied patches
    --name(-n): string                         # Queue name to pop
    --keep-changes                             # Tolerate non-conflicting local changes
    --force(-f)                                # Forget local changes to patched files
    --no-backup                                # Do not save backup copies of files
    patch?: string@hg-patches                  # Pop down to target patch
]

# Print the name of the preceding applied patch (MQ)
export extern "hg qprev" [
    --summary(-s)                              # Print first line of patch header
]

# Push the next patch onto the stack (MQ)
export extern "hg qpush" [
    --keep-changes                             # Tolerate non-conflicting local changes
    --force(-f)                                # Apply on top of local changes
    --exact(-e)                                # Apply target patch to recorded parent
    --list(-l)                                 # List patch name in commit text
    --all(-a)                                  # Apply all patches
    --merge(-m)                                # Merge from another patch queue
    --name(-n): string                         # Merge queue name
    --move                                     # Reorder patch series and apply target
    --no-backup                                # Do not save backup copies of files
    patch?: string@hg-patches                  # Push up to target patch
]

# Manage multiple patch queues (MQ)
@at-most-one [--list --active --create --rename --delete --purge]
export extern "hg qqueue" [
    --list(-l)                                 # List all available queues
    --active                                   # Print name of active queue
    --create(-c)                               # Create new patch queue
    --rename                                   # Rename active patch queue
    --delete                                   # Delete reference to queue
    --purge                                    # Delete queue and remove patch directory
    queue?: string                             # Patch queue name
]

# Interactively record a new patch (MQ)
export extern "hg qrecord" [
    --edit(-e)                                 # Invoke editor on commit message
    --git(-g)                                  # Use git extended diff format
    --currentuser(-U)                          # Add From header with current user
    --currentdate(-D)                          # Add Date header with current date
    ...hg-commit-flags
    ...hg-diff-ws-flags
    ...hg-walk-flags
    patch: string                              # New patch name
    ...files: path
]

# Update the current patch (MQ)
export extern "hg qrefresh" [
    --edit(-e)                                 # Invoke editor on commit message
    --git(-g)                                  # Use git extended diff format
    --short(-s)                                # Refresh only files already in patch
    --currentuser(-U)                          # Update author field with current user
    --currentdate(-D)                          # Update date field with current date
    --interactive(-i)                          # Interactively select hunks to refresh
    ...hg-commit-flags
    ...hg-walk-flags
    --
    ...files: path
]

# Rename a patch (MQ)
export extern "hg qrename(qmv)" [
    patch1: string@hg-patches                  # Existing patch name
    patch2?: string                            # New patch name or directory
]

# Restore the queue state saved by a revision (MQ)
export extern "hg qrestore" [
    --delete(-d)                               # Delete save entry
    --update(-u)                               # Update queue working directory
    rev: hg-revset                             # Saved queue state revision
]

# Save current patch queue state (MQ)
export extern "hg qsave" [
    --copy(-c)                                 # Copy patch directory
    --name(-n): string                         # Copy directory name
    --empty(-e)                                # Clear queue status file
    --force(-f)                                # Force copy
    --message(-m): string                      # Commit message
    --logfile(-l): path                        # Read commit message from file
]

# Set or print guarded patches to push (MQ)
export extern "hg qselect" [
    --none(-n)                                 # Disable all guards
    --series(-s)                               # List all guards in series file
    --pop                                      # Pop to before first guarded applied patch
    --reapply                                  # Pop, then reapply patches
    ...guards: string
]

# Print the entire series file (MQ)
export extern "hg qseries" [
    --missing(-m)                              # Print patches not in series
    --summary(-s)                              # Print first line of patch header
]

# Print the name of the current patch (MQ)
export extern "hg qtop" [
    --summary(-s)                              # Print first line of patch header
]

# Print the patches not yet applied (MQ)
export extern "hg qunapplied" [
    --first(-1)                                # Show only the first unapplied patch
    --summary(-s)                              # Print first line of patch header
    patch?: string@hg-patches                  # Start from named patch
]

# Move changeset (and descendants) to a different branch
@at-most-one [--source --base --rev]
@at-most-one [--continue --abort --stop]
export extern "hg rebase" [
    --source(-s)*: hg-revset                   # Rebase specified changesets & descendants
    --base(-b)*: hg-revset                     # Rebase from branching point of changeset
    --rev(-r)*: hg-revset                      # Rebase strictly these revisions
    --dest(-d): hg-revset                      # Rebase onto specified changeset
    --collapse                                 # Collapse the rebased changesets
    --edit(-e)                                 # Invoke editor on commit messages
    --keep(-k)                                 # Keep original changesets
    --keepbranches                             # Keep original branch names
    --detach(-D)                               # Detach source from its original branch
    --in-memory(-i)                            # Perform rebase in-memory without checkout
    --auto-orphans: string                     # Automatically rebase orphan descendants
    --tool(-t): string                         # Specify merge tool
    --continue(-c)                             # Continue an interrupted rebase
    --stop                                     # Stop interrupted rebase and keep progress
    --abort(-a)                                # Abort an interrupted rebase
    --dry-run(-n)                              # Do not perform actions, just print
    --confirm                                  # Confirm rebase before applying
    --template(-T): string                     # Display with template
    ...hg-commit-flags
]

# Interactively select changes to commit
export extern "hg record" [
    --addremove(-A)                            # Mark new/missing files before commit
    --close-branch                             # Mark a branch head as closed
    --amend                                    # Amend parent of working directory
    --secret(-s)                               # Use secret phase for committing
    --draft                                    # Use draft phase for committing
    --edit(-e)                                 # Invoke editor on commit messages
    --subrepos(-S)                             # Recurse into subrepositories
    ...hg-commit-flags
    ...hg-diff-ws-flags
    ...hg-walk-flags
    --
    ...files: string@hg-changed-files
]

# Roll back an interrupted transaction
export extern "hg recover" [
    --verify                                   # Run hg verify after successful recover
]

# Recreate hardlinks between two repositories
export extern "hg relink" [
    origin?: directory                         # Source repository for hardlinking
]

# Remove the specified files on the next commit
@example "Remove files or directories from the staging area" "hg remove <path_to_file>"
@example "Remove all staged files matching a specified pattern" "hg remove -I <pattern>"
@example "Remove all staged files, excluding those that match a specified pattern" "hg remove -X <pattern>"
@example "Recursively remove sub-repositories" "hg remove -S"
@example "Remove files from the repository that have been physically removed" "hg remove -A"
export extern "hg remove(rm)" [
    --after(-A)                                # Record delete for missing files
    --force(-f)                                # Forget added files, delete modified
    --subrepos(-S)                             # Recurse into subrepositories
    --dry-run(-n)                              # Do not perform actions, just print
    ...hg-walk-flags
    --
    ...files: string@hg-tracked-files
]

# Rename files; equivalent of copy + remove
export extern "hg rename(move mv)" [
    --forget                                   # Unmark destination file as renamed
    --after(-A)                                # Record a rename that already occurred
    --at-rev: hg-revset                        # Mark or unmark renames in revision
    --force(-f)                                # Forcibly move over existing managed file
    --dry-run(-n)                              # Do not perform actions, just print
    ...hg-walk-flags
    --
    ...paths: path
]

# Redo merges or set/view the merge status of files
@at-most-one [--list --mark --unmark --re-merge]
export extern "hg resolve" [
    --all(-a)                                  # Select all unresolved files
    --list(-l)                                 # List state of files needing merge
    --mark(-m)                                 # Mark files as resolved
    --unmark(-u)                               # Mark files as unresolved
    --no-status(-n)                            # Hide status prefix
    --re-merge                                 # Re-merge conflicted files
    --tool(-t): string                         # Specify merge tool
    --template(-T): string                     # Display with template
    ...hg-walk-flags
    --
    ...files: string@hg-changed-files
]

# Restore files to their checkout state
export extern "hg revert" [
    --all(-a)                                  # Revert all changes when no args given
    --date(-d): string                         # Tipmost revision matching date
    --rev(-r): hg-revset                       # Revert to the specified revision
    --no-backup(-C)                            # Do not save backup copies of files
    --interactive(-i)                          # Interactively select the changes
    --dry-run(-n)                              # Do not perform actions, just print
    ...hg-walk-flags
    --
    ...files: string@hg-changed-files
]

# Roll back the last transaction (dangerous)
export extern "hg rollback" [
    --dry-run(-n)                              # Do not perform actions, just print
    --force(-f)                                # Ignore safety measures
]

# Print the root (top) of the current working directory
@example "Display the root location of the specified repository" "hg root --cwd <path_to_directory>"
export extern "hg root" [
    --share-source                             # Print the share source root instead
    --template(-T): string                     # Display with template
]

# Start stand-alone webserver or wire server
@example "Start a web server instance on the specified port" "hg serve -p <port>"
@example "Start a web server instance on the specified listening address" "hg serve -a <address>"
@example "Start a web server instance with a specific identifier" "hg serve -n <name>"
@example "Start a web server instance using the specified theme (see the templates directory)" "hg serve --style <style>"
@example "Start a web server instance using the specified SSL certificate bundle" "hg serve --certificate <path_to_certificate>"
export extern "hg serve" [
    --accesslog(-A): path                      # Name of access log file
    --daemon(-d)                               # Run server in background
    --errorlog(-E): path                       # Name of error log file
    --port(-p): int                            # Port to listen on (default: 8000)
    --address(-a): string                      # Address to listen on
    --prefix: string                           # Prefix path to serve from
    --name(-n): string                         # Name to show in web pages
    --web-conf: path                           # Name of hgweb config file
    --pid-file: path                           # File to write process ID to
    --stdio                                    # For remote SSH clients
    --cmdserver: string                        # For command server clients
    --templates(-t): directory                 # Web templates directory
    --style: string                            # Template style to use
    --ipv6(-6)                                 # Use IPv6 in addition to IPv4
    --certificate: path                        # SSL certificate file
    --print-url                                # Start and print only base URL
    --subrepos(-S)                             # Recurse into subrepositories
]

# Create a new shared repository
export extern "hg share" [
    --noupdate(-U)                             # Do not create a working directory
    --bookmarks(-B)                            # Also share bookmarks
    --relative                                 # Point to source using a relative path
    source: directory                          # Source repository path
    dest?: directory                           # Destination path
]

# Save and set aside changes from the working directory
@at-most-one [--cleanup --delete --list --patch]
export extern "hg shelve" [
    --addremove(-A)                            # Mark new/missing files before shelving
    --unknown(-u)                              # Store unknown files in the shelve
    --cleanup                                  # Delete all shelved changes
    --date: string                             # Shelve with specified commit date
    --delete(-d)                               # Delete the named shelved change(s)
    --edit(-e)                                 # Invoke editor on commit messages
    --keep(-k)                                 # Keep changes in working copy too
    --list(-l)                                 # List current shelves
    --message(-m): string                      # Use text as shelve message
    --name(-n): string                         # Use given name for shelved commit
    --patch(-p)                                # Output patch for named shelf
    --interactive(-i)                          # Interactively select hunks to shelve
    --stat                                     # Output diffstat-style summary
    ...hg-walk-flags
    --
    ...args: string
]

# Show various repository views (work, stack, bookmarks)
export extern "hg show" [
    --template(-T): string                     # Display with template
    view?: string@[bookmarks stack work]       # Named view to display
]

# Split a changeset into smaller changesets
export extern "hg split" [
    --rev(-r): hg-revset                       # Revision to split
    --[no-]rebase                              # Rebase descendants after split
    --date(-d): string                         # Record specified commit date
    --user(-u): string                         # Record specified user as committer
    rev?: hg-revset                            # Revision to split
]

# Show changed files in the working directory
@example "Display only modified files" "hg status -m"
@example "Display only added files" "hg status -a"
@example "Display only removed files" "hg status -r"
@example "Display only deleted (but tracked) files" "hg status -d"
@example "Display changes in the working directory compared to a specified changeset" "hg status --rev <revision>"
@example "Display only files matching a specified `glob` pattern" "hg status -I <pattern>"
@example "Display files, excluding those that match a specified `glob` pattern" "hg status -X <pattern>"
export extern "hg status(st)" [
    --all(-A)                                  # Show status of all files
    --modified(-m)                             # Show only modified files
    --added(-a)                                # Show only added files
    --removed(-r)                              # Show only removed files
    --deleted(-d)                              # Show only missing tracked files
    --clean(-c)                                # Show only unmodified files
    --unknown(-u)                              # Show only unknown untracked files
    --ignored(-i)                              # Show only ignored files
    --no-status(-n)                            # Hide status prefix
    --terse(-t): string                        # Show terse directory summary
    --copies(-C)                               # Show source of copied files
    --print0(-0)                               # End filenames with NUL
    --rev*: hg-revset                          # Show difference from revision
    --change: hg-revset                        # List changed files of a revision
    --subrepos(-S)                             # Recurse into subrepositories
    --root-relative                            # Show status relative to repo root
    --template(-T): string                     # Display with template
    ...hg-walk-flags
    --
    ...files: path
]

# Strip changesets and all their descendants from repository
export extern "hg strip" [
    --rev(-r)*: hg-revset                      # Strip specified revision
    --force(-f)                                # Discard uncommitted changes
    --no-backup                                # Do not save backup bundle
    --nobackup                                 # Do not save backup bundle (legacy)
    --keep(-k)                                 # Do not modify working directory
    --bookmark(-B)*: string@hg-bookmarks       # Remove bookmark and exclusive revs
    --soft                                     # Simply hide changesets if supported
    ...revs: hg-revset
]

# Summarize working directory state
export extern "hg summary(sum)" [
    --remote                                   # Check remote for push and pull
]

# Add one or more tags for the current or given revision
export extern "hg tag" [
    --force(-f)                                # Force tag replacement
    --local(-l)                                # Make the tag local
    --rev(-r): hg-revset                       # Revision to tag
    --remove                                   # Remove a tag
    --edit(-e)                                 # Invoke editor on commit message
    ...hg-commit-flags
    ...names: string@hg-tags
]

# List repository tags
export extern "hg tags" [
    --template(-T): string                     # Display with template
]

# Show the tip revision
export extern "hg tip" [
    --patch(-p)                                # Show commit patch
    --git(-g)                                  # Use git extended diff format
    --style: string                            # Display using template map file
    --template(-T): string                     # Display with template
]

# Transplant changesets from another branch
export extern "hg transplant" [
    --source(-s): string@hg-paths              # Transplant changesets from repository
    --branch(-b)*: hg-revset                   # Use source changeset as head
    --all(-a)                                  # Pull all changesets up to --branch
    --prune(-p)*: hg-revset                    # Skip over revision
    --merge(-m)*: hg-revset                    # Merge at revision
    --parent: hg-revset                        # Parent to choose when transplanting merge
    --edit(-e)                                 # Invoke editor on commit messages
    --log                                      # Append transplant info to log message
    --continue(-c)                             # Continue last transplant session
    --stop                                     # Stop interrupted transplant
    --filter: string                           # Filter changesets through command
    ...hg-remote-flags
    ...revs: hg-revset
]

# Undo the most recent amend operation on current changeset
export extern "hg unamend" []

# Apply one or more changegroup bundle files
export extern "hg unbundle" [
    --update(-u)                               # Update to new branch head
    ...files: path
]

# Uncommit part or all of a local changeset
export extern "hg uncommit" [
    --keep                                     # Allow an empty commit after uncommit
    --allow-dirty-working-copy                 # Allow uncommit with uncommitted edits
    --note(-n): string                         # Store an obsmarker note
    --currentdate(-D)                          # Record current date
    --currentuser(-U)                          # Record current user
    ...hg-commit-flags
    ...hg-walk-flags
    --
    ...files: path
]

# Convert a shared repository to a normal standalone one
export extern "hg unshare" []

# Restore a shelved change to the working directory
@at-most-one [--abort --continue]
export extern "hg unshelve" [
    --abort(-a)                                # Abort an incomplete unshelve
    --continue(-c)                             # Continue an incomplete unshelve
    --interactive(-i)                          # Interactively select hunks to unshelve
    --keep(-k)                                 # Keep shelve after unshelving
    --name(-n): string@hg-shelves              # Restore shelved change with given name
    --tool(-t): string                         # Specify merge tool
    --date: string                             # Set date for temporary commits
    shelved?: string@hg-shelves                # Shelved change name
]

# Update working directory (or switch revisions)
@at-most-one [--clean --check --merge]
@example "Update to the specified revision" "hg update -r <revision>"
@example "Update and discard uncommitted changes" "hg update -C"
@example "Update to the last commit matching a specified date" "hg update -d <dd-mm-yyyy>"
@example "Reset everything the way it was in the latest commit" "hg update -C; hg purge"
export extern "hg update(up checkout co)" [
    --clean(-C)                                # Discard uncommitted changes (no backup)
    --check(-c)                                # Require clean working directory
    --merge(-m)                                # Merge uncommitted changes
    --date(-d): string                         # Tipmost revision matching date
    --rev(-r): hg-revset                       # Target revision, branch, or bookmark
    --tool(-t): string                         # Specify merge tool
    rev?: hg-revset                            # Target revision, branch, or bookmark
]

# Verify the integrity of the repository
export extern "hg verify" [
    --full                                     # Perform thorough integrity checks
]

# Output version and copyright information
export extern "hg version" [
    --template(-T): string                     # Display with template
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
