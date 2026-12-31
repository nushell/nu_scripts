# Completions for bacon, the background code checker, written in the completion language.
#
# Checked against bacon 3.26. Jobs come from the project's bacon.toml, .config/bacon.toml and
# Cargo.toml metadata, next to bacon's default jobs.

# The jobs of a bacon config, described by their command.
def bacon-config-jobs [jobs: record, source: string]: nothing -> table<value: string, description: string> {
    $jobs | transpose name job | each {|row|
        let command = $row.job | get -o command | default [] | if ($in | describe) == string { $in } else { $in | str join ' ' }
        {value: $row.name, description: (if ($command | is-empty) { $source } else { $"($command) \(($source))" })}
    }
}

# The jobs bacon can run here: the project's, then bacon's default ones.
def bacon-jobs []: nothing -> table<value: string, description: string> {
    let read = {|file| if ($file | path exists) { try { open --raw $file | from toml } catch { {} } } else { {} } }
    let cargo = do $read Cargo.toml
    let project = [
        (bacon-config-jobs (do $read bacon.toml | get -o jobs | default {}) bacon.toml)
        (bacon-config-jobs (do $read ('.config' | path join bacon.toml) | get -o jobs | default {}) .config/bacon.toml)
        (bacon-config-jobs ($cargo | get -o package.metadata.bacon.jobs | default {}) Cargo.toml)
        (bacon-config-jobs ($cargo | get -o workspace.metadata.bacon.jobs | default {}) Cargo.toml)
    ] | flatten
    let defaults = [
        [value description];
        [check 'cargo check']
        [check-all 'cargo check --all-targets']
        [clippy 'cargo clippy']
        [clippy-all 'cargo clippy --all-targets']
        [test 'cargo test']
        [nextest 'cargo nextest run']
        [doc 'cargo doc --no-deps']
        [doc-open 'cargo doc --no-deps --open']
        [run 'cargo run']
        [run-long 'cargo run, for a program that keeps running']
    ]
    $project ++ $defaults | uniq-by value
}

# The features of the crate, from its Cargo.toml.
def bacon-features []: nothing -> table<value: string, description: string> {
    if not ('Cargo.toml' | path exists) { return [] }
    try { open --raw Cargo.toml | from toml | get -o features | default {} | columns } catch { [] }
    | each {|f| {value: $f, description: 'Feature'} }
}

# Print help or the version.
@example "Run `cargo test` whenever a change is detected in the given directory" "bacon test <path_to_directory>"
@example "Run `cargo check` against all targets whenever a change is detected in the current directory" "bacon check-all"
@example "Run a specific job whenever a change is detected in the current directory" "bacon <run_test_clippy_doc>"
@example "List all currently available jobs" "bacon --list-jobs"
@example "Initialize a `bacon.toml` configuration file in the current directory" "bacon --init"
export extern bacon [
    (
        --help       # Print help
        | --version  # Print the version
    )
]

# Watch the project and run a job on every change.
export extern bacon [
    first?: string@bacon-jobs.value | directory   # The job to run, or the project's directory
    second?: string@bacon-jobs.value | directory  # The job or the directory, whichever the first isn't
    --job(-j): string@bacon-jobs.value            # The job to run
    --project: directory                          # Run the jobs in this project
    --prefs                                       # Print the path of the prefs file, creating it if needed
    --headless                                    # Run the default job on changes, without the interface
    --summary(-s)                                 # Start in summary mode
    --no-summary(-S)                              # Start in full mode
    --wrap(-w)                                    # Start with wrapped lines
    --no-wrap(-W)                                 # Start with lines not wrapped
    --reverse                                     # Start with the order reversed
    --no-reverse                                  # Start with the standard order
    --help-line                                   # Show a help line
    --no-help-line                                # Don't show a help line
    --list-jobs(-l)                               # List the jobs
    --offline                                     # Don't access the network
    --init                                        # Create a bacon.toml to customize
    --listen                                      # Listen on a Unix socket for commands
    --no-listen                                   # Don't listen on a Unix socket
    --send: string                                # Send a command on bacon's Unix socket
    --no-default-features                         # Ignore the default features of the package and the job
    --features: list<string@bacon-features.value> # Activate these features, besides the job's
    --all-features                                # Activate all features
    --export-locations(-e)                        # Export the locations to .bacon-locations
    --no-export-locations(-E)                     # Don't export the locations
    --watch: path                                 # Watch this path instead of the project's
    --config-toml: string                         # Configuration, as a TOML string
    --
    ...job_args: string                           # Arguments for the job
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
