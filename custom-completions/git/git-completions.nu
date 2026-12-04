# Completions for git (2.56), in the completion language.
#
# Every route is an `export extern` spelled the way git spells it; the sources below are
# providers that read git's machine-readable output (`for-each-ref --format`, `status
# --porcelain=2 -z`, `log --format`, `config list -z`) into tables, so the menu shows each
# value beside its description. All of them:
# - follow `git -C <dir>` (the root's `-C: directory@cwd` runs them there) and take the root's
#   `--git-dir` / `--work-tree` as parameters bound by name, so `git --git-dir=x log ⌶` reads x;
# - say when their rows go stale with `@refresh` (refs: when `.git/HEAD`, `.git/refs` or
#   `.git/packed-refs` change; status: when `.git/index` changes, or after a few seconds);
# - are quiet: git's stderr is captured and a failure (outside a repository, say) is no rows.
#
# Git aliases (`git config alias.co checkout`) complete like the command they stand for
# (`@expand git-aliases`); shell aliases (`!...`) are read, never run.
#
# `git-branches`, `git-remotes`, `git-tags`, `git-stashes` and `git-worktrees` are user-facing
# commands that return the repository's state as tables (`git-branches | where name == ⌶`).
#
# Load with `use git-completions.nu *`.

# --- Running git ----------------------------------------------------------------------------------

# Run git and return its output; fails, without writing git's error over the prompt, when git
# does (outside a repository, for one). Stdin is empty so nothing waits on it.
def --wrapped git-run [...args: string]: nothing -> string {
    let result = '' | ^git ...$args | complete
    if $result.exit_code != 0 { error make {msg: $"git ($args | first) failed"} }
    $result.stdout
}

# Run git for a provider, in the repository the command line names (`--git-dir`,
# `--work-tree`; `-C` is the directory the provider runs in): its output, or nothing when git
# fails. Never prompts, never takes a lock it can do without, never writes to the terminal.
def --wrapped git-out [git_dir: any, work_tree: any, ...args: string]: nothing -> string {
    let globals = (
        (if $git_dir != null { [--git-dir $git_dir] } else { [] })
        | append (if $work_tree != null { [--work-tree $work_tree] } else { [] })
    )
    let result = with-env {GIT_TERMINAL_PROMPT: '0'} { '' | ^git --no-optional-locks ...$globals ...$args | complete }
    if $result.exit_code == 0 { $result.stdout } else { '' }
}

# --- User-facing tables ---------------------------------------------------------------------------

# Local and remote branches, one row each: `name`, `kind` (local or remote), the abbreviated
# `commit` it points at, its `upstream` (empty for none), when it was last `updated`, and the
# `subject` of that commit. Reads only. `git-branches | where name == ` completes the names.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
@example "Names of the local branches" { git-branches | where kind == local | get name }
@example "Branches updated in the last week" { git-branches | where updated > ((date now) - 1wk) }
@example "Remote branches not updated for 30 days" { git-branches | where kind == remote and updated < ((date now) - 30day) | get name }
export def git-branches []: nothing -> table<name: string, kind: string, commit: string, upstream: string, updated: datetime, subject: string> {
    git-run for-each-ref --format '%(refname)%09%(refname:lstrip=2)%09%(objectname:short)%09%(upstream:short)%09%(committerdate:iso-strict)%09%(contents:subject)' refs/heads refs/remotes
    | lines
    | parse "{ref}\t{name}\t{commit}\t{upstream}\t{updated}\t{subject}"
    | where {|row| not ($row.ref | str starts-with 'refs/remotes/') or not ($row.ref | str ends-with '/HEAD') }
    | each {|row|
        {
            name: $row.name
            kind: (if ($row.ref | str starts-with 'refs/heads/') { 'local' } else { 'remote' })
            commit: $row.commit
            upstream: $row.upstream
            updated: ($row.updated | into datetime)
            subject: $row.subject
        }
    }
}

# The remotes, one row each: `name` and the fetch `url`. Reads only.
@refresh 1min --watch [.git/config]
@example "The URL of origin" { git-remotes | where name == origin | get url.0 }
@example "Names of the remotes" { git-remotes | get name }
export def git-remotes []: nothing -> table<name: string, url: string> {
    git-run remote --verbose
    | lines
    | parse --regex '^(?<name>\S+)\s+(?<url>.+) \((?<direction>fetch|push)\)$'
    | where direction == fetch
    | select name url
}

# The tags, one row each: `name`, the abbreviated `commit` they lead to, when they were
# `created` and the `subject` of the tag or commit. Newest first. Reads only.
@refresh 1min --watch [.git/refs .git/packed-refs]
@example "The five most recent tags" { git-tags | first 5 | get name }
@example "Tags older than a year" { git-tags | where created < ((date now) - 365day) | get name }
export def git-tags []: nothing -> table<name: string, commit: string, created: datetime, subject: string> {
    git-run for-each-ref --sort=-creatordate --format '%(refname:lstrip=2)%09%(if)%(*objectname)%(then)%(*objectname:short)%(else)%(objectname:short)%(end)%09%(creatordate:iso-strict)%09%(contents:subject)' refs/tags
    | lines
    | parse "{name}\t{commit}\t{created}\t{subject}"
    | update created { into datetime }
}

# The stash entries, newest first: `name` (`stash@{0}`), when it was `created` and its `message`.
# Reads only.
@refresh 1min --watch [.git/refs/stash .git/logs/refs/stash]
@example "Stashes older than a day" { git-stashes | where created < ((date now) - 1day) }
@example "Each stash with its message and date" { git-stashes | select name message created }
export def git-stashes []: nothing -> table<name: string, created: datetime, message: string> {
    git-run stash list '--format=%gd%x09%cI%x09%gs'
    | lines
    | parse "{name}\t{created}\t{message}"
    | update created { into datetime }
}

# The worktrees, one row each: `path`, the `commit` checked out and the `branch` (empty when
# detached). Reads only.
@refresh 1min --watch [.git/worktrees .git/HEAD]
@example "The worktree that has main checked out" { git-worktrees | where branch == main | get path.0 }
@example "Each worktree with its branch" { git-worktrees | select branch path }
export def git-worktrees []: nothing -> table<path: string, commit: string, branch: string> {
    git-run worktree list --porcelain
    | split row "\n\n"
    | where {|block| $block | is-not-empty }
    | each {|block|
        let fields = $block | lines | parse "{key} {value}" | transpose --header-row --as-record
        {
            path: ($fields.worktree? | default '')
            commit: ($fields.HEAD? | default '' | str substring ..<7)
            branch: ($fields.branch? | default '' | str replace 'refs/heads/' '')
        }
    }
}

# --- Revisions ------------------------------------------------------------------------------------

# Every ref a revision can name, one row each: its short `name`, its `kind` (`branch`, `remote`,
# `tag` or `head` for HEAD and the other pseudo-refs git has written) and a `description`: the
# subject of the commit, with the upstream a branch tracks. Local branches come first, the most
# recently committed first; `*` marks the branch checked out.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-refs [--git-dir: string, --work-tree: string]: nothing -> table<name: string, kind: string, description: string> {
    let refs = git-out $git_dir $work_tree for-each-ref --sort=-committerdate '--format=%(refname)%00%(refname:short)%00%(HEAD)%00%(upstream:short)%00%(contents:subject)' refs/heads refs/remotes refs/tags
        | lines
        | split column (char nul) ref name head upstream subject
        | where {|r| not ($r.ref starts-with 'refs/remotes/' and $r.ref ends-with '/HEAD') }
        | each {|r|
            let kind = if ($r.ref starts-with 'refs/heads/') { 'branch' } else if ($r.ref starts-with 'refs/tags/') { 'tag' } else { 'remote' }
            let tracks = if ($r.upstream | is-empty) { '' } else { $" [($r.upstream)]" }
            let current = if $r.head == '*' { '* ' } else { '' }
            {name: $r.name, kind: $kind, description: $"($current)($kind)($tracks): ($r.subject)"}
        }
    if ($refs | is-empty) and (git-out $git_dir $work_tree rev-parse --git-dir | is-empty) { return [] }
    let git_dir_path = git-out $git_dir $work_tree rev-parse --absolute-git-dir | str trim
    let pseudo = [
        [name description];
        [HEAD 'head: the commit checked out']
        [ORIG_HEAD 'head: before the last reset, rebase or merge']
        [FETCH_HEAD 'head: what the last fetch fetched']
        [MERGE_HEAD 'head: the commit being merged']
        [CHERRY_PICK_HEAD 'head: the commit being cherry-picked']
        [REBASE_HEAD 'head: the commit the rebase stopped at']
    ] | where {|p| $p.name == HEAD or ($git_dir_path | path join $p.name | path exists) } | insert kind head
    [
        ($refs | where kind == branch)
        ($pseudo | select name kind description)
        ($refs | where kind != branch)
    ] | flatten
}

# Refs, then the recent commits as abbreviated hashes (`kind` is `commit`), described by their
# subject and age: what commands that take one commit (cherry-pick, revert, fixup) offer.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-commits [--git-dir: string, --work-tree: string]: nothing -> table<name: string, kind: string, description: string> {
    let commits = git-out $git_dir $work_tree log --all --max-count=300 '--format=%h%x00%s (%ar, %an)'
        | lines
        | split column (char nul) name description
        | insert kind commit
        | select name kind description
    git-refs --git-dir=$git_dir --work-tree=$work_tree | append $commits
}

# Fully qualified refs (`refs/heads/main`), for plumbing: `ref`, `kind` (the part after
# `refs/`: heads, remotes, tags, notes, stash, ...) and the commit's subject.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-full-refs [--git-dir: string, --work-tree: string]: nothing -> table<ref: string, kind: string, description: string> {
    let refs = git-out $git_dir $work_tree for-each-ref '--format=%(refname)%00%(objectname:short) %(contents:subject)'
        | lines
        | split column (char nul) ref description
        | insert kind {|r| $r.ref | split row '/' | get -o 1 | default '' }
        | select ref kind description
    if ($refs | is-empty) { [] } else { [{ref: HEAD, kind: head, description: 'the commit checked out'}] | append $refs }
}

# One revision: a ref or commit, walked back by `~n` (first parents) or `^n` (the n-th parent).
type git-rev = [rev: string@git-refs.name (("~" | "^") (int)?)*]

# A revision or a range: `main`, `^main` (exclude), `main..topic`, `main...topic`, `..topic`.
type git-range = [("^")? (git-rev)? ((".." | "...") (git-rev)?)?]

# The reflog's entries, such as `HEAD@{2}`, described by what they record.
@refresh 1min --watch [.git/logs]
def git-reflog [--git-dir: string, --work-tree: string]: nothing -> table<entry: string, description: string> {
    git-out $git_dir $work_tree reflog --max-count=200 '--format=%gd%x00%gs'
    | lines
    | split column (char nul) entry description
}

# The stash entries (`stash@{0}`), described by their message and age.
@refresh 1min --watch [.git/refs/stash .git/logs/refs/stash]
def git-stash-list [--git-dir: string, --work-tree: string]: nothing -> table<stash: string, description: string> {
    git-out $git_dir $work_tree stash list '--format=%gd%x00%gs (%cr)'
    | lines
    | split column (char nul) stash description
}

# --- Remotes --------------------------------------------------------------------------------------

# The remotes, described by the URL they fetch from.
@refresh 1min --watch [.git/config]
def git-remote-list [--git-dir: string, --work-tree: string]: nothing -> table<remote: string, description: string> {
    git-out $git_dir $work_tree remote --verbose
    | lines
    | parse --regex '^(?<remote>\S+)\s+(?<description>.+) \((?:fetch|push)\)$'
    | uniq-by remote
}

# The branches of the remotes as the remote names them (`main` for `origin/main`), with the
# `remote` they belong to: a hole named `remote` on the same line narrows them to that remote
# (`git pull origin ⌶`), and so does the parameter of the same name.
@refresh 1min --watch [.git/refs/remotes .git/packed-refs .git/config]
def git-remote-branches [remote?: string, --git-dir: string, --work-tree: string]: nothing -> table<branch: string, remote: string, description: string> {
    let remotes = git-out $git_dir $work_tree remote | lines
    git-out $git_dir $work_tree for-each-ref '--format=%(refname:lstrip=2)%00%(contents:subject)' refs/remotes
    | lines
    | split column (char nul) ref subject
    | each {|r|
        # The longest remote name that prefixes the ref: remotes may contain slashes (`team/up`).
        let owner = $remotes | where {|name| $r.ref starts-with $"($name)/" } | sort-by { str length } | last
        if $owner == null { null } else {
            {branch: ($r.ref | str substring (($owner | str length) + 1)..), remote: $owner, description: $"($owner): ($r.subject)"}
        }
    }
    | compact
    | where branch != HEAD
    | where {|r| $remote == null or $r.remote == $remote }
}

# What `git push` sends: local branches and tags; with `--delete`, the branches of the remote
# named on the line (`git push --delete origin ⌶`).
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs .git/config]
def git-push-sources [remote?: string, --delete, --git-dir: string, --work-tree: string]: nothing -> table<name: string, description: string> {
    if $delete {
        git-remote-branches $remote --git-dir=$git_dir --work-tree=$work_tree | select branch description | rename name
    } else {
        git-refs --git-dir=$git_dir --work-tree=$work_tree | where kind in [branch tag head] | select name description
    }
}

# Where `git push` sends to: the branches of the remote named on the line.
@refresh 1min --watch [.git/refs/remotes .git/packed-refs .git/config]
def git-push-destinations [remote?: string, --git-dir: string, --work-tree: string]: nothing -> table<name: string, description: string> {
    git-remote-branches $remote --git-dir=$git_dir --work-tree=$work_tree | select branch description | rename name
}

# --- Working tree and index -----------------------------------------------------------------------

# The entries of `git status --porcelain=2 -z`, relative to the current directory: `path`, the
# index status `x` and work tree status `y` (`.` unchanged, `?` untracked, `U` unmerged), and a
# description in words. `-z` keeps the paths literal (no quoting, newlines intact).
def status-entries [git_dir: any, work_tree: any, --untracked]: nothing -> table<path: string, x: string, y: string, description: string> {
    let prefix = git-out $git_dir $work_tree rev-parse --show-prefix | str trim
    let up = $prefix | split row '/' | where $it != '' | each { '..' }
    let words = {M: modified, T: 'type changed', A: added, D: deleted, R: renamed, C: copied}
    git-out $git_dir $work_tree status (if $untracked { '-uall' } else { '-uno' }) --porcelain=2 -z
    | split row (char nul)
    | where $it != ''
    # A renamed or copied entry owns the next field: its original path.
    | generate {|entry, skip| if $skip { {next: false} } else { {out: $entry, next: ($entry starts-with '2 ')} } } false
    | each {|entry|
        let kind = $entry | str substring ..0
        let fields = $entry | split row --number ({'1': 9, '2': 10, u: 11, '?': 2, '!': 2} | get -o $kind | default 2) ' '
        let xy = if $kind in ['?' '!'] { $kind + $kind } else { $fields.1 }
        let x = $xy | str substring 0..0
        let y = $xy | str substring 1..1
        let full = $fields | last
        let path = if ($prefix | is-empty) { $full } else if ($full starts-with $prefix) { $full | str substring ($prefix | str length).. } else { $up | append $full | str join '/' }
        let description = if $kind == '?' { 'untracked' } else if $kind == 'u' { $"unmerged \(($xy)\)" } else {
            [
                (if $x != '.' { $"staged: ($words | get -o $x | default $x)" })
                (if $y != '.' { $words | get -o $y | default $y })
            ] | compact | str join ', '
        }
        {path: $path, x: $x, y: $y, description: $description}
    }
}

# Files `git add` would stage: changes not staged, untracked files and conflicts.
@refresh 5sec --watch [.git/index]
def git-addable [--git-dir: string, --work-tree: string]: nothing -> table<path: string, description: string> {
    status-entries $git_dir $work_tree --untracked | where y != '.' | select path description
}

# Changed tracked files, staged or not: what `git commit <path>` and `git stash push` take.
@refresh 5sec --watch [.git/index]
def git-changed [--git-dir: string, --work-tree: string]: nothing -> table<path: string, description: string> {
    status-entries $git_dir $work_tree | select path description
}

# Files whose work tree copy differs from the index, conflicts included: what `git checkout --`
# overwrites.
@refresh 5sec --watch [.git/index]
def git-checkoutable [--git-dir: string, --work-tree: string]: nothing -> table<path: string, description: string> {
    status-entries $git_dir $work_tree | where y != '.' | select path description
}

# What `git restore` brings back: changes in the work tree, or, with `--staged` alone, staged
# changes.
@refresh 5sec --watch [.git/index]
def git-restorable [--staged, --worktree, --git-dir: string, --work-tree: string]: nothing -> table<path: string, description: string> {
    let entries = status-entries $git_dir $work_tree
    if $staged and not $worktree { $entries | where x != '.' } else { $entries | where y != '.' } | select path description
}

# What `git diff` compares: changes in the work tree, or staged changes with `--cached` /
# `--staged`.
@refresh 5sec --watch [.git/index]
def git-diffable [--cached, --staged, --git-dir: string, --work-tree: string]: nothing -> table<path: string, description: string> {
    let entries = status-entries $git_dir $work_tree
    if $cached or $staged { $entries | where x != '.' } else { $entries | where y != '.' } | select path description
}

# Untracked files, which `git clean` removes.
@refresh 5sec --watch [.git/index]
def git-untracked [--git-dir: string, --work-tree: string]: nothing -> table<path: string, description: string> {
    status-entries $git_dir $work_tree --untracked | where x == '?' | select path description
}

# Files with merge conflicts.
@refresh 5sec --watch [.git/index]
def git-unmerged [--git-dir: string, --work-tree: string]: nothing -> table<path: string, description: string> {
    status-entries $git_dir $work_tree | where {|e| $e.x == U or $e.y == U or ($e.x + $e.y) in [DD AA] } | select path description
}

# The worktrees, by path, described by the branch they hold.
@refresh 1min --watch [.git/worktrees .git/HEAD]
def git-worktree-list [--git-dir: string, --work-tree: string]: nothing -> table<worktree: string, description: string> {
    git-out $git_dir $work_tree worktree list --porcelain
    | split row "\n\n"
    | where {|block| $block | is-not-empty }
    | each {|block|
        let fields = $block | lines | parse "{key} {value}" | transpose --header-row --as-record
        let branch = $fields.branch? | default '' | str replace 'refs/heads/' ''
        {
            worktree: ($fields.worktree? | default '')
            description: (if ($branch | is-empty) { $"detached at ($fields.HEAD? | default '' | str substring ..<7)" } else { $branch })
        }
    }
    | where worktree != ''
}

# Submodule paths recorded in `.gitmodules`, described by their URL.
@refresh 1min --watch [.gitmodules]
def git-submodules [--git-dir: string, --work-tree: string]: nothing -> table<submodule: string, description: string> {
    let root = git-out $git_dir $work_tree rev-parse --show-toplevel | str trim
    if ($root | is-empty) { return [] }
    let file = $root | path join .gitmodules
    let urls = git-out $git_dir $work_tree config --file $file --get-regexp '^submodule\..*\.url$'
        | lines | parse --regex '^submodule\.(?<name>.+)\.url (?<url>.+)$'
    git-out $git_dir $work_tree config --file $file --get-regexp '^submodule\..*\.path$'
    | lines
    | parse --regex '^submodule\.(?<name>.+)\.path (?<submodule>.+)$'
    | each {|s| {submodule: $s.submodule, description: ($urls | where name == $s.name | get -o 0.url | default submodule)} }
}

# --- People, configuration, aliases ---------------------------------------------------------------

# Authors of recent commits, as `Name <email>`, described by how many of those commits are theirs.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-authors [--git-dir: string, --work-tree: string]: nothing -> table<author: string, description: string> {
    git-out $git_dir $work_tree log --max-count=1000 '--format=%aN <%aE>'
    | lines
    | uniq --count
    | sort-by count --reverse
    | each {|a| {author: $a.value, description: $"($a.count) recent commits"} }
}

# Configuration keys: the ones set (described by their value), then every variable git knows.
@refresh 1min --watch [.git/config]
def git-config-keys [--git-dir: string, --work-tree: string]: nothing -> table<key: string, description: string> {
    let set = git-out $git_dir $work_tree config list -z
        | split row (char nul)
        | where $it != ''
        # A boolean set without a value has no newline: `[custom] flag`.
        | each {|entry| let kv = $entry | split row --number 2 "\n"; {key: $kv.0, description: ($kv.1? | default 'true')} }
        | uniq-by key
    let known = git-out $git_dir $work_tree help --config-for-completion
        | lines
        | where {|k| $k != '' and $k not-in $set.key }
        | each {|k| {key: $k, description: 'git variable'} }
    $set | append $known
}

# Sections of the configuration, such as `core` or `remote.origin`.
@refresh 1min --watch [.git/config]
def git-config-sections [--git-dir: string, --work-tree: string]: nothing -> table<section: string, description: string> {
    git-out $git_dir $work_tree config list --name-only
    | lines
    | each {|key| $key | str replace -r '\.[^.]+$' '' }
    | uniq --count
    | each {|s| {section: $s.value, description: $"($s.count) keys"} }
}

# `key=value` for `git -c`: a configuration key, then its value.
type git-config-assignment = [key: string@git-config-keys.key "=" text]

# The aliases configured (`git config alias.co checkout`): `name`, the words it `expansion`s to
# and a description. `@expand` reads `name` and `expansion`, so `git co ⌶` completes as
# `git checkout ⌶`. A shell alias (`!...`) expands to the git command it runs, if it runs one
# (`!git switch "$@"` → switch); it is never run.
@refresh 1min --watch [.git/config]
def git-aliases [--git-dir: string, --work-tree: string]: nothing -> table<name: string, expansion: string, description: string> {
    git-out $git_dir $work_tree config --get-regexp '^alias\.'
    | lines
    | parse --regex '^alias\.(?<name>\S+) (?<value>.*)$'
    | each {|a|
        let expansion = if ($a.value starts-with '!') {
            $a.value | parse --regex '\bgit\s+(?<sub>[a-z][\w-]*)' | get -o 0.sub | default ''
        } else {
            $a.value
        }
        {name: $a.name, expansion: $expansion, description: $"alias for ($a.value)"}
    }
}

# The commands, aliases and guides `git help` documents.
@refresh once
def git-help-topics []: nothing -> table<topic: string, description: string> {
    let commands = git-out null null help -a
        | lines
        | where {|line| $line =~ '^   \S' }
        | parse --regex '^\s+(?<topic>\S+)\s+(?<description>.*)$'
    let guides = git-out null null help -g
        | lines
        | where {|line| $line =~ '^   \S' }
        | parse --regex '^\s+(?<topic>\S+)\s+(?<description>.*)$'
    $commands | append $guides | uniq-by topic
}

# Keys `git repo info` reports.
@refresh once
def git-repo-keys [--git-dir: string, --work-tree: string]: nothing -> table<key: string> {
    git-out $git_dir $work_tree repo info --keys | lines | wrap key
}

# --- Fixed vocabularies ---------------------------------------------------------------------------

const GIT_PRETTY_FORMATS = [[value description];
    [oneline "<hash> <title>, on one line"]
    [short "Commit, author and title"]
    [medium "Commit, author, date and message (default)"]
    [full "Commit, author, committer and message"]
    [fuller "Commit, author and committer with their dates, and message"]
    [reference "<short hash> (<title>, <short date>)"]
    [email "As a patch email"]
    [mboxrd "As email, with quoted 'From ' lines"]
    [raw "The commit object as stored"]
    ["format:" "Your own format, as format:'%h %s'"]
    ["tformat:" "Your own format, each commit ended by a newline"]
]

const GIT_DATE_FORMATS = [[value description];
    [relative "2 hours ago"]
    [local "In your time zone"]
    [iso "2026-11-04 20:02:10 -0800"]
    [iso-strict "2026-11-04T20:02:10-08:00"]
    [rfc "Wed, 4 Nov 2026 20:02:10 -0800"]
    [short "2026-11-04"]
    [raw "Seconds since the epoch and the time zone"]
    [human "Only what differs from now"]
    [unix "Seconds since the epoch"]
    [default "Day, month and year, with the time zone"]
    ["format:" "Your own format, as format:'%Y-%m-%d'"]
    ["format-local:" "Your own format, in your time zone"]
]

const GIT_MERGE_STRATEGIES = [[value description];
    [ort "The default for two heads: three-way merge with rename detection"]
    [recursive "Synonym for ort"]
    [resolve "Three-way merge of two heads, without rename detection"]
    [octopus "The default for more than two heads"]
    [ours "Keep our tree, ignoring the other heads"]
    [subtree "ort, adjusting trees to merge a subtree"]
]

const GIT_MERGE_STRATEGY_OPTIONS = [[value description];
    [ours "Resolve conflicting hunks in favour of our side"]
    [theirs "Resolve conflicting hunks in favour of their side"]
    [ignore-space-change "Treat lines that differ only in the amount of whitespace as unchanged"]
    [ignore-all-space "Ignore whitespace when comparing lines"]
    [ignore-space-at-eol "Ignore changes in whitespace at the end of lines"]
    [ignore-cr-at-eol "Ignore carriage returns at the end of lines"]
    [renormalize "Check out and in again each side to merge"]
    [no-renormalize "Do not renormalize"]
    [patience "Use the patience diff algorithm"]
    [histogram "Use the histogram diff algorithm"]
    [find-renames "Detect renames"]
    [no-renames "Do not detect renames"]
    ["subtree=" "Merge with the given subtree path"]
]

const GIT_HOOKS = [[value];
    [applypatch-msg] [pre-applypatch] [post-applypatch] [pre-commit] [pre-merge-commit]
    [prepare-commit-msg] [commit-msg] [post-commit] [pre-rebase] [post-checkout] [post-merge]
    [pre-push] [pre-receive] [update] [proc-receive] [post-receive] [post-update]
    [reference-transaction] [push-to-checkout] [pre-auto-gc] [post-rewrite] [sendemail-validate]
    [fsmonitor-watchman] [p4-changelist] [p4-prepare-changelist] [p4-post-changelist]
    [p4-pre-submit] [post-index-change]
]

const GIT_VARS = [[value description];
    [GIT_AUTHOR_IDENT "The author of a commit"]
    [GIT_COMMITTER_IDENT "The committer of a commit"]
    [GIT_EDITOR "The editor git runs"]
    [GIT_SEQUENCE_EDITOR "The editor for rebase todo lists"]
    [GIT_PAGER "The pager git runs"]
    [GIT_DEFAULT_BRANCH "The name of the first branch of a new repository"]
    [GIT_SHELL_PATH "The shell git runs commands with"]
    [GIT_ATTR_SYSTEM "The system gitattributes file"]
    [GIT_ATTR_GLOBAL "The global gitattributes file"]
    [GIT_CONFIG_SYSTEM "The system configuration file"]
    [GIT_CONFIG_GLOBAL "The global configuration file"]
]

const GIT_WHITESPACE = [[value description];
    [nowarn "Turn off the trailing whitespace warning"]
    [warn "Warn about whitespace errors, apply anyway"]
    [fix "Fix the whitespace errors and apply"]
    [error "Refuse to apply a patch with whitespace errors"]
    [error-all "Like error, but show all errors"]
]

# --- git ------------------------------------------------------------------------------------------

# Print the version or the overview of git, instead of running a command.
@expand git-aliases
export extern git [
    (
        --version(-v)  # Print the Git suite version
        | --help(-h)  # Print the synopsis and a list of common commands
    )
]

# The stupid content tracker.
@expand git-aliases
export extern git [
    command?: string@git-aliases.name  # A git command, or one of your aliases
    ...command_arguments: string@none  # The arguments of a command git does not know (an external git-<command>)
    -C*: directory@cwd  # Run as if git was started in this directory (completions follow it)
    --git-dir: directory  # Use this repository (completions read it)
    --work-tree: directory  # Use this working tree (completions read it)
    -c*: git-config-assignment  # Set a configuration variable for this command: key=value
    --config-env*: [key: string@git-config-keys.key "=" string@env]  # Set a configuration variable from an environment variable: key=ENV
    (
        --paginate  # Pipe the output into a pager
        | -p  # Pipe the output into a pager (short for --paginate)
        | --no-pager  # Do not pipe the output into a pager
        | -P  # Do not pipe the output into a pager (short for --no-pager)
    )*
    --html-path  # Print the path to the HTML documentation
    --man-path  # Print the path to the man pages
    --info-path  # Print the path to the Info files
    --no-replace-objects  # Do not use replacement refs
    --bare  # Treat the repository as bare
    --exec-path[=]: directory  # Where the core git programs are, or print it
    --namespace: string@none  # Use this git namespace
    --no-lazy-fetch  # Do not fetch missing objects from the promisor remote on demand
    --no-optional-locks  # Do not take locks that are only optional
    --no-advice  # Do not print advice hints
    --literal-pathspecs  # Treat pathspecs literally
    --glob-pathspecs  # Add "glob" magic to all pathspecs
    --noglob-pathspecs  # Add "literal" magic to all pathspecs
    --icase-pathspecs  # Add "icase" magic to all pathspecs
    "--list-cmds=<groups>": list<string@[main others alias nohelpers config parseopt builtins list-mainporcelain]>  # List commands by group
    --attr-source: string@git-refs.name  # Read gitattributes from this tree-ish instead of the worktree
]

# --- Main Porcelain Commands ----------------------------------------------------------------------

# Add file contents to the index
@at-most-one [--interactive --patch]
@alias [stage]
export extern "git add" [
    ...files: string@git-addable.path  # Files to stage
    --[no-]all(-A)  # Stage all changes
    --[no-]dry-run(-n)  # Only show what would be added
    --[no-]edit(-e)  # Edit the diff before staging
    --[no-]force(-f)  # Add otherwise ignored files
    --[no-]interactive  # Stage interactively
    --[no-]patch(-p)  # Choose hunks to stage
    --[no-]verbose(-v)  # Be verbose
    --[no-]auto-advance  # Auto advance to the next file when selecting hunks interactively
    --unified(-U): string@none  # Generate diffs with <n> lines context
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --[no-]update(-u)  # Update tracked files
    --[no-]renormalize  # Renormalize EOL of tracked files (implies -u)
    --[no-]resolved  # Add conflict-resolved tracked files
    --[no-]intent-to-add(-N)  # Record only the fact that the path will be added later
    --[no-]ignore-removal  # Ignore paths removed in the working tree (same as --no-all)
    --[no-]refresh  # Don't add, only refresh the index
    --[no-]ignore-errors  # Just skip files which cannot be added because of errors
    --[no-]ignore-missing  # Check if - even missing - files are ignored in dry run
    --[no-]sparse  # Allow updating entries outside of the sparse-checkout cone
    --chmod: string@[+x -x]  # Override the executable bit of the listed files
    --no-chmod  # Negate --chmod
    --pathspec-from-file: path  # Read pathspec from file
    --no-pathspec-from-file  # Negate --pathspec-from-file
    --[no-]pathspec-file-nul  # With --pathspec-from-file, pathspec elements are separated with NUL character
]

# Apply a series of patches from a mailbox
export extern "git am" [
    ...mbox: path  # Mailboxes or Maildirs to read the patches from (default: stdin)
    --[no-]interactive(-i)  # Run interactively
    --no-verify(-n)  # Bypass pre-applypatch and applypatch-msg hooks
    --verify  # Opposite of --no-verify
    --[no-]3way(-3)  # Allow fall back on 3way merging if needed
    --[no-]quiet(-q)  # Be quiet
    --[no-]signoff(-s)  # Add a Signed-off-by trailer to the commit message
    --[no-]utf8(-u)  # Recode into utf8 (default)
    --[no-]keep(-k)  # Pass -k flag to git-mailinfo
    --[no-]keep-non-patch  # Pass -b flag to git-mailinfo
    --[no-]message-id(-m)  # Pass -m flag to git-mailinfo
    --[no-]keep-cr  # Pass --keep-cr flag to git-mailsplit for mbox format
    --[no-]scissors(-c)  # Strip everything before a scissors line
    --quoted-cr: string@[nowarn warn strip]  # Pass it through git-mailinfo
    --whitespace: string@[nowarn warn fix error error-all]  # Pass it through git-apply
    --no-whitespace  # Negate --whitespace
    --[no-]ignore-space-change  # Pass it through git-apply
    --[no-]ignore-whitespace  # Pass it through git-apply
    --directory: string@none  # Pass it through git-apply
    --no-directory  # Negate --directory
    --exclude: path  # Pass it through git-apply
    --no-exclude  # Negate --exclude
    --include: path  # Pass it through git-apply
    --no-include  # Negate --include
    -C: string@none  # Pass it through git-apply
    -p: string@none  # Pass it through git-apply
    --patch-format: string@[mbox mboxrd stgit stgit-series hg]  # Format the patch(es) are in
    --no-patch-format  # Negate --patch-format
    --[no-]reject  # Pass it through git-apply
    --resolvemsg: string@none  # Override error message when patch failure occurs
    --no-resolvemsg  # Negate --resolvemsg
    --continue  # Continue applying patches after resolving a conflict
    --resolved(-r)  # Synonyms for --continue
    --skip  # Skip the current patch
    --abort  # Restore the original branch and abort the patching operation
    --quit  # Abort the patching operation but keep HEAD where it is
    --show-current-patch[=]: string@[diff raw]  # Show the patch being applied
    --retry  # Try to apply current patch again
    --allow-empty  # Record the empty patch as an empty commit
    --[no-]committer-date-is-author-date  # Lie about committer date
    --[no-]ignore-date  # Use current timestamp for author date
    --[no-]rerere-autoupdate  # Update the index with reused conflict resolution if possible
    --gpg-sign(-S)[=]: string@none  # GPG-sign commits
    --no-gpg-sign  # Negate --gpg-sign
    --empty: string@none  # How to handle empty patches
]

# Create an archive of files from a named tree
export extern "git archive" [
    tree_ish?: git-rev  # Tree or commit to archive
    ...path: path  # Only archive these paths
    --format: string@[tar tgz tar.gz zip]  # Archive format
    --no-format  # Negate --format
    --prefix: string@none  # Prepend prefix to each pathname in the archive
    --no-prefix  # Negate --prefix
    --add-file: path  # Add untracked file to archive
    --no-add-file  # Negate --add-file
    --add-virtual-file: path  # Add untracked file to archive
    --no-add-virtual-file  # Negate --add-virtual-file
    --output(-o): path  # Write the archive to this file
    --no-output  # Negate --output
    --[no-]worktree-attributes  # Read .gitattributes in working directory
    --[no-]verbose(-v)  # Report archived files on stderr
    --mtime: string@none  # Set modification time of archive entries
    --[no-]list(-l)  # List supported archive formats
    --remote: string@git-remote-list.remote  # Retrieve the archive from remote repository <repo>
    --no-remote  # Negate --remote
    --exec: string@none  # Path to the remote git-upload-archive command
    --no-exec  # Negate --exec
]

# Download missing objects in a partial clone
export extern "git backfill" [
    range?: git-range  # Only fetch the blobs reachable from this revision range
    --min-batch-size: string@none  # Minimum number of objects to request at a time
    --[no-]sparse  # Restrict the missing objects to the current sparse-checkout
    --[no-]include-edges  # Include blobs from boundary commits in the backfill
]

# Use binary search to find the commit that introduced a bug
export extern "git bisect" [
    --help(-h)  # Show help
]

# Start a bisection, optionally marking a bad and good commit
export extern "git bisect start" [
    bad?: string@git-commits.name  # A commit that has the bug
    good?: string@git-commits.name  # A commit that does not have the bug
    --term-new: string@none  # Term for the new (bad) state
    --term-old: string@none  # Term for the old (good) state
    --no-checkout  # Do not check out each tested commit; only update BISECT_HEAD
    --first-parent  # Follow only the first parent of merge commits
    --term-bad: string@none  # Term for the bad (new) state
    --term-good: string@none  # Term for the good (old) state
    --reset-when-found[=]: string@none  # Reset the bisection when the first bad commit is found
]

# Mark a commit as having the bug (new)
export extern "git bisect bad" [
    revision?: string@git-commits.name  # Commit to mark, defaulting to HEAD
]

# Mark a commit as not having the bug (old)
export extern "git bisect good" [
    revision?: string@git-commits.name  # Commit to mark, defaulting to HEAD
]

# Skip a commit that cannot be tested
export extern "git bisect skip" [
    revision?: string@git-commits.name  # Commit or range to skip
]

# End the bisection and return to the original branch
export extern "git bisect reset" [
    commit?: string@git-commits.name  # Commit to check out instead
]

# Show the bisect log
export extern "git bisect log" []

# Replay a bisect log
export extern "git bisect replay" [
    logfile: path  # The bisect log to replay
]

# Mark a revision as new (containing the change)
export extern "git bisect new" [
    rev?: string@git-commits.name  # Commit to mark as new (default: HEAD)
]

# Mark revisions as old (before the change)
export extern "git bisect old" [
    ...rev: string@git-commits.name  # Commits to mark as old (default: HEAD)
]

# Show the terms used for the current bisect session
export extern "git bisect terms" [
    --term-good  # Show the term for the old state
    --term-old  # Show the term for the old state
    --term-bad  # Show the term for the new state
    --term-new  # Show the term for the new state
]

# Find the next bisection commit to test
export extern "git bisect next" [
]

# Show the remaining suspects in a viewer
export extern "git bisect visualize" [
    ...log_options: string@none  # Options passed to gitk or git log, like --stat or -- paths
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
    --max-count(-n): string@none  # Limit the number of commits to output
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --all  # Pretend all refs in refs/ and HEAD are listed on the command line
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --format: string@none  # Pretty-print the commit logs in the given format
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --date: string@[relative local iso iso8601 iso-strict iso8601-strict rfc rfc2822 short raw human unix default format: format-local:]  # Format for dates shown in human-readable form
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --count  # Print a number stating how many commits would have been listed
]

# Show the remaining suspects in a viewer
export extern "git bisect view" [
    ...log_options: string@none  # Options passed to gitk or git log, like --stat or -- paths
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
    --max-count(-n): string@none  # Limit the number of commits to output
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --all  # Pretend all refs in refs/ and HEAD are listed on the command line
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --format: string@none  # Pretty-print the commit logs in the given format
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --date: string@[relative local iso iso8601 iso-strict iso8601-strict rfc rfc2822 short raw human unix default format: format-local:]  # Format for dates shown in human-readable form
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --count  # Print a number stating how many commits would have been listed
]

# Bisect automatically using a script
export extern "git bisect run" [
    ...command: string@command  # Script that exits 0 for good, 1-127 (but 125) for bad, 125 to skip; then its arguments
    --reset-when-found[=]: string@none  # Reset the bisection when the first bad commit is found
]

# Show a short usage summary
export extern "git bisect help" [
]

# List, create, or delete branches
@at-most-one [--delete --move --copy --list --show-current]
@at-most-one [--merged --no-merged]
export extern "git branch" [
    branch?: string@git-refs.name(kind: branch)  # The branch to list, create, move or delete
    ...start: string@git-refs.name  # The start point of a new branch, or more branches
    --[no-]abbrev  # Use short commit hash prefixes
    --[no-]edit-description  # Edit the branch description
    --merged  # List branches reachable from a commit
    --no-merged  # List branches not reachable from a commit
    --set-upstream-to: string@git-refs.name(kind: remote)  # Set the upstream of a branch
    --[no-]unset-upstream  # Remove the upstream of a branch
    --all(-a)  # List remote and local branches
    --remotes(-r)  # List remote-tracking branches
    --[no-]copy(-c)  # Copy a branch with its config and reflog
    --format: string@none  # Format the listing
    --[no-]move(-m)  # Rename a branch
    --points-at: string@git-refs.name  # List branches that point at an object
    --[no-]show-current  # Print the current branch name
    --[no-]verbose(-v)  # Show commit and upstream for each branch
    --[no-]color  # Use color in output
    --[no-]quiet(-q)  # Suppress messages except errors
    --[no-]delete(-d)  # Delete a branch
    (
        --force(-f)  # Force the operation
        | -D  # Force-delete a branch
    )*
    --[no-]list(-l)  # List branches
    --contains: string@git-refs.name  # Only branches that contain a commit
    --no-contains: string@git-refs.name  # Only branches that do not contain a commit
    --[no-]track(-t)  # Set upstream when creating a branch
    --no-set-upstream-to  # Negate --set-upstream-to
    -M  # Move/rename a branch, even if target exists
    --[no-]omit-empty  # Do not output a newline after empty formatted refs
    -C  # Copy a branch, even if target exists
    --[no-]create-reflog  # Create the branch's reflog
    --delete-merged: string@none  # Delete merged branches whose upstream matches <pattern> (repeatable)
    --[no-]dry-run  # With --delete-merged, only print which branches would be deleted
    --no-force  # Negate --force
    --forked: string@none  # Print only branches whose upstream matches <branch> (repeatable)
    --column[=]: string@[always never auto column row plain dense nodense]  # List branches in columns
    --no-column  # Negate --column
    --sort: string@[refname -refname committerdate -committerdate creatordate -creatordate authordate -authordate taggerdate -taggerdate version:refname -version:refname objectsize -objectsize objecttype upstream HEAD]  # Field name to sort on
    --no-sort  # Negate --sort
    --no-points-at  # Negate --points-at
    --[no-]ignore-case(-i)  # Sorting and filtering are case insensitive
    --[no-]recurse-submodules  # Recurse through submodules
    --no-format  # Negate --format
]

# Move objects and refs by archive
export extern "git bundle" [
]

# Create a bundle file
export extern "git bundle create" [
    file: path  # Bundle file to write
    ...rev: [range: git-range]  # Revisions and ranges to put in the bundle (--all for everything)
    --[no-]quiet(-q)  # Do not show progress meter
    --[no-]progress  # Show progress meter
    --version: string@none  # Specify bundle format version
    --no-version  # Negate --version
]

# Check that a bundle file is valid and will apply cleanly
export extern "git bundle verify" [
    file: path  # Bundle file to check
    --[no-]quiet(-q)  # Do not show bundle details
]

# List the references defined in the bundle
export extern "git bundle list-heads" [
    file: path  # Bundle file to read
    ...refname: string@none  # Only list these references
]

# Store the objects in the bundle in the repository
export extern "git bundle unbundle" [
    file: path  # Bundle file to unpack
    ...refname: string@none  # Only list these references
    --[no-]progress  # Show progress meter
]

# Switch branches or restore working tree files
@at-most-one [--ours --theirs]
@at-most-one [-b -B --orphan]
export extern "git checkout" [
    target?: git-rev  # Branch or commit to check out
    ...paths: string@git-checkoutable.path  # Files to restore from the index, or from the commit
    --
    ...pathspec: string@git-checkoutable.path  # Files to restore (after --, never a branch)
    --conflict: string@[merge diff3 zdiff3]  # Conflict presentation
    --[no-]detach(-d)  # Detach HEAD at a commit
    --[no-]force(-f)  # Throw away local modifications
    --[no-]guess  # Second-guess a branch name
    --[no-]ignore-other-worktrees  # Ignore refs held by other worktrees
    --[no-]ignore-skip-worktree-bits  # Ignore sparse-checkout patterns
    --[no-]merge(-m)  # Merge local changes with the target
    --orphan: string@git-refs.name(kind: branch)  # Create an unparented branch
    --ours(-2)  # Check out our version of unmerged files
    --theirs(-3)  # Check out their version of unmerged files
    --[no-]overlay  # Use overlay mode
    --[no-]overwrite-ignore  # Update ignored files
    --[no-]patch(-p)  # Choose hunks interactively
    --pathspec-from-file: path  # Read pathspecs from a file
    --[no-]progress  # Force progress reporting
    --[no-]quiet(-q)  # Suppress progress reporting
    --[no-]recurse-submodules  # Update submodules recursively
    (
        --track(-t)  # Set upstream information for a new branch
        | --track(-t)  # Set upstream information for a new branch
    )*
    -b: string@none  # Create and check out a new branch
    -B: string@none  # Create or reset and check out a branch
    -l  # Create a reflog for the new branch
    --[no-]auto-advance  # Auto advance to the next file when selecting hunks interactively
    --no-conflict  # Negate --conflict
    --no-track  # Negate --track
    --no-orphan  # Negate --orphan
    --unified(-U): string@none  # Generate diffs with <n> lines context
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --no-pathspec-from-file  # Negate --pathspec-from-file
    --[no-]pathspec-file-nul  # With --pathspec-from-file, pathspec elements are separated with NUL character
]

# Apply the changes introduced by some existing commits
@at-most-one [--continue --skip --abort --quit]
export extern "git cherry-pick" [
    ...commit: string@git-commits.name  # Commits to cherry-pick
    --[no-]edit(-e)  # Edit the commit message
    --no-commit(-n)  # Apply the changes without committing
    --[no-]signoff(-s)  # Add a Signed-off-by trailer
    --[no-]ff  # Fast-forward if possible
    --continue  # Continue the operation in progress
    --skip  # Skip the current commit
    --abort  # Cancel the operation
    --quit  # Forget the operation in progress
    --cleanup: string@[strip whitespace verbatim scissors default]  # How to strip spaces and #comments from message
    --no-cleanup  # Negate --cleanup
    --commit  # Opposite of --no-commit
    --mainline(-m): string@none  # Select mainline parent
    --no-mainline  # Negate --mainline
    --[no-]rerere-autoupdate  # Update the index with reused conflict resolution if possible
    --strategy: string@[ort recursive resolve octopus ours subtree]  # Merge strategy
    --no-strategy  # Negate --strategy
    --strategy-option(-X): string@[ours theirs ignore-space-change ignore-all-space ignore-space-at-eol ignore-cr-at-eol renormalize no-renormalize find-renames find-renames= rename-threshold= subtree= diff-algorithm=patience diff-algorithm=minimal diff-algorithm=histogram diff-algorithm=myers]  # Option for merge strategy
    --no-strategy-option  # Negate --strategy-option
    --gpg-sign(-S)[=]: string@none  # GPG sign commit
    --no-gpg-sign  # Negate --gpg-sign
    -x  # Append commit name
    --[no-]allow-empty  # Preserve initially empty commits
    --[no-]allow-empty-message  # Allow commits with empty messages
    --[no-]keep-redundant-commits  # Deprecated: use --empty=keep instead
    --empty: string@[drop keep stop]  # How to handle commits that become empty
]

# Remove untracked files from the working tree
@at-most-one [-x -X]
@at-most-one [--interactive --dry-run]
export extern "git clean" [
    ...pathspec: string@git-untracked.path  # Limit cleaning to these paths
    --[no-]force(-f)  # Remove files even when clean.requireForce is set
    --[no-]dry-run(-n)  # Show what would be removed
    --[no-]interactive(-i)  # Choose the files to remove interactively
    --[no-]quiet(-q)  # Do not print removed file names
    --exclude(-e): string@none  # Add an ignore pattern
    -d  # Remove whole untracked directories
    -x  # Remove ignored files as well
    -X  # Remove only ignored files
]

# Clone a repository into a new directory
@at-most-one [--bare --mirror]
@at-most-one [--single-branch --mirror]
export extern "git clone" [
    repository: string@none  # The repository to clone
    directory?: path  # The directory to clone into
    --local(-l)  # Clone from a local path
    --no-local  # Use the transport even for a local path
    --no-hardlinks  # Copy files instead of hardlinking
    --[no-]shared(-s)  # Share objects with the source repository
    --reference: path  # Borrow objects from this repository
    --reference-if-able: path  # Borrow from this repository if it exists
    --[no-]dissociate  # Stop borrowing after the clone
    --[no-]quiet(-q)  # Suppress progress reporting
    --[no-]verbose(-v)  # Be verbose
    --[no-]progress  # Report progress unless quiet
    --server-option: string@none  # Pass an option to the server
    --no-checkout(-n)  # Do not check out HEAD
    --[no-]reject-shallow  # Reject a shallow source
    --[no-]bare  # Make a bare repository
    --[no-]sparse  # Initialize the sparse-checkout file
    --filter: string@none  # Partial clone filter
    --[no-]mirror  # Mirror all refs
    --origin(-o): string@none  # Name of the origin remote
    --branch(-b): string@none  # Branch to check out
    --upload-pack(-u): string@none  # Path to upload-pack on the other end
    --template: path  # Template directory
    --config(-c): string@none  # Set a config variable
    --depth: string@none  # Shallow clone this many commits
    --shallow-since: string@none  # Shallow clone newer commits
    --shallow-exclude: string@none  # Do not clone commits reachable from this revision
    --single-branch  # Clone the history of one branch
    --no-single-branch  # Clone the history of every branch
    --[no-]recurse-submodules  # Clone submodules
    --[no-]shallow-submodules  # Shallow-clone submodules
    --[no-]remote-submodules  # Update submodules from their remote
    --separate-git-dir: path  # Put the git directory elsewhere
    --jobs(-j): string@none  # Parallel submodule fetches
    --checkout  # Opposite of --no-checkout
    --hardlinks  # Opposite of --no-hardlinks
    --recursive[=]: path  # Alias of --recurse-submodules
    --no-recursive  # Negate --recursive
    --no-jobs  # Negate --jobs
    --no-template  # Negate --template
    --no-reference  # Negate --reference
    --no-reference-if-able  # Negate --reference-if-able
    --no-origin  # Negate --origin
    --no-branch  # Negate --branch
    --revision: string@none  # Clone single revision <rev> and check out
    --no-revision  # Negate --revision
    --no-upload-pack  # Negate --upload-pack
    --no-depth  # Negate --depth
    --no-shallow-since  # Negate --shallow-since
    --no-shallow-exclude  # Negate --shallow-exclude
    --[no-]tags  # Clone tags, and make later fetches not to follow them
    --no-separate-git-dir  # Negate --separate-git-dir
    --ref-format: string@[files reftable]  # Specify the reference format to use
    --no-ref-format  # Negate --ref-format
    --no-config  # Negate --config
    --no-server-option  # Negate --server-option
    --ipv4(-4)  # Use IPv4 addresses only
    --ipv6(-6)  # Use IPv6 addresses only
    --no-filter  # Negate --filter
    --[no-]also-filter-submodules  # Apply partial clone filters to submodules
    --bundle-uri: string@none  # A URI for downloading bundles before fetching from origin remote
    --no-bundle-uri  # Negate --bundle-uri
]

# Record changes to the repository
@at-most-one [--message --file --reuse-message --reedit-message]
@at-most-one [--short --porcelain --long]
@at-most-one [--patch --interactive]
@at-most-one [--include --only]
export extern "git commit" [
    ...pathspec: string@git-changed.path  # Commit only these paths
    --[no-]all(-a)  # Stage modified and deleted files
    --[no-]amend  # Amend the previous commit
    --message(-m): string@none  # The commit message
    --reuse-message(-C): string@git-commits.name  # Reuse a commit's message
    --reedit-message(-c): string@git-commits.name  # Reuse and edit a commit's message
    --fixup: string@git-commits.name  # Create a fixup commit
    --squash: string@git-commits.name  # Create a squash commit
    --[no-]reset-author  # Reset the author information
    --[no-]short  # Short dry-run output
    --[no-]branch  # Show branch information in short output
    --[no-]porcelain  # Porcelain dry-run output
    --[no-]long  # Long dry-run output
    --[no-]null(-z)  # Use NUL instead of LF in output
    --file(-F): path  # Read the message from a file
    --author: string@none  # Override the commit author
    --date: string@none  # Override the author date
    --template(-t): path  # Use a message template
    --[no-]signoff(-s)  # Add a Signed-off-by trailer
    --trailer: string@none  # Add a trailer to the message
    (
        --verify  # Run the hooks
        | --no-verify(-n)  # Bypass the hooks
    )*
    --allow-empty  # Allow a commit with no changes
    --allow-empty-message  # Allow an empty message
    --cleanup: string@[strip whitespace verbatim scissors default]  # Message cleanup mode
    --[no-]edit(-e)  # Edit the message
    --[no-]patch(-p)  # Choose hunks to commit
    --[no-]interactive  # Choose what to commit interactively
    --[no-]include(-i)  # Include the given paths in the commit
    --[no-]only(-o)  # Commit only the given paths
    --pathspec-from-file: path  # Read pathspecs from a file
    --[no-]pathspec-file-nul  # Separate pathspecs by NUL in the file
    --untracked-files(-u): string@[no normal all]  # Show untracked files
    --[no-]verbose(-v)  # Show the diff in the message template
    --[no-]quiet(-q)  # Suppress the commit summary
    --[no-]dry-run  # Show paths to be committed, commit nothing
    --[no-]status  # Include git-status output in the message
    --[no-]gpg-sign(-S)  # GPG-sign the commit
    --no-file  # Negate --file
    --no-author  # Negate --author
    --no-date  # Negate --date
    --no-message  # Negate --message
    --no-reedit-message  # Negate --reedit-message
    --no-reuse-message  # Negate --reuse-message
    --no-fixup  # Negate --fixup
    --no-squash  # Negate --squash
    --no-trailer  # Negate --trailer
    --no-template  # Negate --template
    --no-cleanup  # Negate --cleanup
    --unified(-U): string@none  # Generate diffs with <n> lines context
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --[no-]ahead-behind  # Compute full ahead/behind values
    --no-post-rewrite  # Bypass post-rewrite hook
    --post-rewrite  # Opposite of --no-post-rewrite
    --no-untracked-files  # Negate --untracked-files
    --no-pathspec-from-file  # Negate --pathspec-from-file
]

# Give an object a human readable name based on an available ref
export extern "git describe" [
    ...commit_ish: [revision: git-rev]  # Commits to describe (default: HEAD)
    --[no-]contains  # Find the tag that comes after the commit
    --[no-]debug  # Debug search strategy on stderr
    --[no-]all  # Use any ref
    --[no-]tags  # Use any tag, even unannotated
    --[no-]long  # Always use long format
    --[no-]first-parent  # Only follow first parent
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --[no-]exact-match  # Only output exact matches
    --candidates: string@none  # Consider <n> most recent tags (default: 10)
    --no-candidates  # Negate --candidates
    --match: string@none  # Only consider tags matching <pattern>
    --no-match  # Negate --match
    --exclude: string@none  # Do not consider tags matching <pattern>
    --no-exclude  # Negate --exclude
    --[no-]always  # Show abbreviated commit object as fallback
    --dirty[=]: string@none  # Append <mark> on dirty working tree (default: "-dirty")
    --no-dirty  # Negate --dirty
    --broken[=]: string@none  # Append <mark> on broken working tree (default: "-broken")
    --no-broken  # Negate --broken
]

# Show changes between commits, commit and working tree, etc
@at-most-one [--stat --numstat --shortstat --name-only --name-status]
export extern "git diff" [
    rev1?: git-range  # Revision or range to compare, like main or main...topic
    rev2?: git-rev  # Second revision to compare with the first
    ...paths: string@git-diffable.path  # Limit the diff to these paths
    --
    ...pathspec: string@git-diffable.path  # Limit the diff to these paths (after --, never a revision)
    (
        --cached  # Show staged changes
        | --staged  # Alias for --cached
    )*
    --stat  # Show a diffstat
    --numstat  # Show added and removed lines per file
    --shortstat  # Show only the summary line
    --name-only  # Show only the names of changed files
    --name-status  # Show the names and kinds of change
    --no-color  # Disable color output
    (
        --patch(-p)  # Show the patch
        | --quiet(-q)  # Disable the patch
    )*
    --src-prefix: string@none  # Source prefix
    --dst-prefix: string@none  # Destination prefix
    --find-renames: string@none  # Rename detection threshold
    --merge-base  # Use the merge base of <commit> and HEAD instead of <commit>
    --no-index  # Compare two paths on the filesystem
    --base(-1)  # Compare the working tree with the base version
    --ours(-2)  # Compare the working tree with our branch
    --theirs(-3)  # Compare the working tree with their branch
    -0  # Omit diff output for unmerged entries and just show "Unmerged"
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --no-quiet  # Negate --quiet
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
]

# Download objects and refs from another repository
@at-most-one [--all --multiple]
@at-most-one [-4 -6]
@at-most-one [--prune --prune-tags]
export extern "git fetch" [
    remote?: string@git-remote-list.remote  # The remote to fetch
    ...refspec: string@git-remote-branches.branch  # Refs to fetch
    --[no-]all  # Fetch all remotes
    --[no-]append(-a)  # Append to FETCH_HEAD
    --[no-]atomic  # Use an atomic transaction
    --depth: string@none  # Limit fetching to this many commits
    --deepen: string@none  # Deepen the shallow boundary
    --shallow-since: string@none  # Deepen or shorten by date
    --shallow-exclude: string@none  # Deepen or shorten by branch or tag
    --unshallow  # Fetch all available history
    --[no-]update-shallow  # Update .git/shallow
    --negotiation-tip: string@none  # Commits to report while fetching
    --[no-]negotiate-only  # Only print common ancestors
    --[no-]dry-run  # Show what would be done
    --[no-]write-fetch-head  # Write FETCH_HEAD
    --[no-]force(-f)  # Always update the local branch
    --[no-]keep(-k)  # Keep the downloaded pack
    --[no-]multiple  # Allow several arguments
    --[no-]prefetch  # Place refs in refs/prefetch/
    --[no-]prune(-p)  # Remove obsolete remote-tracking refs
    --[no-]prune-tags(-P)  # Remove local tags missing on the remote
    --no-tags(-n)  # Disable automatic tag following
    --refmap: string@none  # Refspec used to map refs
    --tags(-t)  # Fetch all tags
    (
        --recurse-submodules: string@[yes on-demand no]  # Fetch new submodule commits
        | --no-recurse-submodules  # Do not fetch submodule commits
    )*
    --jobs(-j): string@none  # Parallel children
    --[no-]set-upstream  # Add an upstream reference
    --submodule-prefix: string@none  # Prefix for submodule paths
    --upload-pack: string@none  # Path to upload-pack on the remote
    --[no-]quiet(-q)  # Silence internal git commands
    --[no-]verbose(-v)  # Be verbose
    --[no-]progress  # Report progress on stderr
    --server-option(-o): string@none  # Pass an option to the server
    --[no-]show-forced-updates  # Check for forced updates
    -4  # Use IPv4 only
    -6  # Use IPv6 only
    --no-upload-pack  # Negate --upload-pack
    --no-jobs  # Negate --jobs
    --[no-]porcelain  # Machine-readable output
    --[no-]update-head-ok(-u)  # Allow updating of HEAD ref
    --no-depth  # Negate --depth
    --no-shallow-since  # Negate --shallow-since
    --no-shallow-exclude  # Negate --shallow-exclude
    --no-deepen  # Negate --deepen
    --refetch  # Re-fetch without negotiating common commits
    --no-server-option  # Negate --server-option
    --ipv4  # Use IPv4 addresses only
    --ipv6  # Use IPv6 addresses only
    --negotiation-restrict: string@none  # Report that we have only objects reachable from this object
    --no-negotiation-restrict  # Negate --negotiation-restrict
    --no-negotiation-tip  # Negate --negotiation-tip
    --negotiation-include: string@none  # Ensure this ref is always sent as a negotiation have
    --no-negotiation-include  # Negate --negotiation-include
    --filter: string@[blob:none blob:limit= tree:0 tree:1 sparse:oid= object:type=blob object:type=tree combine:]  # Object filtering
    --no-filter  # Negate --filter
    --[no-]auto-maintenance  # Run 'maintenance --auto' after fetching
    --[no-]auto-gc  # Run 'maintenance --auto' after fetching
    --[no-]write-commit-graph  # Write the commit-graph after fetching
    --[no-]stdin  # Accept refspecs from stdin
]

# Prepare patches for e-mail submission
export extern "git format-patch" [
    ...revision: [range: git-range]  # Commits since this one, or a range
    --[no-]numbered(-n)  # Use [PATCH n/m] even with a single patch
    --[no-]signoff(-s)  # Add a Signed-off-by trailer
    --[no-]stdout  # Print patches to standard out
    --[no-]cover-letter  # Generate a cover letter
    --commit-list-format: string@none  # Format spec used for the commit list in the cover letter
    --no-commit-list-format  # Negate --commit-list-format
    --[no-]numbered-files  # Use simple number sequence for output file names
    --suffix: string@none  # Use <sfx> instead of '.patch'
    --no-suffix  # Negate --suffix
    --start-number: string@none  # Start numbering patches at <n> instead of 1
    --no-start-number  # Negate --start-number
    --reroll-count(-v): string@none  # Mark the series as Nth re-roll
    --no-reroll-count  # Negate --reroll-count
    --filename-max-length: string@none  # Max length of output filename
    --no-filename-max-length  # Negate --filename-max-length
    --rfc[=]: string@none  # Add <rfc> (default 'RFC') before 'PATCH'
    --no-rfc  # Negate --rfc
    --cover-from-description: string@none  # Generate parts of a cover letter based on a branch's description
    --no-cover-from-description  # Negate --cover-from-description
    --description-file: path  # Use branch description from file
    --no-description-file  # Negate --description-file
    --subject-prefix: string@none  # Use [<prefix>] instead of [PATCH]
    --output-directory(-o): path  # Store resulting files in <dir>
    --keep-subject(-k)  # Don't strip/add [PATCH]
    --[no-]binary  # Opposite of --no-binary
    --[no-]zero-commit  # Output all-zero hash in From header
    --[no-]ignore-if-in-upstream  # Don't include a patch matching a commit upstream
    --no-stat(-p)  # Show patch format instead of default (patch + stat)
    --add-header: string@none  # Add email header
    --no-add-header  # Negate --add-header
    --to: string@none  # Add To: header
    --no-to  # Negate --to
    --cc: string@none  # Add Cc: header
    --no-cc  # Negate --cc
    --from[=]: string@none  # Set From address to <ident> (or committer ident if absent)
    --no-from  # Negate --from
    --in-reply-to: string@none  # Make first mail a reply to <message-id>
    --no-in-reply-to  # Negate --in-reply-to
    --attach[=]: string@none  # Attach the patch
    --no-attach  # Negate --attach
    --inline[=]: string@none  # Inline the patch
    --thread[=]: string@[shallow deep]  # Enable message threading, styles: shallow, deep
    --no-thread  # Negate --thread
    --signature: string@none  # Add a signature
    --no-signature  # Negate --signature
    --base: string@git-refs.name  # Add prerequisite tree info to the patch series
    --no-base  # Negate --base
    --signature-file: path  # Add a signature from a file
    --no-signature-file  # Negate --signature-file
    --[no-]quiet(-q)  # Don't print the patch filenames
    --[no-]progress  # Show progress while generating patches
    --interdiff: string@git-refs.name  # Show changes against <rev> in cover letter or single patch
    --no-interdiff  # Negate --interdiff
    --range-diff: string@git-refs.name  # Show changes against <refspec> in cover letter or single patch
    --no-range-diff  # Negate --range-diff
    --creation-factor: string@none  # Percentage by which creation is weighted
    --no-creation-factor  # Negate --creation-factor
    --[no-]force-in-body-from  # Show in-body From: even if identical to the e-mail header
    --patch  # Generate patch
    --no-patch  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
    --max-count: string@none  # Limit the number of commits to output
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --all  # Pretend all refs in refs/ and HEAD are listed on the command line
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --format[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --date: string@[relative local iso iso8601 iso-strict iso8601-strict rfc rfc2822 short raw human unix default format: format-local:]  # Format for dates shown in human-readable form
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --count  # Print a number stating how many commits would have been listed
]

# Cleanup unnecessary files and optimize the local repository
export extern "git gc" [
    --[no-]quiet(-q)  # Suppress progress reporting
    --prune[=]: string@none  # Prune unreferenced objects
    --no-prune  # Negate --prune
    --[no-]cruft  # Pack unreferenced objects separately
    --max-cruft-size: string@none  # With --cruft, limit the size of new cruft packs
    --[no-]aggressive  # Be more thorough (increased runtime)
    --[no-]auto  # Enable auto-gc mode
    --[no-]detach  # Perform garbage collection in the background
    --[no-]force  # Force running gc even if there may be another gc running
    --[no-]keep-largest-pack  # Repack all other packs except the largest pack
    --expire-to: path  # Pack prefix to store a pack containing pruned objects
    --no-expire-to  # Negate --expire-to
]

# Print lines matching a pattern
@at-most-one [--cached --untracked --no-index]
@at-most-one [--extended-regexp --basic-regexp --perl-regexp]
@at-most-one [-e -f]
export extern "git grep" [
    ...pathspecs: string@git-changed.path  # Limit the search to these paths
    -e: string@none  # The pattern, repeatable
    -f: path  # Read patterns from a file
    --[no-]cached  # Search the index instead of the working tree
    --[no-]untracked  # Include untracked files
    --no-index  # Search files outside the index
    --no-exclude-standard  # Include ignored files
    --exclude-standard  # Respect the ignore rules
    --[no-]recurse-submodules  # Search active submodules
    --[no-]text(-a)  # Treat binary files as text
    --[no-]textconv  # Honor textconv filters
    --[no-]ignore-case(-i)  # Ignore case
    -I  # Do not match in binary files
    --max-depth: string@none  # Maximum directory depth
    --[no-]recursive(-r)  # Same as --max-depth=-1
    --[no-]word-regexp(-w)  # Match at word boundaries
    --[no-]invert-match(-v)  # Select non-matching lines
    -H  # Suppress filenames
    --[no-]full-name  # Print paths from the top directory
    --[no-]extended-regexp(-E)  # POSIX extended regular expressions
    --[no-]basic-regexp(-G)  # POSIX basic regular expressions
    --[no-]perl-regexp(-P)  # Perl-compatible regular expressions
    --[no-]line-number(-n)  # Prefix line numbers
    --[no-]column  # Prefix the byte offset of the match
    --[no-]files-with-matches(-l)  # Print only the matching file names
    --[no-]name-only  # Same as --files-with-matches
    --[no-]files-without-match(-L)  # Print only the non-matching file names
    --[no-]null(-z)  # Terminate pathnames with NUL
    --[no-]only-matching(-o)  # Print only the matches
    --[no-]count(-c)  # Print a count per file
    --no-color  # Disable color output
    --[no-]break  # Print an empty line between files
    --[no-]heading  # Print the file name above its matches
    --[no-]show-function(-p)  # Show the enclosing function
    --context(-C): string@none  # Leading and trailing context lines
    --after-context(-A): string@none  # Trailing context lines
    --before-context(-B): string@none  # Leading context lines
    --[no-]function-context(-W)  # Show the whole enclosing function
    --max-count(-m): string@none  # Matches per file
    --threads: string@none  # Grep worker threads
    --and  # Conjunction of patterns
    --or  # Disjunction of patterns
    --not  # Negation of a pattern
    --[no-]all-match  # Require all patterns on the same line
    --[no-]quiet(-q)  # Do not print matches; use the exit status
    --index  # Opposite of --no-index
    --[no-]fixed-strings(-F)  # Interpret patterns as fixed strings
    --color[=]: string@[always never auto]  # Highlight matches
    --no-context  # Negate --context
    --no-threads  # Negate --threads
    --open-files-in-pager(-O)[=]: string@none  # Show matching files in the pager
    --no-open-files-in-pager  # Negate --open-files-in-pager
    --[no-]ext-grep  # Allow calling of grep(1) (ignored by this build)
    --no-max-count  # Negate --max-count
]

# EXPERIMENTAL: Rewrite history
export extern "git history" [
]

# Drop a commit from the history
export extern "git history drop" [
    commit: string@git-commits.name  # Commit to remove from the history
]

# Fix up a commit with the staged changes
export extern "git history fixup" [
    commit: string@git-commits.name  # Commit to fold the staged changes into
]

# Rewrite the commit message of a commit
export extern "git history reword" [
    commit: string@git-commits.name  # Commit whose message to edit
]

# Split a commit into two
export extern "git history split" [
    commit: string@git-commits.name  # Commit to split in two
    ...pathspec: path  # Paths that go into the first commit
]

# Create an empty Git repository or reinitialize an existing one
@alias [init-db]
export extern "git init" [
    directory?: path  # The directory to initialize
    --initial-branch(-b): string@none  # The initial branch name
    --[no-]bare  # Create a bare repository
    --template: path  # The template directory
    --separate-git-dir: path  # Put the git directory elsewhere
    --shared: string@none  # Share the repository
    --[no-]quiet(-q)  # Be quiet
    --object-format: string@[sha1 sha256]  # The object format
    --no-template  # Negate --template
    --no-separate-git-dir  # Negate --separate-git-dir
    --no-initial-branch  # Negate --initial-branch
    --no-object-format  # Negate --object-format
    --ref-format: string@[files reftable]  # Specify the reference format to use
    --no-ref-format  # Negate --ref-format
]

# Show commit logs
export extern "git log" [
    rev?: git-range  # Revision or range to list, like main, ^main or main..topic
    ...paths: path  # Limit the history to these paths
    --[no-]follow  # Follow the history beyond renames
    --grep: string@none  # Show commits matching a regular expression
    (
        --format[=]: string@$GIT_PRETTY_FORMATS  # Print each commit in this format
        | --pretty[=]: string@$GIT_PRETTY_FORMATS  # Print each commit in this format
    )*
    --date: string@$GIT_DATE_FORMATS  # Show dates in this format
    --oneline  # One line per commit
    --graph  # Draw the history as a graph
    --all  # Show the history of every ref
    --[no-]decorate  # Show the refs that point at each commit
    --author: string@none  # Show only the commits of an author
    --since: string@none  # Show only commits newer than a date
    --until: string@none  # Show only commits older than a date
    -S<string>: string@none  # Show commits that change the number of occurrences of a string
    (
        --patch(-p)  # Show the patch of each commit
        | --stat  # Show a diffstat for each commit
    )*
    --no-color  # Disable color output
    --reverse  # Show the oldest commits first
    --max-count(-n): string@none  # Show at most this many commits
    --abbrev-commit  # Show abbreviated commit hashes
    --first-parent  # Follow only the first parent
    --[no-]quiet(-q)  # Suppress diff output
    --[no-]source  # Show source
    --[no-]use-mailmap  # Use mail map file
    --[no-]mailmap  # Alias of --use-mailmap
    --clear-decorations  # Clear all previously-defined decoration filters
    --decorate-refs: string@none  # Only decorate refs that match <pattern>
    --no-decorate-refs  # Negate --decorate-refs
    --decorate-refs-exclude: string@none  # Do not decorate refs that match <pattern>
    --no-decorate-refs-exclude  # Negate --decorate-refs-exclude
    -L: path  # Trace the evolution of line range <start>,<end> or function :<funcname> in <file>
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
    --skip: string@none  # Skip number commits before starting to show the output
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --no-abbrev-commit  # Show the full commit object name
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --count  # Print a number stating how many commits would have been listed
]

# Run tasks to optimize Git repository data
export extern "git maintenance" [
]

# Run one or more maintenance tasks
export extern "git maintenance run" [
]

# Start running maintenance on the current repository
export extern "git maintenance start" [
]

# Halt the background maintenance schedule
export extern "git maintenance stop" [
]

# Add the current repository to the maintenance.repo config
export extern "git maintenance register" [
]

# Remove the current repository from background maintenance
export extern "git maintenance unregister" [
]

# Check whether maintenance needs to be run
export extern "git maintenance is-needed" [
]

# Join two or more development histories together
@at-most-one [--ff-only --no-ff]
@at-most-one [--abort --continue --quit]
@at-most-one [--ff --no-ff --ff-only]
export extern "git merge" [
    branch?: git-rev  # Branch or commit to merge into the current branch
    --[no-]edit(-e)  # Edit the commit message
    --no-ff  # Always create a merge commit
    --no-commit(-n)  # Apply the changes without committing
    --[no-]signoff  # Add a Signed-off-by trailer
    --ff  # Fast-forward if possible
    --[no-]continue  # Continue after resolving a conflict
    --[no-]abort  # Abort and restore the original state
    --[no-]quit  # Forget the merge in progress
    --strategy(-s): string@$GIT_MERGE_STRATEGIES  # Merge strategy
    -X: string@$GIT_MERGE_STRATEGY_OPTIONS  # Strategy-specific option
    --ff-only  # Refuse to merge unless a fast-forward
    --[no-]stat  # Show a diffstat at the end
    --[no-]verify  # Run the merge hooks
    --[no-]verbose(-v)  # Be verbose
    --[no-]summary  # (synonym to --stat)
    --[no-]compact-summary  # Show a compact-summary at the end of the merge
    --log[=]: string@none  # Add (at most <n>) entries from shortlog to merge commit message
    --no-log  # Negate --log
    --[no-]squash  # Create a single commit instead of doing a merge
    --commit  # Perform a commit if the merge succeeds (default)
    --cleanup: string@[strip whitespace verbatim scissors default]  # How to strip spaces and #comments from message
    --no-cleanup  # Negate --cleanup
    --[no-]rerere-autoupdate  # Update the index with reused conflict resolution if possible
    --[no-]verify-signatures  # Verify that the named commit has a valid GPG signature
    --no-strategy  # Negate --strategy
    --strategy-option: string@[ours theirs ignore-space-change ignore-all-space ignore-space-at-eol ignore-cr-at-eol renormalize no-renormalize find-renames find-renames= rename-threshold= subtree= diff-algorithm=patience diff-algorithm=minimal diff-algorithm=histogram diff-algorithm=myers]  # Option for selected merge strategy
    --no-strategy-option  # Negate --strategy-option
    --message(-m): string@none  # Merge commit message (for a non-fast-forward merge)
    --no-message  # Negate --message
    --file(-F): path  # Read message from file
    --into-name: string@none  # Use <name> instead of the real target
    --no-into-name  # Negate --into-name
    --[no-]quiet(-q)  # Be more quiet
    --[no-]allow-unrelated-histories  # Allow merging unrelated histories
    --[no-]progress  # Force progress reporting
    --gpg-sign(-S)[=]: string@none  # GPG sign commit
    --no-gpg-sign  # Negate --gpg-sign
    --[no-]autostash  # Automatically stash/stash pop before and after
    --[no-]overwrite-ignore  # Update ignored files (default)
]

# Move or rename a file, a directory, or a symlink
export extern "git mv" [
    ...paths: string@git-changed.path  # The sources, then the destination
    --[no-]force(-f)  # Move even if the destination exists
    --[no-]dry-run(-n)  # Show what would be moved
    --[no-]verbose(-v)  # Report each move
    -k  # Skip moves that would error
    --[no-]sparse  # Allow updating the index outside the sparse cone
]

# Add or inspect object notes
export extern "git notes" [
    --ref: string@git-full-refs.ref(kind: notes)  # Use notes from <notes-ref>
    --no-ref  # Negate --ref
]

# List the notes object for a given object, or all notes
export extern "git notes list" [
    object?: git-rev  # List the note of this object only
]

# Add notes for a given object
export extern "git notes add" [
    object?: git-rev  # Object to annotate (default: HEAD)
]

# Copy the notes for the first object onto the second object
export extern "git notes copy" [
    from_object: git-rev  # Object whose note to copy
    to_object: git-rev  # Object to copy the note to
]

# Append new message(s) to an existing note
export extern "git notes append" [
    object?: git-rev  # Object whose note to extend (default: HEAD)
]

# Edit the notes for a given object
export extern "git notes edit" [
    object?: git-rev  # Object whose note to edit (default: HEAD)
]

# Show the notes for a given object
export extern "git notes show" [
    object?: git-rev  # Object whose note to show (default: HEAD)
]

# Merge the given notes ref into the current notes ref
export extern "git notes merge" [
    notes_ref?: string@git-full-refs.ref(kind: notes)  # Notes ref to merge into the current one
]

# Remove the notes for given objects
export extern "git notes remove" [
    ...object: [revision: git-rev]  # Objects whose notes to remove (default: HEAD)
]

# Remove all notes for non-existing/unreachable objects
export extern "git notes prune" [
]

# Print the current notes ref
export extern "git notes get-ref" [
]

# Fetch from and integrate with another repository or a local branch
@at-most-one [--rebase --no-rebase]
@at-most-one [--ff-only --no-ff]
@at-most-one [--commit --no-commit]
@at-most-one [--ff --no-ff --ff-only]
export extern "git pull" [
    remote?: string@git-remote-list.remote  # The remote to pull from
    ...refspec: string@git-remote-branches.branch  # The branch or refspec to pull
    --rebase(-r)[=]: string@["false" "true" merges interactive]  # Rebase on top of the upstream
    --no-rebase  # Do not rebase
    --ff-only  # Refuse to merge unless a fast-forward
    --[no-]quiet(-q)  # Suppress output
    --[no-]verbose(-v)  # Be verbose
    --[no-]commit  # Commit the merge
    --[no-]edit(-e)  # Edit the merge commit message
    --cleanup: string@[strip whitespace verbatim scissors default]  # Message cleanup mode
    --ff  # Fast-forward if possible
    --no-ff  # Create a merge commit in all cases
    --[no-]gpg-sign(-S)  # GPG-sign the merge commit
    (
        --log: string@none  # Include messages from merged commits
        | --no-log  # Do not include merged commit messages
    )*
    --[no-]signoff  # Add a Signed-off-by trailer
    --[no-]stat(-n)  # Show a diffstat at the end
    --[no-]squash  # Produce the state as if a merge happened, without committing
    --[no-]verify  # Run the merge hooks
    --strategy(-s): string@$GIT_MERGE_STRATEGIES  # Merge strategy
    --strategy-option(-X): string@$GIT_MERGE_STRATEGY_OPTIONS  # Strategy-specific option
    --[no-]autostash  # Stash around the operation
    --[no-]allow-unrelated-histories  # Merge histories without a common ancestor
    --[no-]all  # Fetch all remotes
    --[no-]tags(-t)  # Fetch all tags
    --depth: string@none  # Limit fetching to this many commits
    --deepen: string@none  # Deepen the shallow boundary
    --jobs(-j): string@none  # Parallel fetching children
    --[no-]set-upstream  # Add an upstream reference
    --[no-]progress  # Force progress reporting
    --recurse-submodules[=]: string@[yes on-demand no]  # Control for recursive fetching of submodules
    --no-recurse-submodules  # Negate --recurse-submodules
    --[no-]compact-summary  # Show a compact-summary at the end of the merge
    --no-cleanup  # Negate --cleanup
    --[no-]verify-signatures  # Verify that the named commit has a valid GPG signature
    --no-strategy  # Negate --strategy
    --no-strategy-option  # Negate --strategy-option
    --[no-]append(-a)  # Append to .git/FETCH_HEAD instead of overwriting
    --upload-pack: path  # Path to upload pack on remote end
    --no-upload-pack  # Negate --upload-pack
    --[no-]force(-f)  # Force overwrite of local branch
    --[no-]prune(-p)  # Prune remote-tracking branches no longer on remote
    --no-jobs  # Negate --jobs
    --[no-]dry-run  # Dry run
    --[no-]keep(-k)  # Keep downloaded pack
    --no-depth  # Negate --depth
    --shallow-since: string@none  # Deepen history of shallow repository based on time
    --no-shallow-since  # Negate --shallow-since
    --shallow-exclude: string@git-refs.name  # Deepen history of shallow clone, excluding ref
    --no-shallow-exclude  # Negate --shallow-exclude
    --no-deepen  # Negate --deepen
    --unshallow  # Convert to a complete repository
    --[no-]update-shallow  # Accept refs that update .git/shallow
    --refmap: string@none  # Specify fetch refmap
    --server-option(-o): string@none  # Option to transmit
    --no-server-option  # Negate --server-option
    --[no-]ipv4(-4)  # Use IPv4 addresses only
    --[no-]ipv6(-6)  # Use IPv6 addresses only
    --negotiation-restrict: string@none  # Report that we have only objects reachable from this object
    --no-negotiation-restrict  # Negate --negotiation-restrict
    --negotiation-tip: string@git-refs.name  # Alias of --negotiation-restrict
    --no-negotiation-tip  # Negate --negotiation-tip
    --negotiation-include: string@none  # Ensure this ref is always sent as a negotiation have
    --no-negotiation-include  # Negate --negotiation-include
    --[no-]show-forced-updates  # Check for forced-updates on all updated branches
]

# Update remote refs along with associated objects
@at-most-one [--force --force-with-lease]
@at-most-one [--all --mirror --tags]
@at-most-one [--ipv4 --ipv6]
export extern "git push" [
    remote?: string@git-remote-list.remote  # The remote to push to
    ...refspec: string@git-push-sources.name  # What to push: a branch or tag (with --delete, a remote branch), or src:dst
    --[no-]all  # Push all refs
    --[no-]atomic  # Request an atomic transaction
    --[no-]delete(-d)  # Delete refs
    --[no-]dry-run(-n)  # Show what would be pushed
    --exec: string@none  # The receive-pack program
    --[no-]follow-tags  # Push missing but relevant tags
    --[no-]force-with-lease  # Require the old value of the ref
    --[no-]force(-f)  # Force updates
    --ipv4(-4)  # Use IPv4 only
    --ipv6(-6)  # Use IPv6 only
    --[no-]mirror  # Mirror all refs
    --no-verify  # Bypass the pre-push hook
    --[no-]porcelain  # Machine-readable output
    --[no-]progress  # Force progress reporting
    --[no-]prune  # Prune locally removed refs
    --push-option(-o): string@none  # An option to transmit
    --[no-]quiet(-q)  # Be quiet
    --receive-pack: string@none  # The receive-pack program
    --recurse-submodules: string@[check no on-demand only]  # Control recursive pushing
    --repo: string@none  # The repository
    --[no-]set-upstream(-u)  # Set the upstream for git pull/status
    --signed: string@["true" "false" if-asked]  # GPG-sign the push
    --[no-]tags  # Push tags
    --[no-]thin  # Use a thin pack
    --[no-]verbose(-v)  # Be verbose
    --no-repo  # Negate --repo
    --[no-]branches  # Alias of --all
    --[no-]force-if-includes  # Require remote updates to be integrated locally
    --no-recurse-submodules  # Negate --recurse-submodules
    --no-receive-pack  # Negate --receive-pack
    --no-exec  # Negate --exec
    --verify  # Opposite of --no-verify
    --no-signed  # Negate --signed
    --no-push-option  # Negate --push-option
]

# Compare two commit ranges (e.g. two versions of a branch)
export extern "git range-diff" [
    ...range: [range: git-range]  # Two ranges, or base rev1 rev2, or rev1...rev2
    --creation-factor: string@none  # Percentage by which creation is weighted
    --no-creation-factor  # Negate --creation-factor
    --no-dual-color  # Use simple diff colors
    --dual-color  # Opposite of --no-dual-color
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Passed to 'git log'
    --no-notes  # Negate --notes
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Passed to 'git log'
    --no-diff-merges  # Negate --diff-merges
    --max-memory: string@none  # Maximum memory for cost matrix (default 4G)
    --no-max-memory  # Negate --max-memory
    --[no-]remerge-diff  # Passed to 'git log'
    --[no-]left-only  # Only emit output related to the first range
    --[no-]right-only  # Only emit output related to the second range
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Generate diffs with <n> lines context
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
]

# Reapply commits on top of another base tip
@at-most-one [--continue --skip --abort --quit]
@at-most-one [--keep-base --root]
export extern "git rebase" [
    upstream?: git-rev  # Upstream to rebase onto (default: the configured upstream)
    branch?: string@git-refs.name(kind: branch)  # Branch to switch to first (default: the current one)
    --continue  # Continue the rebase
    --abort  # Abort and reset HEAD to the original branch
    --quit  # Abort but do not reset HEAD
    --interactive(-i)  # Rebase interactively
    --onto: string@git-refs.name  # The new base
    --[no-]autosquash  # Move fixup and squash commits into place
    --skip  # Skip the current commit
    --[no-]root  # Rebase from the root commit
    --exec(-x): string@none  # Run a command after each commit
    --empty: string@[drop keep stop]  # How to handle commits that become empty
    --[no-]keep-base  # Use the merge base as the new base
    --show-current-patch  # Show the current patch
    --[no-]fork-point  # Use the fork point
    --[no-]stat  # Show a diffstat
    --no-onto  # Negate --onto
    --no-verify  # Allow pre-rebase hook to run
    --verify  # Opposite of --no-verify
    --[no-]quiet(-q)  # Be quiet. implies --no-stat
    --[no-]verbose(-v)  # Display a diffstat of what changed upstream
    --trailer: string@none  # Add custom trailer(s)
    --no-trailer  # Negate --trailer
    --[no-]signoff  # Add a Signed-off-by trailer to each commit
    --[no-]committer-date-is-author-date  # Make committer date match author date
    --[no-]reset-author-date  # Ignore author date and use current date
    -C: string@none  # Passed to 'git apply'
    --[no-]ignore-whitespace  # Ignore changes in whitespace
    --whitespace: string@[nowarn warn fix error error-all]  # Passed to 'git apply'
    --no-whitespace  # Negate --whitespace
    --[no-]force-rebase(-f)  # Cherry-pick all commits, even if unchanged
    --no-ff  # Cherry-pick all commits, even if unchanged
    --ff  # Opposite of --no-ff
    --edit-todo  # Edit the todo list during an interactive rebase
    --apply  # Use apply strategies to rebase
    --merge(-m)  # Use merging strategies to rebase
    --[no-]rerere-autoupdate  # Update the index with reused conflict resolution if possible
    --[no-]update-refs  # Update branches that point to commits that are being rebased
    --gpg-sign(-S)[=]: string@none  # GPG-sign commits
    --no-gpg-sign  # Negate --gpg-sign
    --[no-]autostash  # Automatically stash/stash pop before and after
    --no-exec  # Negate --exec
    --rebase-merges(-r)[=]: string@[rebase-cousins no-rebase-cousins]  # Try to rebase merges instead of skipping them
    --no-rebase-merges  # Negate --rebase-merges
    --strategy(-s): string@[ort recursive resolve octopus ours subtree]  # Use the given merge strategy
    --no-strategy  # Negate --strategy
    --strategy-option(-X): string@[ours theirs ignore-space-change ignore-all-space ignore-space-at-eol ignore-cr-at-eol renormalize no-renormalize find-renames find-renames= rename-threshold= subtree= diff-algorithm=patience diff-algorithm=minimal diff-algorithm=histogram diff-algorithm=myers]  # Pass the argument through to the merge strategy
    --no-strategy-option  # Negate --strategy-option
    --[no-]reschedule-failed-exec  # Automatically re-schedule any `exec` that fails
    --[no-]reapply-cherry-picks  # Apply all changes, even those already present upstream
]

# Set `HEAD` or the index to a known state
@at-most-one [--soft --mixed --hard --merge --keep]
export extern "git reset" [
    commit?: git-rev  # Commit to reset to (default: HEAD)
    ...paths: string@git-changed.path  # Paths to reset in the index
    --
    ...pathspec: string@git-changed.path  # Paths to reset in the index (after --)
    --hard  # Reset HEAD, index and working tree
    --keep  # Reset HEAD but keep local changes
    --merge  # Reset HEAD, index and working tree
    --mixed  # Reset HEAD and index
    --soft  # Reset only HEAD
    --[no-]patch(-p)  # Choose hunks interactively
    --[no-]quiet(-q)  # Report only errors
    --pathspec-from-file: path  # Read pathspecs from a file
    --[no-]pathspec-file-nul  # Separate pathspecs by NUL in the file
    --no-refresh  # Skip refreshing the index
    (
        --recurse-submodules: string@[checkout reset]  # Control recursive updates of submodules
        | --no-recurse-submodules  # Do not recurse into submodules
    )*
    --refresh  # Opposite of --no-refresh
    --[no-]auto-advance  # Auto advance to the next file when selecting hunks interactively
    --unified(-U): string@none  # Generate diffs with <n> lines context
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --[no-]intent-to-add(-N)  # Record only the fact that removed paths will be added later
    --no-pathspec-from-file  # Negate --pathspec-from-file
]

# Restore working tree files
@at-most-one [--ours --theirs --merge]
@at-most-one [--staged --worktree]
export extern "git restore" [
    ...pathspecs: string@git-restorable.path  # The paths to restore
    --source(-s): git-rev  # Restore from this tree or commit (default: the index, or HEAD with --staged)
    --[no-]staged(-S)  # Restore the index
    --[no-]worktree(-W)  # Restore the working tree
    --[no-]patch(-p)  # Choose hunks interactively
    --[no-]quiet(-q)  # Suppress feedback messages
    --[no-]progress  # Force progress reporting
    --ours  # Use our version for unmerged files
    --theirs  # Use their version for unmerged files
    --[no-]merge(-m)  # Recreate the conflicted merge
    --conflict: string@[merge diff3 zdiff3]  # Conflict presentation
    --[no-]ignore-unmerged  # Leave unmerged files as they are
    --[no-]ignore-skip-worktree-bits  # Ignore sparse-checkout patterns
    --[no-]recurse-submodules  # Restore submodule contents
    --[no-]overlay  # Do not remove files missing from the source
    --pathspec-from-file: path  # Read pathspecs from a file
    --[no-]pathspec-file-nul  # Separate pathspecs by NUL in the file
    --no-source  # Negate --source
    --no-conflict  # Negate --conflict
    --unified(-U): string@none  # Generate diffs with <n> lines context
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --no-pathspec-from-file  # Negate --pathspec-from-file
]

# Revert some existing commits
@at-most-one [--continue --skip --abort --quit]
export extern "git revert" [
    ...commit: string@git-commits.name  # The commits to revert
    --no-commit(-n)  # Apply the inverse without committing
    --[no-]edit(-e)  # Edit the commit message
    --mainline(-m): string@none  # The parent number of the merge commit
    --[no-]signoff  # Add a Signed-off-by trailer
    --strategy(-s): string@$GIT_MERGE_STRATEGIES  # Merge strategy
    -X: string@$GIT_MERGE_STRATEGY_OPTIONS  # Strategy-specific option
    --continue  # Continue after resolving a conflict
    --skip  # Skip the current commit
    --abort  # Abort and restore the original state
    --quit  # Forget the revert in progress
    --cleanup: string@[strip whitespace verbatim scissors default]  # How to strip spaces and #comments from message
    --no-cleanup  # Negate --cleanup
    --commit  # Opposite of --no-commit
    --no-mainline  # Negate --mainline
    --[no-]rerere-autoupdate  # Update the index with reused conflict resolution if possible
    --no-strategy  # Negate --strategy
    --strategy-option: string@[ours theirs ignore-space-change ignore-all-space ignore-space-at-eol ignore-cr-at-eol renormalize no-renormalize find-renames find-renames= rename-threshold= subtree= diff-algorithm=patience diff-algorithm=minimal diff-algorithm=histogram diff-algorithm=myers]  # Option for merge strategy
    --no-strategy-option  # Negate --strategy-option
    --gpg-sign(-S)[=]: string@none  # GPG sign commit
    --no-gpg-sign  # Negate --gpg-sign
    --[no-]reference  # Use the 'reference' format to refer to commits
]

# Remove files from the working tree and from the index
@at-most-one [--cached --force]
export extern "git rm" [
    ...paths: string@git-changed.path  # The files to remove
    -r  # Remove directories recursively
    --[no-]force(-f)  # Override the up-to-date check
    --[no-]dry-run(-n)  # Remove nothing, only show
    --[no-]cached  # Remove from the index only
    --[no-]quiet(-q)  # Be quiet
    --[no-]ignore-unmatch  # Exit successfully even without matches
    --[no-]sparse  # Allow updating entries outside of the sparse-checkout cone
    --pathspec-from-file: path  # Read pathspec from file
    --no-pathspec-from-file  # Negate --pathspec-from-file
    --[no-]pathspec-file-nul  # With --pathspec-from-file, pathspec elements are separated with NUL character
]

# Summarize `git log` output
export extern "git shortlog" [
    ...revision_range: [range: git-range]  # Commits to summarize (default: HEAD)
    --[no-]committer(-c)  # Group by committer rather than author
    --[no-]numbered(-n)  # Sort output according to the number of commits per author
    --[no-]summary(-s)  # Suppress commit descriptions, only provides commit count
    --[no-]email(-e)  # Show the email address of each author
    -w[=]: string@none  # Linewrap output
    --group: string@none  # Group by field
    --no-group  # Negate --group
    --max-count: string@none  # Limit the number of commits to output
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --all  # Pretend all refs in refs/ and HEAD are listed on the command line
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --format[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --abbrev[=]: string@none  # Show object names with at least <n> hexdigits
    --no-abbrev  # Show full object names
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --date: string@[relative local iso iso8601 iso-strict iso8601-strict rfc rfc2822 short raw human unix default format: format-local:]  # Format for dates shown in human-readable form
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --follow  # Continue listing the history of a file beyond renames
    --count  # Print a number stating how many commits would have been listed
]

# Show various types of objects
@at-most-one [--stat --name-only --name-status]
export extern "git show" [
    object?: git-rev  # Object to show (default: HEAD)
    --stat  # Show a diffstat instead of the patch
    --name-only  # Show only the names of changed files
    --name-status  # Show names and kinds of change
    --format[=]: string@$GIT_PRETTY_FORMATS  # Print the commit in this format
    --no-color  # Disable color output
    --patch(-p)  # Show the patch
    --[no-]quiet(-q)  # Suppress the diff
    --[no-]source  # Show source
    --[no-]use-mailmap  # Use mail map file
    --[no-]mailmap  # Alias of --use-mailmap
    --clear-decorations  # Clear all previously-defined decoration filters
    --decorate-refs: string@none  # Only decorate refs that match <pattern>
    --no-decorate-refs  # Negate --decorate-refs
    --decorate-refs-exclude: string@none  # Do not decorate refs that match <pattern>
    --no-decorate-refs-exclude  # Negate --decorate-refs-exclude
    --decorate[=]: string@[short full auto no]  # Decorate options
    --no-decorate  # Negate --decorate
    -L: path  # Trace the evolution of line range <start>,<end> or function :<funcname> in <file>
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
    --max-count(-n): string@none  # Limit the number of commits to output
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --all  # Pretend all refs in refs/ and HEAD are listed on the command line
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --date: string@[relative local iso iso8601 iso-strict iso8601-strict rfc rfc2822 short raw human unix default format: format-local:]  # Format for dates shown in human-readable form
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --count  # Print a number stating how many commits would have been listed
]

# Reduce your working tree to a subset of tracked files
export extern "git sparse-checkout" [
]

# Enable the sparse-checkout setting (deprecated)
export extern "git sparse-checkout init" [
]

# Describe the directories or patterns in the sparse-checkout file
export extern "git sparse-checkout list" [
]

# Enable sparse-checkout and write a set of patterns
export extern "git sparse-checkout set" [
    ...dir: directory  # Directories (or patterns, with --no-cone) to check out
]

# Add directories or patterns to the sparse-checkout
export extern "git sparse-checkout add" [
    ...dir: directory  # Directories (or patterns, with --no-cone) to add
]

# Reapply the sparsity pattern rules to paths in the working tree
export extern "git sparse-checkout reapply" [
]

# Disable sparse-checkout and restore the full working tree
export extern "git sparse-checkout disable" [
]

# Check whether sparsity rules match one or more paths
export extern "git sparse-checkout check-rules" [
]

# Remove files outside the sparse-checkout definition
export extern "git sparse-checkout clean" [
]

# Stash the changes in a dirty working directory away
export extern "git stash" [
    --help(-h)  # Show help
]

# Save the local changes to a new stash entry
@at-most-one [--include-untracked --all]
@at-most-one [--keep-index --staged]
export extern "git stash push" [
    ...paths: string@git-changed.path  # Stash only these paths
    --patch(-p)  # Choose hunks to stash
    --message(-m): string@none  # Describe the stash
    --include-untracked(-u)  # Stash untracked files as well
    --all(-a)  # Stash ignored files as well
    --keep-index  # Leave the index as it is
    --staged  # Stash only the staged changes
]

# Apply a stash entry and remove it from the stash list
export extern "git stash pop" [
    stash?: string@git-stash-list.stash  # The stash to pop
    --index(-i)  # Restore the index as well
]

# List the stash entries
export extern "git stash list" [
    --format: string@none  # Format each entry
    --max-count(-n): string@none  # Show at most this many entries
]

# Show the changes recorded in a stash entry
@at-most-one [--patch --stat]
export extern "git stash show" [
    stash?: string@git-stash-list.stash  # The stash to show
    -U  # Show the diff
    --patch(-p)  # Show the changes as a patch
    --stat  # Show a diffstat instead of the patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
]

# Remove a stash entry
export extern "git stash drop" [
    stash?: string@git-stash-list.stash  # The stash to drop
]

# Like pop, but do not remove the state from the stash list
export extern "git stash apply" [
    stash?: string@git-stash-list.stash  # Stash entry (default: the latest)
]

# Create and check out a new branch starting from a stash entry
export extern "git stash branch" [
    branchname: string@none  # Name of the new branch
    stash?: string@git-stash-list.stash  # Stash entry (default: the latest)
]

# Save local modifications to a new stash entry (deprecated, use push)
export extern "git stash save" [
    message?: string@none  # Description of the stash entry
]

# Remove all the stash entries
export extern "git stash clear" [
]

# Store a stash entry created via git stash create
export extern "git stash store" [
    commit: git-rev  # Stash commit to store in the stash reflog
]

# Export the stash entries as a chain of commits
export extern "git stash export" [
    ...stash: string@git-stash-list.stash  # Stash entries to export (default: all)
]

# Import stash entries from a chain of commits
export extern "git stash import" [
    commit: git-rev  # Commit holding exported stash entries
]

# Show the working tree status
@at-most-one [--short --porcelain]
export extern "git status" [
    --[no-]verbose(-v)  # Be verbose
    --[no-]short(-s)  # Show the status concisely
    --porcelain[=]: string@[v1 v2]  # Machine-readable output
    --[no-]branch(-b)  # Show branch information
    --[no-]show-stash  # Show stash information
    --untracked-files(-u): string@[no normal all]  # Show untracked files
    --ignored: string@[traditional no matching]  # Show ignored files
    --[no-]null(-z)  # Terminate entries with NUL
    --[no-]renames  # Detect renames
    --find-renames: string@none  # Rename detection threshold
    --[no-]ahead-behind  # Show ahead and behind counts
    --no-porcelain  # Negate --porcelain
    --[no-]long  # Show status in long format (default)
    --no-untracked-files  # Negate --untracked-files
    --no-ignored  # Negate --ignored
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules, optional when: all, dirty, untracked. (Default: all)
    --no-ignore-submodules  # Negate --ignore-submodules
    --column[=]: string@[always never auto column row plain dense nodense]  # List untracked files in columns
    --no-column  # Negate --column
]

# Initialize, update or inspect submodules
export extern "git submodule" [
    --quiet(-q)  # Only print error messages
    --cached  # Use the commit stored in the index instead of the submodule HEAD
]

# Add the given repository as a submodule
export extern "git submodule add" [
    repository: string@none  # URL or relative path of the repository to add
    path?: path  # Where to put the submodule (default: from the URL)
    --branch(-b): string@none  # Branch of repository to add as submodule
    --force(-f)  # Allow adding an otherwise ignored submodule path
    --name: string@none  # Name of the new submodule
    --reference: path  # Reference repository
    --depth: string@none  # Create a shallow clone truncated to that many revisions
    --quiet(-q)  # Only print error messages
]

# Show the status of the submodules
export extern "git submodule status" [
    ...path: string@git-submodules.submodule  # Submodules (default: all)
    --cached  # Use the commit stored in the index
    --recursive  # Recurse into nested submodules
    --quiet(-q)  # Only print error messages
]

# Initialize the submodules recorded in the index
export extern "git submodule init" [
    ...path: string@git-submodules.submodule  # Submodules (default: all)
    --quiet(-q)  # Only print error messages
]

# Unregister the given submodules
export extern "git submodule deinit" [
    ...path: string@git-submodules.submodule  # Submodules (default: all)
    --force(-f)  # Unregister the submodule even if its working tree has local modifications
    --all  # Unregister all submodules
    --quiet(-q)  # Only print error messages
]

# Update the registered submodules to match the superproject
export extern "git submodule update" [
    ...path: string@git-submodules.submodule  # Submodules (default: all)
    --init  # Initialize all submodules for which git submodule init has not been called
    --filter: string@[blob:none blob:limit= tree:0 tree:1 sparse:oid= object:type=blob object:type=tree combine:]  # Use a partial clone filter when cloning
    --remote  # Use the status of the submodule's remote-tracking branch
    --no-fetch(-N)  # Do not fetch new objects from the remote site
    --force(-f)  # Throw away local changes in submodules when switching commits
    --checkout  # Check out the superproject's recorded commit in a detached HEAD
    --merge  # Merge the superproject's recorded commit into the submodule branch
    --rebase  # Rebase the submodule branch onto the superproject's recorded commit
    --recommend-shallow  # Use the shallow recommendation in .gitmodules
    --no-recommend-shallow  # Ignore the shallow recommendation in .gitmodules
    --reference: path  # Reference repository
    --dissociate  # Borrow objects from the reference repository only during the clone
    --recursive  # Recurse into nested submodules
    --depth: string@none  # Create a shallow clone truncated to that many revisions
    --jobs(-j): string@none  # Number of submodules fetched at the same time
    --single-branch  # Clone only one branch
    --no-single-branch  # Clone all branches
    --progress  # Force progress reporting
    --quiet(-q)  # Only print error messages
]

# Set the default remote tracking branch for the submodule
export extern "git submodule set-branch" [
    path: string@git-submodules.submodule  # Submodule to configure
    --default(-d)  # Remove the branch configuration and use the remote HEAD
    --branch(-b): string@none  # Branch to track
    --quiet(-q)  # Only print error messages
]

# Set the URL of the specified submodule
export extern "git submodule set-url" [
    path: string@git-submodules.submodule  # Submodule to configure
    newurl: string@none  # The new URL
    --quiet(-q)  # Only print error messages
]

# Show a commit summary between the given commit and the working tree/index
export extern "git submodule summary" [
    commit?: git-rev  # Compare with this commit (default: HEAD)
    ...path: string@git-submodules.submodule  # Submodules (default: all)
    --cached  # Use the commit stored in the index
    --files  # Compare the commit in the index with the submodule HEAD
    --summary-limit(-n): string@none  # Limit the summary size
    --quiet(-q)  # Only print error messages
]

# Evaluate an arbitrary shell command in each checked out submodule
export extern "git submodule foreach" [
    ...command: string@command  # Shell command to run in each submodule
    --recursive  # Recurse into nested submodules
    --quiet(-q)  # Only print error messages
]

# Synchronize submodules' remote URL configuration
export extern "git submodule sync" [
    ...path: string@git-submodules.submodule  # Submodules (default: all)
    --recursive  # Recurse into nested submodules
    --quiet(-q)  # Only print error messages
]

# Move the git directory of submodules into the superproject
export extern "git submodule absorbgitdirs" [
    ...path: string@git-submodules.submodule  # Submodules (default: all)
    --quiet(-q)  # Only print error messages
]

# Switch branches
@at-most-one [--create --force-create --detach]
@at-most-one [--track --no-track]
export extern "git switch" [
    branch?: string@git-refs.name(kind: branch)  # Branch to switch to (a commit, with --detach)
    start_point?: git-rev  # Where a new branch (-c) starts
    --create(-c): string@none  # Create a new branch
    --force-create(-C): string@none  # Create or reset a branch
    --[no-]detach(-d)  # Detach HEAD at a commit
    (
        --force(-f)  # Alias for --discard-changes
        | --discard-changes  # Throw away local modifications
    )*
    --[no-]guess  # Match a remote branch
    --[no-]ignore-other-worktrees  # Switch even if another worktree holds the ref
    --[no-]merge(-m)  # Merge local changes when switching
    --orphan: string@none  # Create a new orphaned branch
    --[no-]progress  # Report progress
    --[no-]quiet(-q)  # Suppress feedback messages
    --[no-]recurse-submodules  # Update submodules
    --[no-]track(-t)  # Set upstream configuration
    --no-create  # Negate --create
    --no-force-create  # Negate --force-create
    --no-discard-changes  # Negate --discard-changes
    --conflict: string@[merge diff3 zdiff3]  # Conflict style (merge, diff3, or zdiff3)
    --no-conflict  # Negate --conflict
    --no-force  # Negate --force
    --no-orphan  # Negate --orphan
    --[no-]overwrite-ignore  # Update ignored files (default)
]

# Create, list, delete or verify tags
@at-most-one [--list --delete --contains --no-contains --points-at]
@at-most-one [--merged --no-merged]
export extern "git tag" [
    tag?: string@git-refs.name(kind: tag)  # The tag to create, inspect or delete
    commit?: git-rev  # Commit to tag (default: HEAD)
    --delete(-d): string@git-refs.name(kind: tag)  # Delete a tag
    --[no-]annotate(-a)  # Make an annotated tag
    --message(-m): string@none  # The message of an annotated tag
    --list(-l)  # List the tags
    --[no-]force(-f)  # Replace an existing tag
    --contains: string@git-refs.name  # List tags that contain a commit
    --no-contains: string@git-refs.name  # List tags that do not contain a commit
    --points-at: string@git-refs.name  # List tags that point at an object
    --merged: string@git-refs.name(kind: branch)  # List tags merged into a branch
    --no-merged: string@git-refs.name(kind: branch)  # List tags not merged into a branch
    --sort: string@none  # Sort the listed tags
    --format: string@none  # Format the listed tags
    -n[=]: string@none  # Print <n> lines of each tag message
    --verify(-v)  # Verify tags
    --file(-F): path  # Read message from file
    --no-file  # Negate --file
    --trailer: string@none  # Add custom trailer(s)
    --no-trailer  # Negate --trailer
    --[no-]edit(-e)  # Force edit of tag message
    --[no-]sign(-s)  # Annotated and GPG-signed tag
    --cleanup: string@[strip whitespace verbatim scissors default]  # How to strip spaces and #comments from message
    --no-cleanup  # Negate --cleanup
    --local-user(-u): string@none  # Use another key to sign the tag
    --no-local-user  # Negate --local-user
    --[no-]create-reflog  # Create a reflog
    --column[=]: string@[always never auto column row plain dense nodense]  # Show tag list in columns
    --no-column  # Negate --column
    --[no-]omit-empty  # Do not output a newline after empty formatted refs
    --no-sort  # Negate --sort
    --no-points-at  # Negate --points-at
    --no-format  # Negate --format
    --color[=]: string@[always never auto]  # Respect format colors
    --no-color  # Negate --color
    --[no-]ignore-case(-i)  # Sorting and filtering are case insensitive
]

# Manage multiple working trees
export extern "git worktree" [
    --help(-h)  # Show help
]

# Create a worktree and check out a branch in it
@at-most-one [-b -B --detach]
export extern "git worktree add" [
    path: path  # The directory for the new worktree
    branch?: string@git-refs.name  # The branch or commit to check out
    --force(-f)  # Check out a branch already checked out elsewhere
    -b: string@none  # Create a new branch
    -B: string@none  # Create or reset a branch
    --detach(-d)  # Detach HEAD at a commit
    --[no-]checkout  # Populate the new worktree
    --lock  # Lock the new worktree
    --reason: string@none  # The reason for locking
    --quiet(-q)  # Suppress progress reporting
    --track  # Set up tracking
    --guess-remote  # Match the branch name with a remote-tracking branch
]

# List the worktrees
export extern "git worktree list" [
    --porcelain  # Machine-readable output
    --verbose(-v)  # Show extended annotations
    --expire: string@none  # Mark worktrees older than this as prunable
    -z  # Terminate records with NUL
]

# Lock a worktree so it is not pruned, moved or removed
export extern "git worktree lock" [
    worktree: string@git-worktree-list.worktree  # The worktree to lock
    --reason: string@none  # The reason for locking
]

# Move a worktree to a new location
export extern "git worktree move" [
    source: string@git-worktree-list.worktree  # The worktree to move
    destination: path  # The new location
    --force(-f)  # Move even when dirty or locked
    --dry-run(-n)  # Show what would be moved
]

# Prune worktree information whose directory is gone
export extern "git worktree prune" [
    --dry-run(-n)  # Do not remove, only show
    --verbose(-v)  # Report pruned worktrees
    --expire: string@none  # Expire worktrees older than this
]

# Remove a worktree
export extern "git worktree remove" [
    worktree: string@git-worktree-list.worktree  # The worktree to remove
    --force(-f)  # Remove even when dirty or locked
]

# Unlock a worktree
export extern "git worktree unlock" [
    worktree: string@git-worktree-list.worktree  # The worktree to unlock
]

# Repair worktree administrative files
export extern "git worktree repair" [
    ...path: directory  # Worktrees to repair (default: all)
]

# --- Ancillary Commands / Manipulators ------------------------------------------------------------

# Get and set repository or global options
@at-most-one [--global --local --system --worktree --file]
export extern "git config" [
    name?: string@git-config-keys.key  # A configuration key
    value?: oneof<string, bool, int, float>@none  # A configuration value
    --[no-]global(-g)  # Use the global configuration
    --[no-]local  # Use the repository configuration
    --[no-]system  # Use the system configuration
    --[no-]worktree  # Use the worktree configuration
    --file(-f): path  # Use this file
    --no-file  # Negate --file
    --blob: string@none  # Read config from given blob object
    --no-blob  # Negate --blob
    --get  # Get value: name [<value-pattern>]
    --get-all  # Get all values: key [<value-pattern>]
    --get-regexp  # Get values for regexp: name-regex [<value-pattern>]
    --get-urlmatch  # Get value specific for the URL: section[.var] URL
    --replace-all  # Replace all matching variables: name value [<value-pattern>]
    --add  # Add a new variable: name value
    --unset  # Remove a variable: name [<value-pattern>]
    --unset-all  # Remove all matches: name [<value-pattern>]
    --rename-section  # Rename section: old-name new-name
    --remove-section  # Remove a section: name
    --list(-l)  # List all
    --edit(-e)  # Open an editor
    --get-color  # Find the color configured: slot [<default>]
    --get-colorbool  # Find the color setting: slot [<stdout-is-tty>]
    --[no-]null(-z)  # Terminate values with NUL byte
    --[no-]name-only  # Show variable names only
    --[no-]show-origin  # Show origin of config (file, standard input, blob, command line)
    --[no-]show-scope  # Show scope of config (worktree, local, global, system, command)
    --[no-]show-names  # Show config keys in addition to their values
    --type(-t): string@[bool int bool-or-int bool-or-str path expiry-date color]  # Value is given this type
    --no-type  # Negate --type
    --bool  # Value is "true" or "false"
    --int  # Value is decimal number
    --bool-or-int  # Value is --bool or --int
    --bool-or-str  # Value is --bool or string
    --path  # Value is a path (file or directory name)
    --expiry-date  # Value is an expiry date
    --default: string@none  # With --get, use default value when missing entry
    --no-default  # Negate --default
    --comment: string@none  # Human-readable comment string (# will be prepended as needed)
    --no-comment  # Negate --comment
    --[no-]fixed-value  # Use string equality when comparing values to value pattern
    --[no-]includes  # Respect include directives on lookup
]

# List every variable set in the config files
@at-most-one [--global --local --system --worktree --file]
export extern "git config list" [
    --[no-]global(-g)  # Read the global configuration
    --[no-]local  # Read the repository configuration
    --[no-]system  # Read the system configuration
    --[no-]worktree  # Read the worktree configuration
    --file(-f): path  # Read this file
    --[no-]name-only  # List keys without their values
    --no-file  # Negate --file
    --blob: string@none  # Read config from given blob object
    --no-blob  # Negate --blob
    --[no-]null(-z)  # Terminate values with NUL byte
    --[no-]show-origin  # Show origin of config (file, standard input, blob, command line)
    --[no-]show-scope  # Show scope of config (worktree, local, global, system, command)
    --[no-]show-names  # Show config keys in addition to their values
    --type(-t): string@[bool int bool-or-int bool-or-str path expiry-date color]  # Value is given this type
    --no-type  # Negate --type
    --bool  # Value is "true" or "false"
    --int  # Value is decimal number
    --bool-or-int  # Value is --bool or --int
    --bool-or-str  # Value is --bool or string
    --path  # Value is a path (file or directory name)
    --expiry-date  # Value is an expiry date
    --[no-]includes  # Respect include directives on lookup
]

# Print the value of a variable
@at-most-one [--global --local --system --worktree --file]
export extern "git config get" [
    name: string@git-config-keys.key  # The key, as section.name
    --[no-]global(-g)  # Read the global configuration
    --[no-]local  # Read the repository configuration
    --[no-]system  # Read the system configuration
    --[no-]worktree  # Read the worktree configuration
    --file(-f): path  # Read this file
    --default: string@none  # Print this when the key is unset
    --[no-]all  # Print every value of a multi-valued key
    --no-file  # Negate --file
    --blob: string@none  # Read config from given blob object
    --no-blob  # Negate --blob
    --[no-]regexp  # Interpret the name as a regular expression
    --value: string@none  # Show config with values matching the pattern
    --no-value  # Negate --value
    --[no-]fixed-value  # Use string equality when comparing values to value pattern
    --url: string@none  # Show config matching the given URL
    --no-url  # Negate --url
    --[no-]null(-z)  # Terminate values with NUL byte
    --[no-]name-only  # Show variable names only
    --[no-]show-origin  # Show origin of config (file, standard input, blob, command line)
    --[no-]show-scope  # Show scope of config (worktree, local, global, system, command)
    --[no-]show-names  # Show config keys in addition to their values
    --type(-t): string@[bool int bool-or-int bool-or-str path expiry-date color]  # Value is given this type
    --no-type  # Negate --type
    --bool  # Value is "true" or "false"
    --int  # Value is decimal number
    --bool-or-int  # Value is --bool or --int
    --bool-or-str  # Value is --bool or string
    --path  # Value is a path (file or directory name)
    --expiry-date  # Value is an expiry date
    --[no-]includes  # Respect include directives on lookup
    --no-default  # Negate --default
]

# Set a variable
@at-most-one [--global --local --system --worktree --file]
export extern "git config set" [
    name: string@git-config-keys.key  # The key, as section.name
    value: oneof<string, bool, int, float>@none  # The value to store
    --[no-]global(-g)  # Write the global configuration
    --[no-]local  # Write the repository configuration
    --[no-]system  # Write the system configuration
    --[no-]worktree  # Write the worktree configuration
    --file(-f): path  # Write this file
    --type: string@[bool int bool-or-int path expiry color]  # Canonicalize the value as this type
    --[no-]all  # Replace every value of a multi-valued key
    --no-file  # Negate --file
    --blob: string@none  # Read config from given blob object
    --no-blob  # Negate --blob
    --no-type  # Negate --type
    --bool  # Value is "true" or "false"
    --int  # Value is decimal number
    --bool-or-int  # Value is --bool or --int
    --bool-or-str  # Value is --bool or string
    --path  # Value is a path (file or directory name)
    --expiry-date  # Value is an expiry date
    --value: string@none  # Show config with values matching the pattern
    --no-value  # Negate --value
    --[no-]fixed-value  # Use string equality when comparing values to value pattern
    --comment: string@none  # Human-readable comment string (# will be prepended as needed)
    --no-comment  # Negate --comment
    --[no-]append  # Add a new line without altering any existing values
]

# Remove a variable
@at-most-one [--global --local --system --worktree --file]
export extern "git config unset" [
    name: string@git-config-keys.key  # The key, as section.name
    --[no-]global(-g)  # Write the global configuration
    --[no-]local  # Write the repository configuration
    --[no-]system  # Write the system configuration
    --[no-]worktree  # Write the worktree configuration
    --file(-f): path  # Write this file
    --[no-]all  # Unset every value of a multi-valued key
    --no-file  # Negate --file
    --blob: string@none  # Read config from given blob object
    --no-blob  # Negate --blob
    --value: string@none  # Unset multi-valued config options with matching values
    --no-value  # Negate --value
    --[no-]fixed-value  # Use string equality when comparing values to value pattern
]

# Rename a section
@at-most-one [--global --local --system --file]
export extern "git config rename-section" [
    old_name: string@git-config-keys.key  # The section to rename
    new_name: string@none  # Its new name
    --[no-]global(-g)  # Write the global configuration
    --[no-]local  # Write the repository configuration
    --[no-]system  # Write the system configuration
    --file(-f): path  # Write this file
    --[no-]worktree  # Use per-worktree config file
    --no-file  # Negate --file
    --blob: string@none  # Read config from given blob object
    --no-blob  # Negate --blob
]

# Remove a section
@at-most-one [--global --local --system --file]
export extern "git config remove-section" [
    section: string@git-config-keys.key  # The section to remove
    --[no-]global(-g)  # Write the global configuration
    --[no-]local  # Write the repository configuration
    --[no-]system  # Write the system configuration
    --file(-f): path  # Write this file
    --[no-]worktree  # Use per-worktree config file
    --no-file  # Negate --file
    --blob: string@none  # Read config from given blob object
    --no-blob  # Negate --blob
]

# Open the config file in an editor
@at-most-one [--global --local --system --worktree --file]
export extern "git config edit" [
    --[no-]global(-g)  # Edit the global configuration
    --[no-]local  # Edit the repository configuration
    --[no-]system  # Edit the system configuration
    --[no-]worktree  # Edit the worktree configuration
    --file(-f): path  # Edit this file
    --no-file  # Negate --file
    --blob: string@none  # Read config from given blob object
    --no-blob  # Negate --blob
]

# Git data exporter
export extern "git fast-export" [
    ...rev: [range: git-range]  # Revisions to export (--all for everything)
    --progress: string@none  # Show progress after <n> objects
    --no-progress  # Negate --progress
    --signed-tags: string@none  # Select handling of signed tags
    --no-signed-tags  # Negate --signed-tags
    --signed-commits: string@none  # Select handling of signed commits
    --no-signed-commits  # Negate --signed-commits
    --tag-of-filtered-object: string@none  # Select handling of tags that tag filtered objects
    --no-tag-of-filtered-object  # Negate --tag-of-filtered-object
    --reencode: string@none  # Select handling of commit messages in an alternate encoding
    --no-reencode  # Negate --reencode
    --export-marks: path  # Dump marks to this file
    --no-export-marks  # Negate --export-marks
    --import-marks: path  # Import marks from this file
    --no-import-marks  # Negate --import-marks
    --import-marks-if-exists: path  # Import marks from this file if it exists
    --no-import-marks-if-exists  # Negate --import-marks-if-exists
    --[no-]fake-missing-tagger  # Fake a tagger when tags lack one
    --[no-]full-tree  # Output full tree for each commit
    --[no-]use-done-feature  # Use the done feature to terminate the stream
    --no-data  # Skip output of blob data
    --data  # Opposite of --no-data
    --refspec: string@none  # Apply refspec to exported refs
    --no-refspec  # Negate --refspec
    --[no-]anonymize  # Anonymize output
    --anonymize-map: string@none  # Convert <from> to <to> in anonymized output
    --[no-]reference-excluded-parents  # Reference parents which are not in fast-export stream by object id
    --[no-]show-original-ids  # Show original object ids of blobs/commits
    --[no-]mark-tags  # Label tags with mark ids
    --max-count(-n): string@none  # Limit the number of commits to output
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --all  # Pretend all refs in refs/ and HEAD are listed on the command line
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --format: string@none  # Pretty-print the commit logs in the given format
    --abbrev[=]: string@none  # Show object names with at least <n> hexdigits
    --no-abbrev  # Show full object names
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --date: string@[relative local iso iso8601 iso-strict iso8601-strict rfc rfc2822 short raw human unix default format: format-local:]  # Format for dates shown in human-readable form
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --follow  # Continue listing the history of a file beyond renames
    --count  # Print a number stating how many commits would have been listed
]

# Backend for fast Git data importers
export extern "git fast-import" [
    --date-format: string@none  # Format of the commit/tag dates
    --stats  # Display some basic statistics (objects, packfiles and memory)
    --quiet  # Disable the output shown by --stats
    --force  # Force updating modified existing branches
    --done  # Require a terminating 'done' command
    --max-pack-size: string@none  # Maximum size of each output pack file
    --big-file-threshold: string@none  # Maximum size of a blob that will be deltified
    --depth: string@none  # Maximum delta depth
    --active-branches: string@none  # Maximum number of branches to maintain active
    --import-marks: path  # Import marks from <file>
    --import-marks-if-exists: path  # Import marks from <file> if it exists
    --export-marks: path  # Dump marks to <file>
    --[no-]relative-marks  # Are --(import|export)-marks= paths relative to '.git/info/fast-import'?
    --rewrite-submodules-from: path  # Rewrite object IDs for submodule <name> from <filename>
    --rewrite-submodules-to: path  # Rewrite object IDs for submodule <name> to <filename>
    --signed-commits: string@none  # How to handle signed commits
    --signed-tags: string@none  # How to handle signed tags
]

# Rewrite branches
export extern "git filter-branch" [
    ...rev: [range: git-range]  # Revisions to rewrite (after --)
    --setup: string@none  # Setup command run once before the loop
    --subdirectory-filter: path  # Only look at the history which touches the given subdirectory
    --env-filter: string@none  # Filter for modifying the commit environment
    --tree-filter: string@none  # Filter for rewriting the tree and its contents
    --index-filter: string@none  # Filter for rewriting the index
    --parent-filter: string@none  # Filter for rewriting the commit's parent list
    --msg-filter: string@none  # Filter for rewriting the commit messages
    --commit-filter: string@none  # Filter for performing the commit
    --tag-name-filter: string@none  # Filter for rewriting tag names
    --original: string@none  # Namespace where the original commits will be stored
    -d: path  # Use this temporary directory for rewriting
    --force(-f)  # Start even if there is an existing temporary directory or backup
    --state-branch: string@none  # Load and store the mapping from old to new objects in this branch
    --prune-empty  # Remove commits that become empty
]

# Run merge conflict resolution tools to resolve merge conflicts
export extern "git mergetool" [
    ...file: string@git-unmerged.path  # Conflicted files to resolve (default: all)
    --tool(-t): string@[araxis bc bc3 bc4 codecompare deltawalker diffmerge diffuse ecmerge emerge examdiff guiffy gvimdiff kdiff3 kompare meld nvimdiff opendiff p4merge smerge tkdiff tortoisemerge vimdiff vscode winmerge xxdiff]  # Use the merge resolution program specified by <tool>
    --tool-help  # Print a list of merge tools that may be used with --tool
    --no-prompt(-y)  # Do not prompt before launching a merge resolution program
    --prompt  # Prompt before each invocation of the merge resolution program
    --gui(-g)  # Use the configured merge.guitool
    --no-gui  # Use the configured merge.tool
    -O: path  # Process files in the order specified in <orderfile>
]

# Pack heads and tags for efficient repository access
export extern "git pack-refs" [
    --[no-]all  # Pack everything
    --[no-]prune  # Prune loose refs (default)
    --[no-]auto  # Auto-pack refs as needed
    --include: string@none  # References to include
    --no-include  # Negate --include
    --exclude: string@none  # References to exclude
    --no-exclude  # Negate --exclude
]

# Prune all unreachable objects from the object database
export extern "git prune" [
    --[no-]dry-run(-n)  # Show what would be pruned
    --expire: string@none  # Expire objects older than this
    --[no-]progress  # Show progress
    --[no-]verbose(-v)  # Report every removed object
    --no-expire  # Negate --expire
    --[no-]exclude-promisor-objects  # Limit traversal to objects outside promisor packfiles
]

# Manage reflog information
export extern "git reflog" [
    ...ref: string@git-refs.name  # The reflog to show, such as HEAD or a branch
    --date: string@$GIT_DATE_FORMATS  # Show times in this format
    --all  # Show every ref, not just HEAD
    --no-color  # Disable color output
    --max-count(-n): string@none  # Show at most this many entries
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --format[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --count  # Print a number stating how many commits would have been listed
]

# Show the log of a reference
export extern "git reflog show" [
    ref?: git-rev  # Reference whose log to show (default: HEAD)
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
    --max-count(-n): string@none  # Limit the number of commits to output
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --all  # Pretend all refs in refs/ and HEAD are listed on the command line
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --format[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --date: string@[relative local iso iso8601 iso-strict iso8601-strict rfc rfc2822 short raw human unix default format: format-local:]  # Format for dates shown in human-readable form
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --count  # Print a number stating how many commits would have been listed
]

# List all references which have a reflog
export extern "git reflog list" [
]

# Check whether a ref has a reflog
export extern "git reflog exists" [
    ref: string@git-full-refs.ref  # Reference to check
]

# Write a new entry to the reflog of a reference
export extern "git reflog write" [
    ref: string@git-full-refs.ref  # Reference whose log to append to
    old_oid: git-rev  # Previous value of the reference
    new_oid: git-rev  # New value of the reference
    message: string@none  # Message of the entry
]

# Delete single entries from the reflog
export extern "git reflog delete" [
    ...entry: string@git-reflog.entry  # Entries to delete, like HEAD@{2}
]

# Remove the reflog of the given references completely
export extern "git reflog drop" [
    ...ref: string@git-full-refs.ref  # References whose log to delete
]

# Prune older reflog entries
export extern "git reflog expire" [
    ...ref: string@git-full-refs.ref  # References whose log to prune (or --all)
]

# Low-level access to refs
export extern "git refs" [
]

# Migrate ref store between different formats
export extern "git refs migrate" [
]

# Verify reference database consistency
export extern "git refs verify" [
]

# List references in the repository
export extern "git refs list" [
    ...pattern: string@git-full-refs.ref  # Only list references matching these patterns
]

# Check whether the given reference exists
export extern "git refs exists" [
    ref: string@git-full-refs.ref  # Reference to check
]

# Optimize references to improve repository performance
export extern "git refs optimize" [
]

# Create a reference
export extern "git refs create" [
    ref: string@none  # Reference to create, like refs/heads/topic
    new_value: git-rev  # Object it points to
]

# Delete a reference
export extern "git refs delete" [
    ref: string@git-full-refs.ref  # Reference to delete
    old_value?: git-rev  # Only delete it if it still points here
]

# Update a reference
export extern "git refs update" [
    ref: string@git-full-refs.ref  # Reference to update
    new_value: git-rev  # New value
    old_value?: git-rev  # Only update it if it still points here
]

# Manage set of tracked repositories
export extern "git remote" [
    --[no-]verbose(-v)  # Show the URLs of the remotes
]

# Add a remote
export extern "git remote add" [
    name: string@none  # The name of the new remote
    url: string@none  # The URL the remote fetches from
    --fetch(-f)  # Fetch after adding
    --tags  # Import every tag
    --mirror: string@[fetch push]  # Set up mirror refspecs
]

# Rename a remote and its tracking branches
export extern "git remote rename" [
    remote: string@git-remote-list.remote  # The remote to rename
    new_name: string@none  # The new name for the remote
]

# Remove a remote and its tracking branches
export extern "git remote remove" [
    remote: string@git-remote-list.remote  # The remote to remove
]

# Print the URLs of a remote
export extern "git remote get-url" [
    remote: string@git-remote-list.remote  # The remote to inspect
    --push  # Show the push URL
    --all  # Show every URL
]

# Change the URLs of a remote
@at-most-one [--add --delete]
export extern "git remote set-url" [
    remote: string@git-remote-list.remote  # The remote to set the URL for
    url: string@none  # The new URL
    --push  # Set the push URL
    --add  # Add a URL instead of replacing one
    --delete  # Delete a URL
]

# Remove the remote named <name>
export extern "git remote rm" [
    name: string@git-remote-list.remote  # Remote to remove
]

# Set or delete the default branch for the named remote
export extern "git remote set-head" [
    remote: string@git-remote-list.remote  # Remote whose default branch to set
    branch?: string@git-remote-branches.branch  # Its default branch (or --auto, --delete)
]

# Give some information about the remote <name>
export extern "git remote show" [
    ...name: string@git-remote-list.remote  # Remotes to describe
]

# Delete stale references associated with <name>
export extern "git remote prune" [
    ...name: string@git-remote-list.remote  # Remotes whose stale tracking branches to delete
]

# Fetch updates for remotes or remote groups
export extern "git remote update" [
    ...group_or_remote: string@git-remote-list.remote  # Remotes or remote groups to fetch
]

# Change the list of branches tracked by the named remote
export extern "git remote set-branches" [
    remote: string@git-remote-list.remote  # Remote to configure
    ...branch: string@git-remote-branches.branch  # Branches to track
]

# Pack unpacked objects in a repository
export extern "git repack" [
    -a  # Pack everything in a single pack
    -A  # Same as -a, and turn unreachable objects loose
    --[no-]cruft  # Same as -a, pack unreachable cruft objects separately
    --cruft-expiration: string@none  # With --cruft, expire objects older than this
    --no-cruft-expiration  # Negate --cruft-expiration
    --combine-cruft-below-size: string@none  # With --cruft, only repack cruft packs smaller than this
    --max-cruft-size: string@none  # With --cruft, limit the size of new cruft packs
    -d  # Remove redundant packs, and run git-prune-packed
    -f  # Pass --no-reuse-delta to git-pack-objects
    -F  # Pass --no-reuse-object to git-pack-objects
    --name-hash-version: string@none  # Specify the name hash version to use for grouping similar objects by path
    --no-name-hash-version  # Negate --name-hash-version
    --[no-]path-walk  # Pass --path-walk to git-pack-objects
    -n  # Do not run git-update-server-info
    --[no-]quiet(-q)  # Be quiet
    --[no-]local(-l)  # Pass --local to git-pack-objects
    --[no-]write-bitmap-index(-b)  # Write bitmap index
    --[no-]delta-islands(-i)  # Pass --delta-islands to git-pack-objects
    --unpack-unreachable: string@none  # With -A, do not loosen objects older than this
    --no-unpack-unreachable  # Negate --unpack-unreachable
    --[no-]keep-unreachable(-k)  # With -a, repack unreachable objects
    --window: string@none  # Size of the window used for delta compression
    --no-window  # Negate --window
    --window-memory: string@none  # Same as the above, but limit memory size instead of entries count
    --no-window-memory  # Negate --window-memory
    --depth: string@none  # Limits the maximum delta depth
    --no-depth  # Negate --depth
    --threads: string@none  # Limits the maximum number of threads
    --no-threads  # Negate --threads
    --max-pack-size: string@none  # Maximum size of each packfile
    --filter: string@[blob:none blob:limit= tree:0 tree:1 sparse:oid= object:type=blob object:type=tree combine:]  # Object filtering
    --no-filter  # Negate --filter
    --[no-]pack-kept-objects  # Repack objects in packs marked with .keep
    --keep-pack: string@none  # Do not repack this pack
    --no-keep-pack  # Negate --keep-pack
    --geometric(-g): string@none  # Find a geometric progression with factor <N>
    --no-geometric  # Negate --geometric
    --write-midx[=]: string@none  # Write a multi-pack index of the resulting packs
    --no-write-midx  # Negate --write-midx
    --expire-to: path  # Pack prefix to store a pack containing pruned objects
    --no-expire-to  # Negate --expire-to
    --filter-to: path  # Pack prefix to store a pack containing filtered out objects
    --no-filter-to  # Negate --filter-to
    --[no-]drop-filtered  # Delete filtered out objects (requires --filter)
    --[no-]dry-run  # Only show which objects would be dropped
]

# Create, list, delete refs to replace objects
export extern "git replace" [
    object?: git-rev  # Object to replace
    replacement?: git-rev  # Object to use in its place
    --list(-l)  # List replace refs
    --delete(-d)  # Delete replace refs
    --edit(-e)  # Edit existing object
    --graft(-g)  # Change a commit's parents
    --convert-graft-file  # Convert existing graft file
    --[no-]force(-f)  # Replace the ref if it exists
    --[no-]raw  # Do not pretty-print contents for --edit
    --format: string@none  # Use this format
    --no-format  # Negate --format
]

# --- Ancillary Commands / Interrogators -----------------------------------------------------------

# Annotate file lines with commit information
export extern "git annotate" [
    (revision: git-rev)?  # Annotate the file as of this revision (default: the working tree)
    --[no-]incremental  # Show blame entries as we find them, incrementally
    -b  # Do not show object names of boundary commits (Default: off)
    --[no-]root  # Do not treat root commits as boundaries (Default: off)
    --[no-]show-stats  # Show work cost statistics
    --[no-]progress  # Force progress reporting
    --[no-]score-debug  # Show output score for blame entries
    --[no-]show-name(-f)  # Show original filename (Default: auto)
    --[no-]show-number(-n)  # Show original linenumber (Default: off)
    --[no-]porcelain(-p)  # Show in a format designed for machine consumption
    --[no-]line-porcelain  # Show porcelain format with per-line commit information
    -c  # Use the same output mode as git-annotate (Default: off)
    -t  # Show raw timestamp (Default: off)
    -l  # Show long commit SHA1 (Default: off)
    -s  # Suppress author name and timestamp (Default: off)
    --[no-]show-email(-e)  # Show author email instead of name (Default: off)
    -w  # Ignore whitespace differences
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --ignore-rev: string@none  # Ignore <rev> when blaming
    --no-ignore-rev  # Negate --ignore-rev
    --ignore-revs-file: path  # Ignore revisions from <file>
    --no-ignore-revs-file  # Negate --ignore-revs-file
    --[no-]color-lines  # Color redundant metadata from previous line differently
    --[no-]color-by-age  # Color lines by age
    -S: path  # Use revisions from <file> instead of calling git-rev-list
    --contents: path  # Use <file>'s contents as the final image
    --no-contents  # Negate --contents
    -C[=]: string@none  # Find line copies within and across files
    -M[=]: string@none  # Find line movements within and across files
    -L: string@none  # Process only line range <start>,<end> or function :<funcname>
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --
    file: path  # The file to annotate
]

# Show what revision and author last modified each line of a file
@alias [pickaxe]
export extern "git blame" [
    (revision: git-rev)?  # Blame the file as of this revision (default: the working tree)
    --[no-]incremental  # Show blame entries as we find them, incrementally
    -b  # Do not show object names of boundary commits (Default: off)
    --[no-]root  # Do not treat root commits as boundaries (Default: off)
    --[no-]show-stats  # Show work cost statistics
    --[no-]progress  # Force progress reporting
    --[no-]score-debug  # Show output score for blame entries
    --[no-]show-name(-f)  # Show original filename (Default: auto)
    --[no-]show-number(-n)  # Show original linenumber (Default: off)
    --[no-]porcelain(-p)  # Show in a format designed for machine consumption
    --[no-]line-porcelain  # Show porcelain format with per-line commit information
    -c  # Use the same output mode as git-annotate (Default: off)
    -t  # Show raw timestamp (Default: off)
    -l  # Show long commit SHA1 (Default: off)
    -s  # Suppress author name and timestamp (Default: off)
    --[no-]show-email(-e)  # Show author email instead of name (Default: off)
    -w  # Ignore whitespace differences
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --ignore-rev: string@none  # Ignore <rev> when blaming
    --no-ignore-rev  # Negate --ignore-rev
    --ignore-revs-file: path  # Ignore revisions from <file>
    --no-ignore-revs-file  # Negate --ignore-revs-file
    --[no-]color-lines  # Color redundant metadata from previous line differently
    --[no-]color-by-age  # Color lines by age
    -S: path  # Use revisions from <file> instead of calling git-rev-list
    --contents: path  # Use <file>'s contents as the final image
    --no-contents  # Negate --contents
    -C[=]: string@none  # Find line copies within and across files
    -M[=]: string@none  # Find line movements within and across files
    -L: string@none  # Process only line range <start>,<end> or function :<funcname>
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --
    file: path  # The file to blame
]

# Collect information for user to file a bug report
export extern "git bugreport" [
    --diagnose[=]: string@none  # Create an additional zip archive of detailed diagnostics (default 'stats')
    --no-diagnose  # Negate --diagnose
    --output-directory(-o): path  # Specify a destination for the bugreport file(s)
    --no-output-directory  # Negate --output-directory
    --suffix(-s): string@none  # Specify a strftime format suffix for the filename(s)
    --no-suffix  # Negate --suffix
]

# Count unpacked number of objects and their disk consumption
export extern "git count-objects" [
    --[no-]verbose(-v)  # Be verbose
    --[no-]human-readable(-H)  # Print sizes in human readable format
]

# Generate a zip archive of diagnostic information
export extern "git diagnose" [
    --output-directory(-o): path  # Specify a destination for the diagnostics archive
    --no-output-directory  # Negate --output-directory
    --suffix(-s): string@none  # Specify a strftime format suffix for the filename
    --no-suffix  # Negate --suffix
    --mode: string@none  # Specify the content of the diagnostic archive
]

# Show changes using common diff tools
export extern "git difftool" [
    rev1?: git-range  # Commit or range to compare, like main or main...topic
    rev2?: git-rev  # Second commit to compare with the first
    ...paths: path  # Limit the diff to these paths
    --
    ...pathspec: path  # Limit the diff to these paths (after --, never a revision)
    --[no-]gui(-g)  # Use `diff.guitool` instead of `diff.tool`
    --[no-]dir-diff(-d)  # Perform a full-directory diff
    --no-prompt(-y)  # Do not prompt before launching a diff tool
    --[no-]symlinks  # Use symlinks in dir-diff mode
    --tool(-t): string@[araxis bc bc3 bc4 codecompare deltawalker diffmerge diffuse ecmerge emerge examdiff guiffy gvimdiff kdiff3 kompare meld nvimdiff opendiff p4merge smerge tkdiff tortoisemerge vimdiff vscode winmerge xxdiff]  # Use the specified diff tool
    --no-tool  # Negate --tool
    --[no-]tool-help  # Print a list of diff tools that may be used with `--tool`
    --[no-]trust-exit-code  # Make 'git-difftool' exit when an invoked diff tool returns a non-zero exit code
    --extcmd(-x): string@none  # Specify a custom command for viewing diffs
    --no-extcmd  # Negate --extcmd
    --no-index  # Passed to `diff`
    --index  # Opposite of --no-index
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
]

# Verifies the connectivity and validity of the objects in the database
@alias [fsck-objects]
export extern "git fsck" [
    ...object: [revision: git-rev]  # Objects to treat as heads (default: all references)
    --[no-]verbose(-v)  # Be verbose
    --[no-]unreachable  # Show unreachable objects
    --[no-]dangling  # Show dangling objects
    --[no-]tags  # Report tags
    --[no-]root  # Report root nodes
    --[no-]cache  # Make index objects head nodes
    --[no-]reflogs  # Make reflogs head nodes (default)
    --[no-]full  # Also consider packs and alternate objects
    --[no-]connectivity-only  # Check only connectivity
    --[no-]strict  # Enable more strict checking
    --[no-]lost-found  # Write dangling objects in .git/lost-found
    --[no-]progress  # Show progress
    --[no-]name-objects  # Show verbose names for reachable objects
    --[no-]references  # Check reference database consistency
]

# Display help information about Git
export extern "git help" [
    command?: string@git-help-topics.topic  # The subcommand to show help for
    --all(-a)  # Show every available command
    --[no-]web(-w)  # Show the help in a browser
    --[no-]man(-m)  # Show the manual page
    --[no-]info(-i)  # Show the Info page
    --[no-]external-commands  # Show external commands in --all
    --[no-]aliases  # Show aliases in --all
    --[no-]verbose(-v)  # Print command description
    --guides(-g)  # Print list of useful guides
    --user-interfaces  # Print list of user-facing repository, command and file interfaces
    --developer-interfaces  # Print list of file formats, protocols and other developer interfaces
    --config(-c)  # Print all configuration variable names
]

# Instantly browse your working repository in gitweb
export extern "git instaweb" [
    --[no-]local(-l)  # Only bind on 127.0.0.1
    --port(-p): string@none  # The port to bind to
    --no-port  # Negate --port
    --httpd(-d): string@none  # The command to launch
    --no-httpd  # Negate --httpd
    --browser(-b): string@none  # The browser to launch
    --no-browser  # Negate --browser
    --module-path(-m): string@none  # The module path (only needed for apache2)
    --no-module-path  # Negate --module-path
    --[no-]stop  # Stop the web server
    --[no-]start  # Start the web server
    --[no-]restart  # Restart the web server
]

# Perform merge without touching index or working tree
export extern "git merge-tree" [
    ...commit: [revision: git-rev]  # The two branches to merge (after --merge-base, the base)
    --write-tree  # Do a real merge instead of a trivial merge
    --trivial-merge  # Do a trivial merge only
    --[no-]messages  # Also show informational/conflict messages
    --quiet  # Suppress all output; only exit status wanted
    -z  # Separate paths with the NUL character
    --name-only  # List filenames without modes/oids/stages
    --allow-unrelated-histories  # Allow merging unrelated histories
    --stdin  # Perform multiple merges, one per line of input
    --merge-base: string@git-refs.name  # Specify a merge-base for the merge
    --no-merge-base  # Negate --merge-base
    --strategy-option(-X): string@[ours theirs ignore-space-change ignore-all-space ignore-space-at-eol ignore-cr-at-eol renormalize no-renormalize find-renames find-renames= rename-threshold= subtree= diff-algorithm=patience diff-algorithm=minimal diff-algorithm=histogram diff-algorithm=myers]  # Option for selected merge strategy
    --no-strategy-option  # Negate --strategy-option
]

# Reuse recorded resolution of conflicted merges
export extern "git rerere" [
    --rerere-autoupdate  # Register clean resolutions in index
]

# Reset the metadata used by rerere
export extern "git rerere clear" [
]

# Reset the conflict resolutions which rerere has recorded
export extern "git rerere forget" [
    ...pathspec: path  # Paths whose recorded resolution to forget
]

# Display diffs for the current state of the resolution
export extern "git rerere diff" [
]

# Print paths with conflicts whose resolution rerere will record
export extern "git rerere status" [
]

# Print paths with conflicts that have not been autoresolved by rerere
export extern "git rerere remaining" [
]

# Prune records of conflicted merges that occurred a long time ago
export extern "git rerere gc" [
]

# Show branches and their commits
export extern "git show-branch" [
    ...rev: [revision: git-rev]  # Branches and commits to show
    --[no-]all(-a)  # Show remote-tracking and local branches
    --[no-]remotes(-r)  # Show remote-tracking branches
    --color[=]: string@[always never auto]  # Color '*!+-' corresponding to the branch
    --no-color  # Negate --color
    --more[=]: string@none  # Show <n> more commits after the common ancestor
    --no-more  # Negate --more
    --[no-]list  # Synonym to more=-1
    --no-name  # Suppress naming strings
    --name  # Opposite of --no-name
    --[no-]current  # Include the current branch
    --[no-]sha1-name  # Name commits with their object names
    --[no-]merge-base  # Show possible merge bases
    --[no-]independent  # Show refs unreachable from any other ref
    --topo-order  # Show commits in topological order
    --[no-]topics  # Show only commits not on the first branch
    --[no-]sparse  # Show merges reachable from only one tip
    --date-order  # Topologically sort, maintaining date order where possible
    --reflog(-g)[=]: string@none  # Show <n> most recent ref-log entries starting at base
]

# Check the GPG signature of commits
export extern "git verify-commit" [
    ...commit: string@git-commits.name  # Commits whose signature to check
    --[no-]verbose(-v)  # Print commit contents
    --[no-]raw  # Print raw gpg status output
]

# Check the GPG signature of tags
export extern "git verify-tag" [
    ...tag: string@git-refs.name(kind: tag)  # Tags whose signature to check
    --[no-]verbose(-v)  # Print tag contents
    --[no-]raw  # Print raw gpg status output
    --format: string@none  # Format to use for the output
    --no-format  # Negate --format
]

# Display version information about Git
export extern "git version" [
    --[no-]build-options  # Also print build options
]

# Show logs with differences each commit introduces
export extern "git whatchanged" [
    rev?: git-range  # Revision or range to list, like main, ^main or main..topic
    ...paths: path  # Limit the history to these paths
    --
    ...pathspec: path  # Limit the history to these paths (after --, never a revision)
    --[no-]quiet(-q)  # Suppress diff output
    --[no-]source  # Show source
    --[no-]use-mailmap  # Use mail map file
    --[no-]mailmap  # Alias of --use-mailmap
    --clear-decorations  # Clear all previously-defined decoration filters
    --decorate-refs: string@none  # Only decorate refs that match <pattern>
    --no-decorate-refs  # Negate --decorate-refs
    --decorate-refs-exclude: string@none  # Do not decorate refs that match <pattern>
    --no-decorate-refs-exclude  # Negate --decorate-refs-exclude
    --decorate[=]: string@[short full auto no]  # Decorate options
    --no-decorate  # Negate --decorate
    -L: path  # Trace the evolution of line range <start>,<end> or function :<funcname> in <file>
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
    --max-count(-n): string@none  # Limit the number of commits to output
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --all  # Pretend all refs in refs/ and HEAD are listed on the command line
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --format[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --date: string@[relative local iso iso8601 iso-strict iso8601-strict rfc rfc2822 short raw human unix default format: format-local:]  # Format for dates shown in human-readable form
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --count  # Print a number stating how many commits would have been listed
]

# --- Interacting with Others ----------------------------------------------------------------------

# Generates a summary of pending changes
export extern "git request-pull" [
    start: git-rev  # Commit the changes start from
    url: string@none  # URL of the repository to pull from
    end?: git-rev  # Commit the changes end at (default: HEAD)
    -p  # Show patch text as well
]

# Send a collection of patches as emails
export extern "git send-email" [
    ...file: path  # Patch files or directories to send (or a revision list)
    --from: string@none  # Email From:
    --to: string@none  # Email To:
    --no-to  # Negate --to
    --cc: string@none  # Email Cc:
    --no-cc  # Negate --cc
    --bcc: string@none  # Email Bcc:
    --no-bcc  # Negate --bcc
    --subject: string@none  # Email "Subject:"
    --reply-to: string@none  # Email "Reply-To:"
    --in-reply-to: string@none  # Email "In-Reply-To:"
    --[no-]outlook-id-fix  # The SMTP host is an Outlook server that munges the Message-ID; retrieve it from the server
    --[no-]xmailer  # Add "X-Mailer:" header (default).
    --[no-]annotate  # Review each patch that will be sent in an editor.
    --compose  # Open an editor for introduction.
    --compose-encoding: string@none  # Encoding to assume for introduction.
    --8bit-encoding: string@none  # Encoding to assume 8bit mails if undeclared
    --transfer-encoding: string@["7bit" "8bit" quoted-printable base64 auto]  # Transfer encoding to use (quoted-printable, 8bit, base64)
    --[no-]mailmap  # Use mailmap file to map all email addresses to canonical real names and email addresses
    --envelope-sender: string@none  # Email envelope sender.
    --sendmail-cmd: string@none  # Command to run to send email.
    --smtp-server: string@none  # Outgoing SMTP server to use; the port is optional (default 'localhost')
    --smtp-server-option: string@none  # Outgoing SMTP server option to use.
    --smtp-server-port: string@none  # Outgoing SMTP server port.
    --smtp-user: string@none  # Username for SMTP-AUTH.
    --smtp-pass: string@none  # Password for SMTP-AUTH; not necessary.
    --smtp-encryption: string@none  # Tls or ssl; anything else disables.
    --smtp-ssl  # Deprecated. Use `--smtp-encryption ssl`.
    --smtp-ssl-cert-path: string@none  # Path to ca-certificates (either directory or file).
    --smtp-ssl-client-cert: string@none  # Path to the client certificate file
    --smtp-ssl-client-key: string@none  # Path to the private key file for the client certificate
    --smtp-domain: string@none  # The domain name sent to HELO/EHLO handshake
    --smtp-auth: string@none  # Space-separated list of allowed AUTH mechanisms, or "none" to disable authentication
    --no-smtp-auth  # Disable SMTP authentication; shorthand for `--smtp-auth=none`
    --smtp-debug: string@none  # Disable, enable Net::SMTP debug.
    --imap-sent-folder: string@none  # IMAP folder where a copy of the emails should be sent.
    --[no-]use-imap-only  # Only copy emails to the IMAP folder given by --imap-sent-folder instead of sending them
    --batch-size: string@none  # Send max <int> message per connection.
    --relogin-delay: string@none  # Delay <int> seconds between two successive login.
    --identity: string@none  # Use the sendemail.<id> options.
    --to-cmd: string@none  # Email To: via `<str> $patch_path`.
    --cc-cmd: string@none  # Email Cc: via `<str> $patch_path`.
    --header-cmd: string@none  # Add headers via `<str> $patch_path`.
    --no-header-cmd  # Disable any header command in use.
    --suppress-cc: string@[author self cc bodycc sob cccmd body all]  # Author, self, sob, cc, cccmd, body, bodycc, misc-by, all.
    --[no-]cc-cover  # Email Cc: addresses in the cover letter.
    --[no-]to-cover  # Email To: addresses in the cover letter.
    --[no-]signed-off-by-cc  # Send to Signed-off-by: addresses. Default on.
    --[no-]suppress-from  # Send to self. Default off.
    --[no-]chain-reply-to  # Chain In-Reply-To: fields. Default off.
    --[no-]thread  # Use In-Reply-To: field. Default on.
    --confirm: string@[always never auto cc compose]  # Confirm recipients before sending: auto, cc, compose, always or never
    --quiet  # Output one line of info per email.
    --dry-run  # Don't actually send the emails.
    --[no-]validate  # Perform patch sanity checks. Default on.
    --[no-]format-patch  # Understand any non-optional arguments as `git format-patch` ones
    --force  # Send even if safety checks would prevent it.
    --dump-aliases  # Dump configured aliases and exit.
    --translate-aliases  # Translate aliases read from standard input using the configured alias files
]

# --- Low-level Commands / Manipulators ------------------------------------------------------------

# Apply a patch to files and/or to the index
export extern "git apply" [
    ...patch: path  # Patches to apply (default: stdin)
    --exclude: path  # Don't apply changes matching the given path
    --include: path  # Apply changes matching the given path
    -p: string@none  # Remove <num> leading slashes from traditional diff paths
    --no-add  # Ignore additions made by the patch
    --add  # Opposite of --no-add
    --[no-]stat  # Instead of applying the patch, output diffstat for the input
    --[no-]numstat  # Show number of added and deleted lines in decimal notation
    --[no-]summary  # Instead of applying the patch, output a summary for the input
    --[no-]check  # Instead of applying the patch, see if the patch is applicable
    --[no-]index  # Make sure the patch is applicable to the current index
    --[no-]intent-to-add(-N)  # Mark new files with `git add --intent-to-add`
    --[no-]cached  # Apply a patch without touching the working tree
    --[no-]unsafe-paths  # Accept a patch that touches outside the working area
    --[no-]apply  # Also apply the patch (use with --stat/--summary/--check)
    --[no-]3way(-3)  # Attempt three-way merge, fall back on normal patch if that fails
    --ours  # For conflicts, use our version
    --theirs  # For conflicts, use their version
    --union  # For conflicts, use a union version
    --build-fake-ancestor: path  # Build a temporary index based on embedded index information
    --no-build-fake-ancestor  # Negate --build-fake-ancestor
    -z  # Paths are separated with NUL character
    -C: string@none  # Ensure at least <n> lines of context match
    --whitespace: string@[nowarn warn fix error error-all]  # Detect new or modified lines that have whitespace errors
    --no-whitespace  # Negate --whitespace
    --[no-]ignore-space-change  # Ignore changes in whitespace when finding context
    --[no-]ignore-whitespace  # Ignore changes in whitespace when finding context
    --[no-]reverse(-R)  # Apply the patch in reverse
    --[no-]unidiff-zero  # Don't expect at least one line of context
    --[no-]reject  # Leave the rejected hunks in corresponding *.rej files
    --[no-]allow-overlap  # Allow overlapping hunks
    --[no-]verbose(-v)  # Be more verbose
    --[no-]quiet(-q)  # Be more quiet
    --[no-]inaccurate-eof  # Tolerate incorrectly detected missing new-line at the end of file
    --[no-]recount  # Do not trust the line counts in the hunk headers
    --directory: string@none  # Prepend <root> to all filenames
    --no-directory  # Negate --directory
    --[no-]allow-empty  # Don't return error for empty patches
]

# Copy files from the index to the working tree
export extern "git checkout-index" [
    ...file: path  # Files to check out from the index (or -a)
    --[no-]all(-a)  # Check out all files in the index
    --[no-]ignore-skip-worktree-bits  # Do not skip files with skip-worktree set
    --[no-]force(-f)  # Force overwrite of existing files
    --[no-]quiet(-q)  # No warning for existing files and files not in index
    --no-create(-n)  # Don't checkout new files
    --create  # Opposite of --no-create
    --[no-]index(-u)  # Update stat information in the index file
    -z  # Paths are separated with NUL character
    --[no-]stdin  # Read list of paths from the standard input
    --[no-]temp  # Write the content to temporary files
    --prefix: string@none  # When creating files, prepend <string>
    --no-prefix  # Negate --prefix
    --stage: string@none  # Copy out the files from named stage
]

# Write and verify Git commit-graph files
export extern "git commit-graph" [
    --object-dir: path  # The object directory to store the graph
    --no-object-dir  # Negate --object-dir
]

# Read the commit-graph file and verify its contents
export extern "git commit-graph verify" [
]

# Write a commit-graph file
export extern "git commit-graph write" [
]

# Create a new commit object
export extern "git commit-tree" [
    tree: git-rev  # Tree object of the new commit
    -p: string@none  # Id of a parent commit object
    -m: string@none  # Commit message
    -F: path  # Read commit log message from file
    --gpg-sign(-S)[=]: string@none  # GPG sign commit
    --no-gpg-sign  # Negate --gpg-sign
]

# Compute object ID and optionally create an object from a file
export extern "git hash-object" [
    ...file: path  # Files to hash
    -t: string@none  # Object type
    -w  # Write the object into the object database
    --[no-]stdin  # Read the object from stdin
    --[no-]stdin-paths  # Read file names from stdin
    --no-filters  # Store file as is without filters
    --filters  # Opposite of --no-filters
    --[no-]literally  # Just hash any random garbage to create corrupt objects for debugging Git
    --path: path  # Process file as it were from this path
    --no-path  # Negate --path
]

# Run a three-way file merge
export extern "git merge-file" [
    current: path  # Our version, which receives the result
    base: path  # The common ancestor
    other: path  # Their version
    --[no-]stdout(-p)  # Send results to standard output
    --[no-]object-id  # Use object IDs instead of filenames
    --[no-]diff3  # Use a diff3 based merge
    --[no-]zdiff3  # Use a zealous diff3 based merge
    --[no-]ours  # For conflicts, use our version
    --[no-]theirs  # For conflicts, use their version
    --[no-]union  # For conflicts, use a union version
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --marker-size: string@none  # For conflicts, use this marker size
    --no-marker-size  # Negate --marker-size
    --[no-]quiet(-q)  # Do not warn about conflicts
    -L: string@none  # Set labels for file1/orig-file/file2
]

# Run a merge for files needing merging
export extern "git merge-index" [
    merge_program: path  # Program run for each unmerged file, like git-merge-one-file
    (-a | (file: path)+)  # -a for every unmerged file, or the files to merge
    -o  # Keep going after a failed merge instead of stopping at the first
    -q  # Do not complain about a failed merge program
]

# Creates a tag object with extra validation
export extern "git mktag" [
    --[no-]strict  # Enable more strict checking
]

# Build a tree-object from ls-tree formatted text
export extern "git mktree" [
    -z  # Input is NUL terminated
    --[no-]missing  # Allow missing objects
    --[no-]batch  # Allow creation of more than one tree
]

# Write and verify multi-pack-indexes
export extern "git multi-pack-index" [
    --object-dir: path  # Object directory containing set of packfile and pack-index pairs
    --no-object-dir  # Negate --object-dir
    --[no-]progress  # Force progress reporting
]

# Write a new multi-pack-index file
export extern "git multi-pack-index write" [
]

# Compact a range of incremental multi-pack-index layers
export extern "git multi-pack-index compact" [
]

# Verify the contents of the multi-pack-index file
export extern "git multi-pack-index verify" [
]

# Delete pack-files that are tracked by the multi-pack-index but unused
export extern "git multi-pack-index expire" [
]

# Create a new pack-file containing objects in small pack-files
export extern "git multi-pack-index repack" [
]

# Remove extra objects that are already in pack files
export extern "git prune-packed" [
    --[no-]dry-run(-n)  # Dry run
    --[no-]quiet(-q)  # Be quiet
]

# Reads tree information into the index
export extern "git read-tree" [
    ...tree_ish: [revision: git-rev]  # Trees to read (up to three, with -m)
    --index-output: path  # Write resulting index to <file>
    --[no-]empty  # Only empty the index
    --[no-]verbose(-v)  # Be verbose
    -m  # Perform a merge in addition to a read
    --[no-]trivial  # 3-way merge if no file level merging required
    --[no-]aggressive  # 3-way merge in presence of adds and removes
    --[no-]reset  # Same as -m, but discard unmerged entries
    --prefix: path  # Read the tree into the index under <subdirectory>/
    -u  # Update working tree with merge result
    --exclude-per-directory: string@none  # Allow explicitly ignored files to be overwritten
    -i  # Don't check the working tree after merging
    --[no-]dry-run(-n)  # Don't update the index or the work tree
    --no-sparse-checkout  # Skip applying sparse checkout filter
    --sparse-checkout  # Opposite of --no-sparse-checkout
    --[no-]debug-unpack  # Debug unpack-trees
    --recurse-submodules[=]: string@none  # Control recursive updating of submodules
    --no-recurse-submodules  # Negate --recurse-submodules
    --[no-]quiet(-q)  # Suppress feedback messages
]

# EXPERIMENTAL: Replay commits on a new base, works with bare repos too
export extern "git replay" [
    ...revision_range: [range: git-range]  # Commits to replay
    --[no-]contained  # Update all branches that point at commits in <revision-range>
    --onto: string@git-refs.name  # Replay onto given commit
    --advance: string@none  # Make replay advance given branch
    --revert: string@none  # Revert commits onto given branch
    --ref: string@none  # Reference to update with result
    --ref-action: string@none  # Control ref update behavior (update|print)
    --[no-]linearize  # Drop merge commits, replaying only non-merge commits
]

# Read, modify and delete symbolic refs
export extern "git symbolic-ref" [
    name: string@git-full-refs.ref  # Symbolic reference, like HEAD
    ref?: string@git-full-refs.ref  # Reference to point it to
    --[no-]quiet(-q)  # Suppress error message for non-symbolic (detached) refs
    --[no-]delete(-d)  # Delete symbolic ref
    --[no-]short  # Shorten ref output
    --[no-]recurse  # Recursively dereference (default)
    -m: string@none  # Reason of the update
]

# Register file contents in the working tree to the index
export extern "git update-index" [
    ...file: path  # Files to update in the index
    -q  # Continue refresh even when index needs update
    --[no-]ignore-submodules  # Refresh: ignore submodules
    --[no-]add  # Do not ignore new files
    --[no-]replace  # Let files replace directories and vice-versa
    --[no-]remove  # Notice files missing from worktree
    --[no-]unmerged  # Refresh even if index contains unmerged entries
    --refresh  # Refresh stat information
    --really-refresh  # Like --refresh, but ignore assume-unchanged setting
    --cacheinfo: path  # Add the specified entry to the index
    --chmod: string@[+x -x]  # Override the executable bit of the listed files
    --assume-unchanged  # Mark files as "not changing"
    --no-assume-unchanged  # Clear assumed-unchanged bit
    --skip-worktree  # Mark files as "index-only"
    --no-skip-worktree  # Clear skip-worktree bit
    --[no-]ignore-skip-worktree-entries  # Do not touch index-only entries
    --[no-]info-only  # Add to index only; do not add content to object database
    --[no-]force-remove  # Remove named paths even if present in worktree
    -z  # With --stdin: input lines are terminated by null bytes
    --stdin  # Read list of paths to be updated from standard input
    --index-info  # Add entries from standard input to the index
    --unresolve  # Repopulate stages #2 and #3 for the listed paths
    --again(-g)  # Only update entries that differ from HEAD
    --[no-]ignore-missing  # Ignore files missing from worktree
    --[no-]verbose  # Report actions to standard output
    --clear-resolve-undo  # (for porcelains) forget saved unresolved conflicts
    --index-version: string@none  # Write index in this format
    --no-index-version  # Negate --index-version
    --[no-]show-index-version  # Report on-disk index format version
    --[no-]split-index  # Enable or disable split index
    --[no-]untracked-cache  # Enable/disable untracked cache
    --[no-]test-untracked-cache  # Test if the filesystem supports untracked cache
    --[no-]force-untracked-cache  # Enable untracked cache without testing the filesystem
    --[no-]force-write-index  # Write out the index even if is not flagged as changed
    --[no-]fsmonitor  # Enable or disable file system monitor
    --fsmonitor-valid  # Mark files as fsmonitor valid
    --no-fsmonitor-valid  # Clear fsmonitor valid bit
]

# Update the object name stored in a ref safely
export extern "git update-ref" [
    ref: string@git-full-refs.ref  # Reference to update
    new_value?: git-rev  # New value
    old_value?: git-rev  # Only update it if it still points here
    -m: string@none  # Reason of the update
    -d  # Delete the reference
    --no-deref  # Update <refname> not the one it points to
    --deref  # Opposite of --no-deref
    -z  # Stdin has NUL-terminated arguments
    --[no-]stdin  # Read updates from stdin
    --[no-]create-reflog  # Create a reflog
    --[no-]batch-updates(-0)  # Batch reference updates
]

# Create a tree object from the current index
export extern "git write-tree" [
    --[no-]missing-ok  # Allow missing objects
    --prefix: string@none  # Write tree object for a subdirectory <prefix>
    --no-prefix  # Negate --prefix
]

# --- Low-level Commands / Interrogators -----------------------------------------------------------

# Provide contents or details of repository objects
export extern "git cat-file" [
    ...object: [revision: git-rev]  # Object to show (after its type, with a type)
    -e  # Check if <object> exists
    -p  # Pretty-print <object> content
    -t  # Show object type (one of 'blob', 'tree', 'commit', 'tag', ...)
    -s  # Show object size
    --[no-]use-mailmap  # Use mail map file
    --[no-]mailmap  # Alias of --use-mailmap
    --batch[=]: string@none  # Show full <object> or <rev> contents
    --batch-check[=]: string@none  # Like --batch, but don't emit <contents>
    -Z  # Stdin and stdout is NUL-terminated
    --batch-command[=]: string@none  # Read commands from stdin
    --batch-all-objects  # With --batch[-check]: ignores stdin, batches all known objects
    --[no-]buffer  # Buffer --batch output
    --[no-]follow-symlinks  # Follow in-tree symlinks
    --[no-]unordered  # Do not order objects before emitting them
    --textconv  # Run textconv on object's content
    --filters  # Run filters on object's content
    --path: string@none  # Use a <path> for (--textconv | --filters); Not with 'batch'
    --no-path  # Negate --path
    --filter: string@[blob:none blob:limit= tree:0 tree:1 sparse:oid= object:type=blob object:type=tree combine:]  # Object filtering
    --no-filter  # Negate --filter
]

# Find commits yet to be applied to upstream
export extern "git cherry" [
    upstream?: string@git-refs.name  # Upstream branch, defaulting to HEAD's upstream
    head?: string@git-refs.name  # Working branch, defaulting to HEAD
    limit?: string@git-commits.name  # Do not report commits up to and including this one
    --[no-]verbose(-v)  # Show the commit subjects next to the hashes
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
]

# Compares files in the working tree and the index
export extern "git diff-files" [
    ...path: path  # Only compare these paths
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
]

# Compare a tree to the working tree or index
export extern "git diff-index" [
    tree_ish?: git-rev  # Tree to compare with
    ...path: path  # Only compare these paths
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
]

# Compare the content and mode of provided blob pairs
export extern "git diff-pairs" [
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Generate diffs with <n> lines context
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
]

# Compares the content and mode of blobs found via two tree objects
export extern "git diff-tree" [
    tree_ish?: git-rev  # Tree or commit to compare (alone, with its parents)
    other_tree_ish?: git-rev  # Second tree or commit to compare with the first
    ...paths: path  # Limit the comparison to these paths
    --patch(-p)  # Generate patch
    --no-patch(-s)  # Suppress diff output
    -u  # Generate patch
    --unified(-U)[=]: string@none  # Generate diffs with <n> lines context
    --[no-]function-context(-W)  # Show the whole function as context lines
    --raw  # Generate the diff in raw format
    --patch-with-raw  # Synonym for '-p --raw'
    --patch-with-stat  # Synonym for '-p --stat'
    --numstat  # Machine friendly --stat
    --shortstat  # Output only the last line of --stat
    --dirstat(-X)[=]: string@none  # Output the distribution of relative amount of changes for each sub-directory
    --cumulative  # Synonym for --dirstat=cumulative
    --dirstat-by-file[=]: string@none  # Synonym for --dirstat=files,<param1>,<param2>...
    --check  # Warn if changes introduce conflict markers or whitespace errors
    --summary  # Condensed summary such as creations, renames and mode changes
    --name-only  # Show only names of changed files
    --name-status  # Show only names and status of changed files
    --stat[=]: string@none  # Generate diffstat
    --stat-width: string@none  # Generate diffstat with a given width
    --stat-name-width: string@none  # Generate diffstat with a given name width
    --stat-graph-width: string@none  # Generate diffstat with a given graph width
    --stat-count: string@none  # Generate diffstat with limited lines
    --[no-]compact-summary  # Generate compact summary in diffstat
    --binary  # Output a binary diff that can be applied
    --[no-]full-index  # Show full pre- and post-image object names on the "index" lines
    --color[=]: string@[always never auto]  # Show colored diff
    --no-color  # Negate --color
    --ws-error-highlight: string@[context old new all default none]  # Highlight whitespace errors in the 'context', 'old' or 'new' lines in the diff
    -z  # Do not munge pathnames and use NULs as output field terminators in --raw or --numstat
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --src-prefix: string@none  # Show the given source prefix instead of "a/"
    --dst-prefix: string@none  # Show the given destination prefix instead of "b/"
    --line-prefix: string@none  # Prepend an additional prefix to every line of output
    --no-prefix  # Do not show any source or destination prefix
    --default-prefix  # Use default prefixes a/ and b/
    --inter-hunk-context: string@none  # Show context between diff hunks up to the specified number of lines
    --output-indicator-new: string@none  # Specify the character to indicate a new line instead of '+'
    --output-indicator-old: string@none  # Specify the character to indicate an old line instead of '-'
    --output-indicator-context: string@none  # Specify the character to indicate a context instead of ' '
    --break-rewrites(-B)[=]: string@none  # Break complete rewrite changes into pairs of delete and create
    --find-renames(-M)[=]: string@none  # Detect renames
    --irreversible-delete(-D)  # Omit the preimage for deletes
    --find-copies(-C)[=]: string@none  # Detect copies
    --[no-]find-copies-harder  # Use unmodified files as source to find copies
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Use empty blobs as rename source
    --[no-]follow  # Continue listing the history of a file beyond renames
    -l: string@none  # Limit to cheap rename/copy detection if the number of rename/copy targets exceeds this value
    --minimal  # Produce the smallest possible diff
    --ignore-all-space(-w)  # Ignore whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore changes in whitespace at EOL
    --ignore-cr-at-eol  # Ignore carrier-return at the end of line
    --ignore-blank-lines  # Ignore changes whose lines are all blank
    --ignore-matching-lines(-I): string@none  # Ignore changes whose all lines match <regex>
    --no-ignore-matching-lines  # Negate --ignore-matching-lines
    --[no-]indent-heuristic  # Heuristic to shift diff hunk boundaries for easy reading
    --patience  # Generate diff using the "patience diff" algorithm
    --histogram  # Generate diff using the "histogram diff" algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Choose a diff algorithm
    --anchored: string@none  # Generate diff using the "anchored diff" algorithm
    --word-diff[=]: string@[color plain porcelain none]  # Show word diff, using <mode> to delimit changed words
    --word-diff-regex: string@none  # Use <regex> to decide what a word is
    --color-words[=]: string@none  # Equivalent to --word-diff=color --word-diff-regex=<regex>
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Moved lines of code are colored differently
    --no-color-moved  # Negate --color-moved
    --color-moved-ws: string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]  # How white spaces are ignored in --color-moved
    --no-color-moved-ws  # Negate --color-moved-ws
    --relative[=]: string@none  # When run from subdir, exclude changes outside and show relative paths
    --no-relative  # Negate --relative
    --[no-]text(-a)  # Treat all files as text
    -R  # Swap two inputs, reverse the diff
    --[no-]exit-code  # Exit with 1 if there were differences, 0 otherwise
    --[no-]quiet  # Disable all output of the program
    --[no-]ext-diff  # Allow an external diff helper to be executed
    --[no-]textconv  # Run external text conversion filters when comparing binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore changes to submodules in the diff generation
    --submodule[=]: string@[short log diff]  # Specify how differences in submodules are shown
    --ita-invisible-in-index  # Hide 'git add -N' entries from the index
    --ita-visible-in-index  # Treat 'git add -N' entries as real in the index
    -S<string>: string@none  # Look for differences that change the number of occurrences of the specified string
    -G<regex>: string@none  # Look for differences that change the number of occurrences of the specified regex
    --pickaxe-all  # Show all changes in the changeset with -S or -G
    --pickaxe-regex  # Treat <string> in -S as extended POSIX regular expression
    -O: path  # Control the order in which files appear in the output
    --rotate-to: path  # Show the change in the specified path first
    --skip-to: path  # Skip the output to the specified path
    --find-object: string@git-refs.name  # Look for differences that change the number of occurrences of the specified object
    --diff-filter: string@none  # Select files by diff type
    --max-depth: string@none  # Maximum tree depth to recurse
    --output: path  # Output to a specific file
    -r  # Diff recursively
    -c  # Show combined diff for merge commits
    --cc  # Show combined diff for merge commits removing uninteresting hunks
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    --root  # Include the initial commit as diff against /dev/null
]

# Output information on each ref
export extern "git for-each-ref" [
    ...pattern: string@git-full-refs.ref  # Only show references matching these patterns
    --[no-]shell(-s)  # Quote placeholders suitably for shells
    --[no-]perl(-p)  # Quote placeholders suitably for perl
    --[no-]python  # Quote placeholders suitably for python
    --[no-]tcl  # Quote placeholders suitably for Tcl
    --[no-]omit-empty  # Do not output a newline after empty formatted refs
    --count: string@none  # Show only <n> matched refs
    --no-count  # Negate --count
    --format: string@none  # Format to use for the output
    --no-format  # Negate --format
    --start-after: string@none  # Start iteration after the provided marker
    --no-start-after  # Negate --start-after
    --color[=]: string@[always never auto]  # Respect format colors
    --no-color  # Negate --color
    --exclude: string@none  # Exclude refs which match pattern
    --no-exclude  # Negate --exclude
    --sort: string@[refname -refname committerdate -committerdate creatordate -creatordate authordate -authordate taggerdate -taggerdate version:refname -version:refname objectsize -objectsize objecttype upstream HEAD]  # Field name to sort on
    --no-sort  # Negate --sort
    --points-at: string@git-refs.name  # Print only refs which points at the given object
    --no-points-at  # Negate --points-at
    --merged: string@git-refs.name  # Print only refs that are merged
    --no-merged: string@git-refs.name  # Print only refs that are not merged
    --contains: string@git-commits.name  # Print only refs which contain the commit
    --no-contains: string@git-commits.name  # Print only refs which don't contain the commit
    --[no-]ignore-case  # Sorting and filtering are case insensitive
    --[no-]stdin  # Read reference patterns from stdin
    --[no-]include-root-refs  # Also include HEAD ref and pseudorefs
]

# Run a Git command on a list of repositories
export extern "git for-each-repo" [
    ...git_command: string@none  # The git command and its arguments to run in each repository, without `git`
    --config: string@none  # Config key storing a list of repository paths
    --no-config  # Negate --config
    --[no-]keep-going  # Keep going even if command fails in a repository
]

# EXPERIMENTAL: Pretty format revisions on demand
export extern "git format-rev" [
    --format[=]: string@$GIT_PRETTY_FORMATS  # Pretty format to use
    --no-format  # Negate --format
    --stdin-mode: string@[revs objects]  # How revs are processed
    --no-stdin-mode  # Negate --stdin-mode
    --notes: string@git-full-refs.ref(kind: notes)  # Display notes for pretty format
    --no-notes  # Negate --notes
    --null(-z)  # Use NUL for input and output termination
    --[no-]null-input  # Use NUL for input termination
    --[no-]null-output  # Use NUL for output termination
]

# EXPERIMENTAL: Show when files were last modified
export extern "git last-modified" [
    rev?: git-range  # Revision or range to search (default: HEAD)
    ...paths: path  # Only report these paths
    --
    ...pathspec: path  # Only report these paths (after --, never a revision)
    --[no-]recursive(-r)  # Recurse into subtrees
    --[no-]show-trees(-t)  # Show tree entries when recursing into subtrees
    --max-depth: string@none  # Maximum tree depth to recurse
    -z  # Lines are separated with NUL character
    --max-count(-n): string@none  # Limit the number of commits to output
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --all  # Pretend all refs in refs/ and HEAD are listed on the command line
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --format: string@none  # Pretty-print the commit logs in the given format
    --abbrev[=]: string@none  # Show object names with at least <n> hexdigits
    --no-abbrev  # Show full object names
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --date: string@[relative local iso iso8601 iso-strict iso8601-strict rfc rfc2822 short raw human unix default format: format-local:]  # Format for dates shown in human-readable form
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    --log-size  # Include a line with the log message length in bytes
    --follow  # Continue listing the history of a file beyond renames
    --count  # Print a number stating how many commits would have been listed
]

# Show information about files in the index and the working tree
export extern "git ls-files" [
    ...file: path  # Only list these files
    -z  # Separate paths with the NUL character
    -t  # Identify the file status with tags
    -v  # Use lowercase letters for 'assume unchanged' files
    -f  # Use lowercase letters for 'fsmonitor clean' files
    --[no-]cached(-c)  # Show cached files in the output (default)
    --[no-]deleted(-d)  # Show deleted files in the output
    --[no-]modified(-m)  # Show modified files in the output
    --[no-]others(-o)  # Show other files in the output
    --[no-]ignored(-i)  # Show ignored files in the output
    --[no-]stage(-s)  # Show staged contents' object name in the output
    --[no-]killed(-k)  # Show files on the filesystem that need to be removed
    --[no-]directory  # Show 'other' directories' names only
    --[no-]eol  # Show line endings of files
    --[no-]empty-directory  # Don't show empty directories
    --[no-]unmerged(-u)  # Show unmerged files in the output
    --[no-]resolve-undo  # Show resolve-undo information
    --exclude(-x): string@none  # Skip files matching pattern
    --exclude-from(-X): path  # Read exclude patterns from <file>
    --exclude-per-directory: path  # Read additional per-directory exclude patterns in <file>
    --no-exclude-per-directory  # Negate --exclude-per-directory
    --exclude-standard  # Add the standard git exclusions
    --full-name  # Make the output relative to the project top directory
    --[no-]recurse-submodules  # Recurse through submodules
    --[no-]error-unmatch  # If any <file> is not in the index, treat this as an error
    --with-tree: string@none  # Pretend that paths removed since <tree-ish> are still present
    --no-with-tree  # Negate --with-tree
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --[no-]debug  # Show debugging data
    --[no-]deduplicate  # Suppress duplicate entries
    --[no-]sparse  # Show sparse directories in the presence of a sparse index
    --format: string@none  # Format to use for the output
]

# List references in a remote repository
export extern "git ls-remote" [
    remote?: string@git-remote-list.remote  # Remote or URL to list
    ...patterns: string@none  # Only show references matching these patterns
    --[no-]quiet(-q)  # Do not print remote URL
    --upload-pack: string@none  # Path of git-upload-pack on the remote host
    --no-upload-pack  # Negate --upload-pack
    --[no-]tags(-t)  # Limit to tags
    --[no-]branches(-b)  # Limit to branches
    --[no-]refs  # Do not show peeled tags
    --[no-]get-url  # Take url.<base>.insteadOf into account
    --sort: string@[refname -refname committerdate -committerdate creatordate -creatordate authordate -authordate taggerdate -taggerdate version:refname -version:refname objectsize -objectsize objecttype upstream HEAD]  # Field name to sort on
    --no-sort  # Negate --sort
    --[no-]exit-code  # Exit with exit code 2 if no matching refs are found
    --[no-]symref  # Show underlying ref in addition to the object pointed by it
    --server-option(-o): string@none  # Option to transmit
    --no-server-option  # Negate --server-option
]

# List the contents of a tree object
export extern "git ls-tree" [
    tree_ish: git-rev  # Tree to list
    ...path: path  # Only list these paths
    -d  # Only show trees
    -r  # Recurse into subtrees
    -t  # Show trees when recursing
    -z  # Terminate entries with NUL byte
    --long(-l)  # Include object size
    --name-only  # List only filenames
    --name-status  # List only filenames
    --object-only  # List only objects
    --[no-]full-name  # Use full path names
    --[no-]full-tree  # List entire tree; not just current directory (implies --full-name)
    --format: string@none  # Format to use for the output
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
]

# Find as good common ancestors as possible for a merge
export extern "git merge-base" [
    ...commit: [revision: git-rev]  # Commits to find a common ancestor of
    --[no-]all(-a)  # Output all common ancestors
    --octopus  # Find ancestors for a single n-way merge
    --independent  # List revs not reachable from others
    --is-ancestor  # Is the first one ancestor of the other?
    --fork-point  # Find where <commit> forked from reflog of <ref>
]

# Find symbolic names for given revs
export extern "git name-rev" [
    ...commit: [revision: git-rev]  # Commits to name
    --[no-]name-only  # Print only ref-based names (no object names)
    --[no-]tags  # Only use tags to name the commits
    --refs: string@none  # Only use refs matching <pattern>
    --no-refs  # Negate --refs
    --exclude: string@none  # Ignore refs matching <pattern>
    --no-exclude  # Negate --exclude
    --[no-]all  # List all commits reachable from all refs
    --[no-]annotate-stdin  # Annotate text from stdin
    --[no-]undefined  # Allow to print `undefined` names (default)
    --[no-]always  # Show abbreviated commit object as fallback
]

# Find redundant pack files
export extern "git pack-redundant" [
    ...pack: path  # Pack files to check (or --all)
]

# Retrieve information about the repository
export extern "git repo" [
]

# Retrieve metadata-related information about the repository
export extern "git repo info" [
    ...key: string@git-repo-keys.key  # Keys to print
]

# Retrieve statistics about the repository structure
export extern "git repo structure" [
]

# Lists commit objects in reverse chronological order
export extern "git rev-list" [
    ...commit: [range: git-range]  # Commits and ranges to list
    --max-count(-n): string@none  # Limit the number of commits to output
    --skip: string@none  # Skip number commits before starting to show the output
    --since: string@none  # Show commits more recent than a specific date
    --after: string@none  # Show commits more recent than a specific date
    --since-as-filter: string@none  # Show all commits more recent than a specific date
    --until: string@none  # Show commits older than a specific date
    --before: string@none  # Show commits older than a specific date
    --max-age: string@none  # Limit output to commits newer than a timestamp
    --min-age: string@none  # Limit output to commits older than a timestamp
    --author: string@git-authors.author  # Limit to commits whose author matches the pattern
    --committer: string@git-authors.author  # Limit to commits whose committer matches the pattern
    --grep-reflog: string@none  # Limit to commits whose reflog message matches the pattern
    --grep: string@none  # Limit to commits whose log message matches the pattern
    --all-match  # Limit to commits that match all given --grep patterns
    --invert-grep  # Limit to commits whose log message does not match --grep
    --regexp-ignore-case(-i)  # Match the limiting patterns without regard to case
    --basic-regexp  # Treat the limiting patterns as basic regular expressions
    --extended-regexp(-E)  # Treat the limiting patterns as extended regular expressions
    --fixed-strings(-F)  # Treat the limiting patterns as fixed strings
    --perl-regexp(-P)  # Treat the limiting patterns as Perl-compatible regular expressions
    --remove-empty  # Stop when a given path disappears from the tree
    --[no-]merges  # Print only merge commits
    "--min-parents=<n>": int@none  # Show only commits with at least that many parents
    "--max-parents=<n>": int@none  # Show only commits with at most that many parents
    --no-min-parents  # Reset the --min-parents limit
    --no-max-parents  # Reset the --max-parents limit
    --first-parent  # Follow only the first parent commit upon seeing a merge commit
    --exclude-first-parent-only  # Follow only the first parent when excluding commits
    --not  # Reverse the meaning of the ^ prefix for following revisions
    --all  # Pretend all refs in refs/ and HEAD are listed on the command line
    --branches[=]: string@none  # Pretend all refs in refs/heads are listed
    --tags[=]: string@none  # Pretend all refs in refs/tags are listed
    --remotes[=]: string@none  # Pretend all refs in refs/remotes are listed
    "--glob=<pattern>": string@none  # Pretend all refs matching the shell glob are listed
    "--exclude=<glob>": string@none  # Do not include refs matching the glob in the next --all/--branches/--tags/--remotes/--glob
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given transfer section
    --reflog  # Pretend all objects mentioned by reflogs are listed
    --alternate-refs  # Pretend the tips of alternate repositories are listed
    --single-worktree  # Examine only the current worktree's HEAD, index and reflogs
    --ignore-missing  # Ignore invalid object names in the input
    --bisect  # Pretend the bad bisection ref and good refs are listed
    --stdin  # Read commits and pathspecs from standard input
    --cherry-mark  # Like --cherry-pick but mark equivalent commits with = instead of omitting them
    --cherry-pick  # Omit commits that introduce the same change as a commit on the other side
    --left-only  # List only commits on the left side of a symmetric difference
    --right-only  # List only commits on the right side of a symmetric difference
    --cherry  # Synonym for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of the commit ancestry chain
    --merge  # Show commits touching conflicted paths in the range HEAD...<other>
    --boundary  # Output excluded boundary commits
    --simplify-by-decoration  # Show only commits referred to by some branch or tag
    --show-pulls  # Include merges that are not TREESAME to the first parent
    --full-history  # Do not prune history when simplifying by path
    --dense  # Show only commits that touch the given paths (default)
    --sparse  # Show all walked commits
    --simplify-merges  # Remove needless merges from the --full-history result
    --ancestry-path[=]: string@git-commits.name  # Show only commits that are ancestors or descendants of the given commit
    --date-order  # Show no parents before all children, in commit timestamp order
    --author-date-order  # Show no parents before all children, in author timestamp order
    --topo-order  # Show no parents before all children, avoiding interleaved histories
    --reverse  # Output the selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Only show the given commits, do not traverse their ancestors
    --do-walk  # Override a previous --no-walk
    --pretty[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --format[=]: string@$GIT_PRETTY_FORMATS  # Pretty-print the commit logs in the given format
    --abbrev[=]: string@none  # Show object names with at least <n> hexdigits
    --no-abbrev  # Show full object names
    --abbrev-commit  # Show a prefix of the commit object name
    --no-abbrev-commit  # Show the full commit object name
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string@none  # Re-code the commit log message in this encoding
    --expand-tabs[=]: string@none  # Expand tabs in the log message
    --no-expand-tabs  # Do not expand tabs in the log message
    --notes[=]: string@git-full-refs.ref(kind: notes)  # Show the notes that annotate the commit
    --no-notes  # Do not show notes
    --show-notes-by-default  # Show the default notes unless options for displaying specific notes are given
    --show-signature  # Check the validity of a signed commit object
    --relative-date  # Synonym for --date=relative
    --date: string@[relative local iso iso8601 iso-strict iso8601-strict rfc rfc2822 short raw human unix default format: format-local:]  # Format for dates shown in human-readable form
    --parents  # Also print the parents of the commit
    --children  # Also print the children of the commit
    --left-right  # Mark which side of a symmetric difference a commit is reachable from
    --graph  # Draw a text-based graphical representation of the commit history
    --show-linear-break[=]: string@none  # Put a barrier between two consecutive commits that are not linear
    -c  # Show combined diff format for merge commits
    --cc  # Show dense combined diff format for merge commits
    --dd  # Show diff relative to the first parent for merges and regular commits
    -m  # Show diffs for merge commits in the default format
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Specify the diff format to be used for merge commits
    --no-diff-merges  # Disable output of diffs for merge commits
    --combined-all-paths  # Show the name of the file from all parents in combined diffs
    -t  # Show the tree objects in the diff output
    --log-size  # Include a line with the log message length in bytes
    --follow  # Continue listing the history of a file beyond renames
    --count  # Print a number stating how many commits would have been listed
    --quiet  # Do not print anything to standard output
    --objects  # Also print the IDs of objects referenced by the listed commits
    --objects-edge  # Like --objects, but also print the IDs of excluded commits
    --disk-usage[=]: string@[human]  # Print the disk usage of the listed objects
    --unpacked  # Only print objects that are not in packs
    --header  # Print the contents of the commit in raw format
    --[no-]object-names  # Print the names of objects found by --objects
    -z  # Separate commits and objects with NUL characters
    --bisect-vars  # Print variables ready to be eval'ed by the shell for bisection
    --bisect-all  # Output all commits between included and excluded commits, ordered by distance
]

# Pick out and massage parameters
export extern "git rev-parse" [
    ...revisions: [range: git-range]  # Revisions, ranges and options to parse
    --
    ...paths: path  # Paths to pass through (after --)
    --parseopt  # Use git rev-parse in option parsing mode
    --sq-quote  # Use git rev-parse in shell quoting mode
    --keep-dashdash  # Only meaningful in --parseopt mode
    --stop-at-non-option  # Only meaningful in --parseopt mode
    --stuck-long  # Only meaningful in --parseopt mode
    --revs-only  # Do not output flags and parameters not meant for rev-list
    --no-revs  # Do not output flags and parameters meant for rev-list
    --[no-]flags  # Do not output non-flag parameters
    --default: string@none  # Use <arg> if there is no parameter given
    --prefix: string@none  # Behave as if invoked from the <arg> subdirectory
    --verify  # Verify that exactly one parameter is given and it can be turned into a raw SHA-1
    --quiet(-q)  # Only meaningful in --verify mode; do not output an error message
    --sq  # Output a single line properly quoted for shell consumption
    --short[=]: string@none  # Shorten the object name to a unique prefix
    --not  # Prefix object names with ^
    --abbrev-ref[=]: string@[strict loose]  # A non-ambiguous short name of the object's name
    --symbolic  # Output names in a form as close to the original input as possible
    --symbolic-full-name  # Like --symbolic, but omit input that are not refs
    --output-object-format: string@[sha1 sha256]  # Output object names in this hash format
    --all  # Show all refs found in refs/
    --branches[=]: string@none  # Show all branches
    --tags[=]: string@none  # Show all tags
    --remotes[=]: string@none  # Show all remote-tracking branches
    "--glob=<pattern>": string@none  # Show all refs matching the shell glob pattern
    "--exclude=<glob>": string@none  # Do not include refs matching the pattern
    "--exclude-hidden=<section>": string@[fetch receive uploadpack]  # Do not include refs hidden by the given section
    --disambiguate: string@none  # Show every object whose name begins with the given prefix
    --local-env-vars  # List the GIT_* environment variables that are local to the repository
    --path-format: string@[absolute relative]  # Control whether paths are absolute or relative
    --git-dir  # Show $GIT_DIR if defined, otherwise the path to the .git directory
    --git-common-dir  # Show $GIT_COMMON_DIR if defined, else $GIT_DIR
    --resolve-git-dir: path  # Check if <path> is a valid repository or a gitfile
    --git-path: path  # Resolve $GIT_DIR/<path> taking relocation variables into account
    --show-toplevel  # Show the absolute path of the top-level directory of the working tree
    --show-superproject-working-tree  # Show the root of the superproject's working tree
    --shared-index-path  # Show the path to the shared index file in split index mode
    --absolute-git-dir  # Like --git-dir, but the output is always canonicalized
    --is-inside-git-dir  # Print true if the cwd is below the repository directory
    --is-inside-work-tree  # Print true if the cwd is inside the work tree
    --is-bare-repository  # Print true if the repository is bare
    --is-shallow-repository  # Print true if the repository is shallow
    --show-cdup  # Show the path of the top-level directory relative to the cwd
    --show-prefix  # Show the path of the cwd relative to the top-level directory
    --show-object-format[=]: string@[storage input output]  # Show the object format (hash algorithm) used for the repository
    --show-ref-format  # Show the reference storage format used for the repository
    --since: string@none  # Parse the date and output the corresponding --max-age= parameter
    --after: string@none  # Parse the date and output the corresponding --max-age= parameter
    --until: string@none  # Parse the date and output the corresponding --min-age= parameter
    --before: string@none  # Parse the date and output the corresponding --min-age= parameter
]

# List references in a local repository
export extern "git show-ref" [
    ...pattern: string@git-refs.name  # Only show references matching these patterns
    --[no-]tags  # Only show tags (can be combined with --branches)
    --[no-]branches  # Only show branches (can be combined with --tags)
    --[no-]exists  # Check for reference existence without resolving
    --[no-]verify  # Stricter reference checking, requires exact ref path
    --[no-]head  # Show the HEAD reference, even if it would be filtered out
    --[no-]dereference(-d)  # Dereference tags into object IDs
    --hash(-s)[=]: string@none  # Only show SHA1 hash using <n> digits
    --no-hash  # Negate --hash
    --abbrev[=]: string@none  # Use <n> digits to display object names
    --no-abbrev  # Negate --abbrev
    --[no-]quiet(-q)  # Do not print results to stdout (useful with --verify)
    --exclude-existing[=]: string@none  # Show refs from stdin that aren't in local repository
]

# Show a Git logical variable
export extern "git var" [
    variable?: string@$GIT_VARS  # Variable to print (or -l)
]

# Validate packed Git archive files
export extern "git verify-pack" [
    ...idx: path  # Pack index files (.idx) to check
    --[no-]verbose(-v)  # Verbose
    --[no-]stat-only(-s)  # Show statistics only
    --object-format: string@[sha1 sha256]  # Specify the hash algorithm to use
    --no-object-format  # Negate --object-format
]

# --- Low-level Commands / Syncing Repositories ----------------------------------------------------

# A really simple server for Git repositories
export extern "git daemon" [
    ...directory: directory  # Directories to allow (default: all)
]

# Update auxiliary info file to help dumb servers
export extern "git update-server-info" [
    --[no-]force(-f)  # Update the info files from scratch
]

# --- Low-level Commands / Internal Helpers --------------------------------------------------------

# Display gitattributes information
export extern "git check-attr" [
    ...pathname: path  # Paths to check
    --[no-]all(-a)  # Report all attributes set on file
    --[no-]cached  # Use .gitattributes only from the index
    --[no-]stdin  # Read file names from stdin
    -z  # Terminate input and output records by a NUL character
    --source: string@git-refs.name  # Which tree-ish to check attributes at
    --no-source  # Negate --source
]

# Debug gitignore / exclude files
export extern "git check-ignore" [
    ...pathname: path  # Paths to check
    --[no-]quiet(-q)  # Suppress progress reporting
    --[no-]verbose(-v)  # Be verbose
    --[no-]stdin  # Read file names from stdin
    -z  # Terminate input and output records by a NUL character
    --[no-]non-matching(-n)  # Show non-matching input paths
    --no-index  # Ignore index when checking
    --index  # Opposite of --no-index
]

# Show canonical names and email addresses of contacts
export extern "git check-mailmap" [
    ...contact: string@none  # Contacts to map, like "Name <email>"
    --[no-]stdin  # Also read contacts from stdin
    --mailmap-file: path  # Read additional mailmap entries from file
    --no-mailmap-file  # Negate --mailmap-file
    --mailmap-blob: string@none  # Read additional mailmap entries from blob
    --no-mailmap-blob  # Negate --mailmap-blob
]

# Ensures that a reference name is well formed
export extern "git check-ref-format" [
    refname: string@none  # Reference name to check
]

# Display data in columns
export extern "git column" [
    --command: string@none  # Lookup config vars
    --no-command  # Negate --command
    --mode[=]: string@[always never auto column row plain dense nodense]  # Layout to use
    --no-mode  # Negate --mode
    --raw-mode: string@none  # Layout to use
    --width: string@none  # Maximum width
    --no-width  # Negate --width
    --indent: string@none  # Padding space on left border
    --no-indent  # Negate --indent
    --nl: string@none  # Padding space on right border
    --no-nl  # Negate --nl
    --padding: string@none  # Padding space between columns
    --no-padding  # Negate --padding
]

# Retrieve and store user credentials
export extern "git credential" [
]

# Fill in missing credential fields
export extern "git credential fill" [
]

# Store a credential as good
export extern "git credential approve" [
]

# Erase a credential
export extern "git credential reject" [
]

# Announce the capabilities of git credential
export extern "git credential capability" [
]

# Produce a merge commit message
export extern "git fmt-merge-msg" [
    --log[=]: string@none  # Populate log with at most <n> entries from shortlog
    --no-log  # Negate --log
    --message(-m): string@none  # Use <text> as start of message
    --no-message  # Negate --message
    --into-name: string@none  # Use <name> instead of the real target branch
    --no-into-name  # Negate --into-name
    --file(-F): path  # File to read from
    --no-file  # Negate --file
]

# Run Git hooks
export extern "git hook" [
]

# Run the hook with the given name
export extern "git hook run" [
    hook_name: string@$GIT_HOOKS  # Hook to run
    --
    ...hook_arguments: string@none  # Arguments of the hook (after --)
    --[no-]allow-unknown-hook-name  # Allow running a hook with a non-native hook name
    --[no-]ignore-missing  # Silently ignore missing requested <hook-name>
    --to-stdin: path  # File to read into hooks' stdin
    --no-to-stdin  # Negate --to-stdin
    --jobs(-j): string@none  # Run up to <n> hooks simultaneously (-1 for CPU count)
    --no-jobs  # Negate --jobs
]

# List the commands configured for the given hook
export extern "git hook list" [
    hook_name: string@$GIT_HOOKS  # Hook whose commands to list
    -z  # Use NUL as line terminator
    --[no-]show-scope  # Show the config scope that defined each hook
    --[no-]allow-unknown-hook-name  # Allow running a hook with a non-native hook name
]

# Add or parse metadata in commit messages
export extern "git interpret-trailers" [
    ...file: path  # Message files (default: stdin)
    --[no-]in-place  # Edit files in place
    --[no-]trim-empty  # Trim empty trailers
    --where: string@none  # Where to place the new trailer
    --no-where  # Negate --where
    --if-exists: string@none  # Action if trailer already exists
    --no-if-exists  # Negate --if-exists
    --if-missing: string@none  # Action if trailer is missing
    --no-if-missing  # Negate --if-missing
    --[no-]only-trailers  # Output only the trailers
    --[no-]only-input  # Do not apply trailer.<key-alias> configuration variables
    --[no-]unfold  # Reformat multiline trailer values as single-line values
    --parse  # Alias for --only-trailers --only-input --unfold
    --[no-]divider  # Opposite of --no-divider
    --trailer: string@none  # Trailer(s) to add
    --no-trailer  # Negate --trailer
]

# Compute unique IDs for patches
export extern "git patch-id" [
    --unstable  # Use the unstable patch ID algorithm
    --stable  # Use the stable patch ID algorithm
    --verbatim  # Don't strip whitespace from the patch
]

# Remove unnecessary whitespace
export extern "git stripspace" [
    --strip-comments(-s)  # Skip and remove all lines starting with comment character
    --comment-lines(-c)  # Prepend comment character and space to each line
]

# Parse and extract git URL components
export extern "git url-parse" [
    ...url: string@none  # URLs to parse
    --component(-c): string@[protocol user password host port path]  # Which URL component to extract
    --no-component  # Negate --component
]

# --- Other commands -------------------------------------------------------------------------------

# Move to interesting places (diff hunks, conflicts, grep matches) in the editor
export extern "git jump" [
    mode: string@[diff merge grep ws]  # What to jump to: hunks, conflicts, grep matches, whitespace errors
    ...options: string@none  # Arguments of the underlying git diff (diff, ws) or git grep (a pattern for grep)
    --stdout  # Print the quickfix list to stdout instead of opening an editor
]

# Merge subtrees together and split a repository into subtrees
export extern "git subtree" [
    --quiet(-q)  # Quiet
    --debug(-d)  # Show debug messages
    --prefix(-P): string@none  # The name of the subdir to split out
    --no-prefix  # Negate --prefix
    --annotate: string@none  # Add a prefix to commit message of new commits
    --no-annotate  # Negate --annotate
    --branch(-b): string@none  # Create a new branch from the split subtree
    --[no-]ignore-joins  # Ignore prior --rejoin commits
    --onto: string@git-refs.name  # Try connecting new tree to an existing one
    --no-onto  # Negate --onto
    --[no-]rejoin  # Merge the new branch back into HEAD
    --[no-]squash  # Merge subtree changes as a single commit
    --message(-m): string@none  # Use the given message as the commit message for the merge commit
    --gpg-sign(-S)[=]: string@none  # GPG-sign commits. The keyid argument is optional and defaults to the committer identity
    --no-gpg-sign  # Negate --gpg-sign
]

# Create the <prefix> subtree by importing its contents
export extern "git subtree add" [
    repository_or_commit: string@git-remote-list.remote  # Repository to pull from, or a local commit
    ref?: string@none  # Branch or tag of the repository
]

# Merge recent changes up to <commit> into the <prefix> subtree
export extern "git subtree merge" [
    commit: git-rev  # Commit to merge into the subtree
]

# Extract a new, synthetic project history from the <prefix> subtree
export extern "git subtree split" [
    commit?: git-rev  # Split the history up to this commit (default: HEAD)
]

# Fetch from <repository> and merge <ref> into the <prefix> subtree
export extern "git subtree pull" [
    repository: string@git-remote-list.remote  # Repository to pull from
    ref: string@none  # Branch or tag to pull
]

# Split the <prefix> subtree and push it to <repository>
export extern "git subtree push" [
    repository: string@git-remote-list.remote  # Repository to push to
    refspec: string@none  # Branch to push the split history to
]
