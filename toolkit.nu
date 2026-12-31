# this module regroups a bunch of development tools to make the development
# process easier for anyone.
#
# the main purpose of `toolkit` is to offer an easy to use interface for the
# developer during a PR cycle.

# Check that all the tests pass.
#
# Input:
#   Optional file paths to check or infer them from Git
export def test [
    --full # Check all files instead of input
    --and-exit # Exit with error count
]: [list<path> -> int, nothing -> int] {
    with files --full=$full --and-exit=$and_exit { |files|
        print "test: not implemented!"
        [0] # success code
    }
}

# Run all the necessary checks and tests to submit a perfect PR.
#
# Input:
#   Optional file paths to check or infer them from Git
export def "check pr" [
    --full # Check all files instead of input
    --and-exit # Exit with error count
]: [list<path> -> int, nothing -> int] {
    with files --full=$full --and-exit=$and_exit { |files|
         [
            { lint }
            { test }
         ] | par-each { |task| $files | do $task } # TODO: buffer output
    }
}



# View subcommands.
#
# Available subcommands:
#   check pr - Run all the necessary checks and tests to submit a perfect PR.
#   examples update - Bring the examples of completion modules up to date with tldr, cheat.sh and navi.
#   lint - Check that all the files parse.
#   test - Check that all the tests pass.
export def main []: nothing -> string {
    help toolkit
}

# Wrap file lookup and exit codes.
def "with files" [
    task: closure
    --full
    --and-exit
]: [list<path> -> int, nothing -> int] {
    let files = match [$in, $full] {
        [_ true] => (glob **/*.nu --exclude [before_v0.60/**])
        [null _] => (git diff --name-only origin/main | lines)
        [$files _] => $files
    } | where $it ends-with .nu and ($it | path exists)
    let error_count = if ($files | length) == 0 {
        print 'warning: no .nu files found!'
        0
    } else {
        $files
            | each { path expand }
            | do $task $files # run the closure with both input and param
            | math sum # it MUST return a non-empty list of ints
    }
    if $and_exit {
        exit $error_count
    } else {
        $error_count
    }
}

def "lint check" []: path -> int {
    let file = $in
    let test_methodology = $env.TEST_METHOD? | default "import-or-source"


    let diagnostics = match $test_methodology {
        "ide-check" => {
            nu --ide-check 10 $file
            | $"[($in)]"
            | from nuon
            | where type == diagnostic
            | select severity message
        }

        "import-or-source" => {
            # If any line in the file starts with `export`, then
            # we assume it is a module. Otherwise, treat it as source
            let has_exports = (open $file | $in like '(?m)^export\s')
            if $has_exports {
                # treat as module
                if not (nu-check --as-module $file) {
                    do { nu --no-config-file --commands $"use '($file)'" }
                    | complete
                    | [[severity message]; [$in.exit_code $in.stderr]]
                    | where severity != 0
                }
            } else {
                if not (nu-check $file) {
                    do { nu --no-config-file --commands $"source '($file)'" }
                    | complete
                    | [[severity message]; [$in.exit_code $in.stderr]]
                    | where severity != 0
                }
            }
        }

        _ => { error make { msg: "Invalid TEST_METHOD"}}
    }
    let error_count = $diagnostics | length
    if $error_count == 0 {
        print $"lint: ✔ ($file) is ok"
    } else {
        print $"lint: ❌ ($file) has errors:\n($diagnostics | table)"
    }
    $error_count
}

# Check that all the files parse.
#
# Input:
#   Optional file paths to check or infer them from Git
export def lint [
    --full # Check all files instead of input
    --and-exit # Exit with error count
]: [list<path> -> int, nothing -> int] {
    with files --full=$full --and-exit=$and_exit {
        par-each { lint check }
    }
}

# Where `examples update` takes examples from: a repository each, the files in it that are pages,
# how they are written, and what a module with examples of it says of them (nothing for CC0). The
# first three are the sheets of commands cheat.sh serves, and navi's are the fourth.
const EXAMPLE_SOURCES = [
    [repository pages format credit];
    [https://github.com/tldr-pages/tldr "pages/*/*.md" tldr "tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0"]
    [https://github.com/chubin/cheat.sheets "sheets/*" cheat "cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license"]
    [https://github.com/cheat/cheatsheets "*" cheat null]
    [https://github.com/denisidoro/cheats "**/*.cheat" navi null]
]

# How a module's comment on where some of its examples are from starts.
const CREDIT = "# Some examples are from "

# A line of an `@example` with its code in a string, as `examples update` writes them.
const IMPORTED = r##'^\s*@example\s+("[^"\\]*"|'[^']*'|r#'.*'#)\s+("[^"\\]*"|'[^']*'|r#'.*'#)\s*$'##

# Bring the examples of the modules up to date with tldr pages, the cheat sheets of cheat.sh and
# navi's: each goes to the extern its code starts with as an `@example`, so `git checkout -b
# <branch>` goes to `git checkout`. An example from a page of one program only goes to that
# program's externs, so the page of `dvc` adds nothing to git though one of its examples runs `git
# checkout`.
#
# The examples a module has with their code in a string are the ones taken from these sources,
# and they are all written again, as the sources have them now; write your own with the code in a
# block. One whose code the module already has otherwise is left out. tldr's `{{placeholders}}`
# are written as the `<placeholders>` the prompt completes, and a choice of spellings
# (`{{[-x|--extract]}}`) as its first. A module says at its end which of its examples' sources
# ask to be named, where its first comment would not become its description.
#
# Input:
#   The modules to update (default: those of `custom-completions`).
@example "see the examples git's module would have" {
    [custom-completions/git/git-completions.nu] | toolkit examples update --dry-run
}
@example "use the checkouts a local cheat.sh keeps" {
    toolkit examples update --sources ~/.cheat.sh/upstream
}
export def "examples update" [
    --sources: path # Where the sources' repositories are cloned and pulled, one directory each named as the last part of its URL (default: `nu_scripts-examples` in `$nu.cache-dir`).
    --dry-run # List the examples each module would have, and change nothing.
]: [list<path> -> table, nothing -> table] {
    let modules = $in | default (glob custom-completions/*/*-completions.nu)
    let sources = $sources | default ($nu.cache-dir | path join nu_scripts-examples)
    let examples = $EXAMPLE_SOURCES
        | each {|source| $source | source-examples ($source | checkout $sources) }
        | flatten
        | uniq-by code
        | group-by {|ex| $ex.code | split row --regex '\s+' | first }
    $modules | each {|module|
        let text = open --raw $module
        let own = $text | lines | where {|line| not ($line starts-with $CREDIT or $line =~ $IMPORTED) } | str join "\n"
        let externs = $own | externs-of
        let taken = $externs
            | each { split row " " | first }
            | uniq
            | each {|program| $examples | get --optional $program | default [] }
            | flatten
            | where {|ex| not ($own | str contains $ex.code) }
            | insert extern {|ex| $externs | extern-of $ex.code }
            | where extern != null
            # Sheets show shell code, `$(…)` and `&&`, that nushell doesn't run: keep what parses,
            # as a call of the program, which the module's extern is (`^find`, not nushell's).
            | where {|ex| $"^($ex.code)" | nu-check }
            | where {|ex| $ex.program == null or $ex.program == ($ex.extern | split row " " | first) }
        let credits = $taken | get credit | compact | uniq | each { $"($CREDIT)($in)." }
        let body = $own | with-examples $taken
        let updated = if ($credits | is-empty) { $body } else {
            [($body | str trim --right) "" ...$credits] | str join "\n" | $"($in)\n"
        }
        if not $dry_run and $updated != $text {
            $updated | save --force $module
        }
        $taken | select extern description code | insert module $module
    } | flatten
}

# The checkout under `dir` of a source's repository: cloned the first time, pulled after.
def checkout [dir: path]: record -> path {
    let repository = $in.repository
    let path = $dir | path join ($repository | path basename)
    if ($path | path exists) {
        ^git -C $path pull --quiet --ff-only
    } else {
        mkdir $dir
        ^git clone --quiet --depth 1 $repository $path
    }
    $path
}

# The examples of a source's pages in its checkout at `path`, with the credit they need.
def source-examples [path: path]: record -> list<record<program: any, description: string, code: string, credit: any>> {
    let source = $in
    glob --no-dir ($path | path join $source.pages) | sort | each {|page|
        let text = open --raw $page
        match $source.format {
            tldr => ($text | tldr-page)
            cheat => ($text | sheet-examples ($page | path basename))
            navi => ($text | sheet-examples null)
        }
    } | flatten | insert credit $source.credit
}

# The examples of a tldr page, with the program its title names: a `- description:` line, and the
# next that is not blank in backquotes.
def tldr-page []: string -> list<record<program: string, description: string, code: string>> {
    let lines = $in | lines | each { str trim }
    let program = $lines | where $it starts-with "# " | get 0? | default "" | str substring 2.. | str trim | split row " " | first
    $lines | enumerate | each {|line|
        let code = $lines | skip ($line.index + 1) | where $it != "" | get 0? | default ""
        if not ($line.item starts-with "- " and $line.item ends-with ":") {
            null
        } else if not ($code starts-with "`" and $code ends-with "`" and ($code | str length) > 2) {
            null
        } else if ($code | str substring 1..-2 | str contains "`") {
            null
        } else {
            {
                program: $program
                description: ($line.item | str substring 2..-2 | example-description)
                code: ($code | str substring 1..-2 | from-tldr)
            }
        }
    } | compact
}

# A tldr example as the prompt writes it: `{{path/to/file}}` as `<path_to_file>`, each of
# the values of `{{file1 file2 ...}}` as one, and a choice of spellings as its first.
def from-tldr []: string -> string {
    let parts = $in | split row "{{"
    $parts | skip 1 | reduce --fold ($parts | first) {|part, out|
        let close = $part | str index-of "}}"
        if $close < 0 {
            $"($out){{($part)"
        } else {
            let inner = $part | str substring ..<$close | str trim
            let rest = $part | str substring ($close + 2)..
            let value = if ($inner starts-with "[" and $inner ends-with "]") {
                $inner | str substring 1..-2 | split row "|" | first | str trim
            } else {
                let parts = if ($inner ends-with "...") { $inner | split row --regex '\s+' | where $it != "..." } else { [$inner] }
                $parts | each {|part|
                    let words = $part | split row --regex '[^A-Za-z0-9_-]+' | where $it != ""
                    $"<(if ($words | is-empty) { 'value' } else { $words | str join '_' })>"
                } | str join " "
            }
            $"($out)($value)($rest)"
        }
    }
}

# The examples of a cheat sheet as cheat.sh, `cheat` and navi write them: `#` lines that say what
# the command lines right after them do, each line an example. A line that ends in `\` goes on in
# the next. A blank line ends what the comment says, and so do navi's lines of other kinds (`%`
# tags, `$` variables, `;` comments, `@` imports); a YAML header comes before any comment, so
# none of its lines is read.
def sheet-examples [program: any]: string -> list<record<program: any, description: string, code: string>> {
    $in
    | str replace --all --regex '\\\r?\n\s*' ' '
    | lines
    | each { str trim }
    | reduce --fold {examples: [], said: [], done: false} {|line, at|
        if ($line starts-with "#") {
            let said = if $at.done { [] } else { $at.said }
            {examples: $at.examples, said: ($said | append ($line | str substring 1.. | str trim)), done: false}
        } else if $line == "" or ($line =~ '^[%$;@]') {
            {examples: $at.examples, said: [], done: false}
        } else if ($at.said | is-empty) {
            $at
        } else {
            let description = $at.said | where $it != "" | str join " " | example-description
            let example = {program: $program, description: $description, code: $line}
            {examples: ($at.examples | append $example), said: $at.said, done: true}
        }
    }
    | get examples
    | where description != ""
}

# A source's description of an example as an example's: its first sentence, without the `[x]`
# tldr marks the letter of an option with or the `:` it ends in, and as an order, so `To e[x]tract
# an archive:` says `Extract an archive`.
def example-description []: string -> string {
    $in
    | str replace --all --regex '\[(\w)\]' '$1'
    | str replace --regex '[.!?]\s+[A-Z].*$' ''
    | str trim
    | str trim --right --char ":"
    | str trim --right --char "."
    | str replace --regex '^To ' ''
    | str capitalize
}

# The names of the externs a module declares.
def externs-of []: string -> list<string> {
    $in
    | parse --regex '(?m)^\s*export extern\s+(?:"(?<double>[^"]+)"|''(?<single>[^'']+)''|(?<bare>[^\s\[]+))'
    | each {|found| [$found.double $found.single $found.bare] | compact --empty | first }
    | uniq
}

# Of `externs`, the one with the most words that `code` starts with. A word of an extern's name
# may give other names in parentheses, as `"bun update(up)"` does.
def extern-of [code: string]: list<string> -> any {
    let words = $code | split row --regex '\s+' | where $it != ""
    $in
    | each {|name|
        let parts = $name | parse --regex '(?<word>[^\s(]+)(?:\((?<others>[^)]*)\))?'
        let fits = ($parts | length) <= ($words | length) and ($parts | enumerate | all {|part|
            let written = $words | get $part.index
            $written == $part.item.word or $written in ($part.item.others | default '' | split row --regex '[\s,]+')
        })
        if $fits { {name: $name, length: ($parts | length)} }
    }
    | sort-by --reverse length
    | get 0?.name
}

# A module's text with `examples` written as `@example`s above the first declaration of their
# extern.
def with-examples [examples: list]: string -> string {
    let by_extern = $examples | group-by extern
    let lines = $in | lines
    $lines | enumerate | reduce --fold {lines: [], done: []} {|line, at|
        let declared = $line.item
            | parse --regex '^(?<indent>\s*)export extern\s+(?:"(?<double>[^"]+)"|''(?<single>[^'']+)''|(?<bare>[^\s\[]+))'
            | get 0?
        let name = if $declared == null { null } else {
            [$declared.double $declared.single $declared.bare] | compact --empty | first
        }
        if $name != null and $name in $by_extern and $name not-in $at.done {
            let written = $by_extern | get $name | each {|ex|
                $"($declared.indent)@example ($ex.description | nu-quoted) ($ex.code | nu-quoted)"
            }
            {lines: ($at.lines | append $written | append $line.item), done: ($at.done | append $name)}
        } else {
            $at | update lines { append $line.item }
        }
    } | get lines | str join "\n" | $"($in)\n"
}

# A string as nushell reads it: in double quotes, in single quotes where it holds `"` or `\`, and
# raw where it holds `'` too.
def nu-quoted []: string -> string {
    if not ($in =~ '["\\]') {
        $'"($in)"'
    } else if not ($in | str contains "'") {
        $"'($in)'"
    } else {
        $"r#'($in)'#"
    }
}
