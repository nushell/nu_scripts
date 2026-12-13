# Reads a zsh completion function: the option specs it passes to `_arguments`, such as
# `'(-s --short)'{-s,--short}'[output in short format]'`.
#
# Which subcommand a spec belongs to comes from where it is written. zsh's own completion
# functions give each subcommand a function named `_<tool>-<subcommand>`, and the ones clap
# generates dispatch on the subcommand word with `case $line[1] in (build) ...`. Specs in any other
# function are skipped, since helper functions may be shared by several subcommands. Subcommand
# descriptions come from `name:description` entries of arrays whose name mentions commands, such
# as `commands=('build:Compile the package')`.

use completers.nu *
use spec.nu *

# The specs of `tool` from its zsh completion function, starting at the subcommand `path` (empty
# for the tool itself).
export def parse-zsh [tool: string, path: list<string>]: string -> list {
    mut walk: record = {
        tool: $tool
        specs: [(new-spec [])]
        groups: []
        braces: 0
        # The function bodies the walk is in: the subcommand path each one is for (null for a
        # helper function), and the brace depth of its body.
        functions: []
        # A function header was read, and its body starts at the next `{`: `{path}`.
        pending: null
        after_function_keyword: false
        previous_word: ""
        # The `case` statements the walk is in: whether each dispatches on a command-line word,
        # `case $line[1] in`, and where in it the walk is.
        cases: []
        # Inside the array assignment `name=( ... )`, whether `name` mentions commands.
        array: null
    }
    for token in ($in | zsh-tokens) {
        $walk = ($walk | walk-token $token)
    }

    mut specs = $walk.specs
    for group in ($walk.groups | pair-short-and-long) {
        let longs = $group.names | where {|name| $name.long } | get name
        let shorts = $group.names | where {|name| not $name.long } | get name
        for spec_path in $group.paths {
            let flag = if $group.value == optional {
                new-flag | merge {completions: $group.completions, description: $group.description}
            } else {
                let arg = if $group.value != required {
                    null
                } else if $group.directory {
                    "directory"
                } else {
                    "string"
                }
                new-flag | merge {arg: $arg, completions: $group.completions, description: $group.description}
            }
            $specs = if $group.value == optional {
                $specs | update-spec $spec_path {|spec| $spec | add-optional $longs $shorts $flag }
            } else {
                $specs | update-spec $spec_path {|spec| $spec | add-names $longs $shorts $flag }
            }
        }
    }
    let length = $path | length
    $specs | where {|spec| ($spec.path | first $length) == $path }
}

# clap writes the short and the long name of a flag as two specs, one after the other, with the
# same description. Those become one group.
def pair-short-and-long []: list -> list {
    $in | reduce --fold [] {|group, paired|
        let last = $paired | last 1 | get 0?
        let pairs = (
            $last != null
            and ($last.names | length) == 1
            and ($group.names | length) == 1
            and ($last.names | first | get long) != ($group.names | first | get long)
            and $last.paths == $group.paths
            and $last.value == $group.value
            and $last.description == $group.description
        )
        if $pairs {
            $paired | update (($paired | length) - 1) {
                merge {
                    names: ($last.names | append $group.names)
                    completions: ($last.completions | extend-completions $group.completions)
                    directory: ($last.directory or $group.directory)
                }
            }
        } else {
            $paired | append [$group]
        }
    }
}

def walk-token [token: record]: record -> record {
    let walk = $in
    match $token.kind {
        "pipe" => {
            # `|` separates the alternatives of a case pattern, as in `add|rm)`.
            let case = $walk.cases | last 1 | get 0?
            if $case != null and $case.state.kind == pattern and $case.state.text != "" {
                $walk | update cases { update (($walk.cases | length) - 1) ($case | upsert state.text ($case.state.text + "|")) }
            } else {
                $walk
            }
        }
        "arm_end" => {
            if ($walk.cases | is-empty) {
                $walk
            } else {
                let last = ($walk.cases | length) - 1
                $walk | update cases { update $last {|case| $case | upsert state ({kind: pattern, text: ""}) } }
            }
        }
        "word" => {
            let walk = $walk | walk-word $token
            match ($token.expansions | get 0?) {
                null => $walk
                $first => ($walk | upsert previous_word $first)
            }
        }
        _ => $walk
    }
}

# The walk after one word, which may start an array (`opens_array`) or end an array or a case
# pattern (`closes`).
def walk-word [token: record]: record -> record {
    let walk = $in
    let word = $token.expansions | get 0?
    if $word == null {
        return $walk
    }

    let case = $walk.cases | last 1 | get 0?
    if $case != null {
        let last = ($walk.cases | length) - 1
        let state = $case.state.kind
        if $state == subject {
            let case = $case | merge {on_word: ($word | is-word-subject), state: {kind: before_in}}
            return ($walk | update cases { update $last $case })
        }
        if $state == before_in {
            return (if $word == "in" {
                $walk | update cases { update $last ($case | upsert state ({kind: pattern, text: ""})) }
            } else {
                $walk
            })
        }
        if $state == pattern and $word != "esac" {
            let text = $case.state.text + $word
            if not $token.closes {
                return ($walk | update cases { update $last ($case | upsert state ({kind: pattern, text: $text})) })
            }
            let case = $case | upsert state ({kind: arm, names: ($text | pattern-names)})
            let walk = $walk | update cases { update $last $case }
            if not $case.on_word {
                return $walk
            }
            let paths = context $walk.functions $walk.cases | default []
            let specs = $paths | reduce --fold $walk.specs {|path, specs| $specs | ensure-spec $path }
            return ($walk | update specs $specs)
        }
    }

    if $walk.after_function_keyword {
        return ($walk | merge {after_function_keyword: false} | upsert pending {path: (function-path $walk.tool $word)})
    }
    # A function header is followed by its body, `{`.
    let pending = $walk.pending
    let walk = $walk | upsert pending null

    match $word {
        "case" => {
            return ($walk | update cases { append {on_word: false, state: {kind: subject}} })
        }
        "esac" => {
            return ($walk | update cases { drop })
        }
        "function" => {
            return ($walk | update after_function_keyword true)
        }
        "{" => {
            let braces = $walk.braces + 1
            let walk = $walk | update braces $braces
            if $pending == null {
                return $walk
            }
            let walk = if $pending.path != null and ($pending.path | is-not-empty) {
                $walk | update specs { ensure-spec $pending.path }
            } else {
                $walk
            }
            return ($walk | update functions { append {path: $pending.path, depth: $braces} })
        }
        "}" => {
            let function = $walk.functions | last 1 | get 0?
            let walk = if $function != null and $function.depth == $walk.braces {
                $walk | update functions { drop }
            } else {
                $walk
            }
            return ($walk | update braces ([($walk.braces - 1) 0] | math max))
        }
        "()" => {
            return ($walk | upsert pending {path: (function-path $walk.tool $walk.previous_word)})
        }
        _ => {}
    }
    if ($word ends-with "()") {
        let name = $word | str substring ..<(($word | str length) - 2)
        return ($walk | upsert pending {path: (function-path $walk.tool $name)})
    }

    # `name=( items... )`: the first item may follow `=(` in the same word.
    let opens = $token.opens_array and ($word | str contains "=(")
    let array = if $opens {
        let name = $word | split row "=(" | first
        ($name | str contains "command") or ($name | str contains "cmds")
    } else {
        $walk.array
    }
    let expansions = if $opens {
        $token.expansions | each {|expansion|
            let at = $expansion | str index-of "=("
            if $at < 0 { $expansion } else { $expansion | str substring ($at + 2).. }
        }
    } else {
        $token.expansions
    }
    let closes_array = $array != null and $token.closes
    let expansions = if $closes_array {
        $expansions | each {|expansion| $expansion | str replace --regex '.$' '' }
    } else {
        $expansions
    }
    let walk = $walk | upsert array $array

    let paths = context $walk.functions $walk.cases
    let walk = if $paths == null {
        $walk
    } else if $array == true {
        $walk | update specs { add-subcommands $expansions $paths }
    } else {
        $walk | add-group $expansions $paths
    }
    if $closes_array { $walk | upsert array null } else { $walk }
}

# The specs with the subcommands that `name:description` items of a commands array list.
def add-subcommands [items: list<string>, paths: list]: list -> list {
    let specs = $in
    $items | reduce --fold $specs {|item, specs|
        let at = $item | str index-of ":"
        if $at < 0 {
            return $specs
        }
        let name = $item | str substring ..<$at
        if not ($name | is-command-word) {
            return $specs
        }
        let description = $item | str substring ($at + 1).. | unescape
        $paths | reduce --fold $specs {|path, specs|
            $specs | update-spec ($path | append $name) {|spec|
                if $spec.description == "" { $spec | update description $description } else { $spec }
            }
        }
    }
}

# The walk with the option specs that one word expands to, which name one flag.
def add-group [expansions: list<string>, paths: list]: record -> record {
    let walk = $in
    # A positional spec completes the command's arguments.
    let positionals = $expansions | each { parse-positional }
    let specs = $positionals | reduce --fold $walk.specs {|completions, specs|
        $paths | reduce --fold $specs {|path, specs|
            $specs | update-spec $path {|spec| $spec | update args { extend-completions $completions } }
        }
    }
    let walk = $walk | update specs $specs
    let options = $expansions | each { parse-spec }
    if ($options | is-empty) {
        return $walk
    }
    let value = [optional required] | where {|value| $options | any {|option| $option.value == $value } } | get 0? | default none
    let completions = $options | reduce --fold {values: [], dynamic: []} {|option, completions|
        $completions | extend-completions $option.completions
    }
    let group = {
        paths: $paths
        completions: $completions
        directory: ($options | any {|option| $option.directory })
        description: ($options | get description | where $it != "" | get 0? | default "")
        names: ($options | each {|option| {name: $option.name, long: $option.long} })
        value: $value
    }
    $walk | update groups { append [$group] }
}

# The subcommand paths of the current position, or null in a helper function or a `case` arm that
# names no subcommand.
def context [functions: list, cases: list]: nothing -> any {
    let function = $functions | last 1 | get 0?
    if $function != null and $function.path == null {
        return null
    }
    mut paths = if $function == null { [[]] } else { [$function.path] }
    for case in ($cases | where {|case| $case.on_word }) {
        if $case.state.kind != arm {
            continue
        }
        if $case.state.names == null {
            return null
        }
        let names = $case.state.names
        let current = $paths
        $paths = ($current | reduce --fold [] {|path, extended| $extended ++ ($names | each {|name| [($path | append $name)] } | flatten) })
    }
    $paths
}

# The subcommand path a function completes: `_git` (or `__git`) the tool, `_git-status` a
# subcommand, and the `_tool_commands` and `_tool__sub_commands` functions of clap list the
# subcommands of the tool and of `sub`. Any other function is a helper, including
# `_make-expandVars`: subcommand names are lowercase.
def function-path [tool: string, name: string]: nothing -> any {
    let main = $"_($tool)"
    if $name == $main or $name == $"_($main)" or $name == $"($main)_commands" {
        return []
    }
    if ($name starts-with $"($main)-") {
        let sub = $name | str substring ($"($main)-" | str length)..
        return (if ($sub | is-command-word) and not ($sub =~ '[A-Z]') { [$sub] } else { null })
    }
    if not ($name starts-with $"($main)__") or not ($name ends-with "_commands") {
        return null
    }
    let inner = $name | str substring ($"($main)__" | str length)..<(($name | str length) - ("_commands" | str length))
    let path = $inner | split row "__"
    if ($path | all { is-command-word }) { $path } else { null }
}

# Whether a `case` subject is a command-line word such as `$line[1]` or `${words[2]}`.
def is-word-subject []: string -> bool {
    let subject = $in
    ["line[" "words["] | any {|array|
        let at = $subject | str index-of $array
        if $at < 0 {
            return false
        }
        let rest = $subject | str substring ($at + ($array | str length))..
        let next = $rest | str index-of $array
        let rest = if $next < 0 { $rest } else { $rest | str substring ..<$next }
        let index = $rest | split row "]" | first
        $index =~ '^\d+$'
    }
}

# The subcommand names of a case pattern such as `(build|b)`, or null when an alternative isn't a
# plain word.
def pattern-names []: string -> any {
    let names = $in | str replace --regex '^\(+' '' | str replace --regex '\)+$' '' | split row "|"
    if ($names | all { is-command-word }) { $names } else { null }
}

# An option spec of `_arguments`, or null: optional `*` and `!` marks and an exclusion list
# `(...)`, the name with how its value is attached (`-o+`, `--long=`, `--long=-`, `-o-`), a
# `[description]`, then `:message:action` for a value or `::message:action` for an optional one.
#
# A spec is `{name, long, value, completions, directory, description}`: the name without its
# dashes, whether it is long, `none`, `required` (given in the same word or the next one: `-o+`,
# `--long=`, or no mark) or `optional` (`::message`, or only allowed in the same word,
# `--long=-`, `-o-`), what its action completes, such as the values of `(always never auto)`, and
# whether its action completes directories.
#
# A word without a description or a value, such as `_arguments`'s own `-s`, isn't read as a spec,
# since it is just as likely to be another command's option.
def parse-spec []: string -> any {
    let rest = $in | skip-marks true
    if $rest == null or not ($rest starts-with "-") {
        return null
    }
    let end = $rest | str replace --regex '[\[:][\s\S]*$' '' | str length
    let name = $rest | str substring ..<$end
    let tail = $rest | str substring $end..
    if $tail == "" {
        return null
    }
    let suffix = ["=-" "=" "+" "-"] | where {|suffix|
        ($name ends-with $suffix) and (($name | str substring ..<(($name | str length) - ($suffix | str length))) =~ '[A-Za-z0-9]$')
    } | get 0?
    let attached_only = $suffix != null and ($suffix ends-with "-")
    let name = if $suffix == null { $name } else { $name | str substring ..<(($name | str length) - ($suffix | str length)) }
    let long = $name starts-with "--"
    let name = $name | str substring (if $long { 2 } else { 1 })..
    if not ($name =~ '^[A-Za-z0-9]') {
        return null
    }

    let described = if ($tail starts-with "[") {
        let inside = $tail | str substring 1..
        let end = $inside | unescaped "]"
        if $end == null {
            return null
        }
        {description: ($inside | str substring ..<$end | unescape), tail: ($inside | str substring ($end + 1)..)}
    } else {
        {description: "", tail: $tail}
    }
    let tail = $described.tail
    let value = if ($tail starts-with "::") or ($attached_only and ($tail starts-with ":")) {
        "optional"
    } else if ($tail starts-with ":") {
        "required"
    } else {
        "none"
    }
    let action = if $value == required { $tail | action } else { {completions: {values: [], dynamic: []}, directory: false} }
    {
        name: $name
        long: $long
        value: $value
        completions: $action.completions
        directory: $action.directory
        description: $described.description
    }
}

# A positional spec of `_arguments`, such as `1:branch:(main dev)` or `*:host:_hosts`, as what its
# action completes, or null for any other word.
def parse-positional []: string -> any {
    let rest = $in | skip-marks false
    if $rest == null {
        return null
    }
    let rest = $rest | str replace --regex '^\d+' ''
    if not ($rest starts-with ":") {
        return null
    }
    # `*:::message:action` takes the rest of the words; the colons only say how.
    let completions = $":($rest | str replace --regex '^:+' '')" | action | get completions
    if ($completions | completions-empty) { null } else { $completions }
}

# The text after the marks before a spec: `*`, `!` where `bang`, and exclusion lists `(...)`, or
# null when an exclusion list isn't closed.
def skip-marks [bang: bool]: string -> any {
    mut rest = $in
    loop {
        if ($rest starts-with "*") or ($bang and ($rest starts-with "!")) {
            $rest = ($rest | str substring 1..)
        } else if ($rest starts-with "(") {
            let close = $rest | str index-of ")"
            if $close < 0 {
                return null
            }
            $rest = ($rest | str substring ($close + 1)..)
        } else {
            break
        }
    }
    $rest
}

# What the action of `:message:action` completes, and whether it completes directories: the values
# of `(a b c)` or `((a\:"about a" b\:"about b"))`, or a shared function such as `_hosts`. Other
# actions, such as `->state` or a function of the tool's, complete nothing here.
def action []: string -> record {
    let tail = $in
    let nothing = {completions: {values: [], dynamic: []}, directory: false}
    if not ($tail starts-with ":") {
        return $nothing
    }
    let rest = $tail | str substring 1..
    let end = $rest | unescaped ":"
    if $end == null {
        return $nothing
    }
    let action = $rest | str substring ($end + 1)..
    if ($action starts-with "((") {
        return {completions: {values: ($action | str substring 2.. | described-values), dynamic: []}, directory: false}
    }
    if ($action starts-with "(") {
        let items = $action | str substring 1..
        let end = $items | unescaped ")" | default ($items | str length)
        let values = $items | str substring ..<$end | split row --regex '\s+' | where $it != "" | each { unescape }
        return {completions: {values: $values, dynamic: []}, directory: false}
    }
    let words = $action | split row --regex '\s+' | where $it != ""
    let shared = zsh-shared ($words | get 0? | default "")
    # `_files -/` completes directories only.
    let files = $shared == {shared: files}
    let shared = if $files and ("-/" in ($words | skip 1)) { {shared: directory} } else { $shared }
    if $shared == null {
        return $nothing
    }
    match $shared.shared {
        "directory" => {completions: {values: [], dynamic: []}, directory: true}
        "dynamic" => {completions: {values: [], dynamic: [$shared.dynamic]}, directory: false}
        _ => $nothing
    }
}

# The values of `a\:"about a" b\:"about b"))`: each item's text before its `\:`, skipping the
# description, which may be quoted and hold spaces.
def described-values []: string -> list<string> {
    let chars = $in | split chars
    let count = $chars | length
    mut values = []
    mut i = 0
    loop {
        while $i < $count and (($chars | get $i) =~ '^\s$') {
            $i += 1
        }
        if $i >= $count or ($chars | get $i) == ")" {
            return $values
        }
        mut value = ""
        while $i < $count {
            let c = $chars | get $i
            if ($c =~ '^\s$') or $c == ")" {
                break
            }
            $i += 1
            if $c == '\' and ($chars | get -o $i) == ":" {
                break
            } else if $c == '\' {
                if $i < $count {
                    $value += ($chars | get $i)
                    $i += 1
                }
            } else if $c == ":" {
                break
            } else {
                $value += $c
            }
        }
        if $value != "" {
            $values = ($values | append $value)
        }
        # The description, up to the whitespace after it.
        mut quoted = false
        while $i < $count {
            let c = $chars | get $i
            if not $quoted and (($c =~ '^\s$') or $c == ")") {
                break
            }
            $i += 1
            if $c == '"' {
                $quoted = not $quoted
            } else if $c == '\' {
                $i += 1
            }
        }
    }
    $values
}

# The byte index of the first `close` that isn't escaped with a backslash, or null.
def unescaped [close: string]: string -> any {
    mut escaped = false
    mut at = 0
    for c in ($in | split chars) {
        if $escaped {
            $escaped = false
        } else if $c == '\' {
            $escaped = true
        } else if $c == $close {
            return $at
        }
        $at += ($c | str length)
    }
    null
}

# The text without the backslashes `_arguments` uses to escape `:`, `[` and `]`.
def unescape []: string -> string {
    $in | str replace --all --regex '\\([\s\S]|$)' '$1'
}

# The lexical pieces of a zsh script, each matched where the one before it ends, by the first
# alternative that matches there: a comment, which starts where no word has (after whitespace, a
# separator or at the start), quoted text, a substitution kept as written, an escape, the end of a
# `case` arm, a separator, whitespace, a brace expansion `{a,b}`, a run of characters with no
# meaning of their own, or any one character.
const CHUNKS = r#'(?<chunk>(?:^|(?<=[\s;&|]))#[^\n]*|'[^']*'?|\$'(?:\\[\s\S]|[^'\\])*'?|"(?:\\[\s\S]|[^"\\])*"?|\$\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)?|\$\{(?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*\}?|\\[\s\S]?|;[;&|]|[\n;]|&&|\|\||[&|]|[ \t\r]+|\{[^{}'"\\$\s,]*(?:,[^{}'"\\$\s,]*)+\}|[^'"$\\#\n;&| \t\r{()]+|[\s\S])'#

# A zsh script split into words the way zsh does, removing quotes and backslashes and expanding
# unquoted `{a,b}`. Parameter expansions and command substitutions are kept as written, and `#` at
# the start of a word starts a comment.
#
# A token is `{kind: word, expansions, opens_array, closes}`, `{kind: separator}` for a newline,
# `;`, `&&`, `||` or `&`, `{kind: pipe}` for a `|` between commands or between the alternatives of
# a case pattern, or `{kind: arm_end}` for `;;`, `;&` or `;|`, which end a `case` arm. A word's
# expansions are more than one when it has an unquoted `{a,b}`. Quote removal can't tell an
# unquoted `(` or `)` from a quoted one, so a word says whether an unquoted `(` follows `name=`,
# which starts an array, and whether it ends with an unquoted `)`, which ends an array or a case
# pattern.
export def zsh-tokens []: string -> list {
    let chunks = $in | parse --regex $CHUNKS | get chunk
    mut tokens = []
    # The word being read: whether it started, the parts before `text` (plain text, or the
    # alternatives of a brace expansion), the unquoted parentheses still open, as in a case pattern
    # `(add|rm)`, whether an unquoted `(` follows `name=`, and whether the last character added is
    # an unquoted `)`.
    mut started = false
    mut parts = []
    mut text = ""
    mut parens = 0
    mut opens_array = false
    mut closes = false
    for chunk in $chunks {
        let ends_word = (
            $chunk == "\n" or ($chunk starts-with ";")
            or ($parens == 0 and (($chunk starts-with "&") or ($chunk starts-with "|") or ($chunk =~ '^[ \t\r]')))
        )
        if $ends_word {
            if $started {
                $tokens = ($tokens | append (word-token $parts $text $opens_array $closes))
            }
            $started = false
            $parts = []
            $text = ""
            $parens = 0
            $opens_array = false
            $closes = false
            if ($chunk =~ '^;[;&|]') {
                $tokens = ($tokens | append {kind: arm_end})
            } else if $chunk == "|" {
                $tokens = ($tokens | append {kind: pipe})
            } else if not ($chunk =~ '^[ \t\r]') {
                $tokens = ($tokens | append {kind: separator})
            }
            continue
        }
        if ($chunk starts-with "#") and not $started {
            # A comment, up to the end of the line.
            continue
        }
        let added = if ($chunk starts-with "'") {
            $chunk | str substring 1.. | str replace --regex "'$" ''
        } else if ($chunk starts-with "$'") {
            $chunk | str substring 2.. | str replace --regex "'$" '' | str replace --all --regex '\\([\s\S])' '$1'
        } else if ($chunk starts-with '"') {
            $chunk | str substring 1.. | str replace --regex '((?:^|[^\\])(?:\\\\)*)"$' '$1' | str replace --all --regex '\\(["\\$`])' '$1'
        } else if ($chunk starts-with "\\") {
            # A line continuation joins the lines.
            if $chunk == "\\\n" {
                continue
            }
            $chunk | str substring 1..
        } else if ($chunk =~ '^\{.*,.*\}$') {
            $started = true
            $closes = false
            $parts = ($parts | append [[$text] ($chunk | str substring 1..<(($chunk | str length) - 1) | split row ",")])
            $text = ""
            continue
        } else {
            if $chunk == "(" {
                if ($text ends-with "=") {
                    $opens_array = true
                } else {
                    $parens += 1
                }
            } else if $chunk == ")" {
                $parens = ([($parens - 1) 0] | math max)
            }
            $chunk
        }
        $started = true
        if $added != "" {
            $text += $added
            $closes = ($chunk == ")")
        }
    }
    if $started {
        $tokens = ($tokens | append (word-token $parts $text $opens_array $closes))
    }
    $tokens
}

# The token of a word: its expansions, one for each choice of its brace expansions.
def word-token [parts: list, text: string, opens_array: bool, closes: bool]: nothing -> record {
    let expansions = $parts | append [[$text]] | reduce --fold [""] {|part, expansions|
        $expansions | each {|prefix| $part | each {|alternative| $prefix + $alternative } } | flatten
    }
    {kind: word, expansions: $expansions, opens_array: $opens_array, closes: $closes}
}
