# Completions for git-absorb, in the completion language.
#
# Models both `git absorb` (as a subcommand of `git`) and standalone `git-absorb`
# from a single shared option spread, with a `--and-rebase` section opening `--`
# rebase option pass-through only when `--and-rebase` / `-r` is present.

const GIT_ABSORB_SHELLS = {
    bash: "Bourne Again shell completions"
    fish: "Friendly interactive shell completions"
    nushell: "Nushell completions"
    zsh: "Z shell completions"
    powershell: "PowerShell completions"
    elvish: "Elvish shell completions"
}

# Run git quietly without locks or terminal prompts; empty output outside a repo.
def --wrapped git-absorb-git [git_dir: any, work_tree: any, ...args: string]: nothing -> string {
    let globals = (
        (if $git_dir != null { [--git-dir $git_dir] } else { [] })
        | append (if $work_tree != null { [--work-tree $work_tree] } else { [] })
    )
    let res = with-env {GIT_TERMINAL_PROMPT: '0'} {
        '' | ^git --no-optional-locks ...$globals ...$args | complete
    }
    if $res.exit_code == 0 { $res.stdout } else { '' }
}

# Candidate base commits and refs for `--base(-b)`.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-absorb-bases [--git-dir: string, --work-tree: string]: nothing -> table<ref: string, description: string> {
    let refs = (
        git-absorb-git $git_dir $work_tree for-each-ref --format '%(refname:short)%09%(contents:subject)' refs/heads refs/remotes refs/tags
        | lines
        | parse "{ref}\t{description}"
        | where {|r| not ($r.ref | str ends-with '/HEAD') }
    )
    let commits = (
        git-absorb-git $git_dir $work_tree log -n 40 '--format=%h%x09%s'
        | lines
        | parse "{ref}\t{description}"
    )
    $refs | append $commits | uniq-by ref
}

# Common `git rebase` options offered after `--` when `--and-rebase` is set.
@refresh once
def git-absorb-rebase-opts []: nothing -> table<opt: string, description: string> {
    [
        [opt description];
        [--autostash "Stash local changes before rebasing"]
        [--no-autostash "Do not stash local changes before rebasing"]
        [--autosquash "Squash fixup! and squash! commits automatically"]
        [--no-autosquash "Do not auto-squash fixup! commits"]
        [--interactive "Edit the list of commits before rebasing"]
        [-i "Edit the list of commits before rebasing"]
        [--exec "Run shell command after each commit"]
        [-x "Run shell command after each commit"]
        [--keep-empty "Keep commits that start empty"]
        [--no-keep-empty "Drop commits that start empty"]
        [--rebase-merges "Preserve merge commits while rebasing"]
        [--update-refs "Update stacked branches pointing to rebased commits"]
        [--no-update-refs "Do not update stacked branches"]
        [--committer-date-is-author-date "Use author date as committer date"]
        [--ignore-date "Reset author date to current time"]
        [--signoff "Add Signed-off-by trailer to commits"]
        [--no-verify "Bypass pre-rebase hook"]
        [--quiet "Suppress rebase progress output"]
        [--verbose "Display diffstat of what changed upstream"]
        [--stat "Show diffstat of changes since last rebase"]
        [--no-stat "Do not show diffstat"]
        [--force-rebase "Individually replay all rebased commits"]
    ]
}

# git-absorb options
type git-absorb-flags = (
    --base(-b): string@git-absorb-bases.ref               # Base commit of the absorb stack
    --dry-run(-n)                                         # Do not make any actual changes
    --no-limit                                            # Remove the absorb stack limit
    --force-author                                        # Generate fixups to other authors' commits
    --force-detach                                        # Generate fixups even on detached HEAD
    --force(-f)                                           # Skip all safety checks
    --verbose(-v)                                         # Display verbose logging output
    --and-rebase(-r)                                      # Run git rebase if successful
    --whole-file(-w)                                      # Match changes against complete files
    --one-fixup-per-commit(-F)                            # Generate at most one fixup per commit
    --squash(-s)                                          # Create squash! commits instead of fixup!
    --message(-m): string                                 # Commit message body for all fixup commits
    --gen-completions: string@$GIT_ABSORB_SHELLS          # Print completions for given shell
    --help(-h)                                            # Print help information
    --version(-V)                                         # Print version information
)

# Automatically absorb staged changes into your current branch
export extern "git absorb" [
    ...git-absorb-flags
]

# Extra options passed through to `git rebase` when `--and-rebase` is active
export extern "git absorb --and-rebase" [
    --
    ...rebase_options: string@git-absorb-rebase-opts.opt  # Options forwarded to git rebase
]

# Automatically absorb staged changes into your current branch
export extern git-absorb [
    ...git-absorb-flags
]

# Extra options passed through to `git rebase` when `--and-rebase` is active
export extern "git-absorb --and-rebase" [
    --
    ...rebase_options: string@git-absorb-rebase-opts.opt  # Options forwarded to git rebase
]
