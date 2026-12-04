# Completions for mask, the task runner of a markdown maskfile, written in the completion language.
#
# Recipes come from `mask --introspect` on the maskfile (./maskfile.md, or the one --maskfile
# names); after a recipe, its subcommands and flags complete from the same JSON.

# The recipes of the maskfile, as `mask --introspect` describes them; empty on any failure.
def mask-commands [maskfile?: path]: nothing -> list<any> {
    let file = if $maskfile != null { [--maskfile $maskfile] } else { [] }
    let out = try { ^mask ...$file --introspect | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    try { $out.stdout | from json | get commands } catch { [] }
}

# The recipes of the maskfile, with their descriptions.
@refresh --watch [maskfile.md]
def mask-recipes [--maskfile: path]: nothing -> table<value: string, description: string> {
    mask-commands $maskfile | each {|c| {value: $c.name, description: $c.description} }
}

# The subcommands and flags of the recipe being run.
@refresh --watch [maskfile.md]
def mask-recipe-args [--maskfile: path, --recipe: string]: nothing -> table<value: string, description: string> {
    let command = mask-commands $maskfile | where name == $recipe | get 0?
    if $command == null { return [] }
    let subcommands = $command.subcommands | each {|s| {value: $s.name, description: $"($s.description) \(subcommand)"} }
    let flags = $command.named_flags | each {|f|
        let spelling = if ($f.long | is-not-empty) { $'--($f.long)' } else { $'-($f.short)' }
        let traits = [required multiple takes_value validate_as_number] | where {|t| ($f | get $t) == true } | str join ', '
        {value: $spelling, description: (if ($traits | is-empty) { $f.description } else { $"($f.description) \(($traits))" })}
    }
    $subcommands ++ $flags
}

# Run a recipe of the maskfile.
export extern mask [
    --maskfile: path                  # Use this maskfile instead of ./maskfile.md
    recipe?: string@mask-recipes      # Recipe to run
    ...recipe_arguments: string@mask-recipe-args  # Subcommands, flags and arguments of the recipe
]

# Print the recipes as JSON, help or the version.
export extern mask [
    (
        --introspect     # Print the recipes as JSON
        | --help(-h)     # Print help
        | --version(-V)  # Print the version
    )
]
