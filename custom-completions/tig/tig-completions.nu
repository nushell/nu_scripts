# Completions for tig (text-mode interface for Git), in the completion language.
# Load with `use custom-completions/tig/tig-completions.nu *`.

const TIG_PRETTY = {
    raw: "Read or format raw git log output"
    oneline: "Single line per commit (<sha1> <title>)"
    short: "Commit, author, and title"
    medium: "Commit, author, date, and full message"
    full: "Commit, author, committer, and message"
    fuller: "Commit, author/date, committer/date, and message"
    reference: "Abbreviated hash, title, and date"
    email: "Email patch header format"
    mboxrd: "Quoted mboxrd email format"
}

const TIG_WORD_DIFF = {
    color: "Highlight changed words using ANSI color"
    plain: "Wrap word changes in [-removed-]{+added+}"
    porcelain: "Line-oriented porcelain word-diff format"
    none: "Disable word diff"
}

const TIG_NO_WALK = {
    sorted: "Show given commits sorted chronologically"
    unsorted: "Show given commits in command-line order"
}

const TIG_SUBMODULE = {
    short: "Show previous and new submodule commit names"
    log: "List commits added/removed in submodules"
    diff: "Show inline diff of submodule contents"
}

def --wrapped tig-git-out [...args: string]: nothing -> string {
    let res = try {
        with-env {GIT_TERMINAL_PROMPT: '0'} {
            '' | ^git --no-optional-locks ...$args | complete
        }
    } catch { return '' }
    if $res.exit_code == 0 { $res.stdout } else { '' }
}

# Git branches, tags, remotes, and HEADs for revision arguments; follows `tig -C <dir>`.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def tig-refs []: nothing -> table<name: string, kind: string, description: string> {
    let rows = tig-git-out for-each-ref --sort=-committerdate '--format=%(refname)%09%(refname:short)%09%(HEAD)%09%(contents:subject)' refs/heads refs/remotes refs/tags
        | lines
        | where $it != ''
        | split column "\t" full name head subject
        | where {|r| not (($r.full | str starts-with 'refs/remotes/') and ($r.full | str ends-with '/HEAD')) }
        | each {|r|
            let kind = if ($r.full | str starts-with 'refs/heads/') {
                'branch'
            } else if ($r.full | str starts-with 'refs/tags/') {
                'tag'
            } else {
                'remote'
            }
            let mark = if $r.head == '*' { '* ' } else { '' }
            {name: $r.name, kind: $kind, description: $"($mark)($kind): ($r.subject)"}
        }
    if ($rows | is-empty) and (tig-git-out rev-parse --git-dir | is-empty) {
        return []
    }
    [{name: "HEAD", kind: "head", description: "head: currently checked out commit"}]
    | append $rows
    | uniq-by name
}

# Git reflog entries (`HEAD@{0}`, ...) plus refs for `tig reflog`.
@refresh 1min --watch [.git/logs .git/HEAD .git/refs]
def tig-reflogs []: nothing -> table<name: string, description: string> {
    let logs = tig-git-out reflog --max-count=100 '--format=%gd%x09%gs'
        | lines
        | where $it != ''
        | split column "\t" name description
    $logs | append (tig-refs | select name description) | uniq-by name
}

# Single Git revision with optional `~N` / `^N` ancestor suffixes.
type tig-rev = [rev: string@tig-refs.name (("~" | "^") (steps: int)?)*]

# Git revision or range (`main`, `^v1.0`, `v1.0..main`, `main...topic`).
type tig-range = [("^")? (tig-rev)? ((".." | "...") (tig-rev)?)?]

# Revision range or working-tree file path before `--`.
type tig-rev-or-path = [tig-range | path]

# `tig show` object specification: `rev`, `rev:path`, range, or file path.
type tig-object-or-path = [
    tig-rev ":" file: path
    | tig-range
    | path
]

# `git blame -L <start>,<end>` line range (`10,20` or `10,+5`).
type tig-blame-lines = [start: int ("," ("+" | "-")? end: int)?]

#Tig startup and global flags shared across views.
type tig-view-flags = (
    "+<line>": int # Select line <line> in the first opened view
    --version(-v) # Show version and exit
    --help(-h) # Show help message and exit
)

# Git revision-limiting and commit-ordering flags forwarded by tig.
type tig-rev-flags = (
    "-<count>": int # Limit number of commits displayed
    --max-count(-n): int # Limit number of commits displayed
    --skip: int # Skip N commits before starting output
    --stdin # Read git commit IDs from stdin
    --pretty: string@$TIG_PRETTY # Commit log format (e.g. --pretty=raw for stdin)
    --all # Include all refs under refs/
    --branches[=]: string # Include all branches (or matching pattern)
    --tags[=]: string # Include all tags (or matching pattern)
    --remotes[=]: string # Include all remote-tracking branches
    --glob: string # Include refs matching shell glob
    --exclude: string # Exclude refs matching glob from next --all/--branches
    --reflog # Include all objects mentioned by reflogs
    --not # Invert sense of following revision arguments
    --no-walk[=]: string@$TIG_NO_WALK # Only show given commits without traversing ancestors
    --walk-reflogs(-g) # Walk reflog entries instead of commit ancestry
    --topo-order # Sort commits in topological order
    --date-order # Sort commits by commit timestamp order
    --author-date-order # Sort commits by author timestamp order
    --reverse # Output commits in reverse order
    --merges # Print only merge commits
    --no-merges # Do not print commits with more than one parent
    --min-parents: int # Show only commits with at least N parents
    --max-parents: int # Show only commits with at most N parents
    --no-min-parents # Reset minimum parent count limit
    --no-max-parents # Reset maximum parent count limit
    --first-parent # Follow only the first parent on merge commits
    --ancestry-path # Only display commits directly on ancestry chain
    --after: string # Show commits more recent than given date
    --since: string # Show commits more recent than given date
    --before: string # Show commits older than given date
    --until: string # Show commits older than given date
    --max-age: int # Maximum age of commits to output
    --author: string # Limit commits to author matching pattern
    --committer: string # Limit commits to committer matching pattern
    --grep: string # Limit commits to messages matching pattern
    --grep-reflog: string # Limit commits to reflog entries matching pattern
    --all-match # Require all --grep/--author patterns to match
    --invert-grep # Limit commits to messages not matching --grep
    --regexp-ignore-case(-i) # Case-insensitive regex matching
    --basic-regexp # Match commit patterns as basic regular expressions
    --extended-regexp(-E) # Match commit patterns as extended regular expressions
    --fixed-strings(-F) # Match commit patterns as fixed strings
    --perl-regexp(-P) # Match commit patterns as Perl-compatible regexes
    --follow # Continue listing file history beyond renames
    --full-history # Do not prune history merges simplifying paths
    --dense # Only show selected commits plus simplifying merges
    --sparse # Show all commits in simplified history
    --simplify-merges # Remove needless merges from full-history
    --simplify-by-decoration # Show only commits referenced by branch or tag
    --remove-empty # Stop when given path disappears from tree
    --boundary # Output excluded boundary commits
    --left-only # List commits only on left side of symmetric diff
    --right-only # List commits only on right side of symmetric diff
    --cherry # Synonym for --right-only --cherry-mark --no-merges
    --cherry-mark # Mark equivalent commits with = and inequivalent with +
    --cherry-pick # Omit commits introducing same change on other side
    --merge # Show commits touching unmerged files around merge
    --[no-]use-mailmap # Map author/committer names using .mailmap
    --[no-]notes # Show or hide commit notes
)

# Git diff and pickaxe flags forwarded by tig.
type tig-diff-flags = (
    --patch(-p) # Generate patch output
    --no-patch(-s) # Suppress diff output
    --stat # Generate diffstat summary
    --unified(-U): int # Generate diffs with N lines of context
    -U<lines>: int # Glued context line count (e.g. -U5)
    --word-diff[=]: string@$TIG_WORD_DIFF # Highlight word-level changes in diffs
    --submodule[=]: string@$TIG_SUBMODULE # How differences in submodules are shown
    --ignore-all-space(-w) # Ignore all whitespace when comparing lines
    --ignore-space-change(-b) # Ignore changes in amount of whitespace
    --ignore-space-at-eol # Ignore whitespace changes at end of line
    --no-prefix # Do not show any source or destination prefix
    --pickaxe-all # Show entire changeset when -S or -G matches
    --pickaxe-regex # Treat -S string as an extended POSIX regex
    -S<text>: string # Look for differences changing occurrences of text
    -G<regex>: string # Look for differences whose patch text matches regex
)

# Ncurses text-mode interface for Git (`tig`).
@example "Show the history of a specific branch" "tig <branch>"
@example "Show the history of specific files or directories" "tig <path1> <path2>"
@example "Show the difference between two references (such as branches or tags)" "tig <base_ref>..<compared_ref>"
@example "Display commits from all branches and stashes" "tig --all"
export extern tig [
    -C: directory@cwd # Run as if tig was started in <directory>
    ...tig-view-flags
    ...tig-rev-flags
    ...tig-diff-flags
    ...revisions: tig-rev-or-path # Revisions, ranges, or paths to inspect
    --
    ...paths: path # Limit history and diffs to these paths
]

# Start tig in log view displaying git-log output.
export extern "tig log" [
    ...tig-view-flags
    ...tig-rev-flags
    ...tig-diff-flags
    ...revisions: tig-rev-or-path # Revisions, ranges, or paths to display
    --
    ...paths: path # Limit log output to these paths
]

# Open tig diff view using git-show options and objects.
export extern "tig show" [
    ...tig-view-flags
    ...tig-rev-flags
    ...tig-diff-flags
    ...objects: tig-object-or-path # Commits, rev:path objects, ranges, or files
    --
    ...paths: path # Limit diff view to these paths
]

# Start tig in reflog view.
export extern "tig reflog" [
    ...tig-view-flags
    ...tig-rev-flags
    ...references: string@tig-reflogs.name # Ref or reflog entry to inspect
]

# Annotate file lines by commit in tig blame view (with optional revision).
@example "Browse `git blame` interactively (press `<,>` to jump to parent)" "tig blame <path_to_file>"
export extern "tig blame" [
    ...tig-view-flags
    -C* # Detect lines moved or copied from other files
    -M* # Detect lines moved or copied within a file
    -L*: tig-blame-lines # Annotate only the given line range (start,end)
    --ignore-all-space(-w) # Ignore whitespace when comparing parent's version
    -b # Show blank SHA-1 for boundary commits
    --root # Do not treat root commits as boundaries
    --reverse # Walk history forward instead of backward
    --first-parent # Follow only the first parent commit upon seeing merge
    --show-stats # Include additional statistics at end of blame
    --show-name(-f) # Show filename in the original commit
    --show-number(-n) # Show line number in the original commit
    --show-email(-e) # Show author email instead of author name
    -l # Show long rev SHA-1
    -t # Show raw timestamp
    -s # Suppress author name and timestamp
    -p # Porcelain format
    --abbrev[=]: int # Use N digits to display object hashes
    --ignore-rev*: string@tig-refs.name # Ignore changes made by the revision
    --ignore-revs-file: path # Ignore revisions listed in file
    rev?: tig-rev # Optional starting revision
    file?: path # File to annotate with git blame
    --
    file_after_sep?: path # File to annotate after `--` separator
]

# Open tig grep view searching tracked or working-tree files.
export extern "tig grep" [
    ...tig-view-flags
    --cached # Search blobs registered in the index
    --no-index # Search files in current directory unmanaged by Git
    --untracked # Search untracked files in addition to tracked files
    --exclude-standard # Respect standard .gitignore exclusions with --untracked
    --recurse-submodules # Recursively search active submodules
    --ignore-case(-i) # Ignore case differences between pattern and files
    --word-regexp(-w) # Match pattern only at word boundaries
    --invert-match # Select non-matching lines
    --full-name # Force paths to be output relative to project top
    --extended-regexp(-E) # Use POSIX extended regular expressions
    --basic-regexp(-G) # Use POSIX basic regular expressions
    --fixed-strings(-F) # Interpret pattern as fixed string
    --perl-regexp(-P) # Use Perl-compatible regular expressions
    --line-number(-n) # Prefix line number to matching lines
    --files-with-matches(-l) # Show only filenames containing matches
    --files-without-match(-L) # Show only filenames without matches
    --count(-c) # Show number of matching lines per file
    --show-function(-p) # Show preceding function name line for each match
    --function-context(-W) # Show whole surrounding function of each match
    -C: int # Show N context lines before and after match
    -A: int # Show N trailing context lines after match
    -B: int # Show N leading context lines before match
    --threads: int # Number of grep worker threads
    --max-depth: int # Max directory depth to descend (-1 unlimited)
    -e*: string # Pattern to match (repeatable for boolean expressions)
    --and # Combine patterns with logical AND
    --or # Combine patterns with logical OR
    --not # Negate following grep pattern expression
    --all-match # Require multiple patterns to match within same file
    pattern?: string # Search pattern
    --
    ...paths: path # Paths or pathspecs to search
]

# Start tig in refs view showing branches, remotes, and tags.
export extern "tig refs" [
    ...tig-view-flags
    (
        --all # Show all references
        | --branches[=]: string # Limit display to branches
        | --remotes[=]: string # Limit display to remote-tracking branches
        | --tags[=]: string # Limit display to tags
    )*
]

# Start tig in stash view.
export extern "tig stash" [
    ...tig-view-flags
    "-<count>": int # Limit number of stashes displayed
    --max-count(-n): int # Limit number of stashes displayed
    --skip: int # Skip N stashes before starting output
    --after: string # Show stashes more recent than date
    --since: string # Show stashes more recent than date
    --before: string # Show stashes older than date
    --until: string # Show stashes older than date
    --grep: string # Limit stashes to messages matching pattern
]

# Start tig in working-tree and staging status view.
export extern "tig status" [
    ...tig-view-flags
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
