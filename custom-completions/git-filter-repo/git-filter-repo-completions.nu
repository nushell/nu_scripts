# Completions for git-filter-repo, in the completion language.
#
# Models every option, sequence (`OLD:NEW` path/tag renames, `SIZE[K|M|G]` blob
# thresholds), and mutual-exclusion check in `FilteringOptions` for both
# `git filter-repo` and standalone `git-filter-repo`.

const GIT_FILTER_REPO_REPLACE_REFS = {
    delete-no-add: "Delete existing replace refs and add no new ones"
    delete-and-add: "Delete existing replace refs and add new ones"
    update-no-add: "Update existing replace refs without adding new ones"
    update-or-add: "Update existing replace refs or add on repeat runs"
    update-and-add: "Update existing replace refs and add new mappings"
    old-default: "Legacy pre-2.45 replace-ref behavior"
}

const GIT_FILTER_REPO_PRUNE = {
    always: "Always prune matching commits"
    auto: "Prune only commits that become empty or degenerate"
    never: "Never prune matching commits"
}

const GIT_FILTER_REPO_SIZE_UNITS = {
    K: "Kilobytes (1024 bytes)"
    M: "Megabytes (1024 KiB)"
    G: "Gigabytes (1024 MiB)"
}

# Run git quietly in `--source` or the current working directory.
def --wrapped git-filter-repo-git [source_dir: any, git_dir: any, work_tree: any, ...args: string]: nothing -> string {
    let globals = (
        (if ($source_dir | is-not-empty) { [-C ($source_dir | into string)] } else { [] })
        | append (if $git_dir != null { [--git-dir $git_dir] } else { [] })
        | append (if $work_tree != null { [--work-tree $work_tree] } else { [] })
    )
    let res = with-env {GIT_TERMINAL_PROMPT: '0'} {
        '' | ^git --no-optional-locks ...$globals ...$args | complete
    }
    if $res.exit_code == 0 { $res.stdout } else { '' }
}

# Branches, tags, and refs for `--refs`, `--state-branch`, and `--tag-rename`.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-filter-repo-refs [
    --source: directory
    --git-dir: string
    --work-tree: string
]: nothing -> table<ref: string, kind: string, description: string> {
    let branches = (
        git-filter-repo-git $source $git_dir $work_tree for-each-ref --format '%(refname:short)%09branch%09%(contents:subject)' refs/heads refs/remotes
        | lines
        | parse "{ref}\t{kind}\t{description}"
        | where {|r| not ($r.ref | str ends-with '/HEAD') }
    )
    let tags = (
        git-filter-repo-git $source $git_dir $work_tree for-each-ref --sort=-creatordate --format '%(refname:short)%09tag%09%(contents:subject)' refs/tags
        | lines
        | parse "{ref}\t{kind}\t{description}"
    )
    [{ref: HEAD, kind: head, description: "Current checked-out commit"} {ref: --all, kind: revarg, description: "All refs in refs/ and HEAD"}]
    | append $branches
    | append $tags
    | uniq-by ref
}

# `OLD_NAME:NEW_NAME` path rename specification (either side may be empty)
type git-filter-repo-path-rename = [(old: path)? ":" (new: path)?]

# `OLD:NEW` tag prefix rename specification (either side may be empty)
type git-filter-repo-tag-rename = [(old: string@git-filter-repo-refs.ref(kind: tag))? ":" (new: string)?]

# Blob size threshold in bytes or with `K`, `M`, or `G` suffix
type git-filter-repo-size = [size: int (unit: string@$GIT_FILTER_REPO_SIZE_UNITS)?]

# git-filter-repo filtering, renaming, callback, and control options
type git-filter-repo-flags = (
    --analyze                                             # Analyze history and write size reports
    --report-dir: directory                               # Directory to write analysis reports
    --invert-paths                                        # Invert path selection to drop matches
    --path(--path-match)*: path                           # Exact file or directory path to include
    --path-glob*: glob                                    # Glob pattern of paths to include
    --path-regex*: string                                 # Regex pattern of paths to include
    --use-base-name                                       # Match file basenames instead of full paths
    --path-rename(--path-rename-match)*: git-filter-repo-path-rename  # Rename paths matching OLD_NAME:NEW_NAME
    --paths-from-file*: path                              # File with path filter/rename directives
    --subdirectory-filter*: directory                     # Extract subdirectory as new project root
    --to-subdirectory-filter*: directory                  # Move project root into subdirectory
    --replace-text: path                                  # File of blob text replacement rules
    --strip-blobs-bigger-than: git-filter-repo-size       # Strip blobs bigger than size (e.g. 5M)
    --strip-blobs-with-ids: path                          # File of blob object IDs to strip
    --tag-rename*: git-filter-repo-tag-rename             # Rename tag prefix OLD:NEW
    --replace-message: path                               # File of commit/tag message replacements
    --preserve-commit-hashes                              # Do not rewrite commit hashes in messages
    --preserve-commit-encoding                            # Do not re-encode messages into UTF-8
    --mailmap: path                                       # Rewrite authors/committers via mailmap
    --use-mailmap                                         # Rewrite authors/committers via .mailmap
    --replace-refs: string@$GIT_FILTER_REPO_REPLACE_REFS  # Policy for refs/replace/ commit mappings
    --prune-empty: string@$GIT_FILTER_REPO_PRUNE          # Policy for pruning empty commits
    --prune-degenerate: string@$GIT_FILTER_REPO_PRUNE     # Policy for pruning degenerate merges
    --no-ff                                               # Keep first-parent degenerate merges
    --filename-callback: string                           # Python callback body or file for paths
    --file-info-callback: string                          # Python callback for path, mode, and blob
    --message-callback: string                            # Python callback body or file for messages
    --name-callback: string                               # Python callback body or file for names
    --email-callback: string                              # Python callback body or file for emails
    --refname-callback: string                            # Python callback body or file for refnames
    --blob-callback: string                               # Python callback body or file for blobs
    --commit-callback: string                             # Python callback body or file for commits
    --tag-callback: string                                # Python callback body or file for tags
    --reset-callback: string                              # Python callback body or file for resets
    --sensitive-data-removal(--sdr)                       # Enable sensitive-data-removal guidance
    --no-fetch                                            # Skip origin fetch during SDR rewrite
    --source: directory                                   # Source git repository to read from
    --target: directory                                   # Target git repository to write to
    --date-order                                          # Process commits in timestamp order
    --help(-h)                                            # Show help message and exit
    --version                                             # Display git-filter-repo version and exit
    --proceed                                             # Bypass empty-arguments check
    --force(-f)                                           # Run even if repo is not a fresh clone
    --partial                                             # Rewrite subset of history keeping old refs
    --no-gc                                               # Skip automatic git gc after filtering
    --refs*: ...string@git-filter-repo-refs.ref           # Limit history rewrite to specified refs
    --dry-run                                             # Export and filter without modifying repo
    --debug                                               # Print extra diagnostic details
    --state-branch: string@git-filter-repo-refs.ref(kind: branch) # Branch storing incremental object map
    --stdin                                               # Read fast-export stream from stdin
    --quiet                                               # Pass --quiet to underlying git commands
)

# Rewrite or analyze Git repository history
@at-most-one [--mailmap --use-mailmap]
@at-most-one [--analyze --stdin]
@at-most-one [--analyze --path]
@at-most-one [--analyze --path-match]
@at-most-one [--analyze --path-glob]
@at-most-one [--analyze --path-regex]
@at-most-one [--analyze --path-rename]
@at-most-one [--analyze --path-rename-match]
@at-most-one [--analyze --paths-from-file]
@at-most-one [--analyze --subdirectory-filter]
@at-most-one [--analyze --to-subdirectory-filter]
@at-most-one [--use-base-name --path-rename]
@at-most-one [--use-base-name --path-rename-match]
@at-most-one [--file-info-callback --stdin]
@at-most-one [--file-info-callback --blob-callback]
@at-most-one [--file-info-callback --filename-callback]
@example "Replace a sensitive string in all files" "git filter-repo --replace-text <(echo '<find>==><replacement>')"
@example "Extract a single folder, keeping history" "git filter-repo --path <path_to_folder>"
@example "Remove a single folder, keeping history" "git filter-repo --path <path_to_folder> --invert-paths"
@example "Move everything from sub-folder one level up" "git filter-repo --path-rename <path_to_folder>/:"
export extern "git filter-repo" [
    ...git-filter-repo-flags
]

# Rewrite or analyze Git repository history
@at-most-one [--mailmap --use-mailmap]
@at-most-one [--analyze --stdin]
@at-most-one [--analyze --path]
@at-most-one [--analyze --path-match]
@at-most-one [--analyze --path-glob]
@at-most-one [--analyze --path-regex]
@at-most-one [--analyze --path-rename]
@at-most-one [--analyze --path-rename-match]
@at-most-one [--analyze --paths-from-file]
@at-most-one [--analyze --subdirectory-filter]
@at-most-one [--analyze --to-subdirectory-filter]
@at-most-one [--use-base-name --path-rename]
@at-most-one [--use-base-name --path-rename-match]
@at-most-one [--file-info-callback --stdin]
@at-most-one [--file-info-callback --blob-callback]
@at-most-one [--file-info-callback --filename-callback]
export extern git-filter-repo [
    ...git-filter-repo-flags
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
