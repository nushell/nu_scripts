# The commands and flags `generate completions` reads from a source, and how they are written out
# as `extern` definitions in the completion language: a flag is spelled the way the tool spells
# it, single-dash long names (`-name`) and optional values (`--color[=]`) included.
#
# A command spec is one command or subcommand of the tool, such as `git` or `git remote add`:
#
#   path         the words of the name after the tool's own, empty for the tool itself
#   description
#   flags        its flag specs
#   skipped      flags the source lists but an `extern` can't declare (a name that is no word),
#                as the source spells them
#   args         what the command's arguments, other than flags, complete to
#   alias_of     for a subcommand that help text lists as an alias of another, such as `i` in
#                clap's `install  Install packages [aliases: i]`, the name of that command, whose
#                flags the help source gives it instead of running its `--help`
#   disputes     the flags that `merge-sources` declared as switches because the sources disagree on
#                whether they take a value: `{flag, with_value, without_value}`, the last two
#                indices into the sources `merge-sources` was given
#
# A flag spec has a `long` name, a `short` letter and a `single_dash` long name (`-name`, as
# find and java spell them, a flag of its own), any of them null; `aliases`, the other long names
# the source gives it (`--quiet` for `-q, --silent, --quiet`); `optional_value`, when its value
# is optional and only `=`-attached (`--color[=]`); `arg`, the type of its value (`string`, `int`,
# `number` or `directory`), or null for a switch; the `completions` of its value; and its
# `description`. Completions are `{values, dynamic}`: fixed values, and completers that run when
# you press Tab (see `completers.nu`).

use completers.nu *

export def new-spec [path: list<string>]: nothing -> record {
    {
        path: $path
        description: ""
        flags: []
        skipped: []
        args: {values: [], dynamic: []}
        alias_of: null
        disputes: []
    }
}

export def new-flag []: nothing -> record {
    {
        long: null
        short: null
        single_dash: null
        aliases: []
        optional_value: false
        arg: null
        completions: {values: [], dynamic: []}
        description: ""
    }
}

# The completions with the values and completers of `other` that they don't have yet.
export def extend-completions [other: record]: record -> record {
    let completions = $in
    {
        values: ($other.values | reduce --fold $completions.values {|value, values|
            if $value in $values { $values } else { $values | append $value }
        })
        dynamic: ($other.dynamic | reduce --fold $completions.dynamic {|dynamic, known|
            if $dynamic in $known { $known } else { $known | append [$dynamic] }
        })
    }
}

export def completions-empty []: record -> bool {
    ($in.values | is-empty) and ($in.dynamic | is-empty)
}

# How the source spells the flag, `--color` or `-c`, for the list of skipped flags and the names
# of completers.
export def spelling []: record -> string {
    let flag = $in
    if $flag.long != null {
        $"--($flag.long)"
    } else if $flag.short != null {
        $"-($flag.short)"
    } else if $flag.single_dash != null {
        $"-($flag.single_dash)"
    } else {
        ""
    }
}

# Whether `name` can be declared as a long flag: the parser turns it into a variable name, so it
# must be a word made of letters, digits, `-` and `_`.
def is-flag-name []: string -> bool {
    $in =~ '^[A-Za-z0-9][A-Za-z0-9_-]*$'
}

# The long names a flag of the spec already declares, its own and its aliases.
def long-names []: record -> list<string> {
    $in.flags | each {|flag| $flag.aliases | prepend $flag.long } | flatten | compact
}

# The flag with its first alias as its long name, when it has none of its own.
def promote-alias []: record -> record {
    let flag = $in
    if $flag.long == null and ($flag.aliases | is-not-empty) {
        $flag | merge {long: ($flag.aliases | first), aliases: ($flag.aliases | skip 1)}
    } else {
        $flag
    }
}

# The spec with a flag added, or recorded as skipped when an `extern` can't declare its name.
#
# A flag whose long name or short letter is already declared keeps only the part that is new,
# since a signature can't hold the same name twice. An alias that can't be declared is skipped on
# its own, one already declared is dropped, and when the long name can't be declared the first
# alias stands for the flag.
export def add-flag [flag: record]: record -> record {
    let spec = $in
    let spec = $flag.aliases | where {|alias| not ($alias | is-flag-name) } | reduce --fold $spec {|alias, spec|
        $spec | skip-name $"--($alias)"
    }
    let flag = $flag | update aliases { where { is-flag-name } }
    let flag = if $flag.long != null and not ($flag.long | is-flag-name) and ($flag.aliases | is-not-empty) {
        return ($spec | skip-name $"--($flag.long)" | add-flag ($flag | update long null | promote-alias))
    } else {
        $flag
    }
    if (
        ($flag.long != null and not ($flag.long | is-flag-name))
        or ($flag.single_dash != null and not ($flag.single_dash | is-flag-name))
        or ($flag.short != null and not ($flag.short =~ '^[A-Za-z0-9]$'))
    ) {
        return ($spec | update skipped { append ($flag | spelling) })
    }
    if $flag.single_dash != null {
        let name = $flag.single_dash
        return (if ($spec.flags | any {|f| $f.single_dash == $name }) {
            $spec
        } else {
            $spec | update flags { append [$flag] }
        })
    }
    # A name the source also lists with an optional value stays undeclared.
    let taken = $spec | long-names
    let free = {|long| ($"--($long)" not-in $spec.skipped) and $long not-in $taken }
    let long = if $flag.long != null and not (do $free $flag.long) { null } else { $flag.long }
    let aliases = $flag.aliases | where {|alias| (do $free $alias) and $alias != $long } | uniq
    let flag = $flag | merge {long: $long, aliases: $aliases} | promote-alias
    let long = $flag.long
    let short = $flag.short
    let short = if $short != null and (($"-($short)" in $spec.skipped) or ($spec.flags | any {|f| $f.short == $short })) {
        null
    } else {
        $short
    }
    if $long != null or $short != null {
        $spec | update flags { append [($flag | merge {long: $long, short: $short})] }
    } else {
        $spec
    }
}

# The spec with the flags that one entry of a source declares together, such as `-o, --output`,
# each a copy of `flag` with its names.
#
# The first long and the first short name are one flag, and the further long names are its
# aliases, `--output(-o --out)`. Further short names are flags of their own. A short name longer
# than one letter is a single-dash long option such as `-name`, a flag of its own.
export def add-names [longs: list<string>, shorts: list<string>, flag: record]: record -> record {
    let spec = $in
    let names = [{long: ($longs | get 0?), short: ($shorts | get 0?), aliases: ($longs | skip 1)}]
        | append ($shorts | skip 1 | each {|short| {long: null, short: $short, aliases: []} })
    $names | reduce --fold $spec {|name, spec|
        let letter = $name.short != null and ($name.short | split chars | length) == 1
        let spec = if $name.short != null and not $letter {
            $spec | add-flag ($flag | merge {long: null, short: null, single_dash: $name.short, aliases: []})
        } else {
            $spec
        }
        let short = if $letter { $name.short } else { null }
        if $name.long != null or $short != null or ($name.aliases | is-not-empty) {
            $spec | add-flag ($flag | merge {long: $name.long, short: $short, aliases: $name.aliases})
        } else {
            $spec
        }
    }
}

# The spec with the flags of one entry whose value is optional, written `=`-attached
# (`--color[=]`).
export def add-optional [longs: list<string>, shorts: list<string>, flag: record]: record -> record {
    let flag = $flag | merge {arg: ($flag.arg | default string), optional_value: true}
    $in | add-names $longs $shorts $flag
}

# The spec with `spelling` among the flags it can't declare.
export def skip-name [spelling: string]: record -> record {
    let spec = $in
    if $spelling in $spec.skipped { $spec } else { $spec | update skipped { append $spelling } }
}

# Whether the source gave the command any flags or arguments.
export def declares-anything []: record -> bool {
    let spec = $in
    ($spec.flags | is-not-empty) or ($spec.skipped | is-not-empty) or not ($spec.args | completions-empty)
}

# Whether the command lists a --help option.
export def lists-help []: record -> bool {
    $in.flags | any {|flag| $flag.long == "help" }
}

# Merges a flag that a later source gives for this command into the one an earlier source gave
# for the same long or short name, or adds it.
#
# The earlier flag keeps its description and names, and gains a name or values it lacked. When
# the sources disagree about whether the flag takes a value, it becomes a switch: a value after a
# switch still reaches the command, while a typed flag would take an argument that isn't its
# value.
#
# Gives the spec, and the index of the flag it merged into or added, or null when none of the
# flag's names could be declared.
def merge-flag [flag: record]: record -> record {
    let spec = $in
    # A flag with a long name is the same flag only under that name: `--size(-s)` isn't
    # `--short(-s)`, it just can't have `-s` too.
    let found = $spec.flags | enumerate | where {|known|
        if $flag.long != null {
            $known.item.long == $flag.long or $flag.long in $known.item.aliases
        } else if $flag.single_dash != null {
            $known.item.single_dash == $flag.single_dash
        } else {
            $flag.short != null and $known.item.short == $flag.short
        }
    } | get 0?
    if $found == null {
        let count = $spec.flags | length
        let added = $spec | add-flag $flag
        return {spec: $added, index: (if ($added.flags | length) > $count { $count } else { null })}
    }
    let taken = $spec | long-names
    let long_taken = $flag.long != null and $flag.long in $taken
    let short_taken = $flag.short != null and ($spec.flags | any {|f| $f.short == $flag.short })
    let known = $found.item
    let known = if $known.long == null and not $long_taken { $known | update long $flag.long } else { $known }
    let known = if $known.short == null and not $short_taken { $known | update short $flag.short } else { $known }
    let known = if $known.description == "" { $known | update description $flag.description } else { $known }
    let known = $known | update aliases {
        append ($flag.aliases | where {|alias| $alias not-in $taken and $"--($alias)" not-in $spec.skipped and ($alias | is-flag-name) }) | uniq
    }
    let known = if ($known.arg != null) != ($flag.arg != null) {
        $known | merge {arg: null, optional_value: false, completions: {values: [], dynamic: []}}
    } else if $known.arg != null {
        $known | update completions { extend-completions $flag.completions }
    } else {
        $known
    }
    {spec: ($spec | update flags { update $found.index $known }), index: $found.index}
}

# Merges the specs of several sources, in order of preference, into one set without duplicates.
#
# A command is in the result when any source has it. Its description comes from the first source
# that has one, and its flags are merged by `merge-flag`. A name any source lists as not
# declarable stays undeclared. A flag that the sources disagree on taking a value is a switch,
# recorded in `disputes`.
export def merge-sources [sources: list]: nothing -> list {
    mut merged = []
    # By command and flag index, the sources that list the flag with a value and without one.
    mut takes: record = {}
    for source in ($sources | enumerate) {
        for spec in $source.item {
            # Unlike `ensure-spec`, no parents are added: learning `git status` gives no `git`.
            let path = $spec.path
            let found = $merged | enumerate | where {|known| $known.item.path == $path } | get 0?
            let index = if $found == null { $merged | length } else { $found.index }
            if $found == null {
                $merged = ($merged | append [(new-spec $path)])
            }
            mut known = $merged | get $index
            if $known.description == "" {
                $known.description = $spec.description
            }
            for skipped in $spec.skipped {
                $known = ($known | skip-name $skipped)
            }
            for flag in $spec.flags {
                let merged_flag = $known | merge-flag $flag
                $known = $merged_flag.spec
                if $merged_flag.index != null {
                    let key = $"($index)-($merged_flag.index)"
                    let side = if $flag.arg != null { "with" } else { "without" }
                    let entry = $takes | get -o $key | default {with: [], without: []}
                    let sources = $entry | get $side
                    if $source.index not-in $sources {
                        $takes = ($takes | upsert $key ($entry | upsert $side ($sources | append $source.index)))
                    }
                }
            }
            $known.args = ($known.args | extend-completions $spec.args)
            $merged = ($merged | update $index $known)
        }
    }
    let takes = $takes
    $merged | enumerate | each {|at|
        let spec = $at.item
        let flags = $spec.flags | each {|flag|
            let flag = if $flag.long != null and ($"--($flag.long)" in $spec.skipped) { $flag | update long null } else { $flag }
            let flag = $flag | update aliases { where {|alias| $"--($alias)" not-in $spec.skipped } } | promote-alias
            if $flag.short != null and ($"-($flag.short)" in $spec.skipped) { $flag | update short null } else { $flag }
        }
        let disputes = $flags | enumerate | each {|flag|
            let entry = $takes | get -o $"($at.index)-($flag.index)"
            if (
                $entry != null and ($entry.without | is-not-empty) and ($entry.with | is-not-empty)
                and ($flag.item.long != null or $flag.item.short != null)
            ) {
                {flag: ($flag.item | spelling), with_value: $entry.with, without_value: $entry.without}
            }
        } | compact
        $spec | merge {
            flags: ($flags | where {|flag| $flag.long != null or $flag.short != null or $flag.single_dash != null })
            disputes: ($spec.disputes | append $disputes)
        }
    }
}

# The specs with one at `path`, added after those of its parents if it isn't there yet.
export def ensure-spec [path: list<string>]: list -> list {
    let specs = $in
    if ($specs | any {|spec| $spec.path == $path }) {
        return $specs
    }
    let specs = if ($path | is-empty) { $specs } else { $specs | ensure-spec ($path | drop) }
    $specs | append [(new-spec $path)]
}

# The specs with the one at `path` changed by `change`, after adding it as `ensure-spec` does.
export def update-spec [path: list<string>, change: closure]: list -> list {
    let specs = $in | ensure-spec $path
    let index = $specs | enumerate | where {|spec| $spec.item.path == $path } | first | get index
    $specs | update $index {|spec| do $change $spec }
}

# Collapses a description to one line for a `#` comment.
export def one-line []: string -> string {
    $in | split row --regex '\s+' | where $it != "" | str join " "
}

# The origins of the sources at `indices`, as `a`, `a and b` or `a, b and c`.
def list-origins [origins: list<string>, indices: list<int>]: nothing -> string {
    let names = $indices | each {|index| $origins | get -o $index } | compact
    match ($names | length) {
        0 => ""
        1 => ($names | first)
        _ => $"($names | drop | str join ', ') and ($names | last)"
    }
}

# Writes the specs as a module of `export extern` definitions, the tool itself first, after the
# completer commands they use.
#
# For a tool built with cobra (`cobra`), every extern is completed by the tool itself through its
# `__complete` command, after any fixed values a flag lists. Any other extern gets
# `@complete external`, so an argument none of its completers covers, such as a branch name, is
# completed by the external completer the user configured.
#
# With `tool_help`, no extern declares `--help`, so `tool --help` reaches the tool, which prints
# its own help, instead of showing nushell's help for the extern. A short name the source pairs
# with `--help`, such as `-h`, is declared on its own as a switch.
#
# The text works both as a module for `use` and as a script for `source` or an autoload directory.
# A module can't export an extern with its own name, so for `use` the file must be named something
# other than `tool`, such as `tool-completions.nu`.
export def render [
    tool: string
    origins: list<string>
    specs: list
    cobra: bool
    tool_help: bool
]: nothing -> string {
    mut out = if ($origins | length) == 1 {
        $"# Generated by `generate completions` from ($origins | first).\n"
    } else {
        "# Generated by `generate completions` from:\n" + ($origins | each { $"# - ($in)\n" } | str join)
    }
    $out += $"# Flags that are not declared here still reach `($tool)`."
    $out += if $cobra {
        " The tool itself completes\n# the arguments, through its `__complete` command.\n"
    } else {
        " Arguments without a completer\n# here are completed by the external completer in $env.config.completions.external.\n"
    }
    if $tool_help and ($specs | any { lists-help }) {
        $out += $"# `--help` isn't declared, so it reaches `($tool)`, which prints its own help.\n"
    }

    mut completers = new-completers $tool
    let cobra_completer = if $cobra { cobra $tool } else { null }
    let complete = if $cobra { $'@complete "($cobra_completer.name)"' } else { "@complete external" }
    if $cobra {
        $out += $cobra_completer.def
    }

    mut externs = ""
    for spec in $specs {
        let name = [$tool ...$spec.path] | str join " "
        $externs += "\n"
        if $spec.description != "" {
            $externs += $"# ($spec.description | one-line)\n"
        }
        mut notes = []
        if ($spec.skipped | is-not-empty) {
            $notes = ($notes | append $"Not declared \(unsupported name): ($spec.skipped | str join ', ')")
        }
        # With `tool_help`, `--help` isn't declared and its short name is a switch, so whether it
        # takes a value doesn't matter.
        for dispute in ($spec.disputes | where {|dispute| not ($tool_help and $dispute.flag == "--help") }) {
            let yes = list-origins $origins $dispute.with_value
            let no = list-origins $origins $dispute.without_value
            $notes = ($notes | append $"Sources disagree on whether ($dispute.flag) takes a value, so it's a switch: yes in ($yes), no in ($no)")
        }
        # After a blank comment line, the notes become the extern's extra description.
        if ($notes | is-not-empty) and $spec.description != "" {
            $externs += "#\n"
        }
        for note in $notes {
            $externs += $"# ($note)\n"
        }
        mut params = []
        for flag in $spec.flags {
            # A declared `--help` shows nushell's help. Its short name stays a switch, because a
            # bare `-h` would be a parse error if it took a value (curl's `-h <category>`).
            let undeclared_help = $tool_help and $flag.long == "help"
            let long = if $undeclared_help { null } else { $flag.long }
            # Its short letter and aliases are the other spellings of its long name.
            let others = [(if $flag.short != null { $"-($flag.short)" })] | compact | append ($flag.aliases | each { $"--($in)" })
            mut param = if $long != null and ($others | is-not-empty) {
                $"--($long)\(($others | str join ' '))"
            } else if $long != null {
                $"--($long)"
            } else if $flag.short != null {
                $"-($flag.short)"
            } else if $flag.single_dash != null {
                $"-($flag.single_dash)"
            } else {
                null
            }
            if $param == null {
                continue
            }
            if $flag.arg != null and not $undeclared_help {
                if $flag.optional_value {
                    $param += "[=]"
                }
                $param += $": ($flag.arg)"
                # A cobra tool completes values itself better than a translated completer.
                let dynamic = if $cobra { [] } else { $flag.completions.dynamic }
                let site = $"($spec.path | str join ' ') ($flag | spelling)" | str trim
                let attached = $completers | attach $site $flag.completions.values $dynamic
                $completers = $attached.completers
                if $attached.attach != null {
                    $param += $attached.attach
                }
            }
            let description = $flag.description | one-line
            $params = ($params | append (if $description == "" {
                $param
            } else {
                $"($param | fill --width 30) # ($description)"
            }))
        }
        # The arguments keep the type an extern's arguments have without a signature.
        if not $cobra and not ($spec.args | completions-empty) {
            let site = $"($spec.path | str join ' ') args" | str trim
            let attached = $completers | attach $site $spec.args.values $spec.args.dynamic
            $completers = $attached.completers
            if $attached.attach != null {
                $params = ($params | append $"...args: external_arg($attached.attach)")
            }
        }
        $externs += $"($complete)\nexport extern \"($name)\" ["
        if ($params | is-empty) {
            $externs += "]\n"
        } else {
            $externs += "\n" + ($params | each { $"    ($in)\n" } | str join) + "]\n"
        }
    }
    $out + ($completers | render-completers) + $externs
}
