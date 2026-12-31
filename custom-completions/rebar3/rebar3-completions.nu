# Completions for rebar3, the official Erlang/OTP build, test, and release tool.
#
# Modeled directly from rebar3/apps/rebar/src/rebar3.erl, rebar_relx.erl, and every
# rebar_prv_*.erl provider. Pure-Nushell workspace providers parse rebar.config,
# rebar.lock, relx.config, and OTP application directories without spawning rebar3.

const REBAR3_BUILTIN_PROFILES = {
    default: "Base project profile"
    test: "Test compilation and test-runner profile"
    prod: "Production release and optimization profile"
    dev: "Local development profile"
    docs: "EDoc and documentation build profile"
    native: "Native compilation profile"
    global: "User-wide global configuration profile"
}

const REBAR3_SHELLS = {
    bash: "Generate Bash completion script"
    zsh: "Generate Zsh completion script"
}

const REBAR3_CT_FORCE_STOP = {
    true: "Force-stop Common Test run after timeout"
    false: "Wait for current test suite on timeout"
    skip_rest: "Force-stop and mark remaining test cases skipped"
}

const REBAR3_CT_PRIV_DIR = {
    auto_per_run: "Create one shared priv_dir per Common Test run"
    auto_per_tc: "Create a fresh priv_dir per test case automatically"
    manual_per_tc: "Let test cases create priv_dir manually"
}

const REBAR3_CT_READABLE = {
    true: "Show test names and print logs on failure only"
    compact: "Compact single-line progress output"
    false: "Show raw Common Test console output"
}

const REBAR3_CT_LOGOPTS = {
    no_nl: "Omit trailing newline from Common Test log entries"
    no_src: "Omit HTML source code listings from Common Test logs"
}

const REBAR3_MANIFEST_FORMATS = {
    json: "JSON build manifest (default on OTP 27+)"
    erlang: "Erlang term text format"
    eetf: "Erlang External Term Binary Format"
}

const REBAR3_TEMPLATES = {
    app: "Stateful OTP application with supervision tree"
    lib: "Stateless OTP library application"
    release: "OTP release umbrella project with relx"
    umbrella: "Alias for OTP release umbrella project"
    escript: "Standalone executable Erlang escript project"
    plugin: "Custom rebar3 provider plugin skeleton"
    cmake: "C/C++ NIF or port driver CMake skeleton"
    help: "Show available templates or variables for a template"
}

const REBAR3_HELP_TOPICS = {
    alias: "List configured command aliases"
    as: "Run tasks under one or more profiles"
    bare: "Internal bare compilation namespace"
    clean: "Remove compiled BEAM files from applications"
    compile: "Compile .app.src and .erl project files"
    completion: "Generate shell completion file"
    cover: "Perform code coverage analysis"
    ct: "Run Common Test suites"
    deps: "List project dependencies and lock status"
    dialyzer: "Build PLT and run Dialyzer success typing analysis"
    do: "Run multiple tasks sequentially"
    edoc: "Generate documentation using EDoc"
    escriptize: "Build a standalone escript executable archive"
    eunit: "Run EUnit unit tests"
    experimental: "Experimental rebar3 tasks (manifest, vendor)"
    get-deps: "Fetch project dependencies"
    help: "Display task list or help for a task"
    local: "Manage unpacked local rebar3 installation"
    lock: "Lock resolved dependencies into rebar.lock"
    new: "Create a new Erlang project from a template"
    path: "Print build directory paths for current profile"
    pkgs: "Query Hex package versions and metadata"
    plugins: "List or upgrade local and global rebar3 plugins"
    release: "Assemble an OTP release with relx"
    relup: "Generate OTP release upgrade (relup) instructions"
    report: "Generate an environment diagnostic report for bug filing"
    shell: "Start an interactive Erlang shell with apps in path"
    tar: "Build a tarball archive of the assembled OTP release"
    tree: "Print the project dependency tree"
    unlock: "Unlock specific or all dependencies in rebar.lock"
    update: "Update Hex package registry index"
    upgrade: "Upgrade top-level project dependencies"
    vendor: "Vendor dependencies into top-level umbrella apps"
    version: "Print rebar3 and Erlang/OTP versions"
    xref: "Run Xref cross-reference analysis"
}

const REBAR3_NAMESPACE_TASKS = {
    compile: "Bare compilation task (bare namespace)"
    install: "Extract libs from rebar3 escript (local namespace)"
    list: "List local and global plugins (plugins namespace)"
    manifest: "Emit compiler build manifest (experimental namespace)"
    upgrade: "Upgrade local rebar3 or plugins (local/plugins namespace)"
    vendor: "Vendor dependencies into apps (experimental namespace)"
}

# Extract top-level tuple keys inside a named list entry `{Key, [ ... ]}` of rebar.config.
def rebar3-parse-config-section [section: string]: nothing -> list<string> {
    if not ("rebar.config" | path exists) { return [] }
    let raw = (
        open --raw rebar.config
        | lines
        | each {|l| $l | str replace --regex r#'%.*$'# '' }
        | str join "\n"
    )
    let pat = $'\{\s*($section)\s*,\s*\['
    let parts = ($raw | split row --regex $pat)
    if ($parts | length) < 2 { return [] }
    $parts
    | skip 1
    | each {|chunk|
        mut depth = 1
        mut out = []
        mut cur = ""
        mut capturing = false
        for ch in ($chunk | split chars) {
            if $depth <= 0 { break }
            if $ch in ["[" "{"] {
                if $depth == 1 and $ch == "{" {
                    $cur = ""
                    $capturing = true
                } else if $depth == 2 and $capturing {
                    $out = ($out | append $cur)
                    $capturing = false
                }
                $depth = $depth + 1
            } else if $ch in ["]" "}"] {
                if $depth == 2 and $capturing {
                    $out = ($out | append $cur)
                    $capturing = false
                }
                $depth = $depth - 1
            } else if $depth == 2 and $capturing {
                $cur = ($cur + $ch)
            }
        }
        $out
        | each {|entry|
            $entry
            | parse --regex r#'^\s*'?([a-zA-Z0-9_-]+)'?\s*,'#
            | get -o capture0.0
        }
        | compact
    }
    | flatten
    | uniq
}

# Built-in rebar3 profiles merged with custom `{profiles, [...]}` from rebar.config.
@refresh --watch [rebar.config]
def rebar3-profiles []: nothing -> table<value: string, description: string> {
    let builtin = (
        $REBAR3_BUILTIN_PROFILES
        | transpose value description
    )
    let custom = try {
        rebar3-parse-config-section "profiles"
        | where {|p| $p not-in ($builtin | get value) }
        | each {|p| {value: $p, description: "Profile from rebar.config"} }
    } catch { [] }
    $builtin ++ $custom
}

# Locked dependencies parsed directly from rebar.lock.
@refresh --watch [rebar.lock]
def rebar3-locked-deps []: nothing -> table<value: string, description: string> {
    try {
        if not ("rebar.lock" | path exists) { return [] }
        open --raw rebar.lock
        | parse --regex '\{<<"(?<value>[^"]+)">>,\s*\{(?<scm>[a-z_]+)'
        | uniq-by value
        | each {|d| {value: $d.value, description: $"Locked ($d.scm) dependency"} }
    } catch { [] }
}

# Project OTP applications discovered from src/*.app.src, apps/*, and lib/*.
@refresh --watch [src apps lib]
def rebar3-project-apps []: nothing -> table<value: string, description: string> {
    try {
        let app_srcs = (
            (glob "src/*.app.src*") ++ (glob "apps/*/src/*.app.src*") ++ (glob "lib/*/src/*.app.src*")
            | each {|p|
                let base = ($p | path basename | str replace --regex r#'\.app\.src(\.script)?$'# '')
                {value: $base, description: "Project OTP application"}
            }
        )
        let app_dirs = (
            (glob "apps/*") ++ (glob "lib/*")
            | where {|p| ($p | path type) == "dir" }
            | each {|p| {value: ($p | path basename), description: "Umbrella OTP application"} }
        )
        ($app_srcs ++ $app_dirs) | uniq-by value
    } catch { [] }
}

# All workspace OTP applications and locked dependencies.
@refresh --watch [rebar.lock src apps lib]
def rebar3-apps []: nothing -> table<value: string, description: string> {
    let proj = (rebar3-project-apps)
    let deps = (rebar3-locked-deps | where {|d| $d.value not-in ($proj | get value) })
    $proj ++ $deps
}

# Erlang modules in src/, test/, apps/, and lib/.
@refresh --watch [src test apps lib]
def rebar3-modules []: nothing -> table<value: string, description: string> {
    try {
        (glob "src/**/*.erl") ++ (glob "test/**/*.erl") ++ (glob "apps/**/*.erl") ++ (glob "lib/**/*.erl")
        | each {|p| {value: ($p | path parse | get stem), description: "Erlang module"} }
        | uniq-by value
    } catch { [] }
}

# Common Test *_SUITE modules in test/, apps/, and lib/.
@refresh --watch [test apps lib]
def rebar3-ct-suites []: nothing -> table<value: string, description: string> {
    try {
        (glob "test/**/*_SUITE.erl") ++ (glob "apps/**/test/**/*_SUITE.erl") ++ (glob "lib/**/test/**/*_SUITE.erl")
        | each {|p| {value: ($p | path parse | get stem), description: "Common Test suite"} }
        | uniq-by value
    } catch { [] }
}

# Configured plugins from `{plugins, [...]}` and `{project_plugins, [...]}` in rebar.config.
@refresh --watch [rebar.config]
def rebar3-plugins []: nothing -> table<value: string, description: string> {
    try {
        if not ("rebar.config" | path exists) { return [] }
        let tuple_plugins = (
            (rebar3-parse-config-section "plugins") ++ (rebar3-parse-config-section "project_plugins")
        )
        let bare_plugins = (
            open --raw rebar.config
            | parse --regex '\{\s*(?:project_)?plugins\s*,\s*\[(?<body>[^\]]*)\]'
            | get body
            | each {|b| $b | split row "," | each {|tok| $tok | str trim | parse --regex '^(?<name>[a-z][a-zA-Z0-9_]*)$' | get -o name.0 } | compact }
            | flatten
        )
        ($tuple_plugins ++ $bare_plugins)
        | uniq
        | each {|p| {value: $p, description: "Configured rebar3 plugin"} }
    } catch { [] }
}

# Configured relx release names from rebar.config and relx.config.
@refresh --watch [rebar.config relx.config]
def rebar3-releases []: nothing -> table<value: string, description: string> {
    try {
        ["rebar.config" "relx.config"]
        | where {|f| $f | path exists }
        | each {|f|
            open --raw $f
            | parse --regex r#'\{\s*release\s*,\s*\{\s*'?([a-zA-Z0-9_-]+)'?\s*,'# | rename value
            | each {|r| {value: $r.value, description: $"Configured release in ($f)"} }
        }
        | flatten
        | uniq-by value
    } catch { [] }
}

# Shared relx release assembly options used by release, relup, and tar.
type rebar3-relx-flags = (
    --relname(-n): string@rebar3-releases | string                          # Specify release name to build
    --relvsn(-v): string                                                    # Specify version for the release
    --upfrom(-u): string                                                    # Previous release version to upgrade from (relup)
    --output-dir(-o): directory                                             # Output directory for the assembled release
    --help(-h)                                                              # Print relx command usage
    --lib-dir(-l)*: directory                                               # Additional directory to search for OTP apps
    --dev-mode(-d)?: bool                                                   # Symlink apps and config into release instead of copy
    --include-erts(-i): bool | directory                                    # Bundle ERTS (true, false, or ERTS root directory)
    --override(-a)*: [app: string@rebar3-apps | string ":" dir: directory]   # Override app directory (<appname>:<directory>)
    --config(-c): path                                                      # Path to relx configuration file
    --overlay_vars: path                                                    # Path to file containing overlay template vars
    --vm_args: path                                                         # Path to vm.args file for the release
    --sys_config: path                                                      # Path to sys.config file for the release
    --system_libs: bool | directory                                         # Bundle Erlang system libs (bool or directory)
    --version                                                               # Print relx version
    --root(-r): directory                                                   # Project root directory
    --relnames(-m): list<string@rebar3-releases | string>                   # Comma-separated subset of releases to build
)

# Erlang/OTP build, dependency, testing, and release tool.
@global [--offline]
export extern rebar3 [
    --help(-h)                                                              # Print rebar3 help message
    --version(-v)                                                           # Show rebar3 and Erlang/OTP version information
    --offline                                                               # Run without network access (sets REBAR_OFFLINE=1)
]

# List configured command aliases from rebar.config.
export extern "rebar3 alias" [
]

# Run one or more tasks under comma-separated profiles.
export extern "rebar3 as" [
    profiles: list<string@rebar3-profiles | string>                         # Comma-separated profiles to apply
    ...task: string@(argv-of rebar3)                                        # Delegated rebar3 task and arguments to run
]

# Internal bare compilation namespace used by external build integrations.
export extern "rebar3 bare" [
]

# Compile an application directly in bare mode with explicit ebin paths.
export extern "rebar3 bare compile" [
    --paths(-p): string                                                     # Wildcard paths of ebin directories to prepend
    --separator(-s): string                                                 # Separator used to split --paths (default: space)
    --outdir(-o): directory                                                 # Output directory for build artifacts
]

# Remove compiled BEAM files from project applications.
export extern "rebar3 clean" [
    --all(-a)                                                               # Clean all applications including dependencies
    --apps: list<string@rebar3-apps | string>                               # Comma-separated list of apps or deps to clean
    --profile(-p)*: list<string@rebar3-profiles | string>                   # Clean under the specified profile(s)
]

# Compile application .app.src and .erl source files.
export extern "rebar3 compile" [
    --deps_only(-d)                                                         # Only compile dependencies; skip project apps
]

# Generate shell completion file for bash or zsh.
export extern "rebar3 completion" [
    --aliases(-a): list<string>                                             # Comma-separated shell aliases triggering completion
    --file(-f): path                                                        # Output file path (relative to _build/ by default)
    --shell(-s): string@$REBAR3_SHELLS                                      # Target shell type (bash or zsh)
]

# Perform code coverage analysis across accumulated coverdata.
export extern "rebar3 cover" [
    --reset(-r)?: bool                                                      # Reset all accumulated coverdata
    --verbose(-v)?: bool                                                    # Print coverage analysis summary table
    --min_coverage(-m): int                                                 # Mandate minimum coverage percentage (0..100)
    --precision(-p): int                                                    # Coverage percentage decimal precision (0..3)
]

# Run Common Test suites.
@at-most-one [--name --sname]
export extern "rebar3 ct" [
    --dir: list<directory>                                                  # Comma-separated directories containing test suites
    --suite: list<string@rebar3-ct-suites | path>                           # Comma-separated Common Test suites to run
    --group: string                                                         # Test groups or group path expressions to run
    --case: list<string>                                                    # Comma-separated test case functions to run
    --label: string                                                         # Test run label recorded in logs
    --config: list<path>                                                    # Comma-separated Common Test config files
    --spec: list<path>                                                      # Comma-separated Common Test .spec files
    --join_specs?: bool                                                     # Merge all test specifications into one run
    --allow_user_terms?: bool                                               # Allow custom user terms in CT config files
    --logdir: directory                                                     # Output folder for Common Test HTML logs
    --logopts: list<string@$REBAR3_CT_LOGOPTS | string>                     # Comma-separated Common Test logging options
    --verbosity: int                                                        # Common Test numeric verbosity level
    --cover(-c)?: bool                                                      # Generate code coverage data during run
    --cover_export_name: string                                             # Base name of the .coverdata file to write
    --repeat: int                                                           # Number of times to repeat test run
    --duration: string                                                      # Maximum runtime duration (format: HHMMSS)
    --until: string                                                         # Run tests until timestamp (YYMoMoDD[HHMMSS])
    --force_stop: string@$REBAR3_CT_FORCE_STOP                              # Force-stop behavior when duration/until expires
    --basic_html?: bool                                                     # Generate simplified basic HTML log output
    --stylesheet: path                                                      # Custom CSS stylesheet for HTML test reports
    --decrypt_key: string                                                   # Key string for decrypting encrypted CT configs
    --decrypt_file: path                                                    # File containing key for decrypting CT configs
    --abort_if_missing_suites?: bool                                        # Abort test run when specified suites are missing
    --multiply_timetraps: int                                               # Integer factor to multiply timetrap timeouts
    --scale_timetraps?: bool                                                # Automatically scale timetraps with cover/debug
    --create_priv_dir: string@$REBAR3_CT_PRIV_DIR                           # Strategy for creating per-run/per-case priv_dir
    --include: list<directory>                                              # Comma-separated additional include directories
    --readable: string@$REBAR3_CT_READABLE                                  # Format console output via cth_readable
    --verbose(-v)?: bool                                                    # Stream full Common Test output to console
    --name: string                                                          # Assign long distributed node name for CT runner
    --sname: string                                                         # Assign short distributed node name for CT runner
    --setcookie: string                                                     # Set distributed node cookie for CT runner
    --sys_config: list<path>                                                # Comma-separated OTP application sys.config files
    --compile_only?: bool                                                   # Compile with test profile without running suites
    --retry?: bool                                                          # Re-run previously failing tests from retry.spec
    --fail_fast?: bool                                                      # Abort Common Test run on first failing test case
]

# List dependencies and indicate lock mismatches.
export extern "rebar3 deps" [
]

# Build PLT and run Dialyzer success typing analysis.
export extern "rebar3 dialyzer" [
    --update-plt(-u)?: bool                                                 # Enable updating the Dialyzer PLT (default: true)
    --succ-typings(-s)?: bool                                               # Enable success typing analysis (default: true)
    --base-plt-location: directory                                          # Directory of base OTP PLT (~/.cache/rebar3)
    --plt-location: directory                                               # Directory of project PLT file
    --plt-prefix: string                                                    # Filename prefix for project PLT (default: rebar3)
    --app(-a): string@rebar3-project-apps | string                          # Analyze only a single project application
    --base-plt-prefix: string                                               # Filename prefix for base PLT (default: rebar3)
    --statistics?: bool                                                     # Print Dialyzer phase execution timing statistics
    --incremental(-i)?: bool                                                # Enable OTP 26+ incremental Dialyzer mode
]

# Run multiple rebar3 tasks sequentially (comma-separated).
@options-first
export extern "rebar3 do" [
    ...tasks: string@$REBAR3_HELP_TOPICS | string                           # Tasks and their arguments, a comma after each task's last word
]

# Generate application documentation using EDoc.
export extern "rebar3 edoc" [
]

# Build a self-contained escript executable containing BEAM files.
export extern "rebar3 escriptize" [
    --main-app(-a): string@rebar3-apps | string                             # Application name to build the escript for
]

# Run EUnit unit tests.
@at-most-one [--name --sname]
export extern "rebar3 eunit" [
    --app: list<string@rebar3-apps | string>                                # Comma-separated application test suites to run
    --application: list<string@rebar3-apps | string>                        # Alias for --app (comma-separated applications)
    --cover(-c)?: bool                                                      # Generate code coverage data during run
    --cover_export_name: string                                             # Base name of the .coverdata file to write
    --profile(-p)?: bool                                                    # Profile test execution and print slowest tests
    --dir(-d): list<directory>                                              # Comma-separated directories to load tests from
    --file(-f): list<path>                                                  # Comma-separated BEAM or source files to test
    --module(-m): list<string@rebar3-modules | string>                      # Comma-separated module names to run EUnit on
    --test(-t): string                                                      # Comma-separated tests (Module:Func1+Func2)
    --suite(-s): list<string@rebar3-modules | string>                       # Alias for --module (comma-separated modules)
    --generator(-g): string                                                 # Comma-separated EUnit generators (Mod:Gen1+Gen2)
    --verbose(-v)?: bool                                                    # Enable verbose EUnit test reporting
    --name: string                                                          # Assign long distributed node name for EUnit
    --sname: string                                                         # Assign short distributed node name for EUnit
    --sys_config: list<path>                                                # Comma-separated OTP application sys.config files
    --setcookie: string                                                     # Set distributed node cookie for EUnit
]

# Experimental rebar3 commands (manifest, vendor).
export extern "rebar3 experimental" [
]

# Emit a compiler and dependency build manifest for IDE/LSP tooling.
export extern "rebar3 experimental manifest" [
    --format(-f): string@$REBAR3_MANIFEST_FORMATS                           # Output serialization format (json, erlang, eetf)
    --to(-t): path                                                          # Write manifest to file instead of stdout
]

# Vendor dependencies into top-level umbrella applications.
export extern "rebar3 experimental vendor" [
]

# Fetch project dependencies.
export extern "rebar3 get-deps" [
]

# Display a list of tasks or detailed help for a task or namespace.
export extern "rebar3 help" [
    topic?: string@$REBAR3_HELP_TOPICS | string                             # Task name or namespace to show help for
    task?: string@$REBAR3_NAMESPACE_TASKS | string                          # Task inside the given namespace
]

# Manage local unpacked rebar3 installation (~/.cache/rebar3).
export extern "rebar3 local" [
]

# Extract libs from current rebar3 escript along with a local runner script.
export extern "rebar3 local install" [
]

# Download latest rebar3 escript and extract locally.
export extern "rebar3 local upgrade" [
]

# Lock resolved project dependencies into rebar.lock.
export extern "rebar3 lock" [
]

# Create a new Erlang project from a built-in or custom template.
export extern "rebar3 new" [
    --force(-f)                                                             # Overwrite existing files when rendering template
    template?: string@$REBAR3_TEMPLATES | string                            # Template name
    ...vars: [key: string "=" val: text] | string                           # Project name or template key=value variables
]

# Print build directory paths in the current profile.
export extern "rebar3 path" [
    --app*: list<string@rebar3-apps | string>                               # Comma-separated applications to return paths for
    --base?: bool                                                           # Print base build directory of current profile
    --bin?: bool                                                            # Print bin directory of current profile
    --ebin?: bool                                                           # Print ebin paths of current profile applications
    --lib?: bool                                                            # Print lib directory of current profile
    --priv?: bool                                                           # Print priv paths of current profile applications
    --separator(-s): string                                                 # Separator character used to join returned paths
    --src?: bool                                                            # Print src paths of current profile applications
    --rel?: bool                                                            # Print rel directory of current profile
]

# Query Hex package versions, checksums, and repository information.
export extern "rebar3 pkgs" [
    package: string@rebar3-locked-deps | string                             # Hex package name to fetch information for
]

# Manage local and global rebar3 plugins.
export extern "rebar3 plugins" [
]

# List local and global plugins configured for this project.
export extern "rebar3 plugins list" [
]

# Upgrade a specific rebar3 plugin or all local plugins.
export extern "rebar3 plugins upgrade" [
    (
        --all(-a)                                                           # Upgrade all configured local plugins
        | plugin: string@rebar3-plugins | string                            # Specific configured plugin name to upgrade
    )
]

# Assemble an OTP release of the project using relx.
export extern "rebar3 release" [
    --all?: bool                                                            # Build all releases configured in relx
    ...rebar3-relx-flags
]

# Generate relup upgrade instructions between built OTP releases.
export extern "rebar3 relup" [
    ...rebar3-relx-flags
]

# Generate an environment and version report for bug filing.
export extern "rebar3 report" [
    task?: string                                                           # Failing command string to include in report
]

# Start an interactive Erlang shell with project apps and deps in code path.
@at-most-one [--name --sname]
export extern "rebar3 shell" [
    --config: path                                                          # Path to OTP sys.config file to load
    --name: string                                                          # Assign long distributed node name
    --sname: string                                                         # Assign short distributed node name
    --setcookie: string                                                     # Set distributed node cookie
    --script: path                                                          # Escript file to run before starting apps
    --apps: list<string@rebar3-apps | string>                               # Comma-separated apps to boot before shell prompt
    --relname(-r): string@rebar3-releases | string                          # Release template name for shell session
    --relvsn(-v): string                                                    # Release version for shell session
    --start-clean?: bool                                                    # Boot shell without starting configured apps
    --env-file: path                                                        # File of OS KEY=VAL environment vars to export
    --user_drv_args: string                                                 # Arguments passed to shell:start_interactive/1
    --eval*: string                                                         # Erlang expressions to evaluate before prompt
]

# Build a compressed tar archive of the project's OTP release.
export extern "rebar3 tar" [
    --all?: bool                                                            # Archive all releases configured in relx
    ...rebar3-relx-flags
]

# Print the project dependency tree.
export extern "rebar3 tree" [
    --verbose(-v)                                                           # Include git/hg repository URLs and branch/ref
]

# Unlock dependencies in rebar.lock.
export extern "rebar3 unlock" [
    --all(-a)                                                               # Unlock all dependencies and delete rebar.lock
    packages?: list<string@rebar3-locked-deps | string>                     # Comma-separated locked packages to unlock
]

# Update Hex package index cache.
export extern "rebar3 update" [
]

# Upgrade top-level project dependencies.
export extern "rebar3 upgrade" [
    --all(-a)                                                               # Upgrade all top-level dependencies
    packages?: list<string@rebar3-locked-deps | string>                     # Comma-separated dependencies to upgrade
]

# Vendor dependencies into top-level umbrella applications.
export extern "rebar3 vendor" [
]

# Print version for rebar3 and current Erlang/OTP runtime.
export extern "rebar3 version" [
]

# Run Xref cross-reference analysis on compiled applications.
export extern "rebar3 xref" [
]
