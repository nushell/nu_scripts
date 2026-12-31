# Reads the JSON that `carapace <tool> export` prints: the tool's whole command tree, with typed
# flags and descriptions.

use completers.nu [is-command-word]
use spec.nu *

# The specs of the export, starting at the subcommand `path` (empty for the tool itself). Gives no
# specs when carapace has no spec for the tool or the subcommand, and fails when the text isn't
# JSON.
export def parse-carapace [path: list<string>]: string -> list {
    let root = $in | from json
    if ($root | field Name "") == "" {
        return []
    }
    mut command = $root
    # The persistent flags of the commands above `path`.
    mut inherited = []
    for word in $path {
        let sub = $command | field Commands [] | where {|sub|
            ($sub | field Name "") == $word or $word in ($sub | field Aliases [])
        } | get 0?
        if $sub == null {
            return []
        }
        $inherited = ($inherited | append ($command | field PersistentFlags []))
        $command = $sub
    }
    # An alias can repeat the name of another command; the first one keeps the name.
    collect $command $path $inherited | uniq-by path
}

# A field of carapace's export, which leaves out the ones that are empty.
def field [name: string, empty: any]: record -> any {
    $in | get -o $name | default $empty
}

# The spec of `command` at `path`, then those of its aliases and its subcommands.
def collect [command: record, path: list<string>, inherited: list]: nothing -> list {
    let inherited = $inherited | append ($command | field PersistentFlags [])
    let spec = $command | field LocalFlags [] | append $inherited | reduce --fold (
        new-spec $path | update description ($command | field Short "")
    ) {|flag, spec| $spec | add-carapace-flag $flag }

    # An alias gets the same signature under its own name.
    let aliases = if ($path | is-empty) {
        []
    } else {
        let name = $path | last
        let parent = $path | drop
        $command | field Aliases [] | where {|alias| $alias != $name and ($alias | is-command-word) } | each {|alias|
            $spec | update path ($parent | append $alias)
        }
    }
    let subcommands = $command | field Commands [] | where {|sub|
        not ($sub | field Hidden false) and ($sub | field Name "" | is-command-word)
    }
    $subcommands | reduce --fold ([$spec] ++ $aliases) {|sub, specs|
        $specs ++ (collect $sub ($path | append $sub.Name) $inherited)
    }
}

def add-carapace-flag [flag: record]: record -> record {
    let spec = $in
    let long = $flag | field Longhand ""
    let short = $flag | field Shorthand ""
    let type = $flag | field Type ""
    if ($flag | field Hidden false) or ($long == "" and $short == "") {
        return $spec
    }
    let longs = if $long == "" { [] } else { [$long] }
    let shorts = if $short == "" { [] } else { [$short] }
    let description = $flag | field Usage ""
    # A flag whose value is optional takes it `=`-attached only (`--flag[=]`).
    if ($flag | field NoOptDefVal "") != "" and $type not-in [bool count] {
        return ($spec | add-optional $longs $shorts (new-flag | merge {description: $description}))
    }
    # An unknown type is declared as a switch. A value after it still reaches the tool in order,
    # while a typed flag would take an argument that isn't its value.
    let arg = match $type {
        "" | "bool" | "count" => null
        "int" | "int8" | "int16" | "int32" | "int64" | "uint" | "uint8" | "uint16" | "uint32" | "uint64" => "int"
        "float32" | "float64" => "number"
        _ => "string"
    }
    $spec | add-names $longs $shorts (new-flag | merge {arg: $arg, description: $description})
}
