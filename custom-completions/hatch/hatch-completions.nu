# Completions for hatch, the modern Python project, environment, and packaging manager, in the completion language.
# Load with `use hatch-completions.nu *`.

const HATCH_BUILD_TARGETS = {
    sdist: "Source distribution archive (.tar.gz)"
    wheel: "Built wheel distribution (.whl)"
    app: "Standalone PyApp executable binary"
    binary: "Standalone binary executable"
    custom: "Custom Hatchling build target"
}

const HATCH_VERSION_BUMPS = {
    major: "Increment major version (1.2.3 -> 2.0.0)"
    minor: "Increment minor version (1.2.3 -> 1.3.0)"
    patch: "Increment patch/micro version (1.2.3 -> 1.2.4)"
    micro: "Alias for `patch` (1.2.3 -> 1.2.4)"
    alpha: "Increment or start alpha pre-release (`1.2.3a0`)"
    a: "Short alias for `alpha`"
    beta: "Increment or start beta pre-release (`1.2.3b0`)"
    b: "Short alias for `beta`"
    rc: "Increment or start release candidate (`1.2.3rc0`)"
    c: "Short alias for `rc`"
    pre: "Alias for `rc` release candidate"
    preview: "Alias for `rc` release candidate"
    post: "Increment or start post-release (`1.2.3.post0`)"
    rev: "Alias for `post` release"
    r: "Short alias for `post` release"
    dev: "Increment or start developmental release (`1.2.3.dev0`)"
    release: "Strip pre/dev/post segments to finalize release"
}

const HATCH_METADATA_FIELDS = {
    name: "Normalized project distribution name"
    version: "Resolved project version string"
    description: "One-line project summary"
    readme: "Rendered project README content"
    requires-python: "Supported Python version specifier"
    license: "Project license expression or text"
    authors: "Project author entries"
    maintainers: "Project maintainer entries"
    keywords: "Project search keywords"
    classifiers: "PyPI Trove classifiers"
    urls: "Project URLs map"
    dependencies: "Direct runtime PEP 508 dependencies"
    optional-dependencies: "Optional feature/extra dependency tables"
    scripts: "Console script entry points"
    gui-scripts: "GUI script entry points"
    entry-points: "Plugin entry-point groups"
}

const HATCH_PUBLISH_REPOS = {
    main: "Official PyPI upload endpoint (upload.pypi.org)"
    test: "TestPyPI upload endpoint (test.pypi.org)"
}

const HATCH_PYTHON_DISTRIBUTIONS = {
    all: "All compatible managed Python distributions"
    "3.8": "CPython 3.8 standalone distribution"
    "3.9": "CPython 3.9 standalone distribution"
    "3.10": "CPython 3.10 standalone distribution"
    "3.11": "CPython 3.11 standalone distribution"
    "3.12": "CPython 3.12 standalone distribution"
    "3.13": "CPython 3.13 standalone distribution"
    "3.14": "CPython 3.14 standalone distribution"
    pypy2.7: "PyPy 2.7 distribution"
    pypy3.9: "PyPy 3.9 distribution"
    pypy3.10: "PyPy 3.10 distribution"
    pypy3.11: "PyPy 3.11 distribution"
}

const HATCH_CONFIG_KEYS = {
    mode: "Project discovery mode (`aware`, `local`, or `project`)"
    project: "Default active project name when `mode` is `project` or `aware`"
    "dirs.data": "Directory where Hatch stores persistent environments and state"
    "dirs.cache": "Directory where Hatch stores downloaded caches"
    "dirs.python": "Directory (`isolated` or path) where managed Pythons are stored"
    "dirs.env.virtual": "Custom directory mapping for `virtual` environments"
    "shell.name": "Preferred shell name for `hatch shell`"
    "shell.path": "Preferred shell executable path for `hatch shell`"
    "terminal.styles.info": "Rich style string for informational messages"
    "terminal.styles.success": "Rich style string for success messages"
    "terminal.styles.error": "Rich style string for error messages"
    "terminal.styles.warning": "Rich style string for warning messages"
    "terminal.styles.waiting": "Rich style string for status spinners"
    "terminal.styles.spinner": "Rich spinner animation name"
    "template.name": "Author name populated by `hatch new`"
    "template.email": "Author email populated by `hatch new`"
    "template.licenses.headers": "Whether `hatch new` inserts license headers"
    "template.licenses.default": "Default SPDX license identifier for `hatch new`"
    "template.plugins.default.tests": "Generate `tests/` package in `hatch new`"
    "template.plugins.default.ci": "Generate GitHub Actions CI workflow in `hatch new`"
    "template.plugins.default.src-layout": "Use `src/<pkg>` layout in `hatch new`"
    "publish.index.repo": "Default repository (`main`, `test`, or URL) for `hatch publish`"
    "publish.index.user": "Default username for `hatch publish`"
    "publish.index.auth": "Default API token or password for `hatch publish`"
}

# Nearest ancestor directory containing any of `files`, or null
def hatch-find-root []: nothing -> any {
    mut dir = ($env.PWD | path expand)
    loop {
        for f in [hatch.toml .hatch.toml pyproject.toml] {
            if ($dir | path join $f | path exists) { return $dir }
        }
        let parent = ($dir | path dirname)
        if $parent == $dir { return null }
        $dir = $parent
    }
}

# Merged Hatch configuration record from `hatch.toml`, `.hatch.toml`, and `pyproject.toml` (`[tool.hatch]`)
def hatch-project-data []: nothing -> record<hatch: record, pyproject: record> {
    let root = (hatch-find-root)
    if $root == null { return {hatch: {}, pyproject: {}} }
    let pyproject = if ($root | path join pyproject.toml | path exists) {
        try { open ($root | path join pyproject.toml) } catch { {} }
    } else {
        {}
    }
    let hatch_file = [hatch.toml .hatch.toml]
    | each {|f| $root | path join $f }
    | where ($it | path exists)
    | get -o 0
    let hatch_toml = if $hatch_file != null {
        try { open $hatch_file } catch { {} }
    } else {
        {}
    }
    let tool_hatch = ($pyproject | get -o tool.hatch | default {})
    {
        hatch: ($tool_hatch | merge deep $hatch_toml)
        pyproject: $pyproject
    }
}

# Configured Hatch environments from `pyproject.toml` (`[tool.hatch.envs.*]`) and `hatch.toml` (`[envs.*]`)
@refresh --watch [pyproject.toml hatch.toml .hatch.toml]
def hatch-envs []: nothing -> table<name: string, description: string> {
    let data = (hatch-project-data)
    let raw_envs = ($data.hatch | get -o envs | default {})
    let rows = (
        $raw_envs
        | transpose name cfg
        | each {|row|
            let env_type = ($row.cfg | get -o type | default "virtual")
            let desc = ($row.cfg | get -o description | default "")
            let label = if ($desc | is-not-empty) {
                $"($env_type) · ($desc)"
            } else {
                $"($env_type) environment"
            }
            {name: $row.name, description: $label}
        }
    )
    let base = if ("default" in ($rows | get -o name | default [])) {
        $rows
    } else {
        [{name: "default", description: "Default project environment"}] ++ $rows
    }
    $base | uniq-by name
}

# Environment scripts defined in `pyproject.toml` or `hatch.toml` (`scripts` tables)
@refresh --watch [pyproject.toml hatch.toml .hatch.toml]
def hatch-scripts [-e: string]: nothing -> table<name: string, description: string> {
    let data = (hatch-project-data)
    let envs = ($data.hatch | get -o envs | default {})
    let target_env = ($e | default ($env.HATCH_ENV? | default "default"))
    let selected = ($envs | get -o $target_env | default ($envs | get -o default | default {}))
    let direct = (
        $selected
        | get -o scripts
        | default {}
        | transpose name cmd
        | where not ($it.name | str starts-with "_")
        | each {|s|
            let summary = if (($s.cmd | describe) =~ '^list') {
                $s.cmd | str join "; "
            } else {
                $s.cmd | into string
            }
            {name: $s.name, description: $"($target_env) script · ($summary)"}
        }
    )
    let prefixed = (
        $envs
        | transpose ename ecfg
        | each {|e|
            $e.ecfg
            | get -o scripts
            | default {}
            | transpose sname cmd
            | where not ($it.sname | str starts-with "_")
            | each {|s|
                {name: $"($e.ename):($s.sname)", description: $"script in ($e.ename)"}
            }
        }
        | flatten
    )
    ($direct ++ $prefixed) | uniq-by name
}

# Optional dependency features (`[project.optional-dependencies]`) from `pyproject.toml`
@refresh --watch [pyproject.toml]
def hatch-features []: nothing -> table<name: string, description: string> {
    let data = (hatch-project-data)
    $data.pyproject
    | get -o project.optional-dependencies
    | default {}
    | transpose name deps
    | each {|row|
        {name: $row.name, description: ($row.deps | first 4 | str join ", ")}
    }
}

# Configured projects from Hatch's user `config.toml`
@refresh 15sec
def hatch-projects [--config: path]: nothing -> table<name: string, description: string> {
    let cfg_path = if ($config | is-not-empty) {
        $config | path expand
    } else if ($env.HATCH_CONFIG? | default "" | is-not-empty) {
        $env.HATCH_CONFIG | path expand
    } else {
        let xdg = ($env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join ".config") | path expand)
        $xdg | path join "hatch/config.toml"
    }
    if not ($cfg_path | path exists) { return [] }
    try {
        open $cfg_path
        | get -o projects
        | default {}
        | transpose name entry
        | each {|p|
            let loc = if (($p.entry | describe) == string) {
                $p.entry
            } else {
                $p.entry | get -o location | default "configured project"
            }
            {name: $p.name, description: $loc}
        }
    } catch { [] }
}

# Open environment name: offers `pyproject.toml`/`hatch.toml` environments and accepts matrix-expanded names
type hatch-env-name = string@hatch-envs.name | string

# Open build target (`sdist`, `wheel`, `app`, `binary`, or `target:version`)
type hatch-build-target = string@$HATCH_BUILD_TARGETS | string

# Publisher `-o KEY=VALUE` option pair
type hatch-publisher-option = [key: string "=" value: text]

# Open managed Python distribution identifier
type hatch-python-dist = string@$HATCH_PYTHON_DISTRIBUTIONS | string

# Script name, `env:script` specifier, Python script file, or external command
type hatch-run-command = string@hatch-scripts.name | path | string

# Shared lockfile generation options (`hatch lock`, `hatch dep lock`, `hatch env lock`)
type hatch-lock-flags = (
    --upgrade(-U)                                      # Upgrade all locked packages to their newest compatible versions
    --upgrade-package(-P)*: string                     # Upgrade specific package(s) while keeping other pins intact
    (
        --export: path                                 # Export the generated lockfile to a custom file path
        | --export-all: directory                      # Export lockfiles for all environments into `<directory>`
    )?
    --check                                            # Verify that the existing lockfile is up to date without writing
)

# Shared dependency scope filter (`--project-only` vs `--env-only`)
type hatch-dep-scope-flags = (
    (
        --project-only(-p)                             # Include only project dependencies, excluding environment ones
        | --env-only(-e)                               # Include only environment dependencies, excluding project ones
    )?
)

# Modern, extensible Python project, environment, and packaging manager
@global
export extern hatch [
    --env(-e): hatch-env-name                          # Name of the Hatch environment to use (`HATCH_ENV`)
    --project(-p): string@hatch-projects.name | string  # Name of the configured project to work on (`HATCH_PROJECT`)
    --verbose(-v)*                                     # Increase output verbosity (repeatable)
    --quiet(-q)*                                       # Decrease output verbosity (repeatable)
    --[no-]color                                       # Enable or disable colored terminal output
    --[no-]interactive                                 # Enable or disable prompts and progress spinners
    --data-dir: directory                              # Custom directory used to persist environments and data
    --cache-dir: directory                             # Custom directory used to cache downloads
    --config: path                                     # Custom Hatch `config.toml` file path
    --help(-h)                                         # Show help message
]

# Display Hatch version or help
export extern hatch [
    (
        --version                                      # Show Hatch version and exit
        | --help(-h)                                   # Show help message
    )
]

# Build project distributions (`sdist`, `wheel`, or custom targets)
@at-most-one [--hooks-only --no-hooks]
export extern "hatch build" [
    --target(-t)*: hatch-build-target                  # Build target(s) overriding project defaults (e.g. `sdist`, `wheel`)
    --all(-a)                                          # Build workspace root and all workspace members
    --hooks-only                                       # Execute build hooks without building distribution archives
    --no-hooks                                         # Disable all build hooks
    --ext                                              # Execute only binary extension wheel build hooks (`--hooks-only -t wheel`)
    --clean(-c)                                        # Remove existing build artifacts before building
    --clean-hooks-after                                # Remove build hook artifacts after each target build
    location?: directory                               # Output directory for built artifacts (default: `dist`)
]

# Check source code for lint, formatting, and static type issues
export extern "hatch check" [
    --fix                                              # Automatically fix lint and formatting issues where possible
]

# Perform static code analysis (using Ruff by default)
export extern "hatch check code" [
    --fix                                              # Automatically fix lint violations rather than only reporting
    --sync                                             # Synchronize default Ruff configuration with current Hatch version
    --preview                                          # Enable preview lint rules
    ...args: path | string                             # Files, directories, or extra arguments passed to the linter
]

# Verify code formatting (using Ruff by default)
export extern "hatch check fmt" [
    --fix                                              # Apply formatting fixes rather than only checking
    --sync                                             # Synchronize default formatter configuration with current Hatch version
    --preview                                          # Enable preview formatting rules
    ...args: path | string                             # Files, directories, or extra arguments passed to the formatter
]

# Type-check source code (using Pyrefly by default)
export extern "hatch check types" [
    --summarize(-s)                                    # Include type error summary statistics
    --cover                                            # Generate a type annotation coverage report
    ...args: path | string                             # Files, directories, or extra arguments passed to the type checker
]

# Remove build artifacts
@at-most-one [--hooks-only --no-hooks]
export extern "hatch clean" [
    --target(-t)*: hatch-build-target                  # Target(s) whose build artifacts should be removed
    --hooks-only                                       # Only remove artifacts generated by build hooks
    --no-hooks                                         # Ignore artifacts generated by build hooks
    --ext                                              # Only remove compiled binary extension build hook artifacts
    location?: directory                               # Build artifact directory to clean (default: `dist`)
]

# Manage Hatch's user configuration file
export extern "hatch config" []

# Open the Hatch configuration directory in the system file manager
export extern "hatch config explore" []

# Print the filesystem path of Hatch's active configuration file
export extern "hatch config find" []

# Restore Hatch's configuration file to default settings
export extern "hatch config restore" []

# Assign a value to a dotted key in Hatch's configuration file
export extern "hatch config set" [
    key: string@$HATCH_CONFIG_KEYS | string            # Dotted configuration key (e.g. `mode`, `dirs.env.virtual`)
    value?: string                                     # Value to assign (prompts interactively when omitted)
]

# Display the contents of Hatch's configuration file
export extern "hatch config show" [
    --all(-a)                                          # Include secret publishing fields without scrubbing
]

# Update Hatch's configuration file with any newly introduced default fields
export extern "hatch config update" []

# Manage and inspect environment dependencies
export extern "hatch dep" []

# Output a deterministic hash digest of currently defined dependencies
export extern "hatch dep hash" [
    ...hatch-dep-scope-flags
]

# Generate a PEP 751 `pylock.toml` lockfile for the active environment
export extern "hatch dep lock" [
    ...hatch-lock-flags
]

# Sync the active locked environment from its lockfile
export extern "hatch dep sync" []

# Display dependencies in requirements, table, or source-mapping format
export extern "hatch dep show" []

# Enumerate dependencies as normalized PEP 508 requirement lines
export extern "hatch dep show requirements" [
    ...hatch-dep-scope-flags
    --feature(-f)*: string@hatch-features.name | string  # Show dependencies of specific optional feature(s)
    --all                                              # Include dependencies from all optional features
]

# Enumerate dependencies in a rich multi-column table
export extern "hatch dep show table" [
    ...hatch-dep-scope-flags
    --lines(-l)                                        # Draw separator lines between table rows
    --ascii                                            # Render table borders using plain ASCII characters
]

# Show configured dependency source redirections for the active environment
export extern "hatch dep show sources" [
    --lines(-l)                                        # Draw separator lines between table rows
    --ascii                                            # Render table borders using plain ASCII characters
]

# Manage project environments
export extern "hatch env" []

# Create a project environment or environment matrix
export extern "hatch env create" [
    env_name?: hatch-env-name                          # Environment or matrix name to create (default: `default`)
]

# Print the storage location of a project environment
export extern "hatch env find" [
    env_name?: hatch-env-name                          # Environment or matrix name to locate (default: `default`)
]

# Generate lockfiles for one or all locked environments
export extern "hatch env lock" [
    ...hatch-lock-flags
    env_name?: hatch-env-name                          # Optional environment or matrix name to lock
]

# Remove all environments belonging to the project
export extern "hatch env prune" []

# Remove a project environment or environment matrix
export extern "hatch env remove" [
    env_name?: hatch-env-name                          # Environment or matrix name to remove (default: `default`)
]

# Run commands across one or more project environments
@options-first
export extern "hatch env run" [
    --env(-e)*: hatch-env-name                         # Target environment(s) or matrix name(s)
    --include(-i)*: string                             # Matrix variable inclusion filter (`var=val1,val2`)
    --exclude(-x)*: string                             # Matrix variable exclusion filter (`var=val1,val2`)
    --filter(-f): string                               # JSON mapping used to select environments
    --force-continue                                   # Continue running across environments on error and exit with first failure
    --ignore-compat                                    # Skip incompatible environments instead of aborting
    command: hatch-run-command                         # Script or executable command to run
    ...args: string                                    # Arguments passed to the command
]

# Display standalone and matrix environments defined by the project
export extern "hatch env show" [
    --ascii                                            # Render table borders using plain ASCII characters
    --json                                             # Output resolved environment definitions as JSON
    --internal(-i)                                     # Show Hatch's internal environments (`hatch-test`, `hatch-static-analysis`, etc.)
    ...envs: hatch-env-name                            # Optional subset of environments or matrices to show
]

# Format and lint source code using Hatch's static analysis environment
export extern "hatch fmt" [
    --check                                            # Check for lint/formatting issues without modifying files
    (
        --linter(-l)                                   # Run only the linter
        | --formatter(-f)                              # Run only the code formatter
    )?
    --sync                                             # Synchronize default Ruff config file with current Hatch version
    --preview                                          # Enable preview lint and formatting rules
    ...args: path | string                             # Files, directories, or extra Ruff arguments
]

# Generate a PEP 751 `pylock.toml` lockfile for the active environment
export extern "hatch lock" [
    ...hatch-lock-flags
]

# Create a new Python project or initialize Hatch in an existing directory
@example "Create a new Hatch project" "hatch new <project_name>"
@example "Initialize Hatch for an existing project" "hatch new --init"
export extern "hatch new" [
    --interactive(-i)                                  # Interactively prompt for project metadata details
    --cli                                              # Scaffold a command-line interface entry point
    --init                                             # Initialize `pyproject.toml` in an existing project directory
    name?: string                                      # Project distribution name
    location?: directory                               # Target directory in which to create or initialize the project
]

# View project metadata and information
export extern "hatch project" []

# Display resolved PEP 621 project metadata as JSON or a single field
export extern "hatch project metadata" [
    field?: string@$HATCH_METADATA_FIELDS | string     # Optional metadata field name (e.g. `version`, `readme`, `dependencies`)
]

# Publish build artifacts to PyPI or another package index
export extern "hatch publish" [
    --repo(-r): string@$HATCH_PUBLISH_REPOS | string   # Repository alias (`main`, `test`) or upload URL
    --user(-u): string                                 # Username for repository authentication (`__token__` for API tokens)
    --auth(-a): string                                 # Password or API token for authentication
    --ca-cert: path                                    # Path to PEM CA certificate bundle
    --client-cert: path                                # Path to client certificate PEM file
    --client-key: path                                 # Path to client certificate private key file
    --no-prompt(-n)                                    # Fail instead of prompting for missing credentials
    --initialize-auth                                  # Save first-time credentials even when no artifacts are published
    --publisher(-p): string                            # Publisher plugin name (default: `index`)
    --option(-o)*: hatch-publisher-option              # `KEY=VALUE` option passed to non-`index` publisher plugins
    --yes(-y)                                          # Confirm publishing without interactive prompt when plugin is disabled
    ...artifacts: path                                 # Wheel/sdist files or directories to publish (default: `dist/*`)
]

# Manage standalone Python installations
export extern "hatch python" []

# Print the filesystem path to an installed Hatch-managed Python binary
export extern "hatch python find" [
    --parent(-p)                                       # Print the parent directory containing the Python binary
    --dir(-d): directory                               # Custom directory where Python distributions reside
    name: hatch-python-dist                            # Installed Python distribution name (e.g. `3.12`, `pypy3.10`)
]

# Install one or more standalone Python distributions
export extern "hatch python install" [
    --private                                          # Do not add installed Python binary directories to user `PATH`
    --update(-u)                                       # Update distributions that are already installed
    --dir(-d): directory                               # Custom installation directory overriding Hatch config
    ...names: hatch-python-dist                        # Python distribution names to install (or `all`)
]

# Remove one or more installed standalone Python distributions
export extern "hatch python remove" [
    --dir(-d): directory                               # Custom directory where Python distributions reside
    ...names: hatch-python-dist                        # Installed Python distribution names to remove (or `all`)
]

# Show installed and available standalone Python distributions
export extern "hatch python show" [
    --ascii                                            # Render table borders using plain ASCII characters
    --dir(-d): directory                               # Custom directory where Python distributions reside
]

# Update installed standalone Python distributions to newer releases
export extern "hatch python update" [
    --dir(-d): directory                               # Custom directory where Python distributions reside
    ...names: hatch-python-dist                        # Installed Python distribution names to update (or `all`)
]

# Run a script, PEP 723 Python file, or command inside a project environment
@options-first
export extern "hatch run" [
    command: hatch-run-command                         # `[env:]script`, `.py` script, or command to execute
    ...args: string                                    # Arguments passed directly to the executed command
]

# Manage the Hatch installation itself
export extern "hatch self" []

# Generate a pre-populated GitHub bug report URL with environment diagnostics
export extern "hatch self report" [
    --no-open(-n)                                      # Print the issue URL instead of opening a web browser
]

# Restore a standalone binary Hatch installation
@options-first
export extern "hatch self restore" [
    ...args: string                                    # Arguments forwarded to the PyApp self-restore handler
]

# Update a standalone binary Hatch installation to the latest release
@options-first
export extern "hatch self update" [
    ...args: string                                    # Arguments forwarded to the PyApp self-update handler
]

# Enter an interactive subshell inside a project environment
export extern "hatch shell" [
    --name: string                                     # Override shell type name (e.g. `nu`, `zsh`, `bash`)
    --path: path                                       # Override shell executable path
    env_name?: hatch-env-name                          # Environment to activate (default: `default`)
]

# Show active project name, root location, and config file path
export extern "hatch status" []

# Run tests using the `hatch-test` environment matrix
@at-most-one [--all --include]
@at-most-one [--all --exclude]
@requires [--retry-delay] [--retries]
export extern "hatch test" [
    --randomize(-r)                                    # Randomize test execution order via `pytest-randomly`
    --parallel(-p)                                     # Execute tests in parallel across logical CPU cores
    --retries: int                                     # Number of times to retry failed tests
    --retry-delay: float                               # Seconds to wait between test retries (requires `--retries`)
    --cover(-c)                                        # Measure test code coverage
    --cover-quiet                                      # Measure coverage without printing the terminal report
    --cover-xml                                        # Generate an XML coverage report after running tests
    --cover-xml-output: path                           # Custom output file path for the XML coverage report
    --all(-a)                                          # Run tests across all environments in the `hatch-test` matrix
    --python: string                                   # Comma-separated Python versions to test (`-i py=...`)
    -py: string                                        # Short alias for `--python` (`-py 3.12`)
    --include(-i)*: string                             # Matrix variable inclusion filter (`var=val1,val2`)
    --exclude(-x)*: string                             # Matrix variable exclusion filter (`var=val1,val2`)
    --show(-s)                                         # Display resolved configuration of the `hatch-test` matrix
    ...args: path | string                             # Test file paths or extra arguments forwarded to pytest
]

# View or bump the project's version
export extern "hatch version" [
    --force(-f)                                        # Allow setting an explicit version that downgrades the current one
    desired_version?: string@$HATCH_VERSION_BUMPS | string  # Version bump segment or version string
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
