# Completions for mix, the Elixir build tool, written in the completion language.
#
# Tasks complete from mix's built-in ones plus the project's own under lib/mix/tasks;
# dependencies from mix.lock; test tags from the @tag/@moduletag lines of test/**/*_test.exs;
# archives from `mix archive`. Everything is read from the project in the working directory.

# The tasks that ship with mix.
const mix_builtin_tasks = [
    [value description];
    [app.config "Configure the application"]
    [app.start "Start all registered apps"]
    [app.tree "Print the application tree"]
    [archive "List installed archives"]
    [archive.build "Archive this project into a .ez file"]
    [archive.install "Install an archive locally"]
    [archive.uninstall "Uninstall archives"]
    [clean "Delete generated application files"]
    [cmd "Execute the given command"]
    [compile "Compile source files"]
    [deps "List dependencies and their status"]
    [deps.clean "Delete the given dependencies' files"]
    [deps.compile "Compile dependencies"]
    [deps.get "Get all out of date dependencies"]
    [deps.tree "Print the dependency tree"]
    [deps.unlock "Unlock the given dependencies"]
    [deps.update "Update the given dependencies"]
    [do "Execute the tasks separated by +"]
    [escript "List installed escripts"]
    [escript.build "Build an escript for the project"]
    [escript.install "Install an escript locally"]
    [escript.uninstall "Uninstall escripts"]
    [format "Format the given files and patterns"]
    [help "Print help information for tasks"]
    [hex "Print Hex help information"]
    [loadconfig "Load and persist the given configuration"]
    [local "List local tasks"]
    [local.hex "Install Hex locally"]
    [local.public_keys "Manage public keys"]
    [local.rebar "Install Rebar3 locally"]
    [new "Create a new Elixir project"]
    [profile.cprof "Profile the given file or expression with cprof"]
    [profile.eprof "Profile the given file or expression with eprof"]
    [profile.fprof "Profile the given file or expression with fprof"]
    [profile.tprof "Profile the given file or expression with tprof"]
    [release "Assemble a self-contained release"]
    [release.init "Generate sample files for releases"]
    [run "Start and run the current application"]
    [test "Run a project's tests"]
    [test.coverage "Build a report from exported cover results"]
    [xref "Print information about cross references"]
]

# The project's own tasks: the `Mix.Tasks.*` modules under lib/mix/tasks, by task name.
@refresh --watch [lib/mix/tasks]
def mix-project-tasks []: nothing -> table<value: string, description: string> {
    try {
        glob 'lib/mix/tasks/**/*.ex'
        | each {|file| open --raw $file | parse --regex 'defmodule Mix\.Tasks\.(?<module>[\w.]+)' | get module }
        | flatten
        | each {|module|
            let name = $module | split row '.' | each { str replace --all --regex '([a-z0-9])([A-Z])' '${1}_${2}' | str lowercase } | str join '.'
            {value: $name, description: 'Project task'}
        }
        | uniq-by value
    } catch { [] }
}

# Every task: the built-in ones and the project's own.
@refresh --watch [lib/mix/tasks]
def mix-tasks []: nothing -> table<value: string, description: string> {
    let project = mix-project-tasks
    ($mix_builtin_tasks | where value not-in $project.value) ++ $project
}

# The dependencies locked in mix.lock, with where they come from.
@refresh --watch [mix.lock]
def mix-deps []: nothing -> table<value: string, description: string> {
    try {
        open --raw mix.lock
        | parse --regex '(?m)^\s*"(?<value>[\w-]+)":\s*\{:(?<scm>\w+)'
        | uniq-by value
        | each {|dep| {value: $dep.value, description: $'From ($dep.scm)'} }
    } catch { [] }
}

# The tags of the test suite, from its @tag and @moduletag attributes.
@refresh --watch [test]
def mix-test-tags []: nothing -> table<value: string, description: string> {
    try {
        glob 'test/**/*_test.exs'
        | each {|file| open --raw $file | parse --regex '@(?<kind>module)?tag\s+:?(?<tag>\w+)' }
        | flatten
        | uniq-by tag
        | each {|t| {value: $t.tag, description: (if ($t.kind | is-empty) { 'Test tag' } else { 'Module tag' })} }
    } catch { [] }
}

# The installed archives, as `mix archive` lists them.
@refresh 1min
def mix-archives []: nothing -> table<value: string, description: string> {
    let out = try { ^mix archive | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it starts-with '* ' | each {|l| {value: ($l | str substring 2..), description: 'Installed archive'} }
}

const mix_envs = [
    [value description];
    [dev "Development"]
    [test "Tests"]
    [prod "Production"]
]

# Run Elixir tasks.
export extern mix [
    task?: string@mix-project-tasks  # A task of the project
    ...task_arguments: string@none   # Arguments of the task
]

# Print help or the Elixir version.
export extern mix [
    (
        --help(-h)       # Print help
        | --version(-v)  # Print the Elixir version
    )
]

# Start all registered apps.
export extern "mix app.start" []

# List installed archives.
export extern "mix archive" []

# Archive this project into a .ez file.
export extern "mix archive.build" [
    --no-compile          # Skip compilation
]

# Install an archive locally.
export extern "mix archive.install" [
    ...source: path  # Path or URL of the archive, or hex PACKAGE, git URL, github USER/REPO
]

# Uninstall archives.
export extern "mix archive.uninstall" [
    ...archives: string@mix-archives  # Archives to uninstall
]

# Delete generated application files.
export extern "mix clean" [
    --all                 # Clean everything, including dependencies
]

# Execute the given command in each app of an umbrella project.
export extern "mix cmd" [
    ...command: string@command  # The command to run
]

# Compile source files.
export extern "mix compile" [
    --force               # Force compilation
    --warnings-as-errors  # Treat warnings as errors
    --no-deps-check       # Don't check dependencies
    --all-warnings        # Print warnings from all files
]

# List dependencies and their status.
export extern "mix deps" []

# Delete the given dependencies' files.
export extern "mix deps.clean" [
    (
        --all                 # Clean all dependencies
        | --unused            # Clean only unused dependencies
    )?
    --unlock                  # Also unlock the dependencies
    --build                   # Only remove the compiled files
    ...deps: string@mix-deps  # Dependencies to clean
]

# Compile dependencies.
export extern "mix deps.compile" [
    ...deps: string@mix-deps  # Dependencies to compile
]

# Get all out of date dependencies.
export extern "mix deps.get" [
    --only: string@$mix_envs  # Only fetch dependencies for this environment
    --check-locked            # Fail if the lock file would change
    --no-archives-check       # Don't check archives
]

# Unlock the given dependencies.
export extern "mix deps.unlock" [
    (
        --all                 # Unlock all dependencies
        | --unused            # Unlock unused dependencies
        | --check-unused      # Fail if there are unused dependencies
    )?
    ...deps: string@mix-deps  # Dependencies to unlock
]

# Update the given dependencies.
export extern "mix deps.update" [
    --all                     # Update all dependencies
    --only: string@$mix_envs  # Only update dependencies for this environment
    ...deps: string@mix-deps  # Dependencies to update
]

# Execute the tasks separated by +.
export extern "mix do" [
    ...tasks: string@mix-tasks  # Tasks and their arguments, separated by +
]

# Build an escript for the project.
export extern "mix escript.build" [
    --force               # Force compilation regardless of modification times
    --no-compile          # Skip compilation to .beam files
]

# Format the given files and patterns.
export extern "mix format" [
    --check-formatted              # Fail if a file is not formatted
    --dot-formatter: path          # File with the formatter configuration
    --stdin-filename: string@none  # File name to use for code read from standard input
    ...files: path                 # Files to format (the configured ones by default)
]

# Print help information for tasks.
export extern "mix help" [
    task?: string@mix-tasks  # Task to show help for
]

# Load and persist the given configuration.
export extern "mix loadconfig" [
    path?: path    # The configuration file to load (default: config/config.exs)
]

# List local tasks.
export extern "mix local" []

# Install Hex locally.
export extern "mix local.hex" []

# Manage public keys.
export extern "mix local.public_keys" [
    path?: path           # A public key file to add to the trusted keys
]

# Install Rebar3 locally.
export extern "mix local.rebar" [
    ("rebar3" path: path)?  # Install this local rebar3 executable instead of downloading one
]

# Create a new Elixir project.
export extern "mix new" [
    (
        --sup              # Generate an OTP application skeleton with a supervision tree
        | --umbrella       # Generate an umbrella project
    )?
    --app: string@none     # Name of the OTP application
    --module: string@none  # Name of the modules in the generated skeleton
    path: path             # Directory of the new project
]

# Profile the given file or expression with fprof.
export extern "mix profile.fprof" [
    file?: path    # The script to profile (or pass --eval)
    ...script_arguments: string@none  # Arguments of the script
]

# Start and run the current application.
export extern "mix run" [
    --config(-c): path         # Load this configuration file
    --eval(-e): string@none    # Evaluate this code
    --require(-r)*: path       # Require files matching this pattern before running
    --parallel-require*: path  # Require files matching this pattern in parallel
    --pr*: path                # Require files matching this pattern in parallel
    --no-compile               # Don't compile, even if files need it
    --no-deps-check            # Don't check dependencies
    --no-halt                  # Don't halt the system after running the command
    --no-start                 # Don't start applications after compilation
    file?: path                # The script to run (or pass --eval)
    ...script_arguments: string@none  # Arguments of the script
]

# Run a project's tests.
export extern "mix test" [
    --trace                           # Run tests with detailed reporting, one case at a time
    --max-cases: int                  # Most test cases to run asynchronously
    --cover                           # Run the coverage tool
    --force                           # Force compilation regardless of modification times
    --no-compile                      # Don't compile, even if files need it
    --no-start                        # Don't start applications after compilation
    (
        --color                       # Colour the output
        | --no-color                  # Don't colour the output
    )?
    --include*: string@mix-test-tags  # Include tests that match this filter
    --exclude*: string@mix-test-tags  # Exclude tests that match this filter
    --only*: string@mix-test-tags     # Run only tests that match this filter
    --seed: int                       # Seed of the random test order (0 disables randomization)
    --timeout: int                    # Timeout of each test, in milliseconds
    (
        --failed                      # Only run tests that failed the last time
        | --stale                     # Only run tests whose files changed
    )?
    --warnings-as-errors              # Treat compilation warnings as errors
    --max-failures: int               # Stop after this many failures
    --slowest: int                    # Print the slowest tests
    --partitions: int                 # Number of test partitions
    ...paths: path                    # Test files or directories (file:line allowed)
]
