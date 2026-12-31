# Completions for `corral`, the Pony dependency and bundle manager, written in the completion language.
# Checked against ponylang/corral main (`corral/cli.pony`, `corral/main.pony`, and `corral/cmd/*.pony`).
# Load with `use corral-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CORRAL_DEBUG_LEVELS = {
    "0": "Errors only (default)"
    "1": "Errors and warnings"
    "2": "Informational messages"
    "3": "Fine-grained debug logging"
}

const CORRAL_COMMANDS = {
    version: "Show the corral version and exit"
    init: "Initialize skeletal corral.json and lock.json files"
    info: "Print bundle metadata from corral.json"
    add: "Add a remote VCS, local VCS, or local direct dependency"
    remove: "Remove a dependency from corral.json"
    list: "List transitive dependencies and bundle roots"
    clean: "Clean working _corral directory and/or _repos cache"
    update: "Resolve and update dependencies to their best revisions"
    fetch: "Fetch all dependencies declared in corral.json"
    run: "Run a command with PONYPATH populated from bundle dependencies"
    pack: "Package the library bundle into a distributable .car archive"
    help: "Show general or subcommand help"
}

# Walk up from `$env.PWD` (already shifted by `--bundle_dir(-d): directory@cwd`) to locate `corral.json`.
def corral-find-bundle-dir []: nothing -> string {
    mut cur = $env.PWD
    loop {
        if (($cur | path join "corral.json") | path exists) {
            return $cur
        }
        let parent = ($cur | path dirname)
        if $parent == $cur or ($parent | is-empty) {
            break
        }
        $cur = $parent
    }
    ""
}

# Declared dependency locators from `corral.json` (with locked revisions from `lock.json` when present).
@refresh --watch [corral.json lock.json]
def corral-locators []: nothing -> table<value: string, description: string> {
    let bdir = (corral-find-bundle-dir)
    if ($bdir | is-empty) { return [] }

    let bundle_path = ($bdir | path join "corral.json")
    let lock_path = ($bdir | path join "lock.json")

    let lock_map = if ($lock_path | path exists) {
        try {
            open --raw $lock_path
            | from json
            | get -o locks
            | default []
            | reduce --fold {} {|it, acc|
                let loc = ($it | get -o locator | default "")
                let rev = ($it | get -o revision | default "")
                if ($loc | is-empty) { $acc } else { $acc | upsert $loc $rev }
            }
        } catch { {} }
    } else { {} }

    let dep_rows = (
        try {
            open --raw $bundle_path
            | from json
            | get -o deps
            | default []
            | each {|d|
                let loc = ($d | get -o locator | default "")
                if ($loc | is-empty) {
                    []
                } else {
                    let ver = ($d | get -o version | default "")
                    let rev = ($lock_map | get -o $loc | default "")
                    let desc = if not ($ver | is-empty) and not ($rev | is-empty) {
                        $"Dependency \(($ver), locked: ($rev)\)"
                    } else if not ($ver | is-empty) {
                        $"Dependency \(($ver)\)"
                    } else if not ($rev | is-empty) {
                        $"Dependency \(locked: ($rev)\)"
                    } else {
                        "Local/VCS bundle dependency"
                    }
                    [{value: $loc, description: $desc}]
                }
            }
            | flatten
        } catch { [] }
    )

    let lock_only = (
        $lock_map
        | transpose value rev
        | each {|r| {value: $r.value, description: $"Locked transitive dependency \(($r.rev)\)"} }
    )

    $dep_rows | append $lock_only | uniq-by value
}

type corral-locator-or-any = string@corral-locators.value | path | string

# --- corral ---------------------------------------------------------------------------------------

# Dependency and bundle manager for the Pony language.
@global [--debug --quiet --nothing --verbose --bundle_dir]
export extern corral [
    --debug(-g): int@$CORRAL_DEBUG_LEVELS  # Configure debug log level (0=err, 1=warn, 2=info, 3=fine)
    --quiet(-q)  # Suppress informational output
    --nothing(-n)  # Dry-run mode: do not write files or execute commands
    --verbose(-v)  # Enable verbose user output
    --bundle_dir(-d): directory@cwd  # Directory containing corral.json and lock.json
    --help(-h)  # Show help message
]

# Print the corral version and exit.
export extern "corral version" [
    --help(-h)  # Show command help
]

# Initialize skeletal `corral.json` and `lock.json` files in a directory without an existing bundle.
export extern "corral init" [
    --help(-h)  # Show command help
]

# Display bundle `info` metadata from `corral.json`.
export extern "corral info" [
    --help(-h)  # Show command help
]

# Add a remote VCS, local VCS, or local direct dependency to `corral.json`.
export extern "corral add" [
    --version(-v): string  # SemVer version constraint or tag (e.g. `>0.11.0 <1.0.0`)
    --revision(-r): string  # Specific VCS revision (tag, branch, or commit hash)
    --help(-h)  # Show command help
    locator: corral-locator-or-any  # Dependency locator (e.g. `github.com/org/repo.git` or `../local-pkg`)
]

# Remove a dependency locator from `corral.json`.
export extern "corral remove" [
    --help(-h)  # Show command help
    locator: corral-locator-or-any  # Dependency locator to remove
]

# List all transitive dependencies, VCS kinds, constraints, revisions, and bundle roots.
export extern "corral list" [
    --help(-h)  # Show command help
]

# Clean generated `_corral` workspace and/or `_repos` VCS cache directories.
export extern "corral clean" [
    --all(-a)  # Clean both the `_repos` VCS cache and working `_corral` directory
    --repos(-r)  # Clean only the `_repos` VCS cache directory
    --help(-h)  # Show command help
]

# Resolve and update all dependencies in `corral.json` and `lock.json` to their best revisions.
export extern "corral update" [
    --help(-h)  # Show command help
]

# Fetch all dependencies declared in `corral.json` into `_corral`.
export extern "corral fetch" [
    --help(-h)  # Show command help
]

# Run an external command with `PONYPATH` configured from bundle dependencies (after `--`).
export extern "corral run" [
    --help(-h)  # Show command help
    --
    (...command: string@command)+  # Command and arguments to execute with PONYPATH set
]

# Run an external command with `PONYPATH` configured from bundle dependencies.
export extern "corral run" [
    --help(-h)  # Show command help
    (...command: string@command)+  # Command and arguments to execute with PONYPATH set
]

# Package the project bundle and its listed packages into a `.car` archive inside `output`.
export extern "corral pack" [
    --help(-h)  # Show command help
    output: directory  # Destination directory for the generated `<name>-<version>.car` archive
]

# Show general or subcommand help.
export extern "corral help" [
    --help(-h)  # Show command help
    command?: string@$CORRAL_COMMANDS  # Subcommand to describe
]
