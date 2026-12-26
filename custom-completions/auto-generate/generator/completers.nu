# Completions that a source computes when you press Tab, written as nushell completer commands in
# the generated module.
#
# A source describes them as code of its own: fish runs a command substitution such as
# `(__fish_git_remotes)`, zsh calls a function such as `_hosts`. The shared helpers most tools use,
# for users, hosts, processes and the like, map to a small library of nushell completers, or to the
# `directory` type. fish's substitutions that run one command translate too (see `fish.nu`).
#
# A dynamic completion is `{kind: library, name: hosts}`, or `{kind: code, name, body}` for nushell
# code translated from the source, named after what it lists, whose body returns records with a
# `value` and a `description`. What a shared helper completes is `{shared: directory}`,
# `{shared: files}` or `{shared: dynamic, dynamic: <dynamic>}`.

# The body of each completer of the library, which returns records with a `value`.
const LIBRARY = {
    users: "sys users | get name | each { {value: $in} }"
    groups: "sys users | get groups | flatten | uniq | each { {value: $in} }"
    hosts: "[($nu.home-dir | path join .ssh config) /etc/ssh/ssh_config /etc/hosts]
        | where ($it | path exists)
        | each {|file|
            open --raw $file | lines | where $it !~ '^\\s*(#|$)' | each {|line|
                if ($file | str ends-with hosts) {
                    $line | split row -r '\\s+' | skip 1
                } else {
                    $line | parse --regex '^\\s*Host\\s+(?<names>.+)$' | get names | split row -r '\\s+'
                }
            }
        }
        | flatten | flatten | where $it !~ '[*?!]' and $it != '' | uniq | each { {value: $in} }"
    pids: "ps | each {|p| {value: ($p.pid | into string), description: $p.name} }"
    processes: "ps | get name | uniq | each { {value: $in} }"
    commands: "$env.PATH | where ($it | path exists) | each {|dir| ls $dir | where type != dir | get name | path basename }
        | flatten | uniq | each { {value: $in} }"
    interfaces: "sys net | get name | each { {value: $in} }"
    "make targets": "[GNUmakefile makefile Makefile] | where ($it | path exists) | first 1 | each {
            open --raw $in | lines | parse --regex '^(?<value>[A-Za-z0-9_][^:=#\\s]*)\\s*:([^=]|$)' | get value
        } | flatten | uniq | each { {value: $in} }"
}

# A completer of the library.
export def library [name: string]: nothing -> record {
    {kind: library, name: $name}
}

# What a shared helper of fish or zsh completes, as `{shared: ...}`.
def shared [name: string]: nothing -> record {
    match $name {
        directory | files => {shared: $name}
        _ => {shared: dynamic, dynamic: (library $name)}
    }
}

# What a fish helper, such as `__fish_complete_directories`, completes, or null.
export def fish-shared [helper: string]: nothing -> any {
    let name = match $helper {
        "__fish_complete_directories" => "directory"
        "__fish_complete_path" | "__fish_complete_suffix" => "files"
        "__fish_complete_users" | "__fish_print_users" => "users"
        "__fish_complete_groups" => "groups"
        "__fish_print_hostnames" => "hosts"
        "__fish_complete_pids" => "pids"
        "__fish_complete_proc" => "processes"
        "__fish_complete_command" | "__fish_complete_subcommand" => "commands"
        "__fish_print_interfaces" => "interfaces"
        "__fish_print_make_targets" => "make targets"
        _ => null
    }
    if $name == null { null } else { shared $name }
}

# What a zsh completion function, such as `_hosts`, completes, or null.
export def zsh-shared [function: string]: nothing -> any {
    let name = match $function {
        "_directories" | "_dir_list" => "directory"
        "_files" | "_path_files" => "files"
        "_users" => "users"
        "_groups" => "groups"
        "_hosts" => "hosts"
        "_pids" => "pids"
        "_command_names" => "commands"
        "_net_interfaces" => "interfaces"
        _ => null
    }
    if $name == null { null } else { shared $name }
}

# Whether `word` can be part of an extern's name.
export def is-command-word []: string -> bool {
    let word = $in
    ($word =~ '^[A-Za-z0-9][A-Za-z0-9\-_.+:]*$') and not ($word | is-number)
}

# Whether Rust would read `text` as a float: a number, or `inf`, `infinity` or `nan` in any case.
export def is-number []: string -> bool {
    let text = $in
    (
        ($text =~ '^[+-]?(\d+\.?\d*([eE][+-]?\d+)?|\.\d+([eE][+-]?\d+)?)$')
        or (($text | str lowercase | str trim --left --char '+' | str trim --left --char '-') in [inf infinity nan])
    )
}

# A word for nushell: as it is when it can't be read as anything but a string, quoted otherwise. A
# word that starts with a digit can be a number, filesize, duration, date or range, and a comma
# separates the items of a list.
export def nu-word []: string -> string {
    let text = $in
    let plain = (
        ($text =~ '^[A-Za-z_/][A-Za-z0-9\-_./:=@+]*$')
        and not ($text | is-number)
        and $text not-in ["true" "false" "null"]
    )
    if $plain {
        $text
    } else if ($text =~ '\p{Cc}') {
        # Tabs and newlines are written as escapes.
        let escaped = $text
            | str replace --all '\' '\\'
            | str replace --all '"' '\"'
            | str replace --all "\t" '\t'
            | str replace --all "\n" '\n'
            | str replace --all "\r" '\r'
        $'"($escaped)"'
    } else if not ($text | str contains "'") {
        $"'($text)'"
    } else {
        # A raw string ends at the first quote with as many `#` after it as it starts with: one more
        # than any quote of the text has.
        let hashes = $text | parse --regex "'(?<run>#*)" | get run | sort | last | $"($in)#"
        $"r($hashes)'($text)'($hashes)"
    }
}

# The completer commands a module defines, and the names its parameters use for them: a record
# that the commands below take and give back.
export def new-completers [tool: string]: nothing -> record {
    {tool: $tool, defs: []}
}

# The completion to attach to a parameter with these values and dynamic completions, such as
# `@[always never]` or `@"nu-complete git remotes"`, or null when it has neither, with the
# completers. `site` names a completer that combines several, such as `checkout args`.
export def attach [site: string, values: list, dynamic: list]: record -> record {
    let completers = $in
    let words = $values | each { nu-word } | str join " "
    match [($values | is-empty) ($dynamic | length)] {
        [true 0] => {completers: $completers, attach: null}
        [false 0] => {completers: $completers, attach: $"@[($words)]"}
        [true 1] => {
            let defined = $completers | define ($dynamic | first)
            {completers: $defined.completers, attach: $'@"($defined.name)"'}
        }
        _ => {
            let defined = $dynamic | reduce --fold {completers: $completers, parts: []} {|one, at|
                let defined = $at.completers | define $one
                {completers: $defined.completers, parts: ($at.parts | append $"...\(($defined.name))")}
            }
            let parts = if ($values | is-empty) {
                $defined.parts
            } else {
                $defined.parts | append $"...\([($words)] | each { {value: $in} })"
            }
            # A value two sources list, such as a branch that is local and remote, once.
            let added = $defined.completers | add $site $"[($parts | str join ', ')] | uniq-by value"
            {completers: $added.completers, attach: $'@"($added.name)"'}
        }
    }
}

# Defines the completer for `dynamic`, if it isn't yet, and gives its name.
def define [dynamic: record]: record -> record {
    let completers = $in
    match $dynamic.kind {
        library => ($completers | add $dynamic.name ($LIBRARY | get $dynamic.name))
        _ => ($completers | add-records-helper | add $dynamic.name $dynamic.body)
    }
}

# The helper that turns `value<TAB>description` lines into completion records.
def add-records-helper []: record -> record {
    let body = 'each {|line| let parts = $line | split row "\t"; {value: $parts.0, description: ($parts.1? | default "" | str trim)} }
    | where value != ""'
    ($in | add records $body ": list<string> -> list<record>").completers
}

# Adds a definition named `nu-complete <tool> <name>`, or another name when that one is taken by
# a different body, and gives its full name.
def add [name: string, body: string, types: string = ""]: record -> record {
    let completers = $in
    let known = $completers.defs | where body == $body
    if ($known | is-not-empty) {
        return {completers: $completers, name: ($known | first | get name)}
    }
    let base = $"nu-complete ($completers.tool) ($name)"
    let taken = $completers.defs | get name
    let full = if $base not-in $taken {
        $base
    } else {
        2.. | each { $"($base) ($in)" } | where $it not-in $taken | first
    }
    {
        completers: ($completers | update defs { append {name: $full, types: $types, body: $body} })
        name: $full
    }
}

# The definitions, in the order they were first used.
export def render-completers []: record -> string {
    $in.defs | each {|def| $"\ndef \"($def.name)\" []($def.types) {\n    ($def.body)\n}\n" } | str join
}

# The completer for a tool built with cobra, which completes its own command lines through its
# hidden `__complete` command, attached to every extern of the tool, as its name and definition.
export def cobra [tool: string]: nothing -> record {
    let name = $"nu-complete ($tool)"
    let def = [
        ""
        $"# Asks `($tool)` itself, through the `__complete` command of cobra."
        $"def \"($name)\" [place: record] {"
        "    # The first word is the extern's whole name, such as `gh issue list`."
        "    let args = ($place.command | first | split row ' ' | skip 1) ++ ($place.command | skip 1)"
        $"    let lines = try { ^($tool) __complete ...$args | complete | get stdout | lines } catch { [] }"
        "    let completions = $lines | where $it !~ '^:' | each {|line|"
        '        let parts = $line | split row "\t"'
        '        {value: $parts.0, description: ($parts.1? | default "")}'
        "    }"
        "    # Nothing to offer: let nushell complete files."
        "    if ($completions | is-empty) { null } else { $completions }"
        "}"
        ""
    ] | str join "\n"
    {name: $name, def: $def}
}
