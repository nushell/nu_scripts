# Completions for jj (Jujutsu 0.48), written in the completion language.
#
# Revisions are typed revsets: changes, bookmarks, tags and `@` complete from the repository, and
# the language around them is part of the type: functions (`'ancestors(main)'`), ranges
# (`main..@`, `::@`), parents and children (`@-`, `x+`) and the set operators `|`, `&`, `~` (quote a
# revset that has parentheses or spaces). Bookmarks, remotes, tags, workspaces, operations and files
# come from jj itself through templates; every query passes `--ignore-working-copy`, so completing
# never snapshots the working copy or records an operation. The global options (`-R`, `--config`,
# `--no-pager`, ...) may follow any subcommand, and `-R` moves every provider to that repository.
# Aliases, jj's and your own (`jj tug`), complete like the commands they stand for. `jj-bookmarks`
# is also a user-facing command that returns a table.

# --- Helpers and providers ------------------------------------------------------------------------

# Read-only `jj` stdout lines (`--ignore-working-copy --color never --no-pager`), or `[]` on error.
def --wrapped jj-lines [...args: string]: nothing -> list<string> {
    try {
        let out = '' | ^jj ...$args --ignore-working-copy --color never --no-pager | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

# Short names of the subcommands that have subcommands of their own (`jj b l`, `jj op log`); `jj
# config list` lists `b` too, among jj's default aliases, but not `op`.
const jj_builtin_aliases = [
    [name expansion description];
    [b bookmark "Alias for bookmark"]
    [op operation "Alias for operation"]
]

# An alias's TOML array (`["log", "-r", "all()"]`) as one command line, words quoted as needed.
def jj-format-alias-expansion [raw: string]: nothing -> string {
    let words = try { $"v = ($raw)" | from toml | get v } catch { return '' }
    if ($words | describe) !~ '^list' or ($words | is-empty) { return '' }
    $words
    | each {|w|
        let s = $w | into string
        if $s =~ '[\s"''|&;()]' { $s | to nuon } else { $s }
    }
    | str join ' '
}

# jj's default aliases and the user's `[aliases]`, from `jj config list`, for `@expand`.
@refresh 1min
def jj-aliases []: nothing -> table<name: string, expansion: string, description: string> {
    let user = jj-lines config list aliases --include-defaults -T 'name ++ "\t" ++ value ++ "\n"'
    | parse "{key}\t{raw}"
    | each {|row|
        let alias_name = $row.key | str replace -r '^aliases\.' '' | str trim -c '"' | str trim -c "'"
        let expansion = jj-format-alias-expansion $row.raw
        {name: $alias_name, expansion: $expansion, description: $"Alias for ($expansion)"}
    }
    | where name != '' and expansion != ''
    $user | append $jj_builtin_aliases | uniq-by name
}

# The bookmarks, one row each: `name`, `remote`, `tracked`, `commit`, and first `description` line.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
@example "Names of the local bookmarks" { jj-bookmarks | where remote == "" | get name }
@example "Remote bookmarks that are not tracked yet" { jj-bookmarks | where remote != "" and not tracked | get name }
export def jj-bookmarks []: nothing -> table<name: string, remote: string, tracked: bool, commit: string, description: string> {
    jj-lines bookmark list --all-remotes -T 'name ++ "\t" ++ remote ++ "\t" ++ tracked ++ "\t" ++ if(normal_target, normal_target.commit_id().short() ++ "\t" ++ normal_target.description().first_line(), "\t(conflicted)") ++ "\n"'
    | parse "{name}\t{remote}\t{tracked}\t{commit}\t{description}"
    | where remote != 'git'
    | update tracked { $in == 'true' }
}

# Bookmarks as revsets name them: `name` and `name@remote`, with local status.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-bookmark-names []: nothing -> table<value: string, local: bool, description: string> {
    jj-bookmarks | each {|b|
        {
            value: (if $b.remote == '' { $b.name } else { $"($b.name)@($b.remote)" })
            local: ($b.remote == '')
            description: $b.description
        }
    }
}

# Bare bookmark names without `@remote`, for `bookmark[@remote]` sequences.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-bare-bookmarks []: nothing -> table<value: string, description: string> {
    jj-bookmarks
    | each {|b| {value: $b.name, description: $b.description} }
    | uniq-by value
}

# Tags (`name` and `name@remote`), with local status.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-tags []: nothing -> table<value: string, local: bool, description: string> {
    jj-lines tag list --all-remotes -T 'if(remote != "git", name ++ "\t" ++ remote ++ "\t" ++ if(normal_target, normal_target.description().first_line(), "(conflicted)") ++ "\n")'
    | parse "{name}\t{remote}\t{description}"
    | each {|t|
        {
            value: (if $t.remote == '' { $t.name } else { $"($t.name)@($t.remote)" })
            local: ($t.remote == '')
            description: $t.description
        }
    }
}

# Bare tag names without `@remote`, for `tag[@remote]` sequences.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-bare-tags []: nothing -> table<value: string, description: string> {
    jj-tags
    | each {|t| {value: ($t.value | split row '@' | first), description: $t.description} }
    | uniq-by value
}

# Revisions: `@`, `@-`, bookmarks, tags, workspace `@` symbols, and recent change IDs.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-revisions []: nothing -> table<value: string, description: string> {
    let symbols = [
        {value: '@', description: 'Working-copy change'}
        {value: '@-', description: 'Parent of working-copy change'}
    ]
    let ws_names = jj-lines workspace list -T 'name ++ "\n"'
    let ws_symbols = if ($ws_names | length) > 1 {
        $ws_names | each {|w| {value: $"($w)@", description: $"Working copy for workspace ($w)"} }
    } else { [] }
    let changes = jj-lines log --no-graph --limit 200 -T 'change_id.shortest(8) ++ if(divergent, "/" ++ change_offset) ++ "\t" ++ if(description, description.first_line(), "(no description)") ++ "\n"'
    | parse "{value}\t{description}"
    let tags = jj-tags | where local | each {|t| {value: $t.value, description: $"Tag: ($t.description)"} }
    $symbols ++ (jj-bookmark-names | select value description) ++ $tags ++ $ws_symbols ++ $changes
    | uniq-by value
}

# Configured Git remotes and their URLs.
@refresh 1min --watch [.jj/repo/store/git/config .git/config]
def jj-remotes []: nothing -> table<value: string, description: string> {
    jj-lines git remote list | parse --regex '^(?<value>\S+)\s+(?<description>.*)$'
}

# Recent operations from the operation log, newest first.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-operations []: nothing -> table<value: string, description: string> {
    let ops = jj-lines operation log --no-graph --limit 200 -T 'id.short() ++ "\t" ++ description.first_line() ++ "\n"'
    | parse "{value}\t{description}"
    [{value: '@', description: 'Current operation'}] | append $ops | uniq-by value
}

# Tracked files in the working-copy revision.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-tracked-files []: nothing -> table<value: string, description: string> {
    jj-lines file list | each {|f| {value: $f, description: 'Tracked'} }
}

# Changed files in the working-copy revision, falling back to tracked files when clean.
@refresh 10sec --watch [.jj/repo/op_heads/heads]
def jj-changed-files []: nothing -> table<value: string, description: string> {
    let kinds = {M: 'Modified', A: 'Added', D: 'Deleted', R: 'Renamed', C: 'Copied'}
    let changed = jj-lines diff --summary | parse --regex '^(?<code>\S) (?<value>.+)$'
    | each {|row| {value: $row.value, description: ($kinds | get -o $row.code | default $row.code)} }
    if ($changed | is-empty) { jj-tracked-files } else { $changed }
}

# Active sparse patterns in the current workspace, falling back to tracked files.
@refresh 15sec --watch [.jj/repo/op_heads/heads]
def jj-sparse-paths []: nothing -> table<value: string, description: string> {
    let patterns = jj-lines sparse list | each {|p| {value: $p, description: 'Sparse pattern'} }
    if ($patterns | is-empty) { jj-tracked-files } else { $patterns }
}

# Workspaces registered in the repository.
@refresh 1min --watch [.jj/repo/op_heads/heads]
def jj-workspaces []: nothing -> table<value: string, description: string> {
    jj-lines workspace list -T 'name ++ "\t" ++ if(target.description(), target.description().first_line(), "(no description)") ++ "\n"'
    | parse "{value}\t{description}"
}

# All known configuration keys (set and built-in defaults), with current values.
@refresh 30sec
def jj-config-names []: nothing -> table<value: string, description: string> {
    let rows = jj-lines config list --include-defaults -T 'name ++ "\t" ++ stringify(value).replace(regex:"\\n\\s*", " ") ++ "\n"'
    | parse "{value}\t{description}"
    if ($rows | is-not-empty) {
        $rows | uniq-by value
    } else {
        jj-lines config list -T 'name ++ "\t" ++ value ++ "\n"' | parse "{value}\t{description}"
    }
}

# Configured external merge/diff tool names from `merge-tools.*`.
@refresh 30sec
def jj-configured-tools []: nothing -> list<string> {
    jj-lines config list merge-tools --include-defaults -T 'name ++ "\n"'
    | parse --regex '^merge-tools\.(?<tool>[^.\s]+)'
    | get tool
    | uniq
}

# Built-in and configured diff formatters for `--tool` on diff/log/show commands.
@refresh 30sec
def jj-diff-formatters []: nothing -> list<string> {
    [:color-words :git :summary :stat :types :name-only] | append (jj-configured-tools) | uniq
}

# Built-in and configured diff editors for `--tool` on interactive edit commands.
@refresh 30sec
def jj-diff-editors []: nothing -> list<string> {
    [:builtin] | append (jj-configured-tools) | uniq
}

# Built-in and configured 3-way merge tools for `jj resolve --tool`.
@refresh 30sec
def jj-merge-editors []: nothing -> list<string> {
    [:builtin :editor :ours :theirs] | append (jj-configured-tools) | uniq
}

# Configured template aliases for `-T` / `--template`.
@refresh 30sec
def jj-templates []: nothing -> list<string> {
    jj-lines config list template-aliases --include-defaults -T 'name ++ "\n"'
    | each {|k| $k | str replace -r '^template-aliases\.' '' | str trim -c '"' | str trim -c "'" | split row '(' | first }
    | where $it != ''
    | append [builtin_log_compact builtin_log_comfortable builtin_log_detailed builtin_log_oneline builtin_log_redacted builtin_op_log_compact builtin_op_log_comfortable]
    | uniq
}

# Top-level `jj` subcommands for `jj help`.
@refresh once
def jj-commands []: nothing -> table<value: string, description: string> {
    let out = try { '' | ^jj --help --color never | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | skip until {|l| $l == 'Commands:' } | skip 1 | take while {|l| $l starts-with '  ' }
    | parse --regex '^\s+(?<value>\S+)\s+(?<description>.*)$'
}

# --- Constants and structured word sequence types -------------------------------------------------

# All built-in revset functions and standard revset aliases in Jujutsu 0.48.
const jj_revset_functions = {
    all: "Every visible commit"
    none: "No commit"
    root: "The root commit"
    trunk: "Main bookmark of default remote"
    mine: "Commits authored by you"
    empty: "Commits modifying no files"
    merges: "Merge commits"
    forks: "Commits with multiple children"
    conflicts: "Commits containing conflicts"
    divergent: "Divergent changes"
    immutable: "Immutable commits"
    immutable_heads: "Heads of immutable commits"
    mutable: "Mutable commits"
    visible: "Visible commits"
    hidden: "Hidden commits"
    visible_heads: "Visible head commits"
    working_copies: "Working-copy commits across workspaces"
    ancestors: "ancestors(x[, depth]): x and ancestors"
    first_ancestors: "first_ancestors(x[, depth]): first-parent chain"
    descendants: "descendants(x[, depth]): x and descendants"
    parents: "parents(x[, depth]): parent commits of x"
    first_parent: "first_parent(x[, depth]): first parent of x"
    children: "children(x[, depth]): child commits of x"
    heads: "heads(x): commits in x with no descendants in x"
    roots: "roots(x): commits in x with no ancestors in x"
    connected: "connected(x): same as x::x"
    reachable: "reachable(srcs, domain): commits reachable in domain"
    fork_point: "fork_point(x): common ancestors of x"
    merge_point: "merge_point(x): common descendants of x"
    bisect: "bisect(x): midpoint commits for bisection"
    exactly: "exactly(x, count): x if size matches count"
    latest: "latest(x[, count]): newest commits in x"
    present: "present(x): x, or empty if missing"
    coalesce: "coalesce(x, ...): first non-empty revset"
    change_id: "change_id(prefix): commits matching change ID"
    commit_id: "commit_id(prefix): commits matching commit ID"
    bookmarks: "bookmarks([pattern]): local bookmark targets"
    remote_bookmarks: "remote_bookmarks([pattern[, remote]])"
    tracked_remote_bookmarks: "Tracked remote bookmark targets"
    untracked_remote_bookmarks: "Untracked remote bookmark targets"
    tags: "tags([pattern]): local tag targets"
    remote_tags: "remote_tags([pattern[, remote]])"
    tracked_remote_tags: "Tracked remote tag targets"
    untracked_remote_tags: "Untracked remote tag targets"
    git_refs: "All Git refs"
    git_head: "Git HEAD target"
    description: "description(pattern): match commit description"
    subject: "subject(pattern): match first description line"
    author: "author(pattern): match author name or email"
    author_name: "author_name(pattern): match author name"
    author_email: "author_email(pattern): match author email"
    author_date: "author_date(pattern): match author timestamp"
    committer: "committer(pattern): match committer name or email"
    committer_name: "committer_name(pattern): match committer name"
    committer_email: "committer_email(pattern): match committer email"
    committer_date: "committer_date(pattern): match committer date"
    files: "files(fileset): commits modifying matching paths"
    diff_contains: "diff_contains(text[, files]): match diff text"
    diff_lines: "diff_lines(pattern[, files]): match changed lines"
    diff_lines_added: "diff_lines_added(pattern[, files]): added lines"
    diff_lines_removed: "diff_lines_removed(pattern[, files]): removed lines"
    signed: "Cryptographically signed commits"
    at_operation: "at_operation(op, x): evaluate x at operation"
}

const jj_sort_keys = [
    name name-
    author-name author-name-
    author-email author-email-
    author-date author-date-
    committer-name committer-name-
    committer-email committer-email-
    committer-date committer-date-
]

const jj_chmod_modes = {
    normal: "Make paths non-executable"
    executable: "Make paths executable"
    n: "Make paths non-executable (short)"
    x: "Make paths executable (short)"
}

const jj_help_keywords = {
    bookmarks: "Named pointers to revisions"
    config: "How and where to set configuration options"
    filesets: "Functional language for selecting file sets"
    glossary: "Definitions of Jujutsu terms"
    revsets: "Functional language for selecting revisions"
    templates: "Functional language to customize output"
    tutorial: "Tutorial to get started with jj"
}

# TOML `key=value` pair passed to `--config`.
type jj-config-pair = [key: string@jj-config-names.value "=" value: text]

# `name=revision` mapping passed to `jj git push --named`.
type jj-named-revision = [name: string "=" revset: jj-revset]

# `bookmark[@remote]` reference passed to `jj bookmark track` / `untrack`.
type jj-bookmark-remote = [bookmark: string@jj-bare-bookmarks.value ("@" remote: string@jj-remotes.value)?]

# `tag[@remote]` reference passed to `jj tag track` / `untrack`.
type jj-tag-remote = [tag: string@jj-bare-tags.value ("@" remote: string@jj-remotes.value)?]

# Revset operand: `@`, a change, bookmark or tag, a function call, or a grouped revset.
type jj-revset-atom = [
    "@"
    | rev: string@jj-revisions.value
    | fn: string@$jj_revset_functions "(" (" ")* (jj-revset ((" ")* "," (" ")* jj-revset)*)? (" ")* ")"
    | "(" (" ")* jj-revset (" ")* ")"
]

# Revset term: a prefix (`~`, `::`, `..`), an operand with its parent `-` and child `+` suffixes,
# and a range (`x::y`, `x..y`). `sub-main-` is the parents of `sub-main`.
type jj-revset-term = [
    ("~" | "::" | "..")?
    rev: jj-revset-atom
    ("-" | "+")*
    (("::" | "..") (end: jj-revset-atom ("-" | "+")*)?)?
]

# Revset expression: terms combined with union `|`, intersection `&`, or difference `~`.
type jj-revset = [jj-revset-term ((" ")* ("|" | "&" | "~") (" ")* jj-revset-term)*]

# Fileset pattern over modified working-copy files, supporting all Jujutsu pattern prefixes.
type jj-fileset = [
    (
        "glob:" | "glob-i:" | "prefix-glob:" | "prefix-glob-i:"
        | "file:" | "cwd:"
        | "root:" | "root-file:" | "root-glob:" | "root-glob-i:"
        | "root-prefix-glob:" | "root-prefix-glob-i:"
    )?
    file: string@jj-changed-files.value
]

# Fileset pattern over all tracked files in the revision, supporting all Jujutsu pattern prefixes.
type jj-fileset-tracked = [
    (
        "glob:" | "glob-i:" | "prefix-glob:" | "prefix-glob-i:"
        | "file:" | "cwd:"
        | "root:" | "root-file:" | "root-glob:" | "root-glob-i:"
        | "root-prefix-glob:" | "root-prefix-glob-i:"
    )?
    file: string@jj-tracked-files.value
]

# --- Semantic shared option groups ----------------------------------------------------------------

# Diff format options
type jj-diff-grouped-opts = (
    (
        --summary(-s)                              # Show modified/added/deleted status per path
        | --stat                                   # Show a histogram of changes
        | --types                                  # Show file type before and after per path
        | --name-only                              # Show only changed file paths
    )?
    (
        --git                                      # Show a Git-format diff
        | --color-words                            # Show a word-level color diff
    )?
    --tool: string@jj-diff-formatters              # Generate diff with external or `:builtin` tool
    --context: int                                 # Number of context lines to show
)

# Diff format options
type jj-diff-flat-opts = (
    --summary(-s)                                  # Show modified/added/deleted status per path
    --stat                                         # Show a histogram of changes
    --types                                        # Show file type before and after per path
    --name-only                                    # Show only changed file paths
    --git                                          # Show a Git-format diff
    --color-words                                  # Show a word-level color diff
    --tool: string@jj-diff-formatters              # Generate diff with external or `:builtin` tool
    --context: int                                 # Number of context lines to show
)

# Rebase destination options
type jj-destination-opts = (
    --onto(-o --destination -d)*: jj-revset        # Target revision(s) to place onto
    --insert-after(-A --after)*: jj-revset         # Revision(s) to insert after
    --insert-before(-B --before)*: jj-revset       # Revision(s) to insert before
)

# Config file scope options
type jj-config-target-opts = (
    (
        --user                                     # Target user-level config
        | --repo                                   # Target repo-level config
        | --workspace                              # Target workspace-level config
        | --file: path                             # Target explicit config file path
    )?
)

# --- Top-level `jj` and subcommands ---------------------------------------------------------------

# Jujutsu version control system
@global [
    --repository --ignore-working-copy --no-integrate-operation --ignore-immutable
    --at-operation --debug --color --quiet --no-pager --config --config-file --help
]
@expand jj-aliases
@example "Create a new bookmark at the given revision" "jj b c -r <revision> <name>"
@example "Move an existing bookmark to another revision" "jj b m -t <revision> <name>"
@example "Track given remote bookmarks" "jj b t <name>@<remote>"
@example "Delete a bookmark, and propagate the deletion to remotes on the next push" "jj b d <name>"
@example "Forget a bookmark locally, without marking its deletion to be pushed" "jj b f <name>"
@example "Abandon a specific operation" "jj op abandon <operation_id>"
@example "Abandon a specific operation and all of its ancestors" "jj op abandon ..<operation_id>"
@example "Discard recent operations after restoring to an earlier state" "jj op abandon <operation_id>..@-"
@example "Compare repository changes in a specific operation to its parent" "jj op diff --op <operation_id>"
@example "Compare repository changes between two specific operations" "jj op diff -f <from_op> -t <to_op>"
@example "Show diff with a patch of modifications to changes" "jj op diff -p --op <operation_id>"
@example "Show diff as a histogram of changes" "jj op diff --stat --op <operation_id>"
@example "Show diff without a graph" "jj op diff -G --op <operation_id>"
@example "Integrate an unintegrated operation into the operation log" "jj op integrate <operation_id>"
@example "Limit the number of operations to show" "jj op log -n <count>"
@example "Show operations in reverse order (oldest first)" "jj op log --reversed"
@example "Show operations without a graph" "jj op log -G"
@example "Render the operation log using a custom template" 'jj op log -T "<template>"'
@example "Restore the repository state at a specific operation" "jj op restore <operation_id>"
@example "Restore only the repository state and local bookmarks (ignoring remote-tracking bookmarks)" "jj op restore --what repo <operation_id>"
@example "Revert the most recent operation" "jj op revert"
@example "Revert a specific operation" "jj op revert <operation_id>"
@example "Revert only the repository state and local bookmarks of an operation" "jj op revert --what repo <operation_id>"
@example "Show repository changes in the current operation compared to its parent" "jj op show"
@example "Show repository changes in a specific operation" "jj op show <operation_id>"
@example "Show repository changes with patch details" "jj op show -p <operation_id>"
@example "Show a summary of changed paths in an operation" "jj op show -s <operation_id>"
@example "Show a histogram of changes in an operation" "jj op show --stat <operation_id>"
@example "Show changes without a graph" "jj op show -G <operation_id>"
@example "Abandon a specific operation" "jj op abandon <operation>"
@example "Restore the repository to its state at a given operation" "jj op restore <operation>"
@example "Revert an earlier operation by applying its inverse" "jj op revert <operation>"
@example "Show changes to the repository in an operation" "jj op show <operation>"
@example "Show stat, summary, and patch of modifications of an operation" "jj op show <--stat> -s -p <operation>"
@example "Show diff as a histogram of changes" "jj op diff <--stat> --op <operation_id>"
@example "Execute a jj subcommand without snapshotting the working copy" "jj --ignore-working-copy <subcommand>"
@example "Execute a jj subcommand at an operation" "jj --at-op <operation> <subcommand>"
export extern jj [
    --repository(-R): directory@cwd                # Repository path to operate on
    --ignore-working-copy                          # Skip working-copy snapshot and update
    --no-integrate-operation                       # Create operation without integrating it
    --ignore-immutable                             # Allow rewriting immutable commits
    --at-operation(--at-op): string@jj-operations.value  # Load repository at given operation
    --debug                                        # Enable debug logging
    --color: string@[always never debug auto]      # When to colorize output
    --quiet                                        # Silence non-primary command output
    --no-pager                                     # Disable the pager
    --config*: jj-config-pair                      # Set TOML config option (name=value)
    --config-file*: path                           # Load extra TOML configuration file
    --help(-h)                                     # Print help
]

# Print Jujutsu version
@expand jj-aliases
export extern jj [
    --version(-V)                                  # Print version
]

# Abandon revisions and rebase descendants onto their parents
@example "Abandon revisions specified by given revsets (e.g. `B::D`, `A..D`, `B|C|D`, etc.)" "jj abandon <revsets>"
@example "Abandon revisions, without deleting their bookmarks and moving them to the parent revisions instead" "jj abandon --retain-bookmarks <revsets>"
@example "Abandon revisions, without modifying the contents of their children" "jj abandon --restore-descendants <revsets>"
export extern "jj abandon" [
    ...revsets: jj-revset                          # Revisions to abandon (default: @)
    -r*: jj-revset                                 # Revisions to abandon
    --retain-bookmarks                             # Move bookmarks to parents instead of deleting
    --restore-descendants                          # Preserve descendant file contents unchanged
]

# Move changes from a revision into the stack of mutable ancestors
@example "Move all eligible and unambiguous changes from a revision to other revisions automatically" "jj absorb -f <revset> -t <revsets>"
@example "Move only changes in given files from a revision to other revisions" "jj absorb -f <revset> -t <revsets> <filesets>"
export extern "jj absorb" [
    ...filesets: jj-fileset                        # Absorb only matching paths
    --from(-f): jj-revset                          # Source revision to absorb from (default: @)
    --into(-t --to)*: jj-revset                    # Destination revisions (default: mutable())
    --interactive(-i)                              # Interactively choose hunks to absorb
    --tool: string@jj-diff-editors                 # Diff editor to use (implies --interactive)
]

# Interactively arrange the commit graph
@example "Interactively arrange specific revisions" "jj arrange -r <revset>"
@example "Interactively arrange multiple revsets" "jj arrange -r <revset1> -r <revset2>"
@example "Interactively arrange a stack of commits from `trunk` to the current revision" "jj arrange -r 'trunk()..@'"
export extern "jj arrange" [
    ...revsets: jj-revset                          # Revisions to arrange
    -r*: jj-revset                                 # Revisions to arrange
]

# Find a bad revision by bisection
export extern "jj bisect" []

# Run a command to find the first bad (or good) revision
@example "Find the first bad revision in a range by running a test command" "jj bisect run -r <good_revision>..<bad_revision> <command>"
@example "Find the first bad revision using a shell command" 'jj bisect run -r <good_revision>..<bad_revision> -- bash -c "<command>"'
@example "Find the first good revision instead of the first bad one" "jj bisect run -r <good_revision>..<bad_revision> --find-good <command>"
@example "Find the first revision where a file was added" "jj bisect run -r <good_revision>..<bad_revision> --find-good -- test -f <path_to_file>"
export extern "jj bisect run" [
    --range(-r)*: jj-revset                        # Revision range(s) to bisect
    --find-good                                    # Find the first good revision instead
    --trust-endpoints                              # Skip pre-bisection endpoint checks
    ...command: string@command                     # Evaluation command and arguments
]

# Run a command after `--` to find the first bad (or good) revision
export extern "jj bisect run" [
    --range(-r)*: jj-revset                        # Revision range(s) to bisect
    --find-good                                    # Find the first good revision instead
    --trust-endpoints                              # Skip pre-bisection endpoint checks
    --
    ...command: string@command                     # Evaluation command and arguments
]

# Manage bookmarks (alias: b)
export extern "jj bookmark" []

# Advance closest bookmarks toward a target revision
export extern "jj bookmark advance(a)" [
    ...bookmarks: string@jj-bookmark-names.value(local: true)  # Bookmark name patterns to advance
    --to(-t): jj-revset                            # Target revision to advance bookmarks to
]

# Create new bookmarks at a target revision
export extern "jj bookmark create(c)" [
    ...bookmarks: string                           # Bookmark names to create
    --revision(-r --to): jj-revset                 # Target revision (default: @)
]

# Delete existing bookmarks and propagate deletion on push
export extern "jj bookmark delete(d)" [
    ...bookmarks: string@jj-bookmark-names.value(local: true)  # Bookmark name patterns to delete
]

# Forget bookmarks locally without scheduling remote deletion
export extern "jj bookmark forget(f)" [
    ...bookmarks: string@jj-bare-bookmarks.value   # Bookmark name patterns to forget
    --include-remotes                              # Also forget corresponding remote bookmarks
]

# List bookmarks and their targets
@at-most-one [--all-remotes --remote]
@at-most-one [--all-remotes --tracked]
@at-most-one [--all-remotes --conflicted]
export extern "jj bookmark list(l)" [
    ...bookmarks: string@jj-bare-bookmarks.value   # Filter bookmarks by local name pattern
    --all-remotes(-a --all)                        # Show all tracked and untracked remote bookmarks
    --remote*: string@jj-remotes.value             # Show bookmarks belonging to remote pattern
    --tracked(-t)                                  # Show tracked remote bookmarks only
    --conflicted(-c)                               # Show conflicted bookmarks only
    --revision(-r --revisions)*: jj-revset         # Show bookmarks pointing at these revisions
    --template(-T): string@jj-templates            # Render each bookmark with template
    --sort*: list<string@$jj_sort_keys>            # Sort keys (suffix `-` for descending)
]

# Move existing bookmarks to a target revision
export extern "jj bookmark move(m)" [
    ...bookmarks: string@jj-bookmark-names.value(local: true)  # Bookmark name patterns to move
    --from(-f)*: jj-revset                         # Move bookmarks pointing at these revisions
    --to(-t): jj-revset                            # Target revision (default: @)
    --allow-backwards(-B)                          # Allow moving bookmarks backwards or sideways
]

# Rename an existing local bookmark
export extern "jj bookmark rename(r)" [
    old: string@jj-bookmark-names.value(local: true)  # Existing bookmark name
    new: string                                    # New bookmark name
    --overwrite-existing                           # Overwrite even if new bookmark exists
]

# Create or update bookmarks to point at a revision
export extern "jj bookmark set(s)" [
    ...bookmarks: string@jj-bookmark-names.value(local: true)  # Bookmark names to create or update
    --revision(-r --to): jj-revset                 # Target revision (default: @)
    --allow-backwards(-B)                          # Allow moving bookmarks backwards or sideways
]

# Start tracking remote bookmarks
export extern "jj bookmark track(t)" [
    ...bookmarks: jj-bookmark-remote               # Bookmark patterns or bookmark@remote symbols
    --remote*: string@jj-remotes.value             # Restrict tracking to matching remotes
]

# Stop tracking remote bookmarks
export extern "jj bookmark untrack" [
    ...bookmarks: jj-bookmark-remote               # Bookmark patterns or bookmark@remote symbols
    --remote*: string@jj-remotes.value             # Restrict untracking to matching remotes
]

# Describe working copy and create a new empty change on top
@example "Commit with the given message" 'jj commit -m "<message>"'
@example "Interactively choose which changes to include" "jj commit -i"
export extern "jj commit(ci)" [
    ...filesets: jj-fileset                        # Put only matching paths into the commit
    --interactive(-i)                              # Interactively choose changes to commit
    --tool: string@jj-diff-editors                 # Diff editor to use (implies --interactive)
    --message(-m)*: string                         # Commit description paragraph(s)
    --editor                                       # Force opening editor for commit description
]

# Manage configuration options
export extern "jj config" []

# Open a configuration file in the editor
@example "Start an editor on the user-level config file" "jj config e --user"
@example "Start an editor on the repo-level config file" "jj config e --repo"
@example "Start an editor on the workspace-level config file" "jj config e --workspace"
export extern "jj config edit(e)" [
    ...jj-config-target-opts
]

# Clean up repo config directories whose repository no longer exists
export extern "jj config gc" []

# Print the raw value of a configuration key
@example "Get the value of a config option" "jj config g <name>"
@example "Get the configured user name" "jj config g user.name"
@example "Get the configured user email" "jj config g user.email"
@example "Get the default revset for the log command" "jj config g revsets.log"
export extern "jj config get(g)" [
    name: string@jj-config-names.value             # Configuration key to read
]

# List configuration variables and their values
@example "List a specific config option" "jj config l <name>"
@example "List user-level config variables" "jj config l --user"
@example "List repo-level config variables" "jj config l --repo"
@example "List config variables including built-in default values" "jj config l --include-defaults"
@example "List config variables including overridden values" "jj config l --include-overridden"
@example "List config variables with a custom template" "jj config l -T <template>"
export extern "jj config list(l)" [
    name?: string@jj-config-names.value            # Optional configuration key or table prefix
    (
        --include-defaults                         # Include built-in default values
        | --user                                   # Target user-level config
        | --repo                                   # Target repo-level config
        | --workspace                              # Target workspace-level config
    )?
    --include-overridden                           # Also print shadowed values
    --template(-T): string@jj-templates            # Render each variable with template
]

# Print configuration file paths
@example "Print the path to the user-level config file" "jj config p --user"
@example "Print the path to the repo-level config file" "jj config p --repo"
@example "Print the path to the workspace-level config file" "jj config p --workspace"
export extern "jj config path(p)" [
    (
        --user                                     # Target user-level config
        | --repo                                   # Target repo-level config
        | --workspace                              # Target workspace-level config
    )?
]

# Set a configuration option to a TOML value
@example "Set the user name in the user-level config" 'jj config s --user user.name "<name>"'
@example "Set the user email in the user-level config" 'jj config s --user user.email "<email>"'
@example "Set a config option in the repo-level config" "jj config s --repo <name> <value>"
@example "Set a config option in the workspace-level config" "jj config s --workspace <name> <value>"
@example "Set a boolean config option" "jj config s --user <name> <true_false>"
@example "Set a config option in the user-level config" "jj config s --user <name> <value>"
export extern "jj config set(s)" [
    name: string@jj-config-names.value             # Configuration key to update
    value: string                                  # New TOML or bare string value
    ...jj-config-target-opts
]

# Unset a configuration option
@example "Unset a config option in the user-level config" "jj config u --user <name>"
@example "Unset a config option in the repo-level config" "jj config u --repo <name>"
@example "Unset a config option in the workspace-level config" "jj config u --workspace <name>"
export extern "jj config unset(u)" [
    name: string@jj-config-names.value             # Configuration key to unset
    ...jj-config-target-opts
]

# Resolve divergent changes into a single revision
@example "Converge divergent revisions within a specific search space" "jj converge -r <revset>"
@example "Resolve divergence without interactive prompts" "jj converge --no-interactive"
export extern "jj converge" [
    --revision(-r --revisions)*: jj-revset         # Search space for divergent revisions
    --no-interactive                               # Exit with warning instead of prompting
]

# Update change description or metadata
@at-most-one [--message --stdin]
@example "Update the description of given revsets" "jj desc <revsets>"
@example "Update the description to the given message" "jj desc -m <message>"
@example "Update description of the revisions specified by given revsets (e.g. `B::D`, `A..D`, `B|C|D`, etc.)" 'jj desc -m "<message>" -r <revsets>'
export extern "jj describe(desc)" [
    ...revsets: jj-revset                          # Revisions to describe (default: @)
    -r*: jj-revset                                 # Revisions to describe
    --message(-m)*: string                         # Description paragraph(s) without editor
    --stdin                                        # Read change description from stdin
    --editor                                       # Open editor even with --message or --stdin
]

# Compare file contents between revisions
@at-most-one [--revisions --from]
@at-most-one [--revisions --to]
@at-most-one [--template --summary --stat --types --name-only]
@at-most-one [--template --git --color-words]
@at-most-one [--template --tool]
@example "Show changes of given revsets (e.g. `B::D`, `A..D`, `B|C|D`, etc.)" "jj diff -r <revsets>"
@example "Show changes from given revision to given revision" "jj diff -f <from_revset> -t <to_revset>"
@example "Show diff statistics" "jj diff --stat"
@example "Show a Git-format diff" "jj diff --git"
export extern "jj diff" [
    ...filesets: jj-fileset                        # Restrict diff to matching paths
    --revisions(-r --revision)*: jj-revset         # Show changes in these revisions
    --from(-f): jj-revset                          # Show changes from this revision
    --to(-t): jj-revset                            # Show changes to this revision
    --template(-T): string@jj-templates            # Render diff entries with template
    ...jj-diff-flat-opts
    (
        --ignore-all-space(-w)                     # Ignore all whitespace differences
        | --ignore-space-change(-b)                # Ignore changes in whitespace amount
    )?
]

# Touch up content changes in a revision using a diff editor
@at-most-one [--revision --from]
@at-most-one [--revision --to]
@example "Edit changes in a given revision" "jj diffedit -r <revset>"
@example 'Edit changes comparing a "from" revision to a "to" revision' "jj diffedit -f <from_revset> -t <to_revset>"
@example "Edit only specific paths (unmatched paths remain unchanged)" "jj diffedit <filesets>"
@example "Use a specific diff editor" "jj diffedit --tool <name>"
@example "Preserve content instead of diff when rebasing descendants" "jj diffedit --restore-descendants"
export extern "jj diffedit" [
    ...filesets: jj-fileset                        # Edit only matching paths
    --revision(-r): jj-revset                      # Revision to touch up (default: @)
    --from(-f): jj-revset                          # Base revision to compare against
    --to(-t): jj-revset                            # Target revision to edit
    --tool: string@jj-diff-editors                 # Diff editor to use
    --restore-descendants                          # Preserve descendant file contents unchanged
]

# Create new changes with the same content as existing ones
@at-most-one [--onto --destination --insert-after --after]
@at-most-one [--onto --destination --insert-before --before]
@example "Duplicate a specific revision onto its existing parent" "jj duplicate <revset>"
@example "Duplicate a revision onto a different parent" "jj duplicate -d <dest_revset> <revset>"
@example "Duplicate a revision and insert it after other revision(s)" "jj duplicate -A <after_revset> <revset>"
@example "Duplicate a revision and insert it before other revision(s)" "jj duplicate -B <before_revset> <revset>"
@example "Duplicate onto multiple parents (creates a merge commit)" "jj duplicate -d <destination1> -d <destination2> <revset>"
@example "Duplicate multiple revisions" "jj duplicate <revset1> <revset2>"
export extern "jj duplicate" [
    ...revsets: jj-revset                          # Revisions to duplicate (default: @)
    -r*: jj-revset                                 # Revisions to duplicate
    ...jj-destination-opts
]

# Set the specified revision as the working-copy revision
@example "Set the given revision as the working copy" "jj edit <revset>"
export extern "jj edit" [
    revset?: jj-revset                             # Revision to edit in working copy
    -r: jj-revset                                  # Revision to edit in working copy
]

# Show how a change has evolved over time
@example "Show how a revision has evolved over time" "jj evolog -r <revsets>"
@example "Show diff statistics in the evolution log" "jj evolog -r <revsets> --stat"
@example "Show summary of each change in the evolution log" "jj evolog -r <revsets> -s"
export extern "jj evolog(evolution-log obslog)" [
    --revisions(-r --revision)*: jj-revset         # Follow evolution of these revisions
    --limit(-n): int                               # Maximum number of entries to show
    --reversed                                     # Show older entries first
    --no-graph(-G)                                 # Render flat list instead of ASCII graph
    --template(-T): string@jj-templates            # Render entries with template
    --patch(-p)                                    # Show patch against previous version
    ...jj-diff-grouped-opts
    (
        --ignore-all-space                         # Ignore all whitespace differences
        | --ignore-space-change                    # Ignore changes in whitespace amount
    )?
]

# File operations
export extern "jj file" []

# Show the source change for each line of a file
@example "Annotate a file line by line in the working copy" "jj file annotate <path_to_file>"
@example "Annotate a file starting at a specific revision" "jj file annotate -r <revision> <path_to_file>"
@example "Annotate a file using a custom template" 'jj file annotate -T "<template>" <path_to_file>'
export extern "jj file annotate" [
    file: jj-fileset-tracked                       # File to annotate line by line
    --revision(-r): jj-revset                      # Starting revision (default: @)
    --template(-T): string@jj-templates            # Render each line with template
]

# Set or clear the executable bit on tracked paths
@example "Make a file executable in the working copy" "jj file chmod x <path_to_file>"
@example "Make a file non-executable (normal) in the working copy" "jj file chmod n <path_to_file>"
@example "Make multiple files executable" "jj file chmod x <path_to_file1> <path_to_file2>"
@example "Make a file executable in a specific revision" "jj file chmod -r <revision> x <path_to_file>"
@example "Set or remove the executable bit for a file" "jj file chmod -x <path_to_file>"
export extern "jj file chmod" [
    mode: string@$jj_chmod_modes                   # Target executable mode (`n` or `x`)
    ...filesets: jj-fileset-tracked                # Paths to update mode on
    --revision(-r): jj-revset                      # Revision to update (default: @)
]

# Delete files from a revision
export extern "jj file delete" [
    ...filesets: jj-fileset-tracked                # Files or directories to delete
    --revision(-r): jj-revset                      # Revision to delete files in (default: @)
    --restore-descendants                          # Preserve descendant file contents unchanged
]

# Edit a file's contents directly inside a revision
export extern "jj file edit" [
    file: jj-fileset-tracked                       # File to open in editor
    --revision(-r): jj-revset                      # Revision to edit file in (default: @)
    --restore-descendants                          # Preserve descendant file contents unchanged
]

# List tracked files in a revision
@example "List all files in a specific revision" "jj file list -r <revision>"
@example "List files matching a specific prefix or path" "jj file list <path_to_directory>"
@example "List files rendered using a custom template" 'jj file list -T "<template>"'
export extern "jj file list" [
    ...filesets: jj-fileset-tracked                # List only matching filesets
    --revision(-r): jj-revset                      # Revision to list files in (default: @)
    --template(-T): string@jj-templates            # Render each entry with template
]

# Search for pattern matches across files in a revision
@example "Search for files with lines matching a `regex` in the working copy" 'jj file search -p "<regex>"'
@example "Search for files with lines matching a `glob` pattern in the working copy" 'jj file search -p "<glob_pattern>"'
@example "Search for content in files in a specific revision" 'jj file search -r <revision> -p "<pattern>"'
@example "Search only within specific paths or files" 'jj file search -p "<pattern>" <path_to_file_or_directory>'
@example "Search for a pattern across tracked files" 'jj file search -p "<pattern>"'
export extern "jj file search" [
    ...filesets: jj-fileset-tracked                # Search only matching filesets
    --revision(-r): jj-revset                      # Revision to search in (default: @)
    --pattern(-p): string                          # Line pattern (regex or `glob:PATTERN`)
    (
        --name-only                                # Print only matching file paths
        | --line-number(-n)                        # Prefix matches with 1-based line numbers
    )?
    (
        --binary-as-text                           # Search and print binary files as text
        | --skip-binary                            # Skip binary files completely
    )?
]

# Print file contents in a revision
@example "Print the contents of a file in the working copy" "jj file show <path_to_file>"
@example "Print the contents of a file in a specific revision" "jj file show -r <revision> <path_to_file>"
@example "Print contents of all files under a directory recursively" "jj file show <path_to_directory>"
@example "Print file metadata using a custom template" 'jj file show -T "<template>" <path_to_file>'
@example "Print the contents of a file from another revision" "jj file show -r <revset> <path_to_file>"
export extern "jj file show" [
    ...filesets: jj-fileset-tracked                # Files or directories to print
    --revision(-r): jj-revset                      # Revision to read from (default: @)
    --template(-T): string@jj-templates            # Render file metadata with template
]

# Start tracking paths in the working copy
@example "Track a specific file or directory" "jj file track <path_to_file_or_directory>"
@example "Track multiple paths" "jj file track <path_to_file1> <path_to_directory2>"
@example "Track paths even if they are ignored or exceed the maximum file size" "jj file track --include-ignored <path_to_file_or_directory>"
export extern "jj file track" [
    ...filesets: path                              # Paths or filesets to start tracking
    --include-ignored                              # Track even ignored or oversized files
]

# Stop tracking ignored paths in the working copy
@example "Stop tracking an ignored file or directory" "jj file untrack <path_to_file_or_directory>"
@example "Stop tracking multiple ignored paths" "jj file untrack <path_to_file1> <path_to_directory2>"
export extern "jj file untrack" [
    ...filesets: jj-fileset-tracked                # Ignored paths to untrack
]

# Run configured code formatters across mutable revisions
@example "Fix changed files in the specified revision(s) and their descendants" "jj fix -s <revsets>"
@example "Fix files only in the working-copy commit" "jj fix -s @"
@example "Fix only a specific file or directory" "jj fix <path_to_file_or_directory>"
@example "Fix all lines instead of only modified lines" "jj fix -a"
@example "Format all lines in a specific file" "jj fix -a <path_to_file>"
@example "Fix unchanged files in addition to changed ones across the entire repository" "jj fix --include-unchanged-files"
@example "Fix unchanged files in addition to changed ones for specific paths" "jj fix --include-unchanged-files <path_to_file_or_directory>"
export extern "jj fix" [
    ...filesets: jj-fileset-tracked                # Fix only matching paths
    --source(-s)*: jj-revset                       # Root revision(s) and their descendants
    --include-unchanged-files                      # Format unchanged files as well
    --all-lines(-a)                                # Format whole files instead of modified lines
]

# Interact with Gerrit Code Review
export extern "jj gerrit" []

# Upload revisions to Gerrit for code review
@example "Upload a specific revision" "jj gerrit upload -r <revset>"
@example "Upload multiple specific revsets" "jj gerrit upload -r <revset1> -r <revset2>"
@example "Upload a revision targeting a specific remote branch for merging" "jj gerrit upload -r <revset> -b <branch>"
@example "Upload to a specific Gerrit remote" "jj gerrit upload --remote <remote>"
@example "Upload and add reviewers and CC recipients by email (flags can be repeated)" "jj gerrit upload --reviewer <reviewer_example_com> --cc <cc_example_com>"
@example "Upload while suppressing non-essential output" "jj gerrit upload --quiet"
@example "Simulate an upload, showing what would be uploaded without pushing to Gerrit" "jj gerrit upload -n"
export extern "jj gerrit upload" [
    --revision(-r)*: jj-revset                     # Revisions to upload to Gerrit
    --remote-branch(-b): string@jj-bare-bookmarks.value  # Target destination branch on Gerrit
    --remote: string@jj-remotes.value              # Gerrit Git remote name or URL
    --dry-run(-n)                                  # Preview upload without pushing
    --reviewer*: string                            # Reviewer email to add
    --cc*: string                                  # CC email to add
    --label(-l)*: string                           # Gerrit label vote (e.g. Code-Review+1)
    --topic: string                                # Gerrit topic name
    --hashtag*: string                             # Gerrit hashtag
    --message(-m): string                          # Patch set description
    --edit                                         # Push as a Gerrit change edit
    (
        --wip                                      # Mark change as work in progress
        | --ready                                  # Mark change as ready for review
    )?
    (
        --private                                  # Mark change as private
        | --remove-private                         # Unmark change as private
    )?
    (
        --publish-comments                         # Publish draft comments
        | --no-publish-comments                    # Keep draft comments unpublished
    )?
    --notify: string@[none owner owner-reviewers all]  # Email notification recipients
    --submit                                       # Directly submit changes bypassing review
    --skip-validation                              # Skip Gerrit validations on submit
    --merged                                       # Create new change even if already merged
    --ignore-attention-set                         # Leave Gerrit attention set unchanged
    --deadline: string                             # Push deadline timeout
    --custom*: string                              # Custom keyed value for Gerrit
    --option(-o)*: string                          # Underlying `git push -o` option
    --trace: string                                # Enable Gerrit server trace ID
]

# Commands for Git remotes and the backing Git repository
export extern "jj git" []

# Clone a Git repository into a new Jujutsu repository
@example "Create a new repo backed by a clone of a Git repo (the default directory is the repository name)" "jj git clone <source>"
@example "Create a new repo backed by a clone of a Git repo in a specific directory" "jj git clone <source> <path_to_directory>"
@example "Create a clone and use the given name for newly created remote" "jj git clone --remote <remote_name> <source>"
@example "Clone a Git repo, only fetching the 10 most recent commits" "jj git clone --depth 10 <source>"
@example "Clone colocating the Jujutsu repo with the Git repo (allowing the use of both `jj` and `git` commands in the same directory)" "jj git clone --colocate <source>"
@example "Clone a Git repository as a `jj` repository, without colocation" "jj git clone --no-colocate <source>"
export extern "jj git clone" [
    source: string                                 # Source Git URL or local path
    destination?: directory                        # Destination directory for new clone
    --remote: string                               # Remote name to create (default: origin)
    (
        --colocate                                 # Colocate Jujutsu workspace with `.git`
        | --no-colocate                            # Store Git repo inside `.jj` only
    )?
    --depth: int                                   # Shallow clone commit depth
    --branch(-b --bookmark)*: string               # Branch pattern to fetch
    --tag(-t)*: string                             # Tag pattern to fetch
    --object-hash: string@[sha1 sha256]            # Git object hash algorithm
]

# Manage colocation between Jujutsu and Git working trees
export extern "jj git colocation" []

# Convert workspace into a non-colocated Jujutsu/Git repo
export extern "jj git colocation disable" []

# Convert workspace into a colocated Jujutsu/Git repo
export extern "jj git colocation enable" []

# Show current Jujutsu/Git colocation status
export extern "jj git colocation status" []

# Export Jujutsu ref changes to the underlying Git repository
@example "Forcibly export changes in a colocated workspace" "jj git export --ignore-working-copy"
export extern "jj git export" []

# Fetch refs and commits from Git remotes
@at-most-one [--branch --tracked]
@at-most-one [--tag --tracked]
@at-most-one [--remote --all-remotes]
@example "Fetch the latest changes from a given remote repository" "jj git fetch --remote <remote>"
@example "Fetch the latest changes only from given branches" "jj git fetch -b <branch>"
@example "Fetch the latest changes from all remotes" "jj git fetch --all-remotes"
export extern "jj git fetch" [
    --branch(-b --bookmark)*: string@jj-bare-bookmarks.value  # Bookmark/branch pattern to fetch
    --tag(-t)*: string@jj-bare-tags.value          # Tag pattern to fetch
    --tracked                                      # Fetch only already-tracked bookmarks and tags
    --remote*: string@jj-remotes.value             # Remote name or pattern to fetch from
    --all-remotes                                  # Fetch from all configured remotes
]

# Import ref changes made directly in the underlying Git repo
@example "Forcibly import changes in a colocated workspace" "jj git import --ignore-working-copy"
export extern "jj git import" []

# Initialize a new Git-backed Jujutsu repository
@at-most-one [--colocate --no-colocate]
@at-most-one [--colocate --git-repo]
@at-most-one [--object-hash --git-repo]
@example "Create a new Git backed repo in the given directory" "jj git init <path_to_directory>"
@example "Initialize the Jujutsu repository as a valid Git repository (allowing the use of both `jj` and `git` commands in the same directory)" "jj git init --colocate"
@example "Initialize the Jujutsu repository backed by an existing Git repository" "jj git init --git-repo <git_repo>"
export extern "jj git init" [
    destination?: directory                        # Directory to initialize (default: `.`)
    --colocate                                     # Colocate workspace with `.git` directory
    --no-colocate                                  # Store Git repository inside `.jj`
    --object-hash: string@[sha1 sha256]            # Git object hash format
    --git-repo: directory                          # Existing external Git repository path
]

# Push bookmarks and tags to a Git remote
@at-most-one [--bookmark --all --tracked]
@at-most-one [--bookmark --deleted]
@at-most-one [--tag --all --tracked]
@at-most-one [--tag --deleted]
@at-most-one [--all --tracked --revision]
@at-most-one [--all --tracked --change]
@at-most-one [--all --tracked --named]
@at-most-one [--deleted --revision]
@at-most-one [--deleted --change]
@at-most-one [--deleted --named]
@example "Push a bookmark to a given remote" "jj git push -b <bookmark> --remote <remote>"
@example "Push a new bookmark" "jj git push -b <bookmark> -N"
@example "Push all tracked bookmarks" "jj git push --tracked"
@example "Push all bookmarks (including new bookmarks)" "jj git push --all"
@example "Push all bookmarks pointing to given revisions" "jj git push -r <revset>"
@example 'Push changes/commits by creating new bookmarks (Name format is as per `templates.git_push_bookmark` setting, defaults to `"push-" ++ change_id.short()`)' "jj git push -c <revset>"
@example "Create a bookmark with a given name for a revision and push it to the remote" "jj git push --named <name>=<revision>"
@example "Push given bookmark to Git remote" "jj git push -b <bookmark>"
export extern "jj git push" [
    --remote*: string@jj-remotes.value             # Remote name or pattern to push to
    --bookmark(-b --branch)*: string@jj-bookmark-names.value(local: true)  # Push matching bookmark(s)
    --tag(-t)*: string@jj-tags.value(local: true)  # Push matching tag(s)
    --all                                          # Push all bookmarks and tags (including new)
    --tracked                                      # Push all tracked bookmarks and tags
    --deleted                                      # Push all deleted bookmarks and tags
    --allow-empty-description                      # Allow commits with empty descriptions
    --allow-private                                # Allow commits matching `revsets.private-commits`
    --allow-conflicts                              # Allow commits containing file conflicts
    --revision(-r --revisions)*: jj-revset         # Push refs pointing at these revisions
    --change(-c)*: jj-revset                       # Create bookmark and push these changes
    --named*: jj-named-revision                    # Create `name=revision` bookmark and push
    --dry-run                                      # Show what would be pushed without pushing
    --option(-o)*: string                          # Underlying Git push option
]

# Manage Git remotes
export extern "jj git remote" []

# Add a Git remote
@example "Add a Git remote" "jj git remote add <remote_name> <remote_url>"
@example "Add a Git remote with a specific push URL" "jj git remote add --push-url <push_url> <remote_name> <remote_url>"
export extern "jj git remote add" [
    remote: string                                 # New remote name
    url: string                                    # Remote fetch URL or path
    --push-url: string                             # Separate URL used for pushing
]

# List Git remotes and URLs
export extern "jj git remote list" []

# Remove a Git remote and forget its remote bookmarks
@example "Remove a Git remote" "jj git remote remove <remote_name>"
export extern "jj git remote remove" [
    remote: string@jj-remotes.value                # Remote to remove
]

# Rename an existing Git remote
@example "Rename a Git remote" "jj git remote rename <old_name> <new_name>"
export extern "jj git remote rename" [
    old: string@jj-remotes.value                   # Existing remote name
    new: string                                    # New remote name
]

# Update fetch or push URL of a Git remote
@example "Change the URL of a Git remote" "jj git remote set-url <remote_name> <remote_url>"
@example "Set the push URL for a Git remote" "jj git remote set-url --push <push_url> <remote_name>"
@example "Set both fetch and push URLs for a Git remote" "jj git remote set-url --fetch <fetch_url> --push <push_url> <remote_name>"
export extern "jj git remote set-url" [
    remote: string@jj-remotes.value                # Remote to configure
    url?: string                                   # New fetch URL or local path
    --push: string                                 # New push URL or local path
    --fetch: string                                # New fetch URL or local path
]

# Print the underlying `.git` directory path
export extern "jj git root" []

# Print help for subcommands or documentation keywords
@example "Display help for a specific subcommand" "jj help <subcommand>"
@example "Display help for a nested subcommand" "jj help <subcommand> <sub_subcommand>"
@example "Display help for a keyword (e.g. `bookmarks`, `config`, `filesets`, `revsets`, `templates`, etc.)" "jj help -k <keyword>"
export extern "jj help" [
    ...command: string@jj-commands.value           # Subcommand path to show help for
    --keyword(-k): string@$jj_help_keywords        # Documentation topic keyword
]

# Compare the patches of two revisions or revsets
@example "Compare changes from a revision to the working copy" "jj interdiff -f <revset>"
@example "Compare changes from a revision to another revision" "jj interdiff -f <from_revset> -t <to_revset>"
@example "Compare changes in specific paths only" "jj interdiff -f <from_revset> -t <to_revset> <filesets>"
@example "Show a summary of changes" "jj interdiff -f <revset> -s"
@example "Show diff statistics" "jj interdiff -f <revset> --stat"
@example "Show a Git-format diff" "jj interdiff -f <revset> --git"
@example "Show a word-level diff with changes indicated only by color" "jj interdiff -f <revset> --color-words"
export extern "jj interdiff" [
    ...filesets: jj-fileset                        # Restrict interdiff to matching paths
    --from(-f)*: jj-revset                         # First revision(s) to compare (default: @)
    --to(-t)*: jj-revset                           # Second revision(s) to compare (default: @)
    ...jj-diff-grouped-opts
    (
        --ignore-all-space(-w)                     # Ignore all whitespace differences
        | --ignore-space-change(-b)                # Ignore changes in whitespace amount
    )?
]

# Show revision history graph
@at-most-one [--reversed --count]
@at-most-one [--no-graph --count]
@at-most-one [--template --count]
@at-most-one [--patch --count]
@at-most-one [--count --summary --stat --types --name-only]
@at-most-one [--count --git --color-words]
@at-most-one [--count --tool]
@at-most-one [--count --ignore-all-space --ignore-space-change]
@example "Show only given revsets (e.g. `B::D`, `A..D`, `B|C|D`, etc.)" "jj log -r <revsets>"
@example "Show log with a custom template (e.g. the unique commit hash prefix of at least 5 characters and the author)" r#'jj log -T 'commit_id.shortest(5) ++ " " ++ author''#
export extern "jj log" [
    ...filesets: jj-fileset-tracked                # Show revisions modifying matching paths
    --revision(-r --revisions)*: jj-revset         # Revisions to display
    --limit(-n): int                               # Maximum number of revisions to display
    --reversed                                     # Show older revisions first
    --no-graph(-G)                                 # Show flat list instead of commit graph
    --template(-T): string@jj-templates            # Render each revision with template
    --patch(-p)                                    # Show diff patch for each revision
    --count                                        # Print matching commit count only
    ...jj-diff-flat-opts
    --ignore-all-space                             # Ignore all whitespace differences
    --ignore-space-change                          # Ignore changes in whitespace amount
]

# Modify revision metadata without changing file contents
@at-most-one [--author --update-author]
@at-most-one [--author-timestamp --update-author-timestamp]
@example "Update the author of the working-copy commit to the configured user" "jj metaedit --update-author"
@example "Set a specific author on the working-copy commit" 'jj metaedit --author "<name> <<email>>"'
@example "Update the author date of a revision to the current time" "jj metaedit --update-author-timestamp -r <revset>"
@example "Set the author date of a revision to a specific timestamp" "jj metaedit --author-timestamp <timestamp> -r <revset>"
@example "Update the change description of a revision without opening an editor" "jj metaedit -m <message> -r <revset>"
@example "Generate a new change ID for a revision" "jj metaedit --update-change-id -r <revset>"
@example "Force a commit to be rewritten, updating the committer details and timestamp" "jj metaedit --force-rewrite -r <revset>"
@example "Update the author of multiple revisions to the configured user" "jj metaedit --update-author <revset1> <revset2>"
export extern "jj metaedit" [
    ...revsets: jj-revset                          # Revisions to modify (default: @)
    -r*: jj-revset                                 # Revisions to modify
    --update-change-id                             # Generate a fresh change ID
    --message(-m)*: string                         # Set description paragraph(s)
    --update-author-timestamp                      # Reset author timestamp to current time
    --update-author                                # Reset author to configured user
    --author: string                               # Set explicit `Name <email>` author
    --author-timestamp: string                     # Set explicit RFC3339/RFC2822 author date
    --force-rewrite                                # Rewrite commit even if metadata unchanged
]

# Create a new empty change and edit it in the working copy
@example "Create a new empty change on top of specific revision" "jj new <revision>"
@example "Create a new merge change on top of multiple revisions" "jj new <revset1> <revset2>"
@example "Insert a new empty change between specified revisions" "jj new -A <revsets> -B <revsets>"
@example "Create a new commit/revision on top of a given revision" "jj new <revset>"
export extern "jj new" [
    ...revsets: jj-revset                          # Parent revision(s) for new change (default: @)
    -o*: jj-revset                                 # Parent revision(s) for new change
    -d*: jj-revset                                 # Parent revision(s) for new change
    -r*: jj-revset                                 # Parent revision(s) for new change
    --message(-m)*: string                         # Description paragraph(s) for new change
    --no-edit                                      # Keep current working-copy commit unchanged
    --insert-after(-A --after)*: jj-revset         # Insert new change after revision(s)
    --insert-before(-B --before)*: jj-revset       # Insert new change before revision(s)
]

# Advance working-copy commit to child revision(s)
@example "Move the working-copy commit a number of revisions forward" "jj next <offset>"
@example "Edit the child revision directly, instead of creating a new working-copy commit" "jj next -e"
@example "Create a new working-copy commit instead of editing the child revision directly" "jj next -n"
@example "Jump to the next conflicted child" "jj next --conflict"
export extern "jj next" [
    offset?: int                                   # Steps forward (default: 1)
    (
        --edit(-e)                                 # Edit target child revision directly
        | --no-edit(-n)                            # Create new change atop target child
    )?
    --conflict                                     # Jump to next conflicted descendant
]

# Inspect and manipulate the operation log (alias: op)
export extern "jj operation" []

# Abandon old operation history
export extern "jj operation abandon" [
    op: string@jj-operations.value                 # Operation ID or range to abandon
]

# Compare repository state changes between two operations
@at-most-one [--operation --from]
@at-most-one [--operation --to]
export extern "jj operation diff" [
    --operation(--op): string@jj-operations.value  # Show changes in this operation vs parent
    --from(-f): string@jj-operations.value         # Base operation ID
    --to(-t): string@jj-operations.value           # Target operation ID
    --no-graph(-G)                                 # Show flat list instead of graph
    --patch(-p)                                    # Show patches for modified commits
    ...jj-diff-grouped-opts
    (
        --ignore-all-space                         # Ignore all whitespace differences
        | --ignore-space-change                    # Ignore changes in whitespace amount
    )?
    --show-changes-in: jj-revset                   # Filter displayed changes by revset
]

# Integrate an unintegrated operation into the operation log
export extern "jj operation integrate" [
    op: string@jj-operations.value                 # Operation ID to integrate
]

# Show the operation log
export extern "jj operation log" [
    --limit(-n): int                               # Maximum number of operations to show
    --reversed                                     # Show older operations first
    --no-graph(-G)                                 # Show flat list instead of graph
    --template(-T): string@jj-templates            # Render each operation with template
    --op-diff(-d)                                  # Show repository changes per operation
    --patch(-p)                                    # Show commit patches (implies --op-diff)
    ...jj-diff-grouped-opts
    (
        --ignore-all-space                         # Ignore all whitespace differences
        | --ignore-space-change                    # Ignore changes in whitespace amount
    )?
    --show-changes-in: jj-revset                   # Filter displayed changes by revset
]

# Restore repository state to an earlier operation
export extern "jj operation restore" [
    op: string@jj-operations.value                 # Operation ID to restore to
    --what*: string@[repo remote-tracking]         # Portions of state to restore
]

# Revert a single earlier operation by applying its inverse
export extern "jj operation revert" [
    op?: string@jj-operations.value                # Operation ID to revert (default: @)
    --what*: string@[repo remote-tracking]         # Portions of state to revert
]

# Show repository changes made in a single operation
@at-most-one [--patch --no-op-diff]
@at-most-one [--no-op-diff --summary --stat --types --name-only]
@at-most-one [--no-op-diff --git --color-words]
@at-most-one [--no-op-diff --tool]
@at-most-one [--no-op-diff --ignore-all-space --ignore-space-change]
export extern "jj operation show" [
    op?: string@jj-operations.value                # Operation ID to inspect (default: @)
    --no-graph(-G)                                 # Show flat list instead of graph
    --template(-T): string@jj-templates            # Render operation metadata with template
    --patch(-p)                                    # Show commit patches
    --no-op-diff                                   # Omit operation diff
    ...jj-diff-flat-opts
    --ignore-all-space                             # Ignore all whitespace differences
    --ignore-space-change                          # Ignore changes in whitespace amount
    --show-changes-in: jj-revset                   # Filter displayed changes by revset
]

# Parallelize revisions by converting them into siblings
@example "Parallelize given revisions" "jj parallelize <revsets>"
export extern "jj parallelize" [
    ...revsets: jj-revset                          # Revisions to make siblings
    -r*: jj-revset                                 # Revisions to make siblings
]

# Move working-copy commit backward to ancestor revision(s)
@example "Move the working-copy commit a number of revisions backward" "jj prev <offset>"
@example "Edit the parent revision directly, instead of creating a new working-copy commit" "jj prev -e"
@example "Create a new working-copy commit instead of editing the parent revision directly" "jj prev -n"
@example "Jump to the previous conflicted parent" "jj prev --conflict"
export extern "jj prev" [
    offset?: int                                   # Steps backward (default: 1)
    (
        --edit(-e)                                 # Edit target ancestor directly
        | --no-edit(-n)                            # Create new change atop target ancestor
    )?
    --conflict                                     # Jump to previous conflicted ancestor
]

# Move revisions to different parent revision(s)
@at-most-one [--branch --source]
@at-most-one [--branch --revision]
@at-most-one [--source --revision]
@at-most-one [--onto --destination --insert-after --after]
@at-most-one [--onto --destination --insert-before --before]
@example "Move given revisions to a different parent(s)" "jj rebase -r <revset> -o <revset>"
@example "Move given revisions and all their descendants" "jj rebase -s <revset> -o <revset>"
@example "Move all revisions in the branch containing given revisions" "jj rebase -b <revset> -o <revset>"
@example "Move revisions to before and/or after other revisions" "jj rebase -r <revset> -B <revset> -A <revset>"
export extern "jj rebase" [
    --branch(-b)*: jj-revset                       # Rebase whole branch relative to destination
    --source(-s)*: jj-revset                       # Rebase revision(s) with their descendants
    --revision(-r --revisions)*: jj-revset         # Rebase only given revision(s), detaching children
    ...jj-destination-opts
    --skip-emptied                                 # Abandon commits that become empty
    --keep-divergent                               # Keep divergent commits during rebase
    --simplify-parents                             # Remove redundant ancestor parent edges
]

# Redo the most recently undone operation
export extern "jj redo" [
    --allow-cross-workspace                        # Allow redoing undo from another workspace
]

# Resolve conflicted files with an external or built-in merge tool
@example "List all conflicts" "jj resolve -l"
@example "Resolve conflicts in a given revision" "jj resolve -r <revset>"
@example "Resolve conflicts in given files" "jj resolve <file1> <file2>"
@example "Resolve accepting the incoming versions" "jj resolve --tool :theirs"
@example "Resolve accepting the outgoing versions" "jj resolve --tool :ours"
export extern "jj resolve" [
    ...filesets: jj-fileset                        # Resolve conflicts only in matching paths
    --revision(-r): jj-revset                      # Revision with conflicts (default: @)
    (
        --list(-l)                                 # List conflicted paths without launching tool
        | --tool: string@jj-merge-editors          # 3-way merge tool (`:editor`, `:ours`, `:theirs`)
    )?
]

# Restore file paths from another revision
@at-most-one [--from --changes-in]
@at-most-one [--into --changes-in]
@example "Restore files from a revision into another revision" "jj restore -f <revset> -t <revset> <filesets>"
@example "Undo the changes in a revision as compared to the merge of its parents" "jj restore -c <revset> <filesets>"
@example "Interactively choose what parts to restore" "jj restore -f <revset> -t <revset> -i"
export extern "jj restore" [
    ...filesets: jj-fileset                        # Restore only matching paths
    --from(-f): jj-revset                          # Source revision to copy paths from
    --into(-t --to): jj-revset                     # Destination revision to restore into
    --changes-in(-c): jj-revset                    # Undo changes in revision vs its parents
    --interactive(-i)                              # Interactively choose hunks to restore
    --tool: string@jj-diff-editors                 # Diff editor to use (implies --interactive)
    --restore-descendants                          # Preserve descendant file contents unchanged
]

# Apply the reverse of given revision(s) at a destination
@at-most-one [--onto --destination --insert-after --after]
@at-most-one [--onto --destination --insert-before --before]
@example "Apply the reverse of the revisions specified by the given revsets (e.g. `B::D`, `A..D`, `B|C|D`, etc.)" "jj revert -r <revsets>"
@example "Apply the reverse on top of specified revisions" "jj revert -r <revsets> -d <revsets>"
@example "Apply the reverse before and/or after specified revisions" "jj revert -r <revsets> -B <revsets> -A <revsets>"
export extern "jj revert" [
    --revision(-r --revisions)*: jj-revset         # Revision(s) whose reverse diff to apply
    ...jj-destination-opts
]

# Show the current workspace root directory
export extern "jj root" []

# Run a command across a set of revisions
@example "Run a command on the current revision" "jj run -- <command>"
@example "Run a command across a revset" "jj run -r <revset> -- <command>"
@example "Run a formatter across all commits in a stack" "jj run -r 'trunk()..@' -- cargo fmt"
@example "Print the change ID of each revision in a revset (`$JJ_CHANGE_ID` is set by `jj run` for each revision)" "jj run -r <revset> -- sh -c 'echo $JJ_CHANGE_ID'"
@example "Run a command in parallel across multiple revisions" "jj run -r <revset> -j <num_jobs> -- <command>"
@example "Simulate running a command without rewriting any commits" "jj run --ignore-changes -r <revset> -- <command>"
@example "Run a command while keeping descendants' content unchanged" "jj run --restore-descendants -r <revset> -- <command>"
@example "Run a command from the workspace root instead of each revision's root" "jj run -r <revset> --root -- <command>"
export extern "jj run" [
    --revision(-r --revisions)*: jj-revset         # Revisions to run command on
    --jobs(-j): int                                # Parallel worker count
    --root                                         # Run from workspace root directory
    --clean                                        # Start each commit from clean checkout
    (
        --restore-descendants                      # Preserve descendant file contents unchanged
        | --ignore-changes                         # Run read-only without rewriting commits
    )?
    --passthrough                                  # Connect stdout/stderr directly to terminal
    --ignore-errors                                # Continue remaining revisions after failure
    --keep-changes                                 # Keep working-copy edits even on command failure
    --sparse-patterns: string@[copy full empty]    # Sparse checkout inheritance mode
    ...command: string@command                     # Command and arguments to run
]

# Run a command after `--` across a set of revisions
export extern "jj run" [
    --revision(-r --revisions)*: jj-revset         # Revisions to run command on
    --jobs(-j): int                                # Parallel worker count
    --root                                         # Run from workspace root directory
    --clean                                        # Start each commit from clean checkout
    (
        --restore-descendants                      # Preserve descendant file contents unchanged
        | --ignore-changes                         # Run read-only without rewriting commits
    )?
    --passthrough                                  # Connect stdout/stderr directly to terminal
    --ignore-errors                                # Continue remaining revisions after failure
    --keep-changes                                 # Keep working-copy edits even on command failure
    --sparse-patterns: string@[copy full empty]    # Sparse checkout inheritance mode
    --
    ...command: string@command                     # Command and arguments to run
]

# Show commit description and diff patch for revision(s)
@at-most-one [--summary --stat --types --name-only --no-patch]
@at-most-one [--git --color-words --no-patch]
@at-most-one [--tool --no-patch]
@at-most-one [--ignore-all-space --ignore-space-change --no-patch]
@example "Show commit description and changes in a revision" "jj show <revset>"
@example "Show a summary of changes in a revision" "jj show -s <revset>"
@example "Show a histogram of changes in a revision" "jj show --stat <revset>"
export extern "jj show" [
    ...revsets: jj-revset                          # Revisions to display (default: @)
    -r*: jj-revset                                 # Revisions to display
    --reversed                                     # Show older revisions first
    --template(-T): string@jj-templates            # Render each revision with template
    ...jj-diff-flat-opts
    --ignore-all-space(-w)                         # Ignore all whitespace differences
    --ignore-space-change(-b)                      # Ignore changes in whitespace amount
    --no-patch                                     # Hide diff patch output
]

# Cryptographically sign revisions
@example "Sign a specific revision" "jj sign -r <revset>"
@example "Sign multiple revisions" "jj sign -r <revset1> -r <revset2>"
@example "Sign revisions using a specific signing key" "jj sign --key <key_id> -r <revset>"
export extern "jj sign" [
    --revision(-r --revisions)*: jj-revset         # Revisions to sign
    --key: string                                  # Signing key identifier or path
]

# Remove redundant parent edges from revisions
@example "Simplify parent edges of given revisions" "jj simplify-parents -r <revsets>"
@example "Simplify parent edges of given revisions and trees of their descendants" "jj simplify-parents -s <revsets>"
export extern "jj simplify-parents" [
    --source(-s)*: jj-revset                       # Simplify revision(s) and their descendants
    --revision(-r --revisions)*: jj-revset         # Simplify only specified revision(s)
]

# Manage sparse working-copy path patterns
export extern "jj sparse" []

# Edit sparse working-copy patterns in `$EDITOR`
export extern "jj sparse edit" []

# List sparse patterns active in the working copy
export extern "jj sparse list" []

# Reset sparse patterns to include all repository files
export extern "jj sparse reset" []

# Add, remove, or clear sparse working-copy path patterns
@at-most-one [--remove --clear]
@example "Exclude all files from the working copy" "jj sparse set --clear"
@example "Update patterns to only include specified paths" "jj sparse set --clear --add <path_to_directory>"
@example "Add a path to the working copy" "jj sparse set --add <path_to_directory>"
@example "Add multiple paths to the working copy" "jj sparse set --add <path_to_directory1> --add <path_to_directory2>"
@example "Remove a path from the working copy" "jj sparse set --remove <path_to_directory>"
export extern "jj sparse set" [
    --add*: string@jj-tracked-files.value          # Repo path prefix to include in working copy
    --remove*: string@jj-sparse-paths.value        # Sparse pattern to exclude from working copy
    --clear                                        # Exclude all files before applying `--add`
]

# Split a revision into two commits
@at-most-one [--onto --destination --insert-after --after --parallel]
@at-most-one [--onto --destination --insert-before --before --parallel]
@at-most-one [--editor --no-editor]
@example "Split the given revision into two interactively, putting the second revision on top of it" "jj split -r <revision>"
@example "Split out matching files from the given revision" "jj split -r <revision> <fileset>"
@example "Split the given revision, putting the second revision on top of given destination(s)" "jj split -r <revision> -d <revset>"
@example "Split the given revision, putting the second revision before and/or after other revision(s)" "jj split -r <revision> -B <revset> -A <revset>"
@example "Split the given revision into two parallel revisions" "jj split -r <revision> -p"
export extern "jj split" [
    ...filesets: jj-fileset                        # Put matching filesets into first commit
    --interactive(-i)                              # Interactively select changes in diff editor
    --tool: string@jj-diff-editors                 # Diff editor to use (implies --interactive)
    --revision(-r): jj-revset                      # Revision to split (default: @)
    ...jj-destination-opts
    --message(-m)*: string                         # Description paragraph(s) for selected changes
    --editor                                       # Open editor for commit descriptions
    --no-editor                                    # Do not open editor for commit descriptions
    --parallel(-p)                                 # Split into sibling commits instead of parent/child
]

# Move changes from revision(s) into another revision
@at-most-one [--revision --from]
@at-most-one [--revision --into --onto --destination --insert-after --after]
@at-most-one [--revision --into --onto --destination --insert-before --before]
@at-most-one [--message --use-destination-message]
@example "Move all changes from given revision to its parent" "jj squash -r <revset>"
@example "Move all changes from given revision(s) to given other revision" "jj squash -f <revsets> -t <revset>"
@example "Interactively choose which parts to squash" "jj squash -i"
export extern "jj squash" [
    ...filesets: jj-fileset                        # Move only changes matching these filesets
    --revision(-r): jj-revset                      # Squash revision into its parent (default: @)
    --from(-f)*: jj-revset                         # Source revision(s) to squash from
    --into(-t --to): jj-revset                     # Destination revision to squash into
    ...jj-destination-opts
    --message(-m)*: string                         # Description for squashed commit
    --use-destination-message(-u)                  # Keep destination description, discard sources
    --editor                                       # Force opening editor for description
    --interactive(-i)                              # Interactively select hunks to squash
    --tool: string@jj-diff-editors                 # Diff editor to use (implies --interactive)
    --keep-emptied(-k)                             # Keep emptied source revisions instead of abandoning
]

# Show working-copy summary and conflict status
export extern "jj status(st)" [
    ...filesets: jj-fileset                        # Restrict status output to matching paths
]

# Manage tags
@example "Display help" "jj tag -h"
export extern "jj tag" []

# Delete existing local tags
@example "Delete a tag" "jj tag d <tag_name>"
@example "Delete multiple tags" "jj tag d <tag1> <tag2>"
@example "Delete tags matching a `glob` pattern" 'jj tag d "<glob_v1>"'
@example "Delete tags matching a substring pattern" 'jj tag d "<substring_release>"'
@example "Delete a tag by exact name" 'jj tag d "<exact_v1_0_0>"'
export extern "jj tag delete(d)" [
    ...tags: string@jj-tags.value(local: true)     # Tag name patterns to delete
]

# List tags and their targets
@at-most-one [--all-remotes --remote]
@at-most-one [--all-remotes --tracked]
@at-most-one [--all-remotes --conflicted]
@example "List tags matching a pattern" 'jj tag l "<pattern>"'
@example "List tags matching a substring pattern" 'jj tag l "<substring_release>"'
@example "List tags sorted by committer date (newest first)" "jj tag l --sort committer-date-"
@example "List tags sorted by name in descending order" "jj tag l --sort name-"
@example "List tags with a custom template" 'jj tag l -T "<template>"'
@example "List tags matching a pattern, sorted by committer date (newest first)" 'jj tag l --sort committer-date- "<pattern>"'
export extern "jj tag list(l)" [
    ...tags: string@jj-bare-tags.value             # Filter tags by local name pattern
    --all-remotes(-a --all)                        # Show all tracked and untracked remote tags
    --remote*: string@jj-remotes.value             # Show tags belonging to remote pattern
    --tracked(-t)                                  # Show tracked remote tags only
    --conflicted(-c)                               # Show conflicted tags only
    --revision(-r --revisions)*: jj-revset         # Show tags pointing at these revisions
    --template(-T): string@jj-templates            # Render each tag with template
    --sort*: list<string@$jj_sort_keys>            # Sort keys (suffix `-` for descending)
]

# Create or update local tags
@example "Create a tag pointing to the current working copy revision" "jj tag s <tag_name>"
@example "Create a tag pointing to a specific revision" "jj tag s <tag_name> -r <revision>"
@example "Create multiple tags pointing to the same revision" "jj tag s <tag1> <tag2> -r <revision>"
@example "Move an existing tag to a different revision" "jj tag s <tag_name> -r <revision> --allow-move"
@example "Create a tag pointing to the parent of the current revision" "jj tag s <tag_name> -r @-"
export extern "jj tag set(s)" [
    ...tags: string@jj-tags.value(local: true)     # Tag names to create or update
    --revision(-r --to): jj-revset                 # Target revision (default: @)
    --allow-move                                   # Allow moving existing tags
]

# Start tracking remote tags
export extern "jj tag track" [
    ...tags: jj-tag-remote                         # Tag patterns or tag@remote symbols
    --remote*: string@jj-remotes.value             # Restrict tracking to matching remotes
]

# Stop tracking remote tags
export extern "jj tag untrack" [
    ...tags: jj-tag-remote                         # Tag patterns or tag@remote symbols
    --remote*: string@jj-remotes.value             # Restrict untracking to matching remotes
]

# Undo the most recent operation
export extern "jj undo" [
    --allow-cross-workspace                        # Allow undoing operation from another workspace
]

# Drop cryptographic signatures from revisions
@example "Drop the signature from a specific revision" "jj unsign -r <revset>"
@example "Drop signatures from multiple revisions" "jj unsign -r <revset1> -r <revset2>"
export extern "jj unsign" [
    --revision(-r --revisions)*: jj-revset         # Revisions to unsign
]

# Low-level utility and shell integration commands
export extern "jj util" []

# Inspect storage backend of current repository
export extern "jj util backend" []

# Print name of storage backend in current repository
export extern "jj util backend name" []

# Generate shell completion script
@example "Generate shell completion script" "jj util completion <bash_fish_nushell_zsh>"
export extern "jj util completion" [
    shell: string@[bash elvish fish nushell power-shell zsh]  # Target shell
]

# Print JSON Schema for Jujutsu TOML configuration
export extern "jj util config-schema" []

# Compare two arbitrary files on disk
export extern "jj util diff" [
    path1: path                                    # First file path to compare
    path2: path                                    # Second file path to compare
    (
        --git                                      # Show a Git-format diff
        | --color-words                            # Show a word-level color diff
    )?
    --tool: string@jj-diff-formatters              # Generate diff with external or `:builtin` tool
    --context: int                                 # Number of context lines to show
    (
        --ignore-all-space(-w)                     # Ignore all whitespace differences
        | --ignore-space-change(-b)                # Ignore changes in whitespace amount
    )?
]

# Execute an external command with `JJ_WORKSPACE_ROOT` set
@example "Execute an external command in the workspace (helpful for creating aliases)" "jj util exec -- <command>"
export extern "jj util exec" [
    ...command: string@command                     # External command and arguments
]

# Execute an external command after `--` with `JJ_WORKSPACE_ROOT` set
export extern "jj util exec" [
    --
    ...command: string@command                     # External command and arguments
]

# Run backend garbage collection
@example "Run garbage collection immediately without waiting for the default expiration" "jj util gc --expire now"
export extern "jj util gc" [
    --expire: string@[now]                         # Pruning age threshold
]

# Install Jujutsu manpages into a directory
@example "Install Jujutsu's man pages to a directory" "jj util install-man-pages <path_to_directory>"
export extern "jj util install-man-pages" [
    destination: directory                         # Base man directory (e.g. `/usr/share/man`)
]

# Print CLI reference documentation for all subcommands in Markdown
export extern "jj util markdown-help" []

# Snapshot the working copy if needed
export extern "jj util snapshot" []

# Display version information
export extern "jj version" []

# Manage multiple working-copy workspaces attached to one repository
export extern "jj workspace" []

# Create a new workspace directory attached to this repository
@example "Create a new workspace at the specified path" "jj workspace add <path_to_directory>"
@example "Create a new workspace with a specific name and parent revision" "jj workspace add --name <workspace_name> -r <revision> <path_to_directory>"
export extern "jj workspace add" [
    destination: directory                         # Directory where new workspace is created
    --name: string                                 # Override workspace name
    --revision(-r --revisions)*: jj-revset         # Parent revision(s) for new working-copy commit
    --message(-m)*: string                         # Description paragraph(s) for working-copy commit
    (
        --colocate                                 # Create linked Git worktree for workspace
        | --no-colocate                            # Do not create Git worktree
    )?
    --sparse-patterns: string@[copy full empty]    # Sparse pattern inheritance (default: copy)
]

# Stop tracking workspace working-copy commit(s) without deleting files
@example "Stop tracking a workspace without deleting its files" "jj workspace forget <workspace_name>"
export extern "jj workspace forget" [
    ...workspaces: string@jj-workspaces.value      # Workspace names to forget (default: current)
]

# List workspaces attached to the repository
export extern "jj workspace list" [
    --template(-T): string@jj-templates            # Render each workspace with template
]

# Remove workspace(s) and delete their working-copy files from disk
export extern "jj workspace remove" [
    ...workspaces: string@jj-workspaces.value      # Workspace names to remove
]

# Rename the current workspace
@example "Rename the current workspace" "jj workspace rename <new_name>"
export extern "jj workspace rename" [
    workspace: string                              # New name for the current workspace
]

# Print workspace root directory path
@example "Print the root directory of a specific workspace" "jj workspace root --name <workspace_name>"
export extern "jj workspace root" [
    --name: string@jj-workspaces.value             # Workspace name (default: current)
]

# Update a workspace that became stale after concurrent operations
export extern "jj workspace update-stale" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
