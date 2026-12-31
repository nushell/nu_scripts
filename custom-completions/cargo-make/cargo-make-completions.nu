# Completions for cargo-make and its `makers` binary (flags from `cargo make --help`), in the
# completion language. Load with `use cargo-make-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# A makefile as a record, with the tasks of the makefiles it extends (one level) under its own.
def cargo-make-read-toml [file: path]: nothing -> record {
    let doc = try { open $file | default {} } catch { return {} }
    let base_dir = $file | path dirname
    let extend = $doc.extend?
    let parent_files = if ($extend | is-empty) {
        []
    } else if ($extend | describe) == 'string' {
        [$extend]
    } else if (($extend | describe) | str starts-with 'record') {
        [$extend.path?] | compact
    } else if (($extend | describe) | str starts-with 'list') {
        $extend | each {|e| if ($e | describe) == 'string' { $e } else { $e.path? } } | compact
    } else {
        []
    }
    let parent_tasks = $parent_files | reduce --fold {} {|rel, acc|
        let p = $base_dir | path join $rel
        let pdoc = try { open $p | default {} } catch { {} }
        $acc | merge ($pdoc.tasks? | default {})
    }
    let merged_tasks = $parent_tasks | merge ($doc.tasks? | default {})
    $doc | upsert tasks $merged_tasks
}

# The makefile cargo-make reads (`--makefile`, default Makefile.toml, from `--cwd` if given) as a
# record; {} when it is missing or unreadable.
def cargo-make-file [makefile?: string]: nothing -> record {
    let target = $makefile | default Makefile.toml
    if ($target | path exists) {
        cargo-make-read-toml $target
    } else {
        {}
    }
}

const CARGO_MAKE_LOGLEVELS = {
    verbose: "Everything, including the commands each task runs"
    info: "Progress and results (default)"
    error: "Errors only"
    off: "Nothing"
}

const CARGO_MAKE_OUTPUT_FORMATS = {
    default: "Tasks grouped by category, with descriptions (default)"
    short-description: "One line per task: its name and description"
    markdown: "A Markdown document"
    markdown-single-page: "A single Markdown page"
    markdown-sub-section: "A Markdown sub-section, to embed in another document"
    autocomplete: "Task names only, for shell completion"
}

const CARGO_MAKE_SHELLS = {
    zsh: "Zsh (installed as ~/.zfunc/_cargo-make)"
}

# The tasks of the makefile, described, with their category; private ones only with --allow-private.
@refresh --watch [Makefile.toml]
def cargo-make-tasks [
    --makefile: string
    --allow-private
]: nothing -> table<value: string, description: string, category: string> {
    cargo-make-file $makefile
    | get -o tasks
    | default {}
    | transpose value task
    | where {|t|
        (($t.task | describe) | str starts-with 'record') and ($allow_private or not ($t.task.private? | default false))
    }
    | each {|t|
        {
            value: $t.value
            description: ($t.task.description? | default '')
            category: ($t.task.category? | default '')
        }
    }
}

# The task categories of the makefile, for --list-category-steps.
@refresh --watch [Makefile.toml]
def cargo-make-categories [--makefile: string]: nothing -> table<value: string, description: string> {
    cargo-make-tasks --makefile $makefile --allow-private
    | where category != ''
    | group-by category
    | items {|category, tasks| {value: $category, description: $"($tasks | length) tasks"} }
}

# The profiles: `development` (the default) and every `[env.<profile>]` table of the makefile.
@refresh --watch [Makefile.toml]
def cargo-make-profiles [--makefile: string]: nothing -> table<value: string, description: string> {
    let declared = cargo-make-file $makefile
    | get -o env
    | default {}
    | transpose value vars
    | where {|p| ($p.vars | describe) | str starts-with 'record' }
    | each {|p| {value: $p.value, description: $"Sets ($p.vars | columns | str join ', ')"} }
    [{value: development, description: 'The default profile'}]
    | where value not-in $declared.value
    | append $declared
}

# An environment variable for the tasks: NAME=VALUE.
type cargo-make-env = [name: string@env "=" value: string]

# Task and flow options
type cargo-make-flow-flags = (
    --makefile: path  # The TOML file with the task definitions (default: Makefile.toml)
    --task(-t): string@cargo-make-tasks  # The task to run (the flag may be left out when the task comes last)
    --profile(-p): string@cargo-make-profiles  # The profile, converted to lower case (default: development)
    --cwd: directory@cwd  # Run in this directory; the makefile is searched for from here
    --no-workspace  # Disable workspace support (run tasks on the workspace, not on its members)
    --no-on-error  # Disable the on-error flow, even when the config sections define one
    --allow-private  # Allow invoking private tasks
    --skip-init-end-tasks  # Skip the init and end tasks
    --skip-tasks: string  # Skip the tasks matching this regex (pre.*|post.*)
    --env-file: path  # Set environment variables from this file
    --env(-e)*: cargo-make-env  # Set an environment variable (NAME=VALUE)
    --experimental  # Allow the unsupported experimental predefined tasks
    --disable-check-for-updates  # Skip the update check at startup
)

# Logging and step list options
type cargo-make-output-flags = (
    (
        --loglevel(-l): string@$CARGO_MAKE_LOGLEVELS  # The log level (default: info)
        | --verbose(-v)  # Log verbosely (--loglevel verbose)
        | --quiet  # Log errors only (--loglevel error)
        | --silent  # Log nothing (--loglevel off)
    )?
    --no-color  # Disable coloured output
    --time-summary  # Print a summary of the time each task took at the end of the flow
    (
        --print-steps  # Print the steps of the flow in the order they would run, without running them
        | --list-all-steps  # List all known steps
        | --list-category-steps: string@cargo-make-categories  # List the steps of a category
        | --diff-steps  # Diff the custom flow against the prebuilt flow (needs git)
    )?
    --output-format: string@$CARGO_MAKE_OUTPUT_FORMATS  # The format of --print-steps and the step lists
    --output-file: path  # Write the step list to this file
    --hide-uninteresting  # Hide minor tasks such as pre/post hooks in the step lists
)

# Help, version or a completion script instead of running tasks
type cargo-make-info-flags = (
    (
        --help(-h)  # Print help information
        | --version(-V)  # Print version information
        | --completion: string@$CARGO_MAKE_SHELLS  # Install the task completion script of a shell
    )
)

# --- cargo make, makers ---------------------------------------------------------------------------

# Help, version or a completion script instead of running tasks.
export extern "cargo make" [...cargo-make-info-flags]

# Rust task runner and build tool: run a task of Makefile.toml.
export extern "cargo make" [
    task?: string@cargo-make-tasks  # The task to run (default: default)
    ...task_arguments: string  # Arguments for the task (CARGO_MAKE_TASK_ARGS)
    ...cargo-make-flow-flags
    ...cargo-make-output-flags
]

# Help, version or a completion script instead of running tasks.
export extern makers [...cargo-make-info-flags]

# cargo-make's own binary: run a task of Makefile.toml, as `cargo make` does.
export extern makers [
    task?: string@cargo-make-tasks  # The task to run (default: default)
    ...task_arguments: string  # Arguments for the task (CARGO_MAKE_TASK_ARGS)
    ...cargo-make-flow-flags
    ...cargo-make-output-flags
]
