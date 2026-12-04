# Completions for uv, written in the completion language.
#
# Flags and subcommands follow uv 0.12's own completion script. Python versions come from
# `uv python list`, installed tools from `uv tool list`, and the project's extras, dependency
# groups, dependencies, workspace members and scripts from its pyproject.toml and uv.lock (found
# from the directory --project or --directory names, else the working directory, walking up).
# `uv run` completes the project's scripts, the environment's entry points and Python files, or
# hands the line to any other command; `uvx` and `uv tool run` hand theirs to the tool.
#
#   use uv-completions.nu *

# ------------------ data ------------------

const uv_python_preferences = [
    [value description];
    [only-managed "Only use uv-managed Python installations"]
    [managed "Prefer uv-managed Python installations"]
    [system "Prefer system Python installations"]
    [only-system "Only use system Python installations"]
]

const uv_colors = [
    [value description];
    [auto "Color when the output is a terminal"]
    [always "Always color"]
    [never "Never color"]
]

const uv_index_strategies = [
    [value description];
    [first-index "Use the first index that has the package"]
    [unsafe-first-match "Search every index, preferring the first compatible version found"]
    [unsafe-best-match "Search every index, preferring the best version found"]
]

const uv_keyring_providers = [
    [value description];
    [disabled "Don't use keyring"]
    [subprocess "Use the `keyring` command"]
]

const uv_resolutions = [
    [value description];
    [highest "The highest compatible version of every package"]
    [lowest "The lowest compatible version of every package"]
    [lowest-direct "The lowest version of direct dependencies, the highest of the others"]
]

const uv_prereleases = [
    [value description];
    [disallow "Never allow pre-releases"]
    [allow "Allow every pre-release"]
    [if-necessary "Allow pre-releases when nothing else satisfies a requirement"]
    [explicit "Allow pre-releases of packages that ask for one"]
    [if-necessary-or-explicit "Allow pre-releases when necessary or asked for"]
]

const uv_fork_strategies = [
    [value description];
    [fewest "Use as few versions of each package as possible"]
    [requires-python "Use the newest version for each supported Python version"]
]

const uv_link_modes = [
    [value description];
    [clone "Copy-on-write clones"]
    [copy "Copy the files"]
    [hardlink "Hard links"]
    [symlink "Symbolic links"]
]

const uv_build_backends = [
    [value description];
    [uv "uv_build"]
    [hatch "Hatchling"]
    [flit "Flit"]
    [pdm "PDM"]
    [poetry "Poetry"]
    [setuptools "Setuptools"]
    [maturin "Maturin (Rust extensions)"]
    [scikit "scikit-build-core (C/C++ extensions)"]
]

const uv_bumps = [
    [value description];
    [major "Increase the major version (1.2.3 => 2.0.0)"]
    [minor "Increase the minor version (1.2.3 => 1.3.0)"]
    [patch "Increase the patch version (1.2.3 => 1.2.4)"]
    [stable "Move from a pre-release to a stable version (1.2.3b4 => 1.2.3)"]
    [alpha "Increase the alpha version (1.2.3a4 => 1.2.3a5)"]
    [beta "Increase the beta version (1.2.3b4 => 1.2.3b5)"]
    [rc "Increase the release candidate (1.2.3rc4 => 1.2.3rc5)"]
    [post "Increase the post-release version (1.2.3.post5 => 1.2.3.post6)"]
    [dev "Increase the development version (1.2.3a4.dev6 => 1.2.3.dev7)"]
]

const uv_annotation_styles = [
    [value description];
    [line "One `# via` comment per line"]
    [split "Each source on its own line"]
]

const uv_shells = [bash elvish fish nushell powershell zsh]

const uv_python_versions = ["3.8" "3.9" "3.10" "3.11" "3.12" "3.13" "3.14" "3.15"]

const uv_python_platforms = [
    windows linux macos
    x86_64-pc-windows-msvc aarch64-pc-windows-msvc i686-pc-windows-msvc
    x86_64-unknown-linux-gnu aarch64-unknown-linux-gnu aarch64-unknown-linux-musl x86_64-unknown-linux-musl
    riscv64-unknown-linux aarch64-apple-darwin x86_64-apple-darwin
    x86_64-manylinux2014 x86_64-manylinux_2_17 x86_64-manylinux_2_28 x86_64-manylinux_2_31
    x86_64-manylinux_2_32 x86_64-manylinux_2_33 x86_64-manylinux_2_34 x86_64-manylinux_2_35
    x86_64-manylinux_2_36 x86_64-manylinux_2_37 x86_64-manylinux_2_38 x86_64-manylinux_2_39
    x86_64-manylinux_2_40 aarch64-manylinux2014 aarch64-manylinux_2_17 aarch64-manylinux_2_28
    aarch64-manylinux_2_31 aarch64-manylinux_2_32 aarch64-manylinux_2_33 aarch64-manylinux_2_34
    aarch64-manylinux_2_35 aarch64-manylinux_2_36 aarch64-manylinux_2_37 aarch64-manylinux_2_38
    aarch64-manylinux_2_39 aarch64-manylinux_2_40 aarch64-linux-android x86_64-linux-android
    wasm32-pyodide2024 wasm32-pyodide2025 arm64-apple-ios arm64-apple-ios-simulator
    x86_64-apple-ios-simulator
]

const uv_torch_backends = [
    auto cpu xpu
    cu132 cu130 cu129 cu128 cu126 cu125 cu124 cu123 cu122 cu121 cu120 cu118 cu117 cu116 cu115 cu114
    cu113 cu112 cu111 cu110 cu102 cu101 cu100 cu92 cu91 cu90 cu80
    rocm7.2 rocm7.1 rocm7.0 rocm6.4 rocm6.3 rocm6.2.4 rocm6.2 rocm6.1 rocm6.0 rocm5.7 rocm5.6 rocm5.5
    rocm5.4.2 rocm5.4 rocm5.3 rocm5.2 rocm5.1.1 rocm4.2 rocm4.1 rocm4.0.1
]

const uv_commands = [
    [value description];
    [auth "Manage authentication"]
    [run "Run a command or script"]
    [init "Create a new project"]
    [add "Add dependencies to the project"]
    [remove "Remove dependencies from the project"]
    [version "Read or update the project's version"]
    [sync "Update the project's environment"]
    [lock "Update the project's lockfile"]
    [upgrade "Upgrade the project's dependencies"]
    [export "Export the project's lockfile to an alternate format"]
    [tree "Display the project's dependency tree"]
    [format "Format Python code in the project"]
    [check "Check the project for problems"]
    [audit "Audit the project's dependencies"]
    [tool "Run and install commands provided by Python packages"]
    [python "Manage Python versions and installations"]
    [pip "Manage Python packages with a pip-compatible interface"]
    [venv "Create a virtual environment"]
    [build "Build Python packages into source distributions and wheels"]
    [publish "Upload distributions to an index"]
    [workspace "Manage workspaces"]
    [cache "Manage uv's cache"]
    [self "Manage the uv executable"]
    [generate-shell-completion "Generate shell completion"]
    [help "Display documentation for a command"]
]

# Lines uv prints for `args`, or none when it fails, so completion never shows its errors.
def --wrapped uv-output [...args: string]: nothing -> string {
    try {
        let result = ^uv ...$args | complete
        if $result.exit_code == 0 { $result.stdout } else { '' }
    } catch { '' }
}

# The directory to look for the project from: --project, else --directory, else here.
def uv-start [project?: path, directory?: path]: nothing -> path {
    $project | default $directory | default $env.PWD | path expand
}

# The nearest directory from `start` upwards that holds `file`, or nothing.
def uv-find-up [start: path, file: string]: nothing -> any {
    mut dir = $start
    loop {
        if ($dir | path join $file | path exists) { return $dir }
        let parent = $dir | path dirname
        if $parent == $dir { return null }
        $dir = $parent
    }
}

# The project's pyproject.toml as a record (empty when there is none).
def uv-pyproject [project?: path, directory?: path]: nothing -> record {
    let root = uv-find-up (uv-start $project $directory) pyproject.toml
    if $root == null { return {} }
    try { open ($root | path join pyproject.toml) } catch { {} }
}

# The workspace's uv.lock as a record (empty when there is none).
def uv-lockfile [project?: path, directory?: path]: nothing -> record {
    let root = uv-find-up (uv-start $project $directory) uv.lock
    if $root == null { return {} }
    try { open --raw ($root | path join uv.lock) | from toml } catch { {} }
}

# A requirement's package name: `ruff>=0.5; python_version>'3.8'` is `ruff`.
def requirement-name []: string -> string {
    str trim | parse --regex '^(?<name>[A-Za-z0-9][A-Za-z0-9._-]*)' | get 0?.name? | default ''
}

# The Python installations uv knows about, installed and downloadable: each version as people
# request it (`3.13`, `3.13.1`, `3.13t`, `pypy@3.10`), with where it is installed.
@refresh 30sec
def uv-pythons []: nothing -> table<value: string, description: string> {
    let found = try { uv-output python list --output-format json | from json } catch { [] }
    let rows = $found | each {|p|
        let suffix = if ($p.variant? | default default) == freethreaded { 't' } else { '' }
        let impl = $p.implementation? | default cpython
        let version = $'($p.version)($suffix)'
        let minor = $'($p.version_parts.major).($p.version_parts.minor)($suffix)'
        let where = if $p.path? != null { $p.path } else { 'available for download' }
        if $impl == cpython {
            [{value: $minor, description: $'CPython ($minor), latest'} {value: $version, description: $where}]
        } else {
            [{value: $'($impl)@($version)', description: $where}]
        }
    }
    $rows | flatten | uniq-by value
}

# The Python versions uv has installed itself.
@refresh 30sec
def uv-managed-pythons []: nothing -> table<value: string, description: string> {
    try {
        uv-output python list --only-installed --python-preference only-managed --output-format json
        | from json
        | each {|p| {value: $p.version, description: $p.key} }
        | uniq-by value
    } catch { [] }
}

# The tools installed with `uv tool install`, with their versions.
@refresh 30sec
def uv-tools []: nothing -> table<value: string, description: string> {
    uv-output tool list
    | lines
    | where $it !~ '^\s*-' and $it !~ '^\s*$'
    | parse '{value} {description}'
}

# The project's extras (`project.optional-dependencies`).
@refresh --watch [pyproject.toml]
def uv-extras [--project: path, --directory: path]: nothing -> table<value: string, description: string> {
    uv-pyproject $project $directory
    | get -o project.optional-dependencies
    | default {}
    | items {|name, deps| {value: $name, description: ($deps | each { requirement-name } | str join ', ')} }
}

# The project's dependency groups (`dependency-groups`, and `dev` for `tool.uv.dev-dependencies`).
@refresh --watch [pyproject.toml]
def uv-groups [--project: path, --directory: path]: nothing -> table<value: string, description: string> {
    let pyproject = uv-pyproject $project $directory
    let groups = $pyproject | get -o dependency-groups | default {} | items {|name, deps|
        {value: $name, description: ($deps | where ($it | describe) == string | each { requirement-name } | str join ', ')}
    }
    let legacy = $pyproject | get -o tool.uv.dev-dependencies | default []
    if ($legacy | is-empty) or dev in $groups.value { $groups } else {
        $groups | append {value: dev, description: ($legacy | each { requirement-name } | str join ', ')}
    }
}

# Groups to add to: the existing ones, else `dev`.
@refresh --watch [pyproject.toml]
def uv-new-groups [--project: path, --directory: path]: nothing -> table<value: string, description: string> {
    let groups = uv-groups --project $project --directory $directory
    if ($groups | is-empty) { [{value: dev, description: 'New development group'}] } else { $groups }
}

# The project's direct dependencies, with the dependency `group` or `optional` extra each is in
# (empty for `project.dependencies`), so `--group dev` and `--optional cli` narrow them.
@refresh --watch [pyproject.toml]
def uv-dependencies [--project: path, --directory: path]: nothing -> table<value: string, group: string, optional: string, description: string> {
    let pyproject = uv-pyproject $project $directory
    let groups = $pyproject | get -o dependency-groups | default {}
    let row = {|spec, group, optional| {value: ($spec | requirement-name), group: $group, optional: $optional, description: $spec} }
    let main = $pyproject | get -o project.dependencies | default [] | each {|s| do $row $s '' '' }
    let extras = $pyproject | get -o project.optional-dependencies | default {} | items {|extra, deps|
        $deps | each {|s| do $row $s '' $extra }
    } | flatten
    let grouped = $groups | items {|group, deps|
        $deps | where ($it | describe) == string | each {|s| do $row $s $group '' }
    } | flatten
    let legacy = $pyproject | get -o tool.uv.dev-dependencies | default [] | each {|s| do $row $s dev '' }
    $main ++ $extras ++ $grouped ++ $legacy
}

# Every package in uv.lock, with its version and where it comes from.
@refresh --watch [uv.lock]
def uv-locked [--project: path, --directory: path]: nothing -> table<value: string, description: string> {
    uv-lockfile $project $directory
    | get -o package
    | default []
    | each {|p|
        let source = $p.source? | default {} | columns | get 0? | default ''
        {value: $p.name, description: ([$p.version? $source] | compact | where $it != '' | str join ' ')}
    }
}

# The workspace's members (from uv.lock, else the project's own name).
@refresh --watch [uv.lock pyproject.toml]
def uv-members [--project: path, --directory: path]: nothing -> table<value: string, description: string> {
    let members = uv-lockfile $project $directory | get -o manifest.members | default []
    if ($members | is-not-empty) {
        $members | each {|m| {value: $m, description: 'workspace member'} }
    } else {
        uv-pyproject $project $directory | get -o project.name | compact | each {|m| {value: $m, description: 'project'} }
    }
}

# What `uv run` can run by name: the project's scripts, the entry points installed in its
# .venv, and the Python files here (or in --directory).
@refresh --watch [pyproject.toml .venv/bin]
def uv-run-targets [--project: path, --directory: path]: nothing -> table<value: string, description: string> {
    let pyproject = uv-pyproject $project $directory
    let scripts = ['scripts' 'gui-scripts'] | each {|kind|
        $pyproject | get -o project | default {} | get -o $kind | default {} | items {|name, target| {value: $name, description: $target} }
    } | flatten
    let root = uv-find-up (uv-start $project $directory) pyproject.toml | default (uv-start $project $directory)
    let bin = $root | path join .venv bin
    let entries = try {
        ls $bin
        | where type in [file symlink]
        | get name
        | path basename
        | where $it !~ '^(activate|deactivate|python[0-9.]*(-config)?$)' and $it !~ '\.(ps1|bat|csh|fish|nu)$'
        | where $it not-in $scripts.value
        | each {|name| {value: $name, description: 'in .venv'} }
    } catch { [] }
    let files = try {
        ls ($directory | default $env.PWD | path expand | path join '*.py' | into glob)
        | get name
        | path basename
        | each {|name| {value: $name, description: 'Python script'} }
    } catch { [] }
    $scripts ++ $entries ++ $files
}

# The packages installed in the environment `uv pip` acts on.
@refresh 10sec
def uv-pip-packages [--python: string]: nothing -> table<value: string, description: string> {
    let target = if $python != null { [--python $python] } else { [] }
    try {
        uv-output pip list --format json ...$target | from json | each {|p| {value: $p.name, description: $p.version} }
    } catch { [] }
}

# ------------------ uv ------------------

# An extremely fast Python package and project manager.
export extern uv [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
]

# Print help or the version.
export extern uv [
    (
        --help(-h)       # Display the concise help for this command
        | --version(-V)  # Display the uv version
    )
]

# Manage authentication.
export extern "uv auth" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Log in to a service.
export extern "uv auth login" [
    --username(-u): string@none                         # The username to use for the service
    --password: string@none                             # The password to use for the service
    --token(-t): string@none                            # The token to use for the service
    --keyring-provider: string@$uv_keyring_providers    # The keyring provider to use for storage of credentials
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    service: string@none                                # The domain or URL of the service to log into
]

# Log out of a service.
export extern "uv auth logout" [
    --username(-u): string@none                         # The username to logout
    --keyring-provider: string@$uv_keyring_providers    # The keyring provider to use for storage of credentials
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    service: string@none                                # The domain or URL of the service to logout from
]

# Show the credentials of a service.
export extern "uv auth token" [
    --username(-u): string@none                         # The username to lookup
    --keyring-provider: string@$uv_keyring_providers    # The keyring provider to use for reading credentials
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    service: string@none                                # The domain or URL of the service to lookup
]

# Show the path to the uv credentials directory.
export extern "uv auth dir" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    service?: string@none                               # The domain or URL of the service to lookup
]

# Act as a credential helper for external tools.
export extern "uv auth helper" [
    --protocol: string@[bazel]                          # The credential helper protocol to use
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Look up credentials for a request.
export extern "uv auth helper get" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Run a project script, an entry point of the environment or a Python file.
@at-most-one [--dev --only-dev]
@at-most-one [--extra --all-extras]
@at-most-one [--group --only-group --all-groups]
@at-most-one [--offline --refresh]
@at-most-one [--dev --group]
export extern "uv run" [
    --extra: string@uv-extras                             # Include optional dependencies from the specified extra name
    --[no-]all-extras                                     # Include all optional dependencies
    --no-extra: string@uv-extras                          # Leave out this extra when `--all-extras` is given
    --[no-]dev                                            # Include the development dependency group
    --only-dev                                            # Only include the development dependency group
    --group: string@uv-groups                             # Include dependencies from the specified dependency group
    --no-group: string@uv-groups                          # Disable the specified dependency group
    --no-default-groups                                   # Ignore the default dependency groups
    --only-group: string@uv-groups                        # Only include dependencies from the specified dependency group
    --all-groups                                          # Include dependencies from all dependency groups
    --module(-m)                                          # Run a Python module
    --[no-]editable                                       # Install every local dependency as editable
    --no-editable-package: string@uv-locked               # Install the specified editable packages as non-editable
    --inexact                                             # Do not remove extraneous packages present in the environment
    --exact                                               # Perform an exact sync, removing extraneous packages
    --env-file: path                                      # Load environment variables from a `.env` file
    --no-env-file                                         # Avoid reading environment variables from a `.env` file
    --with(-w): string@uv-locked                          # Run with the given packages installed
    --with-editable: path                                 # Run with the given packages installed in editable mode
    --with-requirements: path                             # Run with the packages listed in the given files
    --isolated                                            # Run the command in an isolated virtual environment
    --[no-]active                                         # Prefer the active virtual environment over the project's
    --no-sync                                             # Avoid syncing the virtual environment
    (
        --locked                                          # Assert that the `uv.lock` will remain unchanged
        | --frozen                                        # Run without updating the `uv.lock` file
    )?
    (
        --script(-s)                                      # Run the given path as a Python script
        | --project: directory                            # Discover a project in the given directory
    )?
    --gui-script                                          # Run the given path as a Python GUI script
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    (
        --package: string@uv-members                      # Run the command in a specific package in the workspace
        | --all-packages                                  # Run the command with all workspace members installed
    )?
    --no-project                                          # Avoid discovering the project or workspace
    --python(-p): string@uv-pythons                       # The Python interpreter to use for the run environment
    --show-resolution                                     # Show resolver and installer output
    --max-recursion-depth: int                            # Number of times that `uv run` will allow recursive invocations
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be installed
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    target: string@uv-run-targets                         # Script, entry point or Python file to run
    ...target_arguments: string                           # Arguments for it
]

# Run any command in the project environment.
@at-most-one [--dev --only-dev]
@at-most-one [--extra --all-extras]
@at-most-one [--group --only-group --all-groups]
@at-most-one [--offline --refresh]
@at-most-one [--dev --group]
export extern "uv run" [
    --extra: string@uv-extras                             # Include optional dependencies from the specified extra name
    --[no-]all-extras                                     # Include all optional dependencies
    --no-extra: string@uv-extras                          # Leave out this extra when `--all-extras` is given
    --[no-]dev                                            # Include the development dependency group
    --only-dev                                            # Only include the development dependency group
    --group: string@uv-groups                             # Include dependencies from the specified dependency group
    --no-group: string@uv-groups                          # Disable the specified dependency group
    --no-default-groups                                   # Ignore the default dependency groups
    --only-group: string@uv-groups                        # Only include dependencies from the specified dependency group
    --all-groups                                          # Include dependencies from all dependency groups
    --module(-m)                                          # Run a Python module
    --[no-]editable                                       # Install every local dependency as editable
    --no-editable-package: string@uv-locked               # Install the specified editable packages as non-editable
    --inexact                                             # Do not remove extraneous packages present in the environment
    --exact                                               # Perform an exact sync, removing extraneous packages
    --env-file: path                                      # Load environment variables from a `.env` file
    --no-env-file                                         # Avoid reading environment variables from a `.env` file
    --with(-w): string@uv-locked                          # Run with the given packages installed
    --with-editable: path                                 # Run with the given packages installed in editable mode
    --with-requirements: path                             # Run with the packages listed in the given files
    --isolated                                            # Run the command in an isolated virtual environment
    --[no-]active                                         # Prefer the active virtual environment over the project's
    --no-sync                                             # Avoid syncing the virtual environment
    (
        --locked                                          # Assert that the `uv.lock` will remain unchanged
        | --frozen                                        # Run without updating the `uv.lock` file
    )?
    (
        --script(-s)                                      # Run the given path as a Python script
        | --project: directory                            # Discover a project in the given directory
    )?
    --gui-script                                          # Run the given path as a Python GUI script
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    (
        --package: string@uv-members                      # Run the command in a specific package in the workspace
        | --all-packages                                  # Run the command with all workspace members installed
    )?
    --no-project                                          # Avoid discovering the project or workspace
    --python(-p): string@uv-pythons                       # The Python interpreter to use for the run environment
    --show-resolution                                     # Show resolver and installer output
    --max-recursion-depth: int                            # Number of times that `uv run` will allow recursive invocations
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be installed
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    ...command: string@command                            # The command to run
]

# Create a new project.
@at-most-one [--script --project]
@at-most-one [--app --lib --script]
export extern "uv init" [
    --name: string@none                                 # The name of the project
    (
        --bare                                          # Only create a `pyproject.toml`
        | --vcs: string@[git none]                      # Initialize a version control system for the project
    )?
    --virtual                                           # Create a virtual project, rather than a package
    --[no-]package                                      # Set up the project to be built as a Python package
    --app                                               # Create a project for an application
    --lib                                               # Create a project for a library
    --script                                            # Create a script
    --description: string@none                          # Set the project description
    --no-description                                    # Disable the description for the project
    --build-backend: string@$uv_build_backends          # Initialize a build-backend of choice for the project
    --backend                                           # Invalid option name for build backend
    --no-readme                                         # Do not create a `README.md` file
    --author-from: string@[auto git none]               # Fill in the `authors` field in the `pyproject.toml`
    --[no-]pin-python                                   # Create a `.python-version` file for the project
    --no-workspace                                      # Avoid discovering a workspace and create a standalone project
    --python(-p): string@uv-pythons                     # The Python interpreter to use to determine the minimum supported Python version
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    path?: path                                         # The path to use for the project/script
]

# Add dependencies to the project.
@at-most-one [--workspace --package]
@at-most-one [--offline --refresh]
export extern "uv add" [
    --requirements(-r): path                              # Add the packages listed in the given files
    --constraints(-c): path                               # Constrain versions using the given requirements files
    --marker(-m): string@none                             # Apply this marker to all added packages
    (
        --dev                                             # Add the requirements to the development dependency group
        | --optional: string@uv-extras                    # Add the requirements to the package's optional dependencies for the specified extra
        | --group: string@uv-new-groups                   # Add the requirements to the specified dependency group
    )?
    --[no-]editable                                       # Add the requirements as editable
    --no-editable-package: string@uv-locked               # Don't add the specified requirements as editable
    --raw                                                 # Add a dependency as provided
    --bounds: string@[lower major minor exact]            # The kind of version specifier to use when adding dependencies
    --rev: string@none                                    # Commit to use when adding a dependency from Git
    --tag: string@none                                    # Tag to use when adding a dependency from Git
    --branch: string@none                                 # Branch to use when adding a dependency from Git
    --lfs                                                 # Whether to use Git LFS when adding a dependency from Git
    --extra: string@uv-extras                             # Extras to enable for the dependency
    --no-sync                                             # Avoid syncing the virtual environment
    (
        --locked                                          # Assert that the `uv.lock` will remain unchanged
        | --frozen                                        # Add dependencies without re-locking the project
    )?
    --[no-]active                                         # Prefer the active virtual environment over the project's
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --package: string@uv-members                          # Add the dependency to a specific package in the workspace
    (
        --script: path                                    # Add the dependency to the specified Python script, rather than to a project
        | --project: directory                            # Discover a project in the given directory
    )?
    --python(-p): string@uv-pythons                       # The Python interpreter to use for resolving and syncing
    --[no-]workspace                                      # Add the dependency as a workspace member
    --no-install-project                                  # Do not install the current project
    --only-install-project                                # Only install the current project
    --no-install-workspace                                # Do not install any workspace members, including the current project
    --only-install-workspace                              # Only install workspace members, including the current project
    --no-install-local                                    # Do not install local path dependencies
    --only-install-local                                  # Only install local path dependencies
    --no-install-package: string@uv-locked                # Do not install the given package(s)
    --only-install-package: string@uv-locked              # Only install the given package(s)
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    ...packages: string@none                              # The packages to add, as PEP 508 requirements (e.g., `ruff==0.5.0`)
]

# Remove dependencies from the project.
@at-most-one [--offline --refresh]
export extern "uv remove" [
    (
        --dev                                             # Remove the packages from the development dependency group
        | --optional: string@uv-extras                    # Remove the packages from the project's optional dependencies for the specified extra
        | --group: string@uv-groups                       # Remove the packages from the specified dependency group
    )?
    --no-sync                                             # Avoid syncing the virtual environment after re-locking the project
    --[no-]active                                         # Prefer the active virtual environment over the project's
    (
        --locked                                          # Assert that the `uv.lock` will remain unchanged
        | --frozen                                        # Remove dependencies without re-locking the project
    )?
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --package: string@uv-members                          # Remove the dependencies from a specific package in the workspace
    (
        --script: path                                    # Remove the dependency from the specified Python script, rather than from a project
        | --project: directory                            # Discover a project in the given directory
    )?
    --python(-p): string@uv-pythons                       # The Python interpreter to use for resolving and syncing
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    ...packages: string@uv-dependencies                   # The names of the dependencies to remove (e.g., `ruff`)
]

# Read or update the project's version.
@at-most-one [--offline --refresh]
export extern "uv version" [
    (
        --bump: string@$uv_bumps                          # Update the project version using the given semantics
        | --dry-run                                       # Don't write a new version to the `pyproject.toml`
    )?
    --short                                               # Only show the version
    --output-format: string@[text json]                   # The format of the output
    --no-sync                                             # Avoid syncing the virtual environment after re-locking the project
    --[no-]active                                         # Prefer the active virtual environment over the project's
    (
        --locked                                          # Assert that the `uv.lock` will remain unchanged
        | --frozen                                        # Update the version without re-locking the project
    )?
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --package: string@uv-members                          # Update the version of a specific package in the workspace
    --python(-p): string@uv-pythons                       # The Python interpreter to use for resolving and syncing
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    version?: string@none                                 # Set the project version to this value
]

# Update the project's environment.
@at-most-one [--dev --only-dev]
@at-most-one [--extra --all-extras]
@at-most-one [--group --only-group --all-groups]
@at-most-one [--offline --refresh]
@at-most-one [--dev --group]
export extern "uv sync" [
    --extra: string@uv-extras                             # Include optional dependencies from the specified extra name
    --output-format: string@[text json]                   # Select the output format
    --[no-]all-extras                                     # Include all optional dependencies
    --no-extra: string@uv-extras                          # Leave out this extra when `--all-extras` is given
    --[no-]dev                                            # Include the development dependency group
    --only-dev                                            # Only include the development dependency group
    --group: string@uv-groups                             # Include dependencies from the specified dependency group
    --no-group: string@uv-groups                          # Disable the specified dependency group
    --no-default-groups                                   # Ignore the default dependency groups
    --only-group: string@uv-groups                        # Only include dependencies from the specified dependency group
    --all-groups                                          # Include dependencies from all dependency groups
    --[no-]editable                                       # Install every local dependency as editable
    --no-editable-package: string@uv-locked               # Install the specified editable packages as non-editable
    --inexact                                             # Do not remove extraneous packages present in the environment
    --exact                                               # Perform an exact sync, removing extraneous packages
    --[no-]active                                         # Sync dependencies to the active virtual environment
    --no-install-project                                  # Do not install the current project
    --only-install-project                                # Only install the current project
    --no-install-workspace                                # Do not install any workspace members, including the root project
    --only-install-workspace                              # Only install workspace members, including the root project
    --no-install-local                                    # Do not install local path dependencies
    --only-install-local                                  # Only install local path dependencies
    --no-install-package: string@uv-locked                # Do not install the given package(s)
    --only-install-package: string@uv-locked              # Only install the given package(s)
    (
        --locked                                          # Assert that the `uv.lock` will remain unchanged
        | --frozen                                        # Sync without updating the `uv.lock` file
    )?
    --dry-run                                             # Perform a dry run, without writing the lockfile or modifying the project environment
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    (
        --package: string@uv-members                      # Sync for specific packages in the workspace
        | --all-packages                                  # Sync all packages in the workspace
    )?
    (
        --script: path                                    # Sync the environment for a Python script, rather than the current project
        | --project: directory                            # Discover a project in the given directory
    )?
    --python(-p): string@uv-pythons                       # The Python interpreter to use for the project environment
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be installed
    --[no-]check                                          # Check if the Python environment is synchronized with the project
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Update the project's lockfile.
@at-most-one [--offline --refresh]
export extern "uv lock" [
    --check                                               # Check if the lockfile is up-to-date
    --locked                                              # Check if the lockfile is up-to-date
    --check-exists                                        # Assert that a `uv.lock` exists without checking if it is up-to-date
    --dry-run                                             # Perform a dry run, without writing the lockfile
    (
        --script: path                                    # Lock the specified Python script, rather than the current project
        | --project: directory                            # Discover a project in the given directory
    )?
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --python(-p): string@uv-pythons                       # The Python interpreter to use during resolution
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Upgrade the project's dependencies.
export extern "uv upgrade" [
    --exclude: string@uv-locked                         # Exclude the named package from upgrades
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...packages: string@uv-locked                       # The packages to upgrade
]

# Export the project's lockfile to an alternate format.
@at-most-one [--dev --only-dev]
@at-most-one [--extra --all-extras]
@at-most-one [--group --only-group --all-groups]
@at-most-one [--offline --refresh]
@at-most-one [--dev --group]
export extern "uv export" [
    --format: string@["requirements.txt" "pylock.toml" "cyclonedx1.5"]  # The format to which `uv.lock` should be exported
    (
        --package: string@uv-members                      # Export the dependencies for specific packages in the workspace
        | --all-packages                                  # Export the entire workspace
    )?
    --prune: string@uv-locked                             # Prune the given package from the dependency tree
    --extra: string@uv-extras                             # Include optional dependencies from the specified extra name
    --[no-]all-extras                                     # Include all optional dependencies
    --no-extra: string@uv-extras                          # Leave out this extra when `--all-extras` is given
    --[no-]dev                                            # Include the development dependency group
    --only-dev                                            # Only include the development dependency group
    --group: string@uv-groups                             # Include dependencies from the specified dependency group
    --no-group: string@uv-groups                          # Disable the specified dependency group
    --no-default-groups                                   # Ignore the default dependency groups
    --only-group: string@uv-groups                        # Only include dependencies from the specified dependency group
    --all-groups                                          # Include dependencies from all dependency groups
    --[no-]annotate                                       # Annotate each package with its source
    --[no-]header                                         # Include a comment header in the output file
    --[no-]emit-index-url                                 # Include `--index-url` and `--extra-index-url` entries in the generated output file
    --[no-]emit-find-links                                # Include `--find-links` entries in the generated output file
    --[no-]editable                                       # Export every local dependency as editable
    --no-editable-package: string@uv-locked               # Export the specified editable packages as non-editable
    --[no-]hashes                                         # Include hashes for all dependencies
    --output-file(-o): path                               # Write the exported requirements to the given file
    --no-emit-project                                     # Do not emit the current project
    --only-emit-project                                   # Only emit the current project
    --no-emit-workspace                                   # Do not emit any workspace members, including the root project
    --only-emit-workspace                                 # Only emit workspace members, including the root project
    --no-emit-local                                       # Do not include local path dependencies in the exported requirements
    --only-emit-local                                     # Only include local path dependencies in the exported requirements
    --no-emit-package: string@uv-locked                   # Do not emit the given package(s)
    --only-emit-package: string@uv-locked                 # Only emit the given package(s)
    (
        --locked                                          # Assert that the `uv.lock` will remain unchanged
        | --frozen                                        # Do not update the `uv.lock` before exporting
    )?
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    (
        --script: path                                    # Export the dependencies of this PEP 723 script
        | --project: directory                            # Discover a project in the given directory
    )?
    --python(-p): string@uv-pythons                       # The Python interpreter to use during resolution
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Display the project's dependency tree.
@at-most-one [--dev --only-dev]
@at-most-one [--group --only-group --all-groups]
@at-most-one [--dev --group]
export extern "uv tree" [
    --universal                                           # Show a platform-independent dependency tree
    --format: string@[text json]                          # The format in which to display the dependency graph
    --depth(-d): int                                      # Maximum display depth of the dependency tree
    --prune: string@uv-locked                             # Prune the given package from the display of the dependency tree
    --package: string@uv-members                          # Display only the specified packages
    --no-dedupe                                           # Do not de-duplicate repeated dependencies
    --invert                                              # Show the reverse dependencies for the given package
    --outdated                                            # Show the latest available version of each package in the tree
    --show-sizes                                          # Show compressed wheel sizes for packages in the tree
    --[no-]dev                                            # Include the development dependency group
    --only-dev                                            # Only include the development dependency group
    --group: string@uv-groups                             # Include dependencies from the specified dependency group
    --no-group: string@uv-groups                          # Disable the specified dependency group
    --no-default-groups                                   # Ignore the default dependency groups
    --only-group: string@uv-groups                        # Only include dependencies from the specified dependency group
    --all-groups                                          # Include dependencies from all dependency groups
    (
        --locked                                          # Assert that the `uv.lock` will remain unchanged
        | --frozen                                        # Display the requirements without locking the project
    )?
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    (
        --script: path                                    # Show the dependency tree of this PEP 723 script
        | --project: directory                            # Discover a project in the given directory
    )?
    --python-version: string@$uv_python_versions          # The Python version to use when filtering the tree
    --python-platform: string@$uv_python_platforms        # The platform to use when filtering the tree
    --python(-p): string@uv-pythons                       # The Python interpreter to use for locking and filtering
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Format Python code in the project.
export extern "uv format" [
    --check                                             # Check if files are formatted without applying changes
    --diff                                              # Show a diff of formatting changes without applying them
    --version: string@none                              # The version of Ruff to use for formatting
    --exclude-newer: string@none                        # Limit candidate Ruff versions to those released prior to the given date
    --no-project                                        # Avoid discovering a project or workspace
    --show-version                                      # Display the version of Ruff that will be used for formatting
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...extra_args: string@none                          # Additional arguments to pass to Ruff
]

# Check the project for problems.
@at-most-one [--dev --only-dev]
@at-most-one [--extra --all-extras]
@at-most-one [--group --only-group --all-groups]
@at-most-one [--offline --refresh]
@at-most-one [--dev --group]
export extern "uv check" [
    --fix                                                 # Apply safe fixes to resolve type-checking errors
    (
        --package: string@uv-members                      # Check specific packages in the workspace
        | --all-packages                                  # Check all packages in the workspace
    )?
    (
        --script: path                                    # Run checks for the specified PEP 723 Python script, rather than the current project
        | --project: directory                            # Discover a project in the given directory
    )?
    --extra: string@uv-extras                             # Include optional dependencies from the specified extra name
    --[no-]all-extras                                     # Include all optional dependencies
    --no-extra: string@uv-extras                          # Leave out this extra when `--all-extras` is given
    --[no-]dev                                            # Include the development dependency group
    --only-dev                                            # Only include the development dependency group
    --group: string@uv-groups                             # Include dependencies from the specified dependency group
    --no-group: string@uv-groups                          # Disable the specified dependency group
    --no-default-groups                                   # Ignore the default dependency groups
    --only-group: string@uv-groups                        # Only include dependencies from the specified dependency group
    --all-groups                                          # Include dependencies from all dependency groups
    (
        --locked                                          # Assert that the `uv.lock` will remain unchanged
        | --frozen                                        # Sync without updating the `uv.lock` file
    )?
    --no-sync                                             # Avoid syncing the virtual environment
    --no-install-project                                  # Do not install the current project
    --isolated                                            # Run checks without mutating project state
    --python(-p): string@uv-pythons                       # The Python interpreter to use for the project environment
    --ty-version: string@none                             # The version of ty to use for type checking
    --show-version                                        # Display the version of ty that will be used for type checking
    --show-command                                        # Display the ty command that will be used for type checking
    --no-project                                          # Avoid discovering a project or workspace
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Audit the project's dependencies for known vulnerabilities.
export extern "uv audit" [
    --no-extra: string@uv-extras                          # Don't audit the specified optional dependencies
    (
        --no-dev                                          # Don't audit the development dependency group
        | --only-dev                                      # Only audit the development dependency group
    )?
    --no-group: string@uv-groups                          # Don't audit the specified dependency group
    --no-default-groups                                   # Don't audit the default dependency groups
    --only-group: string@uv-groups                        # Only audit dependencies from the specified dependency group
    (
        --locked                                          # Assert that the `uv.lock` will remain unchanged
        | --frozen                                        # Audit the requirements without locking the project
    )?
    --output-format: string@[text json sarif]             # Select the output format
    --ignore: string@none                                 # Ignore a vulnerability by ID
    --ignore-until-fixed: string@none                     # Ignore a vulnerability by ID, but only while no fix is available
    --service-format: string@[osv]                        # The service format to use for vulnerability lookups
    --service-url: string@none                            # The URL to vulnerability service API endpoint
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    (
        --script: path                                    # Audit the specified PEP 723 Python script, rather than the current project
        | --project: directory                            # Discover a project in the given directory
    )?
    --python-version: string@$uv_python_versions          # The Python version to use when auditing
    --python-platform: string@$uv_python_platforms        # The platform to use when auditing
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Run and install commands provided by Python packages.
export extern "uv tool" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Run a command provided by a Python package.
@at-most-one [--offline --refresh]
export extern "uv tool run" [
    --from: string@none                                   # Use the given package to provide the command
    --with(-w): string@uv-locked                          # Run with the given packages installed
    --with-editable: path                                 # Run with the given packages installed in editable mode
    --with-requirements: path                             # Run with the packages listed in the given files
    --constraints(-c): path                               # Constrain versions using the given requirements files
    --build-constraints(-b): path                         # Constrain build dependencies with these requirements files
    --overrides: path                                     # Override versions using the given requirements files
    --isolated                                            # Run in an isolated environment, ignoring installed tools
    --env-file: path                                      # Load environment variables from a `.env` file
    --no-env-file                                         # Avoid reading environment variables from a `.env` file
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --lfs                                                 # Whether to use Git LFS when adding a dependency from Git
    --python(-p): string@uv-pythons                       # The Python interpreter to use to build the run environment
    --show-resolution                                     # Show resolver and installer output
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be installed
    --torch-backend: string@$uv_torch_backends            # PyTorch backend to fetch packages for
    --generate-shell-completion: string@$uv_shells        # Print a completion script for a shell
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    ...command: string@command                            # The tool command to run
]

# Run a command provided by a Python package (the `uvx` alias).
@at-most-one [--offline --refresh]
export extern "uv tool uvx" [
    --from: string@none                                   # Use the given package to provide the command
    --with(-w): string@uv-locked                          # Run with the given packages installed
    --with-editable: path                                 # Run with the given packages installed in editable mode
    --with-requirements: path                             # Run with the packages listed in the given files
    --constraints(-c): path                               # Constrain versions using the given requirements files
    --build-constraints(-b): path                         # Constrain build dependencies with these requirements files
    --overrides: path                                     # Override versions using the given requirements files
    --isolated                                            # Run in an isolated environment, ignoring installed tools
    --env-file: path                                      # Load environment variables from a `.env` file
    --no-env-file                                         # Avoid reading environment variables from a `.env` file
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --lfs                                                 # Whether to use Git LFS when adding a dependency from Git
    --python(-p): string@uv-pythons                       # The Python interpreter to use to build the run environment
    --show-resolution                                     # Show resolver and installer output
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be installed
    --torch-backend: string@$uv_torch_backends            # PyTorch backend to fetch packages for
    --generate-shell-completion: string@$uv_shells        # Print a completion script for a shell
    --version(-V)                                         # Display the uvx version
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Run a command provided by a Python package (`uv tool run`).
@at-most-one [--offline --refresh]
export extern uvx [
    --from: string@none                                   # Use the given package to provide the command
    --with(-w): string@uv-locked                          # Run with the given packages installed
    --with-editable: path                                 # Run with the given packages installed in editable mode
    --with-requirements: path                             # Run with the packages listed in the given files
    --constraints(-c): path                               # Constrain versions using the given requirements files
    --build-constraints(-b): path                         # Constrain build dependencies with these requirements files
    --overrides: path                                     # Override versions using the given requirements files
    --isolated                                            # Run in an isolated environment, ignoring installed tools
    --env-file: path                                      # Load environment variables from a `.env` file
    --no-env-file                                         # Avoid reading environment variables from a `.env` file
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --lfs                                                 # Whether to use Git LFS when adding a dependency from Git
    --python(-p): string@uv-pythons                       # The Python interpreter to use to build the run environment
    --show-resolution                                     # Show resolver and installer output
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be installed
    --torch-backend: string@$uv_torch_backends            # PyTorch backend to fetch packages for
    --generate-shell-completion: string@$uv_shells        # Print a completion script for a shell
    --version(-V)                                         # Display the uvx version
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Install commands provided by a Python package.
@at-most-one [--offline --refresh]
export extern "uv tool install" [
    --from: string@none                                   # The package to install commands from
    --with(-w): string@uv-tools                           # Include the following additional requirements
    --with-requirements: path                             # Run with the packages listed in the given files
    --editable(-e)                                        # Install the package in editable mode
    --with-editable: path                                 # Include the given packages in editable mode
    --with-executables-from: string@none                  # Install executables from the following packages
    --constraints(-c): path                               # Constrain versions using the given requirements files
    --overrides: path                                     # Override versions using the given requirements files
    --excludes: path                                      # Exclude packages from resolution using the given requirements files
    --build-constraints(-b): path                         # Constrain build dependencies with these requirements files
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --force                                               # Force installation of the tool
    --lfs                                                 # Whether to use Git LFS when adding a dependency from Git
    --python(-p): string@uv-pythons                       # The Python interpreter to use to build the tool environment
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be installed
    --torch-backend: string@$uv_torch_backends            # PyTorch backend to fetch packages for
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    package: string@uv-tools                              # The package to install commands from
]

# Upgrade installed tools.
export extern "uv tool upgrade" [
    --all                                                 # Upgrade all tools
    --python(-p): string@uv-pythons                       # Python interpreter to rebuild the tool's environment with
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be installed
    --upgrade(-U)                                         # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-setting-package: string@none                 # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    ...name: string@uv-tools                              # The name of the tool to upgrade, along with an optional version specifier
]

# List installed tools.
export extern "uv tool list" [
    --show-paths                                          # Show each tool's environment and executables
    --show-version-specifiers                             # Show the version specifiers each tool was installed with
    --show-with                                           # Show each tool's additional requirements
    --show-extras                                         # Show each tool's extras
    --show-python                                         # Show each tool's Python version
    --[no-]outdated                                       # List outdated tools
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --no-python-downloads                                 # Disable automatic downloads of Python
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Audit installed tools for known vulnerabilities.
export extern "uv tool audit" [
    --all                                               # Audit all installed tools
    --output-format: string@[text json sarif]           # Select the output format
    --ignore: string@none                               # Ignore a vulnerability by ID
    --ignore-until-fixed: string@none                   # Ignore a vulnerability by ID, but only while no fix is available
    --service-format: string@[osv]                      # The service format to use for vulnerability lookups
    --service-url: string@none                          # The URL to vulnerability service API endpoint
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...name: string@uv-tools                            # The names of the installed tools to audit
]

# Uninstall a tool.
export extern "uv tool uninstall" [
    --all                                               # Uninstall all tools
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...name: string@uv-tools                            # The name of the tool to uninstall
]

# Ensure that the tool executable directory is on the `PATH`.
export extern "uv tool update-shell" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Show the path to the uv tools directory.
export extern "uv tool dir" [
    --bin                                               # Show the directory into which `uv tool` will install executables
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Manage Python versions and installations.
export extern "uv python" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# List the available Python installations.
export extern "uv python list" [
    --all-versions                                      # List all Python versions, including old patch versions
    --all-platforms                                     # List Python downloads for all platforms
    --all-arches                                        # List Python downloads for all architectures
    (
        --only-installed                                # Only show installed Python versions
        | --only-downloads                              # Only show available Python downloads
    )?
    --show-urls                                         # Show the URLs of available Python downloads
    --output-format: string@[text json]                 # Select the output format
    --python-downloads-json-url: string@none            # URL pointing to JSON of custom Python installations
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    request?: string@uv-pythons                         # A Python request to filter by
]

# Download and install Python versions.
export extern "uv python install" [
    --install-dir(-i): directory                        # The directory to store the Python installation in
    --[no-]bin                                          # Install a Python executable into the `bin` directory
    --[no-]registry                                     # Register the Python installation in the Windows registry
    --mirror: string@none                               # Set the URL to use as the source for downloading Python installations
    --pypy-mirror: string@none                          # Set the URL to use as the source for downloading PyPy installations
    --python-downloads-json-url: string@none            # URL pointing to JSON of custom Python installations
    --reinstall(-r)                                     # Reinstall the requested Python version, if it's already installed
    --force(-f)                                         # Replace existing Python executables during installation
    --upgrade(-U)                                       # Upgrade existing Python installations to the latest patch version
    --default                                           # Use as the default Python version
    --[no-]compile-bytecode                             # Compile Python's standard library to bytecode after installation
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...targets: string@uv-pythons                       # The Python version(s) to install
]

# Upgrade installed Python versions to the latest patch release.
export extern "uv python upgrade" [
    --install-dir(-i): directory                        # The directory Python installations are stored in
    --mirror: string@none                               # Set the URL to use as the source for downloading Python installations
    --pypy-mirror: string@none                          # Set the URL to use as the source for downloading PyPy installations
    --reinstall(-r)                                     # Reinstall the latest Python patch, if it's already installed
    --python-downloads-json-url: string@none            # URL pointing to JSON of custom Python installations
    --[no-]compile-bytecode                             # Compile Python's standard library to bytecode after installation
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...targets: string@uv-managed-pythons               # The Python minor version(s) to upgrade
]

# Search for a Python installation.
export extern "uv python find" [
    --no-project                                        # Avoid discovering a project or workspace
    --[no-]system                                       # Only find system Python interpreters
    (
        --script: path                                  # Find the environment for a Python script, rather than the current project
        | --project: directory                          # Discover a project in the given directory
    )?
    --show-version                                      # Show the Python version that would be used instead of the path to the interpreter
    --resolve-links                                     # Resolve symlinks in the output path
    --python-downloads-json-url: string@none            # URL pointing to JSON of custom Python installations
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    request?: string@uv-pythons                         # The Python request
]

# Pin to a specific Python version.
export extern "uv python pin" [
    --[no-]resolved                                     # Write the resolved Python interpreter path instead of the request
    --no-project                                        # Avoid validating the Python pin is compatible with the project or workspace
    --global                                            # Update the global Python version pin
    --rm                                                # Remove the Python version pin
    --python-downloads-json-url: string@none            # URL pointing to JSON of custom Python installations
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    request?: string@uv-pythons                         # The Python version request
]

# Show the uv Python installation directory.
export extern "uv python dir" [
    --bin                                               # Show the directory into which `uv python` will install Python executables
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Uninstall Python versions.
export extern "uv python uninstall" [
    --install-dir(-i): directory                        # The directory where the Python was installed
    --all                                               # Uninstall all managed Python versions
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...targets: string@uv-managed-pythons               # The Python version(s) to uninstall
]

# Ensure that the Python executable directory is on the `PATH`.
export extern "uv python update-shell" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Manage Python packages with a pip-compatible interface.
export extern "uv pip" [
    --cert: path                                        # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Compile a `requirements.in` file to a `requirements.txt` or `pylock.toml` file.
@at-most-one [--extra --all-extras]
@at-most-one [--offline --refresh]
@at-most-one [--system --python]
export extern "uv pip compile" [
    --constraints(-c): path                               # Constrain versions using the given requirements files
    --overrides: path                                     # Override versions using the given requirements files
    --excludes: path                                      # Exclude packages from resolution using the given requirements files
    --build-constraints(-b): path                         # Constrain build dependencies with these requirements files
    --extra: string@uv-extras                             # Include optional dependencies from the specified extra name
    --[no-]all-extras                                     # Include all optional dependencies
    --group: string@uv-groups                             # Install the specified dependency group from a `pyproject.toml`
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --[no-]deps                                           # Install the dependencies of the given packages
    --output-file(-o): path                               # Write the compiled requirements to the given `requirements.txt` or `pylock.toml` file
    --format: string@["requirements.txt" "pylock.toml"]   # The format in which the resolution should be output
    --[no-]strip-extras                                   # Leave extras out of the output file
    --[no-]strip-markers                                  # Leave environment markers out of the output file
    --[no-]annotate                                       # Annotate each package with its source
    --[no-]header                                         # Include a comment header in the output file
    --annotation-style: string@$uv_annotation_styles      # Style of the source annotations
    --custom-compile-command: string@none                 # Command to name in the output file's header
    --python(-p): string@uv-pythons                       # The Python interpreter to use during resolution
    --[no-]system                                         # Install packages into the system Python environment
    --[no-]generate-hashes                                # Include distribution hashes in the output file
    --[no-]build                                          # Build source distributions
    --no-binary: string@none                              # Don't install pre-built wheels
    --only-binary: string@none                            # Only use pre-built wheels; don't build source distributions
    --python-version: string@$uv_python_versions          # The Python version to use for resolution
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be resolved
    --[no-]universal                                      # Resolve for every platform and Python implementation at once
    --no-emit-package: string@uv-locked                   # Specify a package to omit from the output resolution
    --[no-]emit-index-url                                 # Include `--index-url` and `--extra-index-url` entries in the generated output file
    --[no-]emit-find-links                                # Include `--find-links` entries in the generated output file
    --[no-]emit-build-options                             # Include `--no-binary` and `--only-binary` entries in the generated output file
    --[no-]emit-marker-expression                         # Emit a marker for when the pinned set is known to be valid
    --[no-]emit-index-annotation                          # Annotate each package with the index it came from
    --torch-backend: string@$uv_torch_backends            # PyTorch backend to fetch packages for
    --[no-]allow-unsafe                                   # Accepted for pip-tools compatibility; has no effect
    --[no-]reuse-hashes                                   # Accepted for pip-tools compatibility; has no effect
    --resolver: string@[backtracking legacy]              # Accepted for pip-tools compatibility; has no effect
    --max-rounds: int                                     # Accepted for pip-tools compatibility; has no effect
    --client-cert: path                                   # Accepted for pip-tools compatibility; has no effect
    --[no-]emit-trusted-host                              # Accepted for pip-tools compatibility; has no effect
    --config: string@none                                 # Accepted for pip-tools compatibility; has no effect
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --[no-]emit-options                                   # Accepted for pip-tools compatibility; has no effect
    --pip-args: string@none                               # Accepted for pip-tools compatibility; has no effect
    --cert: path                                          # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --help(-h)                                            # Display the concise help for this command
    ...src_file: path                                     # Include the packages listed in the given files
]

# Sync an environment with a `requirements.txt` or `pylock.toml` file.
@at-most-one [--extra --all-extras]
@at-most-one [--offline --refresh]
@at-most-one [--system --python]
export extern "uv pip sync" [
    --constraints(-c): path                               # Constrain versions using the given requirements files
    --build-constraints(-b): path                         # Constrain build dependencies with these requirements files
    --extra: string@uv-extras                             # Include optional dependencies from the specified extra name
    --[no-]all-extras                                     # Include all optional dependencies
    --group: string@uv-groups                             # Install the specified dependency group from a `pylock.toml` or `pyproject.toml`
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --[no-]require-hashes                                 # Require a matching hash for each requirement
    --[no-]verify-hashes                                  # Validate the hashes in the requirements file
    --python(-p): string@uv-pythons                       # The Python interpreter into which packages should be installed
    --[no-]system                                         # Install packages into the system Python environment
    --[no-]break-system-packages                          # Allow uv to modify an `EXTERNALLY-MANAGED` Python installation
    --target(-t): directory                               # Install packages into this directory instead of an environment
    --prefix: directory                                   # Install into `lib`, `bin`, … under this directory, as if it were a virtual environment
    --[no-]build                                          # Build source distributions
    --no-binary: string@none                              # Don't install pre-built wheels
    --only-binary: string@none                            # Only use pre-built wheels; don't build source distributions
    --[no-]allow-empty-requirements                       # Allow empty requirements, which clears the environment
    --python-version: string@$uv_python_versions          # Minimum Python version the requirements must support
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be installed
    --[no-]strict                                         # Check the environment after installing
    --dry-run                                             # Print what would be installed, without installing
    --torch-backend: string@$uv_torch_backends            # PyTorch backend to fetch packages for
    --ask(-a)                                             # Accepted for pip compatibility; has no effect
    --python-executable: path                             # Accepted for pip compatibility; has no effect
    --user                                                # Accepted for pip compatibility; not supported
    --client-cert: path                                   # Accepted for pip-tools compatibility; has no effect
    --config: string@none                                 # Accepted for pip-tools compatibility; has no effect
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --pip-args: string@none                               # Accepted for pip-tools compatibility; has no effect
    --cert: path                                          # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --help(-h)                                            # Display the concise help for this command
    ...src_file: path                                     # Include the packages listed in the given files
]

# Install packages into an environment.
@at-most-one [--extra --all-extras]
@at-most-one [--offline --refresh]
@at-most-one [--system --python]
export extern "uv pip install" [
    --requirements(-r): path                              # Install the packages listed in the given files
    --editable(-e): path                                  # Install the editable package based on the provided local file path
    --no-editable                                         # Install any editable dependencies as non-editable
    --no-editable-package: string@uv-locked               # Install the specified editable packages as non-editable
    --constraints(-c): path                               # Constrain versions using the given requirements files
    --overrides: path                                     # Override versions using the given requirements files
    --excludes: path                                      # Exclude packages from resolution using the given requirements files
    --build-constraints(-b): path                         # Constrain build dependencies with these requirements files
    --extra: string@uv-extras                             # Include optional dependencies from the specified extra name
    --[no-]all-extras                                     # Include all optional dependencies
    --group: string@uv-groups                             # Install the specified dependency group from a `pylock.toml` or `pyproject.toml`
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --[no-]reinstall                                      # Reinstall every package
    --reinstall-package: string@uv-locked                 # Reinstall this package
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]compile-bytecode                               # Compile Python files to bytecode after installation
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --[no-]deps                                           # Install the dependencies of the given packages
    --[no-]require-hashes                                 # Require a matching hash for each requirement
    --[no-]verify-hashes                                  # Validate the hashes in the requirements file
    --python(-p): string@uv-pythons                       # The Python interpreter into which packages should be installed
    --[no-]system                                         # Install packages into the system Python environment
    --[no-]break-system-packages                          # Allow uv to modify an `EXTERNALLY-MANAGED` Python installation
    --target(-t): directory                               # Install packages into this directory instead of an environment
    --prefix: directory                                   # Install into `lib`, `bin`, … under this directory, as if it were a virtual environment
    --[no-]build                                          # Build source distributions
    --no-binary: string@none                              # Don't install pre-built wheels
    --only-binary: string@none                            # Only use pre-built wheels; don't build source distributions
    --python-version: string@$uv_python_versions          # Minimum Python version the requirements must support
    --python-platform: string@$uv_python_platforms        # The platform for which requirements should be installed
    --inexact                                             # Do not remove extraneous packages present in the environment
    --exact                                               # Perform an exact sync, removing extraneous packages
    --[no-]strict                                         # Check the environment after installing
    --dry-run                                             # Print what would be installed, without installing
    --torch-backend: string@$uv_torch_backends            # PyTorch backend to fetch packages for
    --disable-pip-version-check                           # Accepted for pip compatibility; has no effect
    --user                                                # Accepted for pip compatibility; not supported
    --cert: path                                          # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    ...package: string@uv-dependencies                    # Install all listed packages
]

# Uninstall packages from an environment.
@at-most-one [--system --python]
export extern "uv pip uninstall" [
    --requirements(-r): path                            # Uninstall the packages listed in the given files
    --python(-p): string@uv-pythons                     # The Python interpreter from which packages should be uninstalled
    --keyring-provider: string@$uv_keyring_providers    # Attempt to use `keyring` for authentication for remote requirements files
    --[no-]system                                       # Use the system Python to uninstall packages
    --[no-]break-system-packages                        # Allow uv to modify an `EXTERNALLY-MANAGED` Python installation
    --target(-t): directory                             # Uninstall packages from the specified `--target` directory
    --prefix: directory                                 # Uninstall packages from the specified `--prefix` directory
    --dry-run                                           # Print what would be uninstalled, without uninstalling
    --yes(-y)                                           # Don't ask for confirmation of uninstall deletions
    --disable-pip-version-check                         # Accepted for pip compatibility; has no effect
    --cert: path                                        # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...package: string@uv-pip-packages                  # Uninstall all listed packages
]

# List, in requirements format, packages installed in an environment.
@at-most-one [--system --python]
export extern "uv pip freeze" [
    --exclude-editable                                  # Exclude any editable packages from output
    --exclude: string@uv-locked                         # Exclude the specified package(s) from the output
    --[no-]strict                                       # Check the environment for missing dependencies and other issues
    --python(-p): string@uv-pythons                     # The Python interpreter for which packages should be listed
    --path: path                                        # Only list packages installed under this path
    --[no-]system                                       # List packages in the system Python environment
    --target(-t): directory                             # List packages from the specified `--target` directory
    --prefix: directory                                 # List packages from the specified `--prefix` directory
    --disable-pip-version-check                         # Accepted for pip compatibility; has no effect
    --cert: path                                        # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# List, in tabular format, packages installed in an environment.
@at-most-one [--system --python]
export extern "uv pip list" [
    --editable(-e)                                        # Only include editable projects
    --exclude-editable                                    # Exclude any editable packages from output
    --exclude: string@uv-locked                           # Exclude the specified package(s) from the output
    --format: string@[columns freeze json]                # Select the output format
    --[no-]outdated                                       # List outdated packages
    --[no-]strict                                         # Check the environment for missing dependencies and other issues
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --python(-p): string@uv-pythons                       # The Python interpreter for which packages should be listed
    --[no-]system                                         # List packages in the system Python environment
    --target(-t): directory                               # List packages from the specified `--target` directory
    --prefix: directory                                   # List packages from the specified `--prefix` directory
    --disable-pip-version-check                           # Accepted for pip compatibility; has no effect
    --cert: path                                          # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Show information about one or more installed packages.
@at-most-one [--system --python]
export extern "uv pip show" [
    --[no-]strict                                       # Check the environment for missing dependencies and other issues
    --files(-f)                                         # Show the full list of installed files for each package
    --python(-p): string@uv-pythons                     # The Python interpreter to find the package in
    --[no-]system                                       # Show a package in the system Python environment
    --target(-t): directory                             # Show a package from the specified `--target` directory
    --prefix: directory                                 # Show a package from the specified `--prefix` directory
    --disable-pip-version-check                         # Accepted for pip compatibility; has no effect
    --cert: path                                        # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...package: string@uv-pip-packages                  # The package(s) to display
]

# Display the dependency tree for an environment.
@at-most-one [--system --python]
export extern "uv pip tree" [
    --show-version-specifiers                             # Show the version constraint(s) imposed on each package
    --depth(-d): int                                      # Maximum display depth of the dependency tree
    --prune: string@uv-locked                             # Prune the given package from the display of the dependency tree
    --package: string@uv-members                          # Display only the specified packages
    --no-dedupe                                           # Do not de-duplicate repeated dependencies
    --invert                                              # Show the reverse dependencies for the given package
    --outdated                                            # Show the latest available version of each package in the tree
    --show-sizes                                          # Show compressed wheel sizes for packages in the tree
    --[no-]strict                                         # Check the environment for missing dependencies and other issues
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --python(-p): string@uv-pythons                       # The Python interpreter for which packages should be listed
    --[no-]system                                         # List packages in the system Python environment
    --disable-pip-version-check                           # Accepted for pip compatibility; has no effect
    --cert: path                                          # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Verify installed packages have compatible dependencies.
@at-most-one [--system --python]
export extern "uv pip check" [
    --python(-p): string@uv-pythons                     # The Python interpreter for which packages should be checked
    --[no-]system                                       # Check packages in the system Python environment
    --python-version: string@$uv_python_versions        # The Python version against which packages should be checked
    --python-platform: string@$uv_python_platforms      # The platform for which packages should be checked
    --cert: path                                        # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Display debug information (unsupported).
export extern "uv pip debug" [
    --platform: string@none                             # Platform tag to report on
    --python-version: string@$uv_python_versions        # Minimum Python version the requirements must support
    --implementation: string@none                       # Python implementation to report on
    --abi: string@none                                  # ABI tag to report on
    --cert: path                                        # Path to a PEM-encoded CA certificate bundle
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Create a virtual environment.
@at-most-one [--offline --refresh]
@at-most-one [--system --python]
export extern "uv venv" [
    --python(-p): string@uv-pythons                       # The Python interpreter to use for the virtual environment
    --[no-]system                                         # Ignore virtual environments when searching for the Python interpreter
    --no-project                                          # Avoid discovering a project or workspace
    --[no-]seed                                           # Install seed packages (`pip`, …) into the environment
    --[no-]clear(-c)                                      # Remove any existing files or directories at the target path
    --force                                               # Allow `--clear` to remove a non-virtual environment directory
    --allow-existing                                      # Preserve any existing files or directories at the target path
    --prompt: string@none                                 # Provide an alternative prompt prefix for the virtual environment
    --system-site-packages                                # Give the virtual environment access to the system site packages directory
    --[no-]relocatable                                    # Make the virtual environment relocatable
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --no-pip                                              # Accepted for virtualenv compatibility; has no effect
    --no-setuptools                                       # Accepted for virtualenv compatibility; has no effect
    --no-wheel                                            # Accepted for virtualenv compatibility; has no effect
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    path?: path                                           # The path to the virtual environment to create
]

# Build Python packages into source distributions and wheels.
@at-most-one [--offline --refresh]
export extern "uv build" [
    (
        --package: string@uv-members                      # Build a specific package in the workspace
        | --all-packages                                  # Builds all packages in the workspace
    )?
    --out-dir(-o): directory                              # The output directory to which distributions should be written
    --sdist                                               # Build a source distribution ("sdist") from the given directory
    --wheel                                               # Build a binary distribution ("wheel") from the given directory
    --list                                                # List the files the uv build backend would include
    --[no-]build-logs                                     # Show the build backend's logs
    --force-pep517                                        # Always build through PEP 517, don't use the fast path for the uv build backend
    --clear                                               # Clear the output directory before the build, removing stale artifacts
    --[no-]create-gitignore                               # Create a `.gitignore` file in the output directory
    --build-constraints(-b): path                         # Constrain build dependencies with these requirements files
    --[no-]require-hashes                                 # Require a matching hash for each requirement
    --[no-]verify-hashes                                  # Validate the hashes in the requirements file
    --python(-p): string@uv-pythons                       # The Python interpreter to use for the build environment
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --project: directory                                  # Discover a project in the given directory
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
    src?: path                                            # Directory to build, or a source distribution to build a wheel from
]

# Upload distributions to an index.
export extern "uv publish" [
    --index: string@none                                # The name of an index in the configuration to use for publishing
    --username(-u): string@none                         # The username for the upload
    --password(-p): string@none                         # The password for the upload
    --token(-t): string@none                            # The token for the upload
    --trusted-publishing: string@[automatic always never]  # Configure trusted publishing
    --keyring-provider: string@$uv_keyring_providers    # Attempt to use `keyring` for authentication for remote requirements files
    --publish-url: string@none                          # The URL of the upload endpoint (not the index URL)
    --check-url: string@none                            # Check an index URL for existing files to skip duplicate uploads
    --skip-existing                                     # Accepted for twine compatibility; use `--check-url`
    --dry-run                                           # Perform a dry run without uploading files
    --no-attestations                                   # Do not upload attestations for the published files
    --direct                                            # Use direct upload to the registry
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...files: path                                      # Paths to the files to upload. Accepts glob expressions
]

# Manage workspaces.
export extern "uv workspace" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Show the workspace's metadata.
@at-most-one [--offline --refresh]
export extern "uv workspace metadata" [
    (
        --script: path                                    # Show the metadata of this PEP 723 script
        | --project: directory                            # Discover a project in the given directory
    )?
    (
        --locked                                          # Check if the lockfile is up-to-date
        | --frozen                                        # Assert that a `uv.lock` exists without checking if it is up-to-date
    )?
    --dry-run                                             # Perform a dry run, without writing the lockfile
    --index: string@none                                  # An extra index to resolve dependencies from
    --default-index: string@none                          # The default package index (PyPI by default)
    --find-links(-f): path                                # A directory or URL to look for distributions in
    --no-index                                            # Ignore the registry index; use direct URLs and `--find-links` only
    --[no-]upgrade(-U)                                    # Allow package upgrades, ignoring pins
    --upgrade-package(-P): string@uv-locked               # Allow upgrades of this package, ignoring pins
    --upgrade-group: string@uv-groups                     # Allow upgrades of the packages of a dependency group
    --index-strategy: string@$uv_index_strategies         # How to resolve against several indexes
    --keyring-provider: string@$uv_keyring_providers      # Attempt to use `keyring` for authentication for index URLs
    --resolution: string@$uv_resolutions                  # How to pick among compatible versions
    --prerelease: string@$uv_prereleases                  # How to treat pre-release versions
    --prerelease-package: string@none                     # Pre-release strategy for one package (`PACKAGE=STRATEGY`)
    --pre                                                 # Allow pre-release versions (same as `--prerelease allow`)
    --fork-strategy: string@$uv_fork_strategies           # How to pick versions of a package across Python versions and platforms
    --config-setting(-C): string@none                     # A `KEY=VALUE` setting for the PEP 517 build backend
    --config-settings-package: string@none                # A `PACKAGE:KEY=VALUE` setting for one package's build backend
    --[no-]build-isolation                                # Build source distributions in isolation
    --no-build-isolation-package: string@uv-locked        # Build this package's source distribution without isolation
    --exclude-newer: string@none                          # Only consider packages uploaded before this date
    --exclude-newer-package: [string@uv-locked "=" text]  # Only consider a package's uploads before a date (`PACKAGE=DATE`)
    --link-mode: string@$uv_link_modes                    # How to install packages from the cache
    --no-sources                                          # Ignore `tool.uv.sources` when resolving
    --no-sources-package: string@uv-locked                # Ignore `tool.uv.sources` for this package
    --[no-]build                                          # Build source distributions
    --no-build-package: string@uv-locked                  # Don't build source distributions for a specific package
    --[no-]binary                                         # Install pre-built wheels
    --no-binary-package: string@uv-locked                 # Don't install pre-built wheels for a specific package
    --[no-]refresh                                        # Refresh all cached data
    --refresh-package: string@uv-locked                   # Refresh cached data for a specific package
    --sync                                                # Sync the environment to include module ownership metadata in the output
    --active                                              # Sync dependencies to the active virtual environment
    --python(-p): string@uv-pythons                       # The Python interpreter to use during resolution
    --no-cache(-n)                                        # Use a temporary cache instead of the cache directory
    --cache-dir: directory                                # Path to the cache directory
    --python-preference: string@$uv_python_preferences    # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                                 # Require use of uv-managed Python versions
    --allow-python-downloads                              # Allow automatically downloading Python when required
    --no-python-downloads                                 # Disable automatic downloads of Python
    (
        --verbose(-v)                                     # Use verbose output
        | --quiet(-q)                                     # Use quiet output
    )?
    (
        --color: string@$uv_colors                        # Control the use of color in output
        | --no-color                                      # Disable colors
    )?
    --[no-]system-certs                                   # Load TLS certificates from the platform's store
    --[no-]offline                                        # Disable network access
    --allow-insecure-host: string@none                    # Allow insecure connections to a host
    --[no-]preview                                        # Enable every experimental preview feature
    --preview-features: string@none                       # Enable experimental preview features
    --isolated                                            # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                       # Show the resolved settings for the current command
    --no-progress                                         # Hide all progress outputs
    --no-installer-metadata                               # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                                # Change to the given directory prior to running the command
    --config-file: path                                   # The path to a `uv.toml` file to use for configuration
    --no-config                                           # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                            # Display the concise help for this command
]

# Show the path to the workspace or a member's directory.
export extern "uv workspace dir" [
    --package: string@uv-members                        # Display the path to a specific package in the workspace
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# List the members of the workspace.
export extern "uv workspace list" [
    --paths                                             # Show paths instead of names
    --scripts                                           # List all standalone scripts with inline metadata in the workspace
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# The implementation of the build backend (PEP 517 hooks).
export extern "uv build-backend" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# PEP 517 hook `build_sdist`.
export extern "uv build-backend build-sdist" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    sdist_directory: directory                          # Directory to write the source distribution to
]

# PEP 517 hook `build_wheel`.
export extern "uv build-backend build-wheel" [
    --metadata-directory: directory                     # Directory with prepared metadata
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    wheel_directory: directory                          # Directory to write the wheel to
]

# PEP 660 hook `build_editable`.
export extern "uv build-backend build-editable" [
    --metadata-directory: directory                     # Directory with prepared metadata
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    wheel_directory: directory                          # Directory to write the wheel to
]

# PEP 517 hook `get_requires_for_build_sdist`.
export extern "uv build-backend get-requires-for-build-sdist" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# PEP 517 hook `get_requires_for_build_wheel`.
export extern "uv build-backend get-requires-for-build-wheel" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# PEP 517 hook `prepare_metadata_for_build_wheel`.
export extern "uv build-backend prepare-metadata-for-build-wheel" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    wheel_directory: directory                          # Directory to write the wheel to
]

# PEP 660 hook `get_requires_for_build_editable`.
export extern "uv build-backend get-requires-for-build-editable" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# PEP 660 hook `prepare_metadata_for_build_editable`.
export extern "uv build-backend prepare-metadata-for-build-editable" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    wheel_directory: directory                          # Directory to write the wheel to
]

# Manage uv's cache.
export extern "uv cache" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Clear the cache, removing all entries or those linked to specific packages.
export extern "uv cache clean" [
    --force                                             # Force removal of the cache, ignoring in-use checks
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@uv-locked             # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@uv-locked                # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...package: string@uv-locked                        # The packages to remove from the cache
]

# Prune all unreachable objects from the cache.
export extern "uv cache prune" [
    --ci                                                # Keep only what a CI cache should persist
    --force                                             # Force removal of the cache, ignoring in-use checks
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Show the cache directory.
export extern "uv cache dir" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Show the cache size.
export extern "uv cache size" [
    --output-format: string@[auto human machine]        # Select the output format
    --human(-H)                                         # Display the size in human-readable units
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Manage the uv executable.
export extern "uv self" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Update uv.
export extern "uv self update" [
    --token: string@none                                # A GitHub token for authentication
    --dry-run                                           # Run without performing the update
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    target_version?: string@none                        # Update to the specified version
]

# Display uv's version.
export extern "uv self version" [
    --short                                             # Only print the version
    --output-format: string@[text json]                 # Select the output format
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
]

# Clear the cache (the same as `uv cache clean`).
export extern "uv clean" [
    --force                                             # Force removal of the cache, ignoring in-use checks
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@uv-locked             # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@uv-locked                # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...package: string@uv-locked                        # The packages to remove from the cache
]

# Generate shell completion.
export extern "uv generate-shell-completion" [
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]offline                                      # Disable network access
    --no-progress                                       # Hide all progress outputs
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    --version(-V)                                       # Display the uv version
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    shell: string@$uv_shells                            # The shell to generate the completion script for
]

# Display documentation for a command.
export extern "uv help" [
    --no-pager                                          # Disable pager when printing help
    --no-cache(-n)                                      # Use a temporary cache instead of the cache directory
    --cache-dir: directory                              # Path to the cache directory
    --python-preference: string@$uv_python_preferences  # Whether to prefer uv-managed or system Python installations
    --[no-]managed-python                               # Require use of uv-managed Python versions
    --allow-python-downloads                            # Allow automatically downloading Python when required
    --no-python-downloads                               # Disable automatic downloads of Python
    (
        --verbose(-v)                                   # Use verbose output
        | --quiet(-q)                                   # Use quiet output
    )?
    (
        --color: string@$uv_colors                      # Control the use of color in output
        | --no-color                                    # Disable colors
    )?
    --[no-]system-certs                                 # Load TLS certificates from the platform's store
    --[no-]offline                                      # Disable network access
    --allow-insecure-host: string@none                  # Allow insecure connections to a host
    --[no-]preview                                      # Enable every experimental preview feature
    --preview-features: string@none                     # Enable experimental preview features
    --isolated                                          # Avoid discovering a `pyproject.toml` or `uv.toml` file
    --show-settings                                     # Show the resolved settings for the current command
    --no-progress                                       # Hide all progress outputs
    --no-installer-metadata                             # Don't write installer metadata (`INSTALLER`, `REQUESTED`, …) to `.dist-info`
    --directory: directory                              # Change to the given directory prior to running the command
    --project: directory                                # Discover a project in the given directory
    --config-file: path                                 # The path to a `uv.toml` file to use for configuration
    --no-config                                         # Avoid discovering configuration files (`pyproject.toml`, `uv.toml`)
    --help(-h)                                          # Display the concise help for this command
    ...command: string@$uv_commands                     # The command to describe
]

