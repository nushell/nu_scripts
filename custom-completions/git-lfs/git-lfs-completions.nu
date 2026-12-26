# Completions for git-lfs (Git Large File Storage), in the completion language.
#
# Declares `git lfs` + every `git lfs <subcmd>` and standalone `git-lfs` + every
# `git-lfs <subcmd>` from shared `type` spreads, with live `.gitattributes`
# LFS pattern, git ref, git remote, extension, and LFS log-file providers.

const GIT_LFS_COMPLETION_SHELLS = {
    bash: "Generate Bash completion script"
    fish: "Generate Fish completion script"
    zsh: "Generate Zsh completion script"
}

const GIT_LFS_POINTER_MODES = {
    follow: "Dereference LFS pointer files and count target sizes"
    no-follow: "Count LFS pointer file bytes without dereferencing"
    ignore: "Omit existing LFS pointer files from report"
}

const GIT_LFS_UNITS = {
    b: "Bytes"
    kib: "Kibibytes (1024 B)"
    mib: "Mebibytes (1024 KiB)"
    gib: "Gibibytes (1024 MiB)"
    tib: "Tebibytes (1024 GiB)"
    kb: "Kilobytes (1000 B)"
    mb: "Megabytes (1000 KB)"
    gb: "Gigabytes (1000 MB)"
    tb: "Terabytes (1000 GB)"
}

const GIT_LFS_WHEN_UNVERIFIED = {
    halt: "Stop pruning if unverified objects exist on remote"
    continue: "Keep pruning verified objects despite unverified ones"
}

const GIT_LFS_HELP_TOPICS = {
    checkout: "Populate working copy with real LFS files"
    clean: "Git clean filter converting large files to pointers"
    clone: "Efficiently clone a Git LFS repository"
    completion: "Generate shell completion scripts"
    config: "Configuration options reference"
    dedup: "Deduplicate Git LFS objects using copy-on-write"
    env: "Display the Git LFS environment"
    ext: "Display configured Git LFS extensions"
    faq: "Frequently asked questions"
    fetch: "Download Git LFS files from a remote"
    filter-process: "Long-running Git clean/smudge filter process"
    fsck: "Check Git LFS files and pointers for consistency"
    install: "Install Git LFS configuration and hooks"
    lock: "Set a file as locked on a Git LFS server"
    locks: "List currently locked files from the Git LFS server"
    logs: "Show error logs from the Git LFS client"
    ls-files: "Show information about Git LFS files in index/refs"
    merge-driver: "Merge text-based LFS files"
    migrate: "Migrate history to or from Git LFS"
    pointer: "Build and compare Git LFS pointers"
    post-checkout: "Git post-checkout hook implementation"
    post-commit: "Git post-commit hook implementation"
    post-merge: "Git post-merge hook implementation"
    pre-push: "Git pre-push hook implementation"
    prune: "Delete old local LFS files"
    pull: "Fetch LFS changes from remote and checkout files"
    push: "Push queued large files to the Git LFS endpoint"
    smudge: "Git smudge filter converting pointers to large files"
    standalone-file: "Standalone file:// transfer adapter"
    status: "Show pending Git LFS objects in index and worktree"
    track: "Start tracking file patterns in Git LFS"
    uninstall: "Remove Git LFS configuration and hooks"
    unlock: "Remove a file lock on a Git LFS server"
    untrack: "Stop tracking file patterns in Git LFS"
    update: "Update Git hooks for the current repository"
    version: "Report the Git LFS version number"
}

# Run git quietly without locks or interactive prompts.
def --wrapped git-lfs-git [git_dir: any, work_tree: any, ...args: string]: nothing -> string {
    let globals = (
        (if $git_dir != null { [--git-dir $git_dir] } else { [] })
        | append (if $work_tree != null { [--work-tree $work_tree] } else { [] })
    )
    let res = with-env {GIT_TERMINAL_PROMPT: '0'} {
        '' | ^git --no-optional-locks ...$globals ...$args | complete
    }
    if $res.exit_code == 0 { $res.stdout } else { '' }
}

# Tracked LFS patterns parsed from `.gitattributes`.
@refresh 10sec --watch [.gitattributes]
def git-lfs-patterns []: nothing -> table<pattern: string, description: string> {
    if not (".gitattributes" | path exists) {
        return []
    }
    try {
        open --raw ".gitattributes"
        | lines
        | str trim
        | where {|l| ($l | is-not-empty) and not ($l | str starts-with '#') and ($l | str contains 'filter=lfs') }
        | parse --regex '^(?<pattern>\S+)\s+(?<description>.+)$'
        | update pattern {|r| $r.pattern | str replace --all '[[:space:]]' ' ' }
        | where {|r| $r.pattern | is-not-empty }
        | uniq-by pattern
    } catch { [] }
}

# Configured git remotes with fetch URLs.
@refresh 1min --watch [.git/config]
def git-lfs-remotes [--git-dir: string, --work-tree: string]: nothing -> table<remote: string, description: string> {
    git-lfs-git $git_dir $work_tree remote --verbose
    | lines
    | parse --regex '^(?<remote>\S+)\s+(?<description>.+) \(fetch\)$'
    | uniq-by remote
}

# Local branches, remote branches, tags, and HEAD.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-lfs-refs [--git-dir: string, --work-tree: string]: nothing -> table<ref: string, description: string> {
    let refs = (
        git-lfs-git $git_dir $work_tree for-each-ref --format '%(refname:short)%09%(contents:subject)' refs/heads refs/remotes refs/tags
        | lines
        | parse "{ref}\t{description}"
        | where {|r| not ($r.ref | str ends-with '/HEAD') }
    )
    [{ref: HEAD, description: "Current checked-out commit"}]
    | append $refs
    | uniq-by ref
}

# Configured `lfs.extension.<name>` extensions from git config.
@refresh 1min --watch [.git/config]
def git-lfs-exts [--git-dir: string, --work-tree: string]: nothing -> table<ext: string, description: string> {
    git-lfs-git $git_dir $work_tree config --get-regexp '^lfs\.extension\.[^.]+\.clean$'
    | lines
    | parse --regex '^lfs\.extension\.(?<ext>[^.]+)\.clean\s+(?<description>.+)$'
    | uniq-by ext
}

# Error log files in `.git/lfs/logs`.
@refresh 10sec --watch [.git/lfs/logs]
def git-lfs-log-files []: nothing -> table<log: string, description: string> {
    if not (".git/lfs/logs" | path exists) {
        return []
    }
    try {
        %ls ".git/lfs/logs"
        | where type == file
        | each {|f| {log: ($f.name | path basename), description: $"($f.size)"} }
    } catch { [] }
}

# --- Shared option spread types ---

type git-lfs-root-flags = (
    --version(-v)                                         # Print Git LFS version
    --help(-h)                                            # Show help information
)

type git-lfs-clone-flags = (
    --template: directory                                 # Directory from which templates are used
    --local(-l)                                           # Clone from a local repository
    --shared(-s)                                          # Share objects with source repository
    --no-hardlinks                                        # Copy files instead of hardlinking
    --quiet(-q)                                           # Operate quietly without progress
    --no-checkout(-n)                                     # Do not checkout HEAD after cloning
    --progress                                            # Force progress status display
    --bare                                                # Create a bare Git repository
    --mirror                                              # Set up a mirror of source repository
    --origin(-o): string                                  # Name of remote instead of origin
    --branch(-b): string                                  # Branch or tag to point HEAD to
    --upload-pack(-u): string                             # Path to git-upload-pack on remote
    --reference: directory                                # Reference repository for object sharing
    --reference-if-able: directory                        # Optional reference repository
    --dissociate                                          # Borrow reference objects only to copy
    --separate-git-dir: directory                         # Separate .git directory path
    --depth: int                                          # Shallow clone truncated to N commits
    --recursive                                           # Initialize all submodules after clone
    --recurse-submodules                                  # Initialize all submodules after clone
    --config(-c)*: string                                 # Set config KEY=VALUE in new repository
    --[no-]single-branch                                  # Clone only history of a single branch
    --verbose(-v)                                         # Run verbosely
    --ipv4                                                # Use IPv4 addresses only
    --ipv6                                                # Use IPv6 addresses only
    --shallow-since: string                               # Shallow clone commits after date
    --shallow-exclude*: string                            # Exclude commits reachable from rev
    --[no-]shallow-submodules                             # Clone submodules with depth of 1
    --jobs(-j): int                                       # Parallel submodule fetch jobs
    --include(-I): list<glob>                             # Comma-separated paths to include
    --exclude(-X): list<glob>                             # Comma-separated paths to exclude
    --skip-repo                                           # Skip local LFS repo filter setup
    --help(-h)                                            # Show help information
)

type git-lfs-fetch-flags = (
    --include(-I): list<glob>                             # Comma-separated paths to include
    --exclude(-X): list<glob>                             # Comma-separated paths to exclude
    --recent(-r)                                          # Also fetch recent branches and commits
    --all(-a)                                             # Fetch all LFS objects ever referenced
    --prune(-p)                                           # Prune old and unreferenced data after
    --refetch                                             # Re-download objects already present
    --dry-run(-d)                                         # Report objects without downloading
    --json(-j)                                            # Emit stable JSON output for scripts
    --stdin                                               # Read refs from standard input
    --help(-h)                                            # Show help information
)

type git-lfs-fsck-flags = (
    --dry-run(-d)                                         # List corrupt objects without moving them
    --objects                                             # Check local LFS objects only
    --pointers                                            # Check LFS pointers in Git history only
    --help(-h)                                            # Show help information
)

type git-lfs-install-flags = (
    --force(-f)                                           # Overwrite existing Git LFS filter values
    --local(-l)                                           # Write config to local repository only
    --file: path                                          # Write config to given gitconfig file
    --worktree(-w)                                        # Write config to current worktree only
    --system                                              # Write config in system-wide scope
    --skip-smudge(-s)                                     # Skip automatic downloads on clone/pull
    --skip-repo                                           # Install global filters without hooks
    --manual(-m)                                          # Print manual hook installation steps
    --help(-h)                                            # Show help information
)

type git-lfs-uninstall-flags = (
    --local(-l)                                           # Remove config from local repository
    --file: path                                          # Remove config from given gitconfig file
    --worktree(-w)                                        # Remove config from current worktree
    --system                                              # Remove config from system-wide scope
    --skip-repo                                           # Uninstall global filters without hooks
    --help(-h)                                            # Show help information
)

type git-lfs-lock-flags = (
    --remote(-r): string@git-lfs-remotes.remote           # Remote server to lock file on
    --json(-j)                                            # Write lock result as JSON
    --help(-h)                                            # Show help information
)

type git-lfs-locks-flags = (
    --remote(-r): string@git-lfs-remotes.remote           # Remote server to query locks on
    --path(-p): path                                      # Filter locks matching file path
    --id(-i): string                                      # Filter locks matching lock ID
    --limit(-l): int                                      # Maximum number of locks to return
    --local                                               # List only local record of own locks
    --cached                                              # List cached locks from last server query
    --verify                                              # Verify lock owner on server
    --json(-j)                                            # Write lock list as JSON
    --help(-h)                                            # Show help information
)

type git-lfs-ls-files-flags = (
    --long(-l)                                            # Display full 64-char SHA-256 OIDs
    --size(-s)                                            # Display size of tracked LFS objects
    --name-only(-n)                                       # Display only LFS file paths
    --debug(-d)                                           # Display full pointer diagnostic info
    --all(-a)                                             # Inspect full history up to given ref
    --deleted                                             # Include deleted LFS files in scan
    --include(-I): list<glob>                             # Comma-separated paths to include
    --exclude(-X): list<glob>                             # Comma-separated paths to exclude
    --json(-j)                                            # Emit stable JSON output
    --help(-h)                                            # Show help information
)

type git-lfs-merge-driver-flags = (
    --ancestor: path                                      # File holding ancestor version (%O)
    --current: path                                       # File holding current version (%A)
    --other: path                                         # File holding other version (%B)
    --output: path                                        # Destination path for merged result
    --program: string                                     # External merge command to invoke
    --marker-size: int                                    # Conflict marker length (%L)
    --help(-h)                                            # Show help information
)

type git-lfs-migrate-global-flags = (
    --include(-I): list<glob>                             # Comma-separated file globs to include
    --exclude(-X): list<glob>                             # Comma-separated file globs to exclude
    --include-ref*: string@git-lfs-refs.ref               # Explicit Git ref to include in rewrite
    --exclude-ref*: string@git-lfs-refs.ref               # Explicit Git ref to exclude from rewrite
    --everything                                          # Migrate all local and remote refs
    --skip-fetch                                          # Assume remote refs are already current
    --yes(-y)                                             # Proceed without interactive confirmation
    --help(-h)                                            # Show help information
)

type git-lfs-migrate-info-flags = (
    ...git-lfs-migrate-global-flags
    --top: int                                            # Number of top file extensions to display
    --above: string                                       # Count only files above size (e.g. 100kb)
    --unit: string@$GIT_LFS_UNITS                         # Byte unit for displaying totals
    --pointers: string@$GIT_LFS_POINTER_MODES             # How to account for existing LFS pointers
    --fixup                                               # Infer tracked patterns from .gitattributes
)

type git-lfs-migrate-import-flags = (
    ...git-lfs-migrate-global-flags
    --above: string                                       # Migrate files larger than threshold
    --verbose                                             # Log each migrated commit and object
    --object-map: path                                    # Write old-to-new commit SHA map to file
    --no-rewrite                                          # Commit migrated files onto HEAD directly
    --message(-m): string                                 # Commit message when using --no-rewrite
    --fixup                                               # Infer tracked patterns from .gitattributes
)

type git-lfs-migrate-export-flags = (
    ...git-lfs-migrate-global-flags
    --verbose                                             # Log each exported commit and object
    --object-map: path                                    # Write old-to-new commit SHA map to file
    --remote: string@git-lfs-remotes.remote               # Remote from which to download objects
)

type git-lfs-pointer-flags = (
    --file(-f): path                                      # Local file to build LFS pointer from
    --pointer(-p): path                                   # File containing pointer to compare with
    --stdin                                               # Read comparison pointer from stdin
    --check                                               # Check whether --file is a valid pointer
    --[no-]strict                                         # Check whether pointer is canonical
    --no-extensions                                       # Do not print pointer extensions
    --help(-h)                                            # Show help information
)

type git-lfs-prune-flags = (
    --dry-run(-d)                                         # Report prunable objects without deleting
    --verbose(-v)                                         # Print full details of pruned objects
    --recent                                              # Prune even recent objects
    --force(-f)                                           # Prune all objects already pushed
    --verify-remote(-c)                                   # Verify objects exist on remote first
    --no-verify-remote                                    # Override config and skip remote check
    --[no-]verify-unreachable                             # Also verify unreachable objects
    --when-unverified: string@$GIT_LFS_WHEN_UNVERIFIED    # Action when objects are missing remotely
    --help(-h)                                            # Show help information
)

type git-lfs-pull-flags = (
    --include(-I): list<glob>                             # Comma-separated paths to include
    --exclude(-X): list<glob>                             # Comma-separated paths to exclude
    --help(-h)                                            # Show help information
)

type git-lfs-push-flags = (
    --dry-run(-d)                                         # Do everything except send updates
    --object-id(-o)                                       # Push explicit LFS SHA-256 object IDs
    --stdin                                               # Read refs or object IDs from stdin
    --all(-a)                                             # Push all objects for current ref
    --help(-h)                                            # Show help information
)

type git-lfs-status-flags = (
    --porcelain(-p)                                       # Format output for machine parsing
    --json(-j)                                            # Format output as stable JSON
    --help(-h)                                            # Show help information
)

type git-lfs-track-flags = (
    --lockable(-l)                                        # Mark pattern lockable (read-only)
    --not-lockable                                        # Remove lockable attribute from pattern
    --verbose(-v)                                         # Log files touched while tracking
    --dry-run(-d)                                         # Preview changes without modifying files
    --no-modify-attrs                                     # Skip modifying .gitattributes
    --no-excluded                                         # Skip listing excluded paths
    --filename                                            # Treat pattern as a literal file path
    --json(-j)                                            # Format output as JSON
    --help(-h)                                            # Show help information
)

type git-lfs-unlock-flags = (
    --remote(-r): string@git-lfs-remotes.remote           # Remote server to unlock file on
    --id(-i): string                                      # Unlock lock by its numeric ID
    --force(-f)                                           # Forcibly break another user's lock
    --json(-j)                                            # Write unlock result as JSON
    --help(-h)                                            # Show help information
)

type git-lfs-update-flags = (
    --force(-f)                                           # Overwrite existing Git hooks
    --manual(-m)                                          # Print manual hook update instructions
    --help(-h)                                            # Show help information
)

# --- `git lfs` subcommand declarations ---

# Work with large files in Git repositories
export extern "git lfs" [...git-lfs-root-flags]

# Populate working copy with real content from Git LFS cache
export extern "git lfs checkout" [
    --help(-h)                                            # Show help information
    ...patterns: glob                                     # Optional file glob patterns to checkout
]

# Checkout a specific stage of a conflicted Git LFS file
@requires [--ours --theirs --base] [--to]
export extern "git lfs checkout" [
    --to: path                                            # Destination path for conflicted stage
    (--ours | --theirs | --base)                          # Merge stage to checkout
    --help(-h)                                            # Show help information
    conflict_path: path                                   # Conflicted LFS object path
]

# Convert a large file on stdin into a Git LFS pointer
export extern "git lfs clean" [
    --help(-h)                                            # Show help information
    file?: path                                           # Path of file being cleaned
]

# Efficiently clone a Git LFS-enabled repository
export extern "git lfs clone" [
    ...git-lfs-clone-flags
    repository: string                                    # Repository URL or path to clone
    directory?: directory                                 # Destination checkout directory
]

# Generate shell completion scripts for Git LFS
export extern "git lfs completion" [
    --help(-h)                                            # Show help information
    shell: string@$GIT_LFS_COMPLETION_SHELLS              # Target shell (bash, fish, or zsh)
]

# Show Git LFS configuration options reference
export extern "git lfs config" [
    --help(-h)                                            # Show help information
]

# Deduplicate Git LFS storage using filesystem copy-on-write
export extern "git lfs dedup" [
    --test(-t)                                            # Test whether filesystem supports CoW
    --help(-h)                                            # Show help information
]

# Display the Git LFS environment
export extern "git lfs env" [
    --help(-h)                                            # Show help information
]

# Display configured Git LFS extensions
export extern "git lfs ext" [
    --help(-h)                                            # Show help information
]

# List details of configured Git LFS extensions
export extern "git lfs ext list" [
    --help(-h)                                            # Show help information
    ...names: string@git-lfs-exts.ext                     # Extension names to inspect
]

# Download Git LFS objects from a remote
export extern "git lfs fetch" [
    ...git-lfs-fetch-flags
    remote?: string@git-lfs-remotes.remote                # Remote to fetch from
    ...refs: string@git-lfs-refs.ref                      # Branches, tags, or commits to fetch
]

# Long-running Git clean and smudge filter process
export extern "git lfs filter-process" [
    --skip(-s)                                            # Skip automatic download on smudge
    --help(-h)                                            # Show help information
]

# Check Git LFS objects and pointers for consistency
export extern "git lfs fsck" [
    ...git-lfs-fsck-flags
    ...revisions: string@git-lfs-refs.ref                 # Revisions or ranges to inspect
]

# Show help for any Git LFS command or topic
export extern "git lfs help" [
    topic?: string@$GIT_LFS_HELP_TOPICS                   # Command or topic name
]

# Install Git LFS configuration and hooks
@at-most-one [--local --worktree --system --file]
export extern "git lfs install" [...git-lfs-install-flags]

# Install Git LFS repository hooks
@at-most-one [--local --worktree --system --file]
export extern "git lfs install hooks" [...git-lfs-install-flags]

# Mark a file path as locked on the Git LFS server
export extern "git lfs lock" [
    ...git-lfs-lock-flags
    file: path                                            # Repository file path to lock
]

# List active file locks on the Git LFS server
@at-most-one [--local --cached]
export extern "git lfs locks" [...git-lfs-locks-flags]

# List or inspect Git LFS client error logs
export extern "git lfs logs" [
    --help(-h)                                            # Show help information
    file?: string@git-lfs-log-files.log                   # Log file name to display
]

# Show the most recent Git LFS error log
export extern "git lfs logs last" [
    --help(-h)                                            # Show help information
]

# Show a specific Git LFS error log
export extern "git lfs logs show" [
    --help(-h)                                            # Show help information
    file: string@git-lfs-log-files.log                    # Log file name to display
]

# Clear all stored Git LFS error logs
export extern "git lfs logs clear" [
    --help(-h)                                            # Show help information
]

# Trigger a sample diagnostic crash log
export extern "git lfs logs boomtown" [
    --help(-h)                                            # Show help information
]

# List tracked Git LFS files in index or given references
export extern "git lfs ls-files" [
    ...git-lfs-ls-files-flags
    ref1?: string@git-lfs-refs.ref                        # Reference or range start to scan
    ref2?: string@git-lfs-refs.ref                        # Second reference for range scan
]

# Merge text-based Git LFS files via Git merge driver
export extern "git lfs merge-driver" [...git-lfs-merge-driver-flags]

# Migrate Git history to or from Git LFS
@global
export extern "git lfs migrate" [...git-lfs-migrate-global-flags]

# Show file size breakdown by extension across history
@at-most-one [--fixup --include]
@at-most-one [--fixup --exclude]
export extern "git lfs migrate info" [
    ...git-lfs-migrate-info-flags
    ...refs: string@git-lfs-refs.ref                      # Branches or refs to analyze
]

# Convert historical Git blobs into Git LFS pointers
@at-most-one [--no-rewrite --fixup]
export extern "git lfs migrate import" [
    ...git-lfs-migrate-import-flags
    ...refs_or_files: string@git-lfs-refs.ref             # Refs to rewrite (or files w/ --no-rewrite)
]

# Convert historical Git LFS pointers back into regular Git blobs
export extern "git lfs migrate export" [
    ...git-lfs-migrate-export-flags
    ...refs: string@git-lfs-refs.ref                      # Branches or refs to export
]

# Build, inspect, and compare Git LFS pointer files
@at-most-one [--pointer --stdin]
export extern "git lfs pointer" [...git-lfs-pointer-flags]

# Git post-checkout hook handler
export extern "git lfs post-checkout" [
    --help(-h)                                            # Show help information
    rev_before: string@git-lfs-refs.ref                   # Previous HEAD revision
    rev_after: string@git-lfs-refs.ref                    # New HEAD revision
    is_branch_checkout: string@[0 1]                      # 1 for branch checkout, 0 for file
]

# Git post-commit hook handler
export extern "git lfs post-commit" [
    --help(-h)                                            # Show help information
]

# Git post-merge hook handler
export extern "git lfs post-merge" [
    --help(-h)                                            # Show help information
    is_squash: string@[0 1]                               # 1 for squash merge, 0 otherwise
]

# Git pre-push hook handler
export extern "git lfs pre-push" [
    --dry-run(-d)                                         # Simulate pre-push upload
    --help(-h)                                            # Show help information
    remote: string@git-lfs-remotes.remote                 # Target remote name
    remote_url?: string                                   # Target remote URL
]

# Delete old and unreferenced local LFS objects
@at-most-one [--verify-remote --no-verify-remote]
export extern "git lfs prune" [...git-lfs-prune-flags]

# Fetch and checkout Git LFS files for current ref
export extern "git lfs pull" [
    ...git-lfs-pull-flags
    remote?: string@git-lfs-remotes.remote                # Remote to pull from
]

# Upload local Git LFS objects to remote endpoint
@example "Push all Git LFS objects to the remote server (useful if errors are encountered)" "git lfs push --all <remote_name> <branch_name>"
export extern "git lfs push" [
    ...git-lfs-push-flags
    remote: string@git-lfs-remotes.remote                 # Remote to push to
    ...refs_or_oids: string@git-lfs-refs.ref              # Refs (or SHA-256 OIDs with --object-id)
]

# Convert a Git LFS pointer on stdin into actual file content
export extern "git lfs smudge" [
    --skip(-s)                                            # Skip automatic object download
    --help(-h)                                            # Show help information
    file?: path                                           # Path of file being smudged
]

# Standalone custom transfer adapter for file:// URLs
export extern "git lfs standalone-file" [
    --help(-h)                                            # Show help information
]

# Show pending Git LFS objects in index and worktree
@at-most-one [--porcelain --json]
export extern "git lfs status" [...git-lfs-status-flags]

# View or add Git LFS file patterns in .gitattributes
@at-most-one [--lockable --not-lockable]
@example "Track files that match a `glob`" "git lfs track '<bin>'"
export extern "git lfs track" [
    ...git-lfs-track-flags
    ...patterns: string@git-lfs-patterns.pattern          # Glob patterns or paths to track
]

# Remove Git LFS configuration and hooks
@at-most-one [--local --worktree --system --file]
export extern "git lfs uninstall" [...git-lfs-uninstall-flags]

# Remove Git LFS hooks from repository
@at-most-one [--local --worktree --system --file]
export extern "git lfs uninstall hooks" [...git-lfs-uninstall-flags]

# Remove a file lock on the Git LFS server
export extern "git lfs unlock" [
    ...git-lfs-unlock-flags
    file?: path                                           # Locked file path (optional with --id)
]

# Remove Git LFS patterns from .gitattributes
export extern "git lfs untrack" [
    --help(-h)                                            # Show help information
    pattern: string@git-lfs-patterns.pattern              # Tracked LFS pattern to remove
    ...patterns: string@git-lfs-patterns.pattern          # Additional LFS patterns to remove
]

# Update Git hooks for Git LFS
@at-most-one [--force --manual]
export extern "git lfs update" [...git-lfs-update-flags]

# Report the Git LFS version number
export extern "git lfs version" [
    --comics(-c)                                          # Include easter egg output
    --help(-h)                                            # Show help information
]

# --- Standalone `git-lfs` declarations sharing the exact same spreads ---

export extern git-lfs [...git-lfs-root-flags]

export extern "git-lfs checkout" [
    --help(-h)                                            # Show help information
    ...patterns: glob                                     # Optional file glob patterns to checkout
]

@requires [--ours --theirs --base] [--to]
export extern "git-lfs checkout" [
    --to: path                                            # Destination path for conflicted stage
    (--ours | --theirs | --base)                          # Merge stage to checkout
    --help(-h)                                            # Show help information
    conflict_path: path                                   # Conflicted LFS object path
]

export extern "git-lfs clean" [
    --help(-h)                                            # Show help information
    file?: path                                           # Path of file being cleaned
]

export extern "git-lfs clone" [
    ...git-lfs-clone-flags
    repository: string                                    # Repository URL or path to clone
    directory?: directory                                 # Destination checkout directory
]

export extern "git-lfs completion" [
    --help(-h)                                            # Show help information
    shell: string@$GIT_LFS_COMPLETION_SHELLS              # Target shell (bash, fish, or zsh)
]

export extern "git-lfs config" [
    --help(-h)                                            # Show help information
]

export extern "git-lfs dedup" [
    --test(-t)                                            # Test whether filesystem supports CoW
    --help(-h)                                            # Show help information
]

export extern "git-lfs env" [
    --help(-h)                                            # Show help information
]

export extern "git-lfs ext" [
    --help(-h)                                            # Show help information
]

export extern "git-lfs ext list" [
    --help(-h)                                            # Show help information
    ...names: string@git-lfs-exts.ext                     # Extension names to inspect
]

export extern "git-lfs fetch" [
    ...git-lfs-fetch-flags
    remote?: string@git-lfs-remotes.remote                # Remote to fetch from
    ...refs: string@git-lfs-refs.ref                      # Branches, tags, or commits to fetch
]

export extern "git-lfs filter-process" [
    --skip(-s)                                            # Skip automatic download on smudge
    --help(-h)                                            # Show help information
]

export extern "git-lfs fsck" [
    ...git-lfs-fsck-flags
    ...revisions: string@git-lfs-refs.ref                 # Revisions or ranges to inspect
]

export extern "git-lfs help" [
    topic?: string@$GIT_LFS_HELP_TOPICS                   # Command or topic name
]

@at-most-one [--local --worktree --system --file]
export extern "git-lfs install" [...git-lfs-install-flags]

@at-most-one [--local --worktree --system --file]
export extern "git-lfs install hooks" [...git-lfs-install-flags]

export extern "git-lfs lock" [
    ...git-lfs-lock-flags
    file: path                                            # Repository file path to lock
]

@at-most-one [--local --cached]
export extern "git-lfs locks" [...git-lfs-locks-flags]

export extern "git-lfs logs" [
    --help(-h)                                            # Show help information
    file?: string@git-lfs-log-files.log                   # Log file name to display
]

export extern "git-lfs logs last" [
    --help(-h)                                            # Show help information
]

export extern "git-lfs logs show" [
    --help(-h)                                            # Show help information
    file: string@git-lfs-log-files.log                    # Log file name to display
]

export extern "git-lfs logs clear" [
    --help(-h)                                            # Show help information
]

export extern "git-lfs logs boomtown" [
    --help(-h)                                            # Show help information
]

export extern "git-lfs ls-files" [
    ...git-lfs-ls-files-flags
    ref1?: string@git-lfs-refs.ref                        # Reference or range start to scan
    ref2?: string@git-lfs-refs.ref                        # Second reference for range scan
]

export extern "git-lfs merge-driver" [...git-lfs-merge-driver-flags]

@global
export extern "git-lfs migrate" [...git-lfs-migrate-global-flags]

@at-most-one [--fixup --include]
@at-most-one [--fixup --exclude]
export extern "git-lfs migrate info" [
    ...git-lfs-migrate-info-flags
    ...refs: string@git-lfs-refs.ref                      # Branches or refs to analyze
]

@at-most-one [--no-rewrite --fixup]
export extern "git-lfs migrate import" [
    ...git-lfs-migrate-import-flags
    ...refs_or_files: string@git-lfs-refs.ref             # Refs to rewrite (or files w/ --no-rewrite)
]

export extern "git-lfs migrate export" [
    ...git-lfs-migrate-export-flags
    ...refs: string@git-lfs-refs.ref                      # Branches or refs to export
]

@at-most-one [--pointer --stdin]
export extern "git-lfs pointer" [...git-lfs-pointer-flags]

export extern "git-lfs post-checkout" [
    --help(-h)                                            # Show help information
    rev_before: string@git-lfs-refs.ref                   # Previous HEAD revision
    rev_after: string@git-lfs-refs.ref                    # New HEAD revision
    is_branch_checkout: string@[0 1]                      # 1 for branch checkout, 0 for file
]

export extern "git-lfs post-commit" [
    --help(-h)                                            # Show help information
]

export extern "git-lfs post-merge" [
    --help(-h)                                            # Show help information
    is_squash: string@[0 1]                               # 1 for squash merge, 0 otherwise
]

export extern "git-lfs pre-push" [
    --dry-run(-d)                                         # Simulate pre-push upload
    --help(-h)                                            # Show help information
    remote: string@git-lfs-remotes.remote                 # Target remote name
    remote_url?: string                                   # Target remote URL
]

@at-most-one [--verify-remote --no-verify-remote]
export extern "git-lfs prune" [...git-lfs-prune-flags]

export extern "git-lfs pull" [
    ...git-lfs-pull-flags
    remote?: string@git-lfs-remotes.remote                # Remote to pull from
]

export extern "git-lfs push" [
    ...git-lfs-push-flags
    remote: string@git-lfs-remotes.remote                 # Remote to push to
    ...refs_or_oids: string@git-lfs-refs.ref              # Refs (or SHA-256 OIDs with --object-id)
]

export extern "git-lfs smudge" [
    --skip(-s)                                            # Skip automatic object download
    --help(-h)                                            # Show help information
    file?: path                                           # Path of file being smudged
]

export extern "git-lfs standalone-file" [
    --help(-h)                                            # Show help information
]

@at-most-one [--porcelain --json]
export extern "git-lfs status" [...git-lfs-status-flags]

@at-most-one [--lockable --not-lockable]
export extern "git-lfs track" [
    ...git-lfs-track-flags
    ...patterns: string@git-lfs-patterns.pattern          # Glob patterns or paths to track
]

@at-most-one [--local --worktree --system --file]
export extern "git-lfs uninstall" [...git-lfs-uninstall-flags]

@at-most-one [--local --worktree --system --file]
export extern "git-lfs uninstall hooks" [...git-lfs-uninstall-flags]

export extern "git-lfs unlock" [
    ...git-lfs-unlock-flags
    file?: path                                           # Locked file path (optional with --id)
]

export extern "git-lfs untrack" [
    --help(-h)                                            # Show help information
    pattern: string@git-lfs-patterns.pattern              # Tracked LFS pattern to remove
    ...patterns: string@git-lfs-patterns.pattern          # Additional LFS patterns to remove
]

@at-most-one [--force --manual]
export extern "git-lfs update" [...git-lfs-update-flags]

export extern "git-lfs version" [
    --comics(-c)                                          # Include easter egg output
    --help(-h)                                            # Show help information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
