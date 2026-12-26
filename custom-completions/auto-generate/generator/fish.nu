# Reads a fish completion script: the top-level `complete` statements for the tool, and the `set`
# statements whose variables they use.
#
# Which subcommand a statement belongs to comes from its `-n` conditions. fish's own helpers and
# the per-tool helpers its scripts define follow a naming pattern, such as
# `__fish_seen_subcommand_from add`, `__fish_git_using_command add` and
# `__fish_git_needs_command`. A statement with a condition that doesn't fit one of those patterns
# is skipped, since it may belong to any subcommand.
#
# Values that fish computes, such as `-a '(__fish_git_remotes)'`, become nushell completers when
# they translate (see `translate-fish`). A statement that completes values without naming a flag
# or listing subcommands completes the command's arguments.

use completers.nu *
use spec.nu *

# The keywords that start a block, which `end` closes.
const BLOCKS = [function if for while begin switch]

# Names of conditions that hold when one of their arguments is the subcommand.
const SUBCOMMAND_SUFFIXES = [subcommand_from using_command using_subcommand seen_subcommand is_subcommand]

# Names of conditions that hold while no subcommand is typed yet.
const TOP_LEVEL_SUFFIXES = [
    use_subcommand needs_command needs_subcommand need_command no_subcommand no_command
    is_first_arg is_first_token
]

# Commands that fish runs itself, which have no external program. The keywords are among them, so
# a helper with `if` or `for` isn't translated.
const FISH_BUILTINS = [
    if else end for while switch case begin and or not return break continue function string
    echo printf set test math path contains count commandline argparse status functions type read
    builtin eval source set_color
]

# The stdout of the external commands as lines; their errors and exit code are ignored.
const LINES = " | complete | get stdout | lines"

# The specs of `tool` from its fish completion script, starting at the subcommand `path` (empty
# for the tool itself).
export def parse-fish [tool: string, path: list<string>]: string -> list {
    let statements = $in | statements
    let fish = {tool: $tool, functions: ($statements | functions)}
    mut variables: record = {}
    mut specs = [(new-spec [])]
    mut depth = 0
    for statement in $statements {
        let words = $statement | fish-words
        if ($words | is-empty) {
            continue
        }
        let first = $words | first
        if $first in $BLOCKS {
            $depth += 1
        } else if $first == "end" {
            $depth = ([($depth - 1) 0] | math max)
        } else if $first == "set" and $depth == 0 {
            let args = $words | skip 1 | skip while {|word| $word starts-with "-" }
            if ($args | is-not-empty) {
                $variables = ($variables | upsert ($args | first) ($args | skip 1))
            }
        } else if $first == "complete" and $depth == 0 {
            let complete = $words | skip 1 | complete-options $variables
            if $complete.command == $tool {
                $specs = ($specs | add-complete $complete $variables $fish)
            }
        }
    }
    let length = $path | length
    $specs | where {|spec| ($spec.path | first $length) == $path }
}

# The options of one `complete` statement that matter for a signature, read like fish's `complete`
# builtin reads them: short options may be grouped (`-xa args`) and long options may use `=`
# (`--long-option=name`).
#
# `olds` are single-dash long options (`-o name`), declared as `-name`, `substitutions`
# the insides of the command substitutions among the arguments, such as `__fish_git_remotes` for
# `-a '(__fish_git_remotes)'`, and `ignored` is set by `-e` (erase) and `-C` (complete a command
# line), which don't add completions.
def complete-options [variables: record]: list<string> -> record {
    let args = $in
    let count = $args | length
    mut complete: record = {
        command: null
        shorts: []
        longs: []
        olds: []
        arguments: []
        substitutions: []
        description: ""
        requires_value: false
        conditions: []
        ignored: false
    }
    mut i = 0
    while $i < $count {
        let arg = $args | get $i
        $i += 1
        mut option: any = null
        mut value: any = null
        if ($arg starts-with "--") {
            let long = $arg | str substring 2..
            let equals = $long | str index-of "="
            if $equals >= 0 {
                $option = ($long | str substring ..<$equals | long-to-short)
                $value = ($long | str substring ($equals + 1)..)
            } else {
                $option = ($long | long-to-short)
            }
        } else if ($arg starts-with "-") and $arg != "-" {
            # Options without a value, then at most one that takes the rest or the next word.
            let group = $arg | str substring 1..
            mut found = false
            mut at = 0
            for c in ($group | split chars) {
                if ($c | takes-value) {
                    let rest = $group | str substring ($at + ($c | str length))..
                    $option = $c
                    $value = if $rest == "" { null } else { $rest }
                    $found = true
                    break
                }
                $complete = ($complete | set-switch $c)
                $at += ($c | str length)
            }
            if not $found {
                continue
            }
        } else {
            # `complete git ...` names the command without `-c`.
            if $complete.command == null {
                $complete.command = $arg
            }
            continue
        }

        if $option == null {
            continue
        }
        if not ($option | takes-value) {
            $complete = ($complete | set-switch $option)
            continue
        }
        if $value == null and $i < $count {
            $value = ($args | get $i)
            $i += 1
        }
        if $value == null {
            continue
        }
        match $option {
            "c" => { $complete.command = $value }
            "s" => { $complete.shorts = ($complete.shorts | append $value) }
            "l" => { $complete.longs = ($complete.longs | append $value) }
            "o" => { $complete.olds = ($complete.olds | append $value) }
            "a" => {
                let found = $value | fish-arguments $variables
                $complete.arguments = ($complete.arguments | append $found.values)
                $complete.substitutions = ($complete.substitutions | append $found.substitutions)
            }
            "d" => { $complete.description = $value }
            "n" => { $complete.conditions = ($complete.conditions | append $value) }
            _ => {}
        }
    }
    $complete
}

def set-switch [option: string]: record -> record {
    match $option {
        "r" | "x" => ($in | update requires_value true)
        "e" | "C" => ($in | update ignored true)
        _ => $in
    }
}

# The short name of a `complete` option that matters here, from its long name, or null.
def long-to-short []: string -> any {
    match $in {
        "command" => "c"
        "short-option" => "s"
        "long-option" => "l"
        "old-option" => "o"
        "arguments" => "a"
        "description" => "d"
        "condition" => "n"
        "require-parameter" => "r"
        "exclusive" => "x"
        "erase" => "e"
        "do-complete" => "C"
        "path" => "p"
        "wraps" => "w"
        _ => null
    }
}

# Whether the `complete` option takes a value.
def takes-value []: string -> bool {
    $in in [c p s l o a d w n]
}

# The specs with the flags a statement declares, the subcommands it lists or the values of the
# command's arguments.
def add-complete [complete: record, variables: record, fish: record]: list -> list {
    let specs = $in
    if $complete.ignored {
        return $specs
    }
    let position = position-of $complete.conditions $variables
    if $position == null {
        return $specs
    }
    let declares_flags = (
        ($complete.shorts | is-not-empty) or ($complete.longs | is-not-empty) or ($complete.olds | is-not-empty)
    )
    let translated = $complete.substitutions | each {|substitution| translate-fish $substitution $fish }
    let dynamic = $translated | where shared == dynamic | each { get dynamic }
    $position.paths | reduce --fold $specs {|path, specs|
        if $declares_flags {
            # The `-a` words of a flag that takes a value are the values it accepts.
            let arg = if not $complete.requires_value {
                null
            } else if ({shared: directory} in $translated) {
                "directory"
            } else {
                "string"
            }
            let completions = if $complete.requires_value {
                {values: $complete.arguments, dynamic: $dynamic}
            } else {
                {values: [], dynamic: []}
            }
            let flag = new-flag | merge {arg: $arg, completions: $completions, description: $complete.description}
            $specs | update-spec $path {|spec|
                $complete.olds
                | reduce --fold $spec {|old, spec| $spec | add-names [] [$old] $flag }
                | add-names $complete.longs $complete.shorts $flag
            }
        } else if not $position.lists_subcommands {
            $specs | update-spec $path {|spec|
                $spec | update args { extend-completions {values: $complete.arguments, dynamic: $dynamic} }
            }
        } else {
            $complete.arguments | where { is-command-word } | reduce --fold $specs {|word, specs|
                $specs | update-spec ($path | append $word) {|spec|
                    if $spec.description == "" { $spec | update description $complete.description } else { $spec }
                }
            }
        }
    }
}

# Where a statement applies, from its conditions: the subcommand paths, empty for the tool itself,
# and whether the statement completes the subcommand name itself, so its `-a` words are
# subcommands rather than values. Null when a condition doesn't fit a known pattern.
def position-of [conditions: list<string>, variables: record]: nothing -> any {
    mut paths = [[]]
    mut lists_subcommands = false
    # `a && b`, `a; and b` and several `-n` options all mean that every part holds.
    let parts = $conditions
        | each { split row --regex '[&;]' }
        | flatten
        | each { str trim | str replace --regex '^(and )+' '' | str trim }
        | where $it != ""
    for part in $parts {
        mut words = $part | fish-expand $variables
        mut negated = ($words | get 0?) == "not"
        if $negated {
            $words = ($words | skip 1)
        }
        if ($words | is-empty) {
            continue
        }
        let function = $words | first
        let args = $words | skip 1
        let suffix = $SUBCOMMAND_SUFFIXES | where {|suffix| $function ends-with $suffix } | get 0?
        let is_sub_pattern = $suffix != null
        # `__fish_git_not_using_command add` holds outside `add`, like `not ...`.
        if $is_sub_pattern and ($function | str substring ..<(($function | str length) - ($suffix | str length)) | str ends-with "not_") {
            $negated = true
        }

        if $negated {
            # `not __fish_seen_subcommand_from add rm` means no subcommand is typed yet.
            $lists_subcommands = $lists_subcommands or $is_sub_pattern
        } else if ($args | is-empty) and ($TOP_LEVEL_SUFFIXES | any {|suffix| $function ends-with $suffix }) {
            $lists_subcommands = true
        } else if $is_sub_pattern and ($args | is-not-empty) and ($args | all { is-command-word }) {
            let current = $paths
            $paths = ($current | reduce --fold [] {|path, extended| $extended ++ ($args | each {|arg| [($path | append $arg)] } | flatten) })
        } else {
            return null
        }
    }
    {paths: $paths, lists_subcommands: $lists_subcommands}
}

# The text of `-a` as the values it lists and the insides of its command substitutions. `$name`
# words are replaced with the values of that variable, and other words that expand are dropped.
def fish-arguments [variables: record]: string -> record {
    $in | fish-tokens | reduce --fold {values: [], substitutions: []} {|word, found|
        if ($word.text starts-with "$") {
            $found | update values { append (variable ($word.text | str substring 1..) $variables) }
        } else if $word.expands and ($word.text starts-with "(") and ($word.text ends-with ")") {
            $found | update substitutions { append ($word.text | str substring 1..<(($word.text | str length) - 1)) }
        } else if not $word.expands and ($word.text | candidate) != "" {
            $found | update values { append ($word.text | candidate) }
        } else {
            $found
        }
    }
}

# A candidate without the description fish allows after a tab: `add\tAdd files`. The tab is a tab
# character when the word was unquoted, and `\t` when it was quoted.
def candidate []: string -> string {
    $in | split row '\t' | first | split row "\t" | first
}

# The values of the variable `$name`. Command substitutions that `set` recorded are dropped, as are
# variables the script doesn't set.
def variable [name: string, variables: record]: nothing -> list<string> {
    $variables
    | get -o $name
    | default []
    | where {|value| not ($value | str contains "(") }
    | each { candidate }
    | where $it != ""
}

# The helper functions a script defines at its top level, as their statements, by name.
def functions []: list<string> -> record {
    mut functions: record = {}
    mut name: any = null
    mut body = []
    mut depth = 0
    for statement in $in {
        let words = $statement | fish-words
        if ($words | is-empty) {
            continue
        }
        let first = $words | first
        if $first == "function" and $depth == 0 {
            $name = ($words | get 1?)
            $body = []
            $depth += 1
            continue
        } else if $first in $BLOCKS {
            $depth += 1
        } else if $first == "end" {
            $depth = ([($depth - 1) 0] | math max)
            if $depth == 0 {
                if $name != null {
                    $functions = ($functions | upsert $name $body)
                    $name = null
                }
                continue
            }
        }
        if $name != null {
            $body = ($body | append $statement)
        }
    }
    $functions
}

# The words of `text`, split as fish does, with each `$name` word replaced by the values of that
# variable. Command substitutions are dropped, as are variables the script doesn't set.
def fish-expand [variables: record]: string -> list<string> {
    $in | fish-words | each {|word|
        if ($word starts-with "$") {
            variable ($word | str substring 1..) $variables
        } else if ($word | str contains "(") {
            []
        } else {
            [($word | candidate)]
        }
    } | flatten
}

# The statements of the script, with `\` line continuations joined. A line holds several
# statements when they are separated by `;`, as in `function f; ...; end`.
def statements []: string -> list<string> {
    let joined = $in | lines | reduce --fold {lines: [], current: ""} {|line, at|
        let line = $line | str trim
        let backslashes = ($line | str length) - ($line | str trim --right --char '\' | str length)
        if $backslashes mod 2 == 1 {
            {lines: $at.lines, current: ($at.current + ($line | str substring ..<(($line | str length) - 1)) + " ")}
        } else {
            {lines: ($at.lines | append ($at.current + $line)), current: ""}
        }
    }
    $joined.lines | append $joined.current | each { split-statements } | flatten
}

# A line split at each `;` that ends a statement: outside quotes and command substitutions, and
# before a comment.
def split-statements []: string -> list<string> {
    let line = $in
    let chars = $line | split chars
    let count = $chars | length
    mut statements = []
    mut start = 0
    mut quote: any = null
    mut parens = 0
    mut word_start = true
    mut i = 0
    mut at = 0
    while $i < $count {
        let c = $chars | get $i
        $i += 1
        let index = $at
        $at += ($c | str length)
        if $c == '\' {
            if $i < $count {
                $at += ($chars | get $i | str length)
                $i += 1
            }
        } else if $quote != null and $c == $quote {
            $quote = null
        } else if $quote != null {
        } else if $c == "'" or $c == '"' {
            $quote = $c
        } else if $c == "(" {
            $parens += 1
        } else if $c == ")" {
            $parens = ([($parens - 1) 0] | math max)
        } else if $c == "#" and $word_start and $parens == 0 {
            break
        } else if $c == ";" and $parens == 0 {
            $statements = ($statements | append ($line | str substring $start..<$index | str trim))
            $start = $index + 1
        }
        $word_start = ($c =~ '^\s$') or $c == ";"
    }
    $statements | append ($line | str substring $start.. | str trim)
}

# A statement split into words the way fish does, removing quotes and escapes. `$name` and
# `(command)` are kept as written, and a `#` or `;` outside quotes ends the statement.
export def fish-words []: string -> list<string> {
    $in | fish-tokens | each { get text }
}

# `fish-words`, each a record of its `text` and whether fish `expands` it: whether it has unquoted
# syntax that fish expands, `$`, `(`, `*`, `?`, `{`, a leading `~`, or a `|` between commands, which
# is a word of its own.
export def fish-tokens []: string -> list<record<text: string, expands: bool>> {
    let chars = $in | split chars
    let count = $chars | length
    mut words = []
    mut word = ""
    mut in_word = false
    mut expands = false
    mut parens = 0
    mut i = 0
    while $i < $count {
        let c = $chars | get $i
        $i += 1
        if ($c == "'" or $c == '"') and $parens > 0 {
            # A command substitution is kept as written, quotes and all, to be read again.
            $word += $c
            while $i < $count {
                let q = $chars | get $i
                $i += 1
                $word += $q
                if $q == $c {
                    break
                }
                if $q == '\' and $i < $count {
                    $word += ($chars | get $i)
                    $i += 1
                }
            }
        } else if $c == "'" or $c == '"' {
            $in_word = true
            while $i < $count {
                let q = $chars | get $i
                $i += 1
                if $q == $c {
                    break
                } else if $q == '\' {
                    if $i < $count {
                        let e = $chars | get $i
                        $i += 1
                        if $e == $c or $e == '\' or ($c == '"' and $e == '$') {
                            $word += $e
                        } else {
                            $word += '\' + $e
                        }
                    } else {
                        $word += '\'
                    }
                } else if $q == '$' and $c == '"' {
                    # fish expands variables inside double quotes.
                    $expands = true
                    $word += $q
                } else {
                    $word += $q
                }
            }
        } else if $c == '\' {
            $in_word = true
            if $i < $count {
                let e = $chars | get $i
                $i += 1
                if $e in [" " "'" '"' '\' '$' "(" ")" ";" "#" "|"] {
                    $word += $e
                } else if $e == "t" {
                    $word += "\t"
                } else if $e == "n" {
                    $word += "\n"
                } else {
                    $word += '\' + $e
                }
            }
        } else if $c == "(" {
            $in_word = true
            $expands = true
            $parens += 1
            $word += $c
        } else if $c == ")" {
            $parens = ([($parens - 1) 0] | math max)
            $word += $c
        } else if $parens > 0 {
            $word += $c
        } else if $c == "#" and not $in_word {
            break
        } else if $c == ";" {
            break
        } else if $c == "|" {
            if $in_word {
                $words = ($words | append {text: $word, expands: $expands})
                $in_word = false
            }
            $words = ($words | append {text: "|", expands: true})
            $word = ""
            $expands = false
        } else if ($c =~ '^\s$') {
            if $in_word {
                $words = ($words | append {text: $word, expands: $expands})
                $word = ""
                $expands = false
                $in_word = false
            }
        } else {
            if $c in ['$' "*" "?" "{"] or ($c == "~" and not $in_word) {
                $expands = true
            }
            $in_word = true
            $word += $c
        }
    }
    if $in_word {
        $words = ($words | append {text: $word, expands: $expands})
    }
    $words
}

# Translates the inside of a fish command substitution, such as `__fish_git_remotes` or
# `git tag --list | string replace -r '^v' ''`, into what it completes (see `completers.nu`), or
# null when it needs fish itself.
#
# Two kinds translate: the shared helpers most tools use, and substitutions that run one command,
# perhaps through a one-line helper of the script and filtered with `string replace`,
# `string match` or `string split`. Anything else, such as code that reads fish's command line or
# loops over variables, isn't translated, and the extern's `@complete external` completes that
# argument instead.
export def translate-fish [substitution: string, fish: record]: nothing -> any {
    let words = $substitution | fish-tokens
    let shared = if ($words | is-empty) { null } else { fish-shared ($words | first | get text) }
    if $shared != null {
        # `__fish_complete_suffix .tar` still completes files.
        let files = $shared == {shared: files}
        return (if $files or ($words | skip 1 | all {|word| not $word.expands }) { $shared } else { null })
    }
    let name = name-of $words $fish
    let pipelines = if $name == null { null } else { fish-pipelines $words $fish 0 }
    if $pipelines == null {
        return null
    }
    let body = if ($pipelines | length) == 1 {
        $"try { ($pipelines | first) } catch { [] }"
    } else {
        let each = $pipelines | each {|pipeline| $"\(try { ($pipeline) } catch { [] })" } | str join "\n        "
        $"[\n        ($each)\n    ] | flatten | uniq-by value"
    }
    {shared: dynamic, dynamic: {kind: code, name: $name, body: $body}}
}

# A name for the completer: the helper's name without its `__fish_<tool>_` prefix
# (`__fish_git_remotes` is `remotes`), or, for the tool itself, its first argument
# (`__fish_git config -l` is `config`).
def name-of [words: list, fish: record]: nothing -> any {
    if ($words | is-empty) {
        return null
    }
    let head = $words | first | get text
    let args = $words | skip 1 | each { get text }
    let runs_tool = $head == $"__fish_($fish.tool)" or $head == $fish.tool or $head == "command"
    let name = if $runs_tool {
        $args | where {|arg| $arg != $fish.tool and not ($arg starts-with "-") } | get 0? | default "values"
    } else if ($head starts-with "__fish_") {
        let rest = $head | str substring 7..
        if ($rest starts-with $fish.tool) { $rest | str substring ($fish.tool | str length).. } else { $rest }
    } else {
        $head
    }
    let name = $name | str replace --regex '^[_-]+' '' | str replace --regex '[_-]+$' '' | str replace --all "_" " "
    # The name is part of a command's name, so it must be made of command words.
    if $name != "" and ($name | split row " " | all { is-command-word }) { $name } else { "values" }
}

# The nushell pipelines a fish command line runs, each returning completion records: one for a
# single command, or one per statement of a helper function. Null when one doesn't translate.
def fish-pipelines [words: list, fish: record, depth: int]: nothing -> any {
    let commands = $words | reduce --fold [[]] {|word, commands|
        if $word.expands and $word.text == "|" {
            $commands ++ [[]]
        } else {
            $commands | update (($commands | length) - 1) { append $word }
        }
    }
    let first = $commands | first
    let filters = $commands | skip 1
    if ($first | is-empty) {
        return null
    }
    let head = $first | first
    let args = $first | skip 1

    # A helper function of the script runs its statements, if it takes no arguments here.
    let body = $fish.functions | get -o $head.text
    if $body != null and $head.text != $"__fish_($fish.tool)" {
        if ($args | is-not-empty) or ($filters | is-not-empty) or $depth > 3 {
            return null
        }
        mut pipelines = []
        for statement in $body {
            let words = $statement | fish-tokens
            if ($words | is-empty) {
                continue
            }
            let more = fish-pipelines $words $fish ($depth + 1)
            if $more == null {
                return null
            }
            $pipelines = ($pipelines ++ $more)
        }
        return (if ($pipelines | is-empty) { null } else { $pipelines })
    }

    # `__fish_git` and `command git` run git.
    if $head.text == "command" and ($args | is-empty) {
        return null
    }
    let program = if $head.text == "command" { $args | first } else { $head }
    let args = if $head.text == "command" { $args | skip 1 } else { $args }
    if ($program.text starts-with "__fish_") and ($program.text | str substring 7..) != $fish.tool {
        return null
    }
    if not ($program.text starts-with "__fish_") and ($program.text in $FISH_BUILTINS or $program.expands) {
        return null
    }
    let program = if ($program.text starts-with "__fish_") { $fish.tool } else { $program.text }

    # External filters such as `| grep x` run on the command's output; once a `string` filter runs,
    # the output is nushell's lines.
    let external = $args | external-args
    if $external == null {
        return null
    }
    mut code = $"^($program)($external)"
    mut lines = false
    for filter in $filters {
        if ($filter | is-empty) {
            return null
        }
        let filter_head = $filter | first
        let filter_args = $filter | skip 1
        if $filter_head.text == "string" {
            if not $lines {
                $code += $LINES
                $lines = true
            }
            let translated = $filter_args | string-filter
            if $translated == null {
                return null
            }
            $code += $translated
        } else if not $lines and not $filter_head.expands and $filter_head.text not-in $FISH_BUILTINS {
            let more = $filter_args | external-args
            if $more == null {
                return null
            }
            $code += $" | ^($filter_head.text)($more)"
        } else {
            return null
        }
    }
    if not $lines {
        $code += $LINES
    }
    [$"($code) | nu-complete ($fish.tool) records"]
}

# The arguments of an external command as nushell words, or null when one expands in fish.
# Redirections such as `2>/dev/null` are dropped: the completer reads only stdout.
def external-args []: list -> any {
    mut out = ""
    for arg in $in {
        if ($arg.text | is-redirection) {
            continue
        }
        if $arg.expands {
            return null
        }
        $out += " "
        # An external command's flags, such as `--get-regexp`, need no quotes.
        let name = $arg.text | str replace --regex '^-+' ''
        if $name != "" and ($name | str length) < ($arg.text | str length) and ($name | nu-word) == $name {
            $out += $arg.text
        } else {
            $out += ($arg.text | nu-word)
        }
    }
    $out
}

def is-redirection []: string -> bool {
    let word = $in | str replace --regex '^[0-9&]+' ''
    ($word starts-with ">") or ($word starts-with "<")
}

# A fish `string` command as a nushell filter on the lines, or null for one that doesn't
# translate.
def string-filter []: list -> any {
    let args = $in
    if ($args | is-empty) or ($args | any {|arg| $arg.expands }) {
        return null
    }
    let subcommand = $args | first | get text
    let rest = $args | skip 1 | each { get text } | where $it != "--"
    let options = $rest | where {|arg| ($arg starts-with "-") and ($arg | str length) > 1 }
    let operands = $rest | where {|arg| not (($arg starts-with "-") and ($arg | str length) > 1) }
    let has = {|flag|
        $options | any {|option|
            if ($option starts-with "--") {
                $option | str substring 2.. | str starts-with $flag
            } else {
                $option | str substring 1.. | str contains $flag
            }
        }
    }
    # `-i` ignores case, `-q` prints nothing, `-n` prints positions and `-m` limits matches.
    if (do $has "i") or (do $has "q") or (do $has "n") or (do $has "m") {
        return null
    }
    match [$subcommand ($operands | length)] {
        ["replace" 2] => {
            let pattern = $operands | first
            let regex = do $has "r"
            let filtered = if not (do $has "f") {
                ""
            } else if $regex {
                $" | where $it =~ ($pattern | nu-word)"
            } else {
                $" | where \($it | str contains ($pattern | nu-word))"
            }
            let all = if (do $has "a") { " -a" } else { "" }
            let regex_flag = if $regex { " -r" } else { "" }
            $"($filtered) | str replace($all)($regex_flag) ($pattern | nu-word) ($operands | last | nu-replacement)"
        }
        ["match" 1] => {
            let regex = do $has "r"
            let inverted = do $has "v"
            # `string match -r` without `-v` prints the matching part, not the line.
            if $regex and not $inverted {
                return null
            }
            let pattern = if $regex { $operands | first } else { $operands | first | glob-to-regex }
            let operator = if $inverted { "!~" } else { "=~" }
            $" | where $it ($operator) ($pattern | nu-word)"
        }
        ["split" 1] => {
            if ($options | is-not-empty) {
                return null
            }
            $" | each { split row ($operands | first | nu-word) } | flatten"
        }
        ["trim" 0] => " | str trim"
        _ => null
    }
}

# A fish glob pattern, as used by `string match`, as an anchored regex.
def glob-to-regex []: string -> string {
    let body = $in | split chars | each {|c|
        match $c {
            "*" => ".*"
            "?" => "."
            _ => (if $c in ['\' "." "+" "(" ")" "[" "]" "{" "}" "|" "^" "$"] { '\' + $c } else { $c })
        }
    } | str join
    $"^($body)$"
}

# A replacement of `string replace`, in which `\t` and `\n` are a tab and a newline, as a nushell
# string.
def nu-replacement []: string -> string {
    let chars = $in | split chars
    let count = $chars | length
    mut out = '"'
    mut i = 0
    while $i < $count {
        let c = $chars | get $i
        $i += 1
        if $c == '\' {
            if $i < $count {
                let next = $chars | get $i
                $i += 1
                if $next == "t" {
                    $out += '\t'
                } else if $next == "n" {
                    $out += '\n'
                } else {
                    $out += '\\'
                    if $next == '"' {
                        $out += '\'
                    }
                    $out += $next
                }
            } else {
                $out += '\\'
            }
        } else if $c == '"' {
            $out += '\"'
        } else {
            $out += $c
        }
    }
    $out + '"'
}
