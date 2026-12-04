# Completions for jj (Jujutsu 0.46), written in the completion language.
#
# Revisions are typed revsets: changes, bookmarks, tags and `@` complete from the repository, and
# the language around them is part of the type — functions (`'ancestors(main)'`), ranges
# (`main..@`, `::@`), parents and children (`@-`, `x+`) and the set operators `|`, `&`, `~` (quote a
# revset that has parentheses). Bookmarks, remotes, tags, workspaces, operations and files come
# from jj itself through templates; every query passes `--ignore-working-copy`, so completing never
# snapshots the working copy or records an operation, and each refreshes when the repository's
# operation log moves. `jj-bookmarks` is also a user-facing command that returns a table.

# jj's output lines for `args`, read-only, or nothing on any failure.
def --wrapped jj-lines [...args: string]: nothing -> list<string> {
    try {
        let out = ^jj ...$args --ignore-working-copy --color never | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

# The bookmarks, one row each: `name`, the `remote` it is on (empty for a local bookmark), whether
# it is `tracked`, the `commit` it points at and the first line of its `description`.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
@example "Names of the local bookmarks" { jj-bookmarks | where remote == "" | get name }
@example "Remote bookmarks that are not tracked yet" { jj-bookmarks | where remote != "" and not tracked | get name }
export def jj-bookmarks []: nothing -> table<name: string, remote: string, tracked: bool, commit: string, description: string> {
    jj-lines bookmark list --all-remotes -T 'name ++ "\t" ++ remote ++ "\t" ++ tracked ++ "\t" ++ if(normal_target, normal_target.commit_id().short() ++ "\t" ++ normal_target.description().first_line(), "\t(conflicted)") ++ "\n"'
    | parse "{name}\t{remote}\t{tracked}\t{commit}\t{description}"
    | where remote != 'git'
    | update tracked { $in == 'true' }
}

# Bookmarks as revsets name them: `name` and `name@remote`, by the first line of their target.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-bookmark-names []: nothing -> table<value: string, local: bool, description: string> {
    jj-bookmarks | each {|b|
        {value: (if $b.remote == '' { $b.name } else { $"($b.name)@($b.remote)" }), local: ($b.remote == ''), description: $b.description}
    }
}

# The local tags.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-tags []: nothing -> list<string> {
    jj-lines tag list -T 'if(!remote, name ++ "\n")'
}

# Revisions: `@` and its parent, the bookmarks and tags, then the changes of the default log
# revset by their shortest unique change id, each described by its first description line.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-revisions []: nothing -> table<value: string, description: string> {
    let symbols = [
        {value: '@', description: 'The working-copy change'}
        {value: '@-', description: 'The parent of the working-copy change'}
    ]
    let changes = jj-lines log --no-graph --limit 200 -T 'change_id.shortest(8) ++ if(divergent, "/" ++ change_offset) ++ "\t" ++ if(description, description.first_line(), "(no description)") ++ "\n"'
    | parse "{value}\t{description}"
    let tags = jj-tags | each {|t| {value: $t, description: 'Tag'} }
    $symbols ++ (jj-bookmark-names | select value description) ++ $tags ++ $changes
}

# The git remotes, with their URL.
@refresh 1min --watch [.jj/repo/store/git/config .git/config]
def jj-remotes []: nothing -> table<value: string, description: string> {
    jj-lines git remote list | parse --regex '^(?<value>\S+)\s+(?<description>.*)$'
}

# The operations of the operation log, newest first, by what they did.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-operations []: nothing -> table<value: string, description: string> {
    jj-lines operation log --no-graph --limit 200 -T 'id.short() ++ "\t" ++ description.first_line() ++ "\n"'
    | parse "{value}\t{description}"
}

# The files tracked in the working-copy revision.
@refresh 30sec --watch [.jj/repo/op_heads/heads]
def jj-files []: nothing -> list<string> {
    jj-lines file list
}

# The files changed in the working-copy revision, with how; the tracked files when none changed.
@refresh 10sec --watch [.jj/repo/op_heads/heads]
def jj-changed-files []: nothing -> table<value: string, description: string> {
    let kinds = {M: 'Modified', A: 'Added', D: 'Deleted', R: 'Renamed', C: 'Copied'}
    let changed = jj-lines diff --summary | parse --regex '^(?<code>\S) (?<value>.+)$'
    | each {|row| {value: $row.value, description: ($kinds | get --optional $row.code | default $row.code)} }
    if ($changed | is-empty) { jj-files | each {|f| {value: $f, description: 'Tracked'} } } else { $changed }
}

# The workspaces.
@refresh 1min --watch [.jj/repo/op_heads/heads]
def jj-workspaces []: nothing -> list<string> {
    jj-lines workspace list -T 'name ++ "\n"'
}

# The configuration keys that are set, with their value.
@refresh 10sec
def jj-config-names []: nothing -> table<value: string, description: string> {
    jj-lines config list -T 'name ++ "\t" ++ value ++ "\n"' | parse "{value}\t{description}"
}

# jj's commands, from `jj --help` (for `jj help`).
@refresh once
def jj-commands []: nothing -> table<value: string, description: string> {
    let out = try { ^jj --help --color never | complete } catch { return [] }
    $out.stdout | lines | skip until {|l| $l == 'Commands:' } | skip 1 | take while {|l| $l starts-with '  ' }
    | parse --regex '^\s+(?<value>\S+)\s+(?<description>.*)$'
}

# The revset functions.
const jj_revset_functions = [
    [value description];
    [all "Every visible commit"] [none "No commit"] [root "The root commit"] [trunk "The main bookmark of the default remote"]
    [mine "Commits authored by you"] [empty "Commits that change no file"] [merges "Merge commits"]
    [conflicts "Commits with conflicts"] [divergent "Divergent changes"] [immutable "Immutable commits"]
    [mutable "Mutable commits"] [visible_heads "The visible heads"] [working_copies "Every workspace's working copy"]
    [ancestors "ancestors(x[, depth]): x and its ancestors"] [descendants "descendants(x[, depth]): x and its descendants"]
    [parents "parents(x): the parents of x"] [children "children(x): the children of x"] [heads "heads(x): the heads of x"]
    [roots "roots(x): the roots of x"] [connected "connected(x): x::x"] [reachable "reachable(srcs, domain)"]
    [fork_point "fork_point(x): the common ancestors"] [latest "latest(x[, n]): the newest commits of x"]
    [present "present(x): x, or none if it doesn't exist"] [coalesce "coalesce(x, …): the first non-empty set"]
    [bookmarks "bookmarks([pattern]): local bookmark targets"] [remote_bookmarks "remote_bookmarks([pattern[, remote]])"]
    [tracked_remote_bookmarks "Tracked remote bookmarks"] [untracked_remote_bookmarks "Untracked remote bookmarks"]
    [tags "tags([pattern]): tag targets"] [git_refs "Every git ref"] [git_head "The git HEAD"]
    [description "description(pattern): by description"] [subject "subject(pattern): by first line"]
    [author "author(pattern): by author name or email"] [author_date "author_date(pattern)"]
    [committer "committer(pattern): by committer"] [committer_date "committer_date(pattern)"]
    [files "files(fileset): commits changing these files"] [diff_contains "diff_contains(text[, files])"]
    [signed "Signed commits"] [at_operation "at_operation(op, x): x at an operation"]
]

# A revset operand: a change, bookmark, tag or symbol, a function call, or a parenthesised revset.
type jj-revset-atom = string@jj-revisions
                    | [string@$jj_revset_functions "(" (jj-revset ("," jj-revset)*)? ")"]
                    | ["(" jj-revset ")"]

# An operand with its prefix, parent (`-`) and child (`+`) suffixes, and a range (`x::y`, `x..y`).
type jj-revset-term = [("~" | "::" | "..")? jj-revset-atom ("-" | "+")* (("::" | "..") (jj-revset-atom)?)?]

# A revset: terms joined by union `|`, intersection `&` and difference `~`.
type jj-revset = [jj-revset-term (("|" | "&" | "~") jj-revset-term)*]

const jj_mode = [
    [value description];
    [normal "Make a path non-executable"]
    [executable "Make a path executable"]
]

# jj's short names for subcommands that have subcommands of their own.
@refresh once
def jj-short-names []: nothing -> table<name: string, expansion: string> {
    [[name expansion]; [b bookmark] [op operation]]
}

# Jujutsu (An experimental VCS)
@expand jj-short-names
export extern jj [
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Print help or the version.
export extern jj [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print version
    )
]

# Abandon a revision
export extern "jj abandon" [
    ...revsets: [jj-revset]                    # The revision(s) to abandon (default: @) [aliases: -r]
    --retain-bookmarks                         # Do not delete bookmarks pointing to the revisions to abandon
    --restore-descendants                      # Do not modify the content of the children of the abandoned commits
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Move changes from a revision into the stack of mutable revisions
export extern "jj absorb" [
    ...filesets: string@jj-changed-files       # Move only changes to these paths (instead of all paths)
    --from(-f): jj-revset                      # Source revision to absorb from [default: @]
    --into(-t): jj-revset                      # Destination revisions to absorb into [default: mutable()] [alias: --to]
    --to: jj-revset                            # Alias of --into
    --interactive(-i)                          # Interactively choose which parts to absorb
    --tool: string@none                        # Specify diff editor to be used (implies --interactive)
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Interactively arrange the commit graph
export extern "jj arrange" [
    ...revsets: [jj-revset]                    # The revisions to arrange [aliases: -r]
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Find a bad revision by bisection
export extern "jj bisect" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Run a given command to find the first bad revision
export extern "jj bisect run" [
    command?: string@command                   # Command to run to determine the status of a revision
    ...command: string@command                 # The command to run, with its arguments
    --range(-r): jj-revset                     # Range of revisions to bisect (can be repeated)
    --find-good                                # Find the first good revision instead
    --trust-endpoints                          # Skip the pre-bisection checks
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Manage bookmarks [default alias: b]
export extern "jj bookmark" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Advance the closest bookmarks to a target revision
@alias [a]
export extern "jj bookmark advance" [
    ...names: string@jj-bookmark-names.value(local: true)  # Move bookmarks matching the given name patterns
    --to(-t): jj-revset                        # Move bookmarks to this revision
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Create a new bookmark
@alias [c]
export extern "jj bookmark create" [
    ...names: string@none                      # The bookmarks to create
    --revision(-r): jj-revset                  # The bookmark's target revision [default: @] [alias: --to]
    --to: jj-revset                            # Alias of --revision
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Delete an existing bookmark and propagate the deletion to remotes on the next push
@alias [d]
export extern "jj bookmark delete" [
    ...names: string@jj-bookmark-names.value(local: true)  # The bookmarks to delete
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Forget a bookmark without marking it as a deletion to be pushed
@alias [f]
export extern "jj bookmark forget" [
    ...names: string@jj-bookmark-names         # The bookmarks to forget
    --include-remotes                          # When forgetting a local bookmark, also forget any corresponding remote bookmarks
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# List bookmarks and their targets
@alias [l]
@at-most-one [--all-remotes --remote]
@at-most-one [--all-remotes --tracked]
@at-most-one [--all-remotes --conflicted]
export extern "jj bookmark list" [
    ...names: string@jj-bookmark-names         # Show bookmarks whose local name matches
    --all-remotes(-a)                          # Show all tracked and untracked remote bookmarks including the ones whose targets are synchronized with the...
    --remote: string@jj-remotes                # Show all tracked and untracked remote bookmarks belonging to this remote
    --tracked(-t)                              # Show tracked remote bookmarks only
    --conflicted(-c)                           # Show conflicted bookmarks only
    --revision(-r): jj-revset                  # Show bookmarks whose local targets are in the given revisions
    --revisions: jj-revset                     # Alias of --revision
    --template(-T): string@none                # Render each bookmark using the given template
    --sort: string@[name name- author-name author-name- author-email author-email- author-date author-date- committer-name committer-name- committer-email committer-email- committer-date committer-date-]  # Sort bookmarks based on the given key (or multiple keys)
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Move existing bookmarks to target revision
@alias [m]
export extern "jj bookmark move" [
    ...names: string@jj-bookmark-names.value(local: true)  # Move bookmarks matching the given name patterns
    --from(-f): jj-revset                      # Move bookmarks from the given revisions
    --to(-t): jj-revset                        # Move bookmarks to this revision [default: @]
    --allow-backwards(-B)                      # Allow moving bookmarks backwards or sideways
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Rename `old` bookmark name to `new` bookmark name
@alias [r]
export extern "jj bookmark rename" [
    old: string@jj-bookmark-names.value(local: true)  # The old name of the bookmark
    new: string@none                                  # The new name of the bookmark
    --overwrite-existing                              # Allow renaming even if the new bookmark name already exists
    --help(-h)                                        # Print help
    --repository(-R): directory                       # Path to repository to operate on
    --ignore-working-copy                             # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                          # Run the command as usual but don't integrate any operations
    --ignore-immutable                                # Allow rewriting immutable commits
    --at-operation: string@jj-operations              # Operation to load the repo at [alias: --at-op]
    --debug                                           # Enable debug logging
    --color: string@[always never debug auto]         # When to colorize output
    --quiet                                           # Silence non-primary command output
    --no-pager                                        # Disable the pager
    --config: string@none                             # Additional configuration options (can be repeated)
    --config-file: path                               # Additional configuration files (can be repeated)
]

# Create a new bookmark, or update an existing one by name
@alias [s]
export extern "jj bookmark set" [
    ...names: string@jj-bookmark-names.value(local: true)  # The bookmarks to update
    --revision(-r): jj-revset                  # The bookmark's target revision [default: @] [alias: --to]
    --to: jj-revset                            # Alias of --revision
    --allow-backwards(-B)                      # Allow moving the bookmark backwards or sideways
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Start tracking given remote bookmarks
@alias [t]
export extern "jj bookmark track" [
    ...bookmark: string@jj-bookmark-names      # Bookmark name patterns or remote bookmark symbols to track
    --remote: string@jj-remotes                # Remote names to track
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Stop tracking given remote bookmarks
export extern "jj bookmark untrack" [
    ...bookmark: string@jj-bookmark-names      # Bookmark name patterns or remote bookmark symbols to untrack
    --remote: string@jj-remotes                # Remote names to untrack
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Update the description and create a new change on top [default alias: ci]
@alias [ci]
export extern "jj commit" [
    ...filesets: string@jj-changed-files       # Put these paths in the current commit
    --interactive(-i)                          # Interactively choose which changes to include in the current commit
    --tool: string@none                        # Specify diff editor to be used (implies --interactive)
    --message(-m): string@none                 # The change description to use (don't open editor)
    --editor                                   # Open an editor to edit the change description
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Manage config options
export extern "jj config" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Start an editor on a jj config file
export extern "jj config edit" [
    (
        --user                                 # Target the user-level config
        | --repo                               # Target the repo-level config
        | --workspace                          # Target the workspace-level config
        | --file: path                         # Target the config file specified by the given path
    )?
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Find and optionally delete repo-level config directories whose repo path no longer exists
export extern "jj config gc" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Get the value of a given config option.
export extern "jj config get" [
    name: string@jj-config-names               # The configuration key
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# List variables set in config files, along with their values
export extern "jj config list" [
    name?: string@none                         # An optional name of a specific config option to look up
    (
        --include-defaults                     # Whether to explicitly include built-in default values in the list
        | --user                               # Target the user-level config
        | --repo                               # Target the repo-level config
        | --workspace                          # Target the workspace-level config
    )?
    --include-overridden                       # Allow printing overridden values
    --template(-T): string@none                # Render each variable using the given template
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Print the paths to the config files
export extern "jj config path" [
    (
        --user                                 # Target the user-level config
        | --repo                               # Target the repo-level config
        | --workspace                          # Target the workspace-level config
    )?
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Update a config file to set the given option to a given value
export extern "jj config set" [
    name: string@jj-config-names               # The configuration key
    value: string@none                         # New value to set
    (
        --user                                 # Target the user-level config
        | --repo                               # Target the repo-level config
        | --workspace                          # Target the workspace-level config
        | --file: path                         # Target the config file specified by the given path
    )?
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Update a config file to unset the given option
export extern "jj config unset" [
    name: string@jj-config-names               # The configuration key
    (
        --user                                 # Target the user-level config
        | --repo                               # Target the repo-level config
        | --workspace                          # Target the workspace-level config
        | --file: path                         # Target the config file specified by the given path
    )?
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Converge divergent changes
export extern "jj converge" [
    --revision(-r): jj-revset                  # The search space to look for divergent revisions
    --revisions: jj-revset                     # Alias of --revision
    --no-interactive                           # Do not prompt the user for help resolving divergence
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Update the change description or other metadata [default alias: desc]
@alias [desc]
export extern "jj describe" [
    ...revsets: [jj-revset]                    # The revision(s) whose description to edit (default: @) [aliases: -r]
    (
        --message(-m): string@none             # The change description to use (don't open editor)
        | --stdin                              # Read the change description from stdin
    )?
    --editor                                   # Open an editor to edit the change description
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Compare file contents between two revisions
@at-most-one [--revisions --from]
@at-most-one [--revisions --to]
@at-most-one [--template --summary --stat --types --name-only]
@at-most-one [--template --git --color-words]
@at-most-one [--template --tool]
export extern "jj diff" [
    ...filesets: string@jj-changed-files       # Restrict the diff to these paths
    --revisions(-r): jj-revset                 # Show changes in these revisions
    --from(-f): jj-revset                      # Show changes from this revision
    --to(-t): jj-revset                        # Show changes to this revision
    --help(-h)                                 # Print help
    --template(-T): string@none                # Render each file diff entry using the given template
    --summary(-s)                              # For each path, show only whether it was modified, added, or deleted
    --stat                                     # Show a histogram of the changes
    --types                                    # For each path, show only its type before and after
    --name-only                                # For each path, show only its path
    --git                                      # Show a Git-format diff
    --color-words                              # Show a word-level diff with changes indicated only by color
    --tool: string@none                        # Generate diff by external command
    --context: string@none                     # Number of lines of context to show
    (
        --ignore-all-space(-w)                 # Ignore whitespace when comparing lines
        | --ignore-space-change(-b)            # Ignore changes in amount of whitespace when comparing lines
    )?
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Touch up the content changes in a revision with a diff editor
@at-most-one [--revision --from]
@at-most-one [--revision --to]
export extern "jj diffedit" [
    ...filesets: string@jj-changed-files       # Edit only these paths (unmatched paths will remain unchanged)
    --revision(-r): jj-revset                  # The revision to touch up
    --from(-f): jj-revset                      # Show changes from this revision
    --to(-t): jj-revset                        # Edit changes in this revision
    --tool: string@none                        # Specify diff editor to be used
    --restore-descendants                      # Preserve the content (not the diff) when rebasing descendants
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Create new changes with the same content as existing ones
@at-most-one [--onto --insert-after]
@at-most-one [--onto --insert-before]
export extern "jj duplicate" [
    ...revsets: [jj-revset]                    # The revision(s) to duplicate (default: @) [aliases: -r]
    --onto(-o): jj-revset                      # The revision(s) to duplicate onto (can be repeated to create a merge commit) [aliases: -d, --destination]
    --insert-after(-A): jj-revset              # The revision(s) to insert after (can be repeated to create a merge commit) [alias: --after]
    --after: jj-revset                         # Alias of --insert-after
    --insert-before(-B): jj-revset             # The revision(s) to insert before (can be repeated to create a merge commit) [alias: --before]
    --before: jj-revset                        # Alias of --insert-before
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Sets the specified revision as the working-copy revision
export extern "jj edit" [
    revset?: jj-revset                         # The commit to edit [aliases: -r]
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show how a change has evolved over time
export extern "jj evolog" [
    --revisions(-r): jj-revset                 # Follow changes from these revisions [default: @]
    --limit(-n): string@none                   # Limit number of revisions to show
    --reversed                                 # Show revisions in the opposite order (older revisions first)
    --no-graph(-G)                             # Show a flat list of revisions instead of a graph
    --template(-T): string@none                # Render each revision using the given template
    --patch(-p)                                # Show patch compared to the previous version of this change
    --help(-h)                                 # Print help
    (
        --summary(-s)                          # For each path, show only whether it was modified, added, or deleted
        | --stat                               # Show a histogram of the changes
        | --types                              # For each path, show only its type before and after
        | --name-only                          # For each path, show only its path
    )?
    (
        --git                                  # Show a Git-format diff
        | --color-words                        # Show a word-level diff with changes indicated only by color
    )?
    --tool: string@none                        # Generate diff by external command
    --context: string@none                     # Number of lines of context to show
    (
        --ignore-all-space                     # Ignore whitespace when comparing lines
        | --ignore-space-change                # Ignore changes in amount of whitespace when comparing lines
    )?
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# File operations
export extern "jj file" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show the source change for each line of the target file
export extern "jj file annotate" [
    path: string@jj-files                      # The file to annotate
    --revision(-r): jj-revset                  # An optional revision to start at
    --template(-T): string@none                # Render each line using the given template
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Sets or removes the executable bit for paths in the repo
export extern "jj file chmod" [
    mode: string@$jj_mode                      # The mode to give the paths
    ...filesets: string@jj-files               # Paths to change the executable bit for
    --revision(-r): jj-revset                  # The revision to update [default: @]
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Delete files from the given revision
export extern "jj file delete" [
    ...filesets: string@jj-files               # Files or directories to delete (filesets are accepted)
    --revision(-r): jj-revset                  # The revision to delete the files in [default: @]
    --restore-descendants                      # Preserve the content (not the diff) when rebasing descendants
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Edit the contents of a file in a revision
export extern "jj file edit" [
    file: string@jj-files                      # The file to edit
    --revision(-r): jj-revset                  # The revision to edit the file in [default: @]
    --restore-descendants                      # Preserve the content (not the diff) when rebasing descendants
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# List files in a revision
export extern "jj file list" [
    ...filesets: string@jj-files               # Only list files matching these prefixes (instead of all files)
    --revision(-r): jj-revset                  # The revision to list files in [default: @]
    --template(-T): string@none                # Render each file entry using the given template
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Search for content in files
export extern "jj file search" [
    ...filesets: string@jj-files               # Only search files matching these prefixes (instead of all files)
    --revision(-r): jj-revset                  # The revision to search files in [default: @]
    --pattern(-p): string@none                 # The pattern to search for in a single line
    (
        --name-only                            # Print only the paths of files that contain a match, not the matched lines
        | --line-number(-n)                    # Prefix each matched line with its 1-based line number within the file
    )?
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Print contents of files in a revision
export extern "jj file show" [
    ...filesets: string@jj-files               # Paths to print
    --revision(-r): jj-revset                  # The revision to get the file contents from [default: @]
    --template(-T): string@none                # Render each file metadata using the given template
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Start tracking specified paths in the working copy
export extern "jj file track" [
    ...filesets: string@jj-files               # Paths to track
    --include-ignored                          # Track paths even if they're ignored or too large
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Stop tracking specified paths in the working copy
export extern "jj file untrack" [
    ...filesets: string@jj-changed-files       # Paths to untrack. They must already be ignored
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Update files with formatting fixes or other changes
export extern "jj fix" [
    ...filesets: string@jj-files               # Fix only these paths
    --source(-s): jj-revset                    # Fix files in the specified revision(s) and their descendants. If no revisions are specified, this defaults...
    --include-unchanged-files                  # Fix unchanged files in addition to changed ones. If no paths are specified, all files in the repo will be f...
    --all-lines(-a)                            # Format all lines instead of only modified lines
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Interact with Gerrit Code Review
export extern "jj gerrit" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Upload changes to Gerrit for code review, or update existing changes
export extern "jj gerrit upload" [
    --revision(-r): jj-revset                          # The revisions to upload to Gerrit
    --remote-branch(-b): string@none                   # The location where your changes are intended to land
    --remote: string@jj-remotes                        # The Gerrit remote to push to
    --dry-run(-n)                                      # Only display what will change on the remote; do not push changes to Gerrit
    --reviewer: string@none                            # Add these emails as a reviewer (can be repeated)
    --cc: string@none                                  # CC these emails on the change (can be repeated)
    --label(-l): string@none                           # Add the following labels configured by Gerrit (can be repeated)
    --topic: string@none                               # Apply a topic to the change
    --hashtag: string@none                             # Apply a hashtag to the change (can be repeated)
    --message(-m): string@none                         # The description for the patch set
    --edit                                             # Push the change as a change edit
    --wip                                              # Mark the change as WIP (work in progress)
    --ready                                            # Mark the change as ready (no longer work in progress)
    --private                                          # Mark the change as private
    --remove-private                                   # Unmark the change as private
    --publish-comments                                 # Publish draft comments for the given change
    --no-publish-comments                              # Do not publish draft comments for the given change
    --notify: string@[none owner owner-reviewers all]  # Who to email notifications to (defaults to all)
    --submit                                           # Directly submit the changes, bypassing code review
    --skip-validation                                  # When --submit is provided, skip performing validations
    --merged                                           # Create a new change, even if the change has already been merged
    --ignore-attention-set                             # Do not modify the attention set upon uploading
    --deadline: string@none                            # The deadline after which the push should be aborted
    --custom: string@none                              # Send the following custom keyed values to Gerrit (can be repeated)
    --option(-o): string@none                          # Send a `git push -o` option (can be repeated)
    --trace: string@none                               # For debugging Gerrit
    --help(-h)                                         # Print help
    --repository(-R): directory                        # Path to repository to operate on
    --ignore-working-copy                              # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                           # Run the command as usual but don't integrate any operations
    --ignore-immutable                                 # Allow rewriting immutable commits
    --at-operation: string@jj-operations               # Operation to load the repo at [alias: --at-op]
    --debug                                            # Enable debug logging
    --color: string@[always never debug auto]          # When to colorize output
    --quiet                                            # Silence non-primary command output
    --no-pager                                         # Disable the pager
    --config: string@none                              # Additional configuration options (can be repeated)
    --config-file: path                                # Additional configuration files (can be repeated)
]

# Create a new repo backed by a clone of a Git repo
export extern "jj git clone" [
    source: string@none                        # URL or path of the Git repo to clone
    destination?: directory                    # Specifies the target directory for the Jujutsu repository clone. If not provided, defaults to a directory n...
    --remote: string@none                      # Name of the newly created remote [default: origin]
    (
        --colocate                             # Colocate the Jujutsu repo with the git repo
        | --no-colocate                        # Disable colocation of the Jujutsu repo with the git repo
    )?
    --depth: string@none                       # Create a shallow clone of the given depth
    --branch(-b): string@none                  # Name of the branch to fetch and use as the parent of the working-copy change (can be repeated)
    --tag(-t): string@none                     # Fetch only some of the tags (can be repeated)
    --object-hash: string@[sha1 sha256]        # Object hash algorithm for the local Git repository
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Manage Jujutsu repository colocation with Git
export extern "jj git colocation" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Convert into a non-colocated Jujutsu/Git repository
export extern "jj git colocation disable" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Convert into a colocated Jujutsu/Git repository
export extern "jj git colocation enable" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show the current colocation status
export extern "jj git colocation status" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Update the underlying Git repo with changes made in the repo
export extern "jj git export" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Fetch from a Git remote
@at-most-one [--branch --tracked]
@at-most-one [--tag --tracked]
export extern "jj git fetch" [
    --branch(-b): string@jj-bookmark-names     # Name of the branch to fetch (can be repeated)
    --tag(-t): string@jj-tags                  # Fetch only some of the tags (can be repeated)
    --tracked                                  # Fetch only tracked bookmarks and tags
    (
        --remote: string@jj-remotes            # The remote to fetch from (only named remotes are supported, can be repeated)
        | --all-remotes                        # Fetch from all remotes
    )?
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Update repo with changes made in the underlying Git repo
export extern "jj git import" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Create a new Git backed repo
@at-most-one [--colocate --no-colocate]
@at-most-one [--colocate --git-repo]
@at-most-one [--object-hash --git-repo]
export extern "jj git init" [
    destination?: directory                    # The destination directory where the `jj` repo will be created. If the directory does not exist, it will be...
    --colocate                                 # Colocate the workspace of the Jujutsu repo with the Git repo
    --no-colocate                              # Disable colocation for the workspace of the Jujutsu repo with the Git repo
    --object-hash: string@[sha1 sha256]        # Object hash algorithm for the newly created Git repository
    --git-repo: directory                      # Specifies a path to an **existing** git repository to be used as the backing git repo for the newly created...
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Push to a Git remote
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
export extern "jj git push" [
    --remote: string@jj-remotes                # The remote(s) to push to (can be repeated)
    --bookmark(-b): string@jj-bookmark-names   # Push only this bookmark, or bookmarks matching a pattern (can be repeated)
    --tag(-t): string@jj-tags                  # Push only this tag, or tags matching a pattern (can be repeated)
    --all                                      # Push all bookmarks and tags (including new ones)
    --tracked                                  # Push all tracked bookmarks and tags
    --deleted                                  # Push all deleted bookmarks and tags
    --allow-empty-description                  # Allow pushing commits with empty descriptions
    --allow-private                            # Allow pushing commits that are private
    --allow-conflicts                          # Allow pushing commits that contain conflicts
    --revision(-r): jj-revset                  # Push bookmarks and tags pointing to these commits (can be repeated)
    --revisions: jj-revset                     # Alias of --revision
    --change(-c): jj-revset                    # Push this commit by creating a bookmark (can be repeated)
    --named: string@none                       # Specify a new bookmark name and a revision to push under that name, e.g. '--named myfeature=@'
    --dry-run                                  # Only display what will change on the remote
    --option(-o): string@none                  # Git push options
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Manage Git remotes
export extern "jj git remote" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Add a Git remote
export extern "jj git remote add" [
    remote: string@none                        # The remote's name
    url: string@none                           # The remote's URL or path
    --push-url: string@none                    # The URL used for push
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# List Git remotes
export extern "jj git remote list" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Remove a Git remote and forget its bookmarks
export extern "jj git remote remove" [
    remote: string@jj-remotes                  # The remote's name
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Rename a Git remote
export extern "jj git remote rename" [
    old: string@jj-remotes                     # The name of an existing remote
    new: string@none                           # The desired name for `old`
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Set the URL of a Git remote
export extern "jj git remote set-url" [
    remote: string@jj-remotes                  # The remote's name
    url?: string@none                          # The URL or path to fetch from
    --push: string@none                        # The URL or path to push to
    --fetch: string@none                       # The URL or path to fetch from
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show the underlying Git directory of a repository using the Git backend
export extern "jj git root" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show differences between the diffs of two revisions
export extern "jj interdiff" [
    ...filesets: string@jj-changed-files       # Restrict the diff to these paths
    --from(-f): jj-revset                      # The first revision to compare (default: @)
    --to(-t): jj-revset                        # The second revision to compare (default: @)
    --help(-h)                                 # Print help
    (
        --summary(-s)                          # For each path, show only whether it was modified, added, or deleted
        | --stat                               # Show a histogram of the changes
        | --types                              # For each path, show only its type before and after
        | --name-only                          # For each path, show only its path
    )?
    (
        --git                                  # Show a Git-format diff
        | --color-words                        # Show a word-level diff with changes indicated only by color
    )?
    --tool: string@none                        # Generate diff by external command
    --context: string@none                     # Number of lines of context to show
    (
        --ignore-all-space(-w)                 # Ignore whitespace when comparing lines
        | --ignore-space-change(-b)            # Ignore changes in amount of whitespace when comparing lines
    )?
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show revision history
@at-most-one [--reversed --count]
@at-most-one [--no-graph --count]
@at-most-one [--template --count]
@at-most-one [--patch --count]
@at-most-one [--count --summary --stat --types --name-only]
@at-most-one [--count --git --color-words]
@at-most-one [--count --tool]
@at-most-one [--count --ignore-all-space --ignore-space-change]
export extern "jj log" [
    ...filesets: string@jj-files               # Show revisions modifying the given paths
    --revision(-r): jj-revset                  # Which revisions to show
    --revisions: jj-revset                     # Alias of --revision
    --limit(-n): string@none                   # Limit number of revisions to show
    --reversed                                 # Show revisions in the opposite order (older revisions first)
    --no-graph(-G)                             # Show a flat list of revisions instead of a graph
    --template(-T): string@none                # Render each revision using the given template
    --patch(-p)                                # Show patch
    --count                                    # Print the number of commits instead of showing them
    --help(-h)                                 # Print help
    --summary(-s)                              # For each path, show only whether it was modified, added, or deleted
    --stat                                     # Show a histogram of the changes
    --types                                    # For each path, show only its type before and after
    --name-only                                # For each path, show only its path
    --git                                      # Show a Git-format diff
    --color-words                              # Show a word-level diff with changes indicated only by color
    --tool: string@none                        # Generate diff by external command
    --context: string@none                     # Number of lines of context to show
    --ignore-all-space                         # Ignore whitespace when comparing lines
    --ignore-space-change                      # Ignore changes in amount of whitespace when comparing lines
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Modify the metadata of a revision without changing its content
export extern "jj metaedit" [
    ...revsets: [jj-revset]                    # The revision(s) to modify (default: @) [aliases: -r]
    --update-change-id                         # Generate a new change-id
    --message(-m): string@none                 # Update the change description
    --update-author-timestamp                  # Update the author timestamp
    --update-author                            # Update the author to the configured user
    --author: string@none                      # Set author to the provided string
    --author-timestamp: string@none            # Set the author date to the given date
    --force-rewrite                            # Rewrite the commit, even if no other metadata changed
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Create a new, empty change and (by default) edit it in the working copy
export extern "jj new" [
    ...revsets: [jj-revset]                    # Parent(s) of the new change [default: @] [aliases: -o, -r]
    --message(-m): string@none                 # The change description to use
    --no-edit                                  # Do not edit the newly created change
    --insert-after(-A): jj-revset              # Insert the new change after the given commit(s) [alias: --after]
    --after: jj-revset                         # Alias of --insert-after
    --insert-before(-B): jj-revset             # Insert the new change before the given commit(s) [alias: --before]
    --before: jj-revset                        # Alias of --insert-before
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Move the working-copy commit to the child revision
export extern "jj next" [
    offset?: string@none                       # How many revisions to move forward. Advances to the next child by default [default: 1]
    (
        --edit(-e)                             # Instead of creating a new working-copy commit on top of the target commit (like `jj new`), edit the target...
        | --no-edit(-n)                        # The inverse of `--edit`
    )?
    --conflict                                 # Jump to the next conflicted descendant
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Commands for working with the operation log
export extern "jj operation" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Abandon operation history
export extern "jj operation abandon" [
    operation: string@jj-operations            # The operation or operation range to abandon
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Compare changes to the repository between two operations
@at-most-one [--operation --from]
@at-most-one [--operation --to]
export extern "jj operation diff" [
    --operation: string@jj-operations          # Show repository changes in this operation, compared to its parent [alias: --op]
    --from(-f): string@jj-operations           # Show repository changes from this operation
    --to(-t): string@jj-operations             # Show repository changes to this operation
    --no-graph(-G)                             # Show a flat list of modified changes instead of a graph
    --patch(-p)                                # Show patch of modifications to changes
    --help(-h)                                 # Print help
    (
        --summary(-s)                          # For each path, show only whether it was modified, added, or deleted
        | --stat                               # Show a histogram of the changes
        | --types                              # For each path, show only its type before and after
        | --name-only                          # For each path, show only its path
    )?
    (
        --git                                  # Show a Git-format diff
        | --color-words                        # Show a word-level diff with changes indicated only by color
    )?
    --tool: string@none                        # Generate diff by external command
    --context: string@none                     # Number of lines of context to show
    (
        --ignore-all-space                     # Ignore whitespace when comparing lines
        | --ignore-space-change                # Ignore changes in amount of whitespace when comparing lines
    )?
    --show-changes-in: string@none             # Show only changed revisions matching the given revset expression
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Make an operation part of the operation log
export extern "jj operation integrate" [
    operation: string@jj-operations            # The operation to integrate
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show the operation log
export extern "jj operation log" [
    --limit(-n): string@none                   # Limit number of operations to show
    --reversed                                 # Show operations in the opposite order (older operations first)
    --no-graph(-G)                             # Show a flat list of operations instead of a graph
    --template(-T): string@none                # Render each operation using the given template
    --op-diff(-d)                              # Show changes to the repository at each operation
    --patch(-p)                                # Show patch of modifications to changes (implies --op-diff)
    --help(-h)                                 # Print help
    (
        --summary(-s)                          # For each path, show only whether it was modified, added, or deleted
        | --stat                               # Show a histogram of the changes
        | --types                              # For each path, show only its type before and after
        | --name-only                          # For each path, show only its path
    )?
    (
        --git                                  # Show a Git-format diff
        | --color-words                        # Show a word-level diff with changes indicated only by color
    )?
    --tool: string@none                        # Generate diff by external command
    --context: string@none                     # Number of lines of context to show
    (
        --ignore-all-space                     # Ignore whitespace when comparing lines
        | --ignore-space-change                # Ignore changes in amount of whitespace when comparing lines
    )?
    --show-changes-in: string@none             # Show only changed revisions matching the given revset expression
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Create a new operation that restores the repo to an earlier state
export extern "jj operation restore" [
    operation: string@jj-operations            # The operation to restore to
    --what: string@[repo remote-tracking]      # What portions of the local state to restore (can be repeated) [default: repo remote-tracking]
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Create a new operation that reverts an earlier operation
export extern "jj operation revert" [
    operation?: string@jj-operations           # The operation to revert [default: @]
    --what: string@[repo remote-tracking]      # What portions of the local state to restore (can be repeated) [default: repo remote-tracking]
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show changes to the repository in an operation
@at-most-one [--patch --no-op-diff]
@at-most-one [--no-op-diff --summary --stat --types --name-only]
@at-most-one [--no-op-diff --git --color-words]
@at-most-one [--no-op-diff --tool]
@at-most-one [--no-op-diff --ignore-all-space --ignore-space-change]
export extern "jj operation show" [
    operation?: string@jj-operations           # Show repository changes in this operation, compared to its parent(s) [default: @]
    --no-graph(-G)                             # Show a flat list of modified changes instead of a graph
    --template(-T): string@none                # Render the operation using the given template
    --patch(-p)                                # Show patch of modifications to changes
    --no-op-diff                               # Do not show operation diff
    --help(-h)                                 # Print help
    --summary(-s)                              # For each path, show only whether it was modified, added, or deleted
    --stat                                     # Show a histogram of the changes
    --types                                    # For each path, show only its type before and after
    --name-only                                # For each path, show only its path
    --git                                      # Show a Git-format diff
    --color-words                              # Show a word-level diff with changes indicated only by color
    --tool: string@none                        # Generate diff by external command
    --context: string@none                     # Number of lines of context to show
    --ignore-all-space                         # Ignore whitespace when comparing lines
    --ignore-space-change                      # Ignore changes in amount of whitespace when comparing lines
    --show-changes-in: string@none             # Show only changed revisions matching the given revset expression
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Parallelize revisions by making them siblings
export extern "jj parallelize" [
    ...revsets: [jj-revset]                    # The revisions to parallelize [aliases: -r]
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Change the working copy revision relative to the parent revision
export extern "jj prev" [
    offset?: string@none                       # How many revisions to move backward. Moves to the parent by default [default: 1]
    (
        --edit(-e)                             # Edit the parent directly, instead of moving the working-copy commit
        | --no-edit(-n)                        # The inverse of `--edit`
    )?
    --conflict                                 # Jump to the previous conflicted ancestor
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Move revisions to different parent(s)
@at-most-one [--onto --insert-after]
@at-most-one [--onto --insert-before]
@at-most-one [--destination --insert-after]
@at-most-one [--destination --insert-before]
export extern "jj rebase" [
    (
        --branch(-b): jj-revset                # Rebase the whole branch relative to destination's ancestors (can be repeated)
        | --source(-s): jj-revset              # Rebase specified revision(s) together with their trees of descendants (can be repeated)
        | --revision(-r): jj-revset            # Rebase the given revisions, rebasing descendants onto this revision's parent(s)
    )?
    --revisions: jj-revset                     # Alias of --revision
    --onto(-o): jj-revset                      # The revision(s) to rebase onto (can be repeated to create a merge commit) [aliases: -d, --destination]
    --destination(-d): jj-revset               # Alias of --onto
    --insert-after(-A): jj-revset              # The revision(s) to insert after (can be repeated to create a merge commit) [alias: --after]
    --after: jj-revset                         # Alias of --insert-after
    --insert-before(-B): jj-revset             # The revision(s) to insert before (can be repeated to create a merge commit) [alias: --before]
    --before: jj-revset                        # Alias of --insert-before
    --skip-emptied                             # If true, when rebasing would produce an empty commit, the commit is abandoned. It will not be abandoned if...
    --keep-divergent                           # Keep divergent commits while rebasing
    --simplify-parents                         # Simplify parents of rebased commits, like `jj simplify-parents`, while rebasing them. Any parents that are...
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Redo the most recently undone operation
export extern "jj redo" [
    --allow-cross-workspace                    # Allow redoing an undo-operation that was performed in another workspace
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Resolve conflicted files with an external merge tool
export extern "jj resolve" [
    ...filesets: string@jj-files               # Only resolve conflicts in these paths. You can use the `--list` argument to find paths to use here
    --revision(-r): jj-revset                  # [default: @]
    (
        --list(-l)                             # Instead of resolving conflicts, list all the conflicts
        | --tool: string@none                  # Specify 3-way merge tool to be used
    )?
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Restore paths from another revision
@at-most-one [--from --changes-in]
@at-most-one [--into --changes-in]
export extern "jj restore" [
    ...filesets: string@jj-changed-files       # Restore only these paths (instead of all paths)
    --from(-f): jj-revset                      # Revision to restore from (source)
    --into(-t): jj-revset                      # Revision to restore into (destination) [alias: --to]
    --to: jj-revset                            # Alias of --into
    --changes-in(-c): jj-revset                # Undo the changes in a revision as compared to the merge of its parents
    --interactive(-i)                          # Interactively choose which parts to restore
    --tool: string@none                        # Specify diff editor to be used (implies --interactive)
    --restore-descendants                      # Preserve the content (not the diff) when rebasing descendants
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Apply the reverse of the given revision(s)
@at-most-one [--onto --insert-after]
@at-most-one [--onto --insert-before]
export extern "jj revert" [
    --revision(-r): jj-revset                  # The revision(s) to apply the reverse of
    --revisions: jj-revset                     # Alias of --revision
    --onto(-o): jj-revset                      # The revision(s) to apply the reverse changes on top of [aliases: -d, --destination]
    --insert-after(-A): jj-revset              # The revision(s) to insert the reverse changes after (can be repeated to create a merge commit) [alias: --after]
    --after: jj-revset                         # Alias of --insert-after
    --insert-before(-B): jj-revset             # The revision(s) to insert the reverse changes before (can be repeated to create a merge commit) [alias: --before]
    --before: jj-revset                        # Alias of --insert-before
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show the current workspace root directory (shortcut for `jj workspace root`)
export extern "jj root" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Run a command across a set of revisions.
export extern "jj run" [
    command: string@command                      # Command to run across all selected revisions
    ...command: string@command                   # The command to run, with its arguments
    --revision(-r): jj-revset                    # The revisions to change
    --revisions: jj-revset                       # Alias of --revision
    --jobs(-j): string@none                      # How many processes should run in parallel
    --root                                       # Run the command from the working-copy root in each commit instead of from the subdirectory `jj run` was inv...
    --clean                                      # Delete each working copy before running the command
    (
        --restore-descendants                    # Preserve the content (not the diff) when rebasing descendants
        | --ignore-changes                       # Run the command without rewriting any commits
    )?
    --passthrough                                # Pass through stdout and stderr directly to the terminal
    --ignore-errors                              # Continue with remaining revisions when a command's exit code indicates failure
    --sparse-patterns: string@[copy full empty]  # How to handle sparse patterns when running the command. This is controlled per `jj run` invocation [default...
    --help(-h)                                   # Print help
    --repository(-R): directory                  # Path to repository to operate on
    --ignore-working-copy                        # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                     # Run the command as usual but don't integrate any operations
    --ignore-immutable                           # Allow rewriting immutable commits
    --at-operation: string@jj-operations         # Operation to load the repo at [alias: --at-op]
    --debug                                      # Enable debug logging
    --color: string@[always never debug auto]    # When to colorize output
    --quiet                                      # Silence non-primary command output
    --no-pager                                   # Disable the pager
    --config: string@none                        # Additional configuration options (can be repeated)
    --config-file: path                          # Additional configuration files (can be repeated)
]

# Show revision metadata and diff
@at-most-one [--summary --stat --types --name-only --no-patch]
@at-most-one [--git --color-words --no-patch]
@at-most-one [--tool --no-patch]
@at-most-one [--ignore-all-space --ignore-space-change --no-patch]
export extern "jj show" [
    ...revsets: [jj-revset]                    # Show changes in these revisions, compared to their parent(s) [default: @] [aliases: -r]
    --reversed                                 # Show revisions in the opposite order (older revisions first)
    --template(-T): string@none                # Render each revision using the given template
    --help(-h)                                 # Print help
    --summary(-s)                              # For each path, show only whether it was modified, added, or deleted
    --stat                                     # Show a histogram of the changes
    --types                                    # For each path, show only its type before and after
    --name-only                                # For each path, show only its path
    --git                                      # Show a Git-format diff
    --color-words                              # Show a word-level diff with changes indicated only by color
    --tool: string@none                        # Generate diff by external command
    --context: string@none                     # Number of lines of context to show
    --ignore-all-space(-w)                     # Ignore whitespace when comparing lines
    --ignore-space-change(-b)                  # Ignore changes in amount of whitespace when comparing lines
    --no-patch                                 # Do not show the patch
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Cryptographically sign a revision
export extern "jj sign" [
    --revision(-r): jj-revset                  # What revision(s) to sign
    --revisions: jj-revset                     # Alias of --revision
    --key: path                                # The key used for signing
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Simplify parent edges for the specified revision(s)
export extern "jj simplify-parents" [
    --source(-s): jj-revset                    # Simplify specified revision(s) together with their trees of descendants (can be repeated)
    --revision(-r): jj-revset                  # Simplify specified revision(s) (can be repeated)
    --revisions: jj-revset                     # Alias of --revision
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Manage which paths from the working-copy commit are present in the working copy
export extern "jj sparse" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Start an editor to update the patterns that are present in the working copy
export extern "jj sparse edit" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# List the patterns that are currently present in the working copy
export extern "jj sparse list" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Reset the patterns to include all files in the working copy
export extern "jj sparse reset" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Update the patterns that are present in the working copy
export extern "jj sparse set" [
    --add: string@none                         # Patterns to add to the working copy
    (
        --remove: string@none                  # Patterns to remove from the working copy
        | --clear                              # Include no files in the working copy (combine with --add)
    )?
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Split a revision in two
@at-most-one [--onto --insert-after --parallel]
@at-most-one [--onto --insert-before --parallel]
export extern "jj split" [
    ...filesets: string@jj-changed-files       # Files matching any of these filesets are put in the selected changes
    --interactive(-i)                          # Interactively choose which parts to split
    --tool: string@none                        # Specify diff editor to be used (implies --interactive)
    --revision(-r): jj-revset                  # The revision to split [default: @]
    --onto(-o): jj-revset                      # The revision(s) to rebase the selected changes onto (can be repeated to create a merge commit) [aliases: -d...
    --insert-after(-A): jj-revset              # The revision(s) to insert after (can be repeated to create a merge commit) [alias: --after]
    --after: jj-revset                         # Alias of --insert-after
    --insert-before(-B): jj-revset             # The revision(s) to insert before (can be repeated to create a merge commit) [alias: --before]
    --before: jj-revset                        # Alias of --insert-before
    --message(-m): string@none                 # The change description to use for the selected changes (don't open editor)
    --editor                                   # Open an editor to edit the change description(s)
    --parallel(-p)                             # Split the revision into two parallel revisions instead of a parent and child
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Move changes from a revision into another revision
@at-most-one [--revision --from]
@at-most-one [--revision --into --onto --insert-after]
@at-most-one [--revision --into --onto --insert-before]
export extern "jj squash" [
    ...filesets: string@jj-changed-files       # Move only changes to these paths (instead of all paths)
    --revision(-r): jj-revset                  # Revision to squash into its parent (default: @). Incompatible with the experimental `-o`/`-A`/`-B` options
    --from(-f): jj-revset                      # Revision(s) to squash from (default: @)
    --into(-t): jj-revset                      # Revision to squash into (default: @) [alias: --to]
    --to: jj-revset                            # Alias of --into
    --onto(-o): jj-revset                      # (Experimental) The revision(s) to use as parent for the new commit (can be repeated to create a merge commit) [aliases: -d, --destination]
    --insert-after(-A): jj-revset              # (Experimental) The revision(s) to insert the new commit after (can be repeated to create a merge commit) [alias: --after]
    --after: jj-revset                         # Alias of --insert-after
    --insert-before(-B): jj-revset             # (Experimental) The revision(s) to insert the new commit before (can be repeated to create a merge commit) [alias: --before]
    --before: jj-revset                        # Alias of --insert-before
    (
        --message(-m): string@none             # The description to use for squashed revision (don't open editor)
        | --use-destination-message(-u)        # Use the description of the destination revision and discard the description(s) of the source revision(s)
    )?
    --editor                                   # Open an editor to edit the change description
    --interactive(-i)                          # Interactively choose which parts to squash
    --tool: string@none                        # Specify diff editor to be used (implies --interactive)
    --keep-emptied(-k)                         # The source revision will not be abandoned
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show high-level repo status [default alias: st]
@alias [st]
export extern "jj status" [
    ...filesets: string@jj-changed-files       # Restrict the status display to these paths
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Manage tags
export extern "jj tag" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Delete existing tags
export extern "jj tag delete" [
    ...names: string@jj-tags                   # Tag names to delete
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# List tags and their targets
@at-most-one [--all-remotes --remote]
@at-most-one [--all-remotes --tracked]
@at-most-one [--all-remotes --conflicted]
export extern "jj tag list" [
    ...names: string@jj-tags                   # Show tags whose local name matches
    --all-remotes(-a)                          # Show all tracked and untracked remote tags including the ones whose targets are synchronized with the local...
    --remote: string@jj-remotes                # Show all tracked and untracked remote tags belonging to this remote
    --tracked(-t)                              # Show tracked remote tags only
    --conflicted(-c)                           # Show conflicted tags only
    --revision(-r): jj-revset                  # Show tags whose local targets are in the given revisions
    --revisions: jj-revset                     # Alias of --revision
    --template(-T): string@none                # Render each tag using the given template
    --sort: string@[name name- author-name author-name- author-email author-email- author-date author-date- committer-name committer-name- committer-email committer-email- committer-date committer-date-]  # Sort tags based on the given key (or multiple keys)
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Create or update tags
export extern "jj tag set" [
    ...names: string@jj-tags                   # Tag names to create or update
    --revision(-r): jj-revset                  # Target revision to point to [default: @] [alias: --to]
    --to: jj-revset                            # Alias of --revision
    --allow-move                               # Allow moving existing tags
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Start tracking given remote tags
export extern "jj tag track" [
    ...tag: string@jj-tags                     # Tag name patterns or remote tag symbols to track
    --remote: string@jj-remotes                # Remote names to track
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Stop tracking given remote tags
export extern "jj tag untrack" [
    ...tag: string@jj-tags                     # Tag name patterns or remote tag symbols to untrack
    --remote: string@jj-remotes                # Remote names to untrack
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Undo the last operation
export extern "jj undo" [
    --allow-cross-workspace                    # Allow undoing an operation that was performed in another workspace
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Drop a cryptographic signature
export extern "jj unsign" [
    --revision(-r): jj-revset                  # What revision(s) to unsign
    --revisions: jj-revset                     # Alias of --revision
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Infrequently used commands such as for generating shell completions
export extern "jj util" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Commands relating to the backend used in the current repo
export extern "jj util backend" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Print the name of the backend used in the current repo
export extern "jj util backend name" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Print a command-line-completion script
export extern "jj util completion" [
    shell: string@[bash elvish fish nushell power-shell zsh]  # The shell
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Print the JSON schema for the jj TOML config format
export extern "jj util config-schema" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Compare two files on disk
export extern "jj util diff" [
    path1: path                                # First path to compare
    path2: path                                # Second path to compare
    --help(-h)                                 # Print help
    (
        --git                                  # Show a Git-format diff
        | --color-words                        # Show a word-level diff with changes indicated only by color
    )?
    --tool: string@none                        # Generate diff by external command
    --context: string@none                     # Number of lines of context to show
    (
        --ignore-all-space(-w)                 # Ignore whitespace when comparing lines
        | --ignore-space-change(-b)            # Ignore changes in amount of whitespace when comparing lines
    )?
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Execute an external command via jj
export extern "jj util exec" [
    command: string@command                    # External command to execute
    ...command: string@command                 # The command to run, with its arguments
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Run backend-dependent garbage collection
export extern "jj util gc" [
    --expire: string@none                      # Time threshold
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Install Jujutsu's manpages to the provided path
export extern "jj util install-man-pages" [
    path: directory                            # The path where manpages will installed. An example path might be `/usr/share/man`. The provided path will b...
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Print the CLI help for all subcommands in Markdown
export extern "jj util markdown-help" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Snapshot the working copy if needed
export extern "jj util snapshot" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Display version information
export extern "jj version" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Commands for working with workspaces
export extern "jj workspace" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Add a workspace
export extern "jj workspace add" [
    destination: directory                       # Where to create the new workspace
    --name: string@none                          # A name for the workspace
    --revision(-r): jj-revset                    # A list of parent revisions for the working-copy commit of the newly created workspace. You may specify noth...
    --revisions: jj-revset                       # Alias of --revision
    --message(-m): string@none                   # The change description to use
    (
        --colocate                               # Create a corresponding Git worktree for this workspace
        | --no-colocate                          # Do not create a Git worktree for this workspace
    )?
    --sparse-patterns: string@[copy full empty]  # How to handle sparse patterns when creating a new workspace [default: copy]
    --help(-h)                                   # Print help
    --repository(-R): directory                  # Path to repository to operate on
    --ignore-working-copy                        # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                     # Run the command as usual but don't integrate any operations
    --ignore-immutable                           # Allow rewriting immutable commits
    --at-operation: string@jj-operations         # Operation to load the repo at [alias: --at-op]
    --debug                                      # Enable debug logging
    --color: string@[always never debug auto]    # When to colorize output
    --quiet                                      # Silence non-primary command output
    --no-pager                                   # Disable the pager
    --config: string@none                        # Additional configuration options (can be repeated)
    --config-file: path                          # Additional configuration files (can be repeated)
]

# Stop tracking a workspace's working-copy commit in the repo
export extern "jj workspace forget" [
    ...workspaces: string@jj-workspaces        # Names of the workspaces to forget. By default, forgets only the current workspace
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# List workspaces
export extern "jj workspace list" [
    --template(-T): string@none                # Render each workspace using the given template
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Remove a workspace and its working-copy files from disk
export extern "jj workspace remove" [
    ...workspaces: string@jj-workspaces        # Names of the workspaces to remove
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Renames the current workspace
export extern "jj workspace rename" [
    new-workspace-name: string@none            # The name of the workspace to update to
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Show the workspace root directory
export extern "jj workspace root" [
    --name: string@jj-workspaces               # Name of the workspace (defaults to current)
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Update a workspace that has become stale
export extern "jj workspace update-stale" [
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]

# Print this message or the help of the given subcommand(s)
export extern "jj help" [
    ...command: string@jj-commands             # Print help for the subcommand(s)
    --keyword(-k): string@[bookmarks config filesets glossary revsets templates tutorial]  # Show help for keywords instead of commands
    --help(-h)                                 # Print help
    --repository(-R): directory                # Path to repository to operate on
    --ignore-working-copy                      # Don't snapshot the working copy, and don't update it
    --no-integrate-operation                   # Run the command as usual but don't integrate any operations
    --ignore-immutable                         # Allow rewriting immutable commits
    --at-operation: string@jj-operations       # Operation to load the repo at [alias: --at-op]
    --debug                                    # Enable debug logging
    --color: string@[always never debug auto]  # When to colorize output
    --quiet                                    # Silence non-primary command output
    --no-pager                                 # Disable the pager
    --config: string@none                      # Additional configuration options (can be repeated)
    --config-file: path                        # Additional configuration files (can be repeated)
]
