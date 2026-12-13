# Completions for Stacked Git (`stg`), in the completion language.

const STG_COLORS = {
    auto: "Colorize output when writing to a terminal"
    always: "Unconditionally enable colored output"
    ansi: "Force ANSI color escape sequences"
    never: "Disable colored output"
}

const STG_CONFLICTS = {
    allow: "Push patches leaving conflict markers in worktree"
    disallow: "Stop before any patch that would cause conflicts"
}

const STG_COMPLETION_STYLES = {
    name-only: "List one command or alias name per line"
    asciidoc: "Format list as AsciiDoc definitions"
    fish: "Format list for Fish completion scripts"
    zsh: "Format list for Zsh completion scripts"
}

const STG_THREAD_STYLES = {
    shallow: "Every email replies to the series head"
    deep: "Every email replies to the preceding email"
}

const STG_SEND_CONFIRM = {
    always: "Always confirm recipients before sending"
    never: "Never confirm before sending"
    cc: "Confirm when patch addresses were auto-added to Cc"
    compose: "Confirm before sending first message with --compose"
    auto: "Equivalent to cc + compose confirmation"
}

const STG_HELP_COMMANDS = {
    branch: "Branch operations: switch, list, create, rename, delete"
    clean: "Delete empty patches from the series"
    commit: "Finalize patches into the stack base"
    completion: "Support for shell completions and man pages"
    delete: "Delete patches from the series"
    diff: "Show a diff or diffstat"
    edit: "Edit a patch description, author, or diff"
    email: "Format and send patches as email"
    export: "Export patches to a directory"
    files: "Show files modified by a patch"
    float: "Push patches to the top, even if applied"
    fold: "Fold a GNU diff file into the current patch"
    goto: "Push or pop patches to reach target patch"
    hide: "Hide patches in the series"
    id: "Print git hash of a StGit revision"
    import: "Import patches from diff, mail, mbox, or series"
    init: "Initialize a StGit stack on a branch"
    log: "Display or clear the stack state changelog"
    name: "Print patch name of a StGit revision"
    new: "Create a new patch at top of the stack"
    next: "Print the name of the next unapplied patch"
    patches: "Show applied patches modifying given paths"
    pick: "Import a patch from another branch or commit"
    pop: "Pop (unapply) one or more applied patches"
    prev: "Print the name of the previous applied patch"
    pull: "Pull changes from a remote repository"
    push: "Push (apply) one or more unapplied patches"
    rebase: "Move the stack base to another point in history"
    redo: "Undo the last undo operation"
    refresh: "Incorporate worktree/index changes into patch"
    rename: "Rename a patch in the series"
    repair: "Repair stack metadata after plain git commands"
    reset: "Reset the patch stack to an earlier state"
    series: "Display the patch series"
    show: "Show patch commit log and diff"
    sink: "Move patches deeper down the stack"
    spill: "Spill changes from topmost patch to worktree"
    squash: "Squash two or more patches into one"
    sync: "Synchronize patches with a branch or series"
    top: "Print the name of the topmost applied patch"
    uncommit: "Convert regular Git commits into StGit patches"
    undo: "Undo the last stack operation"
    unhide: "Unhide hidden patches in the series"
    version: "Print version information and exit"
}

# Run git quietly without optional locks or terminal prompts.
def --wrapped stg-git [...args: string]: nothing -> string {
    let res = with-env {GIT_TERMINAL_PROMPT: '0'} {
        '' | ^git --no-optional-locks ...$args | complete
    }
    if $res.exit_code == 0 { $res.stdout } else { '' }
}

# User-configured `stgit.alias.<name>` command aliases (non-shell aliases expand via `@expand`).
@refresh 1min --watch [.git/config]
def stg-aliases []: nothing -> table<name: string, expansion: string, description: string> {
    stg-git config --get-regexp '^stgit\.alias\.'
    | lines
    | parse --regex '^stgit\.alias\.(?<name>\S+)\s+(?<cmd>.+)$'
    | where {|r| not ($r.cmd | str starts-with '!') }
    | each {|r| {name: $r.name, expansion: $r.cmd, description: $"Alias for stg ($r.cmd)"} }
}

# Local branches plus `-` / `@{-1}` previous-checkout shorthands.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def stg-branches []: nothing -> table<branch: string, description: string> {
    let local = (
        stg-git for-each-ref --format '%(refname:lstrip=2)%09%(contents:subject)' refs/heads
        | lines
        | parse "{branch}\t{description}"
        | where {|r| not ($r.branch | str ends-with '.stgit') }
    )
    $local | append [{branch: "-", description: "Previously checked-out branch (@{-1})"}] | uniq-by branch
}

# Configured Git remotes for `stg pull`.
@refresh 1min --watch [.git/config]
def stg-remotes []: nothing -> table<remote: string, description: string> {
    stg-git remote --verbose
    | lines
    | parse --regex '^(?<remote>\S+)\s+(?<description>.+) \(fetch\)$'
    | uniq-by remote
}

# Patches in the active or `--branch` / `--ref-branch` stack (`stg series`, with `.git/refs/patches` fallback).
@refresh 10sec --watch [.git/HEAD .git/refs]
def stg-patches [
    --branch(-b): string
    --ref-branch(-B): string
]: nothing -> table<patch: string, kind: string, description: string> {
    let target_branch = if ($branch | is-not-empty) {
        $branch
    } else if ($ref_branch | is-not-empty) {
        $ref_branch
    } else {
        ''
    }
    let b_args = if ($target_branch | is-not-empty) { [--branch $target_branch] } else { [] }

    let series_res = try {
        '' | ^stg series --all --description ...$b_args | complete
    } catch {
        {exit_code: 1, stdout: ''}
    }

    if $series_res.exit_code == 0 and ($series_res.stdout | str trim | is-not-empty) {
        return (
            $series_res.stdout
            | lines
            | parse --regex '^\s*(?<sym>[>+!-])\s+(?<patch>\S+)(?:\s+#\s*(?<description>.*))?$'
            | each {|r|
                let k = match $r.sym {
                    '>' | '+' => 'applied'
                    '-' => 'unapplied'
                    '!' => 'hidden'
                    _ => 'applied'
                }
                {patch: $r.patch, kind: $k, description: ($r.description | default '')}
            }
        )
    }

    let noprefix_res = try {
        '' | ^stg series --noprefix --all ...$b_args | complete
    } catch {
        {exit_code: 1, stdout: ''}
    }
    if $noprefix_res.exit_code == 0 and ($noprefix_res.stdout | str trim | is-not-empty) {
        return (
            $noprefix_res.stdout
            | lines
            | str trim
            | where ($it | is-not-empty)
            | each {|p| {patch: $p, kind: applied, description: "StGit patch"} }
        )
    }

    let head_branch = if ($target_branch | is-not-empty) {
        $target_branch
    } else {
        stg-git symbolic-ref --quiet --short HEAD | str trim
    }
    if ($head_branch | is-empty) {
        return []
    }
    stg-git for-each-ref --format '%(refname:lstrip=3)%09%(contents:subject)' $"refs/patches/($head_branch)"
    | lines
    | parse "{patch}\t{description}"
    | where {|r| not ($r.patch | str ends-with '.log') }
    | each {|r| {patch: $r.patch, kind: applied, description: $r.description} }
}

# Combined StGit patches, `{base}`, `@`, branches, tags, and recent commits for revision specs.
@refresh 15sec --watch [.git/HEAD .git/refs .git/packed-refs]
def stg-revs [
    --branch(-b): string
    --ref-branch(-B): string
]: nothing -> table<rev: string, description: string> {
    let specials = [
        [rev description];
        ["@" "Topmost applied patch"]
        ["{base}" "Base commit beneath the StGit patch stack"]
        ["HEAD" "Current checked-out commit"]
    ]
    let patches = (
        stg-patches --branch $branch --ref-branch $ref_branch
        | each {|p| {rev: $p.patch, description: (if ($p.description | is-not-empty) { $"[($p.kind)] ($p.description)" } else { $"($p.kind) patch" })} }
    )
    let refs = (
        stg-git for-each-ref --format '%(refname:short)%09%(contents:subject)' refs/heads refs/remotes refs/tags
        | lines
        | parse "{rev}\t{description}"
        | where {|r| not ($r.rev | str ends-with '/HEAD') and not ($r.rev | str ends-with '.stgit') }
    )
    $specials | append $patches | append $refs | uniq-by rev
}

# --- Sequence types for StGit locators, ranges, and `[branch:]patch` specs ---

# Branch locator (`main`, `-`, or `@{-N}`)
type stg-branch-loc = string@stg-branches.branch

# Patch locator (`patch`, `@`, `{base}`, with optional `~N` / `^N` offsets)
type stg-patch-loc = [patch: string@stg-patches.patch ((("~" | "^") (int)?))*]

# Patch range (`patch`, `p1..p2`, `..p2`, or `p1..`)
type stg-patch-range = [(stg-patch-loc)? (".." (stg-patch-loc)?)?]

# Single StGit or Git revision (`[branch:]patch`, `[branch:]{base}`, or Git rev)
type stg-single-rev = [(branch: string@stg-branches.branch ":")? rev: string@stg-revs.rev ((("~" | "^") (int)?))*]

# Range or single StGit/Git revision (`[branch:]p1..p2` or `rev1..rev2`)
type stg-range-rev = [
    (branch: string@stg-branches.branch ":")?
    (r1: string@stg-revs.rev ((("~" | "^") (int)?))*)?
    (".." (r2: string@stg-revs.rev ((("~" | "^") (int)?))*)?)?
]

# --- Shared option spread types ---

# Patch trailer, author, and editor options without `--message` / `--file` (`stg import`)
type stg-patch-edit-base-flags = (
    --edit(-e)                                            # Invoke editor for patch description
    --diff(-d)                                            # Show diff while editing description
    --no-verify                                           # Bypass commit-msg hook
    --signoff(-s --sign)[=]*: string                      # Add Signed-off-by trailer
    --ack[=]*: string                                     # Add Acked-by trailer
    --review[=]*: string                                  # Add Reviewed-by trailer
    --author: string                                      # Set author as "Name <email>"
    --authname: string                                    # Set author name
    --authemail: string                                   # Set author email
    --authdate: string                                    # Set author date (or "now")
    --committer-date-is-author-date(--cdiad)              # Use author date as committer date
)

# Patch edit options with `--message` and `--file` (`stg refresh`)
type stg-patch-edit-msg-flags = (
    ...stg-patch-edit-base-flags
    --message(-m): string                                 # Patch commit message
    --file(-f): path                                      # Read patch commit message from file
)

# Patch edit options with `--message`, `--file`, and `--save-template` (`stg edit`, `new`, `squash`)
type stg-patch-edit-full-flags = (
    ...stg-patch-edit-msg-flags
    --save-template: path                                 # Write description template to file
)

# Common `git diff` passthrough flag (`-O` / `--diff-opt` / `--diff-opts`)
type stg-diff-opt-flags = (
    --diff-opt(-O --diff-opts)*: string                   # Pass extra option through to git diff
)

# Common `--committer-date-is-author-date` flag and alias
type stg-cdiad-flags = (
    --committer-date-is-author-date(--cdiad)              # Use author date as committer date
)

# --- Root `stg` command ---

# Maintain a stack of patches on top of a Git branch
@global [--color]
@expand stg-aliases
export extern stg [
    -C*: directory@cwd                                    # Run as if started in directory
    --color: string@$STG_COLORS                           # When to colorize terminal output
    --version                                             # Print version information
    --help(-h)                                            # Print help information
]

# Display help for an StGit command
export extern "stg help" [
    subcommand?: string@$STG_HELP_COMMANDS                # StGit subcommand to describe
]

# --- `stg branch` (mode-flag subcommands modeled via readings) ---

# Print current branch or switch to another branch
export extern "stg branch" [
    --help(-h)                                            # Print help information
    branch?: stg-branch-loc                               # Target branch to switch to
]

# Switch to another branch merging local worktree changes
export extern "stg branch" [
    --merge                                               # Merge worktree changes into target branch
    --help(-h)                                            # Print help information
    branch: stg-branch-loc                                # Target branch to switch to
]

# List branches and their StGit stack status
export extern "stg branch" [
    --list(-l)                                            # List branches in this repository
    --help(-h)                                            # Print help information
]

# Create and switch to a new StGit-initialized branch
export extern "stg branch" [
    --create(-c): string                                  # New branch name to create
    --help(-h)                                            # Print help information
    committish?: stg-single-rev                           # Base commit for new branch
]

# Clone the current branch and its patch stack
export extern "stg branch" [
    --clone(-C)                                           # Clone current branch and stack
    --help(-h)                                            # Print help information
    new_branch?: string                                   # Name for cloned branch
]

# Rename an existing branch
export extern "stg branch" [
    --rename(-r)                                          # Rename a branch
    --help(-h)                                            # Print help information
    old_or_new: stg-branch-loc                            # Existing branch (or new name for HEAD)
    new_branch?: string                                   # New branch name when old branch is given
]

# Prevent StGit from modifying a branch
export extern "stg branch" [
    --protect(-p)                                         # Protect branch stack from changes
    --help(-h)                                            # Print help information
    branch?: stg-branch-loc                               # Branch to protect (default: current)
]

# Allow StGit to modify a previously protected branch
export extern "stg branch" [
    --unprotect(-u)                                       # Unprotect branch stack
    --help(-h)                                            # Print help information
    branch?: stg-branch-loc                               # Branch to unprotect (default: current)
]

# Delete a branch and its StGit patch stack
export extern "stg branch" [
    --delete(-D)                                          # Delete branch
    --force                                               # Delete even if patches remain
    --help(-h)                                            # Print help information
    branch?: stg-branch-loc                               # Branch to delete (default: current)
]

# Remove StGit stack metadata from a branch
export extern "stg branch" [
    --cleanup                                             # Remove StGit metadata from branch
    --force                                               # Clean up even if patches remain
    --help(-h)                                            # Print help information
    branch?: stg-branch-loc                               # Branch to clean up (default: current)
]

# Set description text for a branch
export extern "stg branch" [
    (--describe(-d) | --description)                      # Set branch description
    --help(-h)                                            # Print help information
    description: string                                   # Description text for branch
    branch?: stg-branch-loc                               # Branch to describe (default: current)
]

# --- Built-in StGit subcommands ---

# Delete empty patches from the series
export extern "stg clean" [
    --applied(-A)                                         # Delete empty applied patches
    --unapplied(-U)                                       # Delete empty unapplied patches
    --help(-h)                                            # Print help information
]

# Finalize patches into the stack base as regular Git commits
@at-most-one [--number --all]
export extern "stg commit" [
    --number(-n): int                                     # Commit N applied patches from bottom
    --all(-a)                                             # Commit all applied patches
    --allow-empty                                         # Allow empty patches to be committed
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Specific patches to commit
]

# Generate shell completions, man pages, or command listings
@global [--output]
export extern "stg completion" [
    --output(-o): path                                    # Write output to file or directory
    --help(-h)                                            # Print help information
]

export extern "stg completion bash" [
    --output(-o): path                                    # Write Bash completions to file
    --help(-h)                                            # Print help information
]

export extern "stg completion fish" [
    --output(-o): path                                    # Write Fish completions to file
    --help(-h)                                            # Print help information
]

export extern "stg completion zsh" [
    --output(-o): path                                    # Write Zsh completions to file
    --help(-h)                                            # Print help information
]

export extern "stg completion man" [
    --output(-o): directory                               # Output directory for AsciiDoc man pages
    --help(-h)                                            # Print help information
]

@global [--style]
export extern "stg completion list" [
    --style: string@$STG_COMPLETION_STYLES                # Output format style
    --help(-h)                                            # Print help information
]

export extern "stg completion list aliases" [
    --show-expansion                                      # Include alias command expansions
    --help(-h)                                            # Print help information
]

export extern "stg completion list commands" [
    --help(-h)                                            # Print help information
]

export extern "stg completion list commands-and-aliases" [
    --help(-h)                                            # Print help information
]

# Delete patches from the series
@at-most-one [--all --top --applied]
@at-most-one [--all --top --unapplied]
@at-most-one [--all --top --hidden]
export extern "stg delete" [
    --all(-a)                                             # Delete all patches in series
    --applied(-A)                                         # Delete applied patches
    --unapplied(-U)                                       # Delete unapplied patches
    --hidden(-H)                                          # Delete hidden patches
    --top(-t)                                             # Delete topmost applied patch
    --spill                                               # Keep deleted top patch changes in tree
    --branch(-b): stg-branch-loc                          # Operate on another branch
    --conflicts[=]: string@$STG_CONFLICTS                 # Push conflict handling policy
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Patches or patch ranges to delete
]

# Show diff or diffstat for working tree or revision range
export extern "stg diff" [
    ...stg-diff-opt-flags
    --range(-r): stg-range-rev                            # Revision range rev1[..[rev2]]
    --stat(-s)                                            # Show diffstat summary instead of patch
    --help(-h)                                            # Print help information
    ...paths: path                                        # Restrict diff to given file paths
]

# Edit a patch message, author, trailers, or diff
@at-most-one [--message --file --save-template]
@at-most-one [--author --authname]
@at-most-one [--author --authemail]
export extern "stg edit" [
    ...stg-patch-edit-full-flags
    --set-tree(-t): stg-single-rev                        # Set patch tree directly to tree-ish
    --help(-h)                                            # Print help information
    patch?: stg-patch-loc                                 # Patch to edit (default: topmost)
]

# Format and send patches as emails
export extern "stg email" [
    --help(-h)                                            # Print help information
]

# Format patches as UNIX mbox email files
@at-most-one [--numbered --no-numbered]
export extern "stg email format" [
    --branch(-b): stg-branch-loc                          # Format patches from given branch
    --all(-a)                                             # Format all applied patches
    --git-opt(-G)*: string                                # Extra option for git format-patch
    --output-directory(-o): directory                     # Directory for generated email files
    --cover-letter                                        # Generate a 0000-cover-letter.patch
    --numbered(-n)                                        # Always use [PATCH n/m] subjects
    --no-numbered(-N)                                     # Always use [PATCH] without numbers
    --start-number: int                                   # Starting patch number (default: 1)
    --reroll-count(-v): string                            # Mark series as v<n> reroll
    --rfc                                                 # Use [RFC PATCH] subject prefix
    --subject-prefix: string                              # Custom [<prefix>] subject prefix
    --quiet                                               # Suppress printing generated filenames
    --signoff(-s)                                         # Add Signed-off-by trailer
    --numbered-files                                      # Use bare numbers as output filenames
    --suffix: string                                      # Custom filename extension (e.g. .txt)
    --keep-subject(-k)                                    # Do not strip or add [PATCH] prefix
    --no-binary                                           # Omit binary diffs from emails
    --zero-commit                                         # Emit all-zero commit hash in From line
    --to*: string                                         # Add To: recipient header
    --no-to                                               # Clear To: headers added so far
    --cc*: string                                         # Add Cc: recipient header
    --no-cc                                               # Clear Cc: headers added so far
    --in-reply-to: string                                 # Message-ID for first mail reply
    --add-header*: string                                 # Arbitrary header line to add
    --attach                                              # Attach patch as multipart/mixed
    --inline                                              # Inline patch as multipart/mixed
    --thread[=]: string@$STG_THREAD_STYLES                # Enable shallow or deep threading
    --no-thread                                           # Disable message threading
    --signature: string                                   # Email signature text
    --no-signature                                        # Omit email signature
    --signature-file: path                                # Read email signature from file
    --base: stg-single-rev                                # Record prerequisite base commit info
    --progress                                            # Show progress on stderr
    --interdiff: stg-single-rev                           # Insert interdiff against previous tip
    --range-diff: stg-range-rev                           # Insert range-diff in cover letter
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Contiguous patches to format
]

# Send formatted patch files or series patches via `git send-email`
@at-most-one [--all --dump-aliases]
@at-most-one [--numbered --no-numbered]
export extern "stg email send" [
    --branch(-b): stg-branch-loc                          # Send patches from given branch
    --all(-a)                                             # Send all applied patches
    --git-opt(-G)*: string                                # Extra option for git send-email
    --from: string                                        # Sender From: address
    --to*: string                                         # Primary To: recipient address
    --cc*: string                                         # Cc: recipient address
    --bcc*: string                                        # Bcc: recipient address
    --subject: string                                     # Initial thread Subject: line
    --reply-to: string                                    # Reply-To: address
    --in-reply-to: string                                 # Message-ID to reply to
    --compose                                             # Edit introductory cover message
    --annotate                                            # Review and edit each patch in editor
    --identity: string                                    # Use sendemail.<id> config section
    --no-thread                                           # Disable In-Reply-To threading headers
    --confirm: string@$STG_SEND_CONFIRM                   # Recipient confirmation policy
    --quiet                                               # Less verbose send output
    --dry-run                                             # Do everything except send emails
    --dump-aliases                                        # Print configured email aliases and exit
    --numbered(-n)                                        # Always use [PATCH n/m] subjects
    --no-numbered(-N)                                     # Always use [PATCH] without numbers
    --start-number: int                                   # Starting patch number
    --reroll-count(-v): string                            # Mark series as v<n> reroll
    --rfc                                                 # Use [RFC PATCH] subject prefix
    --subject-prefix: string                              # Custom [<prefix>] subject prefix
    --help(-h)                                            # Print help information
    ...sources: path                                      # Patch files, directory, or patch names
]

# Export patches to a directory in unified diff format
@at-most-one [--patch --extension]
@at-most-one [--stdout --dir]
export extern "stg export" [
    ...stg-diff-opt-flags
    --branch(-b): stg-branch-loc                          # Export patches from given branch
    --dir(-d): directory                                  # Output directory for exported patches
    --patch(-p)                                           # Append .patch extension to filenames
    --extension(-e): string                               # Append custom .<ext> to filenames
    --numbered(-n)                                        # Prefix filenames with patch order number
    --template(-t): path                                  # Custom export template file
    --stdout(-s)                                          # Write exported patches to stdout
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Patches or ranges to export
]

# Show files modified by a patch
@at-most-one [--stat --bare]
export extern "stg files" [
    --stat(-s)                                            # Show diffstat for patch
    --bare                                                # Print bare filenames for scripting
    --help(-h)                                            # Print help information
    revision?: stg-single-rev                             # Target patch or StGit revision
]

# Float patches to become the topmost applied patches
export extern "stg float" [
    ...stg-cdiad-flags
    --noapply                                             # Reorder patches without reapplying
    --series(-S): path                                    # Rearrange order according to series file
    --keep(-k)                                            # Keep local working-tree changes
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Patches or ranges to float
]

# Fold a GNU diff file into the current patch
@at-most-one [--threeway --base]
export extern "stg fold" [
    --threeway(-t)                                        # Perform three-way merge onto patch base
    --base(-b): stg-single-rev                            # Apply diff onto base commit and 3-way
    --strip(-p): int                                      # Strip N leading path components
    -C: int                                               # Require N lines of matching diff context
    --reject                                              # Leave rejected hunks in .rej files
    --help(-h)                                            # Print help information
    diff_file?: path                                      # GNU diff file (default: stdin)
]

# Push or pop patches as needed to make target patch topmost
export extern "stg goto" [
    ...stg-cdiad-flags
    --keep(-k)                                            # Keep local working-tree changes
    --merged(-m)                                          # Check for patches already merged upstream
    --conflicts[=]: string@$STG_CONFLICTS                 # Push conflict handling policy
    --help(-h)                                            # Print help information
    patch: stg-patch-loc                                  # Target patch to go to
]

# Hide patches from default `stg series` output
export extern "stg hide" [
    --branch(-b): stg-branch-loc                          # Hide patches on given branch
    --help(-h)                                            # Print help information
    patch: stg-patch-range                                # Patch or patch range to hide
    ...patches: stg-patch-range                           # Additional patches to hide
]

# Print the Git object hash of an StGit revision
export extern "stg id" [
    --branch(-b): stg-branch-loc                          # Resolve patch on given branch
    --help(-h)                                            # Print help information
    revision?: stg-single-rev                             # StGit revision (e.g. [branch:]patch)
]

# Import patches from diff file, email, mbox, series, or URL
@at-most-one [--mail --mbox --series]
@at-most-one [--author --authname]
@at-most-one [--author --authemail]
export extern "stg import" [
    ...stg-patch-edit-base-flags
    --mail(-m)                                            # Import from standard email or Maildir
    --mbox(-M)                                            # Import patch series from mbox file
    --series(-S)                                          # Import patch series from series/tar file
    --url(-u)                                             # Fetch source from URL instead of file
    --name(-n): string                                    # Override imported patch name
    --strip(-p): int                                      # Strip N leading path components
    --directory: directory                                # Prepend root directory to all filenames
    --stripname(-t)                                       # Strip leading number and extension
    -C: int                                               # Require N lines of matching diff context
    --3way(-3)                                            # Attempt three-way blob merge
    --ignore(-i)                                          # Ignore already-applied patches in series
    --replace                                             # Replace unapplied patches in series
    --base(-b): stg-single-rev                            # Base commit instead of HEAD
    --reject                                              # Leave rejected hunks in .rej files
    --keep-cr                                             # Preserve CR in CRLF email lines
    --message-id                                          # Add Message-ID trailer from email header
    --help(-h)                                            # Print help information
    source?: path                                         # Patch file, directory, or URL
]

# Initialize an StGit stack on a branch
export extern "stg init" [
    --branch(-b): stg-branch-loc                          # Branch to initialize (default: current)
    --help(-h)                                            # Print help information
]

# Display or clear the stack state changelog
@at-most-one [--graphical --diff]
@at-most-one [--graphical --number]
@at-most-one [--graphical --full]
@at-most-one [--clear --diff]
@at-most-one [--clear --number]
@at-most-one [--clear --full]
@at-most-one [--clear --graphical]
export extern "stg log" [
    --branch(-b): stg-branch-loc                          # Inspect stack log of given branch
    --diff(-d)                                            # Show stack state diffs
    --number(-n): int                                     # Limit output to N log entries
    --full(-f)                                            # Show full Git commit log format
    --graphical(-g)                                       # Open stack history in gitk
    --clear                                               # Delete stack state history permanently
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Restrict log to specific patches
]

# Print the patch name corresponding to an StGit revision
export extern "stg name" [
    --branch(-b): stg-branch-loc                          # Resolve revision on given branch
    --[no-]showbranch                                     # Prefix output with branch name
    --help(-h)                                            # Print help information
    revision?: stg-single-rev                             # StGit revision to name
]

# Create a new patch on top of the stack
@at-most-one [--message --file --save-template]
@at-most-one [--refresh --save-template]
@at-most-one [--index --force]
@at-most-one [--index --submodules]
@at-most-one [--submodules --no-submodules]
@at-most-one [--author --authname]
@at-most-one [--author --authemail]
@requires [--index --force --submodules --no-submodules] [--refresh]
export extern "stg new" [
    ...stg-patch-edit-full-flags
    --name(-n): string                                    # Name for new patch (allows leading '-')
    --refresh(-r)                                         # Capture worktree or index changes in new patch
    --index(-i)                                           # Refresh new patch from Git index only
    --force(-F)                                           # Force refresh with staged and unstaged
    --[no-]submodules                                     # Include or exclude submodule changes
    --help(-h)                                            # Print help information
    patchname?: string                                    # Name for new patch
    --
    ...paths: path                                        # Paths to refresh into the new patch
]

# Print the name of the next unapplied patch
export extern "stg next" [
    --branch(-b): stg-branch-loc                          # Query stack on given branch
    --help(-h)                                            # Print help information
]

# Show applied patches that modify given files
export extern "stg patches" [
    ...stg-diff-opt-flags
    --branch(-b): stg-branch-loc                          # Query patches on given branch
    --diff(-d)                                            # Show diffs for matching patches
    --help(-h)                                            # Print help information
    ...paths: path                                        # File paths to trace across patches
]

# Import patches from another branch or commit object
@at-most-one [--revert --expose]
@at-most-one [--fold --update]
@at-most-one [--expose --fold]
@at-most-one [--expose --update]
@at-most-one [--noapply --fold]
@at-most-one [--noapply --update]
@at-most-one [--name --fold]
@at-most-one [--name --update]
@at-most-one [--parent --fold]
@at-most-one [--parent --update]
@requires [--file] [--fold]
export extern "stg pick" [
    ...stg-cdiad-flags
    --ref-branch(-B): stg-branch-loc                      # Branch to pick patches from
    --revert(-r)                                          # Import reverse of given commit
    --expose(-x)                                          # Append imported commit SHA to message
    --noapply                                             # Leave picked patch unapplied
    --name(-n): string                                    # Name for picked patch
    --parent(-p): stg-single-rev                          # Commit-ish to use as parent
    --fold                                                # Fold picked commit into current patch
    --update                                              # Fold only files already in current patch
    --file(-f)*: path                                     # Fold only given file path (with --fold)
    --help(-h)                                            # Print help information
    source: stg-range-rev                                 # Patch, range, or commit to pick
    ...sources: stg-range-rev                             # Additional patches or commits to pick
]

# Pop (unapply) one or more applied patches
@at-most-one [--all --number]
export extern "stg pop" [
    --all(-a)                                             # Pop all applied patches
    --number(-n): int                                     # Pop N patches (negative keeps |N|)
    --spill(-s)                                           # Leave popped modifications in worktree
    --keep(-k)                                            # Keep local uncommitted changes
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Specific applied patches to pop
]

# Print the name of the previous applied patch
export extern "stg prev" [
    --branch(-b): stg-branch-loc                          # Query stack on given branch
    --help(-h)                                            # Print help information
]

# Pull changes from remote and restack applied patches
@at-most-one [--nopush --merged]
export extern "stg pull" [
    --nopush(-n)                                          # Leave patches popped after pulling
    --merged(-m)                                          # Detect patches merged upstream
    --conflicts[=]: string@$STG_CONFLICTS                 # Push conflict handling policy
    --help(-h)                                            # Print help information
    repository?: string@stg-remotes.remote                # Remote repository to pull from
]

# Push (apply) one or more unapplied patches onto the stack
@at-most-one [--all --number --noapply]
@at-most-one [--noapply --set-tree]
@at-most-one [--noapply --merged]
export extern "stg push" [
    ...stg-cdiad-flags
    --all(-a)                                             # Push all unapplied patches
    --number(-n): int                                     # Push N patches (negative leaves |N|)
    --reverse                                             # Push specified patches in reverse order
    --noapply                                             # Reorder unapplied patches without applying
    --set-tree                                            # Push patches keeping exact recorded trees
    --keep(-k)                                            # Keep local working-tree changes
    --merged(-m)                                          # Detect patches already merged upstream
    --conflicts[=]: string@$STG_CONFLICTS                 # Push conflict handling policy
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Unapplied patches or ranges to push
]

# Move the stack base to a new commit in history
@at-most-one [--nopush --merged]
@at-most-one [--exec --nopush]
@at-most-one [--exec --interactive]
export extern "stg rebase" [
    ...stg-cdiad-flags
    --interactive(-i)                                     # Edit patch order/actions in editor
    --nopush(-n)                                          # Do not push patches back after rebasing
    --merged(-m)                                          # Detect patches merged into new base
    --autostash                                           # Stash dirty worktree before rebasing
    --conflicts[=]: string@$STG_CONFLICTS                 # Push conflict handling policy
    --exec(-x)*: string                                   # Shell command to run after each patch
    --help(-h)                                            # Print help information
    new_base?: stg-single-rev                             # New base commit for the stack
]

# Redo the most recent `stg undo` operation(s)
export extern "stg redo" [
    --number(-n): int                                     # Number of undo steps to redo
    --hard                                                # Discard uncommitted worktree/index edits
    --help(-h)                                            # Print help information
]

# Incorporate worktree or index changes into a patch
@at-most-one [--message --file]
@at-most-one [--index --update]
@at-most-one [--index --submodules]
@at-most-one [--index --force]
@at-most-one [--update --submodules]
@at-most-one [--submodules --no-submodules]
@at-most-one [--author --authname]
@at-most-one [--author --authemail]
export extern "stg refresh" [
    ...stg-patch-edit-msg-flags
    --update(-u)                                          # Refresh only files already in patch
    --index(-i)                                           # Refresh from Git index only
    --force(-F)                                           # Force full refresh when index is dirty
    --conflicts[=]: string@$STG_CONFLICTS                 # Push conflict handling policy
    --patch(-p): stg-patch-loc                            # Refresh named applied patch instead of top
    --annotate(-a): string                                # Annotate stack log entry with note
    --[no-]submodules                                     # Include or exclude submodule changes
    --help(-h)                                            # Print help information
    ...paths: path                                        # Limit refresh to matching paths
]

# Rename a patch in the series
export extern "stg rename" [
    --branch(-b): stg-branch-loc                          # Rename patch on given branch
    --help(-h)                                            # Print help information
    old_or_new: string@stg-patches.patch                  # Old patch name (or new name for top)
    new_patch?: string                                    # New patch name when old patch is given
]

# Reconcile StGit stack metadata after direct `git` commands
export extern "stg repair" [
    --help(-h)                                            # Print help information
]

# Reset the patch stack to a historical stack-log state
export extern "stg reset" [
    --hard                                                # Discard worktree and index changes
    --help(-h)                                            # Print help information
    state?: stg-single-rev                                # Historical stack state commit-ish
    ...patches: stg-patch-range                           # Restrict reset to specific patches
]

# Display the patch series in stack order
@at-most-one [--all --short]
@at-most-one [--all --applied]
@at-most-one [--all --unapplied]
@at-most-one [--all --hidden]
@at-most-one [--count --description]
@at-most-one [--count --author]
@at-most-one [--count --empty]
@at-most-one [--count --showbranch]
@at-most-one [--count --no-prefix]
export extern "stg series" [
    --branch(-b): stg-branch-loc                          # Display series of given branch
    --all(-a)                                             # Show all patches including hidden
    --short(-s)[=]: int                                   # Show only N patches around topmost
    --applied(-A)                                         # Show applied patches only
    --unapplied(-U)                                       # Show unapplied patches only
    --hidden(-H)                                          # Show hidden patches only
    --missing(-m): stg-branch-loc                         # Show patches in branch missing here
    --[no-]author                                         # Show author name for each patch
    --count(-c)                                           # Print count of selected patches
    --commit-id(-i)[=]: string                            # Show full or N-char commit SHA
    --no-commit-id                                        # Hide commit IDs
    --[no-]description(-d)                                # Show short commit subject per patch
    --[no-]empty(-e)                                      # Mark empty patches with 0 prefix
    --no-prefix(-P --noprefix)                            # Omit +, >, -, ! status prefixes
    --prefix                                              # Show patch status prefixes
    --[no-]indices(-I)                                    # Display absolute patch indices
    --[no-]offsets(-O)                                    # Display relative offsets from top
    --[no-]reverse(-r)                                    # Display stack top-to-bottom
    --[no-]showbranch                                     # Prefix patch names with branch:
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Specific patches or ranges to list
]

# Show commit log and diff for one or more patches
export extern "stg show" [
    ...stg-diff-opt-flags
    --patch(-p)*: stg-range-rev                           # Explicit patch or revision to show
    --branch(-b): stg-branch-loc                          # Show patches on given branch
    --stat(-s)                                            # Show diffstat summary instead of patch
    --applied(-A)                                         # Show all applied patches
    --unapplied(-U)                                       # Show all unapplied patches
    --hidden(-H)                                          # Show all hidden patches
    --help(-h)                                            # Print help information
    ...revisions: stg-range-rev                           # Patches or Git revisions to show
    --
    ...paths: path                                        # Restrict diff output to given paths
]

# Move patches deeper toward the bottom of the stack
@at-most-one [--below --above]
@at-most-one [--below --above]
export extern "stg sink" [
    ...stg-cdiad-flags
    --nopush(-n)                                          # Do not push other patches back after
    --below(-t --to): stg-patch-loc                       # Place sunk patches below target patch
    --above(-T): stg-patch-loc                            # Place sunk patches above target patch
    --keep(-k)                                            # Keep local working-tree changes
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Patches to sink (default: topmost)
]

# Spill changes from topmost patch back into index and worktree
export extern "stg spill" [
    ...stg-cdiad-flags
    --annotate(-a): string                                # Annotate stack log entry with note
    --reset(-r)                                           # Reset index so changes stay unstaged
    --help(-h)                                            # Print help information
    ...paths: path                                        # Spill only matching file paths
]

# Squash two or more patches into a single patch
@at-most-one [--message --file --save-template]
@at-most-one [--author --authname]
@at-most-one [--author --authemail]
export extern "stg squash" [
    ...stg-patch-edit-full-flags
    --name(-n): string                                    # Name for resulting squashed patch
    --help(-h)                                            # Print help information
    patch: stg-patch-range                                # Patches or range to squash
    ...patches: stg-patch-range                           # Additional patches to squash
]

# Synchronize patches via 3-way merge with another branch or series
export extern "stg sync" [
    (--ref-branch(-B): stg-branch-loc | --series(-S): path) # Source branch or series file
    ...stg-cdiad-flags
    --all(-a)                                             # Synchronize all applied patches
    --help(-h)                                            # Print help information
    ...patches: stg-patch-range                           # Specific patches to synchronize
]

# Print the name of the topmost applied patch
export extern "stg top" [
    --branch(-b): stg-branch-loc                          # Query stack on given branch
    --help(-h)                                            # Print help information
]

# Convert regular Git commits at stack base into StGit patches
@at-most-one [--number --to]
export extern "stg uncommit" [
    --number(-n): int                                     # Uncommit N regular commits
    --to(-t): stg-single-rev                              # Uncommit all commits down to commit
    --exclusive(-x)                                       # Exclude the --to commit itself
    --help(-h)                                            # Print help information
    ...patchnames: string                                 # Patch names (or prefix with -n)
]

# Undo the last StGit stack-modifying operation(s)
export extern "stg undo" [
    --number(-n): int                                     # Undo the last N stack operations
    --hard                                                # Discard uncommitted worktree/index edits
    --help(-h)                                            # Print help information
]

# Unhide hidden patches so they appear in `stg series` again
export extern "stg unhide" [
    --branch(-b): stg-branch-loc                          # Unhide patches on given branch
    --help(-h)                                            # Print help information
    patch: stg-patch-range                                # Hidden patch or range to unhide
    ...patches: stg-patch-range                           # Additional hidden patches to unhide
]

# Print StGit version information
export extern "stg version" [
    --short(-s)                                           # Show abbreviated version number
    --help(-h)                                            # Print help information
]

# --- Built-in default StGit shell aliases ---

# Stage file contents into the Git index (`!git add`)
export extern "stg add" [
    ...paths: path                                        # Files or directories to stage
]

# Move or rename tracked files (`!git mv`)
export extern "stg mv" [
    source: path                                          # Source file or directory
    destination: path                                     # Destination file or directory
]

# Mark conflicted file paths as resolved (`!git add`)
export extern "stg resolved" [
    ...paths: path                                        # Conflicted paths to mark resolved
]

# Remove files from the working tree and index (`!git rm`)
export extern "stg rm" [
    ...paths: path                                        # Files to remove
]

# Show short working-tree status (`!git status -s`)
export extern "stg status" [
    ...paths: path                                        # Optional pathspecs to inspect
]
