# Run with `nu custom-completions/gh/tests/gh-completions.nu`.
# A fake `gh` on PATH answers the calls the completers make, so no test touches the network.
use std/assert
# The module declares its completions with `export extern` in the completion language; `use` activates them.
use ../gh-completions.nu *

const FAKE_GH_BODY = r#'
printf "%s|%s\n" "${GH_REPO:-}" "$*" >> "$GH_FAKE_LOG"
case "$*" in
  "config --help") printf '%s\n' 'Settings:' '- `git_protocol`: the protocol `{https | ssh}` (default `https`)' '- `prompt`: toggle prompting `{enabled | disabled}`' '- `editor`: the text editor' ;;
  "pr list --json") printf '%s\n' 'Specify one or more comma-separated fields for `--json`:' '  author' '  number' '  title' >&2; exit 1 ;;
  "pr list --state all "*) echo "[{\"number\":12,\"title\":\"Fix it\",\"headRefName\":\"fix\",\"author\":{\"login\":\"amy\"},\"state\":\"OPEN\",\"isDraft\":false},{\"number\":7,\"title\":\"Shipped\",\"headRefName\":\"s\",\"author\":{\"login\":\"amy\"},\"state\":\"MERGED\",\"isDraft\":false},{\"number\":3,\"title\":\"Old\",\"headRefName\":\"old\",\"author\":{\"login\":\"bo\"},\"state\":\"OPEN\",\"isDraft\":true},{\"number\":8,\"title\":\"Dropped\",\"headRefName\":\"d\",\"author\":{\"login\":\"bo\"},\"state\":\"CLOSED\",\"isDraft\":false}]" ;;
  "label list "*)
    if [ "$GH_REPO" = "other/repo" ]; then echo "[{\"name\":\"other-label\",\"description\":null}]"
    else echo "[{\"name\":\"bug\",\"description\":\"Broken\"},{\"name\":\"help wanted\",\"description\":null}]"; fi ;;
  "release view v1 --json assets") echo "{\"assets\":[{\"name\":\"app.tar.gz\",\"size\":2048}]}" ;;
  "repo list "*) echo "[{\"nameWithOwner\":\"me/tool\",\"description\":\"A tool\"}]" ;;
  *) exit 1 ;;
esac
'#

def with-fake-gh [test: closure] {
    let dir = mktemp -d
    let log = $dir | path join calls.log
    $"#!/bin/sh($FAKE_GH_BODY)" | save ($dir | path join gh)
    ^chmod +x ($dir | path join gh)
    # gh's config (aliases) and data (extensions) directories, read directly by the completer.
    mkdir ($dir | path join config) ($dir | path join data gh extensions gh-stack)
    "aliases:\n    co: pr checkout\n    bugs: issue list --label=bug\n    hi: '!echo hi'\n" | save ($dir | path join config config.yml)
    let original = pwd
    try {
        cd $dir
        let env_vars = {
            PATH: ($env.PATH | prepend $dir), GH_FAKE_LOG: $log
            GH_CONFIG_DIR: ($dir | path join config), XDG_DATA_HOME: ($dir | path join data)
        }
        with-env $env_vars { do $test $log }
        cd $original
        rm -r $dir
    } catch {|error|
        cd $original
        rm -r $dir
        error make $error
    }
}

# Completions for `line`, leaving out Nushell's own commands (such as `gh my stars`). The
# subcommands of gh are declared routes, offered as external command names.
def values-of [line: string]: nothing -> list<string> {
    $line | commandline complete --detailed | where {|row| $row.kind? != 'command' or $row.type? == 'external' }
    | each {|row| $row.display_override? | default $row.value }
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

def calls [log: string]: nothing -> list<string> {
    if ($log | path exists) { open --raw $log | lines } else { [] }
}

def "top level offers aliases and extensions next to subcommands" [] {
    with-fake-gh {|log|
        let top = values-of 'gh '
        for name in [pr issue repo api co bugs stack] { assert ($name in $top) $name }
        assert equal (values-of 'gh pr li') ['list (ls)']
        assert ('view' in (values-of 'gh pr '))
        assert equal (values-of 'gh extension remove ') [stack]
        assert equal (calls $log) []
    }
}

def "user aliases complete like the command they stand for" [] {
    with-fake-gh {|log|
        # Pull request numbers come in numeric order.
        assert equal (values-of 'gh co ') ['3' '12']
        assert ('--state' in (values-of 'gh bugs --st'))
        # A shell alias is never run; it just gets no argument completions.
        assert equal (values-of 'gh hi ') []
    }
}

def "pull requests are completed by state" [] {
    with-fake-gh {|log|
        # Any pull request can be viewed, open ones first; checkout wants an open one.
        assert equal (values-of 'gh pr view ') ['3' '7' '8' '12']
        assert equal (values-of 'gh pr checkout ') ['3' '12']
        assert equal (values-of 'gh pr reopen ') ['8']
        assert equal (values-of 'gh pr revert ') ['7']
        # A command alias resolves to the command it stands for.
        assert equal (values-of 'gh pr co ') ['3' '12']
        let detailed = 'gh pr view ' | commandline complete --detailed
        assert equal ($detailed | where value == '12' | get 0.description) 'Fix it [fix] by amy'
    }
}

def "flag names never reach the network" [] {
    with-fake-gh {|log|
        let values = values-of 'gh pr view --'
        for flag in [--repo --json --web --comments --help] { assert ($flag in $values) $flag }
        # A lone `-` lists the long names; a short spelling is offered once it is typed.
        assert equal (values-of 'gh pr view -w') ['-w']
        assert equal (calls $log) []
    }
}

def "the second slot follows the first" [] {
    with-fake-gh {|log|
        assert equal (values-of 'gh release delete-asset v1 ') ['app.tar.gz']
        assert equal (values-of 'gh config set prompt ') ['enabled' 'disabled']
        assert equal (values-of 'gh config set git_protocol ') ['https' 'ssh']
        assert equal (values-of 'gh config get ') ['git_protocol' 'prompt' 'editor']
    }
}

def "labels follow --repo and quote names with spaces" [] {
    with-fake-gh {|log|
        let rows = 'gh issue list --label ' | commandline complete --detailed
        assert equal ($rows | where value == bug | length) 1
        let spaced = $rows | where display_override? == 'help wanted'
        assert equal ($spaced.0.value | from nuon) 'help wanted'
        let multi = 'gh issue list --label bug,he' | commandline complete --detailed
        assert equal ($multi.0.value | from nuon) 'bug,help wanted'
        assert equal (values-of 'gh issue list -R other/repo --label ') ['other-label']
        assert equal (values-of 'gh issue list --repo=other/repo --label ') ['other-label']
        assert ((calls $log) | any {|call| $call starts-with 'other/repo|' })
    }
}

def "json fields come from gh and accept comma lists" [] {
    with-fake-gh {|log|
        assert equal (values-of 'gh pr list --json ') ['author' 'number' 'title']
        assert equal (completed 'gh pr list --json number,ti') ['number,title']
    }
}

def "static values come from the help text" [] {
    with-fake-gh {|log|
        assert equal (values-of 'gh issue list --state ' | sort) ['all' 'closed' 'open']
        let reasons = 'gh issue close 1 --reason ' | commandline complete --detailed
        let planned = $reasons | where display_override? == 'not planned'
        assert equal ($planned.0.value | from nuon) 'not planned'
        assert equal (values-of 'gh completion --shell ' | sort) ['bash' 'fish' 'powershell' 'zsh']
    }
}

def "failures and flag values stay quiet" [] {
    with-fake-gh {|log|
        # The fake gh fails for issues, as gh does outside a repository or offline.
        assert equal (values-of 'gh issue view ') []
        # A value with nothing to suggest (`-L <count>`) gets no suggestions.
        assert equal (values-of 'gh pr list -L ') []
    }
}

def with-printing-gh [test: closure] {
    with-fake-gh {|log|
        '#!/bin/sh
for a in "$@"; do printf "%s\n" "$a"; done
' | save -f gh
        ^chmod +x gh
        do $test
    }
}

def "arguments reach gh exactly as typed" [] {
    with-printing-gh {
        assert equal (gh release edit v1.0 --draft=false | lines) [release edit v1.0 --draft=false]
        assert equal (gh workflow view 0451 | lines) [workflow view '0451']
        assert equal (gh pr list -L5 | lines) [pr list -L5]
        assert equal (gh co -p 12 | lines) [co -p '12']
    }
}

# Not run: Nushell re-spells a declared extern's flags when it calls the program. It passes
# `-R o/r` as `--repo o/r`, `--pattern=*.tar.gz` as `--pattern *.tar.gz`, and keeps the quotes of
# `body='Hi there'`. gh accepts the first two; the third changes the value it receives.
def "flags reach gh as spelled" [] {
    with-printing-gh {
        assert equal (gh api x -f body='Hi there' | lines) [api x -f 'body=Hi there']
        let n = 5
        assert equal (gh pr view $n -R o/r | lines) [pr view '5' -R o/r]
        assert equal (gh release download v1 --pattern=*.tar.gz | lines) [release download v1 '--pattern=*.tar.gz']
    }
}

if $nu.os-info.family == windows {
    print 'skipped: the fake gh is a POSIX shell script'
} else {
    top level offers aliases and extensions next to subcommands
    user aliases complete like the command they stand for
    pull requests are completed by state
    flag names never reach the network
    the second slot follows the first
    labels follow --repo and quote names with spaces
    json fields come from gh and accept comma lists
    static values come from the help text
    failures and flag values stay quiet
    arguments reach gh exactly as typed
}
