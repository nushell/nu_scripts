# Completions for cargo-make (flags from `cargo make --help`), in the completion language.
# Load with `use cargo-make-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# The makefile cargo-make reads (`--makefile`, default Makefile.toml, from `--cwd` if given) as a
# record; {} when it is missing or unreadable.
def cargo-make-file [makefile?: string, cwd?: string]: nothing -> record {
    let file = $cwd | default '.' | path join ($makefile | default Makefile.toml)
    try { open $file | default {} } catch { {} }
}

const CARGO_MAKE_LOGLEVELS = [[value description];
    [verbose "Everything, including the commands each task runs"]
    [info "Progress and results (default)"]
    [error "Errors only"]
    [off "Nothing"]
]

const CARGO_MAKE_OUTPUT_FORMATS = [[value description];
    [default "Tasks grouped by category, with descriptions (default)"]
    [short-description "One line per task: its name and description"]
    [markdown "A Markdown document"]
    [markdown-single-page "A single Markdown page"]
    [markdown-sub-section "A Markdown sub-section, to embed in another document"]
    [autocomplete "Task names only, for shell completion"]
]

# The tasks of the makefile, described, with their category; private ones only with --allow-private.
@refresh --watch [Makefile.toml]
def cargo-make-tasks [
    --makefile: string
    --cwd: string
    --allow-private
]: nothing -> table<value: string, description: string, category: string> {
    cargo-make-file $makefile $cwd | get -o tasks | default {} | transpose value task
    | where {|t| $allow_private or not ($t.task.private? | default false) }
    | each {|t|
            {value: $t.value, description: ($t.task.description? | default ''), category: ($t.task.category? | default '')}
        }
}

# The task categories of the makefile, for --list-category-steps.
@refresh --watch [Makefile.toml]
def cargo-make-categories [--makefile: string, --cwd: string]: nothing -> table<value: string, description: string> {
    cargo-make-tasks --makefile $makefile --cwd $cwd --allow-private
    | where category != '' | group-by category
    | items {|category, tasks| {value: $category, description: $"($tasks | length) tasks"} }
}

# The profiles: `development` (the default) and every `[env.<profile>]` table of the makefile.
@refresh --watch [Makefile.toml]
def cargo-make-profiles [--makefile: string, --cwd: string]: nothing -> table<value: string, description: string> {
    let declared = cargo-make-file $makefile $cwd | get -o env | default {} | transpose value vars
    | where {|p| ($p.vars | describe) starts-with record }
    | each {|p| {value: $p.value, description: $"Sets ($p.vars | columns | str join ', ')"} }
    [{value: development, description: 'The default profile'}] | where value not-in $declared.value | append $declared
}

# An environment variable for the tasks: NAME=VALUE.
type cargo-make-env = [name: string@none "=" value: string@none]

# --- cargo make -----------------------------------------------------------------------------------

# Help or version instead of running tasks.
export extern "cargo make" [
    (
        --help(-h)  # Print help information
        | --version(-V)  # Print version information
    )
]

# Rust task runner and build tool: run a task of Makefile.toml (`makers` is the same tool).
export extern "cargo make" [
    task?: string@cargo-make-tasks  # The task to run (default: default)
    ...task_arguments: string@none  # Arguments for the task (CARGO_MAKE_TASK_ARGS)
    --makefile: path  # The TOML file with the task definitions (default: Makefile.toml)
    --task(-t): string@cargo-make-tasks  # The task to run (the flag may be left out when the task comes last)
    --profile(-p): string@cargo-make-profiles  # The profile, converted to lower case (default: development)
    --cwd: directory  # Run in this directory; the makefile is searched for from here
    --no-workspace  # Disable workspace support (run tasks on the workspace, not on its members)
    --no-on-error  # Disable the on-error flow, even when the config sections define one
    --allow-private  # Allow invoking private tasks
    --skip-init-end-tasks  # Skip the init and end tasks
    --skip-tasks: string@none  # Skip the tasks matching this regex (pre.*|post.*)
    --env-file: path  # Set environment variables from this file
    --env(-e)*: cargo-make-env  # Set an environment variable (NAME=VALUE)
    (
        --loglevel(-l): string@$CARGO_MAKE_LOGLEVELS  # The log level (default: info)
        | --verbose(-v)  # Log verbosely (--loglevel verbose)
        | --quiet  # Log errors only (--loglevel error)
        | --silent  # Log nothing (--loglevel off)
    )?
    --no-color  # Disable coloured output
    --time-summary  # Print a summary of the time each task took at the end of the flow
    --experimental  # Allow the unsupported experimental predefined tasks
    --disable-check-for-updates  # Skip the update check at startup
    (
        --print-steps  # Print the steps of the flow in the order they would run, without running them
        | --list-all-steps  # List all known steps
        | --list-category-steps: string@cargo-make-categories  # List the steps of a category
        | --diff-steps  # Diff the custom flow against the prebuilt flow (needs git)
    )?
    --output-format: string@$CARGO_MAKE_OUTPUT_FORMATS  # The format of --print-steps and the step lists
    --output-file: path  # Write the step list to this file
    --hide-uninteresting  # Hide minor tasks such as pre/post hooks in the step lists
]

# `makers` is cargo-make's own binary; it runs as `cargo make`.
export alias makers = cargo make
