# Completions for git-extras, in the completion language.
#
# Models all 79 `git-extras` subcommands (plus nested subcommands and `bug` /
# `chore` / `refactor` / `back` / `twig` workflow commands) purely as
# `export extern "git <cmd>"` declarations without touching `git-completions.nu`
# or colliding with any of the built-in `git` subcommands.

const GIT_EXTRAS_SUMMARY_STYLES = {
    tabular: "Two-line pipe-separated table with header row"
    oneline: "Single-line slash-separated repository summary"
}

const GIT_EXTRAS_REAUTHOR_TYPES = {
    both: "Rewrite both author and committer identities"
    author: "Rewrite commit author identities only"
    committer: "Rewrite committer identities only"
}

const GIT_EXTRAS_SEMVER = {
    major: "Increment major version (X.0.0)"
    minor: "Increment minor version (x.Y.0)"
    patch: "Increment patch version (x.y.Z)"
}

const GIT_EXTRAS_STANDUP_FORMATS = {
    gpg: "Include GPG signature verification info"
    authordate: "Display author date instead of committer date"
}

const GIT_EXTRAS_DATE_FORMATS = {
    relative: "Show dates relative to current time"
    local: "Show timestamps in local timezone"
    default: "Show timestamps in author timezone"
    iso: "ISO 8601-like YYYY-MM-DD HH:MM:SS format"
    iso-strict: "Strict ISO 8601 format"
    rfc: "RFC 2822 date format"
    short: "YYYY-MM-DD date only"
    raw: "Internal Git seconds-since-epoch format"
    human: "Compact human-friendly date format"
    unix: "UNIX epoch seconds"
}

# Run git quietly without optional locks or interactive prompts.
def --wrapped git-extras-git [git_dir: any, work_tree: any, ...args: string]: nothing -> string {
    let globals = (
        (if $git_dir != null { [--git-dir $git_dir] } else { [] })
        | append (if $work_tree != null { [--work-tree $work_tree] } else { [] })
    )
    let res = with-env {GIT_TERMINAL_PROMPT: '0'} {
        '' | ^git --no-optional-locks ...$globals ...$args | complete
    }
    if $res.exit_code == 0 { $res.stdout } else { '' }
}

# Local and remote branches.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-extras-branches [--git-dir: string, --work-tree: string]: nothing -> table<branch: string, kind: string, description: string> {
    git-extras-git $git_dir $work_tree for-each-ref --format '%(refname)%09%(refname:lstrip=2)%09%(contents:subject)' refs/heads refs/remotes
    | lines
    | parse "{ref}\t{branch}\t{description}"
    | where {|r| not ($r.ref | str ends-with '/HEAD') }
    | each {|r|
        let k = if ($r.ref | str starts-with 'refs/heads/') { 'local' } else { 'remote' }
        {branch: $r.branch, kind: $k, description: $r.description}
    }
}

# Feature/topic branch suffixes (stripping `feature/`, `bug/`, `chore/`, `refactor/`).
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-extras-feature-branches [--git-dir: string, --work-tree: string]: nothing -> table<branch: string, description: string> {
    git-extras-git $git_dir $work_tree for-each-ref --format '%(refname:lstrip=2)%09%(contents:subject)' refs/heads
    | lines
    | parse "{name}\t{description}"
    | each {|r|
        let short = ($r.name | str replace --regex '^(feature|bug|chore|refactor)/' '')
        [{branch: $short, description: $r.description} {branch: $r.name, description: $r.description}]
    }
    | flatten
    | uniq-by branch
}

# Tags sorted newest first.
@refresh 1min --watch [.git/refs .git/packed-refs]
def git-extras-tags [--git-dir: string, --work-tree: string]: nothing -> table<tag: string, description: string> {
    git-extras-git $git_dir $work_tree for-each-ref --sort=-creatordate --format '%(refname:lstrip=2)%09%(contents:subject)' refs/tags
    | lines
    | parse "{tag}\t{description}"
}

# Configured Git remotes with fetch URLs.
@refresh 1min --watch [.git/config]
def git-extras-remotes [--git-dir: string, --work-tree: string]: nothing -> table<remote: string, description: string> {
    git-extras-git $git_dir $work_tree remote --verbose
    | lines
    | parse --regex '^(?<remote>\S+)\s+(?<description>.+) \(fetch\)$'
    | uniq-by remote
}

# Branches, tags, HEAD, and recent commit hashes.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-extras-commits [--git-dir: string, --work-tree: string]: nothing -> table<rev: string, description: string> {
    let refs = (
        git-extras-git $git_dir $work_tree for-each-ref --format '%(refname:short)%09%(contents:subject)' refs/heads refs/remotes refs/tags
        | lines
        | parse "{rev}\t{description}"
        | where {|r| not ($r.rev | str ends-with '/HEAD') }
    )
    let log = (
        git-extras-git $git_dir $work_tree log -n 30 '--format=%h%x09%s'
        | lines
        | parse "{rev}\t{description}"
    )
    [{rev: HEAD, description: "Current checked-out commit"}]
    | append $refs
    | append $log
    | uniq-by rev
}

# Commit authors and emails (`author` and `email` columns join in `git coauthor`).
@refresh 2min --watch [.git/HEAD .git/refs]
def git-extras-authors [--git-dir: string, --work-tree: string]: nothing -> table<author: string, email: string> {
    git-extras-git $git_dir $work_tree log -n 250 '--format=%aN%x09%aE'
    | lines
    | parse "{author}\t{email}"
    | uniq
}

# Authors plus `"all"` for `git standup -a`.
@refresh 2min --watch [.git/HEAD .git/refs]
def git-extras-standup-authors [--git-dir: string, --work-tree: string]: nothing -> table<author: string, description: string> {
    [{author: all, description: "Include commits from all authors"}]
    | append (
        git-extras-authors --git-dir $git_dir --work-tree $work_tree
        | each {|r| {author: $r.author, description: $r.email} }
    )
    | uniq-by author
}

# Submodule paths from `.gitmodules` for `git delete-submodule`.
@refresh 1min --watch [.gitmodules .git/config]
def git-extras-submodules [--git-dir: string, --work-tree: string]: nothing -> table<submodule: string, description: string> {
    if not (".gitmodules" | path exists) {
        return []
    }
    git-extras-git $git_dir $work_tree config --file .gitmodules --get-regexp '^submodule\..*\.path$'
    | lines
    | parse --regex '^submodule\.(?<name>.+)\.path\s+(?<submodule>\S+)$'
    | each {|r| {submodule: $r.submodule, description: $"Submodule ($r.name)"} }
    | uniq-by submodule
}

# Registered `git bulk` workspaces (`bulk.<name>.location`).
@refresh 1min --watch [.git/config]
def git-extras-workspaces [--git-dir: string, --work-tree: string]: nothing -> table<workspace: string, description: string> {
    git-extras-git $git_dir $work_tree config --get-regexp '^bulk\.[^.]+\.location$'
    | lines
    | parse --regex '^bulk\.(?<workspace>[^.]+)\.location\s+(?<description>.+)$'
    | uniq-by workspace
}

# Pull request target: `<number>`, `<remote>:<number>`, or PR URL
type git-extras-pr-target = [(remote: string@git-extras-remotes.remote ":")? pr: string]

# Shared options for `git feature`, `git bug`, `git chore`, and `git refactor`
type git-extras-feature-flags = (
    --alias(-a): string                                   # Custom branch prefix override
    --separator(-s): string                               # Custom prefix separator (default: /)
    --remote(-r)?: string@git-extras-remotes.remote       # Set up remote tracking branch
    --from: string@git-extras-commits.rev                 # Starting revision for new branch
    --help(-h)                                            # Show usage information
)

# Shared options for `git feature finish` and topic-branch aliases
type git-extras-feature-finish-flags = (
    --alias(-a): string                                   # Custom branch prefix override
    --separator(-s): string                               # Custom prefix separator (default: /)
    --squash                                              # Merge topic branch with --squash
    --help(-h)                                            # Show usage information
)

# Shared options for `git scp` and `git rscp`
type git-extras-scp-flags = (
    --verbose(-v)                                         # Run rsync/scp verbosely
    --interactive(-i)                                     # Prompt before transferring files
    --dry-run(-n)                                         # Trial run without transferring files
    --help(-h)                                            # Show usage information
)

# --- All `git-extras` subcommand declarations ---

# Abort current revert, merge, rebase, or cherry-pick in progress
export extern "git abort" [
    --help(-h)                                            # Show usage information
]

# Define, search, and list Git aliases
@at-most-one [--global --local]
@example "Create a new alias" 'git alias "<name>" "<command>"'
@example "Search for an existing alias" "git alias ^<name>"
export extern "git alias" [
    --global                                              # Read or write global ~/.gitconfig
    --local                                               # Read or write repository .git/config
    --help(-h)                                            # Show usage information
    alias_or_pattern?: string                             # Alias name to set or search pattern
    command?: string                                      # Command expansion when defining alias
]

# Export current HEAD of repository to a zip archive
export extern "git archive-file" [
    --help(-h)                                            # Show usage information
]

# Generate or print repository authors report
@example "Print a full list of committers to `stdout` instead of to the `AUTHORS` file" "git authors -l"
@example "Append the list of committers, excluding emails, to the `AUTHORS` file and open it in the default editor" "git authors --no-email"
export extern "git authors" [
    --list(-l)                                            # Print authors to stdout without editor
    --no-email                                            # Omit author email addresses
    --help(-h)                                            # Show usage information
]

# Undo latest commits keeping changes staged
export extern "git back" [
    --help(-h)                                            # Show usage information
    count?: int                                           # Number of commits to step back
]

# Open repository webpage (or specific file/lines) in browser
@example "Open a specific upstream in the default browser" "git browse <upstream>"
export extern "git browse" [
    --help(-h)                                            # Show usage information
    remote?: string@git-extras-remotes.remote             # Remote whose URL to open
    file?: path                                           # File path to open on forge
    line1?: int                                           # Starting line number
    line2?: int                                           # Ending line number
]

# Open repository CI pipeline page in browser
@example "Open the current repository's CI configuration on its upstream website for a specific remote" "git browse-ci <remote>"
export extern "git browse-ci" [
    --help(-h)                                            # Show usage information
    remote?: string@git-extras-remotes.remote             # Remote whose CI page to open
]

# List branches sorted by their most recent commit date
export extern "git brv" [
    --reverse(-r)                                         # Reverse branch date sort order
    --help(-h)                                            # Show usage information
]

# Execute Git commands across registered multi-repo workspaces
@at-most-one [-a -w]
@example "Register the current directory as a workspace" "git bulk --addcurrent <workspace_name>"
@example "Register a workspace for bulk operations" "git bulk --addworkspace <workspace_name> /<path_to_repository>"
@example "Clone a repository inside a specific directory, then register the repository as a workspace" "git bulk --addworkspace <workspace_name> /<path_to_parent_directory> --from <remote_repository_location>"
@example "Clone repositories from a newline-separated list of remote locations, then register them as workspaces" "git bulk --addworkspace <workspace_name> /<path_to_root_directory> --from /<path_to_file>"
@example "List all registered workspaces" "git bulk --listall"
@example "Run a Git command on the repositories of the current workspace" "git bulk <command> <command_arguments>"
@example "Remove a specific workspace" "git bulk --removeworkspace <workspace_name>"
@example "Remove all workspaces" "git bulk --purge"
export extern "git bulk" [
    -a                                                    # Run command across all workspaces
    -g                                                    # Guarded mode confirming every repo
    -w: string@git-extras-workspaces.workspace            # Run command on specified workspace
    --quiet(-q)                                           # Suppress bulk progress headers
    --no-follow-symlinks                                  # Do not follow symlinks when scanning
    --no-follow-hidden                                    # Skip hidden directories when scanning
    --addworkspace: (name: string, root: directory)       # Register workspace name and root dir
    --from: string                                        # Clone URL or file for --addworkspace
    --removeworkspace: string@git-extras-workspaces.workspace # Unregister named workspace
    --addcurrent: string                                  # Register current directory as workspace
    --purge                                               # Remove all registered workspaces
    --listall                                             # List all registered workspaces
    --help(-h)                                            # Show usage information
    ...git_command: string                                # Git subcommand and arguments to run
]

# Create or finish a `bug/<name>` branch (`git-feature` alias)
@example "Create a new identity" "git bug user create"
@example "Create a new bug" "git bug add"
@example "Push a new bug entry to a remote" "git bug push"
@example "Pull for updates" "git bug pull"
@example "List existing bugs" "git bug ls"
@example "Filter and sort bugs using a query" 'git bug ls "<status>:<open> <sort>:<edit>"'
@example "Search for bugs by text content" 'git bug ls "<search_query>" baz'
export extern "git bug" [
    ...git-extras-feature-flags
    ...names: string                                      # Bug branch name segments
]

export extern "git bug finish" [
    ...git-extras-feature-finish-flags
    ...names: string@git-extras-feature-branches.branch   # Bug branch to merge into current branch
]

# Generate or populate a changelog from tags and commits
@example "List commits from the current version" "git changelog -l"
@example "List a range of commits from the tag named `2.1.0` to now" "git changelog -l -s 2.1.0"
@example "List pretty formatted range of commits between the tag `0.5.0` and the tag `1.0.0`" "git changelog -s 0.5.0 -f 1.0.0"
@example "List pretty formatted range of commits between the commit `0b97430` and the tag `1.0.0`" "git changelog --start-commit 0b97430 -f 1.0.0"
@example "Specify `CHANGELOG.md` as the output file" "git changelog CHANGELOG.md"
@example "Replace contents of current changelog file entirely" "git changelog -p"
export extern "git changelog" [
    --all(-a)                                             # Retrieve all commits across history
    --list(-l)                                            # Print commit list without headers
    --tag(-t): string                                     # Label for most recent unreleased section
    --final-tag(-f): string@git-extras-tags.tag           # Newest tag in range to generate
    --start-tag(-s): string@git-extras-tags.tag           # Oldest tag in range to generate
    --start-commit: string@git-extras-commits.rev         # Oldest commit when no start tag exists
    --no-merges(-n)                                       # Filter out merge commits
    --exclude(-e)*: path                                  # Exclude commits matching pathspec
    --merges-only(-m)                                     # Include only merge commits
    --prune-old(-p)                                       # Replace existing changelog completely
    --stdout(-x)                                          # Write changelog to stdout instead of file
    --help(-h)                                            # Show usage information
    file?: path                                           # Destination changelog file
]

# Create or finish a `chore/<name>` branch (`git-feature` alias)
export extern "git chore" [
    ...git-extras-feature-flags
    ...names: string                                      # Chore branch name segments
]

export extern "git chore finish" [
    ...git-extras-feature-finish-flags
    ...names: string@git-extras-feature-branches.branch   # Chore branch to merge into current
]

# Rigorously clean working tree and ignored files too
export extern "git clear" [
    --force(-f)                                           # Skip interactive confirmation prompt
    --help(-h)                                            # Show usage information
]

# Soft-clean working tree resetting tracked and untracked files
export extern "git clear-soft" [
    --help(-h)                                            # Show usage information
]

# Append a Co-authored-by trailer to the latest commit
@example "Insert an additional author to the last Git commit" "git coauthor <name> <name_example_com>"
export extern "git coauthor" [
    --help(-h)                                            # Show usage information
    author: string@git-extras-authors.author              # Co-author full name
    coauthor_email: string@git-extras-authors.email       # Co-author email address
]

# List commits since a given date (default: last week)
@example "Display commits since yesterday" "git commits-since <yesterday>"
@example "Display commits since last week" "git commits-since <last_week>"
@example "Display commits since last month" "git commits-since <last_month>"
@example "Display commits since yesterday 2pm" "git commits-since <yesterday_2pm>"
export extern "git commits-since" [
    --ref(-r): string@git-extras-commits.rev              # Limit commits to given ref
    --help(-h)                                            # Show usage information
    since?: string                                        # Date string (e.g. "yesterday")
]

# Continue current revert, merge, rebase, or cherry-pick in progress
export extern "git continue" [
    --help(-h)                                            # Show usage information
]

# Show a contributor's commits in the repository
@example "Display all commit hashes and their corresponding commit messages from a specific author" "git contrib <author>"
export extern "git contrib" [
    --help(-h)                                            # Show usage information
    author?: string@git-extras-authors.author             # Author name or email to inspect
]

# Show commit count (total or grouped by author)
@example "Print the number of commits per contributor and the total number of commits" "git count --all"
export extern "git count" [
    --all                                                 # Show per-author commit count breakdown
    --help(-h)                                            # Show usage information
]

# Copy a tracked file while preserving its Git commit history
@example "Copy an existing file in a Git repo, staying in the same directory" "git cp <file> <new_file>"
@example "Copy an existing file in a Git repo and place it elsewhere" "git cp <path_to_file> <path_to_new_file>"
export extern "git cp" [
    --help(-h)                                            # Show usage information
    source: path                                          # Existing tracked file to copy
    destination: path                                     # New file destination path
]

# Create a local branch and optionally push upstream tracking
@example "Create a local branch" "git create-branch <branch_name>"
@example "Create a branch locally and on origin" "git create-branch -r <branch_name>"
@example "Create a branch locally and on upstream (through forks)" "git create-branch -r upstream <branch_name>"
export extern "git create-branch" [
    --remote(-r)?: string@git-extras-remotes.remote       # Also push and track on remote
    --from: string@git-extras-commits.rev                 # Start branch from given revision
    --help(-h)                                            # Show usage information
    branch: string                                        # Name of branch to create
]

# Delete branches both locally and on origin
@example "Delete one or more local and remote Git branches" "git delete-branch <branch_name1> <branch_name2>"
export extern "git delete-branch" [
    --help(-h)                                            # Show usage information
    branch: string@git-extras-branches.branch(kind: local) # Local branch to delete
    ...branches: string@git-extras-branches.branch(kind: local) # Additional branches to delete
]

# Delete local branches whose upstream remote tracking branch is gone
export extern "git delete-gone-branches" [
    --dry-run(-n)                                         # Preview branches without deleting
    --force(-f)                                           # Force deletion of unmerged branches
    --prune(-p)                                           # Prune remotes before checking branches
    --help(-h)                                            # Show usage information
]

# Delete branches that have been merged into HEAD
export extern "git delete-merged-branches" [
    --help(-h)                                            # Show usage information
]

# Delete branches that were squash-merged into target branch
@example 'Delete all branches that were "squash-merged" into a specific branch' "git delete-squashed-branches <branch_name>"
export extern "git delete-squashed-branches" [
    --proceed(-p)                                         # Delete without interactive confirmation
    --help(-h)                                            # Show usage information
    target_branch?: string@git-extras-branches.branch(kind: local) # Base branch (default: HEAD)
]

# Delete a Git submodule and clean up `.gitmodules` and `.git/modules`
@example "Delete a specific submodule" "git delete-submodule <path_to_submodule>"
export extern "git delete-submodule" [
    --help(-h)                                            # Show usage information
    submodule: string@git-extras-submodules.submodule     # Submodule path to remove
]

# Delete tags both locally and on origin
@example "Delete a tag" "git delete-tag <tag_version>"
export extern "git delete-tag" [
    --help(-h)                                            # Show usage information
    tag: string@git-extras-tags.tag                       # Tag name to delete
    ...tags: string@git-extras-tags.tag                   # Additional tag names to delete
]

# List files that differ from another branch
@example "List files from the current checked out branch that differ from the `main` branch" "git delta <main>"
@example "List files from a specific branch that differ from another specific branch" "git delta <branch_1> <branch_2>"
export extern "git delta" [
    --help(-h)                                            # Show usage information
    branch?: string@git-extras-branches.branch            # Branch to compare against
    diff_filter?: string                                  # Git --diff-filter letters (e.g. ACMRT)
]

# Show commit and active-days effort statistics per file
@example "Display files modified by a specific number of commits or more, showing commits and active days" "git effort --above <5>"
@example "Display files modified by a specific author, showing commits and active days" 'git effort -- --author="<username>"'
@example "Display files modified since a specific time/date, showing commits and active days" 'git effort -- --since="<last_month>"'
@example "Display only the specified files or directories, showing commits and active days" "git effort <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Display all files in a specific directory, showing commits and active days" "git effort <path_to_directory>"
export extern "git effort" [
    --above: int                                          # Ignore files with fewer than N commits
    --help(-h)                                            # Show usage information
    ...paths: path                                        # Files or directories to analyze
    --
    ...log_options: string                                # Extra options forwarded to git log
]

# Inspect or self-update `git-extras`
@example "Display help" "git extras -h"
@example "Display version" "git extras -v"
export extern "git extras" [
    --version(-v)                                         # Print git-extras version
    --help(-h)                                            # Show usage information
]

# Update `git-extras` installation
export extern "git extras update" [
    --help(-h)                                            # Show usage information
]

# Create or finish a `feature/<name>` branch
@example "Create and switch to a new feature branch" "git feature <feature_branch>"
@example "Send changes from a specific feature branch to its remote counterpart" "git feature <feature_branch> -r <remote_name>"
export extern "git feature" [
    ...git-extras-feature-flags
    ...names: string                                      # Feature branch name segments
]

# Merge a feature branch back into the current branch
@example "Merge a feature branch into the current branch creating a merge commit" "git feature finish <feature_branch>"
@example "Merge a feature branch into the current branch squashing the changes into one commit" "git feature finish --squash <feature_branch>"
export extern "git feature finish" [
    ...git-extras-feature-finish-flags
    ...names: string@git-extras-feature-branches.branch   # Feature branch to finish
]

# Clone a repository overwriting any existing destination directory
@example "Clone a Git repository into a new directory" "git force-clone <remote_repository_location> <path_to_directory>"
@example "Clone a Git repository into a new directory, checking out a specific branch" "git force-clone -b <branch_name> <remote_repository_location> <path_to_directory>"
export extern "git force-clone" [
    --branch(-b): string                                  # Branch to checkout after cloning
    --help(-h)                                            # Show usage information
    remote_url: string                                    # Repository URL to clone
    destination: directory                                # Target directory to overwrite or create
]

# Fork a GitHub repository and clone or add remote
@example "Fork and clone a GitHub repository by its URL" "git fork <https_github_com_tldr-pages_tldr>"
@example "Fork and clone a GitHub repository by its slug" "git fork <tldr-pages_tldr>"
export extern "git fork" [
    --help(-h)                                            # Show usage information
    repo_url?: string                                     # GitHub repository URL or owner/repo
]

# Create an empty orphan branch with no history
@example "Create an empty local branch" "git fresh-branch <branch_name>"
export extern "git fresh-branch" [
    --help(-h)                                            # Show usage information
    branch: string                                        # New orphan branch name
]

# Clone a repository into a host/owner/repo directory tree
export extern "git get" [
    --nested                                              # Organize under host/owner/repo path
    --help(-h)                                            # Show usage information
    url: string                                           # Git repository URL to clone
]

# Create the `gh-pages` branch for GitHub Pages
export extern "git gh-pages" [
    --help(-h)                                            # Show usage information
]

# Cherry-pick commits from source branch onto destination and delete source
@example "Merge all commits not present on the target branch from the source branch to target branch, and delete the source branch" "git graft <source_branch> <target_branch>"
export extern "git graft" [
    --help(-h)                                            # Show usage information
    src_branch: string@git-extras-branches.branch(kind: local) # Source branch to graft and remove
    dest_branch?: string@git-extras-branches.branch(kind: local) # Target branch (default: current)
]

# Calculate blame delta between two revisions
@example "Calculate the change in blame between two revisions" "git guilt <first_revision> <last_revision>"
@example "Show author emails instead of names" "git guilt -e"
@example "Ignore whitespace only changes when attributing blame" "git guilt -w"
@example "Find blame delta over the last three weeks" r#'git guilt 'git log --until "3 weeks ago" --format "%H" -n 1''#
@example "Find blame delta over the last three weeks (Git 1.8.5+)" "git guilt @{3.weeks.ago}"
export extern "git guilt" [
    --email(-e)                                           # Show author emails instead of names
    --ignore-whitespace(-w)                               # Ignore whitespace-only blame changes
    --debug(-d)                                           # Print debug diagnostic information
    -h                                                    # Show usage information
    since?: string@git-extras-commits.rev                 # Starting revision or commit range
    until?: string@git-extras-commits.rev                 # Ending revision
]

# Display or add patterns to local, global, or private gitignore
@at-most-one [--local --global --private]
@at-most-one [--edit --remove]
@example "Ignore file(s) privately, updating `.git/info/exclude` file" "git ignore <file_pattern> -p"
@example "Ignore file(s) locally, updating local `.gitignore` file" "git ignore <file_pattern>"
@example "Ignore file(s) globally, updating global `.gitignore` file" "git ignore <file_pattern> -g"
export extern "git ignore" [
    --local(-l)                                           # Operate on local .gitignore
    --global(-g)                                          # Operate on global excludesFile
    --private(-p)                                         # Operate on .git/info/exclude
    --edit(-e)                                            # Open target ignore file in editor
    --remove(-r)                                          # Remove given patterns from ignore file
    --help(-h)                                            # Show usage information
    ...patterns: string                                   # File glob patterns to ignore or remove
]

# Fetch sample `.gitignore` templates from gitignore.io
@at-most-one [--append --replace]
@example "List available templates" "git ignore-io list"
@example "Generate a `.gitignore` template" "git ignore-io <item_a_item_b>"
export extern "git ignore-io" [
    --append(-a)                                          # Append template output to .gitignore
    --replace(-r)                                         # Replace .gitignore with template output
    --list-in-table(-l)                                   # List available template types in table
    --list-alphabetically(-L)                             # List available template types A-Z
    --search(-s): string                                  # Search available gitignore.io templates
    --show-update-time(-t)                                # Show template cache last update time
    --update-list(-u)                                     # Refresh cached gitignore.io template list
    --help(-h)                                            # Show usage information
    ...types: string                                      # Template names (e.g. rust python macos)
]

# Show comprehensive overview of remotes, branches, commits, and config
@example "Display remote locations, remote and local branches, and most recent commit data" "git info --no-config"
export extern "git info" [
    --color(-c)                                           # Colorize section headings
    --no-config                                           # Omit git config dump from output
    --help(-h)                                            # Show usage information
]

# List commits on current branch not pushed to origin
export extern "git local-commits" [
    --help(-h)                                            # Show usage information
    ...log_args: string@git-extras-commits.rev            # Additional arguments for git log
]

# Lock local tracked files from accidental commit (`--assume-unchanged`)
@example "Disable the ability to commit changes of a local file" "git lock <path_to_file>"
export extern "git lock" [
    --help(-h)                                            # Show usage information
    file: path                                            # File path to lock locally
    ...files: path                                        # Additional file paths to lock
]

# List local tracked files marked assume-unchanged
export extern "git locked" [
    --help(-h)                                            # Show usage information
]

# Stage, commit with auto-generated message, and optionally push
@example "Add untracked files and commit changes with a generated message" "git magic -a"
@example "Commit changes with a custom message" 'git magic -m "<custom_commit_message>"'
@example "Edit the commit message before committing" 'git magic -em "<custom_commit_message>"'
@example "Commit changes and push to remote" "git magic -p"
@example "Commit changes with a force push to remote" "git magic -fp"
export extern "git magic" [
    -a                                                    # Stage all tracked and untracked changes
    -m: string                                            # Prepend custom prefix to commit message
    -e                                                    # Open generated commit message in editor
    -p                                                    # Push after committing
    -f                                                    # Use --force-with-lease when pushing
    -h                                                    # Show usage information
]

# Merge one branch into another without staying on destination
@example "Merge a source branch into a specific destination branch" "git merge-into <source_branch> <destination_branch>"
@example "Merge current branch into a specific destination branch" "git merge-into <destination_branch>"
export extern "git merge-into" [
    --ff-only                                             # Allow fast-forward merges only
    --help(-h)                                            # Show usage information
    src_or_dest: string@git-extras-branches.branch(kind: local) # Source branch (or dest if 1 arg)
    dest?: string@git-extras-branches.branch(kind: local) # Destination branch
]

# Merge another repository's history into a subdirectory
@example "Merge a repository's branch into the current repository's directory" "git merge-repo <path_to_repo> <branch_name> <path_to_directory>"
@example "Merge a remote repository's branch into the current repository's directory, not preserving history" "git merge-repo <path_to_remote_repo> <branch_name> ."
export extern "git merge-repo" [
    --squash                                              # Squash imported repository history
    --help(-h)                                            # Show usage information
    repo_url: string                                      # Source Git repository URL or path
    branch: string                                        # Branch from source repository to merge
    directory: directory                                  # Subdirectory path to merge into
]

# Show commits present in second branch but missing from first branch
@example "Show commits which aren't shared between the currently checked-out branch and another branch" "git missing <branch>"
@example "Show commits which aren't shared between two branches" "git missing <branch_1> <branch_2>"
export extern "git missing" [
    --help(-h)                                            # Show usage information
    first_or_second: string@git-extras-branches.branch    # First branch (or second vs HEAD)
    second_branch?: string@git-extras-branches.branch     # Second branch to compare
    --
    ...paths: path                                        # Restrict comparison to paths
]

# Check out a GitLab merge request locally
@example "Check out a specific merge request" "git mr <mr_number>"
@example "Check out a merge request from a specific remote" "git mr <mr_number> <remote>"
@example "Check out a merge request from its URL" "git mr <url>"
export extern "git mr" [
    --help(-h)                                            # Show usage information
    mr_or_url: string                                     # Merge request number or URL
    remote?: string@git-extras-remotes.remote             # Remote hosting the merge request
]

# Delete all local `mr/*` merge-request branches
export extern "git mr clean" [
    --help(-h)                                            # Show usage information
]

# Completely remove files from past commits across repository history
@example "Erase the existence of specific files" "git obliterate <file_1> <file_2>"
@example "Erase the existence of specific files between 2 commits" "git obliterate <file_1> <file_2> -- <commit_hash_1>..<commit_hash_2>"
export extern "git obliterate" [
    --help(-h)                                            # Show usage information
    file: path                                            # File path to erase from history
    ...files: path                                        # Additional file paths to erase
    --
    ...rev_list_opts: string                              # Revision range options for filter-branch
]

# Send formatted patches to pastebin via `git send-email`
@example "Pass options to `git format-patch` in order to select a different set of commits (`@^` selects the parent of `HEAD`, and so the currently checked out commit is sent)" "git paste <value>"
export extern "git paste" [
    --help(-h)                                            # Show usage information
    ...format_patch_opts: string                          # Options forwarded to git format-patch
]

# Check out a GitHub pull request locally
@example "Check out a specific pull request" "git pr <pr_number>"
@example "Check out a pull request from a specific remote" "git pr <pr_number> <remote>"
@example "Check out a pull request from its URL" "git pr <url>"
export extern "git pr" [
    --merge(-m)                                           # Check out GitHub merge ref (`pr/N/merge`)
    --help(-h)                                            # Show usage information
    target: git-extras-pr-target                          # PR number, remote:number, or PR URL
    ...targets: git-extras-pr-target                      # Additional PRs to check out
]

# Delete all local `pr/*` pull-request branches
export extern "git pr clean" [
    --help(-h)                                            # Show usage information
]

# Rebase a feature branch onto target branch using a single merge commit
@example "Rebase the current branch on top of another using a merge commit and only one conflict handling" "git psykorebase <upstream_branch>"
@example "Continue after conflicts have been handled" "git psykorebase --continue"
@example "Specify the branch to rebase" "git psykorebase <upstream_branch> <target_branch>"
export extern "git psykorebase" [
    --no-ff                                               # Force merge commit even without conflicts
    --continue                                            # Continue psykorebase after resolving
    --help(-h)                                            # Show usage information
    target_branch?: string@git-extras-branches.branch     # Target base branch
    feature_branch?: string@git-extras-branches.branch    # Feature branch (default: current)
]

# Create a GitHub pull request from command line
@example "Create a pull request for a project on GitHub" "git pull-request <target_branch>"
export extern "git pull-request" [
    --help(-h)                                            # Show usage information
    target_branch?: string@git-extras-branches.branch     # Target base branch for pull request
]

# Rewrite author and/or committer identities across history
@at-most-one [--all --old-email]
@example "Change an author's email and name across the whole Git repository" 'git reauthor -o <old_example_com> -e <new_example_com> -n "<name>"'
@example "Change the email and name to the ones defined in the Git config" "git reauthor -o <old_example_com> -c"
@example "Change the email and name of all commits, regardless of their original author" "git reauthor -a -e <name_example_com> -n <name>"
export extern "git reauthor" [
    --all(-a)                                             # Rewrite all commits and tags
    --use-config(-c)                                      # Use user.name/user.email from git config
    --correct-email(-e): string                           # New email address to set
    --correct-name(-n): string                            # New author/committer name to set
    --old-email(-o): string@git-extras-authors.email      # Existing email address to replace
    --type(-t): string@$GIT_EXTRAS_REAUTHOR_TYPES         # Identity fields to rewrite
    --help(-h)                                            # Show usage information
]

# Find base commit of a patch, apply it, and rebase onto HEAD
@example "Find the commit the patch applies to and do a rebase" "git rebase-patch <patch_file>"
export extern "git rebase-patch" [
    --help(-h)                                            # Show usage information
    patch_file: path                                      # Patch file to apply and rebase
]

# Create or finish a `refactor/<name>` branch (`git-feature` alias)
export extern "git refactor" [
    ...git-extras-feature-flags
    ...names: string                                      # Refactor branch name segments
]

export extern "git refactor finish" [
    ...git-extras-feature-finish-flags
    ...names: string@git-extras-feature-branches.branch   # Refactor branch to merge into current
]

# Commit, tag, and push a release with optional changelog and hooks
@example "Create and push a release" "git release <tag_name>"
@example "Create and push a signed release" "git release <tag_name> -s"
@example "Create and push a release with a message" 'git release <tag_name> -m "<message>"'
export extern "git release" [
    --semver: string@$GIT_EXTRAS_SEMVER                   # Bump latest semver tag component
    --prefix: string                                      # Tag prefix used with --semver (e.g. v)
    -r: string@git-extras-remotes.remote                  # Destination remote to push release to
    -m: string                                            # Custom release commit and tag message
    --no-empty-commit                                     # Skip release commit when tree is clean
    -c                                                    # Populate changelog before releasing
    -s                                                    # Create GPG-signed annotated tag
    -u: string                                            # GPG key ID for signing release tag
    --help(-h)                                            # Show usage information
    tagname?: string                                      # Explicit release tag name
    --
    ...hook_args: string                                  # Arguments passed to pre/post-release hooks
]

# Rename a local branch and update its remote counterpart
@example "Rename the branch you are currently on" "git rename-branch <new_branch_name>"
@example "Rename a specific branch" "git rename-branch <old_branch_name> <new_branch_name>"
export extern "git rename-branch" [
    --help(-h)                                            # Show usage information
    old_or_new: string@git-extras-branches.branch(kind: local) # Branch to rename (or new name for HEAD)
    new_branch?: string                                   # New branch name
]

# Rename a file or directory safely across case-insensitive filesystems
export extern "git rename-file" [
    --help(-h)                                            # Show usage information
    source: path                                          # Existing file or directory path
    destination: path                                     # New file or directory path
]

# Rename a remote without erroring if target name already exists
@example "Change the upstream remote to origin" "git rename-remote <upstream> <origin>"
export extern "git rename-remote" [
    --help(-h)                                            # Show usage information
    old_remote: string@git-extras-remotes.remote          # Existing remote name
    new_remote: string                                    # New remote name
]

# Rename a tag locally and on origin
@example "Rename an existing Git tag locally and remotely" "git rename-tag <old_tag_name> <new_tag_name>"
export extern "git rename-tag" [
    --help(-h)                                            # Show usage information
    old_tag: string@git-extras-tags.tag                   # Existing tag name
    new_tag: string                                       # New tag name
]

# Interactive Git read-eval-print loop
export extern "git repl" [
    --help(-h)                                            # Show usage information
    ...initial_cmd: string                                # Optional initial command to run
]

# Reset a single file to HEAD or a given commit
@example "Reset a file to `HEAD`" "git reset-file <path_to_file>"
@example "Reset a file to a specific commit" "git reset-file <path_to_file> <commit_hash>"
export extern "git reset-file" [
    --help(-h)                                            # Show usage information
    file: path                                            # File path to reset
    commit?: string@git-extras-commits.rev                # Commit hash or ref to reset file to
]

# Print path to the top-level repository root directory
@example "Print the current working directory relative to the root of the current Git repository" "git root -r"
export extern "git root" [
    --relative(-r)                                        # Show path relative to root instead
    --help(-h)                                            # Show usage information
]

# Copy files from an SSH-compatible Git remote to local working tree
@example "Copy specific files from a remote" "git rscp <remote_name> <path_to_file1> <path_to_file2>"
@example "Copy a specific directory from a remote" "git rscp <remote_name> <path_to_directory>"
export extern "git rscp" [
    ...git-extras-scp-flags
    remote: string@git-extras-remotes.remote              # Source SSH-compatible Git remote
    remote_path: path                                     # File or directory path to fetch
]

# Copy working-tree or committed files to an SSH-compatible Git remote
@example "Copy unstaged files to a specific remote" "git scp <remote_name>"
@example "Copy staged and unstaged files to a remote" "git scp <remote_name> HEAD"
@example "Copy files that has been changed in the last commit and any staged or unstaged files to a remote" "git scp <remote_name> HEAD~1"
@example "Copy specific files to a remote" "git scp <remote_name> <path_to_file1> <path_to_file2>"
@example "Copy a specific directory to a remote" "git scp <remote_name> <path_to_directory>"
export extern "git scp" [
    ...git-extras-scp-flags
    remote: string@git-extras-remotes.remote              # Destination SSH-compatible Git remote
    ...commits_or_paths: path                             # Commits or file paths to copy
]

# Replace regex patterns across Git-tracked files
@example "Replace the specified text in the current repository" "git sed '<find_text>' '<replace_text>'"
@example "Replace the specified text and then commit the resulting changes with a standard commit message" "git sed -c '<find_text>' '<replace_text>'"
@example "Replace the specified text, using `regex`" "git sed -f g '<find_text>' '<replace_text>'"
@example "Replace a specific text in all files under a given directory" "git sed '<find_text>' '<replace_text>' -- <path_to_directory>"
export extern "git sed" [
    -c                                                    # Commit resulting replacements automatically
    -f: string                                            # Regex replacement flags (e.g. g, gi)
    --help(-h)                                            # Show usage information
    search: string                                        # Search pattern
    replacement: string                                   # Replacement text
    flags?: string                                        # Legacy positional regex flags
    --
    ...pathspecs: path                                    # Restrict replacements to pathspecs
]

# Initialize a Git repository and commit all files in directory
@example "Create a Git repository in a specific directory and commit all files" "git setup <path_to_directory>"
export extern "git setup" [
    -m: string                                            # Initial commit message
    --help(-h)                                            # Show usage information
    directory?: directory                                 # Directory to initialize (default: .)
]

# List branches already merged into HEAD
export extern "git show-merged-branches" [
    --help(-h)                                            # Show usage information
]

# Display decorated ASCII commit graph of all branches
export extern "git show-tree" [
    --help(-h)                                            # Show usage information
]

# List branches not yet merged into HEAD
export extern "git show-unmerged-branches" [
    --help(-h)                                            # Show usage information
]

# Import and squash changes from a branch or commit range
@example "Merge all commits from a specific branch into the current branch as a single commit" "git squash <source_branch>"
@example "Squash all commits starting with a specific commit on the current branch" "git squash <commit>"
@example "Squash the `n` latest commits and commit with a message" 'git squash HEAD~<n> "<message>"'
@example "Squash the `n` latest commits and commit concatenating all individual messages" "git squash --squash-msg HEAD~<n>"
export extern "git squash" [
    --squash-msg                                          # Commit using combined squashed messages
    --help(-h)                                            # Show usage information
    source_ref: string@git-extras-commits.rev             # Branch or commit reference to squash
    message?: string                                      # Commit message for squashed commit
]

# Append or replace a `key: value` trailer stamp on HEAD commit
@example "Stamp the last commit message referencing it with the issue number from your bug tracker" "git stamp <issue_number>"
@example "Stamp the last commit message linking it to its review page" "git stamp <Review_https_example_org_path_to_review>"
@example "Stamp the last commit message replacing previous issues with a new one" "git stamp -r <issue_number>"
export extern "git stamp" [
    --replace(-r)                                         # Replace existing stamps with same ID
    --help(-h)                                            # Show usage information
    stamp_id: string                                      # Trailer identifier key
    ...messages: string                                   # Trailer value words
]

# Recall recent commits across one repo or a folder of repositories
@at-most-one [-w -d]
@example "Show a given author's commits from the last 10 days" "git standup -a <name_email> -d 10"
@example "Show a given author's commits from the last 10 days and whether they are GPG signed" "git standup -a <name_email> -d 10 -g"
@example "Show all the commits from all contributors for the last 10 days" "git standup -a all -d 10"
@example "Display help" "git standup -h"
export extern "git standup" [
    -a: string@git-extras-standup-authors.author          # Author name/email (or "all")
    -w: string                                            # Week day range (e.g. MON-FRI)
    -d: int                                               # Show history since N days ago
    -m: int                                               # Max directory recursion depth
    -D: string@$GIT_EXTRAS_DATE_FORMATS                   # Commit timestamp display format
    -L                                                    # Follow symbolic links in folder scan
    -f                                                    # Run git fetch before listing commits
    -g                                                    # Include GPG signature status
    -B                                                    # Group commits by branch
    -n: int                                               # Maximum commits to show per repo/branch
    -F: string@$GIT_EXTRAS_STANDUP_FORMATS                # Extra log format (gpg or authordate)
    -h                                                    # Show usage information
]

# Show repository age, commit/line counts, and per-author percentages
@at-most-one [--line --dedup-by-email]
@at-most-one [--line --no-merges]
@example "Display data about a Git repository since a commit-ish" "git summary <commit_branch_name_tag_name>"
@example "Display data about a Git repository, merging committers using different emails into 1 statistic for each author" "git summary --dedup-by-email"
@example "Display data about a Git repository, showing the number of lines modified by each contributor" "git summary --line"
export extern "git summary" [
    --dedup-by-email                                      # Merge authors sharing the same email
    --no-merges                                           # Exclude merge commits from counts
    --full-path                                           # Print full filesystem path of repo
    --line                                                # Summarize line ownership via git blame
    --output-style: string@$GIT_EXTRAS_SUMMARY_STYLES     # Output layout (tabular or oneline)
    --help(-h)                                            # Show usage information
    target?: string@git-extras-commits.rev                # Commit-ish (or file path with --line)
]

# Sync local branch with remote branch cleaning untracked files
@example "Sync the current local branch with the remote main branch" "git sync origin main"
@example "Sync without cleaning untracked files" "git sync -s <remote_name> <branch_name>"
export extern "git sync" [
    --soft(-s)                                            # Skip git clean -fdx after syncing
    --force(-f)                                           # Sync even with uncommitted changes
    --help(-h)                                            # Show usage information
    remote?: string@git-extras-remotes.remote             # Remote to sync with
    branch?: string@git-extras-branches.branch(kind: local) # Branch to sync
]

# Create parent directories, touch file(s), and `git add` them
@example "Create new files and add them to the index" "git touch <path_to_file1> <path_to_file2>"
export extern "git touch" [
    --help(-h)                                            # Show usage information
    file: path                                            # File path to touch and stage
    ...files: path                                        # Additional file paths to touch
]

# Inspect or manage branch twigs
export extern "git twig" [
    --help(-h)                                            # Show usage information
    branch?: string@git-extras-branches.branch            # Branch name to inspect
]

# Remove the latest commit(s) from the current branch
@at-most-one [--soft --hard]
@example "Remove a specific number of the most recent commits" "git undo <3>"
export extern "git undo" [
    --soft(-s)                                            # Keep undone commit changes unstaged
    --hard(-h)                                            # Discard undone commit changes completely
    count?: int                                           # Number of commits to remove (default: 1)
]

# Unlock locally locked files (`--no-assume-unchanged`)
@example "Enable the ability to commit changes of a previously-locked local file" "git unlock <path_to_file>"
export extern "git unlock" [
    --help(-h)                                            # Show usage information
    file: path                                            # Locked file path to unlock
    ...files: path                                        # Additional file paths to unlock
]

# Undo the latest `WIP` commit restoring its changes
export extern "git unwip" [
    --help(-h)                                            # Show usage information
]

# Set file modification times to their latest commit timestamp
@example "Change files modification time that are newer than their last commit date, preserving original modification time of files that were committed from the local repository" "git utimes --newer"
export extern "git utimes" [
    --newer                                               # Update only files older than commit date
    --help(-h)                                            # Show usage information
]

# Save uncommitted changes into a `WIP` commit
export extern "git wip" [
    --help(-h)                                            # Show usage information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
