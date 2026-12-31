# Run with `nu custom-completions/git/tests/git-completions.nu`.
# Each test builds a throwaway repository and asks the completion engine what it offers there,
# so the externs, their providers and the joins between them are tested together.
use std/assert
use ../git-completions.nu *

# Every completion runs its provider afresh: these tests change the repository between asks and
# check what is offered, not how long rows are kept.
$env.config.completions.cache_size = 0

def with-repo [test: closure] {
    let original = pwd
    let dir = mktemp -d
    try {
        cd $dir
        ^git init -q -b main
        ^git config user.email tests@example.com
        ^git config user.name tests
        ^git config commit.gpgsign false
        ^git config core.hooksPath ($dir | path join disabled-hooks)
        "base" | save base.txt
        ^git add base.txt
        ^git commit -q -m base
        do $test
        cd $original
        rm -r $dir
    } catch {|error|
        cd $original
        rm -r $dir
        error make $error
    }
}

# The values (or displayed labels) the engine offers for `line`.
def offered [line: string]: nothing -> list<string> {
    $line | commandline complete --detailed | each {|row| $row.display_override? | default $row.value }
}

# The refs offered where a refspec goes, without the `+`, `^` and `:` a refspec may begin with.
def refs-offered [line: string]: nothing -> list<string> {
    offered $line | where $it not-in ['+' '^' ':']
}

# The word `line` ends with once a completion is accepted. The engine replaces only the part of
# a word it completes (the value after `--opt=`, one item of a comma list), so compare whole words.
def completed [line: string]: nothing -> list<string> {
    $line | commandline complete --detailed | each {|row|
        let before = $line | str substring ..<($row.span.start)
        let start = $before | str index-of --end ' '
        ($before | str substring ($start + 1)..) + $row.value
    }
}

def "changed paths are literal and conflicts are checkoutable" [] {
    with-repo {||
        let names = if $nu.os-info.family == windows {
            ["annual report.md" "dollar $ and [glob].txt"]
        } else {
            ["annual report.md" "dollar $ and [glob].txt" "it's a \"draft\".md"]
        }
        for name in $names {
            "original" | save $name
            ^git add -- $name
        }
        ^git commit -q -m paths
        for name in $names { "changed" | save -f $name }
        for line in ['git checkout -- ' 'git checkout main -- ' 'git restore ' 'git add '] {
            let rows = offered $line
            for name in $names { assert ($name in $rows) $"($line): ($name)" }
        }
        # A completed path is one Nu argument that names the file exactly.
        let row = 'git checkout -- annual' | commandline complete --detailed | where {|r| ($r.display_override? | default $r.value) == 'annual report.md' }
        assert equal ($row | length) 1
        assert equal ($row.0.value | from nuon) 'annual report.md'
        assert equal $row.0.span.start ('git checkout -- ' | str length)

        for name in $names { ^git checkout -q -- $name }
        ^git branch side
        "main" | save -f base.txt
        ^git commit -q -am main
        ^git switch -q side
        "side" | save -f base.txt
        ^git commit -q -am side
        ^git switch -q main
        let merge = ^git merge --no-edit side | complete
        assert equal $merge.exit_code 1
        assert ('base.txt' in (offered 'git checkout -- '))
        assert equal (offered 'git mergetool ') [base.txt]
    }
}

def "add-add conflicts are unmerged" [] {
    with-repo {||
        ^git branch side
        "main" | save both.txt
        ^git add both.txt
        ^git commit -q -m main-add
        ^git switch -q side
        "side" | save both.txt
        ^git add both.txt
        ^git commit -q -m side-add
        ^git switch -q main
        let merge = ^git merge --no-edit side | complete
        assert equal $merge.exit_code 1
        assert equal (offered 'git mergetool ') [both.txt]
        assert ('both.txt' in (offered 'git checkout -- '))
    }
}

def "the source of a rename cannot masquerade as a status record" [] {
    with-repo {||
        let old = '1 .M N... 100644 100644 100644 abcdef abcdef phantom'
        "original" | save $old
        ^git add -- $old
        ^git commit -q -m old-name
        ^git mv -- $old renamed.txt
        let records = ^git status -uno --porcelain=2 -z | split row "\u{0}"
        assert ($records.0 starts-with '2 R.')
        let rows = offered 'git commit -- '
        assert ('renamed.txt' in $rows)
        assert ('phantom' not-in $rows)
        assert ($old not-in $rows)
    }
}

def "remotes are offered with their urls" [] {
    with-repo {||
        ^git remote add origin '/tmp/a remote with spaces'
        ^git remote add plain 'https://example.invalid/repo.git'
        let rows = 'git push ' | commandline complete --detailed
        assert equal ($rows | get value | sort) [origin plain]
        assert equal ($rows | where value == origin | get 0.description) '/tmp/a remote with spaces'
        assert equal ($rows | where value == plain | get 0.description) 'https://example.invalid/repo.git'
    }
}

def "push --delete offers the branches of the remote" [] {
    with-repo {||
        ^git remote add upstream ../unused-remote
        ^git remote add upstream2 ../unused-remote
        ^git branch local-only
        for ref in [refs/remotes/upstream/main refs/remotes/upstream/feature/a refs/remotes/upstream2/decoy] {
            ^git update-ref $ref HEAD
        }
        ^git symbolic-ref refs/remotes/upstream/HEAD refs/remotes/upstream/main
        for line in ['git push --delete upstream ' 'git push -d upstream ' 'git push --force --delete upstream ' 'git push upstream --delete '] {
            assert equal (offered $line | sort) ['feature/a' 'main'] $line
        }
        # Without --delete, the local branches and tags are pushed.
        for line in ['git push upstream ' 'git push --force upstream ' 'git push --delete --no-delete upstream '] {
            let rows = offered $line
            assert ('local-only' in $rows) $line
            assert ('feature/a' not-in $rows) $line
            assert ('decoy' not-in $rows) $line
        }
        assert ('--force-with-lease' in (offered 'git push upstream main --force-w'))
    }
}

def "push strips a slash-containing remote name exactly" [] {
    with-repo {||
        ^git remote add team/upstream ../unused-remote
        for ref in [refs/remotes/team/upstream/main refs/remotes/team/upstream/feature/a refs/remotes/team/upstream2/decoy] {
            ^git update-ref $ref HEAD
        }
        assert equal (offered 'git push --delete team/upstream ' | sort) ['feature/a' 'main']
        assert equal (refs-offered 'git pull team/upstream ' | sort) ['feature/a' 'main']
    }
}

def "flags and their values are declared" [] {
    with-repo {||
        assert ('--color=always' in (completed 'git log --color='))
        assert ('--pretty' in (offered 'git log --pre'))
        assert ('--force-with-lease' in (offered 'git push --force-w'))
        # Negations show up once the user starts typing one.
        assert ('--no-verify' in (offered 'git commit --no-'))
        assert ('--no-edit' in (offered 'git commit --no-'))
        # Multi-word routes have their own flags.
        assert ('--stat' in (offered 'git stash show --st'))
        assert ('--date=iso' in (completed 'git log --date='))
        # A flag whose value is free text offers nothing.
        assert equal (offered 'git commit --date=') []
    }
}

def "file completions follow the index and the current directory" [] {
    with-repo {||
        mkdir sub
        "s" | save sub/inner.txt
        ^git add sub/inner.txt
        ^git commit -q -m sub
        "changed" | save -f base.txt
        "new" | save untracked.txt
        "staged" | save -f sub/inner.txt
        ^git add sub/inner.txt
        assert equal (offered 'git add ' | sort) [base.txt untracked.txt]
        assert equal (offered 'git restore ') [base.txt]
        assert equal (offered 'git restore --staged ') [sub/inner.txt]
        assert equal (offered 'git clean ') [untracked.txt]
        assert equal (offered 'git commit -- ' | sort) [base.txt sub/inner.txt]
        assert ('sub/inner.txt' in (offered 'git diff --cached -- '))
        cd sub
        assert equal (offered 'git add ' | sort) [../base.txt ../untracked.txt]
        assert equal (offered 'git restore --staged ') [inner.txt]
    }
}

def "revisions complete in the right slots" [] {
    with-repo {||
        ^git branch feature
        ^git tag v1.0
        ^git remote add origin https://example.invalid/repo.git
        for ref in [refs/remotes/origin/main refs/remotes/origin/topic] { ^git update-ref $ref HEAD }
        assert equal (refs-offered 'git pull origin ' | sort) [main topic]
        assert equal (refs-offered 'git fetch origin ' | sort) [main topic]
        # The local branches, and `topic`, which `git switch` creates from origin/topic (`--guess`).
        assert equal (offered 'git switch ' | sort) [feature main topic]
        assert ('origin/topic' in (offered 'git switch -d '))
        assert equal (offered 'git tag -d ') [v1.0]
        for line in ['git log ' 'git show ' 'git merge ' 'git rebase ' 'git reset '] {
            let rows = offered $line
            assert ('origin/topic' in $rows) $line
            assert ('v1.0' in $rows) $line
        }
        # Ranges and ancestry inside one word.
        assert ('feature' in (offered 'git log main..'))
        assert ('feature' in (offered 'git log main...'))
        assert ('main' in (offered 'git log ^ma'))
        assert ('^' in (offered 'git show main~'))
        # After --, only paths.
        assert ('feature' not-in (offered 'git checkout -- '))
    }
}

def "subcommands are commands, not concept guides" [] {
    # The values: `add` is displayed as `add (stage)`, with its other name.
    let rows = 'git ' | commandline complete --detailed | get value
    assert ('add' in $rows)
    assert ('add (stage)' in (offered 'git '))
    assert ('worktree' in $rows)
    assert ('attributes' not-in $rows)
    assert ('gitignore' not-in $rows)
    assert ('list' in (offered 'git stash '))
    assert ('add' in (offered 'git worktree '))
}

def "providers are silent outside a repository" [] {
    let file = $env.FILE_PWD | path dirname | path join git-completions.nu
    let dir = mktemp -d
    let lines = [
        'git checkout ' 'git checkout -- ' 'git add ' 'git restore --staged ' 'git push ' 'git push --delete origin '
        'git stash pop ' 'git log main..' 'git config get ' 'git worktree remove ' 'git submodule update '
        'git reflog delete ' 'git log --author '
    ]
    let script = $lines | each {|l| $"debug complete '($l)' | ignore" } | str join "\n"
    let result = do { cd $dir; ^$nu.current-exe -n -c $"use '($file)' *\n($script)" } | complete
    rm -r $dir
    assert equal $result.exit_code 0
    assert equal $result.stderr ''
}

# Externs must not change what git receives.
def "command lines reach git unchanged" [] {
    if $nu.os-info.family == windows { return }
    let file = $env.FILE_PWD | path dirname | path join git-completions.nu
    let bin = mktemp -d
    "#!/bin/sh\nfor a in \"$@\"; do printf '[%s]\\n' \"$a\"; done\n" | save ($bin | path join git)
    chmod +x ($bin | path join git)
    let lines = [
        'git merge -Xtheirs feature'
        'git status -uno'
        'git log -n5 -U3'
        'git config set core.bare false'
        'git branch --merged'
        'git commit --help'
        'git log --exclude=refs/* --all'
        # Aliases and external commands must not pick up git's global short options.
        'git st -v'
        'git co -p f'
        'git lfs -v'
    ]
    let run = {|source, line| with-env {PATH: ($env.PATH | prepend $bin)} { ^$nu.current-exe -n -c $"($source)($line)" | complete } }
    for line in $lines {
        let raw = do $run '' $line
        let ext = do $run $"use '($file)' *\n" $line
        assert equal $ext.exit_code 0 $line
        assert equal $ext.stdout $raw.stdout $line
    }
    rm -r $bin
}

# Not run: Nushell keeps the quotes of a quoted part inside a word (`--pretty=format:"%h %s"`) when
# it passes the word through a declared extern, and drops them for a plain external call.
def "quoted parts of a word reach git unquoted" [] {
    let file = $env.FILE_PWD | path dirname | path join git-completions.nu
    let line = 'git log --pretty=format:"%h %s" -S"two words"'
    let raw = ^$nu.current-exe -n -c $"def --wrapped git [...a] { $a | to nuon }\n($line)" | complete
    let ext = ^$nu.current-exe -n -c $"use '($file)' *\n($line)" | complete
    assert equal $ext.stdout $raw.stdout
}

# Some options only parse as `--opt=value` (revision.c, rev-parse); run the real git through the
# externs and compare with a plain external call.
def "real git accepts what the externs pass" [] {
    let file = $env.FILE_PWD | path dirname | path join git-completions.nu
    with-repo {||
        let lines = [
            'git log -1 --format=%s'
            'git log -1 --min-parents=0 --format=%h'
            'git log -1 --date=iso --pretty=format:%ad'
            'git log --max-count 1 --oneline'
            'git rev-parse --default HEAD'
            'git --list-cmds=main'
        ]
        for line in $lines {
            let raw = ^$nu.current-exe -n -c $line | complete
            let ext = ^$nu.current-exe -n -c $"use '($file)' *\n($line)" | complete
            assert equal $ext.exit_code $raw.exit_code $line
            assert equal $ext.stdout $raw.stdout $line
        }
    }
}

def "git aliases complete like the command they stand for" [] {
    with-repo {||
        ^git branch feature
        ^git config alias.co checkout
        ^git config alias.st 'status -uno'
        ^git config alias.c2 co
        ^git config alias.sh-co '!f() { git checkout "$@"; }; f'
        ^git config alias.sw '!git switch $1'
        ^git config alias.boom '!touch boom-ran.txt'
        "changed" | save -f base.txt
        for line in ['git co ' 'git c2 ' 'git sh-co ' 'git sw ' 'git --no-pager co '] {
            assert ('feature' in (offered $line)) $line
        }
        assert equal (offered 'git co -- ') [base.txt]
        assert ('--ours' in (offered 'git co --ou'))
        assert ('co' in (offered 'git '))
        # A shell alias is never run to find its completions.
        offered 'git boom ' | ignore
        offered 'git boom -' | ignore
        assert not ('boom-ran.txt' | path exists)
        # `-C` makes completions come from that directory.
        mkdir sub
        "new" | save sub/new.txt
        assert equal (offered 'git -C sub add ' | sort) [../base.txt new.txt]
    }
}

def "values follow the command and option values" [] {
    with-repo {||
        ^git branch feature
        ^git tag v1.0
        assert ('user.name' in (offered 'git config get user.'))
        assert ('v1.0' in (offered 'git notes --ref foo add '))
        # Boolean config keys can be written without a value.
        "[custom]\n\tflag\n" | save --append .git/config
        assert ('custom.flag' in (offered 'git config get custom.'))
        # User-facing tables.
        assert equal (git-branches | get name | sort) [feature main]
        assert equal (git-tags | get name) [v1.0]
    }
}

match ($env.GIT_COMPLETION_CASE? | default all) {
    changed => {
        changed paths are literal and conflicts are checkoutable
        add-add conflicts are unmerged
        the source of a rename cannot masquerade as a status record
    }
    remotes => { remotes are offered with their urls }
    push => {
        push --delete offers the branches of the remote
        push strips a slash-containing remote name exactly
    }
    flags => {
        flags and their values are declared
        command lines reach git unchanged
        real git accepts what the externs pass
    }
    files => { file completions follow the index and the current directory }
    aliases => { git aliases complete like the command they stand for }
    refs => { revisions complete in the right slots }
    values => { values follow the command and option values }
    basics => {
        subcommands are commands, not concept guides
        providers are silent outside a repository
    }
    all => {
        changed paths are literal and conflicts are checkoutable
        add-add conflicts are unmerged
        the source of a rename cannot masquerade as a status record
        remotes are offered with their urls
        push --delete offers the branches of the remote
        push strips a slash-containing remote name exactly
        flags and their values are declared
        file completions follow the index and the current directory
        revisions complete in the right slots
        subcommands are commands, not concept guides
        providers are silent outside a repository
        command lines reach git unchanged
        real git accepts what the externs pass
        git aliases complete like the command they stand for
        values follow the command and option values
    }
}
