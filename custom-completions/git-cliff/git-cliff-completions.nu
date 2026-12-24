# Completions for git-cliff, in the completion language.
#
# Covers every option in `git-cliff/src/args.rs` for both `git-cliff` and
# `git cliff`, including optional-value flags (`--init?`, `--prepend?`,
# `--output?`, `--with-tag-message?`, `--bump?`), `OWNER/REPO` remote sequence
# validation, commit range completion, and config-driven `--style` / `--init`.

const GIT_CLIFF_BUMP = {
    auto: "Infer version bump from conventional commits"
    major: "Bump the major version component"
    minor: "Bump the minor version component"
    patch: "Bump the patch version component"
}

const GIT_CLIFF_STRIP = {
    header: "Strip the changelog header"
    footer: "Strip the changelog footer"
    all: "Strip both header and footer"
}

const GIT_CLIFF_SORT = {
    oldest: "Order section commits oldest first"
    newest: "Order section commits newest first"
}

# Run git quietly in `--repository` or the working directory.
def --wrapped git-cliff-git [repo: any, ...args: string]: nothing -> string {
    let dir_args = if ($repo | is-not-empty) { [-C ($repo | into string)] } else { [] }
    let res = with-env {GIT_TERMINAL_PROMPT: '0'} {
        '' | ^git --no-optional-locks ...$dir_args ...$args | complete
    }
    if $res.exit_code == 0 { $res.stdout } else { '' }
}

# Tags, branches, and recent commit SHAs for revision ranges and `--tag`.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-cliff-refs [--repository(-r): directory]: nothing -> table<ref: string, kind: string, description: string> {
    let tags = (
        git-cliff-git $repository for-each-ref --sort=-creatordate --format '%(refname:lstrip=2)%09tag%09%(contents:subject)' refs/tags
        | lines
        | parse "{ref}\t{kind}\t{description}"
    )
    let branches = (
        git-cliff-git $repository for-each-ref --format '%(refname:lstrip=2)%09branch%09%(contents:subject)' refs/heads refs/remotes
        | lines
        | parse "{ref}\t{kind}\t{description}"
        | where {|r| not ($r.ref | str ends-with '/HEAD') }
    )
    let commits = (
        git-cliff-git $repository log -n 30 '--format=%h%x09commit%x09%s'
        | lines
        | parse "{ref}\t{kind}\t{description}"
    )
    $tags | append $branches | append $commits | uniq-by ref
}

# Built-in `git-cliff --init` templates merged with `--templates-dir` `.toml` files.
@refresh 30sec
def git-cliff-templates [--templates-dir: directory]: nothing -> table<template: string, description: string> {
    let builtins = [
        [template description];
        [cocogitto "Cocogitto conventional changelog preset"]
        [detailed "Detailed changelog with commit bodies and authors"]
        [github "GitHub release notes style with PRs and usernames"]
        [github-keepachangelog "Keep a Changelog layout with GitHub links"]
        [keepachangelog "Keep a Changelog 1.1.0 format"]
        [minimal "Compact changelog listing commit subjects"]
        [scoped "Conventional commits grouped by scope"]
        [scoped-sorted "Conventional commits sorted by scope within groups"]
        [unconventional "Changelog grouping non-conventional commits"]
    ]
    let dir = $templates_dir | default ($env.GIT_CLIFF_TEMPLATES_DIR? | default '')
    let custom = if ($dir | is-not-empty) and ($dir | path exists) {
        try {
            %ls $dir
            | where type == file
            | get name
            | where {|p| ($p | path parse | get extension | str lowercase) == 'toml' }
            | each {|p| {template: ($p | path parse | get stem), description: "User-defined template"} }
        } catch { [] }
    } else {
        []
    }
    $custom | append $builtins | uniq-by template
}

# Named `[styles.<name>]` presets defined in the active `cliff.toml` config.
@refresh 30sec --watch [cliff.toml .cliff.toml .config/cliff.toml]
def git-cliff-styles [--config(-c): path]: nothing -> table<style: string, description: string> {
    let candidate = if ($config | is-not-empty) {
        $config
    } else if ($env.GIT_CLIFF_CONFIG? | is-not-empty) {
        $env.GIT_CLIFF_CONFIG
    } else {
        [cliff.toml .cliff.toml .config/cliff.toml]
        | where {|f| $f | path exists }
        | get -o 0
    }
    if ($candidate | is-empty) or not ($candidate | path exists) {
        return []
    }
    try {
        open --raw $candidate
        | from toml
        | get -o styles
        | default {}
        | columns
        | each {|s| {style: $s, description: $"Style from ($candidate | path basename)"} }
    } catch { [] }
}

# Single git revision with optional `~N` / `^N` ancestry suffixes
type git-cliff-rev = [rev: string@git-cliff-refs.ref (("~" | "^") (int)?)*]

# Commit or `BASE..HEAD` range accepted by `git-cliff [RANGE]`
type git-cliff-range = [(git-cliff-rev)? (".." (git-cliff-rev)?)?]

# Remote repository identifier (`OWNER/REPO` or `https://host/OWNER/REPO`)
type git-cliff-remote-repo = [owner: text "/" repo: string]

# git-cliff flags and options
type git-cliff-flags = (
    --help(-h)                                            # Print help information
    --version(-V)                                         # Print version information
    --verbose(-v --debug)*                                # Increase logging verbosity
    --init(-i)?: string@git-cliff-templates.template      # Write default or named config to cliff.toml
    --templates-dir: directory                            # Directory of user --init templates
    --list-templates                                      # List available --init template names
    --config(-c): path                                    # Configuration file path or built-in name
    --config-url: string                                  # URL of remote configuration file
    --style: string@git-cliff-styles.style                # Named changelog style from configuration
    --workdir(-w): directory@cwd                          # Set working directory
    --repository(-r)*: directory                          # Git repository path to process
    --include-path*: glob                                 # Commit path glob pattern to include
    --exclude-path*: glob                                 # Commit path glob pattern to exclude
    --tag-pattern: string                                 # Regex for matching git tags
    --with-commit*: string                                # Custom commit message to include
    --with-tag-message?: string                           # Custom tag message for latest release
    --skip-tags: string                                   # Regex of tags to skip in changelog
    --ignore-tags: string                                 # Regex of tags to ignore in changelog
    --count-tags: string                                  # Regex of tags to count in changelog
    --limit-tags: int                                     # Maximum number of tags to process
    --skip-commit*: string@git-cliff-refs.ref(kind: commit) # Commit SHA1 to skip in changelog
    --prepend(-p)?: path                                  # Prepend entries to changelog file
    --output(-o)?: path                                   # Write changelog output to file
    --tag(-t): string@git-cliff-refs.ref(kind: tag)       # Tag name for the latest version
    --bump?: string@$GIT_CLIFF_BUMP                       # Bump version for unreleased changes
    --bumped-version                                      # Print bumped version for unreleased changes
    --body(-b): string                                    # Template string for changelog body
    --body-file: path                                     # Read changelog body template from file
    --latest(-l)                                          # Process commits starting from latest tag
    --current                                             # Process commits belonging to current tag
    --unreleased(-u)                                      # Process commits not belonging to a tag
    --topo-order                                          # Sort tags topologically
    --use-branch-tags                                     # Include only tags on current branch
    --no-exec                                             # Disable external command execution
    --context(-x)                                         # Print changelog context as JSON
    --from-context: path                                  # Generate changelog from JSON context file
    --strip(-s): string@$GIT_CLIFF_STRIP                  # Strip given parts from changelog
    --sort: string@$GIT_CLIFF_SORT                        # Sort order of commits inside sections
    --github-token: string                                # GitHub API token
    --github-repo: git-cliff-remote-repo                  # GitHub repository (OWNER/REPO or URL)
    --gitlab-token: string                                # GitLab API token
    --gitlab-repo: git-cliff-remote-repo                  # GitLab repository (OWNER/REPO or URL)
    --gitea-token: string                                 # Gitea API token
    --gitea-repo: git-cliff-remote-repo                   # Gitea repository (OWNER/REPO or URL)
    --bitbucket-token: string                             # Bitbucket API token
    --bitbucket-repo: git-cliff-remote-repo               # Bitbucket repository (OWNER/REPO or URL)
    --azure-devops-token: string                          # Azure DevOps API token
    --azure-devops-repo: git-cliff-remote-repo            # Azure DevOps repo (OWNER/REPO or URL)
    --http-timeout: int                                   # HTTP timeout for remote requests in secs
    --use-native-tls                                      # Load TLS certs from native store
    --offline                                             # Disable network access for remote metadata
)

# Generate changelog files from Git history
@at-most-one [--latest --current --unreleased]
@at-most-one [--body --body-file]
export extern git-cliff [
    ...git-cliff-flags
    ...range: git-cliff-range                             # Commit range(s) to process
]

# Generate changelog files from Git history
@at-most-one [--latest --current --unreleased]
@at-most-one [--body --body-file]
@example "Generate a changelog from all commits in a Git repository and save it to `CHANGELOG.md`" "git cliff o> <CHANGELOG_md>"
@example "Generate a changelog from commits starting from the latest tag and print it to `stdout`" "git cliff -l"
@example "Generate a changelog from commits that belong to the current tag (use `git checkout` on a tag before this)" "git cliff --current"
@example "Generate a changelog from commits that do not belong to a tag" "git cliff -u"
@example "Write the default config file to `cliff.toml` in the current directory" "git cliff -i"
export extern "git cliff" [
    ...git-cliff-flags
    ...range: git-cliff-range                             # Commit range(s) to process
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
