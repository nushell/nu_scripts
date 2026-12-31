# Completions for mask, the task runner of a markdown maskfile, written in the completion language.
#
# Recipes come from `mask --introspect` on the maskfile (./maskfile.md, or the one --maskfile
# names); after a recipe, its subcommands, its OPTIONS flags and their choices complete from the
# same JSON.

# The recipes of the maskfile, as `mask --introspect` describes them; empty on any failure.
def mask-commands [maskfile?: path]: nothing -> list<any> {
    let file = if $maskfile != null { [--maskfile $maskfile] } else { [] }
    let out = try { ^mask ...$file --introspect | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    try { $out.stdout | from json | get commands } catch { [] }
}

# The recipe being run, or its subcommand when one is given.
def mask-command [maskfile?: path, recipe?: string, subcommand?: string]: nothing -> any {
    let command = mask-commands $maskfile | where name == $recipe | get 0?
    if $command == null or ($subcommand | is-empty) { return $command }
    $command.subcommands | where name == $subcommand | get 0? | default $command
}

# A flag's description, with what the maskfile says of it.
def mask-flag-description []: record -> string {
    let flag = $in
    let traits = [required multiple takes_value validate_as_number] | where {|t| ($flag | get -o $t) == true } | str join ', '
    if ($traits | is-empty) { $flag.description } else { $"($flag.description) \(($traits))" }
}

# The recipes of the maskfile, with their descriptions.
@refresh --watch [maskfile.md]
def mask-recipes [--maskfile: path]: nothing -> table<value: string, description: string> {
    mask-commands $maskfile | each {|c| {value: $c.name, description: $c.description} }
}

# The subcommands of the recipe being run.
@refresh --watch [maskfile.md]
def mask-subcommands [--maskfile: path, --recipe: string]: nothing -> table<value: string, description: string> {
    let command = mask-commands $maskfile | where name == $recipe | get 0?
    if $command == null { return [] }
    $command.subcommands | each {|s| {value: $s.name, description: $s.description} }
}

# The long OPTIONS flags of the recipe being run.
@refresh --watch [maskfile.md]
def mask-long-flags [--maskfile: path, --recipe: string, --subcommand: string]: nothing -> table<flag: string, description: string> {
    let command = mask-command $maskfile $recipe $subcommand
    if $command == null { return [] }
    $command.named_flags | where ($it.long | is-not-empty) | each {|f| {flag: $f.long, description: ($f | mask-flag-description)} }
}

# The short OPTIONS flags of the recipe being run.
@refresh --watch [maskfile.md]
def mask-short-flags [--maskfile: path, --recipe: string, --subcommand: string]: nothing -> table<short: string, description: string> {
    let command = mask-command $maskfile $recipe $subcommand
    if $command == null { return [] }
    $command.named_flags | where ($it.short | is-not-empty) | each {|f| {short: $f.short, description: ($f | mask-flag-description)} }
}

# The choices of the OPTIONS flags of the recipe being run.
@refresh --watch [maskfile.md]
def mask-flag-choices [--maskfile: path, --recipe: string, --subcommand: string]: nothing -> table<flag: string, choice: string> {
    let command = mask-command $maskfile $recipe $subcommand
    if $command == null { return [] }
    $command.named_flags | where ($it.long | is-not-empty) | each {|f|
        $f.choices? | default [] | each {|c| {flag: $f.long, choice: $c} }
    } | flatten
}

# Run a recipe of the maskfile.
export extern mask [
    --maskfile: path  # Use this maskfile instead of ./maskfile.md
    recipe?: string@mask-recipes  # Recipe to run
    subcommand?: string@mask-subcommands  # Subcommand of the recipe
    ...recipe_arguments: string  # Arguments of the recipe
    "--<flag: string@mask-long-flags.flag>"*  # A flag of the recipe
    "--<flag: string@mask-long-flags.flag>=<choice: string@mask-flag-choices.choice>"*  # A flag of the recipe, with its value
    "-<short: string@mask-short-flags.short>"*  # A flag of the recipe
    --help(-h)  # Print the recipe's help
]

# Print the recipes as JSON, help or the version.
export extern mask [
    (
        --introspect     # Print the recipes as JSON
        | --help(-h)     # Print help
        | --version(-V)  # Print the version
    )
]
