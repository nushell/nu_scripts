# Completions for pre-commit, written in the completion language.
#
# Hook ids and repositories come from .pre-commit-config.yaml, or the file `--config` names, and
# refresh when it changes.

const pre_commit_stages = [commit-msg post-checkout post-commit post-merge post-rewrite pre-commit pre-merge-commit pre-push pre-rebase prepare-commit-msg manual]
const pre_commit_hook_types = [pre-commit pre-merge-commit pre-push prepare-commit-msg commit-msg post-commit post-checkout post-merge post-rewrite]

# Hook ids of .pre-commit-config.yaml (or of the file given with `--config`).
@refresh --watch [.pre-commit-config.yaml]
export def pre-commit-hooks [--config(-c): string]: nothing -> table<value: string, description: string> {
    try {
        open ($config | default .pre-commit-config.yaml)
        | get repos
        | each {|r| $r.hooks | each {|h| {value: $h.id, description: ($h.name? | default $r.repo)} } }
        | flatten
        | uniq-by value
    } catch { [] }
}

# Repositories of .pre-commit-config.yaml, for `autoupdate --repo`.
@refresh --watch [.pre-commit-config.yaml]
export def pre-commit-repos [--config(-c): string]: nothing -> list<string> {
    try { open ($config | default .pre-commit-config.yaml) | get repos.repo | where $it not-in [local meta] } catch { [] }
}

# Manage and run multi-language git hooks.
export extern pre-commit [
    (
        --help(-h)       # Print help
        | --version(-V)  # Show program's version number and exit
    )?
]

# Update the hooks to their latest versions.
export extern "pre-commit autoupdate" [
    --config(-c): path                   # Path to alternate config file
    --jobs(-j): int                      # Number of threads to use (default 1)
    --repo*: string@pre-commit-repos     # Only update this repository (repeatable)
    (
        --bleeding-edge                  # Update to the tip of HEAD, not the latest tag
        | --freeze                       # Store "frozen" hashes in `rev` instead of tag names
    )?
    --help(-h)                           # Print help
    --color: string@[auto always never]  # When to use colour (default auto)
]

# Remove the cached hook environments.
export extern "pre-commit clean" [
    --help(-h)                           # Print help
    --color: string@[auto always never]  # When to use colour (default auto)
]

# Remove unused cached repositories.
export extern "pre-commit gc" [
    --help(-h)                           # Print help
    --color: string@[auto always never]  # When to use colour (default auto)
]

# Print help for a command.
export extern "pre-commit help" [
    help_cmd?: string@[autoupdate clean init-templatedir gc install install-hooks migrate-config run try-repo uninstall validate-config validate-manifest sample-config help]  # Command to show help for
    --help(-h)  # Print help
]

# Install the hook script in a git template directory.
export extern "pre-commit init-templatedir" [
    directory: string@none                           # The directory in which to write the hook script
    --config(-c): path                               # Path to alternate config file
    --no-allow-missing-config                        # Assume cloned repos should have a `pre-commit` config
    --hook-type(-t)*: string@$pre_commit_hook_types  # Hook type to use
    --help(-h)                                       # Print help
    --color: string@[auto always never]              # When to use colour (default auto)
]

# Install the pre-commit script into .git/hooks.
export extern "pre-commit install" [
    --config(-c): path                               # Path to alternate config file
    --no-allow-missing-config                        # Assume cloned repos should have a `pre-commit` config
    --overwrite(-f)                                  # Overwrite existing hooks / remove migration mode
    --install-hooks                                  # Whether to install hook environments for all environments in the config file
    --hook-type(-t)*: string@$pre_commit_hook_types  # Hook type to use
    --help(-h)                                       # Print help
    --color: string@[auto always never]              # When to use colour (default auto)
]

# Install the hook environments of the configuration.
export extern "pre-commit install-hooks" [
    --help(-h)                           # Print help
    --color: string@[auto always never]  # When to use colour (default auto)
]

# Migrate the configuration to the newest format.
export extern "pre-commit migrate-config" [
    --config(-c): path                   # Path to alternate config file
    --help(-h)                           # Print help
    --color: string@[auto always never]  # When to use colour (default auto)
]

# Run hooks.
export extern "pre-commit run" [
    hook?: string@pre-commit-hooks                # A single hook-id to run
    --config(-c): path                            # Path to alternate config file
    --verbose(-v)
    (
        --all-files(-a)                           # Run on all the files in the repo
        | --files: path                           # Specific filenames to run hooks on
    )?
    --show-diff-on-failure                        # When hooks fail, run `git diff` directly afterward
    --hook-stage: string@$pre_commit_stages       # The stage during which the hook is fired
    --remote-branch: string@none                  # Remote branch ref used by `git push`
    --local-branch: string@none                   # Local branch ref used by `git push`
    (
        --from-ref: string@none                   # Original ref of a from_ref...to_ref diff (with --to-ref)
        | --source(-s): string@none               # Original ref of a from_ref...to_ref diff (with --to-ref)
    )?
    (
        --to-ref: string@none                     # Destination ref of a from_ref...to_ref diff (with --from-ref)
        | --origin(-o): string@none               # Destination ref of a from_ref...to_ref diff (with --from-ref)
    )?
    --pre-rebase-upstream: string@none            # The upstream from which the series was forked
    --pre-rebase-branch: string@none              # The branch being rebased, and is not set when rebasing the current branch
    --commit-msg-filename: string@none            # Filename to check when running during `commit-msg`
    --prepare-commit-message-source: string@none  # Source of the commit message (prepare-commit-msg)
    --commit-object-name: string@none             # Commit object name (prepare-commit-msg)
    --remote-name: string@none                    # Remote name used by `git push`
    --remote-url: string@none                     # Remote url used by `git push`
    --checkout-type: string@[0 1]                 # 1 for a branch checkout, 0 for a file checkout (post-checkout)
    --is-squash-merge: string@[0 1]               # During a post-merge hook, indicates whether the merge was a squash merge
    --rewrite-command: string@none                # During a post-rewrite hook, specifies the command that invoked the rewrite
    --help(-h)                                    # Print help
    --color: string@[auto always never]           # When to use colour (default auto)
]

# Print a sample .pre-commit-config.yaml.
export extern "pre-commit sample-config" [
    --help(-h)                           # Print help
    --color: string@[auto always never]  # When to use colour (default auto)
]

# Try the hooks of a repository.
export extern "pre-commit try-repo" [
    repo: path                                    # Repository to source hooks from
    hook?: string@none                            # A single hook-id to run
    --config(-c): path                            # Path to alternate config file
    --verbose(-v)
    --ref: string@none                            # Manually select a rev to run against, otherwise the `HEAD` revision will be used
    --all-files(-a)                               # Run on all the files in the repo
    --files: path                                 # Specific filenames to run hooks on
    --show-diff-on-failure                        # When hooks fail, run `git diff` directly afterward
    --hook-stage: string@$pre_commit_stages       # The stage during which the hook is fired
    --remote-branch: string@none                  # Remote branch ref used by `git push`
    --local-branch: string@none                   # Local branch ref used by `git push`
    (
        --from-ref: string@none                   # Original ref of a from_ref...to_ref diff (with --to-ref)
        | --source(-s): string@none               # Original ref of a from_ref...to_ref diff (with --to-ref)
    )?
    (
        --to-ref: string@none                     # Destination ref of a from_ref...to_ref diff (with --from-ref)
        | --origin(-o): string@none               # Destination ref of a from_ref...to_ref diff (with --from-ref)
    )?
    --pre-rebase-upstream: string@none            # The upstream from which the series was forked
    --pre-rebase-branch: string@none              # The branch being rebased, and is not set when rebasing the current branch
    --commit-msg-filename: string@none            # Filename to check when running during `commit-msg`
    --prepare-commit-message-source: string@none  # Source of the commit message (prepare-commit-msg)
    --commit-object-name: string@none             # Commit object name (prepare-commit-msg)
    --remote-name: string@none                    # Remote name used by `git push`
    --remote-url: string@none                     # Remote url used by `git push`
    --checkout-type: string@[0 1]                 # 1 for a branch checkout, 0 for a file checkout (post-checkout)
    --is-squash-merge: string@[0 1]               # During a post-merge hook, indicates whether the merge was a squash merge
    --rewrite-command: string@none                # During a post-rewrite hook, specifies the command that invoked the rewrite
    --help(-h)                                    # Print help
    --color: string@[auto always never]           # When to use colour (default auto)
]

# Remove the pre-commit script from .git/hooks.
export extern "pre-commit uninstall" [
    --config(-c): path                               # Path to alternate config file
    --hook-type(-t)*: string@$pre_commit_hook_types  # Hook type to use
    --help(-h)                                       # Print help
    --color: string@[auto always never]              # When to use colour (default auto)
]

# Validate configuration files.
export extern "pre-commit validate-config" [
    ...filenames: path                   # Paths to config files
    --help(-h)                           # Print help
    --color: string@[auto always never]  # When to use colour (default auto)
]

# Validate hook manifest files.
export extern "pre-commit validate-manifest" [
    ...filenames: path                   # Paths to manifest files
    --help(-h)                           # Print help
    --color: string@[auto always never]  # When to use colour (default auto)
]
