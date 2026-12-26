# Completions for mix, the Elixir build tool, written in the completion language.
#
# Tasks complete from mix's built-in ones (and Hex's), the project's own under lib/mix/tasks, those
# of its dependencies under deps/*/lib/mix/tasks and the aliases of mix.exs; dependencies from
# mix.lock; test tags from the @tag/@moduletag lines of test/**/*_test.exs; archives and escripts
# from `mix archive` and `mix escript`. Everything is read from the project in the working
# directory.

const MIX_BUILTIN_TASKS = [[value description];
    [app.config "Configure all registered applications"]
    [app.start "Start all registered applications"]
    [app.tree "Print the application dependency tree"]
    [archive "List installed Mix archives"]
    [archive.build "Archive this project into a .ez file"]
    [archive.install "Install an archive locally"]
    [archive.uninstall "Uninstall local archives"]
    [clean "Delete generated application files"]
    [cmd "Execute a shell or system command"]
    [compile "Compile source files"]
    [deps "List dependencies and their status"]
    [deps.clean "Delete the given dependencies' files"]
    [deps.compile "Compile dependencies"]
    [deps.get "Fetch all unavailable or out-of-date dependencies"]
    [deps.tree "Print the dependency tree"]
    [deps.unlock "Unlock the given dependencies"]
    [deps.update "Update the given dependencies"]
    [do "Execute multiple Mix tasks separated by `+`"]
    [escript "List installed escripts"]
    [escript.build "Build an escript executable for the project"]
    [escript.install "Install an escript locally"]
    [escript.uninstall "Uninstall local escripts"]
    [eval "Evaluate the given Elixir expression"]
    [format "Format the given Elixir files and patterns"]
    [help "Print help for tasks, aliases, modules and applications"]
    [hex "Print Hex package manager help"]
    [loadconfig "Load and persist the given configuration"]
    [local "List tasks installed locally via archives"]
    [local.hex "Install Hex locally"]
    [local.public_keys "Manage trusted public keys"]
    [local.rebar "Install Rebar3 locally"]
    [new "Create a new Elixir project"]
    [profile.cprof "Profile a file or expression with cprof"]
    [profile.eprof "Profile a file or expression with eprof"]
    [profile.fprof "Profile a file or expression with fprof"]
    [profile.tprof "Profile a file or expression with tprof"]
    [release "Assemble a self-contained OTP release"]
    [release.init "Generate sample files for OTP releases"]
    [run "Start and run the current application"]
    [test "Run a project's ExUnit tests"]
    [test.coverage "Build a report from exported test coverage"]
    [xref "Print cross-reference and compile-dependency information"]
]

const MIX_ENVS = {
    dev: "Development environment"
    test: "Test environment"
    prod: "Production environment"
}

const MIX_TREE_FORMATS = {
    pretty: "Unicode box-drawing tree (default on Unix)"
    plain: "ASCII tree without Unicode characters"
    dot: "Graphviz DOT graph file"
}

const MIX_XREF_FORMATS = {
    pretty: "Unicode box-drawing tree (default)"
    plain: "ASCII tree without Unicode characters"
    stats: "Summary statistics and top compile-connected files"
    cycles: "Strongly-connected dependency cycles"
    dot: "Graphviz DOT graph file"
}

const MIX_XREF_LABELS = {
    compile: "Direct compile-time dependencies (macros, module body calls)"
    compile-connected: "Compile-time dependencies with transitive runtime files"
    export: "Struct and public API export dependencies"
    runtime: "Runtime function calls"
}

# The tasks a directory of `Mix.Tasks.*` modules defines, by task name.
def mix-tasks-in [dir: string, description: string]: nothing -> table<value: string, description: string> {
    try {
        glob $"($dir)/**/*.ex"
        | each {|file| open --raw $file | parse --regex 'defmodule Mix\.Tasks\.(?<module>[\w.]+)' | get module }
        | flatten
        | each {|module|
            let name = $module
                | split row "."
                | each { str replace --all --regex '([a-z0-9])([A-Z])' '${1}_${2}' | str lowercase }
                | str join "."
            {value: $name, description: $description}
        }
    } catch { [] }
}

# The project's own tasks, those of its dependencies, and the aliases of mix.exs.
@refresh --watch [mix.exs mix.lock lib/mix/tasks]
def mix-project-tasks []: nothing -> table<value: string, description: string> {
    let own = mix-tasks-in lib/mix/tasks "Project task"
    let deps = try { %ls deps | where type == dir | get name } catch { [] }
        | each {|dep| mix-tasks-in ($dep | path join lib mix tasks) $"Task of ($dep | path basename)" }
        | flatten
    let tasks = $own ++ $deps
    let aliases = try {
        let raw = open --raw mix.exs
        let block = $raw | parse --regex '(?s)defp?\s+aliases\b.*?\[(?<body>.*?)\]\s*end' | get 0?.body? | default ""
        $block
        | lines
        | each {|l| $l | parse --regex '^\s*(?:"(?<q>[a-zA-Z0-9_.:-]+)"|(?<a>[a-zA-Z_][a-zA-Z0-9_]*)):' | get 0? }
        | compact
        | each {|m| {value: ($m.q? | default $m.a?), description: "Alias"} }
    } catch { [] }
    ($tasks ++ $aliases) | uniq-by value
}

# Every task: the built-in ones, the project's and its dependencies', and the aliases.
@refresh --watch [mix.exs mix.lock lib/mix/tasks]
def mix-tasks []: nothing -> table<value: string, description: string> {
    let project = mix-project-tasks
    ($MIX_BUILTIN_TASKS | where value not-in ($project | get --optional value | default [])) ++ $project
}

# Dependencies locked in `mix.lock`, described by their SCM source.
@refresh --watch [mix.lock]
def mix-deps []: nothing -> table<value: string, description: string> {
    try {
        open --raw mix.lock
        | parse --regex '(?m)^\s*"?(?<value>[\w-]+)"?:\s*\{:(?<scm>\w+)'
        | uniq-by value
        | each {|dep| {value: $dep.value, description: $"From ($dep.scm)"} }
    } catch { [] }
}

# Child apps inside an umbrella project's `apps/` directory.
@refresh --watch [apps]
def mix-umbrella-apps []: nothing -> table<value: string, description: string> {
    try {
        glob "apps/*/mix.exs"
        | each {|p| {value: ($p | path dirname | path basename), description: "Umbrella child application"} }
    } catch { [] }
}

# ExUnit `@tag` and `@moduletag` filters discovered in `test/**/*_test.exs`.
@refresh --watch [test]
def mix-test-tags []: nothing -> table<value: string, description: string> {
    try {
        glob "test/**/*_test.exs"
        | each {|file| open --raw $file | parse --regex '@(?<kind>module)?tag\s+:?(?<tag>\w+)' }
        | flatten
        | uniq-by tag
        | each {|t|
            {
                value: $t.tag
                description: (if ($t.kind | is-empty) { "Test tag" } else { "Module tag" })
            }
        }
    } catch { [] }
}

# Installed Mix archives from `mix archive`.
@refresh 1min
def mix-archives []: nothing -> table<value: string, description: string> {
    let out = try { ^mix archive | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout
    | lines
    | where $it starts-with "* "
    | each {|l| {value: ($l | str substring 2.. | split row " " | first), description: "Installed archive"} }
}

# Installed Mix escripts from `mix escript`.
@refresh 1min
def mix-escripts []: nothing -> table<value: string, description: string> {
    let out = try { ^mix escript | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout
    | lines
    | where $it starts-with "* "
    | each {|l| {value: ($l | str substring 2.. | split row " " | first), description: "Installed escript"} }
}

# A test file or directory, optionally pinned to a 1-indexed line number (`test/my_test.exs:42`).
type mix-test-target = [file: path (":" line: int)?]

# Verification and compilation guard options
type mix-check-flags = (
    --[no-]compile  # Compile files if needed before running
    --[no-]deps-check  # Check that dependencies are up to date
    --[no-]archives-check  # Check installed Mix archives
    --[no-]elixir-version-check  # Check the Elixir version requirement in mix.exs
)

# Elixir compiler options
type mix-compile-flags = (
    --force  # Force compilation regardless of modification times
    --[no-]docs  # Attach `@doc` and `@moduledoc` chunks to compiled modules
    --[no-]debug-info  # Attach `:debug_info` chunks to compiled `.beam` files
    --[no-]consolidate-protocols  # Consolidate protocols across compiled applications
    --ignore-module-conflict  # Do not emit warnings when a module is redefined
    --warnings-as-errors  # Treat compilation warnings as errors
    --all-warnings  # Print warnings from all files, including unchanged ones
    --long-compilation-threshold: int  # Seconds before warning that a file is taking long to compile
    --long-verification-threshold: int  # Seconds before warning on slow module verification
    --profile: string@[time]  # Profile compilation steps
    --purge-consolidation-path-if-stale: directory  # Delete consolidated protocols if this path is stale
    --[no-]purge-compiler-modules  # Purge transient compiler modules after compilation
    --[no-]verification  # Verify undefined function and module references after compilation
    --tracer*: string  # Compilation tracer module name
    --[no-]check-cwd  # Verify compilation happens from the same working directory
    --verbose  # Print each file being compiled
)

# Shared options for `mix archive.install` and `mix escript.install`
type mix-package-install-flags = (
    --force  # Install without a confirmation prompt
    --sha512: string  # Expected SHA-512 checksum of the package archive
    --submodules  # Fetch Git submodules when installing from Git
    --sparse: string  # Checkout a single subdirectory inside a Git repository
    --app: string  # Override the OTP application name
    --organization: string  # Hex organization to fetch private packages from
    --repo: string  # Hex repository name (default: hexpm)
    --timeout: int  # Network request timeout in milliseconds
)

# Shared runtime evaluation options for `mix run` and `mix profile.*`
type mix-eval-runner-flags = (
    --eval(-e)*: string  # Evaluate the given Elixir code snippet
    --require(-r)*: path  # Require files matching this path or glob before running
    --parallel(-p)  # Require files in parallel
    --parallel-require*: path  # Require files matching this pattern in parallel (deprecated)
    --config(-c)*: path  # Load the given configuration file
    --[no-]start  # Start registered applications after compilation
)

# Cross-reference graph filtering options
type mix-xref-flags = (
    --exclude*: path  # Exclude paths from the cross-reference analysis
    --label: string@$MIX_XREF_LABELS  # Keep only dependencies with this relationship label
    --group*: list<path>  # Collapse comma-separated files into a single graph node
    --only-direct  # Keep only files with direct relationships
    --only-nodes  # Print node paths only without dependency edges
    --source*: path  # Display only dependencies reachable from this source file
    --sink*: path  # Display only files that reference this sink file
    --min-cycle-size: int  # Minimum cycle length reported by `--format cycles`
    --min-cycle-label: int  # Minimum edge count displayed on cycle labels
    --min-transitive-dependencies: int  # Minimum transitive dependencies reported in `--format stats`
    --format: string@$MIX_XREF_FORMATS  # Output format for cross-reference results
    --output: path  # Output path for DOT graphs (`-` for standard output)
    --fail-above: int  # Exit non-zero if the dependency or cycle count exceeds this limit
    --include-siblings  # Include `:in_umbrella` sibling dependencies
    ...mix-check-flags
)

# --- mix ------------------------------------------------------------------------------------------

# Run Elixir project tasks and custom aliases.
export extern mix [
    task?: string@mix-project-tasks  # Project task or mix.exs alias (default task when omitted)
    ...task_arguments: string  # Arguments forwarded to the task
]

# Print Mix usage help or the Elixir version.
export extern mix [
    (
        --help(-h)  # Print Mix usage information
        | --version(-v)  # Print Erlang/OTP and Mix version
    )
]

# --- mix app --------------------------------------------------------------------------------------

# Configure all registered applications without starting them.
export extern "mix app.config" [
    --preload-modules  # Preload all modules defined in registered applications
    ...mix-check-flags
]

# Start all registered applications and their supervision trees.
export extern "mix app.start" [
    --force  # Force compilation before starting applications
    --preload-modules  # Preload all modules defined in registered applications
    (
        --permanent  # Crash the BEAM node if the top-level application terminates
        | --temporary  # Allow the BEAM node to continue if the application terminates
    )?
    --[no-]start  # Start applications after compilation
    ...mix-check-flags
]

# Print the application dependency tree.
export extern "mix app.tree" [
    app?: string  # Root OTP application (defaults to the current project's app)
    --exclude*: string  # Exclude an OTP application from the printed tree
    --format: string@$MIX_TREE_FORMATS  # Tree output format
    --output: path  # Output path when `--format dot` is used (`-` for stdout)
    ...mix-check-flags
]

# --- mix archive & escript ------------------------------------------------------------------------

# List all locally installed Mix archives.
export extern "mix archive" []

# Archive the current project into an Erlang `.ez` archive.
export extern "mix archive.build" [
    --output(-o): path  # Output `.ez` archive filename
    --input(-i): directory  # Source directory to package instead of the current project
    --force  # Overwrite an existing archive without prompting
    --include-dot-files  # Include dotfiles from the input directory in the archive
    ...mix-check-flags
]

# Install a Mix archive locally from a `.ez` path, URL, `hex`, `github`, or `git`.
export extern "mix archive.install" [
    ...source: path  # Archive `.ez` path/URL, or `hex PACKAGE [VERSION]`, `github USER/REPO`, `git URL`
    ...mix-package-install-flags
]

# Uninstall locally installed Mix archives.
export extern "mix archive.uninstall" [
    ...archives: string@mix-archives  # Installed archives to remove
    --force  # Uninstall without confirmation prompt
]

# List all locally installed Mix escripts.
export extern "mix escript" []

# Build a self-contained Erlang escript executable for the project.
export extern "mix escript.build" [
    ...mix-compile-flags
    ...mix-check-flags
]

# Install an escript locally from a path, URL, `hex`, `github`, or `git`.
export extern "mix escript.install" [
    ...source: path  # Escript path/URL, or `hex PACKAGE [VERSION]`, `github USER/REPO`, `git URL`
    ...mix-package-install-flags
]

# Uninstall locally installed escripts.
export extern "mix escript.uninstall" [
    ...escripts: string@mix-escripts  # Installed escripts to remove
    --force  # Uninstall without confirmation prompt
]

# --- mix clean, cmd, compile, do, eval, format, run -----------------------------------------------

# Delete generated application build artifacts.
export extern "mix clean" [
    --deps  # Also clean compiled dependency build files
    --all  # Clean everything, including dependencies
    --only: string@$MIX_ENVS  # Only clean build artifacts for this Mix environment
]

# Execute a command in the project (or in each child app of an umbrella project).
export extern "mix cmd" [
    --app*: string@mix-umbrella-apps  # Limit execution to these umbrella child applications
    --cd: directory  # Change to this directory before running the command
    --shell  # Execute the command through the OS shell
    ...command: string@command  # The command to run
]

# Compile project source files across registered compilers.
export extern "mix compile" [
    --list  # List all enabled Mix compilers
    --erl-config: path  # Path to an Erlang `.config` term file loaded before compiling
    --return-errors  # Return diagnostic structs instead of exiting
    ...mix-compile-flags
    ...mix-check-flags
]

# Compile Elixir `.ex` source files.
export extern "mix compile.elixir" [
    ...mix-compile-flags
]

# Compile Erlang `.erl` source files.
export extern "mix compile.erlang" [
    --force  # Force recompilation of Erlang sources
    --all-warnings  # Print warnings from unchanged Erlang files
    --verbose  # Print each `.erl` file being compiled
]

# Write the OTP `.app` resource file.
export extern "mix compile.app" [
    --force  # Force regeneration of the `.app` file
    --compile-path: directory  # Destination directory for the `.app` file
]

# Consolidate Elixir protocols across all paths.
export extern "mix compile.protocols" [
    --force  # Force protocol consolidation
]

# Execute multiple Mix tasks sequentially, separated by `+` (or `,`).
export extern "mix do" [
    ...tasks: string@mix-tasks  # Tasks and their options separated by `+`
]

# Evaluate an Elixir code snippet without starting the current application.
export extern "mix eval" [
    expression: string  # Elixir code expression to evaluate
    --no-mix-exs  # Allow running outside a Mix project directory
    ...mix-check-flags
]

# Format Elixir source files and glob patterns using `.formatter.exs`.
export extern "mix format" [
    ...files: path  # Files or glob patterns to format (`-` for standard input)
    --check-formatted  # Exit non-zero if any file is not formatted
    --check-equivalent  # Verify formatted AST is semantically equivalent
    --dry-run  # Do not write formatted changes back to disk
    --dot-formatter: path  # Path to the `.formatter.exs` configuration file
    --stdin-filename: string  # Filename assumed when formatting code from stdin
    --no-exit  # Keep the VM alive until stdin closes (editor server mode)
    --no-compile  # Do not compile plugins or dependencies before formatting
    --force  # Format files even if unchanged in formatter cache
    --migrate  # Migrate deprecated syntax constructs while formatting
    --verbose  # Print every file modified by the formatter
]

# Start and run the current application, evaluating a script or `--eval` expression.
@example "Execute a particular file" "mix run <my_script_exs>"
export extern "mix run" [
    file?: path  # Elixir `.exs` script to execute
    ...script_arguments: string  # Arguments passed to the script via `System.argv/0`
    --pr*: path  # Require files matching this pattern in parallel (short alias)
    --preload-modules  # Preload all modules defined in applications
    --[no-]halt  # Halt the BEAM VM after running the script or expression
    --[no-]listeners  # Start configured Mix listeners
    --no-mix-exs  # Allow `mix run` without a `mix.exs` project file
    ...mix-eval-runner-flags
    ...mix-check-flags
]

# --- mix deps -------------------------------------------------------------------------------------

# List all dependencies and their lock/build status.
export extern "mix deps" [
    --all  # Check all dependencies regardless of current environment or target
]

# Delete the given dependencies' fetched and compiled files.
export extern "mix deps.clean" [
    ...deps: string@mix-deps  # Specific dependencies to clean
    (
        --all  # Clean all dependencies
        | --unused  # Clean only dependencies no longer referenced in mix.exs
    )?
    --unlock  # Also unlock the cleaned dependencies in mix.lock
    --build  # Remove only compiled build artifacts, keeping fetched sources
    --only: string@$MIX_ENVS  # Only clean dependencies for this Mix environment
]

# Compile dependencies.
export extern "mix deps.compile" [
    ...deps: string@mix-deps  # Specific dependencies to compile (all by default)
    --force  # Force compilation of dependencies
    --include-children  # Include umbrella child applications
    --skip-umbrella-children  # Skip compiling umbrella child applications
    --skip-local-deps  # Skip path dependencies (`path: ...`)
]

# Fetch all unavailable or out-of-date dependencies.
export extern "mix deps.get" [
    --only: string@$MIX_ENVS  # Only fetch dependencies for this environment
    --target: string  # Only fetch dependencies for this target
    --check-locked  # Fail if mix.lock would be modified
    --no-archives-check  # Skip checking installed Mix archives
]

# Print the dependency tree.
export extern "mix deps.tree" [
    dep?: string@mix-deps  # Root dependency to inspect (current project by default)
    --only: string@$MIX_ENVS  # Show dependencies only for this environment
    --target: string  # Show dependencies only for this target
    --exclude*: string@mix-deps  # Exclude dependencies from the tree
    --umbrella-only  # Show only `:in_umbrella` applications and relationships
    --format: string@$MIX_TREE_FORMATS  # Tree output format
    --output: path  # Output path when `--format dot` is used (`-` for stdout)
]

# Unlock the given dependencies in `mix.lock`.
export extern "mix deps.unlock" [
    ...deps: string@mix-deps  # Specific dependencies to unlock
    (
        --all  # Unlock all dependencies
        | --unused  # Unlock only dependencies unused in mix.exs
        | --check-unused  # Fail with non-zero status if mix.lock has unused entries
    )?
    --filter: string  # Unlock dependencies whose names contain this substring
]

# Update the given dependencies to newer versions allowed by `mix.exs`.
export extern "mix deps.update" [
    ...deps: string@mix-deps  # Specific dependencies to update
    --all  # Update all dependencies
    --only: string@$MIX_ENVS  # Only update dependencies for this environment
    --target: string  # Only update dependencies for this target
    --no-archives-check  # Skip checking installed Mix archives
]

# --- mix help, hex, loadconfig, local, new ---------------------------------------------------------

# Print documentation for Mix tasks, aliases, Elixir modules, or OTP applications.
export extern "mix help" [
    topic?: string@mix-tasks  # Task, alias, module (`Enum`), `app:NAME`, `c:MOD.cb/N`, or `t:MOD.t/N`
    (
        --names  # Print only task and alias names
        | --aliases  # Print only project aliases
        | --search: string  # Print tasks and aliases matching PATTERN
    )?
]

# Print Hex package manager tasks and overview.
export extern "mix hex" []

# Load and persist an application configuration file.
export extern "mix loadconfig" [
    path?: path  # Configuration `.exs` file to load (default: config/config.exs)
]

# List tasks installed locally via archives.
export extern "mix local" []

# Install or update Hex locally.
export extern "mix local.hex" [
    version?: string  # Specific Hex version to install
    --force  # Install without a confirmation prompt
    --if-missing  # Install only if Hex is not already installed
    --sha512: string  # Expected SHA-512 checksum
]

# List or install trusted public keys used by Mix archives and Hex.
export extern "mix local.public_keys" [
    path?: path  # Public key file to add to trusted keys
    --detailed  # Show full public key details
    --force  # Install key without confirmation prompt
]

# Install a local copy of Rebar3.
export extern "mix local.rebar" [
    ("rebar3" (path: path)?)?  # Copy this local `rebar3` binary instead of downloading
    --force  # Overwrite existing rebar3 without confirmation
    --if-missing  # Install only if rebar3 is not already installed
    --sha512: string  # Expected SHA-512 checksum
]

# Create a new Elixir project skeleton.
@example "Create a new project" "mix new <project_name>"
export extern "mix new" [
    path: path  # Directory path for the new project
    (
        --sup  # Generate an OTP application with a supervision tree
        | --umbrella  # Generate an umbrella project structure
    )?
    --app: string  # OTP application atom name
    --module: string  # Root CamelCase Elixir module name
]

# --- mix profile ----------------------------------------------------------------------------------

# Profile a file or expression using Erlang's call-count profiler `cprof`.
export extern "mix profile.cprof" [
    file?: path  # Script `.exs` file to profile
    --matching: string  # Only profile Module.function/arity matching this pattern
    --limit: int  # Filter out functions with call count below this threshold
    --module: string  # Only print statistics for this module
    --[no-]warmup  # Run a warmup pass before profiling
    --[no-]halt  # Halt the VM after profiling finishes
    ...mix-eval-runner-flags
    ...mix-check-flags
]

# Profile a file or expression using Erlang's time profiler `eprof`.
export extern "mix profile.eprof" [
    file?: path  # Script `.exs` file to profile
    --matching: string  # Only profile Module.function/arity matching this pattern
    --calls: int  # Filter out results with call count below this threshold
    --time: int  # Filter out results with execution time (us) below this threshold
    --sort: string@[time calls]  # Sort results by accumulated time or call count
    --[no-]warmup  # Run a warmup pass before profiling
    --[no-]halt  # Halt the VM after profiling finishes
    ...mix-eval-runner-flags
    ...mix-check-flags
]

# Profile a file or expression using Erlang's trace profiler `fprof`.
export extern "mix profile.fprof" [
    file?: path  # Script `.exs` file to profile
    --callers  # Print detailed caller and callee counts
    --details  # Include per-process profile breakdowns
    --sort: string@[acc own]  # Sort functions by accumulated time or own time
    --trace-to-file  # Record trace events to disk instead of memory
    --[no-]warmup  # Run a warmup pass before profiling
    ...mix-eval-runner-flags
    ...mix-check-flags
]

# Profile a file or expression using OTP 27+ `tprof` (calls, time, or memory).
export extern "mix profile.tprof" [
    file?: path  # Script `.exs` file to profile
    --type: string@[call_count call_time call_memory]  # Metric measured by tprof
    --matching: string  # Only profile Module.function/arity matching this pattern
    --calls: int  # Filter out functions with call count below this threshold
    --time: int  # Filter out functions with time below this threshold
    --memory: int  # Filter out functions allocating fewer words than this threshold
    --sort: string@[calls time memory per_call]  # Column to sort profile results by
    --report: string@[process total]  # Group report per process or across all processes
    --[no-]set-on-spawn  # Profile newly spawned processes as well
    --[no-]warmup  # Run a warmup pass before profiling
    --[no-]halt  # Halt the VM after profiling finishes
    ...mix-eval-runner-flags
    ...mix-check-flags
]

# --- mix release & test ---------------------------------------------------------------------------

# Assemble a self-contained OTP release.
export extern "mix release" [
    name?: string  # Release configuration name from mix.exs
    --force(-f)  # Skip confirmation prompts
    --overwrite  # Overwrite existing release version directory
    --quiet  # Suppress informational release assembly output
    --path: directory  # Output directory for the assembled release
    --version: string  # Override release version string
    ...mix-check-flags
]

# Generate sample files (`rel/env.sh.eex`, `rel/vm.args.eex`) for releases.
export extern "mix release.init" [
    --force(-f)  # Overwrite existing template files without prompting
    --quiet  # Suppress creation log messages
]

# Run a project's ExUnit tests.
export extern "mix test" [
    ...paths: mix-test-target  # Test files, directories, or `file:line` targets
    --trace  # Run tests synchronously with detailed per-test reporting
    --max-cases: int  # Maximum test modules running asynchronously in parallel
    --max-failures: int  # Stop evaluating the suite after this many failures
    --max-requires: int  # Maximum test files required in parallel
    --cover  # Run code coverage instrumentation
    --export-coverage: string  # Export `.coverdata` under this name for `mix test.coverage`
    --force  # Force recompilation before running tests
    --all-warnings  # Print compilation warnings from unchanged files too
    --warnings-as-errors  # Fail the test run if compilation emits warnings
    --[no-]color  # Enable or disable ANSI color in ExUnit output
    --[no-]start  # Start applications after compilation
    --include*: string@mix-test-tags  # Include tests matching `tag` or `tag:value`
    --exclude*: string@mix-test-tags  # Exclude tests matching `tag` or `tag:value`
    --only*: string@mix-test-tags  # Run only tests matching `tag` or `tag:value`
    --name-pattern(-n): string  # Run only tests whose full name matches this regular expression
    --breakpoints(-b)  # Set IEx breakpoints on matching test runs
    --seed: int  # Randomization seed (`0` disables randomization)
    --timeout: int  # Per-test timeout in milliseconds
    (
        --failed  # Rerun only tests that failed in the previous run
        | --stale  # Run only tests whose referenced source files changed
    )?
    --raise  # Raise an exception instead of setting exit status on suite failure
    --listen-on-stdin  # Rerun tests whenever newline is received on stdin
    --formatter*: string  # Custom ExUnit formatter module name
    --slowest: int  # Print timing summary for the N slowest tests
    --slowest-modules: int  # Print timing summary for the N slowest test modules
    --partitions: int  # Total test partitions (used with `MIX_TEST_PARTITION`)
    --preload-modules  # Preload all application modules before running tests
    --profile-require: string@[time]  # Profile the time spent requiring test files
    --exit-status: int  # Alternate exit code used when tests fail (default: 2)
    --repeat-until-failure: int  # Repeat the test suite up to N times until a failure occurs
    --dry-run  # Resolve filters and print matching test count without executing tests
    ...mix-check-flags
]

# Build an aggregated coverage report from exported `.coverdata` runs.
export extern "mix test.coverage" []

# --- mix xref -------------------------------------------------------------------------------------

# Print cross-reference information between modules and files.
export extern "mix xref" [
    ...mix-xref-flags
]

# Print the file dependency graph, cycles, or compile-connected stats.
export extern "mix xref graph" [
    ...mix-xref-flags
]

# Trace all compile and runtime dependencies compiled by a single file.
export extern "mix xref trace" [
    file: path  # Elixir source file to trace
    ...mix-xref-flags
]

# List all call sites of a given `Module`, `Module.fun`, or `Module.fun/arity`.
export extern "mix xref callers" [
    callee: string  # Target `Module`, `Module.function`, or `Module.function/arity`
    ...mix-xref-flags
]

# --- mix hex --------------------------------------------------------------------------------------

# Display Hex package or account metadata.
export extern "mix hex.info" [
    package?: string  # Hex package name
    version?: string  # Optional package version
]

# Search packages on Hex.pm.
export extern "mix hex.search" [
    package: string  # Search query string
    --organization: string  # Hex organization to search
]

# List outdated Hex dependencies in `mix.lock`.
export extern "mix hex.outdated" [
    app?: string@mix-deps  # Check a single dependency
    --all  # Show all dependencies, including up-to-date ones
    --pre  # Include pre-releases when checking for newer versions
    --within-requirements  # Exit non-zero only if an update fits current version requirements
    --sort: string@[status]  # Sort outdated table by update status
]

# Check locked Hex dependencies for retired security advisories.
export extern "mix hex.audit" []

# Publish a package or documentation to Hex.pm.
export extern "mix hex.publish" [
    target?: string@[package docs]  # Publish package + docs, or only package / only docs
    --yes  # Publish without interactive confirmation prompts
    --dry-run  # Validate tarball and metadata without uploading
    --replace  # Overwrite a package published within the grace window
    --revert: string  # Revert the given published version
    --organization: string  # Publish under this Hex organization
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
