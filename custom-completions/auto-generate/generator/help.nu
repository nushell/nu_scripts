# Reads the option lines of `--help` output and of man pages, such as
# `-o, --output <FILE>   Write output to FILE`, followed by an indented description when the line
# has none, and the subcommands listed under a heading such as `Commands:`.

use completers.nu [is-command-word]
use spec.nu *

# The value types that Go's `flag` and `pflag` packages print after a flag name.
const GO_TYPES = [
    string strings stringArray stringToString int int32 int64 uint uint32 uint64 ints float
    float32 float64 duration bytes
]

# The flags of the command at `path` from its help text or man page, followed, with
# `read_subcommands`, by a spec without flags for each subcommand the text lists.
export def parse-help [path: list<string>, read_subcommands: bool]: string -> list {
    # ANSI stripping also drops backspaces and tabs, so overstrike and tabs go first.
    let text = $in | lines | each { str replace --all --regex '.\x08' '' | expand-tabs } | str join "\n" | ansi strip
    let lines = $text | lines | each {|line|
        let text = $line | str trim
        {indent: (($line | str length) - ($line | str trim --left | str length)), text: $text}
    }

    let in_option_section = $lines | option-sections
    let options = $lines | zip $in_option_section | each --keep-empty {|pair|
        if $pair.1 { $pair.0.text | option-line } else { null }
    }

    # A description that starts on the line below its option sits deeper than the option. Once that
    # depth is known, a line at that depth that starts with a flag is wrapped prose, such as
    # `-I is specified.`, not an option.
    let count = $lines | length
    let description_indent = 0..<([($count - 1) 0] | math max) | where {|index|
        (
            ($options | get $index) != null
            and ($options | get ($index + 1)) == null
            and ($lines | get ($index + 1) | get indent) > ($lines | get $index | get indent)
        )
    } | each {|index| $lines | get ($index + 1) | get indent }
    let description_indent = if ($description_indent | is-empty) { null } else { $description_indent | math min }
    let is_option_line = {|index|
        (
            ($options | get $index) != null
            and ($description_indent == null or ($lines | get $index | get indent) < $description_indent)
        )
    }

    # The commands a man page lists are mostly those of an interactive prompt, as in `man less` or
    # `man sftp`. git's subcommands print their man page for `--help`.
    let subcommands = if $read_subcommands and ($text | man-page-name) == null {
        $lines | subcommands $path
    } else {
        []
    }
    mut spec = new-spec $path
    for index in 0..<$count {
        let option = $options | get $index
        if $option == null or not (do $is_option_line $index) {
            continue
        }
        let line = $lines | get $index
        # The description is the rest of the line, then the deeper lines below it, up to a blank
        # line or the next option. Possible values may follow in later paragraphs.
        mut description = $option.rest
        mut block = [$option.rest]
        mut in_first_paragraph = true
        for next_index in ($index + 1)..<$count {
            let next = $lines | get $next_index
            if $next.text != "" and ($next.indent <= $line.indent or (do $is_option_line $next_index)) {
                break
            }
            $in_first_paragraph = $in_first_paragraph and $next.text != ""
            if $in_first_paragraph {
                $description += " " + $next.text
            }
            $block = ($block | append $next.text)
        }
        let flag = new-flag | merge {
            completions: {values: ($block | possible-values), dynamic: []}
            description: ($description | str trim | first-sentence)
        }
        $spec = ($spec | add-flags $option.spellings $flag)
    }
    [$spec] | append $subcommands
}

# The subcommands listed under a heading such as clap's `Commands:`, cobra's
# `Available Commands:` or gh's `CORE COMMANDS`, as specs at `path` and the subcommand's name.
# Only their names and descriptions are known: their flags are in their own help.
#
# A line of the list is a name, or names separated by commas (`build, b`), optionally followed by
# argument placeholders (`open [URI]`, `install <PKG>`), then two spaces and a description, which
# can continue on deeper lines. An alias, given after a comma or as clap's `[aliases: c]`, gets a
# spec of its own, as carapace gives it, that names its command in `alias_of`.
def subcommands [path: list<string>]: list -> list {
    mut entries = []
    mut in_section = false
    # The indent of the list's lines. A deeper line continues the description above it, up to a
    # blank line.
    mut entry_indent: any = null
    mut continues = false
    for line in $in {
        if $line.indent == 0 and $line.text != "" {
            $in_section = ($line.text | is-commands-heading)
            $entry_indent = null
            $continues = false
        } else if not $in_section or $line.text == "" {
            $continues = false
        } else if $entry_indent != null and $line.indent > $entry_indent {
            if $continues and ($entries | is-not-empty) {
                let last = ($entries | length) - 1
                $entries = ($entries | update $last {|entry| $entry | update description { $in + " " + $line.text } })
            }
        } else {
            let entry = $line.text | command-line
            if $entry != null {
                $entry_indent = $line.indent
                $entries = ($entries | append $entry)
                $continues = true
            } else {
                $continues = false
            }
        }
    }

    mut specs = []
    for entry in $entries {
        let split = $entry.description | str trim | split-aliases
        # The first name of an entry is the command, and the others are its aliases.
        mut command: any = null
        for name in ($entry.names | append $split.aliases) {
            let sub_path = $path | append $name
            if ($name | is-command-word) and not ($specs | any {|spec| $spec.path == $sub_path }) {
                $specs = ($specs | append [(new-spec $sub_path | merge {
                    description: ($split.description | first-sentence)
                    alias_of: $command
                })])
                if $command == null {
                    $command = $name
                }
            }
        }
    }
    $specs
}

# The name in the header a man page starts with, such as `GIT-STASH` in
# `GIT-STASH(1)   Git Manual   GIT-STASH(1)`, or null when the text isn't a man page.
export def man-page-name []: string -> any {
    let first = $in | lines | where {|line| ($line | str trim) != "" } | get 0?
    if $first == null {
        return null
    }
    let found = $first | str trim | split row --regex '\s+' | first | parse --regex '^(?<name>.*)\((?<section>[^(]*)\)$' | get 0?
    if $found != null and $found.name != "" and ($found.section =~ '^\d') { $found.name } else { null }
}

# Whether a heading at the start of a line introduces a list of subcommands: a heading that ends
# with `:` or is in capitals, and whose last word, before any `(...)`, is `commands` or
# `subcommands`, such as `Basic Commands (Beginner):`.
def is-commands-heading []: string -> bool {
    let line = $in
    let colon = $line ends-with ":"
    let heading = if $colon { $line | str substring ..<(($line | str length) - 1) } else { $line }
    let last = $heading | split row " (" | first | split row --regex '\s+' | where $it != "" | last 1
    ($colon or not ($line =~ '\p{Ll}')) and ($last | any {|word| ($word | str lowercase) in [commands subcommands] })
}

# A line of a list of subcommands as the names, separated by commas, and the description after
# two spaces, or null when the line doesn't start with names. When a description follows on the
# same line, names may be followed by argument placeholders such as `[OFFSET][+/-]`, `<FILE>...`,
# `{on|off}`, or `TIME`. gh ends each name with `:`, and a word that ends with `.` ends a sentence.
def command-line []: string -> any {
    let line = $in
    let at = $line | str index-of "  "
    let left = if $at < 0 { $line } else { $line | str substring ..<$at }
    let description = if $at < 0 { "" } else { $line | str substring ($at + 2).. | str trim }
    let split = $left | split-names-and-args
    if $split.args != "" and ($description == "" or not ($split.args | is-command-args)) {
        return null
    }
    let names = $split.names | split row "," | each { str trim | str trim --right --char ":" } | where $it != ""
    if ($names | is-not-empty) and ($names | all {|name| ($name | is-command-word) and not ($name ends-with ".") }) {
        {names: $names, description: $description}
    }
}

# The left column of a subcommand line as comma-separated command names and any trailing argument
# placeholders.
#
# Spaces directly after a comma separate aliases (`build, b [OPTIONS]`), while the first space
# after a word that doesn't end with a comma begins the argument placeholders
# (`metadata [KEY, ...]`).
def split-names-and-args []: string -> record {
    let tokens = $in | str trim | split row --regex '\s+' | where $it != ""
    let count = ($tokens | take while {|token| $token ends-with "," } | length) + 1
    {
        names: ($tokens | first ([$count ($tokens | length)] | math min) | str join " ")
        args: ($tokens | skip $count | str join " ")
    }
}

# Whether `args` consists solely of argument placeholders after a subcommand name: delimited
# placeholders (`[OFFSET][+/-]`, `<FILE>...`, `{on|off}`, including nested delimiters such as
# `[OFFSET[+|-]]`) or uppercase placeholders (`TIME`, `UNIT…`, `UNIT|PATH...`, `KEY=VALUE`).
def is-command-args []: string -> bool {
    mut rest = $in | str trim
    if $rest == "" {
        return false
    }
    while $rest != "" {
        let after = $rest | consume-delimited | default ($rest | consume-uppercase)
        if $after == null {
            return false
        }
        $rest = if ($after starts-with "...") {
            $after | str substring 3..
        } else if ($after starts-with "…") {
            $after | str substring ("…" | str length)..
        } else {
            $after
        }
        # Placeholders can be joined directly (`[OFFSET][+/-]`) or by `=`, `|`, `:`, or `..`
        # (`<key>=<value>`, `UNIT|PATH...`, `<from>..<to>`), provided another placeholder follows.
        let joined = if ($rest starts-with "..") {
            $rest | str substring 2..
        } else if ($rest =~ '^[=|:]') {
            $rest | str substring 1..
        } else {
            null
        }
        if $joined != null {
            if $joined == "" or ($joined =~ '^\s') {
                return false
            }
            $rest = $joined
        } else if ($rest =~ '^\s') {
            $rest = ($rest | str trim --left)
        } else if $rest != "" and not ($rest =~ '^[\[<{]') {
            return false
        }
    }
    true
}

# What follows one balanced `[...]`, `<...>`, or `{...}` placeholder at the start of the text, or
# null.
def consume-delimited []: string -> any {
    let text = $in
    let pair = match ($text | str substring ..<1) {
        "[" => ["[" "]"]
        "<" => ["<" ">"]
        "{" => ["{" "}"]
        _ => { return null }
    }
    mut depth = 0
    mut at = 0
    for c in ($text | split chars) {
        if $c == $pair.0 {
            $depth += 1
        } else if $c == $pair.1 {
            $depth -= 1
            if $depth == 0 {
                let inside = $text | str substring 1..<$at | str trim
                return (if $inside == "" { null } else { $text | str substring ($at + ($c | str length)).. })
            }
        }
        $at += ($c | str length)
    }
    null
}

# What follows one uppercase argument placeholder such as `URI`, `FILE`, or `OFFSET` at the start
# of the text, or null.
def consume-uppercase []: string -> any {
    let text = $in
    let word = $text | parse --regex '^(?<word>[A-Z0-9_-]*)' | get 0.word
    if $word != "" and ($word =~ '^[A-Z]') and not ($word ends-with "-") {
        $text | str substring ($word | str length)..
    }
}

# A subcommand's description without clap's `[aliases: c, cp]` or `[alias: c]`, and the aliases.
def split-aliases []: string -> record {
    let description = $in
    for tag in ["[aliases: " "[alias: "] {
        let at = $description | str index-of $tag
        if $at < 0 {
            continue
        }
        let before = $description | str substring ..<$at
        let rest = $description | str substring ($at + ($tag | str length))..
        let close = $rest | str index-of "]"
        if $close < 0 {
            continue
        }
        let aliases = $rest | str substring ..<$close | split row ", " | each { str trim }
        let after = $rest | str substring ($close + 1)..
        return {
            description: ($"($before | str trim --right) ($after | str trim --left)" | str trim)
            aliases: $aliases
        }
    }
    {description: $description, aliases: []}
}

# The values clap lists for an option, as `[possible values: auto, always, never]` or as a
# `Possible values:` paragraph of `- auto: ...` lines.
def possible-values []: list<string> -> list<string> {
    let block = $in
    let listed = $block | str join " " | parse --regex '\[possible values: (?<values>[^\]]*)\]' | get 0?
    if $listed != null {
        return ($listed.values | split row ", " | each { str trim })
    }
    $block
    | skip until {|line| ($line | str lowercase) == "possible values:" }
    | skip 1
    | take while {|line| ($line starts-with "- ") or ($line starts-with "* ") }
    | each {|line| $line | str substring 2.. | split row --regex '[: ]' | first }
    | where $it != ""
}

# Whether each line is in a section that lists options.
#
# Man pages and some help texts have all-caps section headings (`OPTIONS`, `DESCRIPTION`,
# `SEARCH OPTIONS:`). Prose in their other sections can start a line with a flag, so options are
# only read in sections whose heading names options, flags or the description. Text without such
# headings is read whole.
def option-sections []: list -> list<bool> {
    let lines = $in
    let is_heading = {|line|
        (
            $line.indent == 0
            and not ($line.text starts-with "-")
            and ($line.text =~ '\p{Alphabetic}')
            and not ($line.text =~ '\p{Ll}')
        )
    }
    if not ($lines | any {|line| do $is_heading $line }) {
        return ($lines | each { true })
    }
    $lines | reduce --fold {in_section: false, out: []} {|line, at|
        if (do $is_heading $line) {
            let in_section = ["OPTION" "FLAG" "DESCRIPTION"] | any {|name| $line.text | str contains $name }
            {in_section: $in_section, out: ($at.out | append false)}
        } else {
            {in_section: $at.in_section, out: ($at.out | append $at.in_section)}
        }
    } | get out
}

# The text up to and including its first `. `, which is enough for a `#` comment.
def first-sentence []: string -> string {
    let text = $in
    let end = $text | str index-of ". "
    if $end < 0 { $text } else { $text | str substring ..$end }
}

# The spec with the flags of one option line, as copies of `flag`; when one takes an optional
# value, all of them take it `=`-attached.
def add-flags [spellings: list, flag: record]: record -> record {
    let spec = $in
    let longs = {|spellings| $spellings | where {|spelling| $spelling.long } | get name }
    let shorts = {|spellings| $spellings | where {|spelling| not $spelling.long } | get name }
    let negated = $spellings | where negates != null
    let named = $spellings | where negates == null
    if ($spellings | any {|spelling| $spelling.value.kind == optional }) {
        # `--no-name` is a flag of its own, not another name of the flag it turns off.
        let spec = $spec | add-optional (do $longs $named) (do $shorts $named) $flag
        return ($negated | reduce --fold $spec {|spelling, spec| $spec | add-optional [$spelling.name] [] $flag })
    }
    let arg = $spellings | where value.kind == required | get 0?.value.shape
    # Values only complete a flag that takes one.
    let completions = if $arg != null { $flag.completions } else { ({values: [], dynamic: []}) }
    let spec = $spec | add-names (do $longs $named) (do $shorts $named) ($flag | merge {arg: $arg, completions: $completions})
    # `--no-name` is a switch of its own, described by the flag it turns off.
    $negated | reduce --fold $spec {|spelling, spec|
        $spec | add-names [$spelling.name] [] (new-flag | merge {description: $"Opposite of --($spelling.negates)."})
    }
}

# An option line as its flag spellings and the description that follows them, or null when the
# line doesn't start with a flag.
#
# A spelling is `{name, long, value, negates}`: the name without its dashes, whether it is a long
# name, the value as `{kind: none}`, `{kind: required, shape}` or `{kind: optional}`, and for
# `--no-name` from `--[no-]name`, the flag it turns off.
def option-line []: string -> any {
    mut spellings = []
    mut rest = $in
    while ($rest starts-with "-") {
        # `-?`, which dotnet lists before `-h, --help`, is a name an extern can't declare, so it is
        # left out rather than taking the line's `--help` with it.
        let question = ($rest starts-with "-?") and (($rest | str substring 2..) =~ '^([,| ]|$)')
        let parsed = if $question {
            {spellings: [], rest: ($rest | str substring 2..)}
        } else {
            $rest | spelling-at
        }
        if $parsed == null {
            return null
        }
        $spellings = ($spellings | append $parsed.spellings)
        $rest = $parsed.rest
        # Spellings are separated by `, `, ` | ` or a single space.
        let separated = $rest | str replace --regex '^[,| ]+' ''
        if ($separated starts-with "-") and not ($rest starts-with "  ") {
            $rest = $separated
        } else {
            break
        }
    }
    if ($spellings | is-empty) {
        return null
    }
    let rest = $rest | str trim
    # A single word after the flags, with nothing after it, names the value (`-D format`).
    let last = ($spellings | length) - 1
    if $rest != "" and not ($rest =~ '\s') and ($spellings | get $last | get value.kind) == none {
        return {
            spellings: ($spellings | update $last {|spelling| $spelling | update value ({kind: required, shape: string}) })
            rest: ""
        }
    }
    {spellings: $spellings, rest: $rest}
}

# The spellings of the flag at the start of the text and the text after it, or null. `--[no-]name`
# gives both names.
def spelling-at []: string -> any {
    let text = $in
    let long = $text starts-with "--"
    let rest = $text | str substring (if $long { 2 } else { 1 })..
    let negatable = $rest starts-with "[no-]"
    let rest = if $negatable { $rest | str substring 5.. } else { $rest }
    let word = $rest | str replace --regex '[\s,=\[<|)][\s\S]*$' ''
    let name = $word | str replace --regex '(\.\.\.)+$' ''
    if not ($name =~ '^[\p{Alphabetic}\p{Nd}]') {
        return null
    }
    let value = $rest | str substring ($word | str length).. | value-at
    let spellings = [{name: $name, long: $long, value: $value.value, negates: null}]
    let spellings = if $negatable {
        $spellings | append {name: $"no-($name)", long: $long, value: {kind: none}, negates: $name}
    } else {
        $spellings
    }
    {spellings: $spellings, rest: ($value.rest | str replace --regex '^(\.\.\.)+' '')}
}

# The value placeholder right after a flag name, `=SIZE`, `[=WHEN]`, `[<mode>]`, ` <FILE>`, ` FILE`
# or a Go type name such as ` int`, and the text after it.
def value-at []: string -> record {
    let text = $in
    if ($text starts-with "[") {
        let rest = $text | str substring 1..
        let close = $rest | str index-of "]"
        let end = if $close < 0 { $rest | str length } else { $close + 1 }
        return {value: {kind: optional}, rest: ($rest | str substring $end..)}
    }
    if ($text starts-with "=") {
        let rest = $text | str substring 1..
        let word = $rest | str replace --regex '\s[\s\S]*$' ''
        return {value: {kind: required, shape: ($word | value-shape)}, rest: ($rest | str substring ($word | str length)..)}
    }
    if ($text starts-with " <") or ($text starts-with "<") {
        let rest = $text | str substring (if ($text starts-with " <") { 2 } else { 1 })..
        let close = $rest | str index-of ">"
        let end = if $close < 0 { $rest | str length } else { $close }
        return {
            value: {kind: required, shape: ($rest | str substring ..<$end | value-shape)}
            rest: (if $close < 0 { "" } else { $rest | str substring ($close + 1).. })
        }
    }
    if ($text starts-with " ") {
        let rest = $text | str substring 1..
        let word = $rest | str replace --regex '[\s,][\s\S]*$' ''
        let placeholder = $word != "" and ((($word =~ '^[A-Z0-9_-]+$') and ($word =~ '^[A-Z]')) or $word in $GO_TYPES)
        if $placeholder {
            return {value: {kind: required, shape: ($word | value-shape)}, rest: ($rest | str substring ($word | str length)..)}
        }
    }
    {value: {kind: none}, rest: $text}
}

# The type a value placeholder names. A directory (`<dir>`, `DIRECTORY`) gets the `directory` type,
# which completes directories.
def value-shape []: string -> string {
    let placeholder = $in
    if $placeholder in [int int32 int64 uint uint32 uint64] {
        "int"
    } else if $placeholder in [float float32 float64] {
        "number"
    } else if ($placeholder | str lowercase) in [dir directory dirname folder] {
        "directory"
    } else {
        "string"
    }
}

# Replaces tabs with spaces up to the next tab stop, every 8 columns, so indentation can be
# compared by counting spaces.
def expand-tabs []: string -> string {
    let parts = $in | split row "\t"
    $parts | skip 1 | reduce --fold ($parts | first) {|part, out|
        let width = 8 - (($out | str length --chars) mod 8)
        $out + ("" | fill --width $width) + $part
    }
}
