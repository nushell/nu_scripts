# Completions for gita (multi-repository Git manager), in the completion language.
#
# Models all bookkeeping, inspection, delegation (`super`, `shell`), and
# `cmds.json` subcommands from `gita/__main__.py`, reading registered repos and
# groups live from `$GITA_PROJECT_HOME` / `$XDG_CONFIG_HOME` / `~/.config/gita`.

const GITA_COLOR_SITUATIONS = {
    no_remote: "Local branch has no upstream remote"
    in_sync: "Local branch matches upstream remote"
    diverged: "Local and remote branches have diverged"
    local_ahead: "Local branch is ahead of remote"
    remote_ahead: "Local branch is behind remote"
}

const GITA_COLORS = {
    black: "Standard black"
    red: "Standard red"
    green: "Standard green"
    yellow: "Standard yellow"
    blue: "Standard blue"
    purple: "Standard purple"
    cyan: "Standard cyan"
    white: "Standard white"
    end: "Reset terminal color"
    b_black: "Bold black"
    b_red: "Bold red"
    b_green: "Bold green"
    b_yellow: "Bold yellow"
    b_blue: "Bold blue"
    b_purple: "Bold purple"
    b_cyan: "Bold cyan"
    b_white: "Bold white"
    underline: "Underlined text"
}

const GITA_INFO_ITEMS = {
    branch: "Branch name with dirty/ahead/behind status symbols"
    branch_name: "Plain checked-out branch or tag name"
    commit_msg: "Latest commit subject line"
    commit_time: "Relative timestamp of latest commit"
    path: "Repository filesystem path"
}

# Active gita configuration directory (`$GITA_PROJECT_HOME`, `$XDG_CONFIG_HOME`, or `~/.config`).
def gita-config-dir []: nothing -> string {
    let root = (
        if ($env.GITA_PROJECT_HOME? | is-not-empty) {
            $env.GITA_PROJECT_HOME
        } else if ($env.XDG_CONFIG_HOME? | is-not-empty) {
            $env.XDG_CONFIG_HOME
        } else {
            "~" | path expand | path join ".config"
        }
    )
    $root | path join "gita"
}

# Registered gita repositories (`repos.csv`) and groups (`groups.csv`).
# Column is named `item` so `--name(-n)` on `gita group` subcommands does not join it.
@refresh 5sec
def gita-items []: nothing -> table<item: string, kind: string, description: string> {
    let cfg = gita-config-dir
    let repos_file = $cfg | path join "repos.csv"
    let groups_file = $cfg | path join "groups.csv"

    let repos = if ($repos_file | path exists) {
        try {
            open --raw $repos_file
            | str trim
            | if ($in | is-empty) { [] } else {
                $in
                | from csv --noheaders
                | each {|r|
                    let p = ($r | get -o column0 | default '')
                    let n = ($r | get -o column1 | default '')
                    let f = ($r | get -o column3 | default '')
                    let desc = if ($f | is-not-empty) { $"($p) [($f)]" } else { $p }
                    {item: $n, kind: repo, description: $desc}
                }
                | where {|r| $r.item | is-not-empty }
            }
        } catch { [] }
    } else {
        []
    }

    let groups = if ($groups_file | path exists) {
        try {
            open --raw $groups_file
            | str trim
            | if ($in | is-empty) { [] } else {
                $in
                | from csv --noheaders --separator ':'
                | each {|r|
                    let g = ($r | get -o column0 | default '')
                    let members = ($r | get -o column1 | default '')
                    let gpath = ($r | get -o column2 | default '')
                    let desc = if ($gpath | is-not-empty) {
                        $"group: ($members) (($gpath))"
                    } else {
                        $"group: ($members)"
                    }
                    {item: $g, kind: group, description: $desc}
                }
                | where {|r| $r.item | is-not-empty }
            }
        } catch { [] }
    } else {
        []
    }

    $repos | append $groups
}

# Context choices for `gita context`: `auto`, `none`, and all registered groups.
@refresh 5sec
def gita-contexts []: nothing -> table<item: string, description: string> {
    let special = [
        [item description];
        [auto "Select group automatically from current directory"]
        [none "Clear active group context"]
    ]
    let groups = (
        gita-items
        | where kind == group
        | select item description
    )
    $special | append $groups | uniq-by item
}

# Candidate words for `gita super` (registered repos/groups plus git subcommands).
@refresh 5sec
def gita-super-words []: nothing -> table<item: string, description: string> {
    let git_cmds = [
        [item description];
        [status "Show working tree status"]
        [fetch "Download objects and refs from remotes"]
        [pull "Fetch from and integrate with another repo"]
        [push "Update remote refs along with objects"]
        [checkout "Switch branches or restore working tree files"]
        [switch "Switch branches"]
        [branch "List, create, or delete branches"]
        [commit "Record changes to the repository"]
        [diff "Show changes between commits or working tree"]
        [log "Show commit logs"]
        [merge "Join two or more development histories"]
        [rebase "Reapply commits on top of another base tip"]
        [reset "Reset current HEAD to specified state"]
        [stash "Stash changes in a dirty working directory"]
        [tag "Create, list, or delete tags"]
        [clean "Remove untracked files from working tree"]
        [add "Add file contents to the index"]
        [remote "Manage set of tracked repositories"]
    ]
    (gita-items | select item description) | append $git_cmds | uniq-by item
}

# Shared flags for delegated `cmds.json` subcommands
type gita-delegated-flags = (
    --shell(-s): bool                                     # Run delegated command in shell mode
    --help(-h)                                            # Show help for subcommand
)

# Manage multiple git repositories side by side
export extern gita [
    --version(-v)                                         # Print gita version and exit
    --help(-h)                                            # Show help message and exit
]

# Register repository path(s) with gita
@at-most-one [--recursive --auto-group --bare]
@example "Register one or more repositories with gita" "gita add <path_to_repo1> <path_to_repo2>"
export extern "gita add" [
    --dry-run(-n)                                         # Show repos that would be added
    --group(-g): string@gita-items.item(kind: group)      # Add repos to specified group
    --group-path: directory                               # Root directory path associated with group
    --skip-submodule(-s)                                  # Skip submodule repositories
    --recursive(-r)                                       # Recursively find repos under paths
    --auto-group(-a)                                      # Recursively add and create folder groups
    --bare(-b)                                            # Include bare git repositories
    --help(-h)                                            # Show help message
    repo_path: directory                                  # Repository or parent directory to add
    ...paths: directory                                   # Additional paths to add
]

# Unregister repository name(s) from gita
export extern "gita rm" [
    --help(-h)                                            # Show help message
    repo: string@gita-items.item(kind: repo)              # Repository to remove
    ...repos: string@gita-items.item(kind: repo)          # Additional repositories to remove
]

# Print all repo and group metadata for future cloning
export extern "gita freeze" [
    --group(-g): string@gita-items.item(kind: group)      # Freeze only repos in specified group
    --help(-h)                                            # Show help message
]

# Clone a repository URL or a `gita freeze` config file
@at-most-one [--group --from-file]
export extern "gita clone" [
    --directory(-C): directory@cwd                        # Change to directory before cloning
    --preserve-path(-p)                                   # Clone repos into their original paths
    --dry-run(-n)                                         # Show git clone commands without running
    --group(-g): string@gita-items.item(kind: group)      # Add cloned repo to specified group
    --from-file(-f)                                       # Read repos from a gita freeze file
    --help(-h)                                            # Show help message
    clonee: path                                          # Repository URL or freeze config file
]

# Rename a registered repository
export extern "gita rename" [
    --help(-h)                                            # Show help message
    repo: string@gita-items.item(kind: repo)              # Existing repository name
    new_name: string                                      # New name for the repository
]

# Display or configure custom per-repository git flags
export extern "gita flags" [
    --help(-h)                                            # Show help message
]

# Display repositories with custom git flags
export extern "gita flags ll" [
    --help(-h)                                            # Show help message
]

# Set custom git flags for a repository
@options-first
export extern "gita flags set" [
    --help(-h)                                            # Show help message
    repo: string@gita-items.item(kind: repo)              # Repository name
    ...flags: string                                      # Custom git flags for this repository
]

# Display or modify `gita ll` branch status colors
export extern "gita color" [
    --help(-h)                                            # Show help message
]

# Display available colors and current branch color mapping
export extern "gita color ll" [
    --help(-h)                                            # Show help message
]

# Reset branch color scheme to defaults
export extern "gita color reset" [
    --help(-h)                                            # Show help message
]

# Set color for a local/remote branch situation
export extern "gita color set" [
    --help(-h)                                            # Show help message
    situation: string@$GITA_COLOR_SITUATIONS              # Local/remote sync situation
    color: string@$GITA_COLORS                            # Terminal color name
]

# List, enable, or disable `gita ll` information columns
export extern "gita info" [
    --help(-h)                                            # Show help message
]

# Show enabled and unused `gita ll` information items
export extern "gita info ll" [
    --help(-h)                                            # Show help message
]

# Enable an information column in `gita ll`
export extern "gita info add" [
    --help(-h)                                            # Show help message
    info_item: string@$GITA_INFO_ITEMS                    # Information column to enable
]

# Disable an information column in `gita ll`
export extern "gita info rm" [
    --help(-h)                                            # Show help message
    info_item: string@$GITA_INFO_ITEMS                    # Information column to disable
]

# Write default column width settings to `layout.csv`
export extern "gita info set-length" [
    --help(-h)                                            # Show help message
]

# Display status summary of repositories
export extern "gita ll" [
    --no-colors(-C)                                       # Disable coloring on branch names
    -g                                                    # Group repository summaries by group
    --help(-h)                                            # Show help message
    group?: string@gita-items.item(kind: group)           # Show only repos in chosen group
]

# Show or set the active group context
export extern "gita context" [
    --help(-h)                                            # Show help message
    choice?: string@gita-contexts.item                    # Group name, auto, or none
]

# List all repository names, or show one repository's path
export extern "gita ls" [
    --help(-h)                                            # Show help message
    repo?: string@gita-items.item(kind: repo)             # Repository whose path to print
]

# List, create, or modify repository groups
export extern "gita group" [
    --help(-h)                                            # Show help message
]

# List groups with their member repositories
export extern "gita group ll" [
    --help(-h)                                            # Show help message
    group?: string@gita-items.item(kind: group)           # Specific group to display
]

# List all group names
export extern "gita group ls" [
    --help(-h)                                            # Show help message
]

# Add repository or repositories to a group
export extern "gita group add" [
    --name(-n): string@gita-items.item(kind: group)       # Target group name (created if new)
    --path(-p): directory                                 # Directory path associated with group
    --help(-h)                                            # Show help message
    repo: string@gita-items.item(kind: repo)              # Repository to add to group
    ...repos: string@gita-items.item(kind: repo)          # Additional repositories to add
]

# Remove repository or repositories from a group
export extern "gita group rmrepo" [
    --name(-n): string@gita-items.item(kind: group)       # Group to remove repositories from
    --help(-h)                                            # Show help message
    repo: string@gita-items.item(kind: repo)              # Repository to remove from group
    ...repos: string@gita-items.item(kind: repo)          # Additional repositories to remove
]

# Rename an existing repository group
export extern "gita group rename" [
    --help(-h)                                            # Show help message
    group_name: string@gita-items.item(kind: group)       # Existing group to rename
    new_name: string                                      # New group name
]

# Delete one or more repository groups
export extern "gita group rm" [
    --help(-h)                                            # Show help message
    group: string@gita-items.item(kind: group)            # Group to delete
    ...groups: string@gita-items.item(kind: group)        # Additional groups to delete
]

# Run any git command or alias across repos or groups
@options-first
@example "Run a Git command on a specific repository" "gita super <repo_name> <git_command>"
export extern "gita super" [
    --quote-mode(-q)                                      # Parse command in quote mode
    --help(-h)                                            # Show help message
    ...args: string@gita-super-words.item                 # Optional repo/group names then git args
]

# Run any shell command across all repos
@options-first
export extern "gita shell" [
    --quote-mode(-q)                                      # Parse command in quote mode
    --help(-h)                                            # Show help message
    ...cmd: string@command                                # Shell command to run
]

# Run any shell command in a target repo or group
@options-first
export extern "gita shell" [
    --quote-mode(-q)                                      # Parse command in quote mode
    --help(-h)                                            # Show help message
    target: string@gita-items.item                        # Target repo or group
    ...cmd: string@command                                # Shell command to run
]

# Remove all registered groups and repositories
export extern "gita clear" [
    --help(-h)                                            # Show help message
]

# --- Delegated git subcommands from gita/cmds.json ---

# Show local branches (`git branch -vv`)
export extern "gita br" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Remove all untracked files and folders (`git clean -dfx`)
export extern "gita clean" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Show differences (`git diff`)
export extern "gita diff" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Show differences using a tool (`git difftool`)
export extern "gita difftool" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Fetch remote updates (`git fetch`)
@example "Fetch updates for one or more repositories or groups" "gita fetch <repo1> <repo2> <group1> <group2>"
export extern "gita fetch" [
    ...gita-delegated-flags
    ...targets: string@gita-items.item                    # Target repo(s) or group(s) (default: all)
]

# Show log information of HEAD (`git log -1 HEAD`)
export extern "gita last" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Show one-line log for latest 7 commits (`git log --oneline -7`)
export extern "gita lo" [
    ...gita-delegated-flags
    ...targets: string@gita-items.item                    # Target repo(s) or group(s) (default: all)
]

# Show commit logs (`git log`)
export extern "gita log" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Merge upstream updates (`git merge @{u}`)
export extern "gita merge" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Merge updates with a tool (`git mergetool`)
export extern "gita mergetool" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Make a patch from HEAD (`git format-patch HEAD~`)
export extern "gita patch" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Pull remote updates (`git pull`)
export extern "gita pull" [
    ...gita-delegated-flags
    ...targets: string@gita-items.item                    # Target repo(s) or group(s) (default: all)
]

# Push local updates (`git push`)
export extern "gita push" [
    ...gita-delegated-flags
    ...targets: string@gita-items.item                    # Target repo(s) or group(s) (default: all)
]

# Rebase branch (`git rebase`)
export extern "gita rebase" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Show reflogs (`git reflog`)
export extern "gita reflog" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Show remote settings (`git remote -v`)
export extern "gita remote" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Reset repository state (`git reset`)
export extern "gita reset" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Show detailed commit information (`git show`)
export extern "gita show" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Stash uncommitted changes (`git stash`)
export extern "gita stash" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Show edit statistics (`git diff --stat`)
export extern "gita stat" [
    ...gita-delegated-flags
    ...targets: string@gita-items.item                    # Target repo(s) or group(s) (default: all)
]

# Show working-tree status (`git status`)
export extern "gita st" [
    ...gita-delegated-flags
    ...targets: string@gita-items.item                    # Target repo(s) or group(s) (default: all)
]

# Show tags (`git tag -n`)
export extern "gita tag" [
    ...gita-delegated-flags
    target: string@gita-items.item                        # Target repo or group
    ...targets: string@gita-items.item                    # Additional target repo(s) or group(s)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
