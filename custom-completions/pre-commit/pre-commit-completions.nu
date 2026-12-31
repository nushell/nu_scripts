# Completions for pre-commit, written in the completion language.
#
# Hook ids and repositories come from .pre-commit-config.yaml, or the file `--config` names, and
# refresh when it changes.

const PRE_COMMIT_HOOK_TYPES = [
    commit-msg
    post-checkout
    post-commit
    post-merge
    post-rewrite
    pre-commit
    pre-merge-commit
    pre-push
    pre-rebase
    prepare-commit-msg
]

const PRE_COMMIT_STAGES = [
    commit-msg
    post-checkout
    post-commit
    post-merge
    post-rewrite
    pre-commit
    pre-merge-commit
    pre-push
    pre-rebase
    prepare-commit-msg
    manual
]

const PRE_COMMIT_COLORS = [auto always never]

const PRE_COMMIT_COMMANDS = [
    autoupdate
    clean
    gc
    hazmat
    help
    init-templatedir
    install
    install-hooks
    migrate-config
    run
    sample-config
    try-repo
    uninstall
    validate-config
    validate-manifest
]

# Hook ids of .pre-commit-config.yaml (or of the file given with `--config`).
@refresh --watch [.pre-commit-config.yaml]
export def pre-commit-hooks [
    --config(-c): path  # Alternate configuration file
]: nothing -> table<value: string, description: string> {
    try {
        open ($config | default .pre-commit-config.yaml)
        | get -o repos
        | default []
        | each {|r|
            let repo_name = $r.repo? | default ''
            $r.hooks? | default [] | each {|h|
                {value: $h.id, description: ($h.name? | default $repo_name)}
            }
        }
        | flatten
        | uniq-by value
    } catch { [] }
}

# Repositories of .pre-commit-config.yaml, for `autoupdate --repo`, with their revision.
@refresh --watch [.pre-commit-config.yaml]
export def pre-commit-repos [
    --config(-c): path  # Alternate configuration file
]: nothing -> table<value: string, description: string> {
    try {
        open ($config | default .pre-commit-config.yaml)
        | get -o repos
        | default []
        | where ($it.repo? | default '') not-in ['' local meta]
        | each {|r| {value: $r.repo, description: ($r.rev? | default 'configured repo')} }
        | uniq-by value
    } catch { [] }
}

# Options of `run` and `try-repo`
type pre-commit-run-flags = (
    --config(-c): path                                # Path to alternate config file
    --verbose(-v)                                     # Produce verbose output
    (
        --all-files(-a)                               # Run on all the files in the repo
        | --files: ...path                            # Specific filenames to run hooks on
    )?
    --show-diff-on-failure                            # Run `git diff` directly when hooks fail
    --fail-fast                                       # Stop after the first failing hook
    --hook-stage: string@$PRE_COMMIT_STAGES           # Stage during which the hook is fired
    --remote-branch: string                      # Remote branch ref used by `git push`
    --local-branch: string                       # Local branch ref used by `git push`
    (
        --from-ref: string                       # Original ref in a `from_ref...to_ref` diff
        | --source(-s): string                   # Original ref in a `from_ref...to_ref` diff
    )?
    (
        --to-ref: string                         # Destination ref in a `from_ref...to_ref` diff
        | --origin(-o): string                   # Destination ref in a `from_ref...to_ref` diff
    )?
    --pre-rebase-upstream: string                # Upstream from which the series was forked
    --pre-rebase-branch: string                  # Branch being rebased
    --commit-msg-filename: path                       # Commit message file for `commit-msg` stage
    --prepare-commit-message-source: string      # Source of commit message (`prepare-commit-msg`)
    --commit-object-name: string                 # Commit object name (`prepare-commit-msg`)
    --remote-name: string                        # Remote name used by `git push`
    --remote-url: string                         # Remote URL used by `git push`
    --checkout-type: string@[0 1]                     # 1 for branch checkout, 0 for file checkout
    --is-squash-merge: string@[0 1]                   # Whether post-merge hook was a squash merge
    --rewrite-command: string                    # Command that invoked post-rewrite
    --color: string@$PRE_COMMIT_COLORS                # When to use colour (default auto)
    --help(-h)                                        # Print help
)

# Manage and run multi-language git hooks.
export extern pre-commit [
    (
        --help(-h)       # Print help
        | --version(-V)  # Show program's version number and exit
    )?
]

# Update the hooks to their latest versions.
export extern "pre-commit autoupdate" [
    --config(-c): path                  # Path to alternate config file
    --bleeding-edge                     # Update to the tip of HEAD, not the latest tag
    --freeze                            # Store "frozen" hashes in `rev` instead of tag names
    --repo*: string@pre-commit-repos    # Only update this repository (repeatable)
    --jobs(-j): int                # Number of threads to use (default 1)
    --color: string@$PRE_COMMIT_COLORS  # When to use colour (default auto)
    --help(-h)                          # Print help
]

# Remove the cached hook environments.
export extern "pre-commit clean" [
    --color: string@$PRE_COMMIT_COLORS  # When to use colour (default auto)
    --help(-h)                          # Print help
]

# Remove unused cached repositories.
export extern "pre-commit gc" [
    --color: string@$PRE_COMMIT_COLORS  # When to use colour (default auto)
    --help(-h)                          # Print help
]

# Composable helper tools for hook `entry` definitions.
export extern "pre-commit hazmat" [
    --color: string@$PRE_COMMIT_COLORS  # When to use color (default auto)
    --help(-h)                          # Print help
]

# Change to a subdirectory and run a hook command on relative filenames.
export extern "pre-commit hazmat cd" [
    subdir: directory           # Subdirectory to enter before running command
    ...command: string@command  # Command to execute (followed by `--` and filenames)
]

# Run a command and exit 0 regardless of its exit code.
export extern "pre-commit hazmat ignore-exit-code" [
    ...command: string@command  # Command to execute
]

# Run a command once per filename argument.
export extern "pre-commit hazmat n1" [
    ...command: string@command  # Command to execute (followed by `--` and filenames)
]

# Print help for a command.
export extern "pre-commit help" [
    command?: string@$PRE_COMMIT_COMMANDS  # Command to show help for
    --help(-h)                             # Print help
]

# Install the hook script in a git template directory.
export extern "pre-commit init-templatedir" [
    directory: directory                             # The directory in which to write the hook script
    --config(-c): path                               # Path to alternate config file
    --no-allow-missing-config                        # Assume cloned repos should have a `pre-commit` config
    --hook-type(-t)*: string@$PRE_COMMIT_HOOK_TYPES  # Hook type to install (repeatable)
    --color: string@$PRE_COMMIT_COLORS               # When to use colour (default auto)
    --help(-h)                                       # Print help
]

# Install the pre-commit script into .git/hooks.
export extern "pre-commit install" [
    --config(-c): path                               # Path to alternate config file
    --overwrite(-f)                                  # Overwrite existing hooks / remove migration mode
    --install-hooks                                  # Also install the environments of every configured hook
    --hook-type(-t)*: string@$PRE_COMMIT_HOOK_TYPES  # Hook type to install (repeatable)
    --allow-missing-config                           # Keep exit code 0 when config file is missing
    --color: string@$PRE_COMMIT_COLORS               # When to use colour (default auto)
    --help(-h)                                       # Print help
]

# Install the hook environments of the configuration.
export extern "pre-commit install-hooks" [
    --config(-c): path                  # Alternate config file
    --color: string@$PRE_COMMIT_COLORS  # When to use colour (default auto)
    --help(-h)                          # Print help
]

# Migrate the configuration to the newest format.
export extern "pre-commit migrate-config" [
    --config(-c): path                  # Path to alternate config file
    --color: string@$PRE_COMMIT_COLORS  # When to use colour (default auto)
    --help(-h)                          # Print help
]

# Run hooks.
@example "Run pre-commit hooks on all files, staged or unstaged" "pre-commit run --all-files"
export extern "pre-commit run" [
    hook?: string@pre-commit-hooks  # A single hook-id to run
    ...pre-commit-run-flags
]

# Print a sample .pre-commit-config.yaml.
export extern "pre-commit sample-config" [
    --color: string@$PRE_COMMIT_COLORS  # When to use colour (default auto)
    --help(-h)                          # Print help
]

# Try the hooks of a repository.
export extern "pre-commit try-repo" [
    repo: path                          # Repository to source hooks from
    hook?: string                  # A single hook-id to run
    --ref(--rev): string           # Revision to run against (default HEAD)
    ...pre-commit-run-flags
]

# Remove the pre-commit script from .git/hooks.
export extern "pre-commit uninstall" [
    --config(-c): path                               # Path to alternate config file
    --hook-type(-t)*: string@$PRE_COMMIT_HOOK_TYPES  # Hook type to uninstall (repeatable)
    --color: string@$PRE_COMMIT_COLORS               # When to use colour (default auto)
    --help(-h)                                       # Print help
]

# Validate configuration files.
export extern "pre-commit validate-config" [
    ...filenames: path                  # Paths to config files
    --color: string@$PRE_COMMIT_COLORS  # When to use colour (default auto)
    --help(-h)                          # Print help
]

# Validate hook manifest files.
export extern "pre-commit validate-manifest" [
    ...filenames: path                  # Paths to manifest files
    --color: string@$PRE_COMMIT_COLORS  # When to use colour (default auto)
    --help(-h)                          # Print help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
