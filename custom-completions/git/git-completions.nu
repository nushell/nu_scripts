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

# Offer these rows in the order they are in, the most recent first, instead of by name.
def in-order []: any -> record {
    {options: {sort: false}, completions: $in}
}

# Every ref a revision can name, one row each: its short `name`, its `kind` (`branch`, `remote`,
# `tag` or `head` for HEAD and the other pseudo-refs git has written) and a `description`: the
# subject of the commit, with the upstream a branch tracks. Local branches come first, the most
# recently committed first; `*` marks the branch checked out.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-refs [--git-dir: string, --work-tree: string]: nothing -> record<options: record, completions: table<name: string, kind: string, description: string>> {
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
    if ($refs | is-empty) and (git-out $git_dir $work_tree rev-parse --git-dir | is-empty) { return ([] | in-order) }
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
    ] | flatten | in-order
}

# Refs, then the recent commits as abbreviated hashes (`kind` is `commit`), described by their
# subject and age: what commands that take one commit (cherry-pick, revert, fixup) offer.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-commits [--git-dir: string, --work-tree: string]: nothing -> record<options: record, completions: table<name: string, kind: string, description: string>> {
    let commits = git-out $git_dir $work_tree log --branches --remotes --tags HEAD --max-count=300 '--format=%h%x00%s (%ar, %an)'
        | lines
        | split column (char nul) name description
        | insert kind commit
        | select name kind description
    git-refs --git-dir=$git_dir --work-tree=$work_tree | get completions | append $commits | in-order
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

# Branches filtered by `-r` or `-a` (default local).
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-branch-names [
    --remotes
    --all
    --git-dir: string
    --work-tree: string
]: nothing -> record<options: record, completions: table<name: string, description: string>> {
    let refs = git-refs --git-dir=$git_dir --work-tree=$work_tree | get completions
    let kinds = if $all { [branch remote] } else if $remotes { [remote] } else { [branch] }
    $refs | where kind in $kinds | select name description | in-order
}

# What `git switch` switches to: the local branches, and the branches of a remote no local
# branch is named after, which `git switch` creates (`--guess`); any revision with `-d`, `-c` or
# `-C`, where it is the start of the new branch.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-switch-targets [
    --detach
    --create: string
    --force-create: string
    --git-dir: string
    --work-tree: string
]: nothing -> record<options: record, completions: table<name: string, description: string>> {
    let refs = git-refs --git-dir=$git_dir --work-tree=$work_tree | get completions
    if $detach or $create != null or $force_create != null {
        $refs | select name description | in-order
    } else {
        let local = $refs | where kind == branch
        # git guesses only when exactly one remote has a branch of that name.
        let guesses = git-remote-branches --git-dir=$git_dir --work-tree=$work_tree
            | get completions
            | where branch not-in $local.name
            | group-by branch
            | values
            | where ($it | length) == 1
            | each {|rows| let r = $rows.0; {name: $r.branch, description: $"new, tracking ($r.remote)/($r.branch)"} }
        $local | select name description | append $guesses | in-order
    }
}

# One revision: a ref or commit, walked back by `~n` (first parents) or `^n` (the n-th parent), with
# `@{u}` (its upstream), `@{2}` (its reflog) or `^{tree}` (the object it peels to).
type git-rev = [rev: string@git-refs.name (("~" | "^") (int)? | ("@{" ("upstream" | "u" | "push" | int) "}") | ("^{" ("commit" | "tree" | "blob" | "tag" | "object") "}") | "^!" | "^@")*]

# One revision including recent commit hashes (`cherry-pick`, `revert`, `--fixup`).
type git-commit-rev = [rev: string@git-commits.name (("~" | "^") (int)? | ("@{" ("upstream" | "u" | "push" | int) "}") | ("^{" ("commit" | "tree" | "blob" | "tag" | "object") "}") | "^!" | "^@")*]

# An object, or a path in a tree: `HEAD:README.md`, `v1.0:src/`.
type git-object = [treeish: git-rev (":" path: string@git-tree-files.path)?]

# A revision or range: `main`, `^main`, `main..topic`, `main...topic`, `..topic`.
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

# Configured remotes and `remotes.<group>` update groups.
@refresh 1min --watch [.git/config]
def git-remote-groups [--git-dir: string, --work-tree: string]: nothing -> table<remote: string, description: string> {
    let remotes = git-remote-list --git-dir=$git_dir --work-tree=$work_tree
    let groups = git-out $git_dir $work_tree config --get-regexp '^remotes\.'
        | lines
        | parse --regex '^remotes\.(?<remote>\S+)\s+(?<targets>.+)$'
        | each {|g| {remote: $g.remote, description: $"group: ($g.targets)"} }
    $remotes | append $groups | uniq-by remote
}

# The branches of the remotes as the remote names them (`main` for `origin/main`), with the
# `remote` they belong to: a hole named `remote` on the same line narrows them to that remote
# (`git pull origin ⌶`), and so does the parameter of the same name.
@refresh 1min --watch [.git/refs/remotes .git/packed-refs .git/config]
def git-remote-branches [remote?: string, --git-dir: string, --work-tree: string]: nothing -> record<options: record, completions: table<branch: string, remote: string, description: string>> {
    let remotes = git-out $git_dir $work_tree remote | lines
    git-out $git_dir $work_tree for-each-ref --sort=-committerdate '--format=%(refname:lstrip=2)%00%(contents:subject)' refs/remotes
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
    | in-order
}

# What `git push` sends: local branches and tags; with `--delete`, the branches of the remote
# named on the line (`git push --delete origin ⌶`).
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs .git/config]
def git-push-sources [remote?: string, --delete, --git-dir: string, --work-tree: string]: nothing -> record<options: record, completions: table<name: string, description: string>> {
    if $delete {
        git-push-destinations $remote --git-dir=$git_dir --work-tree=$work_tree
    } else {
        git-refs --git-dir=$git_dir --work-tree=$work_tree | get completions | where kind in [branch tag head] | select name description | in-order
    }
}

# Where `git push` sends to: the branches of the remote named on the line.
@refresh 1min --watch [.git/refs/remotes .git/packed-refs .git/config]
def git-push-destinations [remote?: string, --git-dir: string, --work-tree: string]: nothing -> record<options: record, completions: table<name: string, description: string>> {
    git-remote-branches $remote --git-dir=$git_dir --work-tree=$work_tree | get completions | select branch description | rename name | in-order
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

# Paths relevant to `git diff` / `git difftool`: staged changes with `--cached`/`--staged`,
# changed + tracked files when comparing against a revision, or unstaged changes otherwise.
@refresh 5sec --watch [.git/index]
def git-diff-paths [
    rev1?: string
    --cached
    --staged
    --git-dir: string
    --work-tree: string
]: nothing -> table<path: string, description: string> {
    let diffable = if $cached or $staged {
        git-diffable --cached --git-dir=$git_dir --work-tree=$work_tree
    } else {
        git-diffable --git-dir=$git_dir --work-tree=$work_tree
    }
    if $rev1 != null {
        let seen = ($diffable | get -o path | default [])
        let tracked = (git-tracked-files --git-dir=$git_dir --work-tree=$work_tree | where path not-in $seen)
        $diffable | append $tracked
    } else {
        $diffable
    }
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

# The files and directories of a tree (`treeish`, a commit or tree; HEAD when none is on the line),
# from the top of the repository, as `<tree-ish>:<path>` names them.
@refresh 1min --watch [.git/HEAD .git/refs .git/packed-refs]
def git-tree-files [treeish?: string, --git-dir: string, --work-tree: string]: nothing -> table<path: string, description: string> {
    git-out $git_dir $work_tree ls-tree -r -t --full-tree -z ($treeish | default HEAD)
    | split row (char nul)
    | where $it != ''
    | parse "{mode} {type} {object}\t{path}"
    | each {|e| {path: (if $e.type == tree { $"($e.path)/" } else { $e.path }), description: $e.type} }
}

# Tracked files in the index, relative to the current directory.
@refresh 10sec --watch [.git/index]
def git-tracked-files [--git-dir: string, --work-tree: string]: nothing -> table<path: string, description: string> {
    let prefix = git-out $git_dir $work_tree rev-parse --show-prefix | str trim
    let up = $prefix | split row '/' | where $it != '' | each { '..' }
    git-out $git_dir $work_tree ls-files -z
    | split row (char nul)
    | where $it != ''
    | each {|full|
        let rel = if ($prefix | is-empty) {
            $full
        } else if ($full starts-with $prefix) {
            $full | str substring ($prefix | str length)..
        } else {
            $up | append $full | str join '/'
        }
        {path: $rel, description: 'tracked'}
    }
}

# Notes refs under `refs/notes/`, both short and full names.
@refresh 1min --watch [.git/refs .git/packed-refs]
def git-notes-refs [--git-dir: string, --work-tree: string]: nothing -> table<ref: string, description: string> {
    git-out $git_dir $work_tree for-each-ref '--format=%(refname)%00%(refname:lstrip=2)%00%(contents:subject)' refs/notes
    | lines
    | split column (char nul) full short subject
    | each {|r| [{ref: $r.short, description: $r.subject} {ref: $r.full, description: $r.subject}] }
    | flatten
    | uniq-by ref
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
    let set = git-out $git_dir $work_tree config --list -z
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
    git-out $git_dir $work_tree config --list --name-only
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

const GIT_PRETTY_FORMATS = {
    oneline: "<hash> <title>, on one line"
    short: "Commit, author and title"
    medium: "Commit, author, date and message (default)"
    full: "Commit, author, committer and message"
    fuller: "Commit, author and committer with their dates, and message"
    reference: "<short hash> (<title>, <short date>)"
    email: "As a patch email"
    mboxrd: "As email, with quoted 'From ' lines"
    raw: "The commit object as stored"
    "format:": "Your own format, as format:'%h %s'"
    "tformat:": "Your own format, each commit ended by a newline"
}

const GIT_DATE_FORMATS = {
    relative: "2 hours ago"
    local: "In your time zone"
    iso: "2026-11-04 20:02:10 -0800"
    iso-strict: "2026-11-04T20:02:10-08:00"
    rfc: "Wed, 4 Nov 2026 20:02:10 -0800"
    short: "2026-11-04"
    raw: "Seconds since the epoch and the time zone"
    human: "Only what differs from now"
    unix: "Seconds since the epoch"
    default: "Day, month and year, with the time zone"
    "format:": "Your own format, as format:'%Y-%m-%d'"
    "format-local:": "Your own format, in your time zone"
}

const GIT_MERGE_STRATEGIES = {
    ort: "The default for two heads: three-way merge with rename detection"
    recursive: "Synonym for ort"
    resolve: "Three-way merge of two heads, without rename detection"
    octopus: "The default for more than two heads"
    ours: "Keep our tree, ignoring the other heads"
    subtree: "ort, adjusting trees to merge a subtree"
}

const GIT_MERGE_STRATEGY_OPTIONS = {
    ours: "Resolve conflicting hunks in favour of our side"
    theirs: "Resolve conflicting hunks in favour of their side"
    ignore-space-change: "Treat lines that differ only in the amount of whitespace as unchanged"
    ignore-all-space: "Ignore whitespace when comparing lines"
    ignore-space-at-eol: "Ignore changes in whitespace at the end of lines"
    ignore-cr-at-eol: "Ignore carriage returns at the end of lines"
    renormalize: "Check out and in again each side to merge"
    no-renormalize: "Do not renormalize"
    patience: "Use the patience diff algorithm"
    histogram: "Use the histogram diff algorithm"
    find-renames: "Detect renames"
    no-renames: "Do not detect renames"
    "subtree=": "Merge with the given subtree path"
}

const GIT_HOOKS = [[value];
    [applypatch-msg] [pre-applypatch] [post-applypatch] [pre-commit] [pre-merge-commit]
    [prepare-commit-msg] [commit-msg] [post-commit] [pre-rebase] [post-checkout] [post-merge]
    [pre-push] [pre-receive] [update] [proc-receive] [post-receive] [post-update]
    [reference-transaction] [push-to-checkout] [pre-auto-gc] [post-rewrite] [sendemail-validate]
    [fsmonitor-watchman] [p4-changelist] [p4-prepare-changelist] [p4-post-changelist]
    [p4-pre-submit] [post-index-change]
]

const GIT_VARS = {
    GIT_AUTHOR_IDENT: "The author of a commit"
    GIT_COMMITTER_IDENT: "The committer of a commit"
    GIT_EDITOR: "The editor git runs"
    GIT_SEQUENCE_EDITOR: "The editor for rebase todo lists"
    GIT_PAGER: "The pager git runs"
    GIT_DEFAULT_BRANCH: "The name of the first branch of a new repository"
    GIT_SHELL_PATH: "The shell git runs commands with"
    GIT_ATTR_SYSTEM: "The system gitattributes file"
    GIT_ATTR_GLOBAL: "The global gitattributes file"
    GIT_CONFIG_SYSTEM: "The system configuration file"
    GIT_CONFIG_GLOBAL: "The global configuration file"
}

const GIT_WHITESPACE = {
    nowarn: "Turn off the trailing whitespace warning"
    warn: "Warn about whitespace errors, apply anyway"
    fix: "Fix the whitespace errors and apply"
    error: "Refuse to apply a patch with whitespace errors"
    error-all: "Like error, but show all errors"
}

const GIT_REF_SORT_KEYS = {
    refname: "The ref name"
    "version:refname": "The ref name, sorted as versions"
    "v:refname": "The ref name, sorted as versions"
    objecttype: "The object type: commit, tag, tree or blob"
    objectsize: "The object size in bytes"
    objectname: "The object hash"
    authordate: "When the commit was authored"
    committerdate: "When the commit was committed"
    creatordate: "When the commit or tag was made"
    taggerdate: "When the tag was made"
    authorname: "The author's name"
    authoremail: "The author's email"
    committername: "The committer's name"
    committeremail: "The committer's email"
    taggername: "The tagger's name"
    taggeremail: "The tagger's email"
    subject: "The subject of the commit or tag"
    body: "The body of the commit or tag message"
    contents: "The whole message"
    upstream: "The upstream branch"
    push: "The push destination"
    HEAD: "* for the branch checked out"
    worktreepath: "The worktree that has the ref checked out"
}

const GIT_DIFF_FILTERS = {
    A: "Added"
    C: "Copied"
    D: "Deleted"
    M: "Modified"
    R: "Renamed"
    T: "Type changed (file, symlink, submodule)"
    U: "Unmerged"
    X: "Unknown"
    B: "Pairing broken"
    a: "Not added"
    c: "Not copied"
    d: "Not deleted"
    m: "Not modified"
    r: "Not renamed"
    t: "Type not changed"
    u: "Not unmerged"
    x: "Not unknown"
    b: "Pairing not broken"
}

# Tools `git difftool --tool-help` knows.
const GIT_DIFF_TOOLS = {
    araxis: "Araxis Merge"
    bc: "Beyond Compare"
    bc3: "Beyond Compare 3"
    bc4: "Beyond Compare 4"
    codecompare: "Code Compare"
    deltawalker: "DeltaWalker"
    diffmerge: "DiffMerge"
    diffuse: "Diffuse"
    ecmerge: "ECMerge"
    emerge: "Emacs' Emerge"
    examdiff: "ExamDiff Pro"
    guiffy: "Guiffy's Diff Tool"
    gvimdiff: "gVim"
    kdiff3: "KDiff3"
    kompare: "Kompare"
    meld: "Meld"
    nvimdiff: "Neovim"
    opendiff: "FileMerge"
    p4merge: "Helix P4Merge"
    smerge: "Sublime Merge"
    tkdiff: "TkDiff"
    vimdiff: "Vim"
    vscode: "Visual Studio Code"
    winmerge: "WinMerge"
    xxdiff: "xxdiff"
}

# Tools `git mergetool --tool-help` knows (`vimdiff1`..`3` and the like show one side only).
const GIT_MERGE_TOOLS = {
    araxis: "Araxis Merge"
    bc: "Beyond Compare"
    bc3: "Beyond Compare 3"
    bc4: "Beyond Compare 4"
    codecompare: "Code Compare"
    deltawalker: "DeltaWalker"
    diffmerge: "DiffMerge"
    diffuse: "Diffuse"
    ecmerge: "ECMerge"
    emerge: "Emacs' Emerge"
    examdiff: "ExamDiff Pro"
    guiffy: "Guiffy's Diff Tool"
    gvimdiff: "gVim"
    kdiff3: "KDiff3"
    meld: "Meld"
    nvimdiff: "Neovim"
    opendiff: "FileMerge"
    p4merge: "Helix P4Merge"
    smerge: "Sublime Merge"
    tkdiff: "TkDiff"
    tortoisemerge: "TortoiseGitMerge"
    vimdiff: "Vim"
    vscode: "Visual Studio Code"
    winmerge: "WinMerge"
    xxdiff: "xxdiff"
}

const GIT_SHORTLOG_GROUPS = {
    author: "By author (the default)"
    committer: "By committer"
    "trailer:": "By the value of a trailer, as trailer:Reviewed-by"
    "format:": "By a format of your own, as format:%aN"
}

# Partial clone filters (`--filter`).
const GIT_OBJECT_FILTERS = {
    "blob:none": "No blobs"
    "blob:limit=": "No blobs larger than a size, as blob:limit=1m"
    "tree:": "No trees deeper than a depth, as tree:0"
    "sparse:oid=": "Only the blobs a sparse-checkout file in a blob names"
    "object:type=": "Only objects of one type"
    "combine:": "Several filters, joined with +"
}

const GIT_EXPIRE_TIMES = {
    now: "Everything"
    all: "Everything"
    never: "Nothing"
    "90.days.ago": "Older than 90 days (the default)"
    "30.days.ago": "Older than 30 days (the default for unreachable entries)"
}

const GIT_COLUMN_MODES = {
    always: "Always show columns"
    never: "Never show columns"
    auto: "Show columns on a terminal"
    column: "Fill columns before rows"
    row: "Fill rows before columns"
    plain: "One column"
    dense: "Columns of unequal width"
    nodense: "Columns of equal width"
}

const GIT_MAINTENANCE_TASKS = {
    commit-graph: "Update the commit-graph files"
    gc: "Run git gc"
    geometric-repack: "Repack into a geometric progression of pack sizes"
    incremental-repack: "Repack small packs through the multi-pack-index"
    loose-objects: "Pack loose objects"
    pack-refs: "Pack loose refs into packed-refs"
    prefetch: "Fetch from the remotes into refs/prefetch/"
    reflog-expire: "Expire old reflog entries"
    rerere-gc: "Forget old recorded conflict resolutions"
    worktree-prune: "Prune the data of deleted worktrees"
}

const GIT_OBJECT_TYPES = {
    blob: "File contents"
    tree: "A directory"
    commit: "A commit"
    tag: "An annotated tag"
}

const GIT_NOTES_STRATEGIES = {
    manual: "Resolve conflicts by hand (the default)"
    ours: "Keep our note"
    theirs: "Keep their note"
    union: "Join both notes"
    cat_sort_uniq: "Join both notes, sort the lines and drop duplicates"
}

# Helpers `git merge-index` runs for each unmerged file.
const GIT_MERGE_PROGRAMS = {
    git-merge-one-file: "The standard helper"
}

const GIT_FILE_MODES = {
    "100644": "Regular file"
    "100755": "Executable file"
    "120000": "Symbolic link"
    "160000": "Submodule"
}

# --- Structured words -----------------------------------------------------------------------------

# The units of a size, in either case.
const GIT_SIZE_UNITS = {options: {case_sensitive: false}, completions: {
    k: "Kibibytes (1024 bytes)"
    m: "Mebibytes (1024^2 bytes)"
    g: "Gibibytes (1024^3 bytes)"
}}

# Git integer byte count with optional k/m/g unit suffix
type git-size = [int (string@$GIT_SIZE_UNITS)?]

# Push refspec: `[+][<src>][:<dst>]`.
type git-push-refspec = [("+")? (src: string@git-push-sources.name)? (":" (dst: string@git-push-destinations.name)?)?]

# Fetch refspec: `[+][^][<src>][:<dst>]`.
type git-fetch-refspec = [("+")? ("^")? (src: string@git-remote-branches.branch)? (":" (dst: string@git-refs.name)?)?]

# `--force-with-lease=<ref>[:<expect>]`.
type git-force-lease = [ref: string@git-refs.name (":" (expect: git-rev)?)?]

# Ref sort key with optional `-` descending prefix.
type git-sort-key = [("-")? key: string@$GIT_REF_SORT_KEYS]

# Commit trailer `token=value` or `token:value`.
type git-trailer = [token: string ("=" | ":") text]

# Structured `--fixup=[(amend|reword):]<commit>`.
type git-fixup = [(("amend:" | "reword:")? commit: string@git-commits.name)]

# Commit or commit range (`A..B`, `A...B`, `^A`) including recent commit hashes.
type git-commit-range = [("^")? (git-commit-rev)? ((".." | "...") (git-commit-rev)?)?]

# Revision, object (`<rev>:<path>`), or commit range (`a..b`, `a...b`, `^a`).
type git-rev-or-object = [git-object | git-range]

# Revision or tracked file path (for `git grep` targets before `--`).
type git-grep-target = [(file: string@git-tracked-files.path) | git-object]

# Pretty format preset or custom format specification (`oneline`, `format:%h %s`, `%s`).
type git-pretty = [
    ("format:" spec: text)
    | ("tformat:" spec: text)
    | (preset: string@$GIT_PRETTY_FORMATS)
    | (spec: text)
]

# Date format preset or custom strftime specification (`iso`, `format:%Y-%m-%d`).
type git-date-format = [
    ("format:" strftime: text)
    | ("format-local:" strftime: text)
    | (preset: string@$GIT_DATE_FORMATS)
]

# Status letters for `--diff-filter=[(A|C|D|M|R|T|U|X|B)...[*]]`.
type git-diff-filter = [(status: string@$GIT_DIFF_FILTERS)+ ("*")?]

# Starting line number or `/regex/` anchor for `-L`.
type git-line-start = [int | (("^")? "/" pattern: text "/")]

# Ending line number, `+/-offset`, or `/regex/` anchor for `-L`.
type git-line-end = [int | (("+" | "-") offset: int) | ("/" pattern: text "/")]

# Line range `<start>,<end>:<file>` or `:<funcname>:<file>` for `git log -L`.
type git-log-line-range = [
    (("^")? ":" func: text ":" file: string@git-tracked-files.path)
    | (start: git-line-start ("," end: git-line-end)? ":" file: string@git-tracked-files.path)
]

# Line range `<start>[,<end>]` or `:<funcname>` for `git blame -L`.
type git-blame-line-range = [
    (("^")? ":" func: text)
    | ((start: git-line-start)? ("," (end: git-line-end)?)?)
]

# Wrap specification `<width>[,<indent1>[,<indent2>]]` for `git shortlog -w`.
type git-shortlog-wrap = [width: int ("," indent1: int ("," indent2: int)?)?]

# Grouping field `author`, `committer`, `trailer:<token>`, or `format:<fmt>` for `git shortlog`.
type git-shortlog-group = [
    ("trailer:" token: text)
    | ("format:" format: text)
    | (field: string@$GIT_SHORTLOG_GROUPS)
]

# Reflog count and optional base `<n>[,<base>]` for `git show-branch --reflog`.
type git-show-branch-reflog = [count: int ("," base: string@git-refs.name)?]

# Connectivity check mode for `git rev-list --connectivity-check=<mode>`.
type git-connectivity-mode = [
    ("auto=" cutoff: int)
    | (mode: string@[full incremental auto])
]

# Expiry cutoff timestamp or preset for `git reflog expire`.
type git-expire-time = [(preset: string@$GIT_EXPIRE_TIMES) | (timestamp: text)]

# A partial clone filter: `blob:none`, `blob:limit=1m`, `tree:0`, `object:type=blob`, `combine:a+b`.
type git-object-filter = [
    ("blob:limit=" limit: git-size)
    | ("tree:" depth: int)
    | ("sparse:oid=" oid: git-object)
    | ("object:type=" type: string@$GIT_OBJECT_TYPES)
    | ("combine:" filters: text)
    | string@$GIT_OBJECT_FILTERS
]

# --- Shared options -------------------------------------------------------------------------------

# Diff formatting and algorithm options
type git-diff-common-opts = (
    --raw  # Show raw diff format
    --patch-with-raw  # Show patch and raw diff
    --patch-with-stat  # Show patch and diffstat
    --dirstat(-X)[=]: list<string@[changes lines files cumulative noncumulative]>  # Relative change distribution per directory
    --cumulative  # Include subdirectories in dirstat
    --dirstat-by-file[=]: list<string@[cumulative noncumulative]>  # Count changed files rather than lines
    --check  # Warn on conflict markers or whitespace errors
    --summary  # Condensed summary of creations, renames and modes
    --stat-width: int  # Total width of --stat output
    --stat-name-width: int  # Filename column width in --stat
    --stat-graph-width: int  # Graph column width in --stat
    --stat-count: int  # Maximum entries in --stat
    --[no-]compact-summary  # Show compact summary in diffstat
    --[no-]full-index  # Show full object hashes on index lines
    --color[=]: string@[always never auto]  # Colorize diff output
    --ws-error-highlight: list<string@[context old new all default none]>  # Highlight whitespace errors in diff lines
    -z  # NUL-delimit paths without quoting
    --abbrev[=]: int  # Abbreviate object hashes to <n> hex digits
    --no-abbrev  # Show full object hashes
    --line-prefix: string  # Prepend prefix to every output line
    --no-prefix  # Omit a/ and b/ path prefixes
    --default-prefix  # Force default a/ and b/ prefixes
    --inter-hunk-context: int  # Fuse hunks within <n> lines of context
    --output-indicator-new: string  # Character marking added lines
    --output-indicator-old: string  # Character marking deleted lines
    --output-indicator-context: string  # Character marking context lines
    --break-rewrites(-B)[=]: string  # Split complete rewrites into delete+create
    --irreversible-delete(-D)  # Omit preimage body on file deletions
    --find-copies(-C)[=]: string  # Detect copies as well as renames
    --[no-]find-copies-harder  # Inspect unmodified files as copy sources
    --no-renames  # Disable rename detection
    --[no-]rename-empty  # Allow empty blobs as rename sources
    -l: int  # Rename/copy target limit
    --minimal  # Spend extra time to minimize diff size
    --ignore-all-space(-w)  # Ignore all whitespace when comparing lines
    --ignore-space-change(-b)  # Ignore changes in amount of whitespace
    --ignore-space-at-eol  # Ignore whitespace changes at end of line
    --ignore-cr-at-eol  # Ignore carriage-return at end of line
    --ignore-blank-lines  # Ignore hunks whose lines are all blank
    --ignore-matching-lines(-I)*: string  # Ignore hunks matching regex
    --no-ignore-matching-lines  # Clear --ignore-matching-lines patterns
    --[no-]indent-heuristic  # Shift hunk boundaries for readability
    --patience  # Use patience diff algorithm
    --histogram  # Use histogram diff algorithm
    --diff-algorithm: string@[default myers minimal patience histogram]  # Select diff algorithm
    --anchored*: string  # Anchor diff alignment on matching text
    --word-diff[=]: string@[color plain porcelain none]  # Show word-by-word diff
    --word-diff-regex: string  # Regex defining a word for word-diff
    --color-words[=]: string  # Color-highlight changed words
    --color-moved[=]: string@[no default plain blocks zebra dimmed-zebra]  # Highlight moved blocks in distinct colors
    --no-color-moved  # Disable moved-line coloring
    --color-moved-ws: list<string@[no ignore-space-at-eol ignore-space-change ignore-all-space allow-indentation-change]>  # Whitespace mode for --color-moved
    --no-color-moved-ws  # Disable whitespace handling in --color-moved
    --relative[=]: directory  # Restrict and relativize paths to subdirectory
    --no-relative  # Show paths from repository root
    --[no-]text(-a)  # Treat all files as text
    -R  # Reverse diff inputs
    --[no-]exit-code  # Exit 1 if differences exist, 0 otherwise
    --[no-]ext-diff  # Allow external diff helper execution
    --[no-]textconv  # Run textconv filters on binary files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore submodule changes in diff
    --submodule[=]: string@[short log diff]  # Format for submodule differences
    --ita-invisible-in-index  # Treat git add -N entries as untracked
    --ita-visible-in-index  # Treat git add -N entries as empty index files
    -G: string  # Find changes whose added or removed lines match regex
    --pickaxe-all  # Show entire changeset when -S or -G matches
    --pickaxe-regex  # Treat -S string as extended POSIX regex
    -O: path  # Order output files using orderfile
    --rotate-to: path  # Start output at path, wrapping earlier files
    --skip-to: path  # Discard output files before path
    --find-object: string@git-refs.name  # Find changes altering occurrences of object
    --diff-filter: git-diff-filter  # Only files of these kinds (ACDMRTUXB, lowercase to exclude)
    --max-depth: int  # Maximum directory recursion depth
    --output: path  # Write diff output to file
)

# Diff formatting and algorithm options
# (`git stash show` spreads only `git-diff-common-opts`: its `-u` is `--include-untracked`)
type git-diff-opts = (
    -u  # Generate patch output
    ...git-diff-common-opts
)

# Function context, color negation and quiet options
type git-diff-quiet-opts = (
    --[no-]function-context(-W)  # Show entire surrounding function as context
    --no-color  # Disable colored output
    --[no-]quiet  # Suppress normal output
)

# Patch and diffstat output options
type git-patch-stat-opts = (
    --patch(-p)  # Generate patch text
    --no-patch(-s)  # Suppress diff output
    --unified(-U)[=]: int  # Lines of unified diff context
    --numstat  # Machine-readable added/deleted line counts
    --shortstat  # Summary line of changed files/insertions/deletions
    --name-only  # Show only names of changed files
    --name-status  # Show status letter and name of changed files
    --stat[=]: string  # Generate diffstat summary
    --binary  # Emit git-apply-ready binary diffs
    --src-prefix: string  # Custom source path prefix (default a/)
    --dst-prefix: string  # Custom destination path prefix (default b/)
    --find-renames(-M)[=]: string  # Detect renames with optional similarity threshold
    --[no-]follow  # Follow single file history across renames
    -S: string  # Find changes altering occurrences of string
)

# Log output options
type git-log-format-opts = (
    --format=: git-pretty  # Pretty-print commits in given format
    --decorate[=]: string@[short full auto no]  # Ref name decoration style
    --no-decorate  # Suppress ref name decorations
    --[no-]quiet(-q)  # Suppress diff output
    --[no-]remerge-diff  # Diff merge commits against recreated auto-merge
    --no-show-signature  # Skip GPG/SSH commit signature verification
    --no-graph  # Disable ASCII ancestry graph
    --graph-lane-limit=: int  # Limit maximum graph columns
    --[no-]graph-indent  # Indent log lines alongside ancestry graph
    --[no-]encode-email-headers  # RFC 2047 encode non-ASCII email headers
    --full-diff  # Show full commit diff even with pathspecs
    --root  # Show root commits as creation diffs
    --no-commit-id  # Suppress commit ID header lines
    --always  # Show commits even when diff is empty
    -r  # Recurse into subtrees when diffing
    -v  # Show commit message header with diff
    --indexed-objects  # Include objects referenced by the index
    --end-of-options  # Treat remaining args as non-options
)

# Commit limit, committer and date options
type git-log-limit-opts = (
    --max-count(-n): int  # Maximum number of commits to output
    "-<count>": int  # Show only the last <count> commits, as -n <count>
    --committer*: string@git-authors.author  # Match committer name/email regex
    --all  # Include all refs under refs/ and HEAD
    --date: git-date-format  # Commit date display format
    -c  # Combined diff format for merge commits
    --cc  # Dense combined diff format for merge commits
    -t  # Include tree objects in diff output
)

# Revision walk and commit filter options
type git-rev-walk-opts = (
    --skip: int  # Skip <n> commits before starting output
    --since: string  # Commits more recent than date
    --after: string  # Commits more recent than date
    --since-as-filter: string  # Filter visited commits newer than date
    --until: string  # Commits older than date
    --before: string  # Commits older than date
    --max-age: int  # Commits newer than Unix timestamp
    --min-age: int  # Commits older than Unix timestamp
    --author*: string@git-authors.author  # Match author name/email regex
    --grep-reflog*: string  # Match reflog message regex
    --grep*: string  # Match commit message regex
    --all-match  # Require all --grep/--author filters to match
    --invert-grep  # Exclude commits matching --grep
    --regexp-ignore-case(-i)  # Case-insensitive regex matching
    --basic-regexp  # Use basic POSIX regexes for filters
    --extended-regexp(-E)  # Use extended POSIX regexes for filters
    --fixed-strings(-F)  # Match filter patterns as literal strings
    --perl-regexp(-P)  # Use PCRE regexes for filters
    --remove-empty  # Stop traversal when path disappears
    --[no-]merges  # Filter for (or exclude) merge commits
    --min-parents=: int  # Require at least <n> parent commits
    --max-parents=: int  # Allow at most <n> parent commits
    --no-min-parents  # Reset --min-parents limit
    --no-max-parents  # Reset --max-parents limit
    --first-parent  # Follow only first parent at merges
    --exclude-first-parent-only  # Follow only first parent on excluded revisions
    --not  # Invert ^ exclusion prefix for subsequent revs
    --branches[=]: string  # Include all refs/heads/* (matching glob)
    --tags[=]: string  # Include all refs/tags/* (matching glob)
    --remotes[=]: string  # Include all refs/remotes/* (matching glob)
    --glob*=: string  # Include all refs matching glob
    --exclude*=: string  # Exclude refs matching glob from next wildcard
    --exclude-hidden*=: string@[fetch receive uploadpack]  # Exclude hidden refs for section
    --reflog  # Include all objects mentioned by reflogs
    --alternate-refs  # Include tips from alternate object stores
    --single-worktree  # Inspect only current worktree refs/logs
    --ignore-missing  # Ignore invalid object names on input
    --bisect  # Limit via refs/bisect/bad and refs/bisect/good-*
    --stdin  # Read revisions and pathspecs from stdin
    --cherry-mark  # Mark equivalent commits with = vs +
    --cherry-pick  # Omit patch-equivalent commits across symmetric diff
    --left-only  # List only left side of symmetric diff
    --right-only  # List only right side of symmetric diff
    --cherry  # Shorthand for --right-only --cherry-mark --no-merges
    --walk-reflogs(-g)  # Walk reflog entries instead of ancestry
    --merge  # Commits touching unmerged files in HEAD...MERGE_HEAD
    --boundary  # Include excluded boundary commits
    --simplify-by-decoration  # Keep only commits tagged by refs
    --show-pulls  # Include merges bringing changes from side branches
    --full-history  # Do not prune side branches during path simplification
    --dense  # Keep only commits modifying given paths
    --sparse  # Output all walked commits during simplification
    --simplify-merges  # Prune redundant merges from --full-history
    --ancestry-path[=]: string@git-commits.name  # Restrict to direct ancestry path
    --date-order  # Topological sort biased by commit timestamp
    --author-date-order  # Topological sort biased by author timestamp
    --topo-order  # Group commits on branches together
    --reverse  # Emit selected commits in reverse order
    --no-walk[=]: string@[sorted unsorted]  # Show given commits without walking ancestors
    --do-walk  # Override an earlier --no-walk
    --pretty[=]: git-pretty  # Commit message output format
    --abbrev-commit  # Show abbreviated commit hashes
    --no-abbrev-commit  # Show full 40/64-char commit hashes
    --oneline  # Shorthand for --pretty=oneline --abbrev-commit
    --encoding: string  # Transcode log output to character encoding
    --expand-tabs[=]: int  # Expand tabs in log message (default 8)
    --no-expand-tabs  # Do not expand tabs in log message
    --notes[=]*: string@git-notes-refs.ref  # Show commit notes from ref
    --no-notes  # Suppress commit notes
    --show-notes-by-default  # Show default notes when none specified
    --show-signature  # Verify GPG/SSH commit signatures
    --relative-date  # Shorthand for --date=relative
    --parents  # Print parent hashes beside each commit
    --children  # Print child hashes beside each commit
    --left-right  # Mark symmetric diff side (< or >)
    --graph  # Draw ASCII commit ancestry graph
    --show-linear-break[=]: string  # Mark non-linear jumps in non-graph output
    --dd  # Diff merges against first parent
    -m  # Show per-parent diffs for merge commits
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Merge commit diff format
    --no-diff-merges  # Suppress diffs for merge commits
    --combined-all-paths  # List file paths across all parents in combined diff
    --log-size  # Print log message byte length header
    --count  # Print total matching commit count
)

# Log decoration and mailmap options
type git-log-decor-opts = (
    --no-color  # Disable colored output
    --[no-]source  # Show ref name each commit was reached from
    --[no-]use-mailmap  # Map identities through .mailmap
    --[no-]mailmap  # Alias for --use-mailmap
    --clear-decorations  # Clear prior decoration ref filters
    --decorate-refs*: string  # Decorate only refs matching pattern
    --no-decorate-refs  # Clear --decorate-refs patterns
    --decorate-refs-exclude*: string  # Exclude refs matching pattern from decoration
    --no-decorate-refs-exclude  # Clear --decorate-refs-exclude patterns
    -L*: git-log-line-range  # Trace the lines <start>,<end>:<file> or :<funcname>:<file>
)

# Blame and annotation options
type git-blame-opts = (
    --[no-]incremental  # Stream blame entries incrementally
    -b  # Blank SHA-1 for boundary commits
    --[no-]root  # Do not treat root commits as boundaries
    --[no-]show-stats  # Append work-cost statistics
    --[no-]progress  # Show blame progress status
    --[no-]score-debug  # Show move/copy detection scores
    --[no-]show-name(-f)  # Show filename in original commit
    --[no-]show-number(-n)  # Show line number in original commit
    --[no-]porcelain(-p)  # Machine-readable porcelain format
    --[no-]line-porcelain  # Porcelain format repeating commit info per line
    -c  # Use git-annotate output layout
    -t  # Show raw timestamps
    -l  # Show full commit hashes
    -s  # Suppress author name and timestamp
    --[no-]show-email(-e)  # Show author email instead of name
    -w  # Ignore whitespace changes
    --diff-algorithm: string@[default myers minimal patience histogram]  # Select diff algorithm
    --ignore-rev*: git-rev  # Ignore changes introduced by revision
    --no-ignore-rev  # Clear ignored revisions
    --ignore-revs-file*: path  # Ignore revisions listed in file
    --no-ignore-revs-file  # Clear ignored revision files
    --[no-]color-lines  # Dim repeated metadata on consecutive lines
    --[no-]color-by-age  # Color lines by commit age
    -S: path  # Read parent ancestry from revs-file
    --contents: path  # Blame working contents from file (- for stdin)
    --no-contents  # Ignore earlier --contents
    -C[=]*: string  # Detect lines copied from other files
    -M[=]*: string  # Detect lines moved within/across files
    -L*: git-blame-line-range  # Restrict blame to <start>,<end> or :<func>
    --[no-]minimal  # Spend extra cycles to minimize diff
    --reverse  # Walk history forward instead of backward
    --first-parent  # Follow only first parent across merges
    --date: git-date-format  # Timestamp display format
    --since: string  # Stop blaming before given date
    --after: string  # Stop blaming before given date
    --until: string  # Blame state older than given date
    --before: string  # Blame state older than given date
    --[no-]indent-heuristic  # Shift diff hunk boundaries for readability
    --encoding: string  # Transcode author metadata to encoding
    --abbrev[=]: int  # Abbreviate commit hashes to <n> hex digits
    --no-abbrev  # Show full commit hashes
)

# Shared options for `git grep`
type git-grep-opts = (
    --[no-]cached  # Search index blobs instead of worktree
    --no-index  # Search untracked filesystem like grep(1)
    --index  # Search repository index/worktree (default)
    --[no-]untracked  # Include untracked files alongside tracked
    --[no-]exclude-standard  # Respect .gitignore exclusion rules
    --[no-]recurse-submodules  # Recursively search active submodules
    --[no-]invert-match(-v)  # Select non-matching lines
    --[no-]ignore-case(-i)  # Case-insensitive pattern matching
    --[no-]word-regexp(-w)  # Match only whole words
    --[no-]text(-a)  # Process binary files as text
    -I  # Do not match patterns in binary files
    --[no-]textconv  # Run textconv filters on binary files
    --[no-]recursive(-r)  # Descend into subdirectories
    --max-depth: int  # Descend at most <n> directory levels
    --[no-]extended-regexp(-E)  # Use POSIX extended regular expressions
    --[no-]basic-regexp(-G)  # Use POSIX basic regular expressions
    --[no-]fixed-strings(-F)  # Match patterns as literal fixed strings
    --[no-]perl-regexp(-P)  # Use Perl-compatible regular expressions
    --[no-]line-number(-n)  # Prefix 1-based line numbers
    --[no-]column  # Prefix 1-based column number of match
    -h  # Suppress filename prefixes
    -H  # Always show filename prefixes
    --[no-]full-name  # Print paths relative to repository root
    --[no-]files-with-matches(-l)  # Print only names of matching files
    --[no-]name-only  # Synonym for --files-with-matches
    --[no-]files-without-match(-L)  # Print only names of non-matching files
    --[no-]null(-z)  # Output NUL byte after filenames
    --[no-]only-matching(-o)  # Print only matched non-empty parts
    --[no-]count(-c)  # Print match count per file
    --color[=]: string@[always never auto]  # Highlight matching text
    --no-color  # Disable match highlighting
    --[no-]break  # Print blank line between distinct files
    --[no-]heading  # Show filename header above file matches
    --context(-C): int  # Show <n> leading and trailing context lines
    "-<lines>": int  # Show <lines> of context, as -C <lines>
    --no-context  # Reset context lines to zero
    --before-context(-B): int  # Show <n> leading context lines
    --no-before-context  # Reset leading context lines
    --after-context(-A): int  # Show <n> trailing context lines
    --no-after-context  # Reset trailing context lines
    --threads: int  # Number of parallel worker threads
    --no-threads  # Reset worker thread count
    --[no-]show-function(-p)  # Show preceding function header line
    --[no-]function-context(-W)  # Show entire surrounding function
    --[no-]quiet(-q)  # Exit 0 on match without printing output
    --[no-]all-match  # Require file to match every pattern
    --open-files-in-pager(-O)[=]: string  # Open matching files in pager
    --no-open-files-in-pager  # Do not launch pager on matches
    --[no-]ext-grep  # Allow external grep(1) helper
    --max-count(-m): int  # Stop after <n> matches per file
    --no-max-count  # Remove per-file match count limit
)

# Shared options for `git history` subcommands
type git-history-opts = (
    --[no-]dry-run(-n)  # Check rewrite without updating any refs
    --update-refs: string@[branches head]  # Control which descendant refs update
)

# Interactive patch hunk context options shared across checkout, restore, reset and stash.
type git-hunk-opts = (
    --unified(-U): int  # Lines of unified diff context in --patch
    --inter-hunk-context: int  # Fuse hunks within <n> context lines
)

# Commit message cleanup, GPG and rerere options
type git-sequencer-opts = (
    --[no-]edit(-e)  # Edit commit message in editor
    --cleanup: string@[strip whitespace verbatim scissors default]  # Commit message whitespace/comment cleanup
    --no-cleanup  # Reset --cleanup mode
    --[no-]rerere-autoupdate  # Stage reused rerere conflict resolutions
    --no-strategy  # Reset merge strategy
    --no-strategy-option  # Clear -X/--strategy-option values
    --gpg-sign(-S)[=]: string  # GPG/SSH sign commits with optional key ID
    --no-gpg-sign  # Do not sign commits
)

# Fetch depth, shallow and negotiation options
type git-fetch-depth-opts = (
    --[no-]all  # Fetch all configured remotes
    --depth: int  # Truncate history to <n> commits
    --deepen: int  # Deepen shallow history by <n> commits
    --[no-]set-upstream  # Track fetched upstream branch
    --[no-]verbose(-v)  # Verbose transfer output
    --no-upload-pack  # Clear --upload-pack override
    --no-jobs  # Clear --jobs override
    --no-depth  # Clear --depth limit
    --no-shallow-since  # Clear --shallow-since limit
    --no-shallow-exclude  # Clear --shallow-exclude filters
    --no-deepen  # Clear --deepen count
    --no-server-option  # Clear -o/--server-option values
    --negotiation-restrict: git-rev  # Restrict negotiation haves to ancestors
    --no-negotiation-restrict  # Clear --negotiation-restrict
    --no-negotiation-tip  # Clear --negotiation-tip values
    --negotiation-include*: git-rev  # Always send ref during negotiation
    --no-negotiation-include  # Clear --negotiation-include values
)

# Config file location options
type git-config-file-opts = (
    --[no-]global  # Use the global config (~/.gitconfig)
    --[no-]local  # Use repository .git/config
    --[no-]system  # Use system /etc/gitconfig
    --[no-]worktree  # Use per-worktree .git/config.worktree
    --file(-f): path  # Read or write explicit config file
    --no-file  # Clear --file override
    --blob: git-object  # Read config from blob (<rev>:<path>)
    --no-blob  # Clear --blob override
)

# Config value type and scope display options
type git-config-read-opts = (
    --no-file  # Clear --file override
    --blob: git-object  # Read config from blob (<rev>:<path>)
    --no-blob  # Clear --blob override
    --[no-]null(-z)  # NUL-delimit output entries
    --[no-]show-origin  # Print source file/blob/cmdline of each value
    --[no-]show-scope  # Print config scope (worktree/local/global/system)
    --[no-]show-names  # Print config keys beside values
    --type(-t): string@[bool int bool-or-int bool-or-str path expiry-date color]  # Validate and canonicalize value as type
    --no-type  # Unset value type constraint
    --bool  # Canonicalize value as boolean
    --int  # Canonicalize value as integer
    --bool-or-int  # Canonicalize value as bool or int
    --bool-or-str  # Canonicalize value as bool or string
    --path  # Expand ~ and canonicalize as path
    --expiry-date  # Parse value as expiry timestamp
    --[no-]includes  # Follow include.* and includeIf.* directives
)

# Shared note message and formatting options for git notes
type git-notes-message-opts = (
    --message(-m)*: string  # Note paragraph text (repeatable)
    --file(-F)*: path  # Read note text from file (- for stdin)
    --reedit-message(-c): git-object  # Reuse and edit note from object
    --reuse-message(-C): git-object  # Reuse note message verbatim from object
    --[no-]edit(-e)  # Force editing note message in editor
    --[no-]allow-empty  # Allow storing an empty note object
    --separator[=]: string  # Paragraph break string between -m/-F parts
    --no-separator  # Concatenate paragraphs without extra newline
    --[no-]stripspace  # Strip trailing whitespace and comment lines
)

# --- git ------------------------------------------------------------------------------------------

# Print the version or the overview of git, instead of running a command.
@expand git-aliases
@example "Abort a Git rebase, merge, or cherry-pick" "git abort"
@example "List all aliases" "git alias"
@example "Create a new alias" 'git alias "<name>" "<command>"'
@example "Search for an existing alias" "git alias ^<name>"
@example "Initialize a repo with Git annex" "git annex init"
@example "Add a file" "git annex add <path_to_file_or_directory>"
@example "Show the current status of a file or directory" "git annex status <path_to_file_or_directory>"
@example "Synchronize a local repository with a remote" "git annex <remote>"
@example "Get a file or directory" "git annex get <path_to_file_or_directory>"
@example "Display help" "git annex help"
@example "Pack the currently checked out commit into a Zip archive" "git archive-file"
@example "Print a full list of committers to `stdout` instead of to the `AUTHORS` file" "git authors -l"
@example "Append the list of committers to the `AUTHORS` file and open it in the default editor" "git authors"
@example "Append the list of committers, excluding emails, to the `AUTHORS` file and open it in the default editor" "git authors --no-email"
@example "Change the committer and author of a commit" 'git blame-someone-else "<author_someone_example_com>" <commit>'
@example "Open the current repository's CI configuration on its upstream website" "git browse-ci"
@example "Open the current repository's CI configuration on its upstream website for a specific remote" "git browse-ci <remote>"
@example "Open the first upstream in the default browser" "git browse"
@example "Open a specific upstream in the default browser" "git browse <upstream>"
@example "List each branch showing date, latest commit hash, and message" "git brv"
@example "Create a new identity" "git bug user create"
@example "Create a new bug" "git bug add"
@example "Push a new bug entry to a remote" "git bug push"
@example "Pull for updates" "git bug pull"
@example "List existing bugs" "git bug ls"
@example "Filter and sort bugs using a query" 'git bug ls "<status>:<open> <sort>:<edit>"'
@example "Search for bugs by text content" 'git bug ls "<search_query>" baz'
@example "Register the current directory as a workspace" "git bulk --addcurrent <workspace_name>"
@example "Register a workspace for bulk operations" "git bulk --addworkspace <workspace_name> /<path_to_repository>"
@example "Clone a repository inside a specific directory, then register the repository as a workspace" "git bulk --addworkspace <workspace_name> /<path_to_parent_directory> --from <remote_repository_location>"
@example "Clone repositories from a newline-separated list of remote locations, then register them as workspaces" "git bulk --addworkspace <workspace_name> /<path_to_root_directory> --from /<path_to_file>"
@example "List all registered workspaces" "git bulk --listall"
@example "Run a Git command on the repositories of the current workspace" "git bulk <command> <command_arguments>"
@example "Remove a specific workspace" "git bulk --removeworkspace <workspace_name>"
@example "Remove all workspaces" "git bulk --purge"
@example "Update existing file or create a new `History.md` file with the commit messages since the latest Git tag" "git changelog"
@example "List commits from the current version" "git changelog -l"
@example "List a range of commits from the tag named `2.1.0` to now" "git changelog -l -s 2.1.0"
@example "List pretty formatted range of commits between the tag `0.5.0` and the tag `1.0.0`" "git changelog -s 0.5.0 -f 1.0.0"
@example "List pretty formatted range of commits between the commit `0b97430` and the tag `1.0.0`" "git changelog --start-commit 0b97430 -f 1.0.0"
@example "Specify `CHANGELOG.md` as the output file" "git changelog CHANGELOG.md"
@example "Replace contents of current changelog file entirely" "git changelog -p"
@example "Use pathnames, one per line, from `stdin`" "git <<path_to_file_list> check-ignore --stdin"
@example "Reset all tracked files and delete all untracked files" "git clear-soft"
@example "Reset all tracked files and delete all untracked files even if they are included in the `.gitignore`" "git clear"
@example "Generate a changelog from all commits in a Git repository and save it to `CHANGELOG.md`" "git cliff ><CHANGELOG_md>"
@example "Generate a changelog from commits starting from the latest tag and print it to `stdout`" "git cliff -l"
@example "Generate a changelog from commits that belong to the current tag (use `git checkout` on a tag before this)" "git cliff --current"
@example "Generate a changelog from commits that do not belong to a tag" "git cliff -u"
@example "Write the default config file to `cliff.toml` in the current directory" "git cliff -i"
@example "Insert an additional author to the last Git commit" "git coauthor <name> <name_example_com>"
@example "Start the GUI" "git cola"
@example "Start the GUI in amend mode" "git cola --amend"
@example "Prompt for a Git repository" "git cola --prompt"
@example "Open the Git repository at mentioned path" "git cola -r <path_to_git-repository>"
@example "Apply the path filter to the status widget" "git cola -s <filter>"
@example "Display commits since yesterday" "git commits-since <yesterday>"
@example "Display commits since last week" "git commits-since <last_week>"
@example "Display commits since last month" "git commits-since <last_month>"
@example "Display commits since yesterday 2pm" "git commits-since <yesterday_2pm>"
@example "Use an alias" "git <unstage>"
@example "Display all commit hashes and their corresponding commit messages from a specific author" "git contrib <author>"
@example "Print the number of commits per contributor and the total number of commits" "git count --all"
@example "Copy an existing file in a Git repo, staying in the same directory" "git cp <file> <new_file>"
@example "Copy an existing file in a Git repo and place it elsewhere" "git cp <path_to_file> <path_to_new_file>"
@example "Create a local branch" "git create-branch <branch_name>"
@example "Create a branch locally and on origin" "git create-branch -r <branch_name>"
@example "Create a branch locally and on upstream (through forks)" "git create-branch -r upstream <branch_name>"
@example "Delete one or more local and remote Git branches" "git delete-branch <branch_name1> <branch_name2>"
@example "Delete merged branches" "git delete-merged-branches"
@example 'Delete all branches that were "squash-merged" into the current checked out branch' "git delete-squashed-branches"
@example 'Delete all branches that were "squash-merged" into a specific branch' "git delete-squashed-branches <branch_name>"
@example "Delete a specific submodule" "git delete-submodule <path_to_submodule>"
@example "Delete a tag" "git delete-tag <tag_version>"
@example "List files from the current checked out branch that differ from the `main` branch" "git delta <main>"
@example "List files from a specific branch that differ from another specific branch" "git delta <branch_1> <branch_2>"
@example "Display each file in the repository, showing commits and active days" "git effort"
@example "Display files modified by a specific number of commits or more, showing commits and active days" "git effort --above <5>"
@example "Display files modified by a specific author, showing commits and active days" 'git effort -- --author="<username>"'
@example "Display files modified since a specific time/date, showing commits and active days" 'git effort -- --since="<last_month>"'
@example "Display only the specified files or directories, showing commits and active days" "git effort <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Display all files in a specific directory, showing commits and active days" "git effort <path_to_directory>"
@example "Install or upgrade `git-extras` commands" "git extras update"
@example "Display help" "git extras -h"
@example "Display version" "git extras -v"
@example "Calculate contributions for the current Git repository" "git fame"
@example "Exclude files/directories that match the specified `regex`" 'git fame --excl "<regex>"'
@example "Calculate contributions made after the specified date" 'git fame --since "<3_weeks_ago_2021-05-13>"'
@example "Display contributions in the specified format" "git fame --format <pipe_yaml_json_csv_tsv>"
@example "Display contributions per file extension" "git fame -t"
@example "Ignore whitespace changes" "git fame -w"
@example "Detect inter-file line moves and copies" "git fame -C"
@example "Detect intra-file line moves and copies" "git fame -M"
@example "Create and switch to a new feature branch" "git feature <feature_branch>"
@example "Merge a feature branch into the current branch creating a merge commit" "git feature finish <feature_branch>"
@example "Merge a feature branch into the current branch squashing the changes into one commit" "git feature finish --squash <feature_branch>"
@example "Send changes from a specific feature branch to its remote counterpart" "git feature <feature_branch> -r <remote_name>"
@example "Replace a sensitive string in all files" "git filter-repo --replace-text <(echo '<find>==><replacement>')"
@example "Extract a single folder, keeping history" "git filter-repo --path <path_to_folder>"
@example "Remove a single folder, keeping history" "git filter-repo --path <path_to_folder> --invert-paths"
@example "Move everything from sub-folder one level up" "git filter-repo --path-rename <path_to_folder>/:"
@example "Initialize it inside an existing Git repository" "git flow init"
@example "Start developing on a feature branch based on `develop`" "git flow feature start <feature>"
@example "Finish development on a feature branch, merging it into the `develop` branch and deleting it" "git flow feature finish <feature>"
@example "Publish a feature to the remote server" "git flow feature publish <feature>"
@example "Get a feature published by another user" "git flow feature pull origin <feature>"
@example "Clone a Git repository into a new directory" "git force-clone <remote_repository_location> <path_to_directory>"
@example "Clone a Git repository into a new directory, checking out a specific branch" "git force-clone -b <branch_name> <remote_repository_location> <path_to_directory>"
@example "Fork and clone a GitHub repository by its URL" "git fork <https_github_com_tldr-pages_tldr>"
@example "Fork and clone a GitHub repository by its slug" "git fork <tldr-pages_tldr>"
@example "Create an empty local branch" "git fresh-branch <branch_name>"
@example "Extract commit hash ID or quietly exit with a return code of 1" "git <<path_to_archive_tar> get-tar-commit-id"
@example "Create the GitHub pages branch inside the repository in the current directory" "git gh-pages"
@example "Merge all commits not present on the target branch from the source branch to target branch, and delete the source branch" "git graft <source_branch> <target_branch>"
@example "Show total blame count" "git guilt"
@example "Calculate the change in blame between two revisions" "git guilt <first_revision> <last_revision>"
@example "Show author emails instead of names" "git guilt -e"
@example "Ignore whitespace only changes when attributing blame" "git guilt -w"
@example "Find blame delta over the last three weeks" r#'git guilt 'git log --until "3 weeks ago" --format "%H" -n 1''#
@example "Find blame delta over the last three weeks (Git 1.8.5+)" "git guilt @{3.weeks.ago}"
@example "List available templates" "git ignore-io list"
@example "Generate a `.gitignore` template" "git ignore-io <item_a_item_b>"
@example "Show the content of all global and local `.gitignore` files" "git ignore"
@example "Ignore file(s) privately, updating `.git/info/exclude` file" "git ignore <file_pattern> -p"
@example "Ignore file(s) locally, updating local `.gitignore` file" "git ignore <file_pattern>"
@example "Ignore file(s) globally, updating global `.gitignore` file" "git ignore <file_pattern> -g"
@example "Start imerge-based rebase (check out the branch to be rebased, first)" "git imerge rebase <branch_to_rebase_onto>"
@example "Start imerge-based merge (check out the branch to merge into, first)" "git imerge merge <branch_to_be_merged>"
@example "Show ASCII diagram of in-progress merge or rebase" "git imerge diagram"
@example "Continue imerge operation after resolving conflicts (`git add` the conflicted files, first)" "git imerge continue --no-edit"
@example "Wrap up imerge operation, after all conflicts are resolved" "git imerge finish"
@example "Display remote locations, remote and local branches, most recent commit data, and `.git/config` settings" "git info"
@example "Display remote locations, remote and local branches, and most recent commit data" "git info --no-config"
@example "Initialize Git LFS" "git lfs install"
@example "Track files that match a `glob`" "git lfs track '<bin>'"
@example "List tracked patterns" "git lfs track"
@example "List tracked files that have been committed" "git lfs ls-files"
@example "Push all Git LFS objects to the remote server (useful if errors are encountered)" "git lfs push --all <remote_name> <branch_name>"
@example "Fetch all Git LFS objects" "git lfs fetch"
@example "Replace pointer files with actual Git LFS objects" "git lfs checkout"
@example "Show commits that haven't been pushed" "git local-commits"
@example "Disable the ability to commit changes of a local file" "git lock <path_to_file>"
@example "List all local locked files" "git locked"
@example "Commit changes with a generated message" "git magic"
@example "Add untracked files and commit changes with a generated message" "git magic -a"
@example "Commit changes with a custom message" 'git magic -m "<custom_commit_message>"'
@example "Edit the commit message before committing" 'git magic -em "<custom_commit_message>"'
@example "Commit changes and push to remote" "git magic -p"
@example "Commit changes with a force push to remote" "git magic -fp"
@example "Merge a source branch into a specific destination branch" "git merge-into <source_branch> <destination_branch>"
@example "Merge current branch into a specific destination branch" "git merge-into <destination_branch>"
@example "Merge a repository's branch into the current repository's directory" "git merge-repo <path_to_repo> <branch_name> <path_to_directory>"
@example "Merge a remote repository's branch into the current repository's directory, not preserving history" "git merge-repo <path_to_remote_repo> <branch_name> ."
@example "Show commits which aren't shared between the currently checked-out branch and another branch" "git missing <branch>"
@example "Show commits which aren't shared between two branches" "git missing <branch_1> <branch_2>"
@example "Sort and build a tree from `stdin` (non-recursive `git ls-tree` output format is required)" "git <<path_to_tree_txt> mktree"
@example "Check out a specific merge request" "git mr <mr_number>"
@example "Check out a merge request from a specific remote" "git mr <mr_number> <remote>"
@example "Check out a merge request from its URL" "git mr <url>"
@example "Clean up old merge request branches" "git mr clean"
@example "Erase the existence of specific files" "git obliterate <file_1> <file_2>"
@example "Erase the existence of specific files between 2 commits" "git obliterate <file_1> <file_2> -- <commit_hash_1>..<commit_hash_2>"
@example "Send the patches between the current branch and its upstream to a pastebin using `pastebinit`" "git paste"
@example "Pass options to `git format-patch` in order to select a different set of commits (`@^` selects the parent of `HEAD`, and so the currently checked out commit is sent)" "git paste <value>"
@example "Check out a specific pull request" "git pr <pr_number>"
@example "Check out a pull request from a specific remote" "git pr <pr_number> <remote>"
@example "Check out a pull request from its URL" "git pr <url>"
@example "Clean up old pull request branches" "git pr clean"
@example "Rebase the current branch on top of another using a merge commit and only one conflict handling" "git psykorebase <upstream_branch>"
@example "Continue after conflicts have been handled" "git psykorebase --continue"
@example "Specify the branch to rebase" "git psykorebase <upstream_branch> <target_branch>"
@example "Create a pull request for a project on GitHub" "git pull-request <target_branch>"
@example "Change an author's email and name across the whole Git repository" 'git reauthor -o <old_example_com> -e <new_example_com> -n "<name>"'
@example "Change the email and name to the ones defined in the Git config" "git reauthor -o <old_example_com> -c"
@example "Change the email and name of all commits, regardless of their original author" "git reauthor -a -e <name_example_com> -n <name>"
@example "Find the commit the patch applies to and do a rebase" "git rebase-patch <patch_file>"
@example "Create and push a release" "git release <tag_name>"
@example "Create and push a signed release" "git release <tag_name> -s"
@example "Create and push a release with a message" 'git release <tag_name> -m "<message>"'
@example "Rename the branch you are currently on" "git rename-branch <new_branch_name>"
@example "Rename a specific branch" "git rename-branch <old_branch_name> <new_branch_name>"
@example "Change the upstream remote to origin" "git rename-remote <upstream> <origin>"
@example "Rename an existing Git tag locally and remotely" "git rename-tag <old_tag_name> <new_tag_name>"
@example "Reset a file to `HEAD`" "git reset-file <path_to_file>"
@example "Reset a file to a specific commit" "git reset-file <path_to_file> <commit_hash>"
@example "Print the absolute path of the current Git repository" "git root"
@example "Print the current working directory relative to the root of the current Git repository" "git root -r"
@example "Copy specific files from a remote" "git rscp <remote_name> <path_to_file1> <path_to_file2>"
@example "Copy a specific directory from a remote" "git rscp <remote_name> <path_to_directory>"
@example "Copy unstaged files to a specific remote" "git scp <remote_name>"
@example "Copy staged and unstaged files to a remote" "git scp <remote_name> HEAD"
@example "Copy files that has been changed in the last commit and any staged or unstaged files to a remote" "git scp <remote_name> HEAD~1"
@example "Copy specific files to a remote" "git scp <remote_name> <path_to_file1> <path_to_file2>"
@example "Copy a specific directory to a remote" "git scp <remote_name> <path_to_directory>"
@example "Initialize `git-secret` in a local repository" "git secret init"
@example "Grant access to the current Git user's email" "git secret tell -m"
@example "Grant access by email" "git secret tell <email>"
@example "Revoke access by email" "git secret killperson <email>"
@example "List emails with access to secrets" "git secret whoknows"
@example "Register a secret file" "git secret add <path_to_file>"
@example "Encrypt secrets" "git secret hide"
@example "Decrypt secret files" "git secret reveal"
@example "Replace the specified text in the current repository" "git sed '<find_text>' '<replace_text>'"
@example "Replace the specified text and then commit the resulting changes with a standard commit message" "git sed -c '<find_text>' '<replace_text>'"
@example "Replace the specified text, using `regex`" "git sed -f g '<find_text>' '<replace_text>'"
@example "Replace a specific text in all files under a given directory" "git sed '<find_text>' '<replace_text>' -- <path_to_directory>"
@example "Create a Git repository in the current directory and commit all files" "git setup"
@example "Create a Git repository in a specific directory and commit all files" "git setup <path_to_directory>"
@example "Print all branches which are merged into the current head" "git show-merged-branches"
@example "Show a decorated tree graph for all branches annotated with tags and branch names" "git show-tree"
@example "Print all branches which are not merged into the current `HEAD`" "git show-unmerged-branches"
@example "Merge all commits from a specific branch into the current branch as a single commit" "git squash <source_branch>"
@example "Squash all commits starting with a specific commit on the current branch" "git squash <commit>"
@example "Squash the `n` latest commits and commit with a message" 'git squash HEAD~<n> "<message>"'
@example "Squash the `n` latest commits and commit concatenating all individual messages" "git squash --squash-msg HEAD~<n>"
@example "Stamp the last commit message referencing it with the issue number from your bug tracker" "git stamp <issue_number>"
@example "Stamp the last commit message linking it to its review page" "git stamp <Review_https_example_org_path_to_review>"
@example "Stamp the last commit message replacing previous issues with a new one" "git stamp -r <issue_number>"
@example "Show a given author's commits from the last 10 days" "git standup -a <name_email> -d 10"
@example "Show a given author's commits from the last 10 days and whether they are GPG signed" "git standup -a <name_email> -d 10 -g"
@example "Show all the commits from all contributors for the last 10 days" "git standup -a all -d 10"
@example "Display help" "git standup -h"
@example "Convert all lines in a file into Git comments" "git <<path_to_file> stripspace -c"
@example "Display data about a Git repository" "git summary"
@example "Display data about a Git repository since a commit-ish" "git summary <commit_branch_name_tag_name>"
@example "Display data about a Git repository, merging committers using different emails into 1 statistic for each author" "git summary --dedup-by-email"
@example "Display data about a Git repository, showing the number of lines modified by each contributor" "git summary --line"
@example "Sync the current local branch with its remote branch" "git sync"
@example "Sync the current local branch with the remote main branch" "git sync origin main"
@example "Sync without cleaning untracked files" "git sync -s <remote_name> <branch_name>"
@example "Create new files and add them to the index" "git touch <path_to_file1> <path_to_file2>"
@example "Remove the most recent commit" "git undo"
@example "Remove a specific number of the most recent commits" "git undo <3>"
@example "Enable the ability to commit changes of a previously-locked local file" "git unlock <path_to_file>"
@example "Simulate the pack file without unpacking objects" "git <<pack-file_pack> unpack-objects -n"
@example "Suppress percentage progress typically shown by the command" "git <<pack-file_pack> unpack-objects -q"
@example "Unpack a corrupt packfile beyond the first corruption" "git <<pack-file_pack> unpack-objects -r"
@example "Don't write objects containing broken content or links" "git <<pack-file_pack> unpack-objects --strict"
@example "Die, given a pack larger than `size`" "git <<pack-file_pack> unpack-objects --max-input-size=<size>"
@example "Change all files modification time to their last commit date" "git utimes"
@example "Change files modification time that are newer than their last commit date, preserving original modification time of files that were committed from the local repository" "git utimes --newer"
@example "Import commits from another repo" "git --git-dir=../some_other_repo/.git format-patch -k -1 --stdout <commit SHA> | git am -3 -k"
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
    ...command_arguments: string  # The arguments of a command git does not know (an external git-<command>)
    -C*: directory@cwd  # Run as if git was started in this directory (completions follow it)
    --git-dir: directory  # Use this repository (completions read it)
    --work-tree: directory  # Use this working tree (completions read it)
    -c*: git-config-assignment  # Set a configuration variable for this command: key=value
    --config-env*: [key: string@git-config-keys.key "=" env_var: string@env]  # Set a configuration variable from an environment variable: key=ENV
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
    --namespace: string  # Use this git namespace
    --shallow-file: path  # Override path to .git/shallow file
    --no-lazy-fetch  # Do not fetch missing objects from the promisor remote on demand
    --no-optional-locks  # Do not take locks that are only optional
    --no-advice  # Do not print advice hints
    --[no-]literal-pathspecs  # Treat pathspecs as literal strings
    --glob-pathspecs  # Add "glob" magic to all pathspecs
    --noglob-pathspecs  # Add "literal" magic to all pathspecs
    --icase-pathspecs  # Add "icase" magic to all pathspecs
    --list-cmds=: list<string@[main others alias nohelpers config parseopt builtins list-mainporcelain list-ancillarymanipulators list-ancillaryinterrogators list-foreignscminterface list-plumbingmanipulators list-plumbinginterrogators list-synchingrepositories list-synchelpers list-purehelpers list-complete list-guide]>  # List commands by group
    --attr-source: string@git-refs.name  # Read gitattributes from this tree-ish instead of the worktree
]

# --- History and inspection -----------------------------------------------------------------------

# Give an object a human readable name based on an available ref
@example "Create a name with 4 digits for the abbreviated commit hash" "git describe --abbrev=4"
@example "Generate a name with the tag reference path" "git describe --all"
@example "Describe a Git tag" "git describe <v1_0_0>"
@example "Create a name for the last commit of a given branch" "git describe <branch_name>"
export extern "git describe" [
    ...commits: git-object  # Commits or blobs to describe (default: HEAD)
    --[no-]contains  # Find tag that follows the commit
    --[no-]debug  # Explain search strategy on stderr
    --[no-]all  # Use any ref under refs/
    --[no-]tags  # Use lightweight unannotated tags too
    --[no-]long  # Always emit tag-depth-g<hash> long format
    --[no-]first-parent  # Follow only first parent at merges
    --abbrev[=]: int  # Abbreviate object hashes to <n> hex digits
    --no-abbrev  # Show full object hash or exact tag
    --[no-]exact-match  # Output only exact tag matches
    --candidates: int  # Consider up to <n> recent tags (default 10)
    --no-candidates  # Consider 0 candidates (exact match)
    --match*: string  # Consider only tags matching glob pattern
    --no-match  # Clear --match glob patterns
    --exclude*: string  # Ignore tags matching glob pattern
    --no-exclude  # Clear --exclude glob patterns
    --[no-]always  # Fall back to abbreviated commit hash
    --dirty[=]: string  # Append mark when worktree is dirty
    --no-dirty  # Do not check worktree dirtiness
    --broken[=]: string  # Append mark when worktree check fails
    --no-broken  # Do not check broken worktree state
]

# Show changes between commits, commit and working tree, etc
@at-most-one [--base --ours --theirs -0 -c --cc]
@example "Show all uncommitted changes (including staged ones)" "git diff HEAD"
@example "Show only staged (added, but not yet committed) changes" "git diff --staged"
@example 'Show changes from all commits since a given date/time (a date expression, e.g. "1 week 2 days" or an ISO date)' "git diff 'HEAD@<3_months_weeks_days_hours_seconds_ago>}'"
@example "Show diff statistics, like files changed, histogram, and total line insertions/deletions" "git diff --stat <commit>"
@example "Output a summary of file creations, renames, and mode changes since a given commit" "git diff --summary <commit>"
@example "Compare a single file between two branches or commits" "git diff <branch_1>..<branch_2> <path_to_file>"
@example "Compare different files from the current branch to another branch" "git diff <other_branch>:<path_to_file2> <path_to_file1>"
@example "Sync a fork with the master repo" "git diff branch_1 branch_2 # <-- Check difference between branches."
@example "View changes which are new on a feature branch" "git diff master...feature"
@example "Show changes to files WITHOUT considering them a part of git" "git diff --no-index path/to/file/A path/to/file/B"
@example "Sync a fork with the master repo" "git diff branch_1 branch_2                                   # Check difference between branches"
export extern "git diff" [
    rev1?: git-range  # Revision or range to compare (e.g. a..b)
    rev2?: git-rev  # Second revision to compare against
    ...paths: string@git-diff-paths.path  # Limit diff to these paths
    --
    ...pathspecs: string@git-diff-paths.path  # Limit diff to paths after --
    (
        --cached  # Compare staged index changes
        | --staged  # Compare staged index changes
    )*
    --merge-base  # Use merge-base of commits for comparison
    --no-index  # Compare two filesystem paths outside Git
    --base(-1)  # Diff worktree against stage 1 base
    --ours(-2)  # Diff worktree against stage 2 ours
    --theirs(-3)  # Diff worktree against stage 3 theirs
    -0  # Omit unmerged diff hunks
    -c  # Combined diff format for merge commits
    --cc  # Dense combined diff for merge commits
    --[no-]quiet(-q)  # Suppress output and imply --exit-code
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
]

# Show changes using common diff tools
@at-most-one [--dir-diff --no-index]
@at-most-one [--gui --tool --extcmd]
@example "Use the default diff tool to show staged changes" "git difftool --staged"
@example "Use a specific tool to show changes since a given commit" "git difftool -t <opendiff> <commit>"
export extern "git difftool" [
    rev1?: git-range  # Revision or range to compare
    rev2?: git-rev  # Second revision to compare against
    ...paths: string@git-diff-paths.path  # Limit diff to these paths
    --
    ...pathspecs: string@git-diff-paths.path  # Limit diff to paths after --
    (
        --cached  # Compare staged index changes
        | --staged  # Compare staged index changes
    )*
    --merge-base  # Use merge-base of commits for comparison
    --[no-]gui(-g)  # Read tool from diff.guitool instead
    --[no-]dir-diff(-d)  # Copy modified files for full directory diff
    (
        --no-prompt(-y)  # Launch diff tool without prompting
        | --prompt  # Prompt before launching each file diff
    )*
    --[no-]symlinks  # Symlink working tree files in dir-diff
    --tool(-t): string@$GIT_DIFF_TOOLS  # Diff tool program to invoke
    --no-tool  # Clear --tool override
    --[no-]tool-help  # List supported diff tools for --tool
    --[no-]trust-exit-code  # Exit non-zero when diff tool fails
    --extcmd(-x): string  # Custom shell command for viewing diffs
    --no-extcmd  # Clear --extcmd override
    --no-index  # Compare two untracked filesystem paths
    --index  # Compare repository paths (default)
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
]

# Compares files in the working tree and the index
@at-most-one [-0 --base --ours --theirs -c --cc]
@example "Compare only specified files" "git diff-files <path_to_file>"
@example "Show only the names of changed files" "git diff-files --name-only"
@example "Output a summary of extended header information" "git diff-files --summary"
export extern "git diff-files" [
    ...paths: string@git-checkoutable.path  # Restrict comparison to paths
    --
    ...pathspecs: string@git-checkoutable.path  # Restrict comparison to paths after --
    -q  # Remain silent on removed worktree files
    -0  # Omit diff output for unmerged entries
    --base(-1)  # Diff against stage 1 base version
    --ours(-2)  # Diff against stage 2 ours version
    --theirs(-3)  # Diff against stage 3 theirs version
    -c  # Combined diff for unmerged entries
    --cc  # Dense combined diff for unmerged entries
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
]

# Compare a tree to the working tree or index
@example "Compare the working directory with a specific commit" "git diff-index <commit>"
@example "Compare a specific file or directory in working directory with a commit" "git diff-index <commit> <path_to_file_or_directory>"
@example "Compare the working directory with the index (staging area) to check for staged changes" "git diff-index --cached <commit>"
@example "Suppress output and return an exit status to check for differences" "git diff-index --quiet <commit>"
export extern "git diff-index" [
    tree_ish: git-rev  # Tree-ish object to compare against
    ...paths: string@git-tracked-files.path  # Restrict comparison to paths
    --
    ...pathspecs: string@git-tracked-files.path  # Restrict comparison to paths after --
    --cached  # Compare tree-ish only against index
    --merge-base  # Compare merge-base of tree-ish and HEAD
    -m  # Report files missing from worktree too
    -c  # Combined diff format
    --cc  # Dense combined diff format
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
]

# Compare the content and mode of provided blob pairs
export extern "git diff-pairs" [
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
]

# Compares the content and mode of blobs found via two tree objects
@at-most-one [--stdin --merge-base]
@at-most-one [-c --cc]
@example "Compare two tree objects" "git diff-tree <tree-ish1> <tree-ish2>"
@example "Show changes between two specific commits" "git diff-tree -r <commit1> <commit2>"
@example "Display changes in patch format" "git diff-tree -p <tree-ish1> <tree-ish2>"
@example "Filter changes by a specific path" "git diff-tree <tree-ish1> <tree-ish2> -- <path_to_file_or_directory>"
@example "List files changed in a given commit" "git diff-tree --no-commit-id --name-only -r [HASH]"
export extern "git diff-tree" [
    tree_ish?: git-rev  # Tree or commit to compare
    other_tree_ish?: git-rev  # Second tree or commit to compare
    ...paths: string@git-tracked-files.path  # Restrict comparison to paths
    --
    ...pathspecs: string@git-tracked-files.path  # Restrict comparison to paths after --
    --stdin  # Read commits and trees from stdin
    --merge-base  # Use merge-base between two commits
    -r  # Recurse into subtrees
    -t  # Show tree entries themselves with -r
    -m  # Show diffs for merge commits
    -v  # Prepend commit log message header
    --no-commit-id  # Suppress commit hash header line
    --root  # Diff initial commits against empty tree
    --always  # Show commit header even if diff empty
    -c  # Combined diff format for merge commits
    --cc  # Dense combined diff for merge commits
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Merge commit diff format
    --no-diff-merges  # Suppress diffs for merge commits
    --[no-]remerge-diff  # Diff merge against recreated auto-merge
    --combined-all-paths  # Show filenames across all merge parents
    --format=: git-pretty  # Pretty-print commit header in format
    --pretty[=]: git-pretty  # Pretty-print commit header in format
    --oneline  # One-line commit header shorthand
    --abbrev-commit  # Abbreviate commit hashes in headers
    --no-abbrev-commit  # Show full commit hashes in headers
    --encoding: string  # Transcode commit message to encoding
    --date: git-date-format  # Commit date display format
    --notes[=]*: string@git-notes-refs.ref  # Show commit notes from ref
    --no-notes  # Suppress commit notes
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
]

# Compare two commit ranges (e.g. two versions of a branch)
@example "Diff the changes of two individual commits" "git range-diff <commit_1>^! <commit_2>^!"
@example "Diff the changes of ours and theirs from their common ancestor, e.g. after an interactive rebase" "git range-diff <theirs>...<ours>"
@example "Diff the changes of two commit ranges, e.g. to check whether conflicts have been resolved appropriately when rebasing commits from `base1` to `base2`" "git range-diff <base1>..<rev1> <base2>..<rev2>"
export extern "git range-diff" [
    range1: git-range  # Symmetric range, first a..b range, or base
    range2?: git-range  # Second a..b range, or old-tip commit
    rev3?: git-rev  # New-tip commit in <base> <old> <new> form
    --
    ...paths: string@git-tracked-files.path  # Restrict range comparison to paths
    --creation-factor: int  # Creation weighting percentage (default 60)
    --no-creation-factor  # Reset --creation-factor to default
    --no-dual-color  # Use standard single-level diff coloring
    --dual-color  # Color outer diff and inner patch markers
    --notes[=]*: string@git-notes-refs.ref  # Compare commit notes from ref
    --no-notes  # Ignore commit notes during comparison
    --diff-merges: string@[off none on first-parent "1" separate m combined c dense-combined cc remerge r]  # Include merge commits using diff style
    --no-diff-merges  # Omit merge commits from comparison
    --max-memory: string  # Cost matrix memory cap (default 4G)
    --no-max-memory  # Reset cost matrix memory cap
    --[no-]remerge-diff  # Compare merges via recreated auto-merges
    --[no-]left-only  # Emit only commits from first range
    --[no-]right-only  # Emit only commits from second range
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
]

# Print lines matching a pattern
@at-most-one [--cached --untracked --no-index]
@at-most-one [--extended-regexp --basic-regexp --fixed-strings --perl-regexp]
@at-most-one [--text -I]
@example "Search for a string in files in the current `HEAD`" 'git grep "<search_string>"'
@example "Search for a string in files matching a `glob` pattern in the current `HEAD`" 'git grep "<search_string>" -- "<ext>"'
@example "Search for a string, including submodules" 'git grep --recurse-submodules "<search_string>"'
@example "Search for a string at a specific point in history" 'git grep "<search_string>" <HEAD_2>'
export extern "git grep" [
    pattern: string  # Search pattern (regex or fixed string)
    ...targets: git-grep-target  # Revisions or tracked paths to search
    --
    ...paths: string@git-tracked-files.path  # Restrict search to paths after --
    ...git-grep-opts
]

# Print lines matching the -e or -f patterns
@at-most-one [--cached --untracked --no-index]
@at-most-one [--extended-regexp --basic-regexp --fixed-strings --perl-regexp]
@at-most-one [--text -I]
export extern "git grep" [
    (
        -e*: string  # Pattern to match (repeatable)
        | -f*: path  # Read newline-separated patterns from file
    )+
    ...targets: git-grep-target  # Revisions or tracked paths to search
    --
    ...paths: string@git-tracked-files.path  # Restrict search to paths after --
    --and*  # Combine pattern expressions with AND
    --or*  # Combine pattern expressions with OR
    --not*  # Negate following pattern expression
    ...git-grep-opts
]

# EXPERIMENTAL: Rewrite history
export extern "git history" [
]

# Drop a commit from the history
export extern "git history drop" [
    commit: git-commit-rev  # Commit to drop from history
    ...git-history-opts
    --empty: string@[drop keep abort]  # Action when descendants become empty
]

# Fix up a commit with the staged changes
export extern "git history fixup" [
    commit: git-commit-rev  # Target commit to fold staged changes into
    ...git-history-opts
    --[no-]reedit-message  # Open editor to update commit message
    --empty: string@[drop keep abort]  # Action when target commit becomes empty
]

# Rewrite the commit message of a commit
export extern "git history reword" [
    commit: git-commit-rev  # Commit whose message to rewrite
    ...git-history-opts
]

# Split a commit into two
export extern "git history split" [
    commit: git-commit-rev  # Commit to split in two
    ...paths: string@git-tracked-files.path  # Limit split-out hunks to paths
    --
    ...pathspecs: string@git-tracked-files.path  # Limit split-out hunks to paths after --
    ...git-history-opts
]

# Show commit logs
@example "Show the history of a particular file or directory, including differences" "git log -p <path_to_file_or_directory>"
@example "Show an overview of which file(s) changed in each commit" "git log --stat"
@example "Show a graph of commits in the current branch using only the first line of each commit message" "git log --oneline --graph"
@example "Show a graph of all commits, tags, and branches in the entire repo" "git log --oneline --decorate --all --graph"
@example "Show only commits with messages that include a specific string, ignoring case" "git log -i --grep <search_string>"
@example "Show the last `n` number of commits from a certain author" 'git log -n <n> --author "<author>"'
@example "Show commits between two dates (yyyy-mm-dd)" 'git log --before "<2017-01-29>" --after "<2017-01-17>"'
@example "Sync a fork with the master repo" "git log # <-- Show all of the commits."
@example "Display the commit history of a set of files" 'git log --pretty=email --patch-with-stat --reverse --full-index -- Admin\*.py > Sripts.patch'
@example "View commits which would be pushed" "git log @{u}.."
@example "View changes which are new on a feature branch" "git log -p feature --not master"
@example "Sync a fork with the master repo" "git log                                                      # Show all the commits"
@example "Check any signatures it finds and list them in its output" 'git log --pretty="format:%h %G? %aN %s"'
@example "Displays formatted log of commits for a repo" "git log --all --decorate --oneline --graph"
export extern "git log" [
    ...revs: git-range  # Revisions or ranges (e.g. main, ^v1.0, a..b)
    --
    ...paths: string@git-tracked-files.path  # Limit commit history to paths
    ...git-log-format-opts
    ...git-log-limit-opts
    ...git-rev-walk-opts
    ...git-log-decor-opts
    ...git-patch-stat-opts
    ...git-diff-opts
]

# Show various types of objects
@example "Show information about a specific commit, tag, or branch (such as `HEAD` for the latest commit)" "git show <commit_tag_branch>"
@example "Show a summary of changes in a specific commit" "git show --summary <commit>"
@example "Ignore whitespace when comparing lines" "git show -w"
@example "Show a commit's message in a single line, suppressing the diff output" "git show --oneline -s <commit>"
@example "Show diff statistics for changed files (such as lines added and removed)" "git show --stat <commit>"
@example "Show a simplified list of all files changed in a commit (modified, added, and deleted)" "git show --name-only <commit>"
@example "Show the contents of a file as it was at a given revision (e.g. branch, tag, or commit)" "git show <revision>:<path_to_file>"
@example "Sync a fork with the master repo" "git show 83fb499 # <-- Show what a commit did."
@example "Sync a fork with the master repo" "git show 83fb499:path/to/file.ext # <-- Show the file as it was in 83fb499."
@example "Revisions can also be identified with `:/text`" "git show :/cool"
@example "Porcelain-ly List files changed in a given commit; user-facing approach" 'git show --pretty="" --name-only bd61ad98'
@example "Sync a fork with the master repo" "git show 83fb499                                             # Show what a commit did."
@example "Sync a fork with the master repo" "git show 83fb499:path/fo/file.ext                            # Shows the file as it appeared at 83fb499."
export extern "git show" [
    ...objects: git-object  # Objects or <rev>:<path> to show (default: HEAD)
    --
    ...paths: string@git-tracked-files.path  # Limit commit diff output to paths
    ...git-log-format-opts
    ...git-log-limit-opts
    ...git-rev-walk-opts
    ...git-log-decor-opts
    ...git-patch-stat-opts
    ...git-diff-opts
]

# Show logs with differences each commit introduces
export extern "git whatchanged" [
    ...revs: git-range  # Revisions or ranges to list (default: HEAD)
    --
    ...paths: string@git-tracked-files.path  # Limit commit history to paths
    --[no-]i-still-use-this  # Acknowledge deprecated command in Git 2.56
    ...git-log-format-opts
    ...git-log-limit-opts
    ...git-rev-walk-opts
    ...git-log-decor-opts
    ...git-patch-stat-opts
    ...git-diff-opts
]

# Summarize `git log` output
@example "View a summary of all the commits made, sorted by the number of commits made" "git shortlog -n"
@example "View a summary of all the commits made, grouped by the committer identities (name and email)" "git shortlog -c"
@example "View a summary of the last 5 commits (i.e. specify a revision range)" "git shortlog HEAD~5..HEAD"
@example "View all users, emails, and the number of commits in the current branch" "git shortlog -sne"
@example "View all users, emails, and the number of commits in all branches" "git shortlog -sne --all"
export extern "git shortlog" [
    ...revs: git-range  # Revisions or ranges to summarize (default: HEAD)
    --
    ...paths: string@git-tracked-files.path  # Restrict summary to tracked paths
    --[no-]committer(-c)  # Group commits by committer identity
    --[no-]numbered(-n)  # Sort output by commit count per group
    --[no-]summary(-s)  # Show only commit counts without subjects
    --[no-]email(-e)  # Show email address alongside each name
    -w[=]: git-shortlog-wrap  # Wrap lines, at <width>[,<indent1>[,<indent2>]] (default 76,6,9)
    --no-w  # Disable output line wrapping
    --group*: git-shortlog-group  # Group commits by author/committer/trailer
    --no-group  # Clear earlier --group fields
    --max-count: int  # Maximum number of commits to summarize
    "-<count>": int  # Summarize only the last <count> commits
    --all  # Include all refs under refs/ and HEAD
    --format=: git-pretty  # Custom format for each listed commit
    --pretty[=]: git-pretty  # Pretty format for each listed commit
    --date: git-date-format  # Date format for formatted timestamps
    --abbrev[=]: int  # Abbreviate object hashes to <n> digits
    --no-abbrev  # Show full object hashes
    --follow[=]: string@[merges]  # Follow single-file history across renames
    --no-follow  # Disable rename history following
    -t  # Include tree objects in diff traversal
    --cc  # Dense combined diff traversal for merges
    ...git-rev-walk-opts
]

# Manage reflog information
@example "Show the reflog for a given branch" "git reflog <branch_name>"
@example "Show only the 5 latest entries in the reflog" "git reflog -n 5"
@example "Mark all reflog entries for deletion via garbage collection" "git reflog --all --expire now"
export extern "git reflog" [
    ...refs: git-rev  # References whose reflog to show (default: HEAD)
    --
    ...paths: string@git-tracked-files.path  # Restrict reflog walk to paths
    ...git-log-format-opts
    ...git-log-limit-opts
    ...git-rev-walk-opts
    ...git-log-decor-opts
    ...git-patch-stat-opts
    ...git-diff-opts
]

# Show the log of a reference
export extern "git reflog show" [
    ...refs: git-rev  # References whose reflog to show (default: HEAD)
    --
    ...paths: string@git-tracked-files.path  # Restrict reflog walk to paths
    ...git-log-format-opts
    ...git-log-limit-opts
    ...git-rev-walk-opts
    ...git-log-decor-opts
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
]

# List all references which have a reflog
export extern "git reflog list" [
]

# Check whether a ref has a reflog
export extern "git reflog exists" [
    ref: string@git-full-refs.ref  # Fully qualified reference to check
]

# Write a new entry to the reflog of a reference
export extern "git reflog write" [
    ref: string@git-full-refs.ref  # Reference whose reflog to append to
    old_oid: git-rev  # Expected old object ID of reference
    new_oid: git-rev  # New object ID recorded for reference
    message: string  # Reflog message string
]

# Delete single entries from the reflog
export extern "git reflog delete" [
    ...entries: string@git-reflog.entry  # Reflog entries to delete (e.g. HEAD@{2})
    --[no-]dry-run(-n)  # Report entries without deleting them
    --[no-]rewrite  # Chain following entry old-oid to predecessor
    --[no-]updateref  # Update ref tip if top entry is deleted
    --[no-]verbose  # Print detailed deletion progress
]

# Remove the reflog of the given references completely
export extern "git reflog drop" [
    ...refs: string@git-full-refs.ref  # References whose reflog to drop
    --[no-]all  # Drop reflogs across all references
    --[no-]single-worktree  # Restrict --all to current worktree only
]

# Prune older reflog entries
export extern "git reflog expire" [
    ...refs: string@git-full-refs.ref  # References whose reflogs to prune
    --[no-]dry-run(-n)  # Report entries that would be pruned
    --[no-]rewrite  # Chain following entry old-oid after pruning
    --[no-]updateref  # Update reference tip to top surviving entry
    --[no-]verbose  # Print per-entry pruning decisions
    --expire: git-expire-time  # Prune entries older than timestamp
    --expire-unreachable: git-expire-time  # Prune unreachable entries older than time
    --[no-]stale-fix  # Prune entries pointing to broken commits
    --[no-]all  # Prune reflogs across all references
    --[no-]single-worktree  # Restrict --all to current worktree only
]

# Annotate file lines with commit information
@example "Print a file with the author name and commit hash prepended to each line" "git annotate <path_to_file>"
@example "Print a file with the author email and commit hash prepended to each line" "git annotate -e <path_to_file>"
@example "Print only the lines of the function whose name matches a `regex`" "git annotate -L :<regex> <path_to_file>"
export extern "git annotate" [
    file: string@git-tracked-files.path  # Tracked file to annotate
    ...git-blame-opts
]

# Annotate file lines as of a revision
export extern "git annotate" [
    rev: git-range  # Revision or range to annotate (e.g. main, v1..v2)
    file: string@git-tracked-files.path  # Tracked file to annotate
    ...git-blame-opts
]

# Annotate file lines, of the file after --
export extern "git annotate" [
    rev?: git-range  # Revision or range to annotate
    --
    file: string@git-tracked-files.path  # Tracked file to annotate
    ...git-blame-opts
]

# Show what revision and author last modified each line of a file
@example "Print a file with authorship info (author name and commit hash)" "git blame <path_to_file>"
@example "Print the author's email instead of their name" "git blame -e <path_to_file>"
@example "Print a file with authorship info as of a specific commit" "git blame <commit> <path_to_file>"
@example "Print a file with authorship info before a specific commit" "git blame <commit>~ <path_to_file>"
@example "Print a file with authorship info starting at a given line" "git blame -L <123> <path_to_file>"
@example "Annotate a specific line range of a file" "git blame -L <start_line>,<end_line> <path_to_file>"
@example "Annotate 10 lines of a file starting at the first line matching a given text" "git blame -L '/<text>/',+10 <path_to_file>"
@example "Annotate a file ignoring whitespaces and line moves" "git blame -w -C -C -C <path_to_file>"
@example "See who committed which line in a file" "git blame [FILE]"
@example "See who commited which line in a file" "git blame <file>"
export extern "git blame(pickaxe)" [
    file: string@git-tracked-files.path  # Tracked file to blame
    ...git-blame-opts
]

# Show what revision and author last modified each line, as of a revision
export extern "git blame(pickaxe)" [
    rev: git-range  # Revision or range to blame (e.g. main, v1..v2)
    file: string@git-tracked-files.path  # Tracked file to blame
    ...git-blame-opts
]

# Show what revision and author last modified each line of the file after --
export extern "git blame(pickaxe)" [
    rev?: git-range  # Revision or range to blame
    --
    file: string@git-tracked-files.path  # Tracked file to blame
    ...git-blame-opts
]

# Show branches and their commits
@at-most-one [--topo-order --date-order]
@at-most-one [--more --list --independent --merge-base]
@at-most-one [--reflog --all]
@at-most-one [--reflog --remotes]
@at-most-one [--reflog --more]
@at-most-one [--reflog --independent]
@at-most-one [--reflog --merge-base]
@example "Show a summary of the latest commit on a branch" "git show-branch <branch_name_ref_commit>"
@example "Compare commits in the history of multiple commits or branches" "git show-branch <branch_name1_ref1_commit1> <branch_name2_ref2_commit2>"
@example "Compare all remote tracking branches" "git show-branch -r"
@example "Compare both local and remote tracking branches" "git show-branch -a"
@example "List the latest commits in all branches" "git show-branch -a --list"
@example "Compare a given branch with the current branch" "git show-branch --current <commit_branch_name_ref>"
@example "Display the commit name instead of the relative name" "git show-branch --sha1-name --current <current_branch_name_ref>"
@example "Keep going a given number of commits past the common ancestor" "git show-branch --more=<5> <branch_name1_ref1_commit1> <branch_name2_ref2_commit2>"
export extern "git show-branch" [
    ...revs: git-rev  # Branches, commits, or ref globs to compare
    --[no-]all(-a)  # Show both remote-tracking and local branches
    --[no-]remotes(-r)  # Show remote-tracking branches
    --color[=]: string@[always never auto]  # Colorize branch column indicators
    --no-color  # Disable colored indicators
    --more[=]: int  # Show <n> more commits past common ancestor
    --no-more  # Stop at common ancestor
    --[no-]list  # List commits without ancestry matrix
    --no-name  # Suppress symbolic commit naming strings
    --name  # Show symbolic commit naming strings
    --[no-]current  # Include currently checked-out branch
    --[no-]sha1-name  # Identify commits by abbreviated hash
    --[no-]merge-base  # Show merge bases of given tips
    --[no-]independent  # List tips unreachable from any other tip
    --topo-order  # Sort commits in topological graph order
    --date-order  # Sort commits by commit timestamp order
    --[no-]topics  # Show only commits not on first branch
    --[no-]sparse  # Include merges reachable from a single tip
    --reflog(-g)[=]: git-show-branch-reflog  # Show <n>[,<base>] reflog entries
]

# EXPERIMENTAL: Pretty format revisions on demand
export extern "git format-rev" [
    --stdin-mode: string@[revs rev text]  # How stdin lines/records are parsed
    --format: git-pretty  # Pretty format string to apply
    --notes*: string@git-notes-refs.ref  # Display commit notes from ref
    --no-notes  # Disable commit notes display
    --null(-z)  # NUL-terminate both input and output records
    --[no-]null-input  # Read NUL-terminated input records
    --[no-]null-output  # Emit NUL-terminated output records
]

# EXPERIMENTAL: Show when files were last modified
export extern "git last-modified" [
    rev?: git-range  # Revision or range to search (default: HEAD)
    ...paths: string@git-tracked-files.path  # Report last commit touching paths
    --
    ...pathspecs: string@git-tracked-files.path  # Report paths after --
    --[no-]recursive(-r)  # Recurse into all subdirectories
    --[no-]show-trees(-t)  # Include directory tree entries in output
    --max-depth: int  # Maximum subtree recursion depth
    -z  # Terminate output records with NUL byte
    --no-z  # Terminate output records with newline
    ...git-log-limit-opts
    ...git-rev-walk-opts
]

# Find symbolic names for given revs
@at-most-one [--all --annotate-stdin --stdin]
@example "Show the name for `HEAD`" "git name-rev HEAD"
@example "Show only the name" "git name-rev --name-only HEAD"
@example "Enumerate all matching ref names" "git name-rev --all"
@example "Use only tags to name the commit" "git name-rev --tags HEAD"
@example "Exit with a non-zero status code instead of printing `undefined` for unknown commits" "git name-rev --no-undefined <commit-ish>"
@example "Show names for multiple commits" "git name-rev HEAD~1 HEAD~2 main"
@example "Restrict names to branch refs" "git name-rev --refs refs/heads/ <commit-ish>"
export extern "git name-rev" [
    ...commits: git-commit-rev  # Commits to name symbolically
    --[no-]name-only  # Print only symbolic names without hashes
    --[no-]tags  # Use only tags when naming commits
    --refs*: string  # Restrict candidate refs to glob pattern
    --no-refs  # Clear --refs glob patterns
    --exclude*: string  # Exclude candidate refs matching pattern
    --no-exclude  # Clear --exclude glob patterns
    --[no-]all  # Name all commits reachable from all refs
    --[no-]annotate-stdin  # Replace object hashes on stdin with names
    --[no-]stdin  # Deprecated alias for --annotate-stdin
    --[no-]undefined  # Print undefined when commit cannot be named
    --[no-]always  # Fall back to abbreviated hash when unnamed
    --[no-]peel-tag  # Dereference tag inputs to target commits
]

# Lists commit objects in reverse chronological order
@at-most-one [--exclude-promisor-objects --missing]
@example "List all commits on the current branch" "git rev-list HEAD"
@example "Print the latest commit that changed (add/edit/remove) a specific file on the current branch" "git rev-list -n 1 HEAD -- <path_to_file>"
@example "List commits more recent than a specific date, on a specific branch" 'git rev-list --since "<2019-12-01_00_00_00>" <branch_name>'
@example "List all merge commits on a specific commit" "git rev-list --merges <commit>"
@example "Print the number of commits since a specific tag" "git rev-list <tag_name>..HEAD --count"
export extern "git rev-list" [
    ...commits: git-range  # Commits and ranges to traverse
    --
    ...paths: string@git-tracked-files.path  # Restrict traversal to tracked paths
    ...git-log-limit-opts
    ...git-rev-walk-opts
    --format=: git-pretty  # Pretty-print commits in format
    --abbrev[=]: int  # Abbreviate object hashes to <n> digits
    --no-abbrev  # Show full object hashes
    --quiet  # Suppress output (test reachability/objects)
    --objects  # Include tree and blob IDs referenced
    --objects-edge  # Include objects of excluded edge commits
    --objects-edge-aggressive  # Search harder for excluded edge objects
    --indexed-objects  # Include objects referenced by index
    --verify-objects  # Verify object hashes and pack contents
    --[no-]object-names  # Print path hints beside --objects IDs
    --unpacked[=]: path  # Restrict to unpacked objects
    --no-kept-objects[=]: string  # Omit objects in .keep packfiles
    --filter*=: git-object-filter  # Omit objects matching partial-clone filter
    --no-filter  # Clear object filters
    --filter-provided-objects  # Apply --filter to given tip objects too
    --filter-print-omitted  # Print objects omitted by --filter
    --missing=: string@[error allow-any allow-promisor print print-info]  # Handling for missing objects encountered
    --missing-only  # Output only missing object IDs
    --exclude-promisor-objects  # Stop walk at promisor pack objects
    --connectivity-check=: git-connectivity-mode  # Check reachability closure of tips
    --disk-usage[=]: string@[human]  # Sum total byte size of walked objects
    --header  # Print raw commit headers NUL-terminated
    --[no-]commit-header  # Show or omit commit <oid> header lines
    --timestamp  # Prepend raw commit Unix timestamp
    -z  # Delimit output records with NUL bytes
    --bisect-vars  # Output shell variables for git-bisect
    --bisect-all  # Output all bisect candidates by distance
    --use-bitmap-index  # Accelerate count/objects via .bitmap
    --test-bitmap  # Verify bitmap walk against regular walk
    --progress=: string  # Report traversal progress with title
    --maximal-only  # Keep only commits unreachable from others
    --in-commit-order  # Emit trees and blobs in commit order
    --end-of-options  # Treat remaining args as revisions
]

# Pick out and massage parameters
@requires [--keep-dashdash --stop-at-non-option --stuck-long] [--parseopt]
@at-most-one [--parseopt --sq-quote]
@example "Write a commit-graph file containing all commits in the current commit-graph file along with those reachable from `HEAD`" "git rev-parse <HEAD> | git commit-graph write --stdin-commits --append"
@example "Get the commit hash of a branch" "git rev-parse <branch_name>"
@example "Get the current branch name" "git rev-parse --abbrev-ref <HEAD>"
@example "Get the absolute path to the root directory" "git rev-parse --show-toplevel"
export extern "git rev-parse" [
    ...revisions: git-rev-or-object  # Revisions, ranges, or <rev>:<path> specs
    --
    ...paths: path  # File paths passed after --
    --parseopt  # Parse options from specification on stdin
    --sq-quote  # Shell-quote arguments as a single line
    --[no-]keep-dashdash  # Preserve `--` token in --parseopt output
    --[no-]stop-at-non-option  # Stop --parseopt at first non-option arg
    --[no-]stuck-long  # Emit --opt=val stuck form in --parseopt
    --revs-only  # Output only parameters meant for rev-list
    --no-revs  # Omit parameters meant for rev-list
    --[no-]flags  # Output or omit flag-like parameters
    --default: git-rev  # Fallback revision when none is given
    --prefix: directory  # Resolve paths relative to subdirectory
    --verify  # Verify single object parameter resolves
    --quiet(-q)  # Silence error message when --verify fails
    --sq  # Format output quoted for POSIX shell
    --short[=]: int  # Abbreviate object hashes to <n> digits
    --not*  # Toggle ^ exclusion prefix on subsequent revs
    --abbrev-ref[=]: string@[strict loose]  # Print short non-ambiguous ref name
    --symbolic  # Echo revisions in symbolic input form
    --symbolic-full-name  # Print full refs/* symbolic ref names
    --output-object-format=: string@[sha1 sha256 storage]  # Translate output hashes to object format
    --all  # List all refs under refs/
    --bisect  # List refs/bisect/bad and negated good refs
    --branches[=]*: string  # List branches under refs/heads/
    --tags[=]*: string  # List tags under refs/tags/
    --remotes[=]*: string  # List remote refs under refs/remotes/
    --glob*=: string  # List all refs matching shell glob
    --exclude*=: string  # Exclude refs matching glob from next list
    --exclude-hidden*=: string@[fetch receive uploadpack]  # Exclude hidden refs for transfer section
    --disambiguate=: string  # List all objects starting with hex prefix
    --local-env-vars  # Print repo-local GIT_* variable names
    --path-format*=: string@[absolute relative]  # Format subsequent repo paths
    --git-dir*  # Print path to .git repository directory
    --git-common-dir*  # Print path to shared common .git dir
    --absolute-git-dir*  # Print canonicalized absolute .git path
    --resolve-git-dir*: path  # Resolve .git file or directory to gitdir
    --git-path*: path  # Resolve path inside $GIT_DIR
    --show-toplevel*  # Print root directory of working tree
    --show-superproject-working-tree*  # Print root of enclosing superproject
    --shared-index-path*  # Print shared index path in split-index mode
    --is-inside-git-dir*  # Print whether cwd is inside .git directory
    --is-inside-work-tree*  # Print whether cwd is inside working tree
    --is-bare-repository*  # Print whether repository is bare
    --is-shallow-repository*  # Print whether repository is shallow
    --show-cdup*  # Print relative ../ path up to toplevel
    --show-prefix*  # Print cwd path relative to toplevel
    --show-object-format[=]: string@[storage input output compat]  # Print repository hash algorithm name
    --show-ref-format  # Print reference storage backend format
    --show-ref-storage-format  # Print reference storage backend URI/name
    --show-object-storage-format  # Print object storage backend URI/name
    --since=: string  # Convert date string into --max-age=<epoch>
    --after=: string  # Convert date string into --max-age=<epoch>
    --until=: string  # Convert date string into --min-age=<epoch>
    --before=: string  # Convert date string into --min-age=<epoch>
    -n: int  # Pass through -n <count> limit flag
    --end-of-options  # Treat remaining args as revisions/paths
]

# --- git branch -----------------------------------------------------------------------------------

# List, create, or delete branches
@at-most-one [--delete -D --move -M --copy -C --list --show-current --edit-description --set-upstream-to --unset-upstream --delete-merged]
@at-most-one [--all --remotes]
@requires [--dry-run] [--delete-merged]
@example "List all branches (local and remote; the current branch is highlighted by `*`)" "git branch -a"
@example "List which branches include a specific Git commit in their history" "git branch -a --contains <commit_hash>"
@example "Show the name of the current branch" "git branch --show-current"
@example "Create new branch based on the current commit" "git branch <branch_name>"
@example "Create new branch based on a specific commit" "git branch <branch_name> <commit_hash>"
@example "Rename a branch" "git branch -m <old_branch_name> <new_branch_name>"
@example "Delete a local branch (you must switch to a different branch before doing this)" "git branch -d <branch_name>"
@example 'Delete the branch "branch_name"' "git branch -D [BRANCH]"
@example "Make an existing branch track a remote branch" "git branch -u upstream/foo"
@example "Sync a fork with the master repo" "git branch -va # <-- List local - remote branches."
@example "Branches: To delete the branch <branch>" "git branch -D <branch>"
@example "Branches: To delete a local <branch>" "git branch -d <branch>"
@example "Branches: To delete all branches on remote that are already merged" 'git branch --merged | egrep -v "(^*|main|dev)" | xargs git branch -d'
@example "Sync a fork with the master repo" "git branch -va                                               # List local - remote branches"
export extern "git branch" [
    branch?: string@git-branch-names.name  # Branch to create, rename, copy, or delete
    ...start: git-rev  # Start-point commit, new name, or extra branches
    --verbose(-v)*  # Show commit subject; twice for upstream status
    --no-verbose  # Reset verbosity
    --[no-]quiet(-q)  # Suppress informational messages
    --track(-t)[=]: string@[direct inherit]  # Set upstream tracking mode
    --no-track  # Do not set upstream tracking configuration
    --set-upstream-to(-u): string@git-refs.name  # Set upstream tracking branch
    --no-set-upstream-to  # Clear --set-upstream-to
    --[no-]unset-upstream  # Remove upstream configuration
    --color[=]: string@[always never auto]  # Colorize branch output
    --no-color  # Disable colored output
    --remotes(-r)  # List or delete remote-tracking branches
    --all(-a)  # List both remote-tracking and local branches
    --contains(--with)?*: git-rev  # Only branches containing commit (default HEAD)
    --no-contains(--without)?*: git-rev  # Only branches not containing commit
    --abbrev[=]: int  # Abbreviate object hashes to <n> hex digits
    --no-abbrev  # Display full object hashes
    --[no-]delete(-d)  # Delete fully merged branches
    -D  # Force-delete branches regardless of merge status
    --[no-]move(-m)  # Move or rename a branch and its reflog
    -M  # Force-rename a branch even if target exists
    --[no-]copy(-c)  # Copy a branch with its config and reflog
    -C  # Force-copy a branch even if target exists
    --[no-]list(-l)  # List branches matching pattern(s)
    --[no-]show-current  # Print current branch name and exit
    --[no-]create-reflog  # Create the branch reflog
    --[no-]edit-description  # Open editor on branch.<name>.description
    --delete-merged*: string@git-refs.name  # Delete merged branches matching upstream
    --[no-]dry-run  # Preview --delete-merged without deleting
    --[no-]force(-f)  # Force creation, move/rename, or deletion
    --merged?*: git-rev  # Only branches reachable from commit
    --no-merged?*: git-rev  # Only branches unreachable from commit
    --forked*: string@git-refs.name  # Only branches whose upstream matches branch
    --column[=]: list<string@$GIT_COLUMN_MODES>  # Display branch list in columns
    --no-column  # List one branch per line
    --sort*: git-sort-key  # Sort branches by field key
    --no-sort  # Reset sort order to default
    --points-at*: git-rev  # Only branches pointing at object
    --no-points-at  # Clear --points-at filter
    --[no-]ignore-case(-i)  # Case-insensitive sorting and filtering
    --[no-]omit-empty  # Omit newline after empty formatted refs
    --[no-]recurse-submodules  # Propagate branch creation into submodules
    --format: string  # Custom %(atom) output format
    --no-format  # Clear --format override
]

# --- git checkout, switch, restore ----------------------------------------------------------------

# Switch branches or restore working tree files
@at-most-one [-b -B --orphan --detach]
@at-most-one [--ours --theirs]
@at-most-one [--track --detach --orphan]
@at-most-one [--force --merge]
@at-most-one [--patch --pathspec-from-file]
@requires [--pathspec-file-nul] [--pathspec-from-file]
@example "Create and switch to a new branch" "git checkout -b <branch_name>"
@example "Create and switch to a new branch based on a specific reference (branch, remote/branch, tag are examples of valid references)" "git checkout -b <branch_name> <reference>"
@example "Switch to an existing local branch" "git checkout <branch_name>"
@example "Switch to an existing remote branch" "git checkout -t <remote_name>/<branch_name>"
@example "Discard all unstaged changes in the current directory (see `git reset` for more undo-like commands)" "git checkout ."
@example "Discard unstaged changes to a given file" "git checkout <path_to_file>"
@example "Replace a file in the current directory with the version of it committed in a given branch" "git checkout <branch_name> -- <path_to_file>"
@example "Sync a fork with the master repo" "git checkout master # <-- Checkout local master branch."
@example "Sync a fork with the master repo" "git checkout -b new_branch # <-- Create and checkout a new branch."
@example "Create a bare branch; without any commits" "git checkout --orphan branch_name"
@example "Checkout a new branch from a different starting point" "git checkout -b master upstream/master"
@example "Reset local branch to upstream branch, then checkout it" "git checkout -B master upstream/master"
@example "Undo parts of the last commit in a specific file" "git checkout -p HEAD^ -- /path/to/file"
@example "Move your most recent commit from one branch, to stage it on [BRANCH]" "git checkout [BRANCH]"
@example "Sync a fork with the master repo" "git checkout master                                          # Checkout local master branch"
@example "Sync a fork with the master repo" "git checkout -b new_branch                                   # Create and checkout a new branch"
@example "Rebase upstream master into local/origin master (use if people don't clone your repository)" "git checkout master"
@example "Checkout to branch" "git checkout <branch>"
@example "Create new branch from current HEAD" "git checkout -b <new_branch_name>"
export extern "git checkout" [
    branch?: git-rev  # Branch or commit to check out
    ...paths: string@git-checkoutable.path  # Files to restore from index or tree-ish
    --
    ...pathspec: string@git-checkoutable.path  # Files to restore after --
    -b: string  # Create and check out a new branch
    -B: string  # Create or reset and check out a branch
    -l  # Create reflog for newly created branch
    --[no-]detach(-d)  # Detach HEAD at named commit
    --track(-t)[=]: string@[direct inherit]  # Set upstream tracking mode
    --no-track  # Do not set upstream tracking
    --orphan: string  # Create a new unborn branch
    --no-orphan  # Clear --orphan
    --ours(-2)  # Check out our stage-2 version of unmerged files
    --theirs(-3)  # Check out their stage-3 version of unmerged files
    --[no-]force(-f)  # Discard local changes when switching or restoring
    --[no-]merge(-m)  # Three-way merge local changes with target
    --conflict: string@[merge diff3 zdiff3]  # Conflict marker style
    --no-conflict  # Reset conflict marker style
    --[no-]overwrite-ignore  # Overwrite ignored files when switching
    --[no-]ignore-other-worktrees  # Check out even if held by another worktree
    --[no-]guess  # Create local branch from matching remote branch
    --[no-]overlay  # Keep or remove files absent from tree-ish
    --[no-]patch(-p)  # Select hunks interactively
    --[no-]auto-advance  # Advance to next file in --patch mode
    ...git-hunk-opts
    --[no-]quiet(-q)  # Suppress progress and feedback messages
    --[no-]progress  # Force progress reporting
    --recurse-submodules[=]: string@[checkout yes no "true" "false"]  # Update submodule worktrees recursively
    --no-recurse-submodules  # Do not update submodules
    --[no-]ignore-skip-worktree-bits  # Ignore sparse-checkout skip-worktree bits
    --pathspec-from-file: path  # Read pathspecs from file (- for stdin)
    --no-pathspec-from-file  # Clear --pathspec-from-file
    --[no-]pathspec-file-nul  # NUL-delimit pathspecs in --pathspec-from-file
]

# Switch branches
@at-most-one [--create --force-create --orphan --detach]
@at-most-one [--track --detach --orphan]
@at-most-one [--force --merge]
@at-most-one [--discard-changes --merge]
@example "Switch to an existing branch" "git switch <branch_name>"
@example "Create a new branch and switch to it" "git switch -c <branch_name>"
@example "Create a new branch based on an existing commit and switch to it" "git switch -c <branch_name> <commit>"
@example "Switch to the previous branch" "git switch -"
@example "Switch to a branch and update all submodules to match" "git switch --recurse-submodules <branch_name>"
@example "Switch to a branch and automatically merge the current branch and any uncommitted changes into it" "git switch -m <branch_name>"
@example "Switch to a tag or commit" "git switch -d <tag_commit>"
@example "Switch to another remote's branch" "git switch -t <remote_name>/<branch>"
export extern "git switch" [
    branch?: string@git-switch-targets.name  # Branch to switch to (or start-point)
    --create(-c): string  # Create and switch to a new branch
    --no-create  # Clear --create
    --force-create(-C): string  # Create or reset and switch to a branch
    --no-force-create  # Clear --force-create
    --[no-]detach(-d)  # Detach HEAD at a commit
    --track(-t)[=]: string@[direct inherit]  # Set upstream tracking mode
    --no-track  # Do not set upstream tracking
    --orphan: string  # Create and switch to a new unborn branch
    --no-orphan  # Clear --orphan
    --[no-]guess  # Create local branch from matching remote branch
    --[no-]force(-f)  # Alias for --discard-changes
    --[no-]discard-changes  # Throw away local modifications
    --[no-]merge(-m)  # Three-way merge local modifications
    --conflict: string@[merge diff3 zdiff3]  # Conflict marker style
    --no-conflict  # Reset conflict marker style
    --[no-]quiet(-q)  # Suppress progress and feedback
    --[no-]progress  # Force progress reporting
    --recurse-submodules[=]: string@[checkout yes no "true" "false"]  # Update submodule worktrees recursively
    --no-recurse-submodules  # Do not update submodules
    --[no-]overwrite-ignore  # Overwrite ignored files when switching
    --[no-]ignore-other-worktrees  # Switch even if checked out in another worktree
]

# Restore working tree files
@at-most-one [--ours --theirs --merge]
@at-most-one [--patch --overlay]
@at-most-one [--patch --pathspec-from-file]
@requires [--pathspec-file-nul] [--pathspec-from-file]
@example "Restore an unstaged file to the staged version" "git restore <path_to_file>"
@example "Restore an unstaged file to the version of a specific commit" "git restore -s <commit> <path_to_file>"
@example "Discard all unstaged changes to tracked files" "git restore :/"
@example "Unstage a file" "git restore -S <path_to_file>"
@example "Unstage all files" "git restore -S :/"
@example "Discard all changes to files, both staged and unstaged" "git restore -W -S :/"
@example "Interactively select sections of files to restore" "git restore -p"
export extern "git restore" [
    ...paths: string@git-restorable.path  # Files to restore
    --
    ...pathspec: string@git-restorable.path  # Files to restore after --
    --source(-s): git-rev  # Tree-ish to restore from
    --no-source  # Clear --source override
    --[no-]staged(-S)  # Restore entries in the index
    --[no-]worktree(-W)  # Restore files in the working tree
    --[no-]patch(-p)  # Select hunks interactively
    ...git-hunk-opts
    --ours(-2)  # Use our stage-2 version for unmerged files
    --theirs(-3)  # Use their stage-3 version for unmerged files
    --[no-]merge(-m)  # Recreate the conflicted merge in unmerged files
    --conflict: string@[merge diff3 zdiff3]  # Conflict marker style
    --no-conflict  # Reset conflict marker style
    --[no-]ignore-unmerged  # Leave unmerged entries untouched
    --[no-]ignore-skip-worktree-bits  # Ignore sparse-checkout patterns
    --recurse-submodules[=]: string@[checkout yes no "true" "false"]  # Restore submodule worktrees recursively
    --no-recurse-submodules  # Do not recurse into submodules
    --[no-]overlay  # Do not delete files absent from --source
    --[no-]quiet(-q)  # Suppress feedback and progress messages
    --[no-]progress  # Force progress reporting
    --pathspec-from-file: path  # Read pathspecs from file (- for stdin)
    --no-pathspec-from-file  # Clear --pathspec-from-file
    --[no-]pathspec-file-nul  # NUL-delimit pathspecs in --pathspec-from-file
]

# --- git merge and its plumbing -------------------------------------------------------------------

# Join two or more development histories together
@at-most-one [--abort --continue --quit]
@at-most-one [--ff --no-ff --ff-only]
@at-most-one [--squash --no-ff]
@at-most-one [--squash --commit]
@example "Merge branches into the current branch" "git merge <branch_name1> <branch_name2>"
@example "Edit the merge message" "git merge -e <branch_name>"
@example "Merge a branch and create a merge commit" "git merge --no-ff <branch_name>"
@example "Stage the result of merging a branch without creating a commit" "git merge --squash <branch_name>"
@example "Abort a merge in case of conflicts" "git merge --abort"
@example "Merge using a specific strategy" "git merge -s <strategy> -X <strategy_option> <branch_name>"
@example "Sync a fork with the master repo" "git merge upstream/master # <-- Merge remote into local repo."
@example "Sync a fork with the master repo" "git merge upstream/master                                    # Merge remote into local repo"
@example "Merge upstream master into local/origin master (use if people clone your repository)" "git merge <remote_name>/master"
@example "Merges changes on one branch into current branch" "git merge <branch_name>"
export extern "git merge" [
    ...commit: git-rev  # Branches or commits to merge into HEAD
    ...git-sequencer-opts
    --[no-]stat  # Show diffstat at the end of the merge
    -n  # Do not show diffstat at the end of the merge
    --[no-]summary  # Synonym for --[no-]stat
    --[no-]compact-summary  # Show compact summary diffstat at end
    --log[=]: int  # Add up to <n> shortlog entries to merge message
    --no-log  # Do not list merged commit subjects
    --[no-]squash  # Prepare state for single squashed commit
    --[no-]commit  # Commit merge automatically if conflict-free
    --[no-]ff  # Fast-forward when possible (or --no-ff to merge)
    --ff-only  # Abort unless merge resolves as fast-forward
    --[no-]verify-signatures  # Require valid GPG signature on merged tip
    --strategy(-s)*: string@$GIT_MERGE_STRATEGIES  # Merge strategy to try
    --strategy-option(-X)*: string@$GIT_MERGE_STRATEGY_OPTIONS  # Pass an option to the merge strategy
    --message(-m)*: string  # Merge commit message paragraph
    --no-message  # Clear -m/--message paragraphs
    --file(-F)*: path  # Read merge commit message from file
    --into-name: string@git-refs.name  # Target branch name used in default message
    --no-into-name  # Clear --into-name override
    --verbose(-v)*  # Increase merge output verbosity
    --no-verbose  # Reset verbosity
    --quiet(-q)*  # Suppress output messages
    --no-quiet  # Reset quietness
    --[no-]abort  # Abort merge and restore pre-merge state
    --[no-]quit  # Forget in-progress merge without resetting files
    --[no-]continue  # Conclude merge after resolving conflicts
    --[no-]allow-unrelated-histories  # Merge histories with no common ancestor
    --[no-]progress  # Force progress reporting
    --[no-]autostash  # Stash local changes before merge and re-apply
    --[no-]overwrite-ignore  # Silently overwrite ignored files
    --[no-]signoff  # Add a Signed-off-by trailer
    --[no-]verify  # Run pre-merge-commit and commit-msg hooks
]

# Run merge conflict resolution tools to resolve merge conflicts
@example "Launch the merge tool identified by a name" "git mergetool -t <tool_name>"
@example "Don't prompt before each invocation of the merge tool" "git mergetool -y"
@example "Explicitly use the GUI merge tool (see the `merge.guitool` configuration variable)" "git mergetool -g"
@example "Explicitly use the regular merge tool (see the `merge.tool` configuration variable)" "git mergetool --no-gui"
export extern "git mergetool" [
    ...paths: string@git-unmerged.path  # Conflicted files to resolve (default all)
    --
    ...pathspec: string@git-unmerged.path  # Conflicted files to resolve after --
    --tool(-t): string@$GIT_MERGE_TOOLS  # Merge resolution tool to invoke
    --tool-help[=]: string@[diff merge]  # List available merge resolution tools
    --[no-]prompt  # Prompt before launching tool on each path
    -y  # Do not prompt before launching merge tool
    --[no-]gui(-g)  # Read default tool from merge.guitool
    -O<orderfile>: path  # Process conflicted files in orderfile order
]

# Find as good common ancestors as possible for a merge
@at-most-one [--octopus --independent --is-ancestor --fork-point]
@at-most-one [--all --is-ancestor]
@example "Print the best common ancestor of two commits" "git merge-base <commit_1> <commit_2>"
@example "Print all best common ancestors of two commits" "git merge-base -a <commit_1> <commit_2>"
@example "Check if a commit is an ancestor of a specific commit" "git merge-base --is-ancestor <ancestor_commit> <commit>"
export extern "git merge-base" [
    ...commit: git-rev  # Commits to compute common ancestor(s) for
    --[no-]all(-a)  # Output all best common ancestors
    --octopus  # Best common ancestors for n-way merge
    --independent  # Emit subset of commits unreachable from others
    --is-ancestor  # Exit 0 if first commit is ancestor of second
    --fork-point  # Find fork point of commit using reflog of ref
]

# Perform merge without touching index or working tree
@at-most-one [--write-tree --trivial-merge]
@example "Show the result of a merge between two branches" "git merge-tree <branch1> <branch2>"
@example "Perform a merge and write the resulting tree" "git merge-tree --write-tree <branch1> <branch2>"
export extern "git merge-tree" [
    ...commit: git-rev  # Two branches to merge (or base b1 b2)
    --write-tree  # Perform real merge and print resulting tree OID
    --trivial-merge  # Perform legacy 3-tree trivial index merge
    --[no-]messages  # Follow tree OID with conflict/info messages
    --quiet  # Suppress output; report clean merge via exit code
    -z  # NUL-terminate paths and conflict messages
    --name-only  # List only conflicted filenames
    --allow-unrelated-histories  # Merge branches without a common ancestor
    --stdin  # Read <branch1> <branch2> lines from stdin
    --merge-base: git-rev  # Explicit merge-base commit for --write-tree
    --no-merge-base  # Clear --merge-base override
    --strategy-option(-X)*: string@$GIT_MERGE_STRATEGY_OPTIONS  # Pass an option to the merge strategy
    --no-strategy-option  # Clear -X/--strategy-option values
]

# Run a three-way file merge
@at-most-one [--ours --theirs --union]
@at-most-one [--diff3 --zdiff3]
export extern "git merge-file" [
    current: path  # Current version file (overwritten unless -p)
    base: path  # Common ancestor file
    other: path  # Other version file to merge in
    --[no-]stdout(-p)  # Send merged output to stdout
    --[no-]object-id  # Arguments are blob OIDs instead of file paths
    --[no-]diff3  # Include base text in conflict markers
    --[no-]zdiff3  # Use zealous diff3 conflict markers
    --[no-]ours  # Resolve conflicts favouring current file
    --[no-]theirs  # Resolve conflicts favouring other file
    --[no-]union  # Resolve conflicts including lines from both sides
    --diff-algorithm: string@[default myers minimal patience histogram]  # Select diff algorithm
    --marker-size: int  # Length of conflict markers (default 7)
    --no-marker-size  # Reset --marker-size to default
    --[no-]quiet(-q)  # Suppress conflict warnings
    -L*: string  # Custom label for current/base/other (up to 3)
]

# Run a merge for files needing merging
@example "Merge all files needing resolution using the standard helper" "git merge-index git-merge-one-file -a"
@example "Merge a specific file" "git merge-index git-merge-one-file -- <path_to_file>"
@example "Merge multiple files, continuing on failures" "git merge-index -o git-merge-one-file -- <path_to_file1> <path_to_file2>"
@example "Quietly merge all files with a custom program" "git merge-index -q <merge_program> -a"
@example "Inspect merge inputs for a file using `cat`" "git merge-index cat -- <path_to_file>"
export extern "git merge-index" [
    merge_program: string@$GIT_MERGE_PROGRAMS  # Helper run per file (e.g. git-merge-one-file)
    (-a | ...file: string@git-unmerged.path)  # -a for all unmerged files, or specific paths
    --
    ...pathspec: string@git-unmerged.path  # Unmerged paths after --
    -o  # Continue after first failed file merge
    -q  # Do not complain when merge program fails
]

# The standard helper program to use with git-merge-index
export extern "git merge-one-file" [
    orig_blob: string  # Ancestor stage-1 blob OID (or empty)
    our_blob: string  # Our stage-2 blob OID (or empty)
    their_blob: string  # Their stage-3 blob OID (or empty)
    path: path  # Target file pathname in working tree
    orig_mode: string@$GIT_FILE_MODES  # Ancestor octal file mode (or empty)
    our_mode: string@$GIT_FILE_MODES  # Our octal file mode (or empty)
    their_mode: string@$GIT_FILE_MODES  # Their octal file mode (or empty)
]

# --- git rebase, cherry-pick, cherry, revert, reset, replay ---------------------------------------

# Reapply commits on top of another base tip
@at-most-one [--continue --skip --abort --quit --edit-todo --show-current-patch]
@at-most-one [--keep-base --onto]
@at-most-one [--keep-base --root]
@at-most-one [--apply --merge]
@example "Rebase the current branch on top of another specified branch" "git rebase <new_base_branch>"
@example "Start an interactive rebase, which allows the commits to be reordered, omitted, combined, or modified" "git rebase -i <target_base_branch_or_commit_hash>"
@example "Continue a rebase that was interrupted by a merge failure, after editing conflicting files" "git rebase --continue"
@example "Continue a rebase that was paused due to merge conflicts, by skipping the conflicted commit" "git rebase --skip"
@example "Abort a rebase in progress (e.g. if it is interrupted by a merge conflict)" "git rebase --abort"
@example "Move part of the current branch onto a new base, providing the old base to start from" "git rebase --onto <new_base> <old_base>"
@example "Reapply the last 5 commits in-place, stopping to allow them to be reordered, omitted, combined, or modified" "git rebase -i HEAD~5"
@example "Auto-resolve any conflicts by favoring the working branch version (`theirs` keyword has reversed meaning in this case)" "git rebase -X theirs <branch_name>"
@example "Interactive rebase for the last 7 commits" "git rebase -i @~7"
@example "Rebase upstream master into local/origin master (use if people don't clone your repository)" "git rebase <remote_name>/master"
@example "Sign all commits in a branch based on master" "git rebase master -S -f"
export extern "git rebase" [
    upstream?: git-rev  # Upstream commit to rebase onto
    branch?: string@git-refs.name(kind: branch)  # Branch to check out before rebasing
    --onto: git-rev  # New base commit for rebased commits
    --no-onto  # Clear --onto override
    --[no-]keep-base  # Rebase onto merge-base of upstream and branch
    --continue  # Resume rebase after conflict resolution
    --skip  # Skip current commit and continue
    --abort  # Abort rebase and restore original branch
    --quit  # Abort rebase without resetting HEAD/worktree
    --edit-todo  # Edit todo list of in-progress interactive rebase
    --show-current-patch  # Show patch currently being applied or merged
    --interactive(-i)  # Edit list of commits before rebasing
    --apply  # Use patch-application backend
    --merge(-m)  # Use three-way merge backend
    --[no-]quiet(-q)  # Suppress non-error output; implies --no-stat
    --[no-]verbose(-v)  # Display diffstat of upstream changes
    --[no-]stat  # Show diffstat of what changed upstream
    -n  # Do not show diffstat of upstream changes
    --[no-]verify  # Run pre-rebase hook
    --trailer*: git-trailer  # Append custom trailer to rebased commits
    --no-trailer  # Clear --trailer arguments
    --[no-]signoff  # Add Signed-off-by trailer to each commit
    --[no-]committer-date-is-author-date  # Set committer date equal to author date
    --[no-]reset-author-date  # Reset author date to current timestamp
    --[no-]ignore-date  # Synonym for --reset-author-date
    -C: int  # Require <n> lines of surrounding patch context
    --[no-]ignore-whitespace  # Ignore whitespace differences when applying
    --whitespace: string@$GIT_WHITESPACE  # Whitespace error handling mode
    --no-whitespace  # Clear --whitespace override
    --[no-]force-rebase(-f)  # Individually replay commits even if fast-forward
    --[no-]ff  # Fast-forward if possible, or --no-ff to force
    --[no-]rerere-autoupdate  # Stage reused rerere conflict resolutions
    --empty: string@[drop keep stop]  # Action when a commit becomes empty
    --keep-empty(-k)  # Keep commits that were already empty
    --[no-]autosquash  # Group fixup!/squash! commits in todo list
    --[no-]update-refs  # Update stacked local branches in rebased range
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign rebased commits
    --no-gpg-sign  # Do not sign rebased commits
    --[no-]autostash  # Stash dirty worktree before rebase and pop after
    --exec(-x)*: string@(script sh)  # Run shell command after each commit
    --no-exec  # Clear --exec commands
    --rebase-merges(-r)[=]: string@[rebase-cousins no-rebase-cousins]  # Preserve merge topology during rebase
    --no-rebase-merges  # Linearize merge commits during rebase
    --[no-]fork-point  # Refine upstream via merge-base --fork-point
    --strategy(-s): string@$GIT_MERGE_STRATEGIES  # Merge strategy to use
    --no-strategy  # Clear --strategy override
    --strategy-option(-X)*: string@$GIT_MERGE_STRATEGY_OPTIONS  # Pass an option to the merge strategy
    --no-strategy-option  # Clear -X/--strategy-option values
    --[no-]root  # Rebase all reachable commits down to root
    --[no-]reschedule-failed-exec  # Reschedule failed exec commands automatically
    --[no-]reapply-cherry-picks  # Reapply commits even if already upstream
]

# Apply the changes introduced by some existing commits
@at-most-one [--continue --skip --abort --quit]
@example "Apply a commit to the current branch" "git cherry-pick <commit>"
@example "Apply a range of commits to the current branch (see also: `git rebase --onto`)" "git cherry-pick <start_commit>~..<end_commit>"
@example "Apply multiple (non-sequential) commits to the current branch" "git cherry-pick <commit1> <commit2>"
@example "Add the changes of a commit to the working directory, without creating a commit" "git cherry-pick -n <commit>"
@example "Append a line to the commit message to indicate that the commit was cherry-picked" "git cherry-pick -x <commit>"
@example "Apply only the changes made within a given commit" "git cherry-pick [HASH]"
@example "Pick a commit from a branch to current branch" "git cherry-pick <commit SHA1>"
export extern "git cherry-pick" [
    ...commit: git-commit-range  # Commits or commit ranges to cherry-pick
    ...git-sequencer-opts
    --continue  # Resume cherry-pick after resolving conflicts
    --skip  # Skip current commit and continue sequence
    --abort  # Cancel cherry-pick and restore pre-sequence state
    --quit  # Forget in-progress sequence, keeping worktree
    --no-commit(-n)  # Apply changes without creating commits
    --commit  # Create commits automatically (default)
    --[no-]signoff(-s)  # Add Signed-off-by trailer
    --mainline(-m): int  # Mainline parent number (>=1) for merge commits
    --no-mainline  # Clear --mainline selection
    --strategy: string@$GIT_MERGE_STRATEGIES  # Merge strategy to use
    --strategy-option(-X)*: string@$GIT_MERGE_STRATEGY_OPTIONS  # Pass an option to the merge strategy
    -x  # Append "(cherry picked from commit ...)" line
    --[no-]ff  # Fast-forward when commit parent matches HEAD
    --[no-]allow-empty  # Preserve commits that start empty
    --[no-]allow-empty-message  # Allow cherry-picking commits with empty message
    --[no-]keep-redundant-commits  # Keep commits made redundant by prior changes
    --empty: string@[drop keep stop]  # Action when a commit becomes empty
]

# Find commits yet to be applied to upstream
@example "Show commits (and their messages) with equivalent commits upstream" "git cherry -v"
@example "Specify a different upstream and branch" "git cherry <origin> <branch_name>"
@example "Limit commits to those after a given commit" "git cherry <origin> <branch_name> <limit_commit>"
export extern "git cherry" [
    upstream?: git-rev  # Upstream branch (default: tracked upstream)
    head?: git-rev  # Working branch (default: HEAD)
    limit?: git-commit-rev  # Exclude commits up to and including limit
    --verbose(-v)*  # Show commit subject beside each hash
    --no-verbose  # Show commit hashes only
    --abbrev[=]: int  # Abbreviate commit hashes to <n> hex digits
    --no-abbrev  # Show full commit hashes
]

# Revert some existing commits
@at-most-one [--continue --skip --abort --quit]
@example "Revert the most recent commit" "git revert HEAD"
@example "Revert the 5th last commit" "git revert HEAD~4"
@example "Revert a specific commit" "git revert <0c01a9>"
@example "Revert multiple commits" "git revert <branch_name_5>..<branch_name_2>"
@example "Don't create new commits, just change the working tree" "git revert -n <0c01a9>..<9a1743>"
@example "Cancel a Git revert after a merge conflict" "git revert --abort"
@example "Revert a commit, but keep the history of the event as a separate commit" "git revert <commit SHA>"
export extern "git revert" [
    ...commit: git-commit-range  # Commits or commit ranges to revert
    ...git-sequencer-opts
    --continue  # Resume revert sequence after resolving conflicts
    --skip  # Skip current commit and continue sequence
    --abort  # Cancel revert and restore pre-sequence state
    --quit  # Forget in-progress revert, keeping worktree
    --no-commit(-n)  # Apply inverse changes without committing
    --commit  # Commit each reverted change (default)
    --[no-]signoff(-s)  # Add Signed-off-by trailer
    --mainline(-m): int  # Mainline parent number (>=1) for merge commits
    --no-mainline  # Clear --mainline selection
    --strategy: string@$GIT_MERGE_STRATEGIES  # Merge strategy to use
    --strategy-option(-X)*: string@$GIT_MERGE_STRATEGY_OPTIONS  # Pass an option to the merge strategy
    --[no-]reference  # Cite reverted commit in concise reference format
]

# Set `HEAD` or the index to a known state
@at-most-one [--soft --mixed --hard --merge --keep --patch]
@at-most-one [--patch --pathspec-from-file]
@requires [--pathspec-file-nul] [--pathspec-from-file]
@example "Unstage specific file(s)" "git reset <path_to_file1> <path_to_file2>"
@example "Interactively unstage portions of a file" "git reset -p <path_to_file>"
@example "Undo the last commit, keeping its changes (and any further uncommitted changes) in the filesystem" "git reset HEAD~"
@example "Undo the last two commits, adding their changes to the index, i.e. staged for commit" "git reset --soft HEAD~2"
@example "Discard any uncommitted changes, staged or not (for only unstaged changes, use `git checkout`)" "git reset --hard"
@example "Reset the repository to a given commit, discarding committed, staged, and uncommitted changes since then" "git reset --hard <commit>"
@example "Reset everything the way it was in the latest commit" "git reset --hard; git clean -f"
@example "Go 2 commits back" "git reset --hard HEAD~2"
@example "Pull changes, while overwriting any local commits" "git reset --hard origin/master"
@example "Undo last commit" "git reset --hard HEAD~1"
@example "Undo last commit" "git reset HEAD~1"
@example "See everything you have done, across branches, in a glance, then go to the place right before you broke everything" "git reset HEAD@{hash}"
@example "Move your most recent commit from one branch, to stage it on [BRANCH]" "git reset HEAD~ --soft"
@example "Checkout the fb branch, and rebase from <remote>" "git reset --hard <remote>/<branch>"
@example "Remove commits from local repository (destroy changes)" "git reset --hard HEAD~<number_of_commits>"
@example "Remove commits from local repository (keep changes)" "git reset --soft HEAD~<number_of_commits>"
export extern "git reset" [
    commit?: git-rev  # Target commit or tree-ish (default: HEAD)
    ...paths: string@git-changed.path  # Paths to reset in the index
    --
    ...pathspec: string@git-changed.path  # Paths to reset in the index after --
    --soft  # Reset HEAD only; keep index and worktree
    --mixed  # Reset HEAD and index; keep worktree (default)
    --hard  # Reset HEAD, index, and working tree
    --merge  # Reset HEAD and index, keeping unstaged changes
    --keep  # Reset HEAD and index, aborting on local changes
    --[no-]patch(-p)  # Select hunks interactively
    --[no-]auto-advance  # Advance to next file in --patch mode
    ...git-hunk-opts
    --[no-]quiet(-q)  # Report errors only
    --[no-]refresh  # Refresh index stat cache after reset
    --recurse-submodules[=]: string@[yes no "true" "false"]  # Recursively reset submodule working trees
    --no-recurse-submodules  # Do not recurse into submodules
    --[no-]intent-to-add(-N)  # Keep removed index paths as intent-to-add
    --pathspec-from-file: path  # Read pathspecs from file (- for stdin)
    --no-pathspec-from-file  # Clear --pathspec-from-file
    --[no-]pathspec-file-nul  # NUL-delimit pathspecs in --pathspec-from-file
]

# EXPERIMENTAL: Replay commits on a new base, works with bare repos too
@at-most-one [--onto --advance --revert]
@requires [--contained] [--onto]
export extern "git replay" [
    ...revision_range: git-range  # Revision range(s) of commits to replay
    --onto: git-rev  # Replay commits onto exact base commit
    --advance: string@git-refs.name(kind: branch)  # Replay onto and advance target branch
    --revert: string@git-refs.name(kind: branch)  # Revert commits onto target branch
    --[no-]contained  # Update all branches contained in revision range
    --ref: string@git-full-refs.ref  # Explicit ref to update with replayed tip
    --ref-action: string@[update print]  # Update refs directly or print update commands
    --[no-]linearize  # Drop merge commits, replaying linear history
]

# --- git fetch, pull, push ------------------------------------------------------------------------

# Download objects and refs from another repository
@at-most-one [--all --multiple]
@at-most-one [--ipv4 --ipv6]
@example "Fetch new branches from a specific remote upstream repository" "git fetch <remote_name>"
@example "Fetch the latest changes from all remote upstream repositories" "git fetch --all"
@example "Also fetch tags from the remote upstream repository" "git fetch -t"
@example "Delete local references to remote branches that have been deleted upstream" "git fetch -p"
@example "Deepen current shallow branch by 2 commits" "git fetch --deepen 2"
@example "Update the `main` branch without switching to it (equivalent to `git pull`)" "git fetch <origin> main:main"
@example "Sync a fork with the master repo" "git fetch upstream # <-- Get branches."
@example "Sync a fork with the master repo" "git fetch upstream                                           # Get branches"
@example "Rebase upstream master into local/origin master (use if people don't clone your repository)" "git fetch --unshallow origin"
export extern "git fetch" [
    remote?: string@git-remote-list.remote  # Remote repository or group to fetch
    ...refspec: git-fetch-refspec  # Refspecs ([+][^][<src>][:<dst>]) to fetch
    ...git-fetch-depth-opts
    --[no-]append(-a)  # Append to FETCH_HEAD instead of overwriting
    --[no-]atomic  # Update local refs in one atomic transaction
    --upload-pack: string  # Remote git-upload-pack executable path
    --[no-]force(-f)  # Allow non-fast-forward updates of local refs
    --[no-]multiple(-m)  # Allow multiple remote/group arguments
    --[no-]tags(-t)  # Fetch all tags (or --no-tags to disable)
    -n  # Disable automatic tag following (--no-tags)
    --jobs(-j): int  # Parallel fetch and submodule worker count
    --[no-]prefetch  # Store fetched refs under refs/prefetch/
    --[no-]prune(-p)  # Delete obsolete remote-tracking refs
    --[no-]prune-tags(-P)  # Delete local tags removed from remote
    --recurse-submodules[=]: string@[yes on-demand no "true" "false"]  # Control recursive submodule fetching
    --no-recurse-submodules  # Do not fetch submodules
    --[no-]dry-run  # Report actions without modifying refs
    --[no-]porcelain  # Emit machine-readable status lines
    --[no-]write-fetch-head  # Write fetched tips to .git/FETCH_HEAD
    --[no-]keep(-k)  # Keep downloaded packfile locked
    --[no-]update-head-ok(-u)  # Allow updating current checked-out branch
    --[no-]progress  # Force progress reporting on stderr
    --shallow-since: string  # Deepen or shorten history since date
    --shallow-exclude*: string@git-refs.name  # Exclude history reachable from ref
    --unshallow  # Fetch complete history of shallow repository
    --refetch  # Re-fetch all objects without negotiating haves
    --submodule-prefix: directory  # Prefix prepended to submodule path output
    --no-submodule-prefix  # Clear --submodule-prefix
    --[no-]update-shallow  # Accept updates modifying .git/shallow
    --refmap*: git-fetch-refspec  # Refspec mapping fetched refs to tracking refs
    --server-option(-o)*: string  # Transmit option string to remote server
    --ipv4(-4)  # Use IPv4 addresses only
    --ipv6(-6)  # Use IPv6 addresses only
    --negotiation-tip*: git-rev  # Report only commits reachable from tip
    --[no-]negotiate-only  # Print common ancestors without fetching pack
    --filter*: git-object-filter  # Partial-clone object filter specification
    --no-filter  # Clear --filter specifications
    --[no-]auto-maintenance  # Run git maintenance run --auto after fetch
    --[no-]auto-gc  # Alias for --[no-]auto-maintenance
    --[no-]show-forced-updates  # Check whether fetched branches were force-pushed
    --[no-]write-commit-graph  # Update commit-graph file after fetching
    --[no-]stdin  # Read refspecs from standard input
    --quiet(-q)*  # Silence internal transfer output
    --no-quiet  # Reset quietness
]

# Fetch from and integrate with another repository or a local branch
@at-most-one [--ff --no-ff --ff-only]
@at-most-one [--squash --no-ff]
@at-most-one [--squash --commit]
@at-most-one [--ipv4 --ipv6]
@example "Unbundle a specific branch from a bundle file into the current repository" "git pull <path_to_file_bundle> <branch_name>"
@example "Download changes from default remote repository and rebase local commits on top of them" "git pull -r"
@example "Download changes from a specific remote repository" "git pull <remote_name>"
@example "Download changes from given remote repository and branch, then merge them into `HEAD`" "git pull <remote_name> <branch>"
@example "Unshallow a clone" "git pull --unshallow"
@example "Pull down a remote branch, but rebase any locally differing commits onto the top of the incoming commits" "git pull <remote> <branch> --rebase"
@example "Pulls changes to a remote repo to the local repo" "git pull --ff-only"
export extern "git pull" [
    remote?: string@git-remote-list.remote  # Remote repository to pull from
    ...refspec: git-fetch-refspec  # Branches or refspecs to pull
    ...git-fetch-depth-opts
    --rebase(-r)[=]: string@["false" "true" merges interactive]  # Rebase current branch onto upstream
    --no-rebase  # Merge upstream instead of rebasing
    --[no-]quiet(-q)  # Suppress transfer and merge output
    --[no-]progress  # Force progress reporting
    --recurse-submodules[=]: string@[yes on-demand no "true" "false"]  # Recursively fetch and update submodules
    --no-recurse-submodules  # Do not recurse into submodules
    --[no-]stat  # Show diffstat at end of merge
    -n  # Do not show diffstat at end of merge
    --[no-]summary  # Synonym for --[no-]stat
    --[no-]compact-summary  # Show compact summary diffstat at end
    --log[=]: int  # Add up to <n> shortlog entries to merge message
    --no-log  # Do not list merged commit subjects
    --[no-]signoff  # Add Signed-off-by trailer
    --[no-]squash  # Prepare state for single squashed commit
    --[no-]commit  # Commit merge automatically if conflict-free
    --[no-]edit(-e)  # Edit merge commit message
    --cleanup: string@[strip whitespace verbatim scissors default]  # Commit message cleanup mode
    --no-cleanup  # Reset --cleanup mode
    --[no-]ff  # Fast-forward when possible (or --no-ff to merge)
    --ff-only  # Abort unless pull resolves as fast-forward
    --[no-]verify  # Run pre-merge-commit and commit-msg hooks
    --[no-]verify-signatures  # Require valid GPG signature on pulled tip
    --[no-]autostash  # Stash local changes before pull and pop after
    --strategy(-s)*: string@$GIT_MERGE_STRATEGIES  # Merge strategy to use
    --no-strategy  # Clear --strategy override
    --strategy-option(-X)*: string@$GIT_MERGE_STRATEGY_OPTIONS  # Pass an option to the merge strategy
    --no-strategy-option  # Clear -X/--strategy-option values
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign resulting commit
    --no-gpg-sign  # Do not sign commit
    --[no-]allow-unrelated-histories  # Merge histories with no common ancestor
    --[no-]append(-a)  # Append to .git/FETCH_HEAD instead of overwriting
    --upload-pack: string  # Remote git-upload-pack executable path
    --[no-]force(-f)  # Force overwrite of local tracking refs
    --[no-]tags(-t)  # Fetch all tags from remote
    --[no-]prune(-p)  # Prune deleted remote-tracking refs
    --jobs(-j)[=]: int  # Parallel submodule fetch jobs
    --[no-]dry-run  # Report actions without modifying worktree/refs
    --[no-]keep(-k)  # Keep downloaded packfile
    --shallow-since: string  # Deepen shallow history since date
    --shallow-exclude*: string@git-refs.name  # Exclude history reachable from ref
    --unshallow  # Convert shallow repository to complete history
    --[no-]update-shallow  # Accept updates modifying .git/shallow
    --refmap*: git-fetch-refspec  # Refspec mapping fetched refs to tracking refs
    --server-option(-o)*: string  # Transmit option string to remote server
    --[no-]ipv4(-4)  # Use IPv4 addresses only
    --[no-]ipv6(-6)  # Use IPv6 addresses only
    --negotiation-tip*: git-rev  # Report only commits reachable from tip
    --[no-]show-forced-updates  # Check whether pulled branches were force-pushed
]

# Options of both forms of `git push`
type git-push-flags = (
    --[no-]follow-tags  # Also push reachable annotated tags
    --[no-]dry-run(-n)  # Simulate push without sending updates
    --[no-]porcelain  # Emit machine-readable status output
    --[no-]force(-f)  # Allow non-fast-forward remote ref updates
    --force-with-lease[=]*: git-force-lease  # Require remote ref to match expected value
    --no-force-with-lease  # Clear --force-with-lease checks
    --[no-]force-if-includes  # Require remote tip to be integrated locally
    --recurse-submodules: string@[check on-demand only no]  # Control recursive submodule pushing
    --no-recurse-submodules  # Do not push submodules
    --[no-]thin  # Send thin pack transfer
    --receive-pack(--exec): string  # Remote git-receive-pack executable path
    --no-receive-pack  # Clear --receive-pack override
    --no-exec  # Clear --exec override
    --repo: string@git-remote-list.remote  # Fallback remote repository if none positional
    --no-repo  # Clear --repo fallback
    --[no-]set-upstream(-u)  # Set upstream tracking ref for pushed branches
    --[no-]progress  # Force progress reporting
    --[no-]prune  # Delete remote branches with no local counterpart
    --[no-]verify  # Run pre-push hook (or --no-verify to bypass)
    --signed[=]: string@[yes no "true" "false" if-asked]  # GPG-sign push certificate
    --no-signed  # Do not GPG-sign push
    --[no-]atomic  # Request atomic ref transaction on remote
    --push-option(-o)*: string  # Transmit push option string to server
    --no-push-option  # Clear --push-option values
    --ipv4(-4)  # Use IPv4 addresses only
    --ipv6(-6)  # Use IPv6 addresses only
    --verbose(-v)*  # Verbose transfer report
    --no-verbose  # Reset verbosity
    --quiet(-q)*  # Suppress non-error output
    --no-quiet  # Reset quietness
)

# Update remote refs along with associated objects
@at-most-one [--all --branches --mirror --tags]
@at-most-one [--ipv4 --ipv6]
@example "Delete a remote branch" "git push <remote_name> -d <remote_branch_name>"
@example "Send changes from a specific local branch to its remote counterpart" "git push <remote_name> <local_branch>"
@example "Send changes from a specific local branch to its remote counterpart, and set the remote one as the default push/pull target of the local one" "git push -u <remote_name> <local_branch>"
@example "Send changes from a specific local branch to a specific remote branch" "git push <remote_name> <local_branch>:<remote_branch>"
@example "Send changes on all local branches to their counterparts in a given remote repository" "git push --all <remote_name>"
@example "Delete a branch in a remote repository" "git push <remote_name> -d <remote_branch>"
@example "Remove remote branches that don't have a local counterpart" "git push --prune <remote_name>"
@example "Publish tags that aren't yet in the remote repository" "git push --tags"
@example "Push to the tracked master branch" "git push origin master"
@example "Push to a specified repository" "git push git@github.com:[USER_NAME]/[REPO_NAME].git"
@example "Push to a specified repository" "git push git@github.com:<username>/<repo>.git"
@example "Tags: To push a tag to remote" "git push origin <tagname>"
@example "Tags: To delete a tag <tagname> on remote" "git push --delete origin <tagname>"
@example "Force a push" "git push -f"
@example "Branches: To delete a remote branch <branch>" "git push --delete origin <branch>"
@example "Rebase upstream master into local/origin master (use if people don't clone your repository)" "git push -f origin master"
@example "Pushes committed changes to remote repository" "git push -u <remote_name> <branch_name>"
@example "Pushes changes to a remote repository overwriting another branch" "git push <remote_name> <branch>:<branch_to_overwrite>"
@example "Overwrites remote branch with local branch changes" "git push <remote_name> <branch_name> -f"
export extern "git push" [
    remote?: string@git-remote-list.remote  # Remote repository to push to
    ...refspec: git-push-refspec  # Refs or [+][<src>][:<dst>] refspecs to push
    --[no-]all  # Push all local branches
    --[no-]branches  # Alias for --all: push all local branches
    --[no-]mirror  # Mirror all refs under refs/ to remote
    --[no-]tags  # Push all refs under refs/tags
    --no-delete  # Push the refs rather than delete them
    ...git-push-flags
]

# Delete refs from the remote repository
@at-most-one [--ipv4 --ipv6]
export extern "git push" [
    remote?: string@git-remote-list.remote  # Remote repository to delete from
    ...refs: string@git-push-sources.name  # Remote refs to delete
    (--[no-]delete(-d))  # Delete the listed refs from the remote repository
    ...git-push-flags
]

# --- git remote -----------------------------------------------------------------------------------

# Manage set of tracked repositories
@example "List existing remotes with their names and URLs" "git remote -v"
@example "Sync a fork with the master repo" "git remote -v # <-- Confirm new remote repo."
@example "Sync a fork with the master repo" "git remote -v                                                # Confirm new remote repo"
@example "View all available remote for a git repository" "git remote --verbose"
export extern "git remote" [
    --[no-]verbose(-v)  # Show remote fetch and push URLs
]

# Add a remote
@example "Add a remote" "git remote add <remote_name> <remote_url>"
@example "Sync a fork with the master repo" "git remote add upstream git@github.com:name/repo.git # <-- Set a new repo."
@example "Sync a fork with the master repo" "git remote add upstream git@github.com:<username>/<repo>.git # Set a new repo"
export extern "git remote add" [
    name: string  # Name of the new remote
    url: string  # URL of the remote repository
    --[no-]fetch(-f)  # Fetch remote immediately after adding
    --[no-]tags  # Import every tag (or --no-tags for none)
    --track(-t)*: string  # Track only specific remote branch(es)
    --no-track  # Clear -t/--track branch restrictions
    --master(-m): string  # Set refs/remotes/<name>/HEAD to branch
    --no-master  # Clear -m/--master symref setup
    --mirror[=]: string@[fetch push]  # Configure remote as fetch or push mirror
    --no-mirror  # Clear --mirror mode
]

# Rename a remote and its tracking branches
@example "Rename a remote" "git remote rename <old_name> <new_name>"
@example "Renames a remote for a git repository" "git remote rename <old_remote_name> <new_remote_name>"
export extern "git remote rename" [
    remote: string@git-remote-list.remote  # Existing remote to rename
    new_name: string  # New name for the remote
    --[no-]progress  # Force or suppress rename progress output
]

# Remove a remote and its tracking branches
@example "Remove a remote" "git remote remove <remote_name>"
export extern "git remote remove(rm)" [
    remote: string@git-remote-list.remote  # Remote to remove
]

# Set or delete the default branch for the named remote
@at-most-one [--auto --delete]
export extern "git remote set-head" [
    remote: string@git-remote-list.remote  # Remote whose HEAD symref to update
    branch?: string@git-remote-branches.branch  # Target branch on that remote
    --[no-]auto(-a)  # Query remote to set its default branch
    --[no-]delete(-d)  # Remove refs/remotes/<remote>/HEAD
]

# Change the list of branches tracked by the named remote
export extern "git remote set-branches" [
    remote: string@git-remote-list.remote  # Remote to configure
    ...branch: string@git-remote-branches.branch  # Remote branches to track
    --[no-]add  # Append branches instead of replacing list
]

# Print the URLs of a remote
@example "Show the URL of a remote" "git remote get-url <remote_name>"
export extern "git remote get-url" [
    remote: string@git-remote-list.remote  # Remote to inspect
    --[no-]push  # Query push URLs instead of fetch URLs
    --[no-]all  # List all configured URLs
]

# Change the URLs of a remote
@at-most-one [--add --delete]
@example "Change the URL of a remote (use `--add` to keep the existing URL)" "git remote set-url <remote_name> <new_url>"
@example "Set push remote to be different from fetch remote" "git remote set-url <remote_name> <new_url> --push"
export extern "git remote set-url" [
    remote: string@git-remote-list.remote  # Remote to modify
    newurl: string  # New URL (or URL regex with --delete)
    oldurl?: string  # Regex matching existing URL to replace
    --[no-]push  # Modify push URLs instead of fetch URLs
    --[no-]add  # Add new URL instead of replacing
    --[no-]delete  # Delete URLs matching regex
]

# Give some information about the remote <name>
@example "Show information about a remote" "git remote show <remote_name>"
export extern "git remote show" [
    ...remote: string@git-remote-list.remote  # Remotes to inspect
    -n  # Do not query remote heads over network
]

# Delete stale references associated with <name>
@example "Remove all stale branches; ones that have been deleted on remote" "git remote prune origin"
export extern "git remote prune" [
    ...remote: string@git-remote-list.remote  # Remotes to prune
    --[no-]dry-run(-n)  # Report branches that would be pruned
]

# Fetch updates for remotes or remote groups
export extern "git remote update" [
    ...remote: string@git-remote-groups.remote  # Remotes or groups to update
    --[no-]prune(-p)  # Prune stale tracking branches after fetching
]

# --- git tag --------------------------------------------------------------------------------------

# Create, list, delete or verify tags
@example "Create a tag with the given name pointing to the current commit" "git tag <tag_name>"
@example "Create a tag with the given name pointing to a given commit" "git tag <tag_name> <commit>"
@example "Create an annotated tag with the given message" "git tag <tag_name> -m <tag_message>"
@example "Delete the tag with the given name" "git tag -d <tag_name>"
@example "List all tags which contain a given commit (`HEAD` if not specified)" "git tag --contains <commit>"
@example "Tags: Tag a commit" 'git tag -a <tag> <commit> -m "<commit message>"'
@example "Tags: To delete a tag locally" "git tag -d <tagname>"
@example "Sign new tags" "git tag -s v1.5 -m 'my signed 1.5 tag'"
export extern "git tag" [
    (--delete(-d) | --verify(-v))  # Delete (-d) or GPG-verify (-v) tags
    ...tag: string@git-refs.name(kind: tag)  # Tags to delete or verify
    --format: string  # Custom %(atom) output format for --verify
    --no-format  # Clear --format override
    --color[=]: string@[always never auto]  # Colorize formatted output
    --no-color  # Disable colored output
    --[no-]omit-empty  # Omit newline after empty formatted refs
]

# List tags
export extern "git tag" [
    ...pattern: string@git-refs.name(kind: tag)  # Tag name glob patterns to list
    --list(-l)  # List tags matching pattern(s)
    -n[=]: int  # Print the first <n> lines of each tag message (default 1)
    --contains(--with)?*: git-rev  # Only tags containing commit (default HEAD)
    --no-contains(--without)?*: git-rev  # Only tags not containing commit
    --merged?*: git-rev  # Only tags reachable from commit
    --no-merged?*: git-rev  # Only tags unreachable from commit
    --points-at?*: git-rev  # Only tags pointing at object (default HEAD)
    --no-points-at  # Clear --points-at filter
    --sort*: git-sort-key  # Sort listed tags by field key
    --no-sort  # Reset sort order to default
    --column[=]: list<string@$GIT_COLUMN_MODES>  # Display tag list in columns
    --no-column  # List one tag per line
    --format: string  # Custom %(atom) output format
    --no-format  # Clear --format override
    --[no-]omit-empty  # Omit newline after empty formatted refs
    --color[=]: string@[always never auto]  # Respect format color escapes
    --no-color  # Disable colored output
    --[no-]ignore-case(-i)  # Case-insensitive sorting and pattern matching
]

# Create a tag
export extern "git tag" [
    tag: string@git-refs.name(kind: tag)  # Name of tag to create or replace
    commit?: git-rev  # Target commit or object (default: HEAD)
    --[no-]annotate(-a)  # Create an unsigned annotated tag object
    --[no-]sign(-s)  # Create a GPG/SSH-signed annotated tag
    --local-user(-u): string  # Sign tag using given GPG/SSH key
    --no-local-user  # Clear --local-user key override
    --[no-]force(-f)  # Replace existing tag instead of failing
    --message(-m)*: string  # Tag message paragraph
    --file(-F): path  # Read tag message from file (- for stdin)
    --no-file  # Clear --file override
    --trailer*: git-trailer  # Add custom trailer to tag message
    --no-trailer  # Clear --trailer values
    --[no-]edit(-e)  # Edit tag message from -m or -F in editor
    --cleanup: string@[strip whitespace verbatim scissors default]  # Message whitespace/comment cleanup mode
    --no-cleanup  # Reset --cleanup mode
    --[no-]create-reflog  # Create reflog for the tag
]

# --- git worktree ---------------------------------------------------------------------------------

# Manage multiple working trees
export extern "git worktree" [
    --help(-h)  # Show worktree command synopsis
]

# Create a worktree and check out a branch in it
@at-most-one [-b -B --detach]
@requires [--reason] [--lock]
@example "Add a new worktree directory for a branch with the same name (created if missing)" "git worktree add <branch>"
@example "Create a new directory with the specified branch checked out into it" "git worktree add <path_to_directory> <branch>"
@example "Create a new directory with a new branch checked out into it" "git worktree add <path_to_directory> -b <new_branch>"
export extern "git worktree add" [
    path: path  # Directory for the new worktree
    commit?: git-rev  # Branch or commit-ish to check out
    --force(-f)*  # Allow branch checked out elsewhere (twice: locked)
    --no-force  # Reset --force
    -b: string  # Create a new branch at commit-ish
    -B: string  # Create or reset a branch at commit-ish
    --[no-]orphan  # Populate new worktree with an unborn branch
    --[no-]detach(-d)  # Detach HEAD in the new worktree
    --[no-]checkout  # Populate working tree on creation
    --[no-]lock  # Lock worktree immediately after creation
    --reason: string  # Explanation stored with --lock
    --no-reason  # Clear --reason
    --[no-]quiet(-q)  # Suppress progress and feedback
    --track[=]: string@[direct inherit]  # Set upstream tracking mode for new branch
    --no-track  # Do not set upstream tracking
    --[no-]guess-remote  # Match unborn branch name against remote branch
    --[no-]relative-paths  # Link worktree using relative filesystem paths
]

# List the worktrees
export extern "git worktree list" [
    --[no-]porcelain  # Machine-readable attribute-per-line format
    --verbose(-v)*  # Show lock reasons and prunable annotations
    --no-verbose  # Reset verbosity
    --expire: string  # Mark missing worktrees older than time prunable
    --no-expire  # Clear --expire threshold
    -z  # NUL-terminate records with --porcelain
]

# Lock a worktree so it is not pruned, moved or removed
export extern "git worktree lock" [
    worktree: string@git-worktree-list.worktree  # Worktree to lock
    --reason: string  # Explanation for locking the worktree
    --no-reason  # Clear --reason
]

# Move a worktree to a new location
@example "Move an existing worktree to a new location" "git worktree move <path_to_worktree> <path_to_new_worktree>"
export extern "git worktree move" [
    worktree: string@git-worktree-list.worktree  # Existing worktree to move
    new_path: path  # Destination path for worktree
    --force(-f)*  # Move even if dirty or (given twice) locked
    --no-force  # Reset --force
    --[no-]relative-paths  # Link worktree using relative filesystem paths
]

# Prune worktree information whose directory is gone
export extern "git worktree prune" [
    --[no-]dry-run(-n)  # Report what would be pruned without removing
    --verbose(-v)*  # Report all pruned working trees
    --no-verbose  # Reset verbosity
    --expire: string  # Only prune missing worktrees older than time
    --no-expire  # Clear --expire threshold
]

# Remove a worktree
@example "Remove a worktree directory and its metadata (only if it has no uncommitted changes)" "git worktree remove <path_to_worktree>"
export extern "git worktree remove" [
    worktree: string@git-worktree-list.worktree  # Worktree to remove
    --force(-f)*  # Remove even if dirty or (given twice) locked
    --no-force  # Reset --force
]

# Repair worktree administrative files
export extern "git worktree repair" [
    ...path: directory  # Worktree directories to repair (default all)
    --[no-]relative-paths  # Write relative filesystem links during repair
]

# Unlock a worktree
export extern "git worktree unlock" [
    worktree: string@git-worktree-list.worktree  # Worktree to unlock
]

# --- git stash ------------------------------------------------------------------------------------

# Stash the changes in a dirty working directory away
@at-most-one [--include-untracked --all]
@at-most-one [--keep-index --staged]
@requires [--pathspec-file-nul] [--pathspec-from-file]
@example "Stash current changes, including new untracked files" "git stash -u"
@example "Interactively select parts of changed files for stashing" "git stash -p"
export extern "git stash" [
    --
    ...pathspec: string@git-changed.path  # Tracked paths to stash after --
    --[no-]patch(-p)  # Select hunks interactively
    --[no-]staged(-S)  # Stash only changes currently staged
    --[no-]keep-index(-k)  # Leave already-staged changes intact in index
    --[no-]include-untracked(-u)  # Stash untracked files as well
    --[no-]all(-a)  # Stash ignored and untracked files as well
    --[no-]quiet(-q)  # Suppress non-error output
    --message(-m): string  # Custom description for stash entry
    --no-message  # Clear --message
    --[no-]auto-advance  # Advance to next file in --patch mode
    ...git-hunk-opts
    --pathspec-from-file: path  # Read pathspecs from file (- for stdin)
    --no-pathspec-from-file  # Clear --pathspec-from-file
    --[no-]pathspec-file-nul  # NUL-delimit pathspecs in --pathspec-from-file
]

# Save the local changes to a new stash entry
@at-most-one [--include-untracked --all]
@at-most-one [--keep-index --staged]
@requires [--pathspec-file-nul] [--pathspec-from-file]
@example "Stash changes with a message" "git stash push -m <message>"
export extern "git stash push" [
    ...paths: string@git-changed.path  # Tracked paths to stash
    --
    ...pathspec: string@git-changed.path  # Tracked paths to stash after --
    --[no-]patch(-p)  # Select hunks interactively
    --[no-]staged(-S)  # Stash only changes currently staged
    --[no-]keep-index(-k)  # Leave already-staged changes intact in index
    --[no-]include-untracked(-u)  # Stash untracked files as well
    --[no-]all(-a)  # Stash ignored and untracked files as well
    --[no-]quiet(-q)  # Suppress non-error output
    --message(-m): string  # Custom description for stash entry
    --no-message  # Clear --message
    --[no-]auto-advance  # Advance to next file in --patch mode
    ...git-hunk-opts
    --pathspec-from-file: path  # Read pathspecs from file (- for stdin)
    --no-pathspec-from-file  # Clear --pathspec-from-file
    --[no-]pathspec-file-nul  # NUL-delimit pathspecs in --pathspec-from-file
]

# Save local modifications to a new stash entry (deprecated, use push)
@at-most-one [--include-untracked --all]
@at-most-one [--keep-index --staged]
@example "Stash changes with a message" 'git stash save "message"'
export extern "git stash save" [
    message?: string  # Description for the stash entry
    --[no-]patch(-p)  # Select hunks interactively
    --[no-]staged(-S)  # Stash only changes currently staged
    --[no-]keep-index(-k)  # Leave already-staged changes intact in index
    --[no-]include-untracked(-u)  # Stash untracked files as well
    --[no-]all(-a)  # Stash ignored and untracked files as well
    --[no-]quiet(-q)  # Suppress non-error output
    --message(-m): string  # Custom description for stash entry
    --[no-]auto-advance  # Advance to next file in --patch mode
    ...git-hunk-opts
]

# List the stash entries
export extern "git stash list" [
    ...git-log-format-opts
    ...git-log-limit-opts
    ...git-rev-walk-opts
    ...git-log-decor-opts
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
]

# Show the changes recorded in a stash entry
@at-most-one [--include-untracked --only-untracked]
@example "Show the changes as a patch between the stash and the commit back when stash entry was first created" "git stash show -p"
export extern "git stash show" [
    stash?: string@git-stash-list.stash  # Stash entry to show (default stash@{0})
    --[no-]include-untracked(-u)  # Include untracked files recorded in stash
    --only-untracked  # Show only untracked files recorded in stash
    ...git-patch-stat-opts
    ...git-diff-common-opts
    ...git-diff-quiet-opts
]

# Apply a stash entry and remove it from the stash list
export extern "git stash pop" [
    stash?: string@git-stash-list.stash  # Stash entry to pop (default stash@{0})
    --[no-]index  # Reinstate stashed staged changes into index
    --[no-]quiet(-q)  # Report errors only
]

# Like pop, but do not remove the state from the stash list
@example "Apply stash from the stash list, but does not remove the stash from the list" "git stash apply stash@{6}"
export extern "git stash apply" [
    stash?: string@git-stash-list.stash  # Stash entry to apply (default stash@{0})
    --[no-]index  # Reinstate stashed staged changes into index
    --[no-]quiet(-q)  # Report errors only
    --label-ours: string  # Conflict marker label for upstream side
    --no-label-ours  # Clear --label-ours
    --label-theirs: string  # Conflict marker label for stashed side
    --no-label-theirs  # Clear --label-theirs
    --label-base: string  # Conflict marker label for diff3 base
    --no-label-base  # Clear --label-base
]

# Remove a stash entry
export extern "git stash drop" [
    stash?: string@git-stash-list.stash  # Stash entry to drop (default stash@{0})
    --[no-]quiet(-q)  # Report errors only
]

# Create and check out a new branch starting from a stash entry
export extern "git stash branch" [
    branch: string  # Name of new branch to create
    stash?: string@git-stash-list.stash  # Stash entry to pop onto branch
]

# Remove all the stash entries
export extern "git stash clear" []

# Create a stash entry and print its name, without storing it
export extern "git stash create" [
    message?: string  # Commit message for created stash object
]

# Store a stash entry created via git stash create
export extern "git stash store" [
    commit: git-commit-rev  # Stash commit OID to store
    --message(-m): string  # Reflog description for stored entry
    --no-message  # Clear --message
    --[no-]quiet(-q)  # Suppress informational output
]

# Export the stash entries as a chain of commits
@at-most-one [--print --to-ref]
export extern "git stash export" [
    ...stash: string@git-stash-list.stash  # Stash entries to export (default all)
    --print  # Print exported commit OID to stdout
    --to-ref: string@git-full-refs.ref  # Write exported chain to target ref
    --no-to-ref  # Clear --to-ref
]

# Import stash entries from a chain of commits
export extern "git stash import" [
    commit: git-rev  # Commit or ref holding exported stashes
]

# --- git submodule --------------------------------------------------------------------------------

# Initialize, update or inspect submodules
export extern "git submodule" [
    --quiet(-q)  # Only print error messages
    --cached  # Show commit recorded in superproject index
]

# Move the git directory of submodules into the superproject
export extern "git submodule absorbgitdirs" [
    ...submodule: string@git-submodules.submodule  # Submodules to absorb (default all)
    --
    ...pathspec: string@git-submodules.submodule  # Submodules to absorb after --
    --[no-]quiet(-q)  # Only print error messages
]

# Add the given repository as a submodule
@example "Add a Git repository as a submodule of the current one" "git submodule add <repository_url>"
@example "Add a Git repository as a submodule of the current one, at a specific directory" "git submodule add <repository_url> <path_to_directory>"
@example "Add a new module" "git submodule add <repository> <path>"
export extern "git submodule add" [
    repository: string  # URL or relative path of repository
    path?: path  # Submodule destination path in superproject
    --
    --branch(-b): string  # Remote branch to track (-b . for current)
    --no-branch  # Clear --branch
    --[no-]force(-f)  # Allow ignored path or reuse local clone
    --[no-]quiet(-q)  # Only print error messages
    --[no-]progress  # Force clone progress reporting
    --reference: directory  # Local reference repository for object sharing
    --no-reference  # Clear --reference
    --[no-]dissociate  # Dissociate borrowed objects after cloning
    --name: string  # Logical submodule name in .gitmodules
    --no-name  # Clear --name
    --depth: int  # Shallow clone depth
    --no-depth  # Clear --depth
    --ref-storage-format: string@[files reftable]  # Reference backend format
]

# Show the status of the submodules
export extern "git submodule status" [
    ...submodule: string@git-submodules.submodule  # Submodules to inspect (default all)
    --
    ...pathspec: string@git-submodules.submodule  # Submodules to inspect after --
    --[no-]cached  # Display commit recorded in superproject index
    --[no-]recursive  # Traverse nested submodules recursively
    --[no-]quiet(-q)  # Suppress status output
]

# Initialize the submodules recorded in the index
export extern "git submodule init" [
    ...submodule: string@git-submodules.submodule  # Submodules to initialize (default all)
    --
    ...pathspec: string@git-submodules.submodule  # Submodules to initialize after --
    --[no-]quiet(-q)  # Suppress initialization messages
]

# Unregister the given submodules
@example "Unregister a submodule (e.g. before removing it from the repository with `git rm`)" "git submodule deinit <path_to_submodule>"
export extern "git submodule deinit" [
    ...submodule: string@git-submodules.submodule  # Submodules to unregister
    --
    ...pathspec: string@git-submodules.submodule  # Submodules to unregister after --
    --[no-]force(-f)  # Remove worktree even with local changes
    --[no-]all  # Unregister every submodule
    --[no-]quiet(-q)  # Suppress status output
]

# Update the registered submodules to match the superproject
@at-most-one [--checkout --merge --rebase]
@example "Install a repository's submodules (listed in `.gitmodules`)" "git submodule update --init --recursive"
@example "Update submodules to their latest commits" "git submodule update --remote"
@example "Update module" "git submodule update --init"
export extern "git submodule update" [
    ...submodule: string@git-submodules.submodule  # Submodules to update (default all)
    --
    ...pathspec: string@git-submodules.submodule  # Submodules to update after --
    --[no-]init(-i)  # Initialize uninitialized submodules first
    --[no-]require-init  # Refuse cloning into non-empty directory
    --[no-]remote  # Integrate tip of submodule remote-tracking branch
    --[no-]no-fetch(-N)  # Do not fetch new objects from remote
    --[no-]force(-f)  # Discard local submodule modifications
    --checkout  # Detach submodule HEAD at target commit
    --merge(-m)  # Merge target commit into submodule branch
    --rebase(-r)  # Rebase submodule branch onto target commit
    --[no-]recommend-shallow  # Honor .gitmodules shallow setting on clone
    --reference*: directory  # Local reference repository for object sharing
    --no-reference  # Clear --reference repositories
    --[no-]dissociate  # Repack borrowed objects after cloning
    --[no-]recursive  # Traverse nested submodules recursively
    --depth: int  # Shallow clone/fetch revision depth
    --no-depth  # Clear --depth
    --jobs(-j): int  # Parallel submodule clone/fetch jobs
    --no-jobs  # Clear --jobs
    --[no-]single-branch  # Fetch history of target branch only
    --filter*: git-object-filter  # Partial-clone object filter specification
    --no-filter  # Clear --filter
    --[no-]progress  # Force clone/fetch progress reporting
    --[no-]quiet(-q)  # Suppress informational output
    --ref-storage-format: string@[files reftable]  # Reference backend format
]

# Set the default remote tracking branch for the submodule
@at-most-one [--default --branch]
export extern "git submodule set-branch" [
    submodule: string@git-submodules.submodule  # Submodule path to configure
    --
    --default(-d)  # Remove branch key to track remote HEAD
    --branch(-b): string  # Remote branch name to track
    --no-branch  # Clear --branch
    --quiet(-q)  # Suppress output
]

# Set the URL of the specified submodule
@example "Change the URL of a submodule" "git submodule set-url <path_to_submodule> <new_url>"
export extern "git submodule set-url" [
    submodule: string@git-submodules.submodule  # Submodule path to configure
    newurl: string  # New remote repository URL
    --
    --[no-]quiet(-q)  # Suppress output
]

# Show a commit summary between the given commit and the working tree/index
@at-most-one [--cached --files]
export extern "git submodule summary" [
    commit?: git-rev  # Base commit in superproject (default HEAD)
    ...submodule: string@git-submodules.submodule  # Submodules to summarize (default all)
    --
    ...pathspec: string@git-submodules.submodule  # Submodules to summarize after --
    --[no-]cached  # Compare commit against superproject index
    --[no-]files  # Compare superproject index against submodule HEAD
    --[no-]for-status  # Skip submodules configured with ignore=all
    --summary-limit(-n): int  # Limit number of commits listed per submodule
    --quiet(-q)  # Suppress output
]

# Evaluate an arbitrary shell command in each checked out submodule
@example "Pull all submodules" "git submodule foreach git pull origin master"
export extern "git submodule foreach" [
    ...command: string@(script sh)  # POSIX shell command run in each submodule
    --[no-]recursive  # Traverse nested submodules recursively
    --[no-]quiet(-q)  # Suppress 'Entering <path>' headers
]

# Synchronize submodules' remote URL configuration
export extern "git submodule sync" [
    ...submodule: string@git-submodules.submodule  # Submodules to synchronize (default all)
    --
    ...pathspec: string@git-submodules.submodule  # Submodules to synchronize after --
    --[no-]recursive  # Synchronize nested submodules recursively
    --[no-]quiet(-q)  # Suppress synchronization messages
]

# --- git subtree ----------------------------------------------------------------------------------

# Merge subtrees together and split a repository into subtrees
@global [--prefix --no-prefix --quiet --debug --help]
export extern "git subtree" [
    --help(-h)  # Show git-subtree usage
    --quiet(-q)  # Suppress progress and status messages
    --debug(-d)  # Print trace diagnostics to stderr
    --prefix(-P): directory  # Subdirectory path in superproject
    --no-prefix  # Clear --prefix
    --annotate: string  # Prefix added to split commit messages
    --no-annotate  # Clear --annotate
    --branch(-b): string  # Save split history to new branch
    --[no-]ignore-joins  # Re-scan all history ignoring prior --rejoin
    --onto: git-rev  # Graft split history onto existing commit
    --no-onto  # Clear --onto
    --[no-]rejoin  # Merge synthetic split history back into HEAD
    --[no-]squash  # Squash imported subtree history into one commit
    --message(-m): string  # Custom commit message for add/merge/rejoin
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign created merge commit
    --no-gpg-sign  # Do not sign commit
]

# Create the <prefix> subtree by importing its contents
@example "Add a Git repository as a subtree and squash the commits together" "git subtree add -P <path_to_directory> --squash <repository_url> <branch_name>"
export extern "git subtree add" [
    commit: git-rev  # Local commit or fetched ref to import
    --[no-]squash  # Squash imported subtree history into one commit
    --message(-m): string  # Custom commit message for subtree add
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign subtree commit
    --no-gpg-sign  # Do not sign commit
]

# Fetch a branch of a remote and add it as a subtree
export extern "git subtree add" [
    remote: string@git-remote-list.remote  # Remote repository or URL to fetch
    branch: string@git-remote-branches.branch  # Remote branch or tag to import
    --[no-]squash  # Squash imported subtree history into one commit
    --message(-m): string  # Custom commit message for subtree add
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign subtree commit
    --no-gpg-sign  # Do not sign commit
]

# Merge recent changes up to <commit> into the <prefix> subtree
@example "Merge recent changes up to the latest subtree commit into the subtree" "git subtree merge -P <path_to_directory> --squash <repository_url> <branch_name>"
export extern "git subtree merge" [
    commit: git-rev  # Commit to merge into the subtree
    --[no-]squash  # Squash subtree changes into a single commit
    --message(-m): string  # Custom merge commit message
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign merge commit
    --no-gpg-sign  # Do not sign commit
]

# Extract a new, synthetic project history from the <prefix> subtree
@requires [--squash --message] [--rejoin]
@example "Extract a new project history from the history of a subtree" "git subtree split -P <path_to_directory> <repository_url> -b <branch_name>"
export extern "git subtree split" [
    commit?: git-rev  # Extract history up to commit (default HEAD)
    --annotate: string  # Prefix added to split commit messages
    --no-annotate  # Clear --annotate
    --branch(-b): string  # Create or update branch at split tip
    --[no-]ignore-joins  # Ignore prior --rejoin merge markers
    --onto: git-rev  # Connect split history onto existing commit
    --no-onto  # Clear --onto
    --[no-]rejoin  # Merge synthetic split history back into HEAD
    --[no-]squash  # With --rejoin, squash rejoin merge
    --message(-m): string  # Custom message for --rejoin merge commit
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign --rejoin merge commit
    --no-gpg-sign  # Do not sign commit
]

# Fetch from <repository> and merge <ref> into the <prefix> subtree
@example "Update subtree repository to its latest commit" "git subtree pull -P <path_to_directory> <repository_url> <branch_name>"
export extern "git subtree pull" [
    remote: string@git-remote-list.remote  # Remote repository or URL to pull from
    branch: string@git-remote-branches.branch  # Remote branch or tag to merge
    --[no-]squash  # Squash pulled subtree changes into one commit
    --message(-m): string  # Custom merge commit message
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign merge commit
    --no-gpg-sign  # Do not sign commit
]

# Split the <prefix> subtree and push it to <repository>
@requires [--squash --message] [--rejoin]
@example "Push commits to a subtree repository" "git subtree push -P <path_to_directory> <repository_url> <branch_name>"
export extern "git subtree push" [
    remote: string@git-remote-list.remote  # Remote repository or URL to push to
    refspec: git-push-refspec  # Target branch or refspec on remote
    --annotate: string  # Prefix added to split commit messages
    --no-annotate  # Clear --annotate
    --branch(-b): string  # Save split history to local branch
    --[no-]ignore-joins  # Ignore prior --rejoin merge markers
    --onto: git-rev  # Connect split history onto existing commit
    --no-onto  # Clear --onto
    --[no-]rejoin  # Merge synthetic split history back into HEAD
    --[no-]squash  # With --rejoin, squash rejoin merge
    --message(-m): string  # Custom message for --rejoin merge commit
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign --rejoin merge commit
    --no-gpg-sign  # Do not sign commit
]

# --- git config -----------------------------------------------------------------------------------

# Get and set repository or global options
@at-most-one [--global --local --system --worktree --file]
@example "Globally set your name or email (this information is required to commit to a repository and will be included in all commits)" 'git config --global <user_name_user_email> "<Your_Name_email_example_com>"'
@example "List local, global, or system configuration entries and show their file location" "git config --<local_global_system> -l --show-origin"
@example "Set the global value of a given configuration entry (in this case an alias)" 'git config --global <alias_unstage> "reset HEAD --"'
@example "Get the value of a given configuration entry" "git config <alias_unstage>"
@example "Revert a global configuration entry to its default value" "git config --global --unset <alias_unstage>"
@example "Edit the local Git configuration (`.git/config`) in the default editor" "git config -e"
@example "Edit the global Git configuration (`~/.gitconfig` by default or `$XDG_CONFIG_HOME/git/config` if such a file exists) in the default editor" "git config --global -e"
@example "Store Git credentials for a specific amount of time" "git config credential.helper 'cache --timeout=<time_in_seconds>'"
@example "Store Git credentials in a specific file" "git config credential.helper 'store --file=<path_to_file>'"
@example "Set the default diff tool to Meld" 'git config --global diff.tool "meld"'
@example "Change the Git LFS endpoint URL (useful if the LFS server is separate from the Git server)" "git config -f .lfsconfig lfs.url <lfs_endpoint_url>"
@example "Enable rerere globally" "git config --global rerere.enabled true"
@example "Set your identity" 'git config --global user.name "John Doe"'
@example "Set your identity" "git config --global user.email johndoe@example.com"
@example "Set your editor" "git config --global core.editor emacs"
@example "Enable color support for commands like `git diff`" "git config --global color.ui true"
@example "Set your identity" "git config --global user.name <name>"
@example "Set your identity" "git config --global user.email <email>"
@example "Set your editor" "git config --global core.editor <editor>"
@example "The GPG key used for signing your commits" "git config --global user.signingkey 0A46826A"
@example "Defined the key to use for signing commits" "git config user.signingkey [KEYID]"
@example "Set signing of commits globally" "git config --global commit.gpgsign true"
export extern "git config" [
    name?: string@git-config-keys.key  # Configuration key (section.name)
    value?: string  # Value to set (or value pattern)
    value_pattern?: string  # Value regex filter in legacy flag mode
    ...git-config-file-opts
    ...git-config-read-opts
    --get  # Get first value matching key
    --get-all  # Get all values matching multi-valued key
    --get-regexp  # Get values for keys matching regex
    --get-urlmatch  # Get values matching section[.key] and URL
    --replace-all  # Replace all matching lines for key
    --add  # Append new line without altering existing ones
    --unset  # Remove single variable matching key
    --unset-all  # Remove all lines matching key
    --rename-section  # Rename config section old-name to new-name
    --remove-section  # Remove config section by name
    --list(-l)  # List all variables in config scope
    --edit(-e)  # Open config file in text editor
    --get-color  # Resolve ANSI color escape configured for slot
    --get-colorbool  # Check whether color output is enabled for slot
    --[no-]name-only  # Output variable names without values
    --default: string  # Fallback value when --get finds no entry
    --no-default  # Clear --default fallback value
    --comment: string  # Trailing comment appended to written entry
    --no-comment  # Clear --comment text
    --[no-]fixed-value  # Match value-pattern as literal string, not regex
]

# List every variable set in the config files
@at-most-one [--global --local --system --worktree --file]
export extern "git config list" [
    ...git-config-file-opts
    ...git-config-read-opts
    --[no-]name-only  # Output variable names without values
]

# Print the value of a variable
@at-most-one [--global --local --system --worktree --file]
export extern "git config get" [
    name: string@git-config-keys.key  # Configuration key (or regex with --regexp)
    ...git-config-file-opts
    ...git-config-read-opts
    --[no-]all  # Return all values for multi-valued key
    --[no-]regexp  # Treat key name as a regular expression
    --value: string  # Filter entries whose values match pattern
    --no-value  # Clear --value filter
    --[no-]fixed-value  # Match --value pattern literally
    --url: string  # Apply http.<url>.* URL matching rules
    --no-url  # Clear --url filter
    --[no-]name-only  # Output variable names without values
    --default: string  # Fallback value when key is unset
    --no-default  # Clear --default fallback
]

# Set a variable
@at-most-one [--global --local --system --worktree --file]
export extern "git config set" [
    name: string@git-config-keys.key  # Configuration key (section.name)
    value: string  # Value to store
    ...git-config-file-opts
    --type(-t): string@[bool int bool-or-int bool-or-str path expiry-date color]  # Validate and canonicalize value as type
    --no-type  # Clear --type validation
    --bool  # Canonicalize value as boolean
    --int  # Canonicalize value as integer
    --bool-or-int  # Canonicalize value as bool or int
    --bool-or-str  # Canonicalize value as bool or string
    --path  # Canonicalize value as path
    --expiry-date  # Validate value as expiry timestamp
    --[no-]all  # Replace all existing values of multi-valued key
    --value: string  # Only replace entries matching value pattern
    --no-value  # Clear --value filter
    --[no-]fixed-value  # Match --value pattern literally
    --comment: string  # Trailing comment appended to config line
    --no-comment  # Clear --comment text
    --[no-]append  # Append new value without modifying existing ones
]

# Remove a variable
@at-most-one [--global --local --system --worktree --file]
export extern "git config unset" [
    name: string@git-config-keys.key  # Configuration key to remove
    ...git-config-file-opts
    --[no-]all  # Remove all values of multi-valued key
    --value: string  # Remove only entries matching value pattern
    --no-value  # Clear --value filter
    --[no-]fixed-value  # Match --value pattern literally
]

# Rename a section
@at-most-one [--global --local --system --worktree --file]
export extern "git config rename-section" [
    old_name: string@git-config-sections.section  # Existing section name
    new_name: string  # New section name
    ...git-config-file-opts
]

# Remove a section
@at-most-one [--global --local --system --worktree --file]
export extern "git config remove-section" [
    section: string@git-config-sections.section  # Section name to delete
    ...git-config-file-opts
]

# Open the config file in an editor
@at-most-one [--global --local --system --worktree --file]
export extern "git config edit" [
    ...git-config-file-opts
]

# --- git init, clone, add, status, rm, mv, commit, clean ------------------------------------------

# Create an empty Git repository or reinitialize an existing one
@at-most-one [--separate-git-dir --bare]
@example "Initialize a repository with the specified name for the initial branch" "git init -b <branch_name>"
@example "Initialize a repository using SHA256 for object hashes (requires Git version 2.29+)" "git init --object-format sha256"
@example "Initialize a barebones repository, suitable for use as a remote over SSH" "git init --bare"
export extern "git init(init-db)" [
    directory?: directory  # Directory to initialize (default: current)
    --initial-branch(-b): string  # Initial branch name for HEAD
    --no-initial-branch  # Use configured default initial branch
    --[no-]bare  # Create a bare repository without working tree
    --template: directory  # Directory from which templates are copied
    --no-template  # Do not copy from template directory
    --separate-git-dir: path  # Store .git directory at separate path
    --no-separate-git-dir  # Store .git inside repository directory
    --shared[=]: string@[false true umask group all world everybody]  # Set multi-user repository permissions
    --[no-]quiet(-q)  # Print only errors and warnings
    --object-format: string@[sha1 sha256]  # Hash algorithm for objects
    --no-object-format  # Use default object hash format
    --object-storage-format: string  # Object storage backend URI
    --no-object-storage-format  # Use default object storage backend
    --ref-format: string@[files reftable]  # Reference storage backend
    --no-ref-format  # Use default reference storage backend
    --ref-storage-format: string@[files reftable]  # Reference storage backend
    --no-ref-storage-format  # Use default reference storage backend
]

# Clone a repository into a new directory
@at-most-one [--bare --mirror]
@at-most-one [--single-branch --mirror]
@example "Create a new repository from a bundle" "git clone <path_to_file_bundle>"
@example "Clone an existing repository into a new directory (the default directory is the repository name)" "git clone <remote_repository_location> <path_to_directory>"
@example "Clone an existing repository and its submodules" "git clone --recursive <remote_repository_location>"
@example "Clone only the `.git` directory of an existing repository" "git clone -n <remote_repository_location>"
@example "Clone a local repository" "git clone -l <path_to_local_repository>"
@example "Clone quietly" "git clone -q <remote_repository_location>"
@example "Clone an existing repository only fetching the 10 most recent commits on the default branch (useful to save time)" "git clone --depth 10 <remote_repository_location>"
@example "Clone an existing repository only fetching a specific branch" "git clone -b <name> --single-branch <remote_repository_location>"
@example "Clone an existing repository using a specific SSH command" 'git clone -c core.sshCommand="<ssh_-i_path_to_private_ssh_key>" <remote_repository_location>'
@example "Clone a remote Git repository from the internet" "git clone <https_example_com_repo_git>"
@example "Perform a shallow clone, to only get the latest commits, which helps to save data (good for limited data connections) when cloning large repos" "git clone --depth 1 <remote-url>"
@example "Clone a git repository" "git clone -b <branch_name> <repository> <clone_directory>"
@example "Shallow clone with depth 1 with all branches and submodules" "git clone --depth=1 --no-single-branch --recurse-submodules <repository> <clone_directory>"
export extern "git clone" [
    repository: string  # Source repository URL or path
    directory?: directory  # Target directory to clone into
    --[no-]local(-l)  # Clone from local path using hardlinks
    --[no-]hardlinks  # Use hardlinks for local object copy
    --[no-]shared(-s)  # Share object store with source repository
    --reference*: directory  # Borrow objects from local reference repo
    --no-reference  # Clear --reference repositories
    --reference-if-able*: directory  # Borrow objects if reference repo exists
    --no-reference-if-able  # Clear --reference-if-able repositories
    --[no-]dissociate  # Copy borrowed objects and detach alternates
    --[no-]quiet(-q)  # Suppress progress and transfer output
    --[no-]verbose(-v)  # Show verbose transfer diagnostics
    --[no-]progress  # Force progress reporting on stderr
    --server-option*: string  # Transmit custom option to protocol v2 server
    --no-server-option  # Clear --server-option values
    --no-checkout(-n)  # Skip HEAD checkout after cloning
    --checkout  # Perform HEAD checkout after cloning
    --[no-]reject-shallow  # Fail if source repository is shallow
    --[no-]bare  # Create a bare repository
    --[no-]sparse  # Enable cone-mode sparse-checkout at root
    --filter: git-object-filter  # Partial clone object filter spec
    --no-filter  # Disable partial clone object filtering
    --[no-]also-filter-submodules  # Apply --filter to cloned submodules
    --[no-]mirror  # Mirror all refs from source repository
    --origin(-o): string  # Remote name instead of 'origin'
    --no-origin  # Reset --origin to default
    --branch(-b): string  # Checkout named branch or tag
    --no-branch  # Checkout remote HEAD branch
    --revision: string  # Clone and detach at single revision
    --no-revision  # Clear --revision
    --upload-pack(-u): string  # Remote git-upload-pack executable path
    --no-upload-pack  # Clear --upload-pack override
    --template: directory  # Template directory to populate .git
    --no-template  # Clear --template directory
    --config(-c)*: git-config-assignment  # Set config key=value in new repo
    --no-config  # Clear -c/--config assignments
    --depth: int  # Truncate history to <n> commits
    --no-depth  # Disable shallow depth limit
    --shallow-since: string  # Include commits newer than date
    --no-shallow-since  # Clear --shallow-since cutoff
    --shallow-exclude*: string  # Exclude commits reachable from ref
    --no-shallow-exclude  # Clear --shallow-exclude refs
    --[no-]single-branch  # Fetch history of target branch only
    --[no-]tags  # Fetch all tags (or disable tag following)
    --recurse-submodules(--recursive)[=]*: path  # Initialize and clone submodules matching pathspec
    --no-recurse-submodules  # Do not clone submodules
    --no-recursive  # Do not clone submodules
    --[no-]shallow-submodules  # Clone submodules with --depth=1
    --[no-]remote-submodules  # Track submodules' remote-tracking branches
    --separate-git-dir: path  # Place .git directory at separate path
    --no-separate-git-dir  # Place .git inside working directory
    --ref-format: string@[files reftable]  # Reference storage backend
    --no-ref-format  # Reset --ref-format
    --ref-storage-format: string@[files reftable]  # Reference storage backend
    --jobs(-j): int  # Parallel submodule fetch jobs
    --no-jobs  # Reset --jobs count
    --bundle-uri: string  # Pre-seed objects from bundle URI before fetch
    --no-bundle-uri  # Clear --bundle-uri
    --ipv4(-4)  # Use IPv4 transport addresses only
    --ipv6(-6)  # Use IPv6 transport addresses only
]

# Add file contents to the index
@at-most-one [--interactive --patch]
@example "Stage a file for a commit" "git add <path_to_file>"
@example "Interactively stage parts of files" "git add -p"
@example "Add all files (tracked and untracked)" "git add -A"
@example "Add all files recursively starting from the current folder" "git add ."
@example "Only add already tracked files" "git add -u"
@example "Add an ignored file" "git add -f <path_to_file>"
@example "Interactively stage parts of a given file" "git add -p <path_to_file>"
@example "Interactively stage a file" "git add -i"
@example "Stage all changes for commit" "git add [--all|-A]"
@example "Stage all changes for commit" "git add --all"
export extern "git add(stage)" [
    ...files: string@git-addable.path  # Files or pathspecs to stage
    --[no-]all(-A)  # Stage all tracked and untracked changes
    --[no-]dry-run(-n)  # Show what would be staged without staging
    --[no-]edit(-e)  # Edit diff before applying to the index
    --[no-]force(-f)  # Allow staging otherwise ignored files
    --[no-]interactive(-i)  # Stage modified contents interactively
    --[no-]patch(-p)  # Interactively select hunks to stage
    --[no-]verbose(-v)  # Report files as they are staged
    --[no-]auto-advance  # Advance to next file during interactive patch
    --unified(-U): int  # Lines of context in interactive diffs
    --inter-hunk-context: int  # Max lines between merged interactive hunks
    --[no-]update(-u)  # Stage modified and deleted tracked files
    --[no-]renormalize  # Re-apply clean/EOL filters to tracked files
    --[no-]resolved  # Stage tracked paths with resolved conflicts
    --[no-]intent-to-add(-N)  # Record empty index entry for untracked path
    --[no-]ignore-removal  # Ignore working tree deletions (like --no-all)
    --[no-]refresh  # Refresh index stat info without staging content
    --[no-]ignore-errors  # Continue staging when some files fail
    --[no-]ignore-missing  # Check if paths are ignored during --dry-run
    --[no-]sparse  # Allow updating entries outside sparse cone
    --chmod: string@[+x -x]  # Override executable bit in the index
    --no-chmod  # Clear --chmod override
    --pathspec-from-file: path  # Read pathspecs from file (- for stdin)
    --no-pathspec-from-file  # Clear --pathspec-from-file
    --[no-]pathspec-file-nul  # NUL-delimit pathspecs in --pathspec-from-file
]

# Show the working tree status
@at-most-one [--short --porcelain --long]
@example "Give output in short format" "git status -s"
@example "Show output in short format along with branch info" "git status -sb"
@example "Show the changes in staged files (like `git diff --cached`)" "git status -v"
@example "Show the changes in all tracked files (like `git diff HEAD`)" "git status -vv"
@example "Show the number of entries currently stashed away" "git status --show-stash"
@example "Don't show untracked files in the output" "git status -uno"
@example "Sync a fork with the master repo" "git status # <-- Show the changes from the last commit."
@example "Sync a fork with the master repo" "git status                                                   # Show the changes from last commit"
export extern "git status" [
    ...pathspec: path  # Restrict status report to matching paths
    --[no-]verbose(-v)*  # Also show staged diff (twice for unstaged)
    --[no-]short(-s)  # Give output in compact short-format
    --porcelain[=]: string@[v1 v2 "1" "2"]  # Machine-parsable output format
    --no-porcelain  # Use human-readable status format
    --[no-]long  # Give output in default long-format
    --[no-]branch(-b)  # Show branch and tracking info in short mode
    --[no-]show-stash  # Show count of currently stashed entries
    --[no-]ahead-behind  # Compute full ahead/behind counts vs upstream
    --untracked-files(-u)[=]: string@[no normal all]  # Untracked files display mode
    --no-untracked-files  # Reset --untracked-files mode
    --ignored[=]: string@[traditional no matching]  # Show ignored files as well
    --no-ignored  # Hide ignored files
    --ignore-submodules[=]: string@[none untracked dirty all]  # Ignore submodule modifications
    --no-ignore-submodules  # Report submodule modifications
    --[no-]null(-z)  # NUL-terminate entries without path quoting
    --[no-]renames  # Enable or disable rename detection
    --find-renames(-M)[=]: string  # Detect renames with optional similarity %
    --column[=]: list<string@[always never auto column row plain dense nodense]>  # Column layout for untracked files
    --no-column  # List untracked files one per line
]

# Remove files from the working tree and from the index
@example "Remove file from repository index and filesystem" "git rm <path_to_file>"
@example "Remove directory recursively" "git rm -r <path_to_directory>"
@example "Remove file from repository index but keep it untouched locally" "git rm --cached <path_to_file>"
@example "Reduce the repository to only the `.git` directory" "git rm -r ."
export extern "git rm" [
    ...paths: string@git-tracked-files.path  # Tracked files or directories to remove
    -r  # Allow recursive removal of directories
    --[no-]force(-f)  # Override up-to-date modification check
    --[no-]dry-run(-n)  # Preview files that would be removed
    --[no-]cached  # Unstage and remove paths from index only
    --[no-]quiet(-q)  # Suppress output for each file removed
    --[no-]ignore-unmatch  # Exit 0 even when no files matched
    --[no-]sparse  # Allow updating entries outside sparse cone
    --pathspec-from-file: path  # Read pathspecs from file (- for stdin)
    --no-pathspec-from-file  # Clear --pathspec-from-file
    --[no-]pathspec-file-nul  # NUL-delimit pathspecs in --pathspec-from-file
]

# Move or rename a file, a directory, or a symlink
@example "Move a file inside the repo and add the movement to the next commit" "git mv <path_to_file> <path_to_destination>"
@example "Rename a file or directory and add the renaming to the next commit" "git mv <path_to_file_or_directory> <path_to_destination>"
@example "Overwrite the file or directory in the target path if it exists" "git mv -f <path_to_file_or_directory> <path_to_destination>"
export extern "git mv" [
    source: string@git-tracked-files.path  # Tracked file or directory to move
    ...paths: path  # Additional sources followed by destination
    --[no-]force(-f)  # Overwrite existing destination file
    --[no-]dry-run(-n)  # Show moves without executing them
    --[no-]verbose(-v)  # Report names of files as they are moved
    -k  # Skip moves that would cause an error
    --[no-]sparse  # Allow updating index entries outside sparse cone
]

# Record changes to the repository
@at-most-one [--reuse-message --reedit-message]
@at-most-one [--short --porcelain --long]
@at-most-one [--patch --interactive]
@at-most-one [--include --only]
@example "Commit staged files to the repository with the specified message" 'git commit -m "<message>"'
@example "Commit staged files with a message read from a file" "git commit -F <path_to_commit_message_file>"
@example "Auto stage all modified and deleted files and commit" 'git commit -a -m "<message>"'
@example "Commit staged files and sign them with the specified GPG key (or the one defined in the configuration file if no `key_id` is specified)" 'git commit -S<key_id> -m "<message>"'
@example "Update the last commit by adding the currently staged changes, changing the commit's hash, and open an editor to change the message" "git commit --amend"
@example "Commit only specific (already staged) files" "git commit <path_to_file1> <path_to_file2>"
@example "Create a commit with the specified message and description" 'git commit -m "<message>" -m "<description>"'
@example "Commit changes to version history" "git commit -m <message_text>"
@example "Commit staged changes" 'git commit -m "Your commit message"'
@example "Commit in the past" r#'git commit --date="`date --date='2 day ago'`"'#
@example "Commit in the past" 'git commit --date="Jun 13 18:30:25 IST 2015"'
@example "Commit staged changes" "git commit -m <message>"
@example "Change author of a commit" 'git commit --amend --author="Author Name <email@address.com>"'
@example "Sign a commit" "git commit -a -S -m 'Signed commit'"
@example "Create commit for staged files" 'git commit -m "<commit_description>"'
@example "Create backdated commit for staged files" 'git commit --date="<number_of_days_ago> days ago" -m "<commit_description>"'
@example "Skip git hooks" "git commit --no-verify"
export extern "git commit" [
    ...pathspec: string@git-changed.path  # Commit only changes matching pathspecs
    --[no-]all(-a)  # Automatically stage modified and deleted files
    --[no-]amend  # Replace tip of current branch with new commit
    --message(-m)*: string  # Commit message paragraph (repeatable)
    --no-message  # Clear -m/--message paragraphs
    --reuse-message(-C): string@git-commits.name  # Reuse message and authorship of commit
    --no-reuse-message  # Clear --reuse-message
    --reedit-message(-c): string@git-commits.name  # Reuse commit message and open editor
    --no-reedit-message  # Clear --reedit-message
    --fixup: git-fixup  # Create autosquash fixup/amend/reword commit
    --no-fixup  # Clear --fixup target
    --squash: string@git-commits.name  # Create autosquash squash! commit
    --no-squash  # Clear --squash target
    --[no-]reset-author  # Set authorship to committer identity and now
    --[no-]short  # Show short-format dry-run output
    --[no-]branch  # Show branch info in short dry-run output
    --[no-]porcelain  # Show porcelain v1 dry-run output
    --[no-]long  # Show long-format dry-run output
    --[no-]null(-z)  # NUL-terminate paths in dry-run output
    --file(-F): path  # Read commit message from file (- for stdin)
    --no-file  # Clear --file
    --author: string@git-authors.author  # Override commit author (Name <email>)
    --no-author  # Clear --author override
    --date: string  # Override author date used in commit
    --no-date  # Clear --date override
    --template(-t): path  # Start editor with commit message template
    --no-template  # Clear --template file
    --[no-]signoff(-s)  # Append Signed-off-by trailer
    --trailer*: git-trailer  # Add key=value or key:value trailer
    --no-trailer  # Clear --trailer arguments
    (
        --verify  # Run pre-commit and commit-msg hooks
        | --no-verify(-n)  # Bypass pre-commit and commit-msg hooks
    )*
    --allow-empty  # Permit recording a commit with zero changes
    --allow-empty-message  # Permit recording a commit with empty message
    --cleanup: string@[strip whitespace verbatim scissors default]  # How to clean message whitespace and comments
    --no-cleanup  # Reset --cleanup mode
    --[no-]edit(-e)  # Edit message from -F/-m/-C in editor
    --[no-]patch(-p)  # Interactively select hunks to commit
    --[no-]interactive  # Interactively stage files before committing
    --[no-]include(-i)  # Stage given paths in addition to index
    --[no-]only(-o)  # Commit only given paths, ignoring staged index
    --pathspec-from-file: path  # Read pathspecs from file (- for stdin)
    --no-pathspec-from-file  # Clear --pathspec-from-file
    --[no-]pathspec-file-nul  # NUL-delimit pathspecs in --pathspec-from-file
    --untracked-files(-u)[=]: string@[no normal all]  # Show untracked files in status template
    --no-untracked-files  # Reset --untracked-files
    --[no-]verbose(-v)*  # Show unified diff at bottom of commit template
    --[no-]quiet(-q)  # Suppress post-commit summary message
    --[no-]dry-run  # Report what would be committed without committing
    --[no-]status  # Include git-status comments in editor template
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign commit with optional key ID
    --no-gpg-sign  # Do not sign commit
    --unified(-U): int  # Lines of diff context in -v/--patch
    --inter-hunk-context: int  # Max lines between merged hunks in -v/--patch
    --[no-]ahead-behind  # Compute full ahead/behind counts in dry-run
    --[no-]post-rewrite  # Run or bypass post-rewrite hook
]

# Remove untracked files from the working tree
@at-most-one [-x -X]
@at-most-one [--interactive --dry-run]
@example "Interactively delete untracked files" "git clean -i"
@example "Simulate the cleanup, showing which files would be deleted" "git clean -n"
@example "Immediately force deletion of all untracked files" "git clean -f"
@example "Delete untracked directories" "git clean -f -d"
@example "Delete only untracked files matching specific paths or `glob` patterns" "git clean -f -- <path_to_directory> '<ext>'"
@example "Delete untracked files except those matching the given patterns" "git clean -f -e '<ext>' -e <path_to_directory>/"
@example "Delete untracked files and excluded files (those listed in `.gitignore` and `.git/info/exclude`)" "git clean -f -x"
@example "Remove untracked and ignored files" "git clean -f -d -x"
@example "Clear everything" "git clean -dxf"
export extern "git clean" [
    ...pathspec: string@git-untracked.path  # Restrict cleaning to matching paths
    --[no-]force(-f)*  # Required unless clean.requireForce=false (-ff nested repos)
    --[no-]dry-run(-n)  # Show what would be deleted without deleting
    --[no-]interactive(-i)  # Show what would be deleted and clean interactively
    --[no-]quiet(-q)  # Report only errors, not each deleted path
    --exclude(-e)*: string  # Additional ignore pattern (repeatable)
    -d  # Recurse into untracked directories
    -x  # Also remove ignored untracked files
    -X  # Remove only files ignored by Git
]

# --- git bisect -----------------------------------------------------------------------------------

# Use binary search to find the commit that introduced a bug
@example 'For each commit that `git bisect` selects, mark it as "bad" or "good" after testing it for the issue' "git bisect <good_bad>"
export extern "git bisect" [
    --help(-h)  # Show bisect usage summary
]

# Start a bisection, optionally marking a bad and good commit
@example "Start a bisect session on a commit range bounded by a known buggy commit, and a known clean (typically older) one" "git bisect start <bad_commit> <good_commit>"
@example "Start a bisect session considering only commits that modify a specific file or directory" "git bisect start <bad_commit> <good_commit> -- <path_to_file_or_directory>"
export extern "git bisect start" [
    bad?: string@git-commits.name  # Commit known to have the bug (new)
    ...good: string@git-commits.name  # Commits known to be bug-free (old)
    --
    ...paths: path  # Restrict bisection to commits touching paths
    --term-new: string  # Custom term for the new (bad) state
    --term-bad: string  # Custom term for the bad (new) state
    --term-old: string  # Custom term for the old (good) state
    --term-good: string  # Custom term for the good (old) state
    --no-checkout  # Update BISECT_HEAD instead of checking out commits
    --first-parent  # Follow only first parent across merge commits
]

# Mark a commit as having the bug (new)
export extern "git bisect bad" [
    rev?: string@git-commits.name  # Commit to mark bad (default: HEAD)
]

# Mark a revision as new (containing the change)
export extern "git bisect new" [
    rev?: string@git-commits.name  # Commit to mark new (default: HEAD)
]

# Mark a commit as not having the bug (old)
export extern "git bisect good" [
    ...rev: string@git-commits.name  # Commits to mark good (default: HEAD)
]

# Mark revisions as old (before the change)
export extern "git bisect old" [
    ...rev: string@git-commits.name  # Commits to mark old (default: HEAD)
]

# Show the terms used for the current bisect session
export extern "git bisect terms" [
    --term-good  # Print term used for the good/old state
    --term-old  # Print term used for the old/good state
    --term-bad  # Print term used for the bad/new state
    --term-new  # Print term used for the new/bad state
]

# Skip a commit that cannot be tested
export extern "git bisect skip" [
    ...rev: git-range  # Commits or ranges to skip (default: HEAD)
]

# End the bisection and return to the original branch
export extern "git bisect reset" [
    commit?: string@git-commits.name  # Commit or branch to check out
]

# Show the remaining suspects in a viewer
export extern "git bisect visualize" [
    ...log_options: string  # Extra options or paths passed to git log
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
    ...git-log-limit-opts
    ...git-rev-walk-opts
    --format=: git-pretty  # Pretty-print commit logs in format
]

# Show the remaining suspects in a viewer
export extern "git bisect view" [
    ...log_options: string  # Extra options or paths passed to git log
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
    ...git-log-limit-opts
    ...git-rev-walk-opts
    --format=: git-pretty  # Pretty-print commit logs in format
]

# Replay a bisect log
export extern "git bisect replay" [
    logfile: path  # Bisect log file produced by git bisect log
]

# Show the bisect log
export extern "git bisect log" []

# Bisect automatically using a script
@example 'Automate the bisect process using a test script that `exit`s with 0 for "good" and non-zero for "bad"' "git bisect run <path_to_test_script> <optional_script_arguments>"
export extern "git bisect run" [
    ...command: string@command  # Command exiting 0=good, 125=skip, 1..127=bad
]

# Find the next bisection commit to test
export extern "git bisect next" []

# Show a short usage summary
export extern "git bisect help" []

# --- git notes ------------------------------------------------------------------------------------

# Add or inspect object notes
export extern "git notes" [
    --ref: string@git-notes-refs.ref  # Operate on notes ref under refs/notes/
    --no-ref  # Use default notes ref
]

# List the notes object for a given object, or all notes
@example "List all notes attached to a given object (defaults to `HEAD`)" "git notes list <object>"
export extern "git notes list" [
    object?: git-rev  # Show note blob hash for single object
]

# Add notes for a given object
export extern "git notes add" [
    object?: git-rev  # Object to annotate (default: HEAD)
    --[no-]force(-f)  # Overwrite existing note on target object
    ...git-notes-message-opts
]

# Copy the notes for the first object onto the second object
@example "Copy a note from one object to another" "git notes copy <source_object> <target_object>"
export extern "git notes copy" [
    from_object?: git-rev  # Source object whose note is copied
    to_object?: git-rev  # Destination object receiving the note
    --[no-]force(-f)  # Overwrite existing note on destination
    --[no-]stdin  # Read <from-object> <to-object> pairs from stdin
    --for-rewrite: string@[amend rebase]  # Respect notes.rewrite.<cmd> config (implies --stdin)
    --no-for-rewrite  # Clear --for-rewrite
]

# Append new message(s) to an existing note
@example "Append a note to a specified object (opens the default text editor)" "git notes append <object>"
@example "Append a note to a specified object, specifying the message" 'git notes append --message="<message_text>"'
export extern "git notes append" [
    object?: git-rev  # Object whose note to append to (default: HEAD)
    ...git-notes-message-opts
]

# Edit the notes for a given object
@example "Edit an existing note (defaults to `HEAD`)" "git notes edit <object>"
export extern "git notes edit" [
    object?: git-rev  # Object whose note to edit (default: HEAD)
    --[no-]allow-empty  # Allow saving an empty note
]

# Show the notes for a given object
@example "Show the notes attached to a given object (defaults to `HEAD`)" "git notes show <object>"
export extern "git notes show" [
    object?: git-rev  # Object whose note to display (default: HEAD)
]

# Merge the given notes ref into the current notes ref
@at-most-one [--commit --abort --strategy]
export extern "git notes merge" [
    notes_ref?: string@git-notes-refs.ref  # Source notes ref to merge in
    --[no-]verbose(-v)*  # Show detailed merge diagnostics
    --[no-]quiet(-q)*  # Operate quietly
    --strategy(-s): string@$GIT_NOTES_STRATEGIES  # Strategy for resolving note conflicts
    --no-strategy  # Use default manual conflict resolution
    --commit  # Finalize an in-progress conflicted notes merge
    --abort  # Abort and roll back an in-progress notes merge
]

# Remove the notes for given objects
@example "Remove all the notes added to a specified object" "git notes remove <object>"
export extern "git notes remove" [
    ...object: git-rev  # Objects whose notes to delete (default: HEAD)
    --ignore-missing  # Do not fail when object has no note
    --[no-]stdin  # Also read object names from standard input
]

# Remove all notes for non-existing/unreachable objects
export extern "git notes prune" [
    --[no-]dry-run(-n)  # Report notes that would be pruned
    --[no-]verbose(-v)  # Print each pruned note object and target
]

# Print the current notes ref
export extern "git notes get-ref" []

# --- git sparse-checkout --------------------------------------------------------------------------

# Reduce your working tree to a subset of tracked files
export extern "git sparse-checkout" []

# Describe the directories or patterns in the sparse-checkout file
export extern "git sparse-checkout list" []

# Enable the sparse-checkout setting (deprecated)
export extern "git sparse-checkout init" [
    --[no-]cone  # Use directory-based cone pattern matching
    --[no-]sparse-index  # Enable sparse index directory entries
]

# Enable sparse-checkout and write a set of patterns
@example "Specify which directories (or files) to include" "git sparse-checkout set <path_to_directory>"
export extern "git sparse-checkout set" [
    ...dir: directory  # Directories (cone mode) or gitignore patterns
    --[no-]cone  # Interpret arguments as cone-mode directories
    --[no-]sparse-index  # Toggle sparse index mode
    --skip-checks  # Skip working-tree path sanity checks
    --stdin  # Read directories or patterns line-by-line from stdin
]

# Add directories or patterns to the sparse-checkout
@example "Add more paths later" "git sparse-checkout add <path_to_directory>"
export extern "git sparse-checkout add" [
    ...dir: directory  # Additional directories or patterns to include
    --skip-checks  # Skip path existence/gitignore sanity checks
    --[no-]stdin  # Read patterns to add from standard input
]

# Reapply the sparsity pattern rules to paths in the working tree
export extern "git sparse-checkout reapply" [
    --[no-]cone  # Toggle cone-mode pattern interpretation
    --[no-]sparse-index  # Toggle sparse index format
]

# Disable sparse-checkout and restore the full working tree
export extern "git sparse-checkout disable" []

# Check whether sparsity rules match one or more paths
export extern "git sparse-checkout check-rules" [
    -z  # NUL-terminate input and output paths
    --[no-]cone  # Interpret --rules-file using cone mode
    --rules-file: path  # Test against rules from file instead of active
    --no-rules-file  # Use currently active sparse-checkout rules
]

# Remove files outside the sparse-checkout definition
export extern "git sparse-checkout clean" [
    --[no-]dry-run(-n)  # Preview files/directories that would be cleaned
    --[no-]force(-f)  # Execute removal of files outside sparse cone
    --[no-]verbose(-v)  # List every affected file, not just directories
]

# --- Maintenance and repository data --------------------------------------------------------------

# Run tasks to optimize Git repository data
export extern "git maintenance" []

# Run one or more maintenance tasks
@example "Run a specific maintenance task on the current repository" "git maintenance run --task <commit-graph_gc_incremental-repack_loose-objects_pack-refs_prefetch>"
export extern "git maintenance run" [
    --[no-]auto  # Run only tasks whose auto threshold is exceeded
    --[no-]detach  # Perform maintenance tasks in the background
    --schedule: string@[hourly daily weekly]  # Run tasks configured for schedule frequency
    --[no-]quiet  # Suppress progress and diagnostic output on stderr
    --task*: string@$GIT_MAINTENANCE_TASKS  # Specific maintenance task to run (repeatable)
]

# Start running maintenance on the current repository
export extern "git maintenance start" [
    --scheduler: string@[auto cron crontab systemd systemd-timer launchctl schtasks]  # OS scheduler backend to install
]

# Halt the background maintenance schedule
export extern "git maintenance stop" []

# Add the current repository to the maintenance.repo config
export extern "git maintenance register" [
    --config-file: path  # Write maintenance.repo into specific config file
    --no-config-file  # Use default global config file
]

# Remove the current repository from background maintenance
export extern "git maintenance unregister" [
    --config-file: path  # Remove maintenance.repo from specific config file
    --no-config-file  # Use default global config file
    --[no-]force(-f)  # Exit 0 even if repository was not registered
]

# Check whether maintenance needs to be run
export extern "git maintenance is-needed" [
    --[no-]auto  # Check auto-thresholds for repository state
    --task*: string@$GIT_MAINTENANCE_TASKS  # Specific task to check (repeatable)
]

# Cleanup unnecessary files and optimize the local repository
@example "Aggressively optimize, takes more time" "git gc --aggressive"
@example "Do not prune loose objects (prunes by default)" "git gc --no-prune"
@example "Suppress all output" "git gc --quiet"
@example "Display help" "git gc --help"
export extern "git gc" [
    --[no-]quiet(-q)  # Suppress all progress reporting
    --prune[=]: string  # Prune loose objects older than date (default 2.weeks.ago)
    --no-prune  # Do not prune any loose objects
    --[no-]cruft  # Pack unreachable objects into a cruft pack
    --max-cruft-size: git-size  # Max byte size of each new cruft pack
    --[no-]aggressive  # Aggressively re-compute deltas and window
    --[no-]auto  # Check whether housekeeping is needed first
    --[no-]detach  # Run garbage collection in the background
    --[no-]force  # Run even if another gc lockfile exists
    --[no-]keep-largest-pack  # Repack all packs except the largest one
    --expire-to: path  # Write pruned cruft objects to backup pack prefix
    --no-expire-to  # Clear --expire-to backup prefix
]

# Reuse recorded resolution of conflicted merges
export extern "git rerere" [
    --[no-]rerere-autoupdate  # Stage cleanly reused conflict resolutions in index
]

# Reset the metadata used by rerere
export extern "git rerere clear" []

# Reset the conflict resolutions which rerere has recorded
@example "Forget a file's recorded resolution" "git rerere forget <path_to_file>"
export extern "git rerere forget" [
    ...pathspec: path  # Paths whose recorded merge resolution to forget
]

# Display diffs for the current state of the resolution
export extern "git rerere diff" []

# Print paths with conflicts whose resolution rerere will record
export extern "git rerere status" []

# Print paths with conflicts that have not been autoresolved by rerere
export extern "git rerere remaining" []

# Prune records of conflicted merges that occurred a long time ago
export extern "git rerere gc" []

# Verifies the connectivity and validity of the objects in the database
@example "List all tags found" "git fsck --tags"
@example "List all root nodes found" "git fsck --root"
@example "Show all unreachable and dangling objects, ignore reflogs, and perform a full integrity check" "git fsck --dangling --no-reflogs --unreachable --full"
@example "Check connectivity only (skip object integrity verification)" "git fsck --connectivity-only"
export extern "git fsck(fsck-objects)" [
    ...object: git-rev  # Head objects to start traversal from
    --[no-]verbose(-v)  # Report every object inspected
    --[no-]unreachable  # Print objects that exist but are unreachable
    --[no-]dangling  # Print dangling objects (default)
    --[no-]tags  # Report annotated tag diagnostics
    --[no-]root  # Report root commit nodes
    --[no-]cache  # Treat index entries as reachable head nodes
    --[no-]reflogs  # Treat reflog entries as reachable head nodes
    --[no-]full  # Check alternate and packed object stores too
    --[no-]connectivity-only  # Verify only reachability graph of commits/trees/blobs
    --[no-]strict  # Enable strict object header format checks
    --[no-]lost-found  # Write dangling commits/blobs to .git/lost-found/
    --[no-]progress  # Report object check progress
    --[no-]name-objects  # Display rev-list path name of reachable objects
    --[no-]references  # Verify reference database consistency
]

# Prune all unreachable objects from the object database
@example "Simulate pruning, reporting what would be removed" "git prune -n"
@example "Prune unreachable objects and display what has been pruned to `stdout`" "git prune -v"
@example "Prune unreachable objects while showing progress" "git prune --progress"
export extern "git prune" [
    ...head: git-rev  # Extra object heads to preserve from pruning
    --[no-]dry-run(-n)  # Report what would be pruned without removing
    --expire: string  # Only prune loose objects older than time
    --no-expire  # Clear --expire cutoff
    --[no-]progress  # Show pruning progress meter
    --[no-]verbose(-v)  # Report all removed objects
    --[no-]exclude-promisor-objects  # Skip objects referenced by promisor packs
]

# Pack unpacked objects in a repository
@example "Remove redundant objects after packing" "git repack -d"
@example "Repack all objects into a single pack" "git repack -a"
@example "Limit the repack to local objects only" "git repack -l"
export extern "git repack" [
    -a  # Pack all objects into a single pack
    -A  # Like -a, loosening unreachable packed objects
    --[no-]cruft  # Pack unreachable objects into a separate cruft pack
    --cruft-expiration: string  # Expire cruft objects older than approxidate
    --no-cruft-expiration  # Keep all unreachable objects in cruft pack
    --combine-cruft-below-size: git-size  # Combine only cruft packs smaller than size
    --max-cruft-size: git-size  # Maximum size of each new cruft pack
    -d  # Delete redundant packs and run prune-packed
    -f  # Pass --no-reuse-delta to git-pack-objects
    -F  # Pass --no-reuse-object to git-pack-objects
    --name-hash-version: int  # Name-hash version grouping objects by path
    --no-name-hash-version  # Reset --name-hash-version
    --[no-]path-walk  # Pass --path-walk to git-pack-objects
    -n  # Do not run git-update-server-info after repack
    --[no-]quiet(-q)  # Suppress progress output
    --[no-]local(-l)  # Ignore borrowed objects from alternates
    --[no-]write-bitmap-index(-b)  # Write reachability bitmap index (.bitmap)
    --[no-]delta-islands(-i)  # Group delta chains by island refs
    --unpack-unreachable: string  # With -A, drop unreachable objects older than time
    --no-unpack-unreachable  # Loosen all unreachable objects with -A
    --[no-]keep-unreachable(-k)  # Append unreachable objects to main pack
    --window: int  # Delta search window size in objects
    --no-window  # Use default delta window size
    --window-memory: git-size  # Cap delta window memory per thread
    --no-window-memory  # Clear --window-memory cap
    --depth: int  # Maximum delta chain depth
    --no-depth  # Use default max delta depth
    --threads: int  # Number of delta compression threads
    --no-threads  # Auto-detect thread count
    --max-pack-size: git-size  # Split output packs at max byte size
    --filter: git-object-filter  # Omit objects matching filter spec
    --no-filter  # Disable object filtering
    --filter-to: path  # Store filtered-out objects in pack prefix
    --no-filter-to  # Clear --filter-to prefix
    --[no-]drop-filtered  # Delete filtered-out objects instead of keeping
    --[no-]pack-kept-objects  # Include objects from packs marked with .keep
    --keep-pack*: string  # Ignore named pack during repack (repeatable)
    --no-keep-pack  # Clear --keep-pack exclusions
    --geometric(-g): int  # Maintain pack size progression with factor N
    --no-geometric  # Disable geometric repack mode
    --write-midx[=]: string@[incremental]  # Write multi-pack-index (optionally incremental)
    -m  # Write multi-pack-index of resulting packs
    --no-write-midx  # Do not write multi-pack-index
    --expire-to: path  # Write pruned cruft objects to backup pack prefix
    --no-expire-to  # Clear --expire-to backup prefix
    --[no-]dry-run  # Preview objects that would be dropped
]

# Create, list, delete refs to replace objects
@at-most-one [--list --delete --edit --graft --convert-graft-file]
@example "Replace any commit with a different one, leaving other commits unchanged" "git replace <object> <replacement>"
@example "Delete existing replace refs for the given objects" "git replace -d <object>"
@example "Edit an object's content interactively" "git replace --edit <object>"
export extern "git replace" [
    object?: git-rev  # Object to replace (or glob pattern with -l)
    replacement?: git-rev  # Replacement object (or new parents with --graft)
    ...parents: git-rev  # Additional parent commits in --graft mode
    --list(-l)  # List existing replace refs matching pattern
    --delete(-d)  # Delete given replace refs
    --edit(-e)  # Interactively edit object content and create replacement
    --graft(-g)  # Replace commit with identical copy having new parents
    --convert-graft-file  # Convert legacy .git/info/grafts into replace refs
    --[no-]force(-f)  # Overwrite an existing replace ref
    --[no-]raw  # Edit raw object bytes instead of pretty format
    --format: string@[short medium long]  # Listing detail format for --list
    --no-format  # Use default short listing format
]

# Low-level access to refs
export extern "git refs" []

# Migrate ref store between different formats
export extern "git refs migrate" [
    --ref-storage-format: string@[files reftable]  # Target reference storage backend
    --ref-format: string@[files reftable]  # Target reference storage backend
    --dry-run  # Perform non-destructive test migration
    --[no-]reflog  # Migrate the reflogs too (the default), or drop them
]

# Verify reference database consistency
export extern "git refs verify" [
    --[no-]verbose  # Print detailed verification diagnostics
    --[no-]strict  # Treat warnings as verification errors
]

# Optimize references to improve repository performance
export extern "git refs optimize" [
    --[no-]all  # Optimize all references
    --[no-]prune  # Remove loose refs after packing
    --[no-]auto  # Optimize only when heuristic threshold requires
    --include*: string  # Ref pattern to include (repeatable)
    --no-include  # Clear --include patterns
    --exclude*: string  # Ref pattern to exclude (repeatable)
    --no-exclude  # Clear --exclude patterns
]

# List references in the repository
export extern "git refs list" [
    ...pattern: string@git-full-refs.ref  # Reference glob patterns to list
    --[no-]shell(-s)  # Quote format expansions for POSIX shell
    --[no-]perl(-p)  # Quote format expansions for Perl
    --[no-]python  # Quote format expansions for Python
    --[no-]tcl  # Quote format expansions for Tcl
    --[no-]omit-empty  # Suppress empty formatted output lines
    --count: int  # Stop after <n> matching references
    --no-count  # Clear --count limit
    --format: string  # Format string using %(atom) placeholders
    --no-format  # Reset --format
    --start-after: string  # Start after this ref name
    --no-start-after  # Clear --start-after
    --color[=]: string@[always never auto]  # Respect color placeholders
    --no-color  # Disable color output
    --exclude*: string  # Exclude refs matching pattern
    --no-exclude  # Clear --exclude patterns
    --sort*: git-sort-key  # Field key to sort on (prefix - for descending)
    --no-sort  # Reset sort order
    --points-at*: git-rev  # Only refs pointing at given object
    --no-points-at  # Clear --points-at filter
    --merged?*: git-rev  # Only refs reachable from commit (default HEAD)
    --no-merged?*: git-rev  # Only refs not reachable from commit
    --contains?*: string@git-commits.name  # Only refs containing commit (default HEAD)
    --no-contains?*: string@git-commits.name  # Only refs not containing commit
    --[no-]ignore-case  # Case-insensitive sorting and filtering
    --[no-]stdin  # Read reference patterns from stdin
    --[no-]include-root-refs  # Include HEAD and root pseudo-refs
]

# Check whether the given reference exists
export extern "git refs exists" [
    ref: string@git-full-refs.ref  # Fully qualified reference name
]

# Create a reference
export extern "git refs create" [
    ref: string  # New reference name (e.g. refs/heads/topic)
    new_value: git-rev  # Target object or symref:<target>
    --message: string  # Reflog reason for creating reference
    --[no-]deref  # Follow a symbolic ref (the default), or create the ref itself
    --create-reflog  # Force creation of reflog for reference
]

# Delete a reference
export extern "git refs delete" [
    ref: string@git-full-refs.ref  # Reference to delete
    old_value?: git-rev  # Expected current target value for CAS check
    --message: string  # Reflog reason for deletion
    --[no-]deref  # Follow a symbolic ref (the default), or delete the ref itself
]

# Update a reference
export extern "git refs update" [
    ref: string@git-full-refs.ref  # Reference to update
    new_value: git-rev  # New target value
    old_value?: git-rev  # Expected old value for CAS check
    --message: string  # Reflog reason for update
    --[no-]deref  # Follow a symbolic ref (the default), or update the ref itself
    --create-reflog  # Force creation of reflog entry
]

# Rename a reference
export extern "git refs rename" [
    old_ref: string@git-full-refs.ref  # Existing reference name
    new_ref: string  # New reference name
    --message: string  # Reflog reason for rename
]

# Retrieve information about the repository
export extern "git repo" []

# Retrieve metadata-related information about the repository
export extern "git repo info" [
    ...key: string@git-repo-keys.key  # Metadata keys to query (e.g. layout.bare)
    --format: string@[lines nul]  # Output record format
    -z  # NUL-delimit output records (synonym for --format=nul)
    --[no-]all  # Print all known metadata keys and values
    --[no-]keys  # List available metadata key names only
]

# Retrieve statistics about the repository structure
export extern "git repo structure" [
    --format: string@[table lines nul]  # Output display format
    -z  # NUL-delimit output records (synonym for --format=nul)
    --[no-]progress  # Show progress while scanning repository
]

# Download missing objects in a partial clone
export extern "git backfill" [
    range?: git-range  # Restrict backfill to commits in revision range
    --min-batch-size: int  # Minimum number of missing blobs per fetch batch
    --[no-]sparse  # Restrict downloads to active sparse-checkout paths
    --[no-]include-edges  # Include blobs from boundary commits of range
]

# Run Git hooks
export extern "git hook" []

# Run the hook with the given name
export extern "git hook run" [
    hook_name: string@$GIT_HOOKS.value  # Name of hook to execute
    --
    ...hook_arguments: string  # Positional arguments passed to hook
    --[no-]allow-unknown-hook-name  # Allow running non-standard hook names
    --[no-]ignore-missing  # Exit 0 silently if hook is not configured
    --to-stdin: path  # Feed contents of file to hook's stdin
    --no-to-stdin  # Clear --to-stdin file
    --jobs(-j): int  # Maximum hooks run in parallel (-1 for CPU count)
    --no-jobs  # Reset --jobs concurrency
]

# List the commands configured for the given hook
export extern "git hook list" [
    hook_name: string@$GIT_HOOKS.value  # Hook whose configured commands to list
    -z  # Terminate output records with NUL byte
    --[no-]show-scope  # Print config scope defining each hook entry
    --[no-]allow-unknown-hook-name  # Allow listing non-standard hook names
]

# Display help information about Git
@example "Display help about a specific Git subcommand" "git help <subcommand>"
@example "Display help about a specific Git subcommand in a web browser" "git help -w <subcommand>"
@example "Display a list of all available Git subcommands" "git help -a"
@example "List the available guides" "git help -g"
@example "List all possible configuration variables" "git help -c"
export extern "git help" [
    command?: string@git-help-topics.topic  # Command, alias, or concept guide
    --all(-a)  # List all available commands on stdout
    --[no-]external-commands  # Include external git-* commands in --all
    --[no-]aliases  # Include configured aliases in --all
    --[no-]man(-m)  # Display documentation as man page
    --[no-]web(-w)  # Display HTML documentation in web browser
    --[no-]info(-i)  # Display documentation in GNU Info reader
    --[no-]verbose(-v)  # Include one-line descriptions with --all
    --guides(-g)  # List Git concept guides
    --user-interfaces  # List user-facing file formats and interfaces
    --developer-interfaces  # List internal formats and protocol specs
    --config(-c)  # List all recognized configuration variable names
]

# Display version information about Git
export extern "git version" [
    --[no-]build-options  # Also print CPU, compiler, and library build info
]

# Collect information for user to file a bug report
@example "Create a new bug report file in the specified directory, creating it if it does not exist" "git bugreport -o <path_to_directory>"
@example "Create a new bug report file with the specified filename suffix in `strftime` format" "git bugreport -s <m_d_y>"
export extern "git bugreport" [
    --diagnose[=]: string@[none stats all]  # Also generate diagnostics zip archive
    --no-diagnose  # Do not create diagnostics archive
    --output-directory(-o): directory  # Directory to write bugreport file into
    --no-output-directory  # Write bugreport in current directory
    --suffix(-s): string  # strftime timestamp suffix for output filename
    --no-suffix  # Reset --suffix format
]

# Generate a zip archive of diagnostic information
export extern "git diagnose" [
    --output-directory(-o): directory  # Destination directory for diagnostics zip
    --no-output-directory  # Write archive in current directory
    --suffix(-s): string  # strftime timestamp suffix for zip filename
    --no-suffix  # Reset --suffix format
    --mode: string@[stats all]  # Scope of repository data included in zip
]

# Display data in columns
export extern "git column" [
    --command: string  # Command name used to look up column.<cmd> config
    --no-command  # Clear --command lookup
    --mode[=]: list<string@[always never auto column row plain dense nodense]>  # Column layout and color options
    --no-mode  # Clear --mode layout
    --raw-mode: int  # Raw bitmask encoding column layout mode
    --width: int  # Terminal line width for column wrapping
    --no-width  # Auto-detect terminal width
    --indent: string  # String prepended to start of each line
    --no-indent  # Clear left indentation
    --nl: string  # Line-ending string appended to each row
    --no-nl  # Use standard newline terminator
    --padding: int  # Number of spaces between adjacent columns
    --no-padding  # Use default single-space padding
]

# Move to interesting places (diff hunks, conflicts, grep matches) in the editor
export extern "git jump" [
    mode: string@[diff merge grep ws]  # Target locations to populate quickfix list
    ...options: string  # Arguments forwarded to git diff / grep / ls-files
    --stdout  # Print quickfix locations to stdout instead of opening editor
]

# --- Patches, email, bundles and archives ---------------------------------------------------------

# Apply a series of patches from a mailbox
@at-most-one [--continue --skip --abort --quit --show-current-patch --retry --allow-empty]
@example "Apply and commit changes following a local patch file" "git am <path_to_file_patch>"
@example "Abort the process of applying a patch file" "git am --abort"
@example "Apply as much of a patch file as possible, saving failed hunks to reject files" "git am --reject <path_to_file_patch>"
export extern "git am" [
    ...mbox: path  # Mailbox files or Maildirs (default: stdin)
    --[no-]interactive(-i)  # Confirm and edit each patch interactively
    --no-verify(-n)  # Bypass pre-applypatch and applypatch-msg hooks
    --verify  # Run applypatch hooks
    --[no-]3way(-3)  # Fall back to three-way merge when patch fails
    --[no-]quiet(-q)  # Print only error messages
    --[no-]signoff(-s)  # Add Signed-off-by trailer to created commits
    --[no-]utf8(-u)  # Re-encode commit info to UTF-8 (default)
    --[no-]keep(-k)  # Pass -k to git-mailinfo (preserve [PATCH] tags)
    --[no-]keep-non-patch  # Pass -b to git-mailinfo (keep non-[PATCH] brackets)
    --[no-]message-id(-m)  # Append Message-Id trailer to commit message
    --[no-]keep-cr  # Preserve CR at end of lines during mailsplit
    --[no-]scissors(-c)  # Remove everything above scissors cut line
    --quoted-cr: string@[nowarn warn strip]  # Handling of CR in quoted base64/QP email bodies
    --whitespace: string@$GIT_WHITESPACE  # Whitespace error handling forwarded to git-apply
    --no-whitespace  # Reset --whitespace policy
    --[no-]ignore-space-change  # Ignore whitespace changes in context lines
    --[no-]ignore-whitespace  # Ignore all whitespace differences in context
    --directory: directory  # Prepend root directory to all patch paths
    --no-directory  # Clear --directory prefix
    --exclude*: path  # Skip changes to files matching path pattern
    --no-exclude  # Clear --exclude patterns
    --include*: path  # Apply changes only to files matching pattern
    --no-include  # Clear --include patterns
    -C: int  # Require at least <n> matching context lines
    -p: int  # Strip <n> leading path components
    --patch-format: string@[mbox mboxrd stgit stgit-series hg]  # Mailbox or patch series format
    --no-patch-format  # Auto-detect patch format
    --[no-]reject  # Leave rejected hunks in *.rej files
    --resolvemsg: string  # Custom recovery hint printed on patch conflict
    --no-resolvemsg  # Use default conflict recovery message
    --continue(--resolved -r)  # Commit resolved conflict and resume patch series
    --skip  # Skip current failed patch and continue
    --abort  # Abort am session and restore original branch
    --quit  # Drop am state while leaving HEAD as-is
    --show-current-patch[=]: string@[diff raw]  # Print current failed patch (full email or diff)
    --retry  # Re-attempt applying the current patch
    --allow-empty  # Record current empty patch as empty commit
    --empty: string@[stop drop keep]  # Automatic policy when encountering empty patches
    --[no-]committer-date-is-author-date  # Set committer timestamp equal to author timestamp
    --[no-]ignore-date  # Set author timestamp equal to current time
    --[no-]rerere-autoupdate  # Stage reused rerere conflict resolutions
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign commits with optional key ID
    --no-gpg-sign  # Do not sign created commits
]

# Apply a patch to files and/or to the index
@at-most-one [--ours --theirs --union]
@example "Print messages about the patched files" "git apply -v <path_to_file>"
@example "Apply and add the patched files to the index" "git apply --index <path_to_file>"
@example "Output diffstat for the input and apply the patch" "git apply --stat --apply <path_to_file>"
@example "Apply the patch in reverse" "git apply -R <path_to_file>"
@example "Store the patch result in the index without modifying the working tree" "git apply --cached <path_to_file>"
export extern "git apply" [
    ...patch: path  # Patch files to read (default: standard input)
    --exclude*: path  # Skip changes touching paths matching pattern
    --no-exclude  # Clear --exclude patterns
    --include*: path  # Apply only changes touching matching paths
    --no-include  # Clear --include patterns
    -p: int  # Strip <n> leading path components (default 1)
    -C: int  # Require at least <n> lines of matching context
    --no-add  # Ignore file additions in patch
    --add  # Apply file additions in patch
    --[no-]stat  # Output diffstat for patch without applying
    --[no-]numstat  # Output machine-readable line counts without applying
    --[no-]summary  # Output condensed creation/rename/mode summary
    --[no-]check  # Verify whether patch applies cleanly without applying
    --[no-]apply  # Apply patch even when --stat/--summary/--check given
    --[no-]index  # Apply to both index and working tree (must match)
    --[no-]cached  # Apply patch only to index without touching worktree
    --[no-]intent-to-add(-N)  # Mark newly created files intent-to-add in index
    --[no-]3way(-3)  # Fall back to three-way merge using blob hashes
    --ours  # Resolve conflicts in favor of our side (requires --3way)
    --theirs  # Resolve conflicts in favor of their side (requires --3way)
    --union  # Resolve conflicts by concatenating both sides
    --build-fake-ancestor: path  # Build temporary ancestor index file from patch headers
    --no-build-fake-ancestor  # Clear --build-fake-ancestor
    --[no-]reverse(-R)  # Apply patch in reverse
    --[no-]reject  # Apply clean hunks and write failures to *.rej
    -z  # NUL-delimit paths in --numstat output
    --[no-]unidiff-zero  # Allow unified diffs generated with zero context
    --[no-]inaccurate-eof  # Work around missing newline-at-EOF markers
    --[no-]recount  # Recalculate hunk line counts instead of trusting @@
    --[no-]allow-overlap  # Allow applying overlapping hunks
    --[no-]allow-empty  # Exit 0 instead of failing on empty input patch
    --[no-]unsafe-paths  # Allow patches modifying paths outside working area
    --whitespace: string@$GIT_WHITESPACE  # Policy for trailing/indent whitespace errors
    --no-whitespace  # Reset --whitespace policy
    --[no-]ignore-space-change  # Ignore whitespace amount differences in context
    --[no-]ignore-whitespace  # Ignore all whitespace differences in context
    --directory: directory  # Prepend subdirectory prefix to all filenames
    --no-directory  # Clear --directory prefix
    --[no-]verbose(-v)  # Report every file and hunk inspected
    --[no-]quiet(-q)  # Suppress all non-error messages
]

# Prepare patches for e-mail submission
@example "Create an auto-named `.patch` file for all the unpushed commits" "git format-patch <origin>"
@example "Write a `.patch` file for all the commits between 2 revisions to `stdout`" "git format-patch <revision_1>..<revision_2>"
@example "Write a `.patch` file for the `n` latest commits" "git format-patch -<n>"
export extern "git format-patch" [
    ...revision: git-range  # Revision range or base commit (<since>..HEAD)
    (
        --numbered(-n)  # Always use [PATCH n/m] subject numbering
        | --no-numbered(-N)  # Use [PATCH] without n/m even for series
    )*
    --[no-]signoff(-s)  # Add Signed-off-by trailer to patches
    --[no-]stdout  # Stream all patches as mbox to stdout
    --[no-]cover-letter  # Generate 0000-cover-letter.patch summary
    --commit-list-format: string  # Log format for cover letter commit list
    --no-commit-list-format  # Use shortlog in cover letter
    --[no-]numbered-files  # Name output files 1, 2, ... without slug
    --suffix: string  # Filename extension instead of .patch
    --no-suffix  # Reset --suffix
    --start-number: int  # Start patch numbering at <n> instead of 1
    --no-start-number  # Start patch numbering at 1
    --reroll-count(-v): int  # Mark series as [PATCH v<n>]
    --no-reroll-count  # Clear reroll version number
    --filename-max-length: int  # Truncate generated patch filenames to <n> chars
    --no-filename-max-length  # Reset filename max length
    --rfc[=]: string  # Prepend RFC (or custom tag) inside [RFC PATCH]
    --no-rfc  # Clear --rfc prefix
    --cover-from-description: string@[message subject auto none default]  # Populate cover letter from branch description
    --no-cover-from-description  # Reset --cover-from-description
    --description-file: path  # Read cover letter description from file
    --no-description-file  # Clear --description-file
    --subject-prefix: string  # Custom bracket prefix instead of PATCH
    --output-directory(-o): directory  # Directory to write generated patch files
    --keep-subject(-k)  # Do not strip or add [PATCH] to commit subjects
    --[no-]binary  # Emit binary diffs (default enabled)
    --[no-]zero-commit  # Write all-zero hash on mbox From separator line
    --[no-]ignore-if-in-upstream  # Skip patches already patch-equivalent upstream
    --no-stat(-p)  # Omit diffstat summary above patch diff
    --add-header*: string  # Add custom MIME/email header line (repeatable)
    --no-add-header  # Clear --add-header lines
    --to*: string  # Add To: recipient header (repeatable)
    --no-to  # Clear --to recipients
    --cc*: string  # Add Cc: recipient header (repeatable)
    --no-cc  # Clear --cc recipients
    --from[=]: string@git-authors.author  # Set email From: header (default committer)
    --no-from  # Use author identity in From: header
    --in-reply-to: string  # Set In-Reply-To and References to Message-ID
    --no-in-reply-to  # Clear --in-reply-to
    --attach[=]: string  # Emit multipart MIME attachment instead of inline
    --no-attach  # Emit plain non-MIME patch
    --inline[=]: string  # Emit multipart MIME inline patch
    --thread[=]: string@[shallow deep]  # Add Message-ID and threading headers
    --no-thread  # Disable message threading headers
    --signature: string  # Custom email signature footer ("" to omit)
    --no-signature  # Omit email signature footer
    --signature-file: path  # Read email signature footer from file
    --no-signature-file  # Clear --signature-file
    --base: git-rev  # Record base-commit prerequisite info in footer
    --no-base  # Omit base-commit info
    --[no-]quiet(-q)  # Suppress printing generated patch filenames
    --[no-]progress  # Show progress meter while formatting
    --interdiff: git-rev  # Include interdiff against prior tip in cover
    --no-interdiff  # Clear --interdiff
    --range-diff: git-range  # Include range-diff against prior series
    --no-range-diff  # Clear --range-diff
    --range-diff-notes[=]: string@git-notes-refs.ref  # Notes ref behavior for --range-diff
    --no-range-diff-notes  # Suppress notes in --range-diff
    --creation-factor: int  # Creation weight percentage for --range-diff
    --no-creation-factor  # Use default creation factor
    --[no-]force-in-body-from  # Always include in-body From: line
    ...git-patch-stat-opts
    ...git-diff-opts
    ...git-diff-quiet-opts
    ...git-log-limit-opts
    ...git-rev-walk-opts
    --format=: git-pretty  # Commit message format
]

# Send a collection of patches as emails
@example "Send the last commit in the current branch interactively" "git send-email -1"
@example "Send a given commit" "git send-email -1 <commit>"
@example "Send multiple (e.g. 10) commits in the current branch" "git send-email <-10>"
@example "Send an introductory email message for the patch series" "git send-email -<number_of_commits> --compose"
@example "Review and edit the email message for each patch you're about to send" "git send-email -<number_of_commits> --annotate"
export extern "git send-email" [
    ...file: path  # Patch files, directories, or format-patch rev list
    --from: string@git-authors.author  # Sender email address for From: header
    --to*: string  # Primary To: recipient address (repeatable)
    --no-to  # Clear --to recipients
    --cc*: string  # Carbon-copy Cc: address (repeatable)
    --no-cc  # Clear --cc recipients
    --bcc*: string  # Blind carbon-copy Bcc: address (repeatable)
    --no-bcc  # Clear --bcc recipients
    --subject: string  # Initial email Subject: for --compose
    --reply-to: string  # Reply-To: address header
    --in-reply-to: string  # Message-ID for first email's In-Reply-To:
    --[no-]outlook-id-fix  # Fetch server-assigned Message-ID from Exchange/Outlook
    --[no-]xmailer  # Include X-Mailer: git-send-email header
    --[no-]annotate  # Open patches in editor for review before sending
    --compose  # Open editor to write introductory cover email
    --compose-encoding: string  # Character encoding of --compose message
    --8bit-encoding: string  # Fallback charset for undeclared 8-bit bodies
    --transfer-encoding: string@["7bit" "8bit" quoted-printable base64 auto]  # MIME Content-Transfer-Encoding
    --[no-]mailmap  # Map recipient addresses through .mailmap
    --envelope-sender: string  # Envelope sender address (or 'auto')
    --sendmail-cmd: string  # Shell command used to send messages
    --smtp-server: string  # SMTP hostname/IP or absolute path to sendmail
    --smtp-server-option*: string  # Extra argument passed to sendmail binary
    --smtp-server-port: int  # Outgoing SMTP TCP port
    --smtp-user: string  # Username for SMTP authentication
    --smtp-pass[=]: string  # Password for SMTP authentication
    --smtp-encryption: string@[ssl tls none]  # Transport encryption mode (tls=STARTTLS, ssl=SMTPS)
    --smtp-ssl  # Deprecated alias for --smtp-encryption=ssl
    --smtp-ssl-cert-path: path  # CA bundle file or directory ("" disables verify)
    --smtp-ssl-client-cert: path  # Client TLS certificate file
    --smtp-ssl-client-key: path  # Client TLS private key file
    --smtp-domain: string  # Domain sent in SMTP EHLO/HELO greeting
    --smtp-auth: string  # Allowed SASL mechanisms (e.g. PLAIN LOGIN) or none
    --no-smtp-auth  # Disable SMTP authentication
    --smtp-debug: int@[0 1]  # Enable verbose Net::SMTP protocol trace
    --imap-sent-folder: string  # Copy sent messages into IMAP folder
    --[no-]use-imap-only  # Save to --imap-sent-folder without sending via SMTP
    --batch-size: int  # Reconnect after sending <n> emails per session
    --relogin-delay: int  # Seconds to pause between SMTP batch reconnections
    --identity: string  # Configuration subsection sendemail.<identity>
    --to-cmd: string  # Command invoked per patch to generate To: list
    --cc-cmd: string  # Command invoked per patch to generate Cc: list
    --header-cmd: string  # Command invoked per patch to emit extra headers
    --no-header-cmd  # Disable configured sendemail.headerCmd
    --suppress-cc*: string@[author self cc bodycc sob cccmd body misc-by all]  # Categories of auto-CC recipients to omit
    --[no-]cc-cover  # Copy cover-letter Cc: addresses onto all patches
    --[no-]to-cover  # Copy cover-letter To: addresses onto all patches
    --[no-]signed-off-by-cc  # Auto-CC trailers like Signed-off-by:
    --[no-]suppress-from  # Omit sender from auto-generated Cc: list
    --[no-]chain-reply-to  # Reply each patch to previous patch instead of cover
    --[no-]thread  # Thread patch series with In-Reply-To headers
    --confirm: string@[always never auto cc compose]  # Prompt before sending emails
    --quiet  # Print compact one-line status per message
    --dry-run  # Perform checks and print recipients without sending
    --[no-]validate  # Run sendemail-validate hook and line-length checks
    --[no-]format-patch  # Treat non-file arguments as git format-patch revs
    --force  # Send even when safety checks warn
    --dump-aliases  # Print configured email aliases and exit
    --translate-aliases  # Expand alias names read from stdin to addresses
]

# Send a collection of patches from stdin to an IMAP folder
export extern "git imap-send" [
    --[no-]verbose(-v)  # Report detailed IMAP communication status
    --[no-]quiet(-q)  # Suppress informational output
    --folder(-f): string  # Target IMAP mailbox folder (e.g. [Gmail]/Drafts)
    --[no-]curl  # Use libcurl IMAP transport instead of OpenSSL tunnel
    --[no-]draft  # Set IMAP \Draft message flag on uploaded patches
    --list  # Run IMAP LIST and print available folders
]

# Generates a summary of pending changes
@example "Produce a request summarizing the changes between the v1.1 release and a specified branch" "git request-pull <v1_1> <https_example_com_project> <branch_name>"
@example "Produce a request summarizing the changes between the v0.1 release and a local branch that was pushed to the remote under a different name" "git request-pull <v0_1> <https_example_com_project> <local_branch>:<remote_branch>"
export extern "git request-pull" [
    start: git-rev  # Upstream commit where topic changes start
    url: string  # Public repository URL to pull from
    end?: git-rev  # Local tip commit or refspec (default: HEAD)
    -p  # Append full unified patch text to summary
]

# Applies a quilt patchset onto the current branch
export extern "git quiltimport" [
    --dry-run(-n)  # Check patches and warn on missing authors only
    --author: string@git-authors.author  # Fallback author Name <email> when missing
    --patches: directory  # Directory containing quilt patches and series
    --series: path  # Series file ordering patches to apply
    --keep-non-patch  # Keep non-[PATCH] bracket prefixes in subjects
]

# Move objects and refs by archive
export extern "git bundle" []

# Create a bundle file
@example "Create a bundle file that contains all objects and references of a specific branch" "git bundle create <path_to_file_bundle> <branch_name>"
@example "Create a bundle file of all branches" "git bundle create <path_to_file_bundle> --all"
@example "Create a bundle file of the last 5 commits of the current branch" "git bundle create <path_to_file_bundle> -5 <HEAD>"
@example "Create a bundle file of the latest 7 days" "git bundle create <path_to_file_bundle> --since 7.days <HEAD>"
export extern "git bundle create" [
    file: path  # Output bundle filename (- for stdout)
    ...rev: git-range  # Refs and revision ranges to package (or --all)
    --[no-]quiet(-q)  # Suppress progress meter
    --[no-]progress  # Show pack generation progress meter
    --all-progress  # Show progress during object write phase
    --all-progress-implied  # Imply --all-progress whenever progress is active
    --version: int@[2 3]  # Bundle file format version (3 required for SHA-256)
    --no-version  # Use default bundle format version
    --all  # Package all refs in refs/ and HEAD
]

# Check that a bundle file is valid and will apply cleanly
@example "Verify that a bundle file is valid and can be applied to the current repository" "git bundle verify <path_to_file_bundle>"
export extern "git bundle verify" [
    file: path  # Bundle file to validate (- for stdin)
    --[no-]quiet(-q)  # Do not print contained heads and prerequisites
]

# List the references defined in the bundle
export extern "git bundle list-heads" [
    file: path  # Bundle file to inspect (- for stdin)
    ...refname: string  # Filter output to specific ref names
]

# Store the objects in the bundle in the repository
@example "Print to `stdout` the list of references contained in a bundle" "git bundle unbundle <path_to_file_bundle>"
export extern "git bundle unbundle" [
    file: path  # Bundle file to unpack (- for stdin)
    ...refname: string  # Print only matching heads after unpacking
    --[no-]progress  # Show object unpacking progress meter
]

# Create an archive of files from a named tree
@example "Create a `.tar` archive from the contents of the current `HEAD` and print it to `stdout`" "git archive -v HEAD"
@example "Use the Zip format and report progress verbosely" "git archive -v --format zip HEAD"
@example "Output the Zip archive to a specific file" "git archive -v -o <path_to_file_zip> HEAD"
@example "Create a `.tar` archive from the contents of the latest commit of a specific branch" "git archive -o <path_to_file_tar> <branch_name>"
@example "Use the contents of a specific directory" "git archive -o <path_to_file_tar> HEAD:<path_to_directory>"
@example "Prepend a path to each file to archive it inside a specific directory" "git archive -o <path_to_file_tar> --prefix <path_to_prepend>/ HEAD"
export extern "git archive" [
    tree_ish?: git-rev  # Tree or commit to archive (omit with --list)
    ...path: path  # Restrict archive to matching subdirectories/files
    --format: string@[tar tgz tar.gz zip]  # Output archive container format
    --no-format  # Infer format from -o filename (default tar)
    --list(-l)  # List all supported archive formats and exit
    --[no-]verbose(-v)  # Report each archived file on stderr
    --prefix: string  # Prepend prefix (typically dir/) to archived paths
    --no-prefix  # Clear --prefix
    --output(-o): path  # Write archive to file instead of stdout
    --no-output  # Write archive to stdout
    --add-file*: path  # Include untracked filesystem file in archive
    --no-add-file  # Clear --add-file entries
    --add-virtual-file*: [path: string ":" content: text]  # Synthesize archive member from <path>:<content>
    --no-add-virtual-file  # Clear --add-virtual-file entries
    --[no-]worktree-attributes  # Read export-ignore/subst from worktree .gitattributes
    --mtime: string  # Override modification timestamp of archive entries
    --remote: string@git-remote-list.remote  # Request archive from remote repository
    --no-remote  # Clear --remote
    --exec: string  # Path to remote git-upload-archive binary
    --no-exec  # Clear --exec
    -0  # Store uncompressed (zip/gz level 0)
    -1  # Fastest compression level (1)
    -2  # Compression level 2
    -3  # Compression level 3
    -4  # Compression level 4
    -5  # Compression level 5
    -6  # Default compression level (6)
    -7  # Compression level 7
    -8  # Compression level 8
    -9  # Maximum compression level (9)
]

# --- Other version control systems, and the graphical tools ---------------------------------------

# Import from and submit to Perforce repositories
@global [--git-dir]
export extern "git p4" [
    --git-dir: directory  # Override .git directory path
    --verbose(-v)  # Produce verbose Perforce diagnostic output
]

# Clone a Perforce depot into a new Git repository
@example "Clone a Perforce depot into a new Git repository" "git p4 clone <path_to_p4_depot>"
@example "Clone the full Perforce history instead of only the latest changelist" "git p4 clone <path_to_p4_depot>@all"
export extern "git p4 clone" [
    ...depot_path: string  # Perforce //depot/path[@revRange] specs
    --branch: string  # Target ref name under refs/remotes/p4/
    --detect-branches  # Automatically map Perforce branch views
    --changesfile: path  # Import exact changelist numbers from file
    --silent  # Do not print progress information
    --detect-labels  # Query p4 labels and import as Git tags
    --import-labels  # Import p4 labels into Git tags
    --import-local  # Import into refs/heads/p4/ instead of remotes
    --max-changes: int  # Limit number of changelists imported
    --changes-block-size: int  # Block size when querying p4 changes
    --keep-path  # Keep full Perforce depot directory hierarchy
    --use-client-spec  # Filter depot files through active p4 client view
    --destination: directory  # Target directory for cloned Git repository
    --bare  # Perform bare clone without working tree
    --verbose(-v)  # Verbose sync diagnostics
]

# Fetch new Perforce changes into refs/remotes/p4
@example "Sync changes from Perforce into the current Git repository" "git p4 sync <path_to_p4_depot>"
export extern "git p4 sync" [
    ...depot_path: string  # Optional Perforce //depot/path[@revRange]
    --branch: string  # Target ref name under refs/remotes/p4/
    --detect-branches  # Automatically map Perforce branch views
    --changesfile: path  # Import exact changelist numbers from file
    --silent  # Suppress progress reporting
    --detect-labels  # Query p4 labels and create Git tags
    --import-labels  # Import p4 labels into Git tags
    --import-local  # Store p4 refs under refs/heads/p4/
    --max-changes: int  # Maximum changelists imported in one run
    --changes-block-size: int  # Changelist batch size per p4 query
    --keep-path  # Preserve full depot path prefixes
    --use-client-spec  # Filter depot files through p4 client spec
    --verbose(-v)  # Verbose sync diagnostics
]

# Sync from Perforce and rebase the current branch onto it
export extern "git p4 rebase" [
    --import-labels  # Also import new Perforce labels as Git tags
    --verbose(-v)  # Verbose sync and rebase output
]

# Submit commits back to Perforce
export extern "git p4 submit" [
    branch?: string@git-refs.name(kind: branch)  # Branch to submit (default: current HEAD)
    --origin: git-rev  # Upstream base commit since which commits are submitted
    -M  # Detect file renames when generating p4 actions
    --preserve-user  # Re-author p4 changelists as original Git author
    --export-labels  # Export Git tags as Perforce labels
    --dry-run(-n)  # Display p4 commands that would be run
    --prepare-p4-only  # Apply changes to p4 workspace without submitting
    --shelve  # Shelve commits in Perforce instead of submitting
    --update-shelve*: int  # Replace existing shelved changelist number
    --conflict: string@[ask skip quit]  # Action when p4 apply encounters conflicts
    --branch: string@git-refs.name(kind: branch)  # Update named branch after submission
    --commit: git-range  # Submit single commit or commit range
    --disable-rebase  # Skip post-submit rebase onto updated p4 tip
    --disable-p4sync  # Skip post-submit p4 sync
    --verbose(-v)  # Verbose submission output
]

# Show the Perforce branches git p4 detects
export extern "git p4 branches" [
    --verbose(-v)  # Verbose p4 branch inspection
]

# Unshelve a Perforce changelist into refs/remotes/p4-unshelved
export extern "git p4 unshelve" [
    changelist: int  # Perforce shelved changelist number
    --origin: git-rev  # Base commit to apply shelved changes onto
    --verbose(-v)  # Verbose unshelve diagnostics
]

# Bidirectional operation between a Subversion repository and Git
@example "Commit back to the SVN repository" "git svn commit"
export extern "git svn" [
    --version  # Print git-svn version information
    --help(-h)  # Show git-svn help
]

# Initialize a repository with git-svn metadata
export extern "git svn init" [
    url: string  # Subversion repository URL
    directory?: directory  # Local target directory
    --trunk(-T): string  # Subversion trunk subdirectory or URL
    --tags(-t)*: string  # Subversion tags subdirectory (repeatable)
    --branches(-b)*: string  # Subversion branches subdirectory (repeatable)
    --stdlayout(-s)  # Use standard trunk/branches/tags SVN layout
    --no-metadata  # Omit git-svn-id lines from commit messages
    --use-svm-props  # Read SVN::Mirror svm:* UUID/source properties
    --use-svnsync-props  # Read svnsync:* source properties
    --rewrite-root: string  # Canonical root URL stored in metadata
    --rewrite-uuid: string  # Override Subversion repository UUID
    --username: string  # SVN authentication username
    --prefix: string  # Prefix under refs/remotes/ (e.g. origin/)
    --ignore-paths: string  # Perl regex of SVN paths to skip
    --include-paths: string  # Perl regex of SVN paths to include
    --no-minimize-url  # Track exact URL without ascending to parent
]

# Fetch revisions from the Subversion remote
export extern "git svn fetch" [
    remote?: string  # git-svn remote name (default: svn)
    --revision(-r): string  # SVN revision number or <start>:<end> range
    --localtime  # Convert SVN commit timestamps to local timezone
    --parent  # Fetch only from SVN parent of current HEAD
    --authors-file(-A): path  # Map SVN usernames via authors file
    --authors-prog: path  # Executable mapping unmapped SVN usernames
    --quiet(-q)  # Suppress revision fetch progress
    --use-log-author  # Extract Git author from Signed-off-by/From lines
    --add-author-from  # Append From: trailer when committing to SVN
    --ignore-paths: string  # Perl regex of SVN paths to skip
    --include-paths: string  # Perl regex of SVN paths to include
    --log-window-size: int  # Revisions requested per SVN log batch
]

# Initialize a repository and fetch from Subversion
@example "Clone an SVN repository" "git svn clone <https_example_com_subversion_repo> <path_to_local_directory>"
@example "Clone an SVN repository starting at a given revision number" "git svn clone -r <1234>:HEAD <https_svn_example_net_subversion_repo> <path_to_local_directory>"
export extern "git svn clone" [
    url: string  # Subversion repository URL
    directory?: directory  # Local target directory
    --trunk(-T): string  # Subversion trunk subdirectory or URL
    --tags(-t)*: string  # Subversion tags subdirectory (repeatable)
    --branches(-b)*: string  # Subversion branches subdirectory (repeatable)
    --stdlayout(-s)  # Use standard trunk/branches/tags SVN layout
    --revision(-r): string  # Revision range (e.g. 100:HEAD or BASE:HEAD)
    --no-metadata  # Omit git-svn-id lines from imported commits
    --use-svm-props  # Use SVN::Mirror properties for remapping
    --use-svnsync-props  # Use svnsync properties for remapping
    --rewrite-root: string  # Canonical root URL in git-svn-id
    --rewrite-uuid: string  # Override Subversion repository UUID
    --username: string  # SVN authentication username
    --prefix: string  # Prefix under refs/remotes/
    --authors-file(-A): path  # Map SVN usernames via authors file
    --authors-prog: path  # Program mapping unmapped SVN usernames
    --quiet(-q)  # Suppress progress output
    --preserve-empty-dirs  # Keep placeholder files in empty SVN dirs
    --placeholder-filename: string  # Filename used for --preserve-empty-dirs
    --shared[=]: string@[false true umask group all world everybody]  # Multi-user permissions on initialized repo
    --template: directory  # Template directory for git-init
]

# Fetch from Subversion and rebase the current work onto it
export extern "git svn rebase" [
    --local(-l)  # Do not fetch remotely; rebase onto last fetched rev
    --merge(-m)  # Use merge-based rebase strategy
    --strategy(-s): string@$GIT_MERGE_STRATEGIES  # Merge strategy for rebase
    --preserve-merges(-p)  # Preserve merge commits during rebase
    --dry-run(-n)  # Show commits that would be rebased
    --all  # Fetch all configured SVN remotes before rebasing
    --authors-file(-A): path  # Map SVN usernames via authors file
    --fetch-all  # Fetch from all git-svn remotes
]

# Commit each change of the current branch to Subversion
export extern "git svn dcommit" [
    branch?: string@git-refs.name  # Git branch or commit to dcommit (default HEAD)
    --rmdir  # Remove SVN directories left empty by file deletions
    --edit(-e)  # Edit commit log message before sending to SVN
    --find-copies-harder  # Inspect all files for copy detection
    -l<num>: int  # Copy/rename target threshold passed to git-diff-tree
    --dry-run(-n)  # Show diffs that would be committed to SVN
    --no-rebase  # Do not fetch and rebase after committing
    --commit-url: string  # Commit directly to specific SVN branch URL
    --mergeinfo: string  # Set svn:mergeinfo property during commit
    --interactive  # Ask confirmation before committing each patch
    --quiet(-q)  # Reduce dcommit output verbosity
    --username: string  # SVN authentication username
]

# Create a branch in the Subversion repository
export extern "git svn branch" [
    branch_name: string  # New branch name in Subversion
    --message(-m): string  # SVN commit log message
    --tag(-t)  # Create an SVN tag instead of branch
    --destination(-d): string  # Target branches directory URL/path
    --username: string  # SVN authentication username
    --commit-url: string  # Explicit SVN destination URL
    --parents  # Create intermediate parent directories (svn mkdir --parents)
    --dry-run(-n)  # Show svn copy URL without executing
]

# Create a tag in the Subversion repository
export extern "git svn tag" [
    tag_name: string  # New tag name in Subversion
    --message(-m): string  # SVN commit log message
    --destination(-d): string  # Target tags directory URL/path
    --username: string  # SVN authentication username
    --commit-url: string  # Explicit SVN destination URL
    --parents  # Create intermediate parent directories
    --dry-run(-n)  # Show svn copy URL without executing
]

# Show the history as svn log does
export extern "git svn log" [
    ...path: path  # Restrict log to matching paths
    --revision(-r): string  # SVN revision or N:M range
    --verbose(-v)  # List modified paths per revision like svn log -v
    --limit: int  # Maximum number of log entries
    --incremental  # Omit trailing dashed separator line
    --show-commit  # Also display corresponding Git commit hash
    --oneline  # Compact single-line per revision output
]

# Show what revision and author last modified each line, by Subversion revision
export extern "git svn blame" [
    file: path  # Tracked file to annotate
    --git-format  # Format output like git-blame with SVN rev numbers
]

# Map a Subversion revision to a commit, or a commit to a revision
export extern "git svn find-rev" [
    rev: string  # SVN revision (r1234) or Git commit hash
    branch?: string@git-refs.name  # Optional SVN tracking branch to search
    --before(-B)  # Find most recent SVN revision at or before commit
    --after(-A)  # Find earliest SVN revision at or after commit
]

# Show information about a file or directory, as svn info does
export extern "git svn info" [
    path?: path  # File or directory to query
    --url  # Print only the Subversion URL value
]

# Undo what git svn fetch did, back to a revision
export extern "git svn reset" [
    --revision(-r): string  # Target SVN revision (e.g. r123 or 123)
    --parent(-p)  # Reset to nearest fetched parent revision
]

# Compress the git-svn logs and remove unused indexes
export extern "git svn gc" []

# Salvage your data out of another SCM people love to hate
export extern "git cvsimport" [
    cvs_module?: string  # CVS module name to import
    -v  # Verbose import diagnostics
    -d: string  # CVSROOT specification overriding $CVSROOT
    -C: directory  # Target Git repository directory
    -r: string  # Remote namespace under refs/remotes/<r>/
    -o: string  # Branch name used for imported CVS HEAD
    -i  # Import-only: do not check out files after import
    -k  # Strip CVS RCS keyword expansions ($Id$, etc.)
    -u  # Convert underscores in CVS tag/branch names to dots
    -s: string  # Substitute '/' in CVS branch names with string
    -p: string  # Comma-separated options passed to cvsps
    -z: int  # Timestamp fuzz factor in seconds for cvsps
    -P: path  # Read pre-generated cvsps output from file
    -m  # Attempt merge detection from commit log heuristics
    -M: string  # Custom regex for commit-message merge detection
    -S: string  # Regex of file paths to skip during import
    -a  # Import all commits including very recent ones
    -L: int  # Limit maximum number of CVS commits imported
    -A: path  # Author conversion mapping file (user=Name <email>)
    -R  # Write cvs-revisions mapping file inside .git/
    -h  # Print usage summary
]

# Export a single commit to a CVS checkout
@example "Merge a specific patch into CVS" "git cvsexportcommit -v -c -w <path_to_project_cvs_checkout> <commit_sha1>"
export extern "git cvsexportcommit" [
    parent_or_commit: string@git-commits.name  # Commit to export (or parent commit if 2 args)
    commit?: string@git-commits.name  # Commit to export when parent commit is given
    -c  # Automatically run cvs commit without manual step
    -p  # Be pedantic when applying patches
    -a  # Include authorship date/author lines in CVS log
    -d: string  # Override CVSROOT setting
    -f  # Force apply even if CVS files are not up to date
    -P  # Force exporting even if parent is not immediate ancestor
    -m: string  # Prepend message prefix to commit log
    -u  # Run cvs update on affected files before exporting
    -k  # Reverse CVS keyword expansion before applying
    -w: directory  # Path to target CVS working directory checkout
    -W  # Reset CVS working copy state if export fails
    -v  # Verbose output
    -h  # Print usage help
]

# A CVS server emulator for Git
export extern "git cvsserver" [
    mode?: string@[pserver server]  # CVS transport protocol mode
    ...directories: directory  # Allowed Git repository directories
    --base-path: directory  # Prepend directory root to requested CVS paths
    --strict-paths  # Disallow recursing into subdirectories
    --export-all  # Serve repos without git-daemon-export-ok marker
    --version(-V)  # Print git-cvsserver version and exit
    --help(-h)  # Print short help summary
    -H  # Print detailed manual help
]

# Import a GNU Arch repository into Git
export extern "git archimport" [
    ...archive_branch: string  # <archive>/<branch>[:<git-branch>] specs
    -h  # Display usage help
    -v  # Verbose import output
    -T  # Create a Git tag for every Arch patchset commit
    -f  # Use fast patchset import strategy
    -o  # Use old compatibility branch naming
    -D: int  # Follow merge ancestry to depth <n> across archives
    -a  # Auto-register encountered Arch archives
    -t: directory  # Override temporary directory path
]

# Instantly browse your working repository in gitweb
@example "Launch a GitWeb server for the current Git repository" "git instaweb --start"
@example "Listen only on localhost" "git instaweb --start -l"
@example "Listen on a specific port" "git instaweb --start -p <1234>"
@example "Use a specified HTTP daemon" "git instaweb --start -d <lighttpd_apache2_mongoose_plackup_webrick>"
@example "Also auto-launch a web browser" "git instaweb --start -b"
@example "Stop the currently running GitWeb server" "git instaweb --stop"
@example "Restart the currently running GitWeb server" "git instaweb --restart"
export extern "git instaweb" [
    --[no-]local(-l)  # Bind HTTP daemon strictly to 127.0.0.1
    --httpd(-d): string@[apache2 lighttpd mongoose plackup webrick]  # HTTP server daemon command
    --no-httpd  # Reset --httpd command
    --module-path(-m): directory  # Apache module path (e.g. /usr/lib/apache2/modules)
    --no-module-path  # Reset --module-path
    --port(-p): int  # TCP port to bind HTTP server to (default 1234)
    --no-port  # Use default port
    --browser(-b): string  # Web browser executable ("" to skip launching)
    --no-browser  # Do not launch web browser automatically
    --[no-]start  # Start HTTP server and launch browser
    --[no-]stop  # Stop running gitweb HTTP server instance
    --[no-]restart  # Restart running HTTP server instance
]

# A portable graphical interface to Git
export extern "git gui" []

# Open the blame viewer on a file
@example "Show a specific file with author name and commit hash on each line" "git gui blame <path_to_file>"
@example "Open `git gui blame` in a specific revision" "git gui blame <revision> <path_to_file>"
@example "Open `git gui blame` and scroll the view to center on a specific line" "git gui blame --line=<line> <path_to_file>"
export extern "git gui blame" [
    rev_or_file: string@git-tracked-files.path  # File to annotate (or revision when 2 args)
    file?: string@git-tracked-files.path  # File to annotate at given revision
    --line: int  # Scroll blame viewer to center on line <n>
]

# Open the tree browser on a revision
@example "Show a browser for the tree of a specific branch, opening the blame tool when clicking on the files" "git gui browser maint"
export extern "git gui browser" [
    rev?: git-rev  # Revision whose tree to browse (default: HEAD)
]

# Make one commit and exit
@example 'Open `git gui citool` in the "Amend Last Commit" mode' "git gui citool --amend"
@example "Open `git gui citool` in a read-only mode" "git gui citool --nocommit"
export extern "git gui citool" [
    --amend  # Start directly in Amend Last Commit mode
    --nocommit  # Write commit message file without recording commit
]

# Show the version of git gui
export extern "git gui version" []

# Graphical alternative to git-commit
export extern "git citool" [
    --amend  # Start directly in Amend Last Commit mode
    --nocommit  # Write commit message file without recording commit
]

# --- Plumbing -------------------------------------------------------------------------------------

# Provide contents or details of repository objects
@example "Get the size of the `HEAD` commit in bytes" "git cat-file -s HEAD"
@example "Get the type (blob, tree, commit, tag) of a given Git object" "git cat-file -t <8c442dc3>"
@example "Pretty-print the contents of a given Git object based on its type" "git cat-file -p <HEAD_2>"
export extern "git cat-file" [
    (
        -e  # Exit 0 if <object> exists and is valid
        | -p  # Pretty-print <object> contents by its type
        | -t  # Print object type (blob, tree, commit, tag)
        | -s  # Print uncompressed object byte size
        | --textconv  # Apply textconv filter to blob (requires --path)
        | --filters  # Apply clean/smudge/EOL filters to blob
    )
    object: git-object  # Object or <tree-ish>:<path> to inspect
    --[no-]use-mailmap  # Map author/committer identities via .mailmap
    --[no-]mailmap  # Synonym for --[no-]use-mailmap
    --path: path  # Attribute lookup path for --textconv / --filters
    --no-path  # Clear --path override
]

# Print the objects named on standard input
export extern "git cat-file" [
    (
        --batch[=]: string  # Print header and full object contents per line
        | --batch-check[=]: string  # Print object metadata header without contents
        | --batch-command[=]: string  # Execute contents/info/fflush commands on stdin
    )
    --batch-all-objects  # Iterate over all objects in ODB instead of stdin
    -Z  # NUL-delimit stdin queries and stdout responses
    --[no-]buffer  # Buffer stdout instead of flushing per object
    --[no-]follow-symlinks  # Follow in-repository tree symlinks in <rev>:<path>
    --[no-]unordered  # Emit batch-all-objects in pack order without sorting
    --textconv  # Apply textconv filter to batched blobs
    --filters  # Apply worktree filters to batched blobs
    --[no-]use-mailmap  # Map commit/tag identities via .mailmap
    --[no-]mailmap  # Synonym for --[no-]use-mailmap
    --filter: git-object-filter  # Skip objects excluded by filter spec
    --no-filter  # Clear --filter
]

# Print an object as the given type
export extern "git cat-file" [
    type: string@$GIT_OBJECT_TYPES  # Expected or target object type
    object: git-object  # Object or <tree-ish>:<path> to read
    --[no-]use-mailmap  # Map commit/tag identities via .mailmap
    --[no-]mailmap  # Synonym for --[no-]use-mailmap
]

# Display gitattributes information
@example "Check the values of all attributes on a file" "git check-attr -a <path_to_file>"
@example "Check the value of a specific attribute on a file" "git check-attr <attribute> <path_to_file>"
@example "Check the values of all attributes on specific files" "git check-attr -a <path_to_file1> <path_to_file2>"
@example "Check the value of a specific attribute on one or more files" "git check-attr <attribute> <path_to_file1> <path_to_file2>"
export extern "git check-attr" [
    ...args: path  # Attribute names followed by -- and paths (or paths with -a)
    --
    ...pathname: path  # Paths whose gitattributes to inspect
    --[no-]all(-a)  # List all attributes defined on each path
    --[no-]cached  # Read .gitattributes from index rather than worktree
    --[no-]stdin  # Read pathnames from standard input
    -z  # NUL-delimit input and output fields
    --source: git-rev  # Read .gitattributes from given tree-ish object
    --no-source  # Clear --source tree-ish
]

# Debug gitignore / exclude files
@example "Check whether a file or directory is ignored" "git check-ignore <path_to_file_or_directory>"
@example "Check whether multiple files or directories are ignored" "git check-ignore <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Do not check the index (used to debug why paths were tracked and not ignored)" "git check-ignore --no-index <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Include details about the matching pattern for each path" "git check-ignore -v <path_to_file_or_directory1> <path_to_file_or_directory2>"
export extern "git check-ignore" [
    ...pathname: path  # Paths to test against ignore rules
    --[no-]quiet(-q)  # Set exit code only without printing matches
    --[no-]verbose(-v)  # Also print source file, line number, and pattern
    --[no-]stdin  # Read pathnames from standard input
    -z  # NUL-terminate input and output records
    --[no-]non-matching(-n)  # Include non-ignored paths with blank rule fields
    --no-index  # Check ignore rules even for tracked index paths
    --index  # Skip paths already tracked in the index
]

# Show canonical names and email addresses of contacts
@example "Look up the canonical name associated with an email address" "git check-mailmap <email_example_com>"
@example "Use the specified mailmap file in addition to the defaults" "git check-mailmap --mailmap-file <path_to_file> <email_example_com>"
export extern "git check-mailmap" [
    ...contact: string@git-authors.author  # Contacts formatted as "Name <email>" or "<email>"
    --[no-]stdin  # Read additional contacts line-by-line from stdin
    --mailmap-file: path  # Augment mapping with entries from mailmap file
    --no-mailmap-file  # Clear --mailmap-file
    --mailmap-blob: git-object  # Augment mapping with mailmap blob (<rev>:<path>)
    --no-mailmap-blob  # Clear --mailmap-blob
]

# Ensures that a reference name is well formed
@example "Check the format of the specified reference name" "git check-ref-format <refs_head_refname>"
@example "Print the name of the last branch checked out" "git check-ref-format --branch @{-1}"
@example "Normalize a refname" "git check-ref-format --normalize <refs_head_refname>"
export extern "git check-ref-format" [
    refname: string  # Reference name or refspec pattern to validate
    --normalize  # Print normalized refname (stripping leading/duplicate /)
    --[no-]allow-onelevel  # Permit single-level ref names without '/'
    --refspec-pattern  # Interpret refname as refspec containing one '*'
]

# Expand @{-N} and check the branch name
export extern "git check-ref-format" [
    --branch  # Resolve @{-N} branch shorthand and print branch name
    branch_shorthand: string  # Branch name or @{-N} checkout shorthand
]

# Copy files from the index to the working tree
@example "Restore any files deleted since the last commit" "git checkout-index -a"
@example "Restore any files deleted or changed since the last commit" "git checkout-index -a -f"
@example "Restore any files changed since the last commit, ignoring any files that were deleted" "git checkout-index -a -f -n"
@example "Export a copy of the entire tree at the last commit to the specified directory (the trailing slash is important)" "git checkout-index -a -f --prefix <path_to_export_directory>/"
export extern "git checkout-index" [
    ...file: string@git-tracked-files.path  # Index paths to check out
    --[no-]all(-a)  # Check out every file recorded in the index
    --[no-]ignore-skip-worktree-bits  # Include entries marked with skip-worktree bit
    --[no-]force(-f)  # Overwrite existing working tree files
    --[no-]quiet(-q)  # Suppress warnings for existing or missing files
    --no-create(-n)  # Only update already existing files, create no new ones
    --create  # Allow creating new files in working tree
    --[no-]index(-u)  # Refresh stat cache in index for checked-out files
    -z  # NUL-terminate paths on --stdin and --temp output
    --[no-]stdin  # Read list of paths to check out from stdin
    --[no-]temp  # Write blobs to temporary files and print temp mappings
    --prefix: string  # Prepend string (e.g. export-dir/) to created paths
    --no-prefix  # Clear --prefix
    --stage: string@["1" "2" "3" all]  # Check out unmerged entries from specified stage
]

# Write and verify Git commit-graph files
export extern "git commit-graph" [
    --object-dir: directory  # Object directory holding info/commit-graph*
    --no-object-dir  # Use default .git/objects directory
]

# Read the commit-graph file and verify its contents
export extern "git commit-graph verify" [
    --object-dir: directory  # Object directory holding info/commit-graph*
    --no-object-dir  # Use default .git/objects directory
    --[no-]shallow  # Verify only tip layer of a split commit-graph chain
    --[no-]progress  # Force progress meter reporting
]

# Write a commit-graph file
export extern "git commit-graph write" [
    --object-dir: directory  # Object directory to store commit-graph in
    --no-object-dir  # Use default .git/objects directory
    --[no-]reachable  # Walk all commits reachable from every ref
    --[no-]stdin-packs  # Scan pack-index filenames read from stdin
    --[no-]stdin-commits  # Walk from commit object IDs read from stdin
    --[no-]append  # Include commits already in existing commit-graph
    --[no-]changed-paths  # Compute changed-path Bloom filters
    --split[=]: string@[no-merge replace]  # Write incremental split commit-graph chain
    --max-commits: int  # Max new commits in non-base split graph layer
    --size-multiple: int  # Merge threshold ratio between split graph layers
    --expire-time: string  # Keep unused split layers newer than timestamp
    --max-new-filters: int  # Cap newly computed changed-path Bloom filters
    --[no-]progress  # Force progress meter reporting
]

# Create a new commit object
@example "Create a commit object with the specified message" 'git commit-tree <tree> -m "<message>"'
@example "Create a commit object reading the message from a file (use `-` for `stdin`)" "git commit-tree <tree> -F <path_to_file>"
@example "Create a GPG-signed commit object" 'git commit-tree <tree> -m "<message>" -S'
@example "Create a commit object with the specified parent commit object" 'git commit-tree <tree> -m "<message>" -p <parent_commit_sha>'
export extern "git commit-tree" [
    tree: git-rev  # Tree object hash or tree-ish for new commit
    -p*: string@git-commits.name  # Parent commit hash (repeatable for merges)
    -m*: string  # Commit log paragraph (repeatable)
    -F*: path  # Read commit log paragraph from file (- for stdin)
    --gpg-sign(-S)[=]: string  # GPG/SSH-sign commit with optional key ID
    --no-gpg-sign  # Do not sign commit object
]

# Count unpacked number of objects and their disk consumption
@example "Display a count of all objects and their total disk usage, displaying sizes in human-readable units" "git count-objects -H"
@example "Display more verbose information" "git count-objects -v"
@example "Display more verbose information, displaying sizes in human-readable units" "git count-objects -H -v"
export extern "git count-objects" [
    --[no-]verbose(-v)  # Report pack count, size-pack, prune-packable, garbage
    --[no-]human-readable(-H)  # Format byte sizes with KiB/MiB/GiB units
]

# Retrieve and store user credentials
export extern "git credential" [
    action?: string@[fill approve reject capability]  # Credential protocol action reading stdin
]

# Fill in missing credential fields
export extern "git credential fill" []

# Store a credential as good
export extern "git credential approve" []

# Erase a credential
export extern "git credential reject" []

# Announce the capabilities of git credential
export extern "git credential capability" []

# Helper to temporarily store passwords in memory
export extern "git credential-cache" [
    action?: string@[get store erase exit]  # Helper action (exit stops cache daemon)
    --timeout: int  # Seconds to retain cached credentials (default 900)
    --socket: path  # Absolute path to Unix domain cache socket
]

# Helper to store credentials on disk
export extern "git credential-store" [
    action?: string@[get store erase]  # Credential helper protocol action
    --file: path  # Credentials file path (default ~/.git-credentials)
]

# A really simple server for Git repositories
@example "Launch a Git daemon with a whitelisted set of directories" "git daemon --export-all <path_to_directory1> <path_to_directory2>"
@example "Launch a Git daemon with a specific base directory and allow pulling from all sub-directories that look like Git repositories" "git daemon --base-path=<path_to_directory> --export-all --reuseaddr"
@example "Launch a Git daemon for the specified directory, verbosely printing log messages and allowing Git clients to write to it" "git daemon <path_to_directory> --enable=receive-pack --informative-errors --verbose"
export extern "git daemon" [
    ...directory: directory  # Whitelisted repository directories (default: all)
    --strict-paths  # Match requested directory paths exactly without subdirs
    --base-path: directory  # Remap all requests relative to base root directory
    --base-path-relaxed  # Fall back to absolute path if not under --base-path
    --interpolated-path: string  # Path template expanding %H/%IP/%P/%D/%CH
    --export-all  # Serve all repos even without git-daemon-export-ok
    --inetd  # Run single connection over stdin/stdout under inetd
    --listen: string  # Bind to specific hostname or IP address
    --port: int  # Bind to specific TCP port (default 9418)
    --init-timeout: int  # Seconds allowed between connection and request
    --timeout: int  # Inactivity timeout in seconds per sub-request
    --max-connections: int  # Maximum concurrent client daemon processes
    --syslog  # Alias for --log-destination=syslog
    --log-destination: string@[stderr syslog none]  # Destination stream for daemon log messages
    --user-path[=]: string  # Allow ~user/ URL expansion under subdirectory
    --verbose  # Log connection details and requested paths
    --reuseaddr  # Set SO_REUSEADDR when binding listening socket
    --detach  # Detach daemon from controlling terminal into background
    --pid-file: path  # Write detached daemon PID into file
    --user: string@users  # Drop privileges to OS user after binding socket
    --group: string@groups  # Drop privileges to OS group after binding socket
    --enable*: string@[upload-pack upload-archive receive-pack]  # Enable site-wide service unconditionally
    --disable*: string@[upload-pack upload-archive receive-pack]  # Disable site-wide service completely
    --allow-override*: string@[upload-pack upload-archive receive-pack]  # Allow per-repo daemon.<service> config override
    --forbid-override*: string@[upload-pack upload-archive receive-pack]  # Ignore per-repo daemon.<service> config override
    --[no-]informative-errors  # Report specific "no such repo" / "not exported" errors
    --access-hook: path  # External executable run before servicing each request
]

# Git data exporter
@example "Export the entire Git repository history to `stdout`" "git fast-export --all"
@example "Export the entire repository to a file" "git fast-export --all ><path_to_file>"
@example "Export a specific branch only" "git fast-export <main>"
@example "Export with `progress` statements every `n` objects (for showing progress during `git fast-import`)" "git fast-export --progress <n> --all ><path_to_file>"
@example "Export only a specific subdirectory's history" "git fast-export --all -- <path_to_directory> ><path_to_file>"
export extern "git fast-export" [
    ...rev: git-range  # Revisions or ranges to export (--all for all refs)
    --progress: int  # Emit progress checkpoint every <n> exported commits
    --no-progress  # Suppress progress checkpoints
    --signed-tags: string@[verbatim warn-verbatim warn-strip strip abort]  # Handling of GPG-signed tag objects
    --no-signed-tags  # Reset --signed-tags handling
    --signed-commits: string@[verbatim warn-verbatim warn-strip strip abort]  # Handling of GPG/SSH-signed commit objects
    --no-signed-commits  # Reset --signed-commits handling
    --tag-of-filtered-object: string@[abort drop rewrite]  # Policy when tag points to filtered-out commit
    --no-tag-of-filtered-object  # Reset --tag-of-filtered-object
    --reencode: string@[yes no abort]  # Re-encode commit messages to UTF-8
    --no-reencode  # Reset --reencode policy
    --export-marks: path  # Write mark-to-OID table to file at completion
    --no-export-marks  # Clear --export-marks
    --import-marks: path  # Preload existing mark-to-OID table from file
    --no-import-marks  # Clear --import-marks
    --import-marks-if-exists: path  # Preload marks file if present without failing
    --no-import-marks-if-exists  # Clear --import-marks-if-exists
    --[no-]fake-missing-tagger  # Synthesize tagger header for legacy tags lacking one
    --[no-]full-tree  # Emit full tree state on every commit instead of diffs
    --[no-]use-done-feature  # Prefix stream with feature done and end with done
    --no-data  # Omit inline blob payloads (useful when marks exist)
    --data  # Include blob payloads in stream
    --refspec*: string  # Transform exported ref names via <src>:<dst> refspec
    --no-refspec  # Clear --refspec mappings
    --[no-]anonymize  # Replace paths, messages, and identities with tokens
    --anonymize-map*: string  # Custom <from>[:<to>] token mapping for --anonymize
    --[no-]reference-excluded-parents  # Emit raw OIDs for excluded boundary parent commits
    --[no-]show-original-ids  # Include 'original-oid <hash>' lines in stream
    --[no-]mark-tags  # Assign and export mark IDs for tag objects too
    -M[=]: string  # Detect file renames in exported commits
    -C[=]: string  # Detect file copies in exported commits
    ...git-log-limit-opts
    ...git-rev-walk-opts
]

# Backend for fast Git data importers
export extern "git fast-import" [
    --date-format: string@[raw rfc2822 now]  # Timestamp format expected in stream commands
    --stats  # Print object, packfile, and memory statistics on exit
    --quiet  # Suppress --stats output unless error occurs
    --force  # Update non-fast-forward modified existing branches
    --allow-unsafe-features  # Permit unsafe stream features from stdin
    --done  # Require explicit terminating 'done' stream command
    --cat-blob-fd: int  # File descriptor for cat-blob and ls responses
    --export-pack-edges: path  # Record packfiles and tip commits written to file
    --max-pack-size: git-size  # Maximum byte size of each generated packfile
    --big-file-threshold: git-size  # Skip delta compression for blobs larger than size
    --depth: int  # Maximum delta chain depth in generated packs
    --active-branches: int  # Max branches kept active simultaneously in RAM
    --import-marks: path  # Preload mark ID table from file
    --import-marks-if-exists: path  # Preload mark ID table if file exists
    --export-marks: path  # Save mark ID table to file on completion
    --[no-]relative-marks  # Resolve mark file paths under .git/info/fast-import/
    --rewrite-submodules-from*: [name: string ":" file: path]  # Old submodule marks (<name>:<file>)
    --rewrite-submodules-to*: [name: string ":" file: path]  # New submodule marks (<name>:<file>)
    --signed-commits: string@[verbatim warn-verbatim warn-strip strip abort]  # Handling of signed commits in stream
    --signed-tags: string@[verbatim warn-verbatim warn-strip strip abort]  # Handling of signed tags in stream
]

# Receive missing objects from another repository
export extern "git fetch-pack" [
    repository: string  # Remote repository URL or local directory
    ...refs: string  # Remote reference names to fetch
    --all  # Fetch all remote refs advertised by upload-pack
    --stdin  # Read remote refs to fetch line-by-line from stdin
    --quiet(-q)  # Make output less verbose
    --keep(-k)  # Generate .keep lock file on received pack
    --thin  # Request thin pack minimizing network transfer
    --include-tag  # Also fetch unadvertised tags pointing to fetched objects
    --upload-pack(--exec): string  # Remote path to git-upload-pack executable
    --depth: int  # Limit fetched history to <n> commits deep
    --shallow-since: string  # Fetch history newer than given date
    --shallow-exclude*: string  # Exclude commits reachable from remote ref
    --deepen-relative  # Measure --depth relative to current shallow boundary
    --no-progress  # Do not request transfer progress messages
    --check-self-contained-and-connected  # Verify received pack connectivity
    --stateless-rpc  # Perform single stateless HTTP RPC exchange
    --lock-pack  # Keep .keep lock open on stdout until EOF
    --cloning  # Indicate fetch is part of initial git-clone
    --from-promisor  # Mark received packfile as .promisor pack
    --no-dependents  # Do not fetch unreachable dependents
    --filter: git-object-filter  # Request partial clone object filtering
    -v  # Verbose protocol and negotiation diagnostics
]

# Rewrite branches
@example "Remove a file from all commits" "git filter-branch --tree-filter 'rm -f <file>' HEAD"
@example "Update author email" "git filter-branch --env-filter 'GIT_AUTHOR_EMAIL=<new_email>' HEAD"
@example "Delete a folder from history" "git filter-branch --tree-filter 'rm -rf <path_to_folder>' HEAD"
export extern "git filter-branch" [
    ...rev: git-range  # Refs or rev-list ranges to rewrite
    --
    ...rev_args: git-range  # Rev-list arguments after --
    --setup: string  # Shell snippet evaluated once before commit loop
    --subdirectory-filter: directory  # Extract history of single subdirectory as new root
    --env-filter: string  # Shell snippet modifying GIT_AUTHOR_*/COMMITTER_* env
    --tree-filter: string  # Shell command rewriting checked-out working tree
    --index-filter: string  # Shell command rewriting index without checkout
    --parent-filter: string  # Shell filter transforming parent string on stdin
    --msg-filter: string  # Shell filter transforming commit message on stdin
    --commit-filter: string  # Custom shell command executing git commit-tree
    --tag-name-filter: string  # Shell filter transforming tag names on stdin
    --prune-empty  # Drop commits that introduce zero tree changes
    --original: string  # Backup ref namespace (default refs/original)
    -d: directory  # Temporary scratch directory for tree/index work
    --force(-f)  # Start even when refs/original/ backups already exist
    --state-branch: string  # Persist old-to-new object map on named branch
]

# Produce a merge commit message
export extern "git fmt-merge-msg" [
    --log[=]: int  # Append one-line summaries of up to <n> merged commits
    --no-log  # Omit shortlog commit summaries
    --message(-m): string  # Custom title line replacing standard Merge header
    --no-message  # Use standard generated Merge title line
    --into-name: string@git-refs.name  # Override destination branch name shown in title
    --no-into-name  # Use actual HEAD branch name
    --file(-F): path  # Read FETCH_HEAD input from file instead of stdin
    --no-file  # Read FETCH_HEAD records from stdin
]

# Output information on each ref
@example "List only branches" "git for-each-ref refs/heads/"
@example "List only tags" "git for-each-ref refs/tags/"
@example "Show branches merged into `HEAD`" "git for-each-ref --merged HEAD refs/heads/"
@example "List short names of all refs" 'git for-each-ref --format "%(refname:short)"'
@example "Sort refs by committer date (most recent first)" "git for-each-ref --sort -committerdate"
@example "Sort refs by committer date (oldest first)" "git for-each-ref --sort committerdate"
@example "Limit output to a specified number of refs" "git for-each-ref --count <count>"
export extern "git for-each-ref" [
    ...pattern: string@git-full-refs.ref  # Ref prefix or glob patterns (e.g. refs/heads/)
    --[no-]shell(-s)  # Quote expanded %(atom) values for POSIX shell
    --[no-]perl(-p)  # Quote expanded %(atom) values for Perl
    --[no-]python  # Quote expanded %(atom) values for Python
    --[no-]tcl  # Quote expanded %(atom) values for Tcl
    --[no-]omit-empty  # Skip printing newline for refs formatting to ""
    --count: int  # Stop after emitting <n> matched references
    --no-count  # Emit all matched references
    --format: string  # Format template with %(refname), %(objectname), etc.
    --no-format  # Reset --format to default
    --start-after: string  # Resume lexicographical iteration after full refname
    --no-start-after  # Clear --start-after marker
    --color[=]: string@[always never auto]  # Enable %(color:...) format atoms
    --no-color  # Suppress ANSI color sequences
    --exclude*: string  # Exclude refs matching pattern (repeatable)
    --no-exclude  # Clear --exclude patterns
    --sort*: git-sort-key  # Sort key atom (prefix - for descending; repeatable)
    --no-sort  # Use default refname ascending sort
    --points-at*: git-rev  # Keep only refs pointing directly at object
    --no-points-at  # Clear --points-at filter
    --merged?*: git-rev  # Keep only refs reachable from commit (default HEAD)
    --no-merged?*: git-rev  # Keep only refs not reachable from commit
    --contains?*: string@git-commits.name  # Keep only refs descendant of commit (default HEAD)
    --no-contains?*: string@git-commits.name  # Keep only refs not descendant of commit
    --[no-]ignore-case  # Sort and match patterns case-insensitively
    --[no-]stdin  # Read reference patterns from standard input
    --[no-]include-root-refs  # Also include HEAD and root-level pseudo-refs
]

# Run a Git command on a list of repositories
@example "Run maintenance on each of a list of repositories stored in the `maintenance.repo` user configuration variable" "git for-each-repo --config maintenance.repo <maintenance_run>"
@example "Run `git pull` on each repository listed in a global configuration variable" "git for-each-repo --config <global_configuration_variable> <pull>"
export extern "git for-each-repo" [
    --config: string@git-config-keys.key  # Multi-valued config key listing repo paths
    --no-config  # Clear --config key
    --[no-]keep-going  # Continue to remaining repos if command exits non-zero
    ...git_command: string@(argv-of git)  # Git subcommand and arguments (without leading git)
]

# Extract commit ID from an archive created using git-archive
export extern "git get-tar-commit-id" []

# Compute object ID and optionally create an object from a file
@example "Compute the object ID without storing it" "git hash-object <path_to_file>"
@example "Compute the object ID and store it in the Git database" "git hash-object -w <path_to_file>"
@example "Compute the object ID specifying the object type" "git hash-object -t <blob_commit_tag_tree> <path_to_file>"
export extern "git hash-object" [
    ...file: path  # Files whose contents to hash
    -t: string@$GIT_OBJECT_TYPES  # Object type header (default: blob)
    -w  # Actually write computed object into .git/objects
    --[no-]stdin  # Read single object payload from standard input
    --[no-]stdin-paths  # Read newline-delimited file paths from stdin
    --no-filters  # Hash raw file bytes bypassing .gitattributes filters
    --filters  # Apply clean/EOL filters configured for path
    --[no-]literally  # Bypass object format sanity checks for debugging
    --path: path  # Determine .gitattributes filters as if at <path>
    --no-path  # Clear --path override
]

# Server side implementation of Git over HTTP
export extern "git http-backend" []

# Download from a remote Git repository via HTTP
export extern "git http-fetch" [
    commit_id?: string  # Target commit hash to fetch (omit with --stdin)
    url?: string  # Base HTTP URL of remote dumb repository
    -c  # Fetch commit objects
    -t  # Fetch trees associated with commits
    -a  # Fetch complete object graph needed
    -v  # Report downloaded objects verbosely
    -w: string  # Write fetched commit hash under refs/<filename>
    --stdin  # Read <commit-id>\t<ref> lines from standard input
    --packfile: string  # Fetch single specific packfile by hash
    --index-pack-arg*: string  # Extra option forwarded to git-index-pack
    --recover  # Recover from interrupted fetch by rescanning objects
]

# Push objects over HTTP/DAV to another repository
export extern "git http-push" [
    url: string  # Remote WebDAV HTTP repository URL
    ...refspec: git-push-refspec  # Source:destination refspecs to push
    --all  # Verify and push all refs under refs/heads/
    --complete  # Do not assume remote is complete back to existing refs
    --force  # Allow non-fast-forward remote ref updates
    --dry-run  # Check WebDAV locks without uploading objects
    --verbose  # Report WebDAV PUT/MOVE operations
    -d  # Remove remote ref on WebDAV server
    -D  # Force-remove remote ref on WebDAV server
]

# Build pack index file for an existing packed archive
@requires [--fix-thin] [--stdin]
@at-most-one [--object-format --stdin]
export extern "git index-pack" [
    pack_file?: path  # Input .pack file (or destination path with --stdin)
    -v  # Report progress statistics to stderr
    -o: path  # Write generated pack index to explicit file path
    --[no-]rev-index  # Also write .rev pack offset-to-object index
    --stdin  # Read pack stream from stdin and write pack to disk
    --fix-thin  # Complete thin pack by appending local base objects
    --verify  # Verify existing .idx matches .pack contents
    --verify-stat  # Verify existing .idx and print delta histogram
    --verify-stat-only  # Print delta histogram without full hash check
    --keep[=]: string  # Create .keep lock file with optional reason text
    --promisor[=]: string  # Write companion .promisor marker file
    --index-version: string  # Pack index version (1 or 2[,<32bit-limit>])
    --strict[=]: string  # Die on malformed objects (optional <id>=<sev>)
    --fsck-objects[=]: string  # Run full fsck object checks while indexing
    --progress-title: string  # Custom prefix title for progress meter
    --show-resolving-progress  # Show delta resolution progress on stderr
    --report-end-of-input  # Write NUL byte on stdout at end of pack stream
    --check-self-contained-and-connected  # Fail if pack references missing external objects
    --threads: int  # Worker threads used when resolving deltas
    --pack_header: string  # Pre-read pack header (<version>,<entries>)
    --max-input-size: git-size  # Abort if incoming pack exceeds byte size limit
    --object-format: string@[sha1 sha256]  # Hash algorithm used in packfile
]

# Add or parse metadata in commit messages
export extern "git interpret-trailers" [
    ...file: path  # Commit message files to process (default: stdin)
    --[no-]in-place  # Modify input files in place instead of stdout
    --[no-]trim-empty  # Remove trailers that have an empty value
    --where: string@[after before end start]  # Placement relative to matching existing trailers
    --no-where  # Reset --where override to config defaults
    --if-exists: string@[addIfDifferent addIfDifferentNeighbor add replace doNothing]  # Policy when trailer token already exists
    --no-if-exists  # Reset --if-exists override to config defaults
    --if-missing: string@[doNothing add]  # Policy when trailer token is absent
    --no-if-missing  # Reset --if-missing override to config defaults
    --[no-]only-trailers  # Print only trailer block lines, omitting body
    --[no-]only-input  # Ignore trailer.* config rules and --trailer args
    --[no-]unfold  # Join RFC-822 continuation lines onto single line
    --parse  # Shorthand for --only-trailers --only-input --unfold
    --[no-]divider  # Recognize '---' divider as end of message input
    --trailer*: git-trailer  # Add <token>=<value> or <token>:<value> trailer
    --no-trailer  # Clear --trailer arguments
]

# Show information about files in the index and the working tree
@example "Show deleted files" "git ls-files -d"
@example "Show modified and deleted files" "git ls-files -m"
@example "Show ignored and untracked files" "git ls-files -o"
@example "Show untracked files, not ignored" "git ls-files -o --exclude-standard"
@example "List unstracked files" "git ls-files --others --exclude-standard"
export extern "git ls-files" [
    ...file: path  # Restrict output to matching files or pathspecs
    -z  # NUL-terminate entries without C-style path quoting
    -t  # Prefix each line with status tag (H/S/M/R/C/K/?/U)
    -v  # Like -t, using lowercase tag for assume-unchanged files
    -f  # Like -t, using lowercase tag for fsmonitor-clean files
    --[no-]cached(-c)  # Show files cached in the index (default)
    --[no-]deleted(-d)  # Show files deleted in working tree
    --[no-]modified(-m)  # Show files modified in working tree
    --[no-]others(-o)  # Show untracked (other) working tree files
    --[no-]ignored(-i)  # Show only ignored files (requires exclude rule)
    --[no-]stage(-s)  # Show mode bits, object hash, and stage number
    --[no-]killed(-k)  # Show untracked files merge needs to overwrite
    --[no-]directory  # Report untracked directory names without recursing
    --[no-]empty-directory  # Omit untracked directories containing zero files
    --[no-]unmerged(-u)  # Show unmerged index entries (implies --stage)
    --[no-]resolve-undo  # Show resolve-undo conflict metadata recorded in index
    --[no-]eol  # Show index/worktree EOL style and text/attr info
    --exclude(-x)*: string  # Skip untracked files matching glob pattern
    --exclude-from(-X)*: path  # Read exclude patterns from file
    --exclude-per-directory: path  # Read extra per-directory ignore file (e.g. .gitignore)
    --no-exclude-per-directory  # Clear --exclude-per-directory
    --exclude-standard  # Apply standard .gitignore, info/exclude, core.excludesFile
    --full-name  # Print paths relative to repository top-level root
    --[no-]recurse-submodules  # Recursively list tracked files inside submodules
    --[no-]error-unmatch  # Exit 1 if any pathspec fails to match index
    --with-tree: git-rev  # Pretend paths removed since <tree-ish> remain in index
    --no-with-tree  # Clear --with-tree
    --abbrev[=]: int  # Abbreviate object hashes to <n> hex digits
    --no-abbrev  # Show full object hashes
    --[no-]debug  # Print raw index stat cache fields below each entry
    --[no-]deduplicate  # Suppress duplicate lines across multi-stage entries
    --[no-]sparse  # Show unexpanded sparse-directory tree entries
    --format: string  # Custom format using %(path), %(objectname), %(stage)
]

# List references in a remote repository
@example "Show only heads references in the default remote repository" "git ls-remote --heads"
@example "Show only tags references in the default remote repository" "git ls-remote -t"
@example "Show all references from a remote repository based on name or URL" "git ls-remote <repository_url>"
@example "Show references from a remote repository filtered by a pattern" 'git ls-remote <repository_name> "<pattern>"'
export extern "git ls-remote" [
    remote?: string@git-remote-list.remote  # Configured remote name or repository URL
    ...patterns: string  # Optional ref glob patterns to filter output
    --[no-]quiet(-q)  # Do not print "From <url>" header on stderr
    --upload-pack: string  # Remote git-upload-pack executable path
    --no-upload-pack  # Clear --upload-pack override
    --[no-]tags(-t)  # Limit listing to refs/tags/*
    --[no-]branches(-b)  # Limit listing to refs/heads/*
    --[no-]heads(-h)  # Deprecated synonym for --branches
    --[no-]refs  # Omit peeled ^{} dereferenced tag lines
    --[no-]get-url  # Expand and print effective remote URL then exit
    --sort*: git-sort-key  # Sort refs locally by ref-filter key (repeatable)
    --no-sort  # Preserve remote ref order
    --[no-]exit-code  # Exit with status 2 when zero matching refs found
    --[no-]symref  # Also display symbolic ref targets (e.g. HEAD -> main)
    --[no-]show-object-format  # Report hash algorithm advertised by remote
    --server-option(-o)*: string  # Transmit protocol v2 server option
    --no-server-option  # Clear --server-option values
]

# List the contents of a tree object
@at-most-one [--long --name-only --object-only]
@example "List the contents of the tree on a branch" "git ls-tree <branch_name>"
@example "List the contents of the tree on a commit, recursing into subtrees" "git ls-tree -r <commit_hash>"
@example "List only the filenames of the tree on a commit" "git ls-tree --name-only <commit_hash>"
@example "Print the filenames of the current branch head in a tree structure (Note: `tree --fromfile` is not supported on Windows)" "git ls-tree -r --name-only HEAD | tree --fromfile"
export extern "git ls-tree" [
    tree_ish: git-rev  # Tree or commit-ish object to inspect
    ...path: path  # Filter output to matching paths or directories
    -d  # Show only the named tree entries themselves
    -r  # Recurse into subtrees
    -t  # Show intermediate tree entries even when recursing (-r)
    -z  # NUL-terminate output records without quoting paths
    --long(-l)  # Show blob byte sizes alongside mode, type, and hash
    --name-only(--name-status)  # Output file paths only
    --object-only  # Output object hashes only
    --[no-]full-name  # Print full paths from repository root, ignoring cwd
    --[no-]full-tree  # Do not restrict listing to current working directory
    --format: string  # Custom format using %(objectmode), %(objectname), %(path)
    --abbrev[=]: int  # Abbreviate object hashes to <n> hex digits
    --no-abbrev  # Show full object hashes
]

# Extracts patch and authorship from a single e-mail message
@at-most-one [-k -b]
@at-most-one [-u -n --encoding]
@example "Extract the patch and author data from an email message" "git mailinfo <message_patch>"
@example "Extract but remove leading and trailing whitespace" "git mailinfo -k <message_patch>"
@example 'Remove everything from the body before a scissors line (e.g. "-->* --") and retrieve the message or patch' "git mailinfo --scissors <message_patch>"
export extern "git mailinfo" [
    msg: path  # Output file receiving extracted commit log message
    patch: path  # Output file receiving extracted patch diff
    -k  # Do not strip [PATCH] bracket prefixes from Subject
    -b  # Strip only [PATCH], preserving other bracketed tags
    -u  # Re-encode headers/body to i18n.commitEncoding (UTF-8)
    -n  # Disable all character set re-encoding
    --encoding: string  # Explicitly re-encode headers/body to named charset
    --message-id(-m)  # Copy email Message-ID header as commit trailer
    --[no-]scissors  # Remove everything before scissors cut line
    --quoted-cr: string@[nowarn warn strip]  # Policy when CR appears in decoded QP/base64 mail
]

# Simple UNIX mbox splitter program
export extern "git mailsplit" [
    ...mbox: path  # Input mbox files or Maildirs (default: stdin)
    -o<dir>: directory  # Directory to write the messages into
    -b  # Allow input stream not beginning with 'From ' line
    -d<prec>: int  # Zero-padded digit width of filenames (default 4)
    -f<nn>: int  # Starting sequence number (default 1)
    --keep-cr  # Do not strip trailing CR from CR+LF lines
    --mboxrd  # Unescape >+From lines written in mboxrd format
]

# Creates a tag object with extra validation
export extern "git mktag" [
    --[no-]strict  # Perform full fsck tag payload validation (default)
]

# Build a tree-object from ls-tree formatted text
@example "Allow missing objects" "git mktree --missing"
@example "Read the NUL (zero character) terminated output of the tree object (`git ls-tree -z`)" "git mktree -z"
@example "Allow the creation of multiple tree objects" "git mktree --batch"
export extern "git mktree" [
    -z  # Read NUL-terminated ls-tree entries
    --[no-]missing  # Allow referencing object hashes absent locally
    --[no-]batch  # Build multiple trees separated by blank lines
]

# Write and verify multi-pack-indexes
export extern "git multi-pack-index" [
    --object-dir: directory  # Directory holding pack/ subdirectory (default .git/objects)
    --no-object-dir  # Use default object directory
    --[no-]progress  # Force progress meter reporting
]

# Write a new multi-pack-index file
export extern "git multi-pack-index write" [
    --object-dir: directory  # Directory holding pack/ subdirectory
    --no-object-dir  # Use default object directory
    --[no-]progress  # Force progress meter reporting
    --preferred-pack: string  # Tie-breaker packfile name (e.g. pack-xxx.idx)
    --[no-]bitmap  # Also write multi-pack reachability bitmap
    --[no-]incremental  # Write new layer onto incremental MIDX chain
    --base: string  # Base MIDX checksum for incremental layer
    --[no-]write-chain-file  # Update multi-pack-index-chain file
    --[no-]stdin-packs  # Include only packfile names read from stdin
    --refs-snapshot: path  # Frozen refs snapshot file for bitmap selection
]

# Compact a range of incremental multi-pack-index layers
export extern "git multi-pack-index compact" [
    --object-dir: directory  # Directory holding pack/ subdirectory
    --no-object-dir  # Use default object directory
    --[no-]progress  # Force progress meter reporting
    --base: string  # Base MIDX checksum for incremental compaction
    --[no-]bitmap  # Write multi-pack reachability bitmap for compacted layer
    --[no-]incremental  # Emit compacted result as incremental MIDX layer
    --[no-]write-chain-file  # Update multi-pack-index-chain file
]

# Verify the contents of the multi-pack-index file
export extern "git multi-pack-index verify" [
    --object-dir: directory  # Directory holding pack/ subdirectory
    --no-object-dir  # Use default object directory
    --[no-]progress  # Force progress meter reporting
]

# Delete pack-files that are tracked by the multi-pack-index but unused
export extern "git multi-pack-index expire" [
    --object-dir: directory  # Directory holding pack/ subdirectory
    --no-object-dir  # Use default object directory
    --[no-]progress  # Force progress meter reporting
]

# Create a new pack-file containing objects in small pack-files
export extern "git multi-pack-index repack" [
    --object-dir: directory  # Directory holding pack/ subdirectory
    --no-object-dir  # Use default object directory
    --[no-]progress  # Force progress meter reporting
    --batch-size: git-size  # Repack packs smaller than batch size threshold (0=all)
]

# Create a packed archive of objects
export extern "git pack-objects" [
    base_name?: path  # Output pack prefix (<base>-<hash>.pack); omit with --stdout
    --stdout  # Stream generated packfile directly to standard output
    --[no-]revs  # Read rev-list revision arguments from stdin
    --unpacked  # Limit rev-walk to objects not currently packed
    --all  # Include all refs as well as HEAD
    --reflog  # Include objects referenced by reflogs
    --indexed-objects  # Include blobs/trees referenced by index
    --stdin-packs[=]: string@[follow]  # Read pack names from stdin and pack their contents
    --[no-]include-tag  # Include annotated tags targeting packed commits
    --[no-]cruft  # Generate a cruft pack tracking unreachable mtimes
    --cruft-expiration: string  # Drop cruft objects older than approxidate
    --window: int  # Delta compression search window size (default 10)
    --depth: int  # Maximum delta chain length (default 50)
    --window-memory: git-size  # Cap delta window memory bytes per thread
    --max-pack-size: git-size  # Split packfiles at maximum size (not with --stdout)
    --[no-]honor-pack-keep  # Skip objects already in packs with .keep files
    --keep-pack*: string  # Skip objects already in named packfile
    --[no-]incremental  # Skip objects already present in any existing pack
    --[no-]local  # Skip objects borrowed from alternate object stores
    --[no-]non-empty  # Exit without writing pack if object set is empty
    --quiet(-q)  # Suppress progress meter
    --progress  # Report progress to stderr during counting
    --all-progress  # Report progress during both counting and writing
    --[no-]all-progress-implied  # Enable --all-progress whenever progress is active
    --[no-]reuse-delta  # Reuse existing delta compressed representations
    --[no-]reuse-object  # Reuse existing packed deflated base objects
    --[no-]delta-base-offset  # Encode delta bases using compact relative pack offsets
    --threads: int  # Number of delta search threads
    --index-version: string  # Pack .idx version (1, or 2[,<32bit-offset-limit>])
    --[no-]keep-true-parents  # Ignore grafts/replacements when walking parents
    --compression: int  # Zlib compression level (0..9, -1 default)
    --[no-]sparse  # Use sparse directory tree walk algorithm
    --[no-]thin  # Allow omitting delta bases known to receiver (--stdout)
    --[no-]shallow  # Optimize pack traversal for shallow repository
    --[no-]use-bitmap-index  # Accelerate object counting with reachability bitmaps
    --[no-]write-bitmap-index  # Write companion .bitmap reachability index
    --[no-]delta-islands  # Partition delta compression along island refs
    --name-hash-version: int  # Path name-hash function version (1 or 2)
    --[no-]path-walk  # Group objects by path-walk traversal
    --filter: git-object-filter  # Omit objects matching partial-clone filter spec
    --no-filter  # Disable object filtering
    --missing: string@[error allow-any allow-promisor print]  # Policy when encountering missing objects
    --[no-]exclude-promisor-objects  # Omit objects residing in promisor packs
    --[no-]exclude-promisor-objects-best-effort  # Best-effort promisor exclusion (implies allow-any)
    --[no-]keep-unreachable  # Append unreachable objects from existing packs
    --[no-]pack-loose-unreachable  # Also pack unreachable loose objects
    --unpack-unreachable[=]: string  # Loosen unreachable objects newer than time
    --uri-protocol*: string@[http https]  # Allowed protocols for packfile-uris
]

# Find redundant pack files
export extern "git pack-redundant" [
    ...pack: path  # Packfiles to analyze (or --all)
    --all  # Analyze every packfile in the object store
    --alt-odb  # Account for objects available in alternate ODBs
    --verbose  # Print objects missing and shared statistics on stderr
    --i-still-use-this  # Acknowledge deprecation to execute command
]

# Pack heads and tags for efficient repository access
export extern "git pack-refs" [
    --[no-]all  # Pack all refs (not only already-packed and tags)
    --[no-]prune  # Delete loose ref files after packing (default)
    --[no-]auto  # Pack refs only if loose ref heuristic requires it
    --include*: string  # Glob pattern of refs to pack (repeatable)
    --no-include  # Clear --include patterns
    --exclude*: string  # Glob pattern of refs not to pack (repeatable)
    --no-exclude  # Clear --exclude patterns
]

# Compute unique IDs for patches
@at-most-one [--stable --unstable --verbatim]
export extern "git patch-id" [
    --stable  # File-order-independent patch ID (default)
    --unstable  # Legacy file-order-sensitive patch ID
    --verbatim  # Hash patch whitespace verbatim without stripping
]

# Remove extra objects that are already in pack files
export extern "git prune-packed" [
    --[no-]dry-run(-n)  # List loose object files that would be removed
    --[no-]quiet(-q)  # Suppress progress indicator
]

# Reads tree information into the index
export extern "git read-tree" [
    ...tree_ish: git-rev  # Tree-ish objects (1, or 2-3 with -m)
    --index-output: path  # Write resulting index to separate file
    --[no-]empty  # Clear the index instead of reading a tree
    --[no-]verbose(-v)  # Report worktree updates verbosely
    -m  # Perform 1-, 2-, or 3-stage tree merge
    --[no-]trivial  # Restrict 3-way merge strictly to tree-level trivial merges
    --[no-]aggressive  # Resolve more trivial add/delete 3-way merge cases
    --[no-]reset  # Like -m, but discard unmerged entries instead of failing
    --prefix: string  # Read single tree under <subdirectory>/ in index
    -u  # Update working tree files after successful index read/merge
    -i  # Disable worktree safety checks (index-only operation)
    --exclude-per-directory: string  # Ignore file name allowing ignored files overwrite
    --[no-]dry-run(-n)  # Check merge result without modifying index or worktree
    --no-sparse-checkout  # Disable sparse-checkout skip-worktree filtering
    --sparse-checkout  # Apply sparse-checkout rules when updating worktree
    --[no-]debug-unpack  # Print detailed unpack-trees state table
    --recurse-submodules[=]: string  # Also update active submodule working trees
    --no-recurse-submodules  # Do not touch submodule working trees
    --[no-]quiet(-q)  # Suppress non-error feedback messages
]

# Receive what is pushed into the repository
export extern "git receive-pack" [
    git_dir: directory  # Path to target Git repository directory
    --quiet(-q)  # Suppress normal operational messages
    --stateless-rpc  # Handle single stateless HTTP smart-protocol request
    --http-backend-info-refs(--advertise-refs)  # Emit initial info/refs advertisement for HTTP
    --skip-connectivity-check  # Bypass incoming pack object graph check
]

# Push objects over Git protocol to another repository
export extern "git send-pack" [
    destination: string  # Remote [<host>:]<directory> or URL
    ...refs: git-push-refspec  # Refs or <src>:<dst> refspecs to push
    --receive-pack(--exec): string           # Remote path to git-receive-pack executable
    --remote: string@git-remote-list.remote  # Remote config name used for lease checks
    --all  # Push all branches under refs/heads/
    --stdin  # Read refspecs line-by-line from standard input
    --dry-run(-n)  # Perform protocol negotiation without updating remote
    --mirror  # Mirror all local refs (including deletions) to remote
    --force(-f)  # Allow non-fast-forward remote ref updates
    --signed[=]: string@[true false yes no if-asked]  # GPG-sign push certificate
    --no-signed  # Do not send push certificate
    --push-option*: string  # Transmit server-specific push option string
    --[no-]progress  # Force progress reporting during pack transfer
    --[no-]thin  # Send delta-compressed thin pack (default enabled)
    --[no-]atomic  # Update all remote refs atomically or fail all
    --stateless-rpc  # Use single stateless RPC exchange
    --helper-status  # Emit machine-parsable remote-helper status lines
    --force-with-lease[=]*: git-force-lease  # Require remote ref to match expected value
    --no-force-with-lease  # Clear --force-with-lease constraints
    --[no-]force-if-includes  # Require expected remote tip in local reflog
    --verbose(-v)*  # Verbose protocol diagnostics
    --quiet(-q)*  # Quiet transfer output
]

# Restricted login shell for Git-only SSH access
export extern "git shell" [
    -c: string  # Execute restricted command (git-upload-pack, etc.)
    ...args: string  # Command arguments
]

# Show packed archive index
@example "Read an IDX file for a Git packfile and dump its contents to `stdout`" "git show-index <path_to_file_idx>"
@example "Specify the hash algorithm for the index file (experimental)" "git show-index --object-format <sha1_sha256> <path_to_file>"
export extern "git show-index" [
    --object-format: string@[sha1 sha256]  # Hash algorithm used by input .idx file
]

# List references in a local repository
@example "Write a commit-graph file containing all reachable commits" "git show-ref -s | git commit-graph write --stdin-commits"
@example "Show only heads references" "git show-ref --branches"
@example "Show only tags references" "git show-ref --tags"
@example "Verify that a given reference exists" "git show-ref --verify <path_to_ref>"
export extern "git show-ref" [
    ...pattern: string@git-refs.name  # Suffix patterns or exact refs (with --verify)
    --[no-]head  # Include HEAD even if filtered out
    --[no-]branches  # Limit to local branches under refs/heads/
    --[no-]heads  # Deprecated synonym for --branches
    --[no-]tags  # Limit to tags under refs/tags/
    --[no-]dereference(-d)  # Also show peeled ^{} target of annotated tags
    --hash(-s)[=]: int  # Print only object hashes (optionally abbreviated to <n>)
    --no-hash  # Print both object hash and reference name
    --[no-]verify  # Match exact full ref paths rather than suffix tail
    --[no-]exists  # Check whether single exact reference exists (exit 0/2)
    --abbrev[=]: int  # Abbreviate object hashes to <n> hex digits
    --no-abbrev  # Print full 40/64-hex object hashes
    --[no-]quiet(-q)  # Suppress stdout (use exit status with --verify/--exists)
    --exclude-existing[=]: string  # Filter refs on stdin not present locally
]

# Remove unnecessary whitespace
@at-most-one [--strip-comments --comment-lines]
export extern "git stripspace" [
    --strip-comments(-s)  # Remove lines starting with commentChar (#)
    --comment-lines(-c)  # Prepend '# ' comment prefix to every line
]

# Read, modify and delete symbolic refs
@example "Store a reference by a name" "git symbolic-ref refs/<name> <ref>"
@example "Store a reference by name, including a message with a reason for the update" 'git symbolic-ref -m "<message>" refs/<name> refs/heads/<branch_name>'
@example "Read a reference by name" "git symbolic-ref refs/<name>"
@example "Delete a reference by name" "git symbolic-ref -d refs/<name>"
@example 'For scripting, hide errors with `--quiet` and use `--short` to simplify ("refs/heads/X" prints as "X")' "git symbolic-ref -q --short refs/<name>"
export extern "git symbolic-ref" [
    name: string@git-full-refs.ref  # Symbolic reference name (e.g. HEAD)
    ref?: string@git-full-refs.ref  # Target ref path (e.g. refs/heads/main)
    -m: string  # Reflog reason recorded for symbolic-ref update
    --[no-]delete(-d)  # Delete the named symbolic reference
    --[no-]quiet(-q)  # Exit 1 silently instead of erroring when detached
    --[no-]short  # Print shortened branch name (main for refs/heads/main)
    --[no-]recurse  # Dereference nested symbolic refs recursively (default)
]

# Creates a temporary file with a blob's contents
@example "Create a file holding the contents of the blob specified by its ID then print the name of the temporary file" "git unpack-file <blob_id>"
export extern "git unpack-file" [
    blob: git-object  # Blob object hash or <tree-ish>:<path>
]

# Unpack objects from a packed archive
export extern "git unpack-objects" [
    -n  # Dry-run: parse stream without writing loose objects
    -q  # Suppress progress reporting
    -r  # Continue unpacking remaining objects past corrupt ones
    --strict  # Reject objects failing strict fsck format validation
    --max-input-size: git-size  # Abort if incoming pack exceeds byte size
]

# Register file contents in the working tree to the index
@example "Pretend that a modified file is unchanged (`git status` will not show this as changed)" "git update-index --skip-worktree <path_to_modified_file>"
export extern "git update-index" [
    ...file: path  # Files in working tree or index to update
    --[no-]add  # Allow adding files not yet present in the index
    --[no-]remove  # Remove index entries missing from working tree
    --refresh  # Refresh index stat information against working tree
    -q  # Quietly continue --refresh when entries need update
    --[no-]unmerged  # Continue --refresh even when unmerged entries exist
    --[no-]ignore-missing  # Ignore missing worktree files during --refresh
    --really-refresh  # Like --refresh, ignoring assume-unchanged bits
    --cacheinfo: string  # Directly insert <mode>,<object>,<path> entry
    --index-info  # Read index entries in ls-files/ls-tree format from stdin
    --chmod: string@[+x -x]  # Set or clear executable bit on listed index entries
    --assume-unchanged  # Set assume-unchanged bit to skip stat checks
    --no-assume-unchanged  # Clear assume-unchanged bit
    --skip-worktree  # Set skip-worktree bit for sparse-checkout entries
    --no-skip-worktree  # Clear skip-worktree bit
    --[no-]ignore-skip-worktree-entries  # Leave skip-worktree entries untouched
    --fsmonitor-valid  # Mark entries clean in fsmonitor bitmap
    --no-fsmonitor-valid  # Clear fsmonitor-valid bit on entries
    --again(-g)  # Re-update index entries differing from HEAD
    --unresolve  # Restore conflict stages 2 and 3 from resolve-undo
    --[no-]info-only  # Record object hash in index without writing blob to ODB
    --[no-]force-remove  # Remove from index even if worktree file still exists
    --[no-]replace  # Allow file/directory path collisions to replace entries
    --stdin  # Read paths to update from standard input
    -z  # NUL-delimit paths read with --stdin
    --[no-]verbose  # Report each index action on stdout
    --clear-resolve-undo  # Clear saved resolve-undo conflict records in index
    --index-version: int@[2 3 4]  # Write index file using format version (2, 3, 4)
    --no-index-version  # Clear --index-version override
    --[no-]show-index-version  # Print current on-disk index format version
    --[no-]split-index  # Enable or disable shared split-index mode
    --[no-]untracked-cache  # Enable or disable directory mtime untracked cache
    --[no-]test-untracked-cache  # Test filesystem mtime support for untracked cache
    --[no-]force-untracked-cache  # Enable untracked cache without filesystem check
    --[no-]force-write-index  # Rewrite index file even when clean
    --[no-]fsmonitor  # Enable or disable fsmonitor index extension
    --[no-]ignore-submodules  # Ignore modified submodules during --refresh
]

# Update the object name stored in a ref safely
@example "Delete a ref, useful for soft resetting the first commit" "git update-ref -d <HEAD>"
@example "Update ref with a message" "git update-ref -m <message> <HEAD> <4e95e05>"
@example "Revert first/initial commit on a branch: Running git reset --hard HEAD~1 will give error: fatal: ambiguous argument 'HEAD~1': unknown revision or path not in the working tree" "git update-ref -d HEAD"
export extern "git update-ref" [
    ref?: string@git-full-refs.ref  # Reference to modify (omit with --stdin)
    new_value?: git-rev  # New object ID (or old value with -d)
    old_value?: git-rev  # Expected current object ID for CAS verification
    -m: string  # Reflog message describing the reference update
    -d  # Delete reference (after verifying optional old_value)
    --no-deref  # Overwrite/delete symbolic ref itself rather than target
    --deref  # Follow symbolic ref to target (default)
    --[no-]stdin  # Execute transactional update commands from stdin
    -z  # Parse NUL-delimited --stdin commands
    --[no-]create-reflog  # Force creation of reflog file/entry
    --[no-]batch-updates(-0)  # Allow non-atomic partial failure in --stdin batch
]

# Update auxiliary info file to help dumb servers
@example "Rebuild the auxiliary info files from scratch" "git update-server-info -f"
export extern "git update-server-info" [
    --[no-]force(-f)  # Rewrite server info files unconditionally from scratch
]

# Send archive back to git-archive
export extern "git upload-archive" [
    repository: directory  # Target repository directory to serve archive from
]

# Send objects packed back to git-fetch-pack
export extern "git upload-pack" [
    directory: directory  # Repository directory to serve objects from
    --[no-]strict  # Do not try <directory>/.git if <directory> is not bare
    --timeout: int  # Abort transfer after <n> seconds of client inactivity
    --stateless-rpc  # Execute single stateless smart-HTTP request/response
    --http-backend-info-refs(--advertise-refs)  # Output smart-HTTP info/refs capability advertisement
]

# Parse and extract git URL components
export extern "git url-parse" [
    ...url: string  # Git URLs to parse
    --component(-c): string@[protocol user password host port path]  # Specific URL component to extract
    --no-component  # Print all parsed URL components
]

# Show a Git logical variable
@example "Print the value of a Git logical variable" "git var <GIT_AUTHOR_IDENT_GIT_COMMITTER_IDENT_GIT_EDITOR_GIT_PAGER>"
@example "List all Git logical variables" "git var -l"
export extern "git var" [
    ...variable: string@$GIT_VARS  # Logical variables to print (e.g. GIT_EDITOR)
    -l  # List all logical variables along with config variables
    -z  # NUL-terminate entries instead of newline
]

# Check the GPG signature of commits
@example "Check commits for a GPG signature" "git verify-commit <commit_hash1> <optional_commit_hash2>"
@example "Check commits for a GPG signature and show details of each commit" "git verify-commit <commit_hash1> <optional_commit_hash2> -v"
@example "Check commits for a GPG signature and print the raw details" "git verify-commit <commit_hash1> <optional_commit_hash2> --raw"
export extern "git verify-commit" [
    ...commit: string@git-commits.name  # Commits whose signatures to verify
    --[no-]verbose(-v)  # Also print full commit object header and message
    --[no-]raw  # Print machine-parsable raw gpg status-fd lines
]

# Validate packed Git archive files
@example "Verify a packed Git archive file" "git verify-pack <path_to_pack-file>"
@example "Verify a packed Git archive file and show verbose details" "git verify-pack -v <path_to_pack-file>"
@example "Verify a packed Git archive file and only display the statistics" "git verify-pack -s <path_to_pack-file>"
export extern "git verify-pack" [
    ...idx: path  # Pack index (.idx) or .pack files to validate
    --[no-]verbose(-v)  # List every contained object and delta depth histogram
    --[no-]stat-only(-s)  # Show only delta chain length histogram statistics
    --object-format: string@[sha1 sha256]  # Hash algorithm used by packfile
    --no-object-format  # Use repository default hash format
]

# Check the GPG signature of tags
@example "Check tags for a GPG signature" "git verify-tag <tag1> <optional_tag2>"
@example "Check tags for a GPG signature and show details for each tag" "git verify-tag <tag1> <optional_tag2> -v"
@example "Check tags for a GPG signature and print the raw details" "git verify-tag <tag1> <optional_tag2> --raw"
export extern "git verify-tag" [
    ...tag: string@git-refs.name(kind: tag)  # Annotated tags whose signatures to verify
    --[no-]verbose(-v)  # Also print tag object payload before verification
    --[no-]raw  # Print machine-parsable raw gpg status-fd lines
    --format: string  # Custom ref-filter %(atom) format for tag output
    --no-format  # Clear --format
]

# Create a tree object from the current index
@example "Create a tree object without checking whether objects referenced by the directory exist in the object database" "git write-tree --missing-ok"
@example "Create a tree object that represents a subdirectory (used to write the tree object for a subproject in the named subdirectory)" "git write-tree --prefix <subdirectory>/"
export extern "git write-tree" [
    --[no-]missing-ok  # Allow creating tree even if referenced blobs are missing
    --prefix: string  # Write tree object representing <prefix>/ subdirectory
    --no-prefix  # Write root tree of entire index
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
