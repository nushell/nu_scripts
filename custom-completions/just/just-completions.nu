# Completions for just, written in the completion language.
#
# just (1.58) saves and runs project-specific commands. Everything comes from `just --dump` of the
# justfile (or the one `--justfile` names), which runs no recipe: recipes, with their doc comment
# and parameters, including those of modules (`mod::recipe`) and of the parent justfiles it falls
# back to; the default values of the parameters of the recipe being run; `--set VARIABLE VALUE`
# with each variable's current value; and recipe groups. `just-recipes` stays a user-facing
# command.

# The justfile dumped as JSON, then the dumps of the parent justfiles it falls back to; none
# when there is no justfile.
def just-dumps [justfile?: string]: nothing -> list<record> {
    let flags = if ($justfile | is-empty) { [] } else { [--justfile $justfile] }
    let first = try {
        let out = ^just --unstable ...$flags --dump --dump-format json | complete
        if $out.exit_code == 0 { $out.stdout | from json } else { null }
    } catch { null }
    if $first == null { return [] }
    generate {|dump|
        let dir = $dump.source | path dirname
        let parent = $dir | path dirname
        if not ($dump.settings.fallback? | default false) or $dir == $parent { return {out: $dump} }
        let up = try { do { cd $parent; ^just --unstable --dump --dump-format json | complete } } catch { null }
        if $up != null and $up.exit_code == 0 { {out: $dump, next: ($up.stdout | from json)} } else { {out: $dump} }
    } $first
}

# The public recipes of a dump and of its modules, by their `mod::recipe` path.
def dump-recipes [prefix: string]: record -> list<record> {
    let dump = $in
    let own = $dump.recipes | values | where not private | each {|r| $r | insert path $"($prefix)($r.name)" }
    let nested = $dump.modules | items {|name, module| $module | dump-recipes $"($prefix)($name)::" } | flatten
    $own ++ $nested
}

# Every public recipe, its own justfile's first.
def all-recipes [justfile?: string]: nothing -> list<record> {
    just-dumps $justfile | each { dump-recipes '' } | flatten | uniq-by path
}

# `[name='default']` for each parameter of a recipe.
def parameter-usage []: list<record> -> string {
    each {|p| if $p.default == null { $"[($p.name)]" } else { $"[($p.name)='($p.default)']" } } | str join ' '
}

# The recipes of the justfile, one row each: `name`, its `doc` comment and the names of its
# `parameters`. Reads only.
@refresh 5sec --watch [justfile Justfile .justfile]
@example "The recipes that take parameters" { just-recipes | where ($it.parameters | is-not-empty) }
export def just-recipes []: nothing -> table<name: string, doc: string, parameters: list<string>> {
    all-recipes | each {|r| {name: $r.path, doc: ($r.doc? | default ''), parameters: ($r.parameters | get name)} }
}

# Recipes to run, described by their doc comment and parameters.
@refresh 5sec --watch [justfile Justfile .justfile]
def just-recipe-list [--justfile(-f): string]: nothing -> table<recipe: string, description: string> {
    all-recipes $justfile | each {|r|
        {recipe: $r.path, description: ($"($r.doc? | default '') ($r.parameters | parameter-usage)" | str trim)}
    }
}

# The default values of each recipe's parameters, keyed by `recipe`.
@refresh 5sec --watch [justfile Justfile .justfile]
def just-arguments [--justfile(-f): string]: nothing -> table<recipe: string, value: string, description: string> {
    all-recipes $justfile | each {|r|
        $r.parameters | where default != null | each {|p|
            {recipe: $r.path, value: ($p.default | into string), description: $"default of ($p.name)"}
        }
    } | flatten
}

# The variables of the justfile and their current values.
@refresh 5sec --watch [justfile Justfile .justfile]
def just-variables [--justfile(-f): string]: nothing -> table<variable: string, value: string, description: string> {
    just-dumps $justfile | first 1 | each {|dump|
        $dump.assignments | values | where not private | each {|a|
            let value = $a.value | to nuon
            {variable: $a.name, value: ($a.value | into string), description: $"Current value: ($value)"}
        }
    } | flatten
}

# The recipe groups of the justfile.
@refresh 5sec --watch [justfile Justfile .justfile]
def just-groups [--justfile(-f): string]: nothing -> list<string> {
    all-recipes $justfile | each {|r| $r.attributes | where ($it | describe) =~ record | get --optional group } | flatten | compact | uniq
}

const just_colors = [black blue cyan green purple red yellow]
const just_shells = [bash elvish fish nushell powershell zsh]

# Run a recipe of the justfile. The words after the recipe are its arguments.
@at-most-one [--global-justfile --justfile]
@at-most-one [--global-justfile --working-directory]
@at-most-one [--dotenv-filename --dotenv-path]
@at-most-one [--dry-run --quiet]
@options-first
@example "Run a recipe specified in the justfile" "just <recipe>"
@example "Initialize new justfile in project root" "just --init"
@example "Edit justfile in the default editor" "just -e"
@example "List available recipes in the justfile" "just -l"
@example "Run a JavaScript file" "just <path_to_file_js>"
@example "Evaluate JavaScript code by passing it as an argument" 'just eval "<code>"'
@example "Initialize a new project in a directory of the same name" "just init <project_name>"
@example "Build a JavaScript application into an executable" "just build <path_to_file_js> --static"
export extern just [
    --justfile(-f): path                         # Use this justfile
    --working-directory(-d): directory           # Working directory (needs --justfile)
    --justfile-name*: list<string>               # Look for justfiles of these names
    --ceiling: directory                         # Don't look for justfiles above this directory
    --global-justfile(-g)                        # Use the global justfile
    (
        --quiet(-q)                              # Print nothing
        | --verbose(-v)*                         # Verbose output (repeatable)
    )?
    --color: string@[auto always never]          # When to use colours
    --command-color: string@$just_colors         # Colour of echoed recipe lines
    --[no-]highlight                             # Echo recipe lines in bold
    --alias-style: string@[left right separate]  # How --list shows aliases
    --allow-missing                              # Ignore missing recipes and modules
    --chooser: string@(script sh)                # Command --choose runs to pick recipes
    --complete-aliases                           # Complete the aliases of recipes too
    --clear-shell-args                           # Clear the shell arguments
    --cygpath: path                              # cygpath binary to convert paths on Windows
    --default-list                               # List the recipes when none is given
    --dotenv-command: string                # Run this command to load the environment
    --dotenv-filename(-F): string           # Look for an environment file of this name
    --dotenv-path(-E): path                      # Load this environment file
    --no-dotenv                                  # Don't load the .env file
    --dry-run(-n)                                # Print what would run without running it
    --dump-format: string@[just json]            # Format of --dump
    --evaluate-format: string@[just shell]       # Format of --evaluate
    --explain                                    # Print each recipe's doc comment before running it
    --group*: string@just-groups                 # List only the recipes of this group
    --indentation: string                   # Indentation of --fmt
    --jobs: int                                  # Run up to this many recipes in parallel
    --list-heading: string                  # Text printed before the list
    --list-prefix: string                   # Text printed before each list item
    --list-submodules                            # List the recipes of modules too
    --no-aliases                                 # Don't list aliases
    --no-cache                                   # Don't use the recipe cache
    --no-deps                                    # Don't run recipe dependencies
    --one                                        # Allow only one recipe on the command line
    --set*: (variable: string@just-variables.variable, value: string@just-variables.value)  # Override a variable: --set VARIABLE VALUE
    --shell: string@command                  # Shell to run recipes with
    --shell-arg*: string                    # Argument for the shell
    --shell-command                              # Run --command with the recipe shell
    --tempdir: directory                         # Directory for temporary files
    --time                                       # Print how long each recipe took
    --timestamp                                  # Print a timestamp with each recipe line
    --timestamp-format: string              # strftime format of --timestamp
    --unsorted(-u)                               # List recipes in source order
    --unstable                                   # Enable unstable features
    --yes                                        # Confirm every recipe
    (
        --choose                                 # Pick recipes to run with a chooser
        | --clean                                # Clear the recipe cache
        | --command(-c): ...string@command          # Run a command with the justfile's environment
        | --dump                                 # Print the justfile
        | --edit(-e)                             # Edit the justfile with $VISUAL or $EDITOR
        | --evaluate                             # Evaluate and print the variables
        | --fmt                                  # Format the justfile in place
        | --groups                               # List the recipe groups
        | --json                                 # Print the justfile as JSON
        | --list(-l)                             # List the recipes
        | --show(-s): string@just-recipe-list.recipe  # Print a recipe
        | --usage: string@just-recipe-list.recipe  # Print a recipe's usage
    )?
    --check                                      # With --fmt, only check the formatting
    recipe?: string@just-recipe-list             # Recipe to run (mod::recipe in modules)
    ...recipe_arguments: string@just-arguments   # Arguments of the recipe
]

# Print information and exit.
export extern just [
    (
        --help(-h)                            # Print help
        | --version(-V)                       # Print the version
        | --changelog                         # Print the changelog
        | --man                               # Print the man page
        | --completions: string@$just_shells  # Print the completion script of a shell
        | --init                              # Create a justfile in the project root
        | --summary                           # List the recipe names
        | --variables                         # List the variable names
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
