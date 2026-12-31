# Completions for git-branchless, in the completion language.
#
# Models `git branchless`, `git-branchless`, every subcommand (including `test`,
# `snapshot`, and `hook` subcommands), all non-colliding `git-branchless init`
# top-level `git <alias>` subcommands via shared `...type` spreads, and the
# `git-branchless` revset operator grammar.

const GIT_BRANCHLESS_COLORS = {
    auto: "Detect color support from terminal and environment"
    always: "Always emit ANSI terminal colors"
    never: "Disable terminal colors"
}

const GIT_BRANCHLESS_FORGES = {
    branch: "Force-push branches to default push remote"
    github: "Push branches and manage PRs via gh CLI"
    phabricator: "Submit code reviews via Phabricator arc CLI"
}

const GIT_BRANCHLESS_STRATEGIES = {
    working-copy: "Run in the current working copy (requires clean tree)"
    worktree: "Run in an isolated managed worktree"
}

const GIT_BRANCHLESS_SEARCH = {
    linear: "Search from earliest commit forward for failure"
    reverse: "Search from latest commit backward for pass"
    binary: "Bisect commit graph for first failing commit"
}

const GIT_BRANCHLESS_UNTRACKED = {
    add: "Include newly encountered untracked files"
    skip: "Skip newly encountered untracked files"
    prompt: "Prompt interactively for each untracked file"
}

const GIT_BRANCHLESS_REWRITE_TYPES = {
    amend: "Post-rewrite hook triggered by git commit --amend"
    rebase: "Post-rewrite hook triggered by git rebase"
}

const GIT_BRANCHLESS_TX_STATES = {
    prepared: "Reference transaction prepared"
    committed: "Reference transaction committed"
    aborted: "Reference transaction aborted"
}

# Run git quietly without locks or terminal prompts.
def --wrapped git-branchless-git [git_dir: any, work_tree: any, ...args: string]: nothing -> string {
    let globals = (
        (if $git_dir != null { [--git-dir $git_dir] } else { [] })
        | append (if $work_tree != null { [--work-tree $work_tree] } else { [] })
    )
    let res = with-env {GIT_TERMINAL_PROMPT: '0'} {
        '' | ^git --no-optional-locks ...$globals ...$args | complete
    }
    if $res.exit_code == 0 { $res.stdout } else { '' }
}

# Local branches for `--main-branch`.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-branchless-branches [--git-dir: string, --work-tree: string]: nothing -> table<branch: string, description: string> {
    git-branchless-git $git_dir $work_tree for-each-ref --format '%(refname:lstrip=2)%09%(contents:subject)' refs/heads
    | lines
    | parse "{branch}\t{description}"
}

# Configured `branchless.test.alias.<name>` test command aliases.
@refresh 1min --watch [.git/config]
def git-branchless-test-aliases [--git-dir: string, --work-tree: string]: nothing -> table<alias_name: string, description: string> {
    git-branchless-git $git_dir $work_tree config --get-regexp '^branchless\.test\.alias\.'
    | lines
    | parse --regex '^branchless\.test\.alias\.(?<alias_name>\S+)\s+(?<description>.+)$'
    | uniq-by alias_name
}

# Revset atoms: `@`/`.`/HEAD, built-in revset functions, branches, tags, and recent commits.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-branchless-atoms [--git-dir: string, --work-tree: string]: nothing -> table<atom: string, description: string> {
    let builtins = [
        [atom description];
        ["@" "Current working-copy commit (HEAD)"]
        ["." "Current working-copy commit (HEAD)"]
        ["HEAD" "Current checked-out commit"]
        ["stack()" "Draft commits in the current stack"]
        ["draft()" "All local draft (unpushed) commits"]
        ["main()" "Main branch tip commit"]
        ["public()" "Commits reachable from the main branch"]
        ["all()" "All visible commits in smartlog DAG"]
        ["none()" "Empty commit set"]
        ["heads()" "Visible head commits with no children"]
        ["roots()" "Root commits of visible draft stacks"]
        ["branches()" "Commits pointed to by local branches"]
        ["current()" "Current version of rewritten commits"]
        ["merges()" "Merge commits with multiple parents"]
        ["tests.passed()" "Commits whose cached test run passed"]
        ["tests.failed()" "Commits whose cached test run failed"]
        ["tests.fixable()" "Commits with fixable cached test runs"]
    ]
    let refs = (
        git-branchless-git $git_dir $work_tree for-each-ref --format '%(refname:short)%09%(contents:subject)' refs/heads refs/remotes refs/tags
        | lines
        | parse "{atom}\t{description}"
        | where {|r| not ($r.atom | str ends-with '/HEAD') }
    )
    let commits = (
        git-branchless-git $git_dir $work_tree log -n 30 '--format=%h%x09%s'
        | lines
        | parse "{atom}\t{description}"
    )
    $builtins | append $refs | append $commits | uniq-by atom
}

# Single revset atom with optional `~N`, `^N`, or `!` postfix operators
type git-branchless-atom = [atom: string@git-branchless-atoms.atom ((("~" | "^") (int)?) | "!")*]

# Revset expression supporting prefix, infix (`..`, `:`, `::`, `+`, `-`, `&`, `%`), and postfix operators
type git-branchless-revset = [
    ("::" | ":" | "..")?
    (git-branchless-atom)?
    (("::" | ":" | ".." | "+" | "-" | "&" | "%") (git-branchless-atom)?)*
]

# --- Shared option spread types ---

type git-branchless-global-flags = (
    -C: directory@cwd                                     # Run as if started in directory
    --color: string@$GIT_BRANCHLESS_COLORS                # Control terminal color output
    --version(-V)                                         # Print version information
    --help(-h)                                            # Print help information
)

type git-branchless-resolve-flags = (
    --hidden                                              # Include hidden commits in revset results
)

type git-branchless-move-opts = (
    --force-rewrite(-f --fr)                              # Force rewriting public commits
    --in-memory                                           # Perform in-memory rebase only
    --on-disk                                             # Perform on-disk rebase directly
    --no-deduplicate-commits                              # Skip patch-id duplicate commit detection
    --merge(-m)                                           # Resolve merge conflicts instead of aborting
    --reparent                                            # Keep descendant tree contents unchanged
    --debug-dump-rebase-constraints                       # Print rebase constraints before running
    --debug-dump-rebase-plan                              # Print rebase plan before running
)

type git-branchless-traverse-flags = (
    --all(-a)                                             # Traverse as far as possible in stack
    --branch(-b)                                          # Step across branches instead of commits
    --oldest(-o)                                          # Pick oldest child on branch forks
    --newest(-n)                                          # Pick newest child on branch forks
    --interactive(-i)                                     # Prompt interactively when multiple exist
    --merge(-m)                                           # Merge conflicting working-copy changes
    --force(-f)                                           # Discard conflicting working-copy changes
    --help(-h)                                            # Print help information
)

type git-branchless-message-flags = (
    --message(-m)*: string                                # Commit message paragraph (repeatable)
    --fixup: git-branchless-revset                        # Prefix message with fixup! for commit
)

type git-branchless-amend-flags = (
    ...git-branchless-move-opts
    --untracked: string@$GIT_BRANCHLESS_UNTRACKED         # Strategy for new untracked files
    --help(-h)                                            # Print help information
)

type git-branchless-hide-flags = (
    ...git-branchless-resolve-flags
    --no-delete-branches                                  # Keep branches pointing at hidden commits
    --recursive(-r)                                       # Recursively hide visible descendant commits
    --help(-h)                                            # Print help information
)

type git-branchless-unhide-flags = (
    ...git-branchless-resolve-flags
    --recursive(-r)                                       # Recursively unhide descendant commits
    --help(-h)                                            # Print help information
)

type git-branchless-init-flags = (
    --uninstall                                           # Uninstall git-branchless hooks and aliases
    --main-branch: string@git-branchless-branches.branch  # Name of the repository main branch
    --help(-h)                                            # Print help information
)

type git-branchless-move-cmd-flags = (
    ...git-branchless-resolve-flags
    ...git-branchless-move-opts
    --source(-s)*: git-branchless-revset                  # Source commit and descendants to move
    --base(-b)*: git-branchless-revset                    # Commit whose stack from main to move
    --exact(-x)*: git-branchless-revset                   # Specific commits to extract and move
    --dest(-d): git-branchless-revset                     # Destination commit (default: HEAD)
    --fixup(-F)                                           # Squash moved commits into destination
    --insert(-I)                                          # Insert moved subtree before dest children
    --dry-run                                             # Test whether in-memory rebase succeeds
    --help(-h)                                            # Print help information
)

type git-branchless-query-flags = (
    ...git-branchless-resolve-flags
    --branches(-b)                                        # Print branch names attached to results
    --raw(-r)                                             # Print one commit OID per line
    --help(-h)                                            # Print help information
)

type git-branchless-record-flags = (
    ...git-branchless-message-flags
    --interactive(-i)                                     # Select hunks interactively in TUI
    --create(-c): string                                  # Create and switch to new branch first
    --detach(-d)                                          # Detach current branch before committing
    --insert(-I)                                          # Insert commit before current children
    --stash(-s)                                           # Return to previous commit after recording
    --new                                                 # Create empty commit leaving changes dirty
    --untracked: string@$GIT_BRANCHLESS_UNTRACKED         # Strategy for new untracked files
    --wrap: int                                           # Wrap commit message lines at column width
    --help(-h)                                            # Print help information
)

type git-branchless-repair-flags = (
    --no-dry-run                                          # Apply repair changes instead of previewing
    --help(-h)                                            # Print help information
)

type git-branchless-restack-flags = (
    ...git-branchless-resolve-flags
    ...git-branchless-move-opts
    --help(-h)                                            # Print help information
)

type git-branchless-reword-flags = (
    ...git-branchless-resolve-flags
    ...git-branchless-message-flags
    --force-rewrite(-f --fr)                              # Force rewording public commits
    --wrap: int                                           # Wrap commit message lines at column width
    --discard(-d)                                         # Discard existing commit message text
    --help(-h)                                            # Print help information
)

type git-branchless-smartlog-flags = (
    ...git-branchless-resolve-flags
    --event-id: int                                       # Render smartlog at historical event ID
    --reverse                                             # Display newest commits first
    --exact                                               # Omit implicit HEAD and main branch roots
    --worktrees                                           # Show linked worktrees in smartlog
    --help(-h)                                            # Print help information
)

type git-branchless-split-flags = (
    ...git-branchless-resolve-flags
    ...git-branchless-move-opts
    --before(-b)                                          # Insert extracted commit as parent
    --detach(-d)                                          # Keep descendants on original split commit
    --discard(-D)                                         # Extract changes without recommitting them
    --help(-h)                                            # Print help information
)

type git-branchless-submit-flags = (
    ...git-branchless-resolve-flags
    --forge(-F): string@$GIT_BRANCHLESS_FORGES            # Code hosting forge to submit to
    --create(-c)                                          # Create remote branches or reviews if new
    --draft(-d)                                           # Create code reviews in draft mode
    --message(-m): string                                 # Message for review create or update
    --jobs(-j): int                                       # Parallel job count (0 = all CPUs)
    --strategy(-s): string@$GIT_BRANCHLESS_STRATEGIES     # Working-copy or worktree strategy
    --dry-run(-n)                                         # Report what would be submitted
    --help(-h)                                            # Print help information
)

type git-branchless-switch-flags = (
    --interactive(-i)                                     # Interactively select target commit
    --create(-c): string                                  # Create new branch at target commit
    --force(-f)                                           # Discard conflicting local changes
    --merge(-m)                                           # Merge conflicting local changes
    --detach(-d)                                          # Switch to branch then detach HEAD
    --help(-h)                                            # Print help information
)

type git-branchless-sync-flags = (
    ...git-branchless-resolve-flags
    ...git-branchless-move-opts
    --pull(-p --update)                                   # Run git fetch before rebasing stacks
    -u                                                    # Short alias for --pull
    --help(-h)                                            # Print help information
)

type git-branchless-undo-flags = (
    --interactive(-i)                                     # Browse historical repo states in TUI
    --yes(-y)                                             # Apply undo without confirmation prompt
    --help(-h)                                            # Print help information
)

type git-branchless-test-common-flags = (
    ...git-branchless-resolve-flags
    --exec(-x): string                                    # Ad-hoc shell command to run per commit
    --command(-c): string@git-branchless-test-aliases.alias_name # Configured branchless test alias
    --verbose(-v)*                                        # Show full test command output
    --help(-h)                                            # Print help information
)

type git-branchless-test-run-flags = (
    ...git-branchless-test-common-flags
    --strategy(-s): string@$GIT_BRANCHLESS_STRATEGIES     # Working-copy or worktree execution
    --search(-S): string@$GIT_BRANCHLESS_SEARCH           # Commit graph search order
    --bisect(-b)                                          # Shorthand for --search binary
    --no-cache                                            # Bypass cached test results
    --interactive(-i)                                     # Run command in foreground interactively
    --jobs(-j): int                                       # Parallel test workers (0 = all CPUs)
)

type git-branchless-test-fix-flags = (
    ...git-branchless-test-common-flags
    ...git-branchless-move-opts
    --dry-run(-n)                                         # Preview fixes without rewriting commits
    --strategy(-s): string@$GIT_BRANCHLESS_STRATEGIES     # Working-copy or worktree execution
    --no-cache                                            # Bypass cached test results
    --jobs(-j): int                                       # Parallel workers (0 = all CPUs)
)

# --- Root & subcommands for `git branchless` ---

# Branchless commit-graph workflow for Git
@global [-C --color]
export extern "git branchless" [...git-branchless-global-flags]

# Amend the current HEAD commit and restack descendants
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git branchless amend" [...git-branchless-amend-flags]

# Gather diagnostic details for a bug report
export extern "git branchless bug-report" [
    --help(-h)                                            # Print help information
]

# Partial commit selector UI as a Git-compatible difftool
export extern "git branchless difftool" [
    --help(-h)                                            # Print help information
    left?: path                                           # Left directory or file to compare
    right?: path                                          # Right directory or file to compare
]

# Run internal branchless garbage collection
export extern "git branchless gc" [
    --help(-h)                                            # Print help information
]

# Hide commits from the smartlog
export extern "git branchless hide" [
    ...git-branchless-hide-flags
    ...revsets: git-branchless-revset                     # Commits or revsets to hide
]

# Internal Git hook entrypoints managed by git-branchless
export extern "git branchless hook" [
    --help(-h)                                            # Print help information
]

export extern "git branchless hook detect-empty-commit" [
    --help(-h)                                            # Print help information
    old_commit_oid: string                                # Commit OID being checked for emptiness
]

export extern "git branchless hook pre-auto-gc" [
    --help(-h)                                            # Print help information
]

export extern "git branchless hook post-applypatch" [
    --help(-h)                                            # Print help information
]

export extern "git branchless hook post-checkout" [
    --help(-h)                                            # Print help information
    previous_commit: string                               # Previous HEAD commit OID
    current_commit: string                                # Current HEAD commit OID
    is_branch_checkout: int                               # 1 for branch checkout, 0 for file
]

export extern "git branchless hook post-commit" [
    --help(-h)                                            # Print help information
]

export extern "git branchless hook post-merge" [
    --help(-h)                                            # Print help information
    is_squash_merge: int                                  # 1 for squash merge, 0 otherwise
]

export extern "git branchless hook post-rewrite" [
    --help(-h)                                            # Print help information
    rewrite_type: string@$GIT_BRANCHLESS_REWRITE_TYPES    # Rewrite trigger (amend or rebase)
]

export extern "git branchless hook reference-transaction" [
    --help(-h)                                            # Print help information
    transaction_state: string@$GIT_BRANCHLESS_TX_STATES   # Reference transaction state
]

export extern "git branchless hook register-extra-post-rewrite-hook" [
    --help(-h)                                            # Print help information
]

export extern "git branchless hook skip-upstream-applied-commit" [
    --help(-h)                                            # Print help information
    commit_oid: string                                    # Skipped commit OID
]

# Initialize or uninstall git-branchless in this repository
@at-most-one [--uninstall --main-branch]
export extern "git branchless init" [...git-branchless-init-flags]

# Install git-branchless man pages into target directory
export extern "git branchless install-man-pages" [
    --help(-h)                                            # Print help information
    man_dir: directory                                    # Base man directory (e.g. /usr/share/man)
]

# Move a commit or subtree of commits to a new destination
@at-most-one [--source --base --exact]
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
@at-most-one [--fixup --insert]
@at-most-one [--fixup --reparent]
@at-most-one [--dry-run --on-disk]
export extern "git branchless move" [...git-branchless-move-cmd-flags]

# Move forward to a child commit in the current stack
@at-most-one [--oldest --newest --interactive]
@at-most-one [--merge --force]
export extern "git branchless next" [
    ...git-branchless-traverse-flags
    num_commits?: int                                     # Number of commits or branches to advance
]

# Move backward to an ancestor commit in the current stack
@at-most-one [--oldest --newest --interactive]
@at-most-one [--merge --force]
export extern "git branchless prev" [
    ...git-branchless-traverse-flags
    num_commits?: int                                     # Number of commits or branches to step back
]

# Query the commit graph with a revset expression
@at-most-one [--branches --raw]
export extern "git branchless query" [
    ...git-branchless-query-flags
    revset: git-branchless-revset                         # Revset query to evaluate
]

# Create a commit, optionally selecting changes interactively
@at-most-one [--message --fixup]
@at-most-one [--create --detach]
@at-most-one [--stash --create]
@at-most-one [--stash --detach]
@at-most-one [--new --stash]
@at-most-one [--interactive --untracked]
@at-most-one [--interactive --wrap]
export extern "git branchless record" [...git-branchless-record-flags]

# Reconcile internal event log invariants with Git repository state
export extern "git branchless repair" [...git-branchless-repair-flags]

# Rebase commits abandoned by an earlier rewrite
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git branchless restack" [
    ...git-branchless-restack-flags
    ...revsets: git-branchless-revset                     # Abandoned commits to restack
]

# Edit commit messages for one or more commits
@at-most-one [--message --fixup]
@at-most-one [--discard --message]
@at-most-one [--discard --fixup]
export extern "git branchless reword" [
    ...git-branchless-reword-flags
    ...revsets: git-branchless-revset                     # Commits to reword (default: @)
]

# Display a graph of commits you have recently worked on
export extern "git branchless smartlog" [
    ...git-branchless-smartlog-flags
    revset?: git-branchless-revset                        # Optional revset of commits to render
]

# Create or restore working-copy snapshots
export extern "git branchless snapshot" [
    --help(-h)                                            # Print help information
]

export extern "git branchless snapshot create" [
    --help(-h)                                            # Print help information
]

export extern "git branchless snapshot restore" [
    --help(-h)                                            # Print help information
    snapshot_oid: string                                  # Snapshot commit hash to restore
]

# Split files out of an existing commit
@at-most-one [--discard --detach]
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git branchless split" [
    ...git-branchless-split-flags
    revset: git-branchless-revset                         # Single commit to split
    file: path                                            # First file to extract from commit
    ...files: path                                        # Additional files to extract
]

# Push or submit commit stacks to a remote forge
export extern "git branchless submit" [
    ...git-branchless-submit-flags
    ...revsets: git-branchless-revset                     # Commits to submit (default: stack())
]

# Switch to a branch or commit
@at-most-one [--force --merge]
export extern "git branchless switch" [
    ...git-branchless-switch-flags
    target?: git-branchless-revset                        # Target commit, branch, or filter text
]

# Rebase local commit stacks onto the main branch
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git branchless sync" [
    ...git-branchless-sync-flags
    ...revsets: git-branchless-revset                     # Stacks to sync (default: draft())
]

# Run, inspect, fix, or clean commands across a set of commits
export extern "git branchless test" [
    --help(-h)                                            # Print help information
]

export extern "git branchless test clean" [
    ...git-branchless-resolve-flags
    --help(-h)                                            # Print help information
    revset?: git-branchless-revset                        # Commits whose cached results to clear
]

@at-most-one [--exec --command]
@at-most-one [--bisect --search]
export extern "git branchless test run" [
    ...git-branchless-test-run-flags
    revset?: git-branchless-revset                        # Commits to test (default: stack() | @)
]

@at-most-one [--exec --command]
export extern "git branchless test show" [
    ...git-branchless-test-common-flags
    revset?: git-branchless-revset                        # Commits to show results for
]

@at-most-one [--exec --command]
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git branchless test fix" [
    ...git-branchless-test-fix-flags
    revset?: git-branchless-revset                        # Commits to rewrite with command
]

# Browse or return to an earlier state of the repository
export extern "git branchless undo" [...git-branchless-undo-flags]

# Unhide previously hidden commits in the smartlog
export extern "git branchless unhide" [
    ...git-branchless-unhide-flags
    ...revsets: git-branchless-revset                     # Commits or revsets to unhide
]

# Wrap a Git command inside a branchless event transaction
@options-first
export extern "git branchless wrap" [
    --git-executable: path                                # Custom git binary to invoke
    --help(-h)                                            # Print help information
    ...git_args: string                                   # Git subcommand and arguments to wrap
]

# --- Standalone `git-branchless` declarations sharing spreads ---

@global [-C --color]
export extern git-branchless [...git-branchless-global-flags]

@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git-branchless amend" [...git-branchless-amend-flags]

export extern "git-branchless bug-report" [
    --help(-h)                                            # Print help information
]

export extern "git-branchless difftool" [
    --help(-h)                                            # Print help information
    left?: path                                           # Left directory or file to compare
    right?: path                                          # Right directory or file to compare
]

export extern "git-branchless gc" [
    --help(-h)                                            # Print help information
]

export extern "git-branchless hide" [
    ...git-branchless-hide-flags
    ...revsets: git-branchless-revset                     # Commits or revsets to hide
]

export extern "git-branchless hook" [
    --help(-h)                                            # Print help information
]

export extern "git-branchless hook detect-empty-commit" [
    --help(-h)                                            # Print help information
    old_commit_oid: string                                # Commit OID being checked for emptiness
]

export extern "git-branchless hook pre-auto-gc" [
    --help(-h)                                            # Print help information
]

export extern "git-branchless hook post-applypatch" [
    --help(-h)                                            # Print help information
]

export extern "git-branchless hook post-checkout" [
    --help(-h)                                            # Print help information
    previous_commit: string                               # Previous HEAD commit OID
    current_commit: string                                # Current HEAD commit OID
    is_branch_checkout: int                               # 1 for branch checkout, 0 for file
]

export extern "git-branchless hook post-commit" [
    --help(-h)                                            # Print help information
]

export extern "git-branchless hook post-merge" [
    --help(-h)                                            # Print help information
    is_squash_merge: int                                  # 1 for squash merge, 0 otherwise
]

export extern "git-branchless hook post-rewrite" [
    --help(-h)                                            # Print help information
    rewrite_type: string@$GIT_BRANCHLESS_REWRITE_TYPES    # Rewrite trigger (amend or rebase)
]

export extern "git-branchless hook reference-transaction" [
    --help(-h)                                            # Print help information
    transaction_state: string@$GIT_BRANCHLESS_TX_STATES   # Reference transaction state
]

export extern "git-branchless hook register-extra-post-rewrite-hook" [
    --help(-h)                                            # Print help information
]

export extern "git-branchless hook skip-upstream-applied-commit" [
    --help(-h)                                            # Print help information
    commit_oid: string                                    # Skipped commit OID
]

@at-most-one [--uninstall --main-branch]
export extern "git-branchless init" [...git-branchless-init-flags]

export extern "git-branchless install-man-pages" [
    --help(-h)                                            # Print help information
    man_dir: directory                                    # Base man directory (e.g. /usr/share/man)
]

@at-most-one [--source --base --exact]
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
@at-most-one [--fixup --insert]
@at-most-one [--fixup --reparent]
@at-most-one [--dry-run --on-disk]
export extern "git-branchless move" [...git-branchless-move-cmd-flags]

@at-most-one [--oldest --newest --interactive]
@at-most-one [--merge --force]
export extern "git-branchless next" [
    ...git-branchless-traverse-flags
    num_commits?: int                                     # Number of commits or branches to advance
]

@at-most-one [--oldest --newest --interactive]
@at-most-one [--merge --force]
export extern "git-branchless prev" [
    ...git-branchless-traverse-flags
    num_commits?: int                                     # Number of commits or branches to step back
]

@at-most-one [--branches --raw]
export extern "git-branchless query" [
    ...git-branchless-query-flags
    revset: git-branchless-revset                         # Revset query to evaluate
]

@at-most-one [--message --fixup]
@at-most-one [--create --detach]
@at-most-one [--stash --create]
@at-most-one [--stash --detach]
@at-most-one [--new --stash]
@at-most-one [--interactive --untracked]
@at-most-one [--interactive --wrap]
export extern "git-branchless record" [...git-branchless-record-flags]

export extern "git-branchless repair" [...git-branchless-repair-flags]

@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git-branchless restack" [
    ...git-branchless-restack-flags
    ...revsets: git-branchless-revset                     # Abandoned commits to restack
]

@at-most-one [--message --fixup]
@at-most-one [--discard --message]
@at-most-one [--discard --fixup]
export extern "git-branchless reword" [
    ...git-branchless-reword-flags
    ...revsets: git-branchless-revset                     # Commits to reword (default: @)
]

export extern "git-branchless smartlog" [
    ...git-branchless-smartlog-flags
    revset?: git-branchless-revset                        # Optional revset of commits to render
]

export extern "git-branchless snapshot" [
    --help(-h)                                            # Print help information
]

export extern "git-branchless snapshot create" [
    --help(-h)                                            # Print help information
]

export extern "git-branchless snapshot restore" [
    --help(-h)                                            # Print help information
    snapshot_oid: string                                  # Snapshot commit hash to restore
]

@at-most-one [--discard --detach]
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git-branchless split" [
    ...git-branchless-split-flags
    revset: git-branchless-revset                         # Single commit to split
    file: path                                            # First file to extract from commit
    ...files: path                                        # Additional files to extract
]

export extern "git-branchless submit" [
    ...git-branchless-submit-flags
    ...revsets: git-branchless-revset                     # Commits to submit (default: stack())
]

@at-most-one [--force --merge]
export extern "git-branchless switch" [
    ...git-branchless-switch-flags
    target?: git-branchless-revset                        # Target commit, branch, or filter text
]

@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git-branchless sync" [
    ...git-branchless-sync-flags
    ...revsets: git-branchless-revset                     # Stacks to sync (default: draft())
]

export extern "git-branchless test" [
    --help(-h)                                            # Print help information
]

export extern "git-branchless test clean" [
    ...git-branchless-resolve-flags
    --help(-h)                                            # Print help information
    revset?: git-branchless-revset                        # Commits whose cached results to clear
]

@at-most-one [--exec --command]
@at-most-one [--bisect --search]
export extern "git-branchless test run" [
    ...git-branchless-test-run-flags
    revset?: git-branchless-revset                        # Commits to test (default: stack() | @)
]

@at-most-one [--exec --command]
export extern "git-branchless test show" [
    ...git-branchless-test-common-flags
    revset?: git-branchless-revset                        # Commits to show results for
]

@at-most-one [--exec --command]
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git-branchless test fix" [
    ...git-branchless-test-fix-flags
    revset?: git-branchless-revset                        # Commits to rewrite with command
]

export extern "git-branchless undo" [...git-branchless-undo-flags]

export extern "git-branchless unhide" [
    ...git-branchless-unhide-flags
    ...revsets: git-branchless-revset                     # Commits or revsets to unhide
]

@options-first
export extern "git-branchless wrap" [
    --git-executable: path                                # Custom git binary to invoke
    --help(-h)                                            # Print help information
    ...git_args: string                                   # Git subcommand and arguments to wrap
]

# --- Non-colliding top-level `git <alias>` declarations installed by `git-branchless init` ---
# (`git sync` and `git undo` are git-extras commands, which git runs before an alias of the same name.)

# Display a graph of commits you have recently worked on (`git-branchless smartlog`)
export extern "git smartlog" [
    ...git-branchless-smartlog-flags
    revset?: git-branchless-revset                        # Optional revset of commits to render
]

# Shorthand alias for `git smartlog` (`git-branchless smartlog`)
export extern "git sl" [
    ...git-branchless-smartlog-flags
    revset?: git-branchless-revset                        # Optional revset of commits to render
]

# Hide commits from the smartlog (`git-branchless hide`)
export extern "git hide" [
    ...git-branchless-hide-flags
    ...revsets: git-branchless-revset                     # Commits or revsets to hide
]

# Unhide previously hidden commits (`git-branchless unhide`)
export extern "git unhide" [
    ...git-branchless-unhide-flags
    ...revsets: git-branchless-revset                     # Commits or revsets to unhide
]

# Move backward to an ancestor commit (`git-branchless prev`)
@at-most-one [--oldest --newest --interactive]
@at-most-one [--merge --force]
export extern "git prev" [
    ...git-branchless-traverse-flags
    num_commits?: int                                     # Number of commits or branches to step back
]

# Move forward to a child commit (`git-branchless next`)
@at-most-one [--oldest --newest --interactive]
@at-most-one [--merge --force]
export extern "git next" [
    ...git-branchless-traverse-flags
    num_commits?: int                                     # Number of commits or branches to advance
]

# Move a commit or subtree of commits (`git-branchless move`)
@at-most-one [--source --base --exact]
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
@at-most-one [--fixup --insert]
@at-most-one [--fixup --reparent]
@at-most-one [--dry-run --on-disk]
export extern "git move" [...git-branchless-move-cmd-flags]

# Rebase commits abandoned by an earlier rewrite (`git-branchless restack`)
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git restack" [
    ...git-branchless-restack-flags
    ...revsets: git-branchless-revset                     # Abandoned commits to restack
]

# Create a commit, optionally interactively (`git-branchless record`)
@at-most-one [--message --fixup]
@at-most-one [--create --detach]
@at-most-one [--stash --create]
@at-most-one [--stash --detach]
@at-most-one [--new --stash]
@at-most-one [--interactive --untracked]
@at-most-one [--interactive --wrap]
export extern "git record" [...git-branchless-record-flags]

# Edit commit messages (`git-branchless reword`)
@at-most-one [--message --fixup]
@at-most-one [--discard --message]
@at-most-one [--discard --fixup]
export extern "git reword" [
    ...git-branchless-reword-flags
    ...revsets: git-branchless-revset                     # Commits to reword (default: @)
]

# Amend HEAD and restack descendants (`git-branchless amend`)
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git amend" [...git-branchless-amend-flags]

# Switch to a branch or commit (`git-branchless switch`)
@at-most-one [--force --merge]
export extern "git sw" [
    ...git-branchless-switch-flags
    target?: git-branchless-revset                        # Target commit, branch, or filter text
]

# Run, inspect, fix, or clean tests across commits (`git-branchless test`)
export extern "git test" [
    --help(-h)                                            # Print help information
]

export extern "git test clean" [
    ...git-branchless-resolve-flags
    --help(-h)                                            # Print help information
    revset?: git-branchless-revset                        # Commits whose cached results to clear
]

@at-most-one [--exec --command]
@at-most-one [--bisect --search]
export extern "git test run" [
    ...git-branchless-test-run-flags
    revset?: git-branchless-revset                        # Commits to test (default: stack() | @)
]

@at-most-one [--exec --command]
export extern "git test show" [
    ...git-branchless-test-common-flags
    revset?: git-branchless-revset                        # Commits to show results for
]

@at-most-one [--exec --command]
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git test fix" [
    ...git-branchless-test-fix-flags
    revset?: git-branchless-revset                        # Commits to rewrite with command
]

# Push or submit commit stacks to a remote forge (`git-branchless submit`)
export extern "git submit" [
    ...git-branchless-submit-flags
    ...revsets: git-branchless-revset                     # Commits to submit (default: stack())
]

# Query the commit graph with a revset expression (`git-branchless query`)
@at-most-one [--branches --raw]
export extern "git query" [
    ...git-branchless-query-flags
    revset: git-branchless-revset                         # Revset query to evaluate
]

# Split files out of an existing commit (`git-branchless split`)
@at-most-one [--discard --detach]
@at-most-one [--in-memory --on-disk]
@at-most-one [--in-memory --merge]
@at-most-one [--reparent --merge]
export extern "git split" [
    ...git-branchless-split-flags
    revset: git-branchless-revset                         # Single commit to split
    file: path                                            # First file to extract from commit
    ...files: path                                        # Additional files to extract
]
