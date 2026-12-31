# Completions for magic, Modular's package and environment manager for Mojo and MAX (built on
# pixi), in the completion language.

# Supported conda / Pixi target platforms.
const MAGIC_PLATFORMS = {
    "linux-64": "Linux x86-64 (64-bit)"
    "linux-aarch64": "Linux ARM64 (AArch64)"
    "linux-ppc64le": "Linux PowerPC 64-bit little-endian"
    "linux-riscv64": "Linux RISC-V 64-bit"
    "linux-s390x": "Linux IBM System z"
    "osx-64": "macOS Intel x86-64"
    "osx-arm64": "macOS Apple Silicon (ARM64)"
    "win-64": "Windows x86-64 (64-bit)"
    "win-arm64": "Windows ARM64"
    noarch: "Platform-independent package"
}

# Color output policies for `--color`.
const MAGIC_COLORS = {
    auto: "Colorize output when attached to a terminal"
    always: "Always emit ANSI colors"
    never: "Never emit ANSI colors"
}

# Supported shells for `completion` and `shell-hook`.
const MAGIC_SHELLS = {
    bash: "Bourne Again SHell"
    zsh: "Z shell"
    fish: "Friendly Interactive SHell"
    nushell: "Nushell"
    powershell: "PowerShell"
    elvish: "Elvish shell"
    xonsh: "Xonsh shell"
    cmd: "Windows Command Prompt"
}

# SCM ignore template styles for `magic init --scm`.
const MAGIC_SCMS = {
    github: "GitHub .gitignore and workflow conventions"
    gitlab: "GitLab .gitignore conventions"
    codeberg: "Codeberg .gitignore conventions"
}

# Keyring providers for `--pypi-keyring-provider`.
const MAGIC_KEYRING = {
    disabled: "Do not query system keyring for PyPI credentials"
    subprocess: "Invoke external `keyring` CLI executable"
}

# Version pinning strategies for `--pinning-strategy`.
const MAGIC_PINNING = {
    semver: "Pin according to semantic versioning compatibility"
    minor: "Pin to matching major.minor release series"
    major: "Pin to matching major release series"
    "latest-up": "Allow any version >= current version"
    "exact-version": "Pin to exact resolved package version"
    "no-pin": "Add package name with wildcard `*` constraint"
}

# Post-link script execution policies for `--run-post-link-scripts`.
const MAGIC_POST_LINK = {
    insecure: "Execute package post-link scripts"
    "false": "Skip package post-link scripts (safe default)"
}

# Sort orders for `magic list --sort-by`.
const MAGIC_SORT_BY = {
    size: "Sort packages by installed size"
    name: "Sort packages alphabetically by name"
    kind: "Group packages by ecosystem (conda vs pypi)"
}

# Fields selectable in `magic list --fields`.
const MAGIC_LIST_FIELDS = {
    arch: "Target CPU architecture"
    build: "Build string"
    build_number: "Numeric build number"
    constrains: "Additional package constraints"
    depends: "Direct runtime dependencies"
    file_name: "Archive filename"
    is_editable: "Whether installed as an editable path"
    kind: "Package kind (conda or pypi)"
    license: "SPDX license identifier"
    license_family: "Broad license family"
    md5: "MD5 archive checksum"
    name: "Package name"
    noarch: "Noarch package type"
    platform: "Target platform"
    requested_spec: "Spec requested in manifest"
    sha256: "SHA-256 archive checksum"
    size: "Installed or archive size"
    source: "Channel or index URL"
    subdir: "Channel platform subdirectory"
    timestamp: "Package build timestamp"
    track_features: "Tracked conda features"
    url: "Resolved download URL"
    version: "Resolved package version"
}

# Standard conda channels offered alongside workspace channels.
const MAGIC_DEFAULT_CHANNELS = {
    "conda-forge": "Community conda-forge package repository"
    "https://conda.modular.com/max": "Modular MAX & Mojo stable channel"
    "https://conda.modular.com/max-nightly": "Modular MAX & Mojo nightly channel"
    bioconda: "Bioinformatics conda channel"
    pytorch: "PyTorch conda channel"
    nvidia: "NVIDIA CUDA conda channel"
}

# Common configuration keys for `config get/set/unset/append/prepend`.
const MAGIC_CONFIG_KEYS = {
    "default-channels": "Default channels added on project init"
    "change-ps1": "Whether shell activation modifies PS1 prompt"
    "tls-no-verify": "Disable TLS certificate verification"
    "authentication-override-file": "Custom path to credentials JSON file"
    "mirrors": "Channel mirror URL mappings"
    "pypi-config.index-url": "Default PyPI index URL"
    "pypi-config.extra-index-urls": "Additional PyPI package index URLs"
    "pypi-config.keyring-provider": "Keyring backend for PyPI auth"
    "concurrency.solves": "Maximum concurrent environment solves"
    "concurrency.downloads": "Maximum concurrent package downloads"
    "pinning-strategy": "Default dependency version pinning strategy"
    "detached-environments": "Directory for detached `.pixi` environments"
}

# Locate and parse the active `mojoproject.toml`, `pixi.toml`, or `pyproject.toml` `[tool.pixi]` table.
def magic-load-manifest []: nothing -> record {
    mut dir = $env.PWD
    loop {
        for fname in ["mojoproject.toml" "pixi.toml" "pyproject.toml"] {
            let candidate = ($dir | path join $fname)
            if ($candidate | path exists) {
                let doc = (try { open $candidate } catch { {} })
                if $fname == "pyproject.toml" {
                    let tp = ($doc.tool?.pixi? | default {})
                    if ($tp | is-not-empty) {
                        return $tp
                    }
                } else {
                    return $doc
                }
            }
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return {}
        }
        $dir = $parent
    }
    {}
}

# Workspace tasks parsed from `pixi.toml`, `mojoproject.toml`, or `pyproject.toml`.
@refresh 5sec
def magic-tasks []: nothing -> table<value: string, description: string> {
    let root = (magic-load-manifest)
    if ($root | is-empty) { return [] }
    mut rows = []
    for t in (($root.tasks? | default {}) | transpose key val) {
        let desc = if (($t.val | describe) | str starts-with "record") {
            $t.val.description? | default ($t.val.cmd? | default "Workspace task" | into string)
        } else {
            $t.val | into string
        }
        $rows = ($rows | append {value: $t.key, description: $desc})
    }
    for feat in (($root.feature? | default {}) | transpose fkey fval) {
        for t in (($feat.fval.tasks? | default {}) | transpose key val) {
            $rows = ($rows | append {value: $t.key, description: $"Task in feature ($feat.fkey)"})
        }
    }
    for tgt in (($root.target? | default {}) | transpose tkey tval) {
        for t in (($tgt.tval.tasks? | default {}) | transpose key val) {
            $rows = ($rows | append {value: $t.key, description: $"Task on ($tgt.tkey)"})
        }
    }
    $rows | uniq-by value
}

# Environments parsed from `pixi.toml`, `mojoproject.toml`, or `pyproject.toml`.
@refresh 5sec
def magic-environments []: nothing -> table<value: string, description: string> {
    let root = (magic-load-manifest)
    mut rows = [{value: "default", description: "Default workspace environment"}]
    for env_entry in (($root.environments? | default {}) | transpose key val) {
        $rows = ($rows | append {value: $env_entry.key, description: "Workspace environment"})
    }
    $rows | uniq-by value
}

# Features parsed from `pixi.toml`, `mojoproject.toml`, or `pyproject.toml`.
@refresh 5sec
def magic-features []: nothing -> table<value: string, description: string> {
    let root = (magic-load-manifest)
    mut rows = [{value: "default", description: "Default feature set"}]
    for feat in (($root.feature? | default {}) | transpose key val) {
        $rows = ($rows | append {value: $feat.key, description: "Workspace feature"})
    }
    $rows | uniq-by value
}

# Channels parsed from workspace manifest merged with common conda/Modular channels.
@refresh 5sec
def magic-channels []: nothing -> table<value: string, description: string> {
    let root = (magic-load-manifest)
    mut rows = ($MAGIC_DEFAULT_CHANNELS | transpose value description)
    let ws_ch = ($root.workspace?.channels? | default ($root.project?.channels? | default []))
    for ch in $ws_ch {
        let name = if (($ch | describe) | str starts-with "record") {
            $ch.channel? | default ""
        } else {
            $ch | into string
        }
        if ($name | is-not-empty) {
            $rows = ($rows | prepend {value: $name, description: "Configured workspace channel"})
        }
    }
    $rows | uniq-by value
}

# Dependencies parsed from `dependencies`, `pypi-dependencies`, and feature tables.
@refresh 5sec
def magic-dependencies []: nothing -> table<value: string, description: string> {
    let root = (magic-load-manifest)
    if ($root | is-empty) { return [] }
    mut rows = []
    for tbl_name in ["dependencies" "host-dependencies" "build-dependencies" "pypi-dependencies"] {
        let tbl = ($root | get -o $tbl_name | default {})
        for d in ($tbl | transpose key val) {
            $rows = ($rows | append {value: $d.key, description: $"Manifest ($tbl_name)"})
        }
    }
    for feat in (($root.feature? | default {}) | transpose fkey fval) {
        for tbl_name in ["dependencies" "pypi-dependencies"] {
            let tbl = ($feat.fval | get -o $tbl_name | default {})
            for d in ($tbl | transpose key val) {
                $rows = ($rows | append {value: $d.key, description: $"Feature ($feat.fkey) ($tbl_name)"})
            }
        }
    }
    $rows | uniq-by value
}

# Environment name from workspace manifest or custom environment name.
type magic-env-arg = string@magic-environments | [env_name: string]

# Feature name from workspace manifest or custom feature name.
type magic-feature-arg = string@magic-features | [feature_name: string]

# Channel name or URL from workspace manifest or custom channel.
type magic-channel-arg = string@magic-channels | [channel: string]

# Existing dependency name from workspace manifest or custom package spec.
type magic-dep-arg = string@magic-dependencies | [package: string]

# Task name from workspace manifest or arbitrary executable name.
type magic-task-or-cmd = string@magic-tasks | [executable: string]

# Config key preset or custom dotted config key.
type magic-config-key = string@$MAGIC_CONFIG_KEYS | [key: string]

# Shared global verbosity, color, and help flags.
type magic-global-flags = (
    (
        --verbose(-v)*                 # Increase logging verbosity (-v, -vv, -vvv)
        | --quiet(-q)*                 # Decrease logging output (-q, -qq)
    )?
    --color: string@$MAGIC_COLORS       # Control colored terminal output
    --no-progress                      # Hide progress bars
    --help(-h)                         # Print help information
)

# Shared `--manifest-path` workspace selection flag.
type magic-manifest-flags = (
    --manifest-path(-m): path          # Path to `pixi.toml`, `mojoproject.toml`, or `pyproject.toml`
)

# Shared `-e` / `--environment` selector flag.
type magic-env-flags = (
    --environment(-e): magic-env-arg    # Workspace environment to activate or inspect
)

# Shared lockfile usage flags (`--frozen` vs `--locked` mutually exclusive).
type magic-lock-flags = (
    (
        --frozen                       # Use lockfile as-is without checking or updating
        | --locked                     # Require lockfile to be strictly up-to-date with manifest
    )?
    --no-lockfile-update               # Skip updating lockfile
)

# Shared `--no-install` flag skipping prefix materialization.
type magic-install-flags = (
    --no-install                       # Modify manifest/lockfile without installing environment on disk
)

# Shared network, solver, and auth configuration flags.
type magic-config-flags = (
    --auth-file: path                  # Path to credentials JSON file for private channels
    --pypi-keyring-provider: string@$MAGIC_KEYRING  # Keyring mode for PyPI authentication
    --concurrent-solves: int           # Max parallel solver jobs
    --concurrent-downloads: int        # Max parallel package downloads
    --tls-no-verify                    # Do not verify HTTPS TLS certificates
    --pinning-strategy: string@$MAGIC_PINNING  # Version pinning policy when adding packages
    --run-post-link-scripts: string@$MAGIC_POST_LINK  # Post-link script execution policy
    --use-environment-activation-cache  # Cache environment activation variables
)

# Shared config file scope flags (`--local`, `--global`, `--system`).
type magic-config-scope-flags = (
    (
        --local(-l)                    # Operate on project-local `.pixi/config.toml`
        | --global(-g)                 # Operate on user-global `~/.pixi/config.toml`
        | --system(-s)                 # Operate on system-wide config file
    )?
)


# Manifest formats accepted by `magic init --format`.
const MAGIC_INIT_FORMATS = {
    mojoproject: "Modular Mojo mojoproject.toml manifest (default for Mojo)"
    pixi: "Standard pixi.toml manifest"
    pyproject: "PEP 621 pyproject.toml with [tool.pixi.*] tables"
}

# Print Modular Magic help, version, or installed commands.
export extern magic [
    (
        --help(-h)                     # Print help information
        | --version(-V)                # Print Magic CLI version
        | --list                       # List all Magic commands
    )
]

# Modular MAX & Mojo package and virtual environment manager (`magic`).
@global
export extern magic [
    ...magic-global-flags
]

# Initialize a new Mojo / MAX project (`mojoproject.toml`, `pixi.toml`, or `pyproject.toml`).
export extern "magic init" [
    path?: directory                   # Project directory to initialize (defaults to current directory)
    --channel(-c)*: magic-channel-arg   # Conda channels to configure (defaults include Modular MAX)
    --platform(-p)*: string@$MAGIC_PLATFORMS  # Target platforms supported by the project
    --format: string@$MAGIC_INIT_FORMATS  # Project manifest format (`mojoproject`, `pixi`, `pyproject`)
    (
        --mojoproject                  # Create a `mojoproject.toml` manifest for Mojo projects
        | --pyproject                  # Create a `pyproject.toml` manifest
    )?
    --import(-i): path                 # Import environment from an existing `environment.yml`
    --scm(-s): string@$MAGIC_SCMS       # Git ignore template style (`github`, `gitlab`, `codeberg`)
    ...magic-global-flags
]

# Add Mojo, MAX, Conda, or PyPI dependencies to the project manifest.
export extern "magic add(a)" [
    ...specs: magic-dep-arg             # Package specs (e.g. `max`, `mojo`, `numpy>=2.0`)
    --platform(-p)*: string@$MAGIC_PLATFORMS  # Restrict dependencies to target platform(s)
    --feature(-f): magic-feature-arg    # Add dependencies under a named feature
    (
        --build                        # Add as a build dependency
        | --host                       # Add as a host dependency
        | --pypi                       # Add as a PyPI package dependency
    )?
    --editable                         # Install local package in editable mode
    --git: string                      # Git repository URL
    (
        --branch: string               # Git branch name
        | --tag: string                # Git tag name
        | --rev: string                # Exact Git commit SHA
    )?
    --subdir: string                   # Subdirectory inside Git repository
    ...magic-manifest-flags
    ...magic-lock-flags
    ...magic-install-flags
    ...magic-config-flags
    ...magic-global-flags
]

# Remove dependencies from the project manifest.
export extern "magic remove(rm)" [
    ...specs: magic-dep-arg             # Dependencies to remove from `mojoproject.toml` / `pixi.toml`
    --platform(-p)*: string@$MAGIC_PLATFORMS  # Remove platform-specific dependencies
    --feature(-f): magic-feature-arg    # Remove from a named feature
    (
        --build                        # Remove from `build-dependencies`
        | --host                       # Remove from `host-dependencies`
        | --pypi                       # Remove from `pypi-dependencies`
    )?
    ...magic-manifest-flags
    ...magic-lock-flags
    ...magic-install-flags
    ...magic-config-flags
    ...magic-global-flags
]

# Install the Mojo/MAX project environment from manifest and `magic.lock` / `pixi.lock`.
export extern "magic install(i)" [
    --environment(-e)*: magic-env-arg   # Specific environment(s) to install
    --platform(-p): string@$MAGIC_PLATFORMS  # Target platform
    --all(-a)                          # Install all defined project environments
    ...magic-manifest-flags
    ...magic-lock-flags
    ...magic-config-flags
    ...magic-global-flags
]

# Run a task from `mojoproject.toml` or execute a command inside the environment.
@options-first
export extern "magic run(r)" [
    task?: magic-task-or-cmd            # Task name or command (e.g. `mojo`, `pytest`)
    ...args: string                    # Arguments forwarded to the task or command
    --platform(-p): string@$MAGIC_PLATFORMS  # Platform environment to execute in
    --clean-env                        # Run in an isolated environment without host variables
    --skip-deps                        # Run task without executing `depends-on` prerequisite tasks
    --dry-run(-n)                      # Show resolved task commands without running them
    --executable                       # Bypass task lookup and execute binary directly
    ...magic-env-flags
    ...magic-manifest-flags
    ...magic-lock-flags
    ...magic-install-flags
    ...magic-config-flags
    ...magic-global-flags
]

# Manage globally installed CLI tools (`~/.modular` / `~/.pixi`).
export extern "magic global(g)" [
    ...magic-global-flags
]

# Install global CLI tools into isolated global environments.
export extern "magic global install(i)" [
    ...packages: string                # Packages to install globally
    --channel(-c)*: magic-channel-arg   # Conda channels to pull from
    --platform(-p): string@$MAGIC_PLATFORMS  # Target platform
    --environment(-e): string          # Named global environment
    --expose*: string                  # Expose binary mapping (`name=executable`)
    --with*: string                    # Companion packages to include
    --force-reinstall                  # Reinstall even if already up to date
    ...magic-config-flags
    ...magic-global-flags
]

# Remove globally installed packages or environments.
export extern "magic global remove(rm)" [
    ...packages: string                # Global packages or environments to remove
    ...magic-config-flags
    ...magic-global-flags
]

# List globally installed tools and environments.
export extern "magic global list(ls)" [
    --environment(-e): string          # Specific global environment to inspect
    ...magic-global-flags
]

# Upgrade specific globally installed tools.
export extern "magic global upgrade" [
    ...packages: string                # Global packages to upgrade
    --channel(-c)*: magic-channel-arg   # Channel override
    --platform(-p): string@$MAGIC_PLATFORMS  # Target platform
    ...magic-config-flags
    ...magic-global-flags
]

# Upgrade all globally installed tools.
export extern "magic global upgrade-all" [
    --platform(-p): string@$MAGIC_PLATFORMS  # Target platform
    ...magic-config-flags
    ...magic-global-flags
]

# Synchronize global installations with the global manifest.
export extern "magic global sync" [
    ...magic-config-flags
    ...magic-global-flags
]

# Manage authentication tokens for Modular and conda channels.
export extern "magic auth" [
    ...magic-global-flags
]

# Store authentication credentials for a package server.
export extern "magic auth login" [
    host: string                       # Server hostname or channel URL
    --token: string                    # Bearer token
    --username: string                 # Basic auth username
    --password: string                 # Basic auth password
    --conda-token: string              # Conda channel token
    ...magic-global-flags
]

# Remove stored authentication credentials for a package server.
export extern "magic auth logout" [
    host: string                       # Server hostname or channel URL
    ...magic-global-flags
]

# Inspect and edit Magic configuration settings.
export extern "magic config" [
    ...magic-global-flags
]

# List effective Magic configuration key-value pairs.
export extern "magic config list" [
    --json                             # Emit JSON output
    ...magic-config-scope-flags
    ...magic-manifest-flags
    ...magic-global-flags
]

# Read a Magic configuration key.
export extern "magic config get" [
    key: magic-config-key               # Configuration key
    --json                             # Emit JSON output
    ...magic-config-scope-flags
    ...magic-manifest-flags
    ...magic-global-flags
]

# Write a Magic configuration key.
export extern "magic config set" [
    key: magic-config-key               # Configuration key
    value?: string                     # Value to assign
    ...magic-config-scope-flags
    ...magic-manifest-flags
    ...magic-global-flags
]

# Remove a Magic configuration key.
export extern "magic config unset" [
    key: magic-config-key               # Configuration key to delete
    ...magic-config-scope-flags
    ...magic-manifest-flags
    ...magic-global-flags
]

# Edit a Magic configuration file in `$EDITOR`.
export extern "magic config edit" [
    --editor: string                   # Editor executable
    ...magic-config-scope-flags
    ...magic-manifest-flags
    ...magic-global-flags
]

# Append an element to a list-valued configuration key.
export extern "magic config append" [
    key: magic-config-key               # List configuration key
    value: string                      # Element to append
    ...magic-config-scope-flags
    ...magic-manifest-flags
    ...magic-global-flags
]

# Prepend an element to a list-valued configuration key.
export extern "magic config prepend" [
    key: magic-config-key               # List configuration key
    value: string                      # Element to prepend
    ...magic-config-scope-flags
    ...magic-manifest-flags
    ...magic-global-flags
]

# Show host, GPU/CUDA virtual packages, and Mojo project environment details.
export extern "magic info" [
    --extended                         # Include cache sizes and full environment details
    --json                             # Emit JSON output
    ...magic-manifest-flags
    ...magic-global-flags
]

# List installed packages in the Mojo project environment.
export extern "magic list(ls)" [
    regex?: string                     # Filter package names matching regular expression
    --platform(-p): string@$MAGIC_PLATFORMS  # Platform to inspect
    --json                             # Emit compact JSON
    --json-pretty                      # Emit pretty-printed JSON
    --sort-by: string@$MAGIC_SORT_BY    # Sort order (`name`, `size`, `kind`)
    --fields: list<string@$MAGIC_LIST_FIELDS>  # Comma-separated package fields to include
    --explicit(-x)                     # Show only packages explicitly declared in manifest
    ...magic-env-flags
    ...magic-manifest-flags
    ...magic-lock-flags
    ...magic-install-flags
    ...magic-global-flags
]

# Inspect and edit `mojoproject.toml` / `pixi.toml` metadata.
export extern "magic project(workspace)" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Manage project conda channels.
export extern "magic project channel" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Add conda channel(s) to the project manifest.
export extern "magic project channel add" [
    ...channels: magic-channel-arg      # Channel names or URLs
    --prepend                          # Prepend as highest-priority channel
    --priority: int                    # Explicit channel priority
    --feature(-f): magic-feature-arg    # Target feature
    ...magic-manifest-flags
    ...magic-install-flags
    ...magic-global-flags
]

# List configured project channels.
export extern "magic project channel list" [
    --urls                             # Show resolved channel URLs
    ...magic-manifest-flags
    ...magic-global-flags
]

# Remove conda channel(s) from the project manifest.
export extern "magic project channel remove" [
    ...channels: magic-channel-arg      # Channel names or URLs to remove
    --feature(-f): magic-feature-arg    # Target feature
    ...magic-manifest-flags
    ...magic-install-flags
    ...magic-global-flags
]

# Manage project target platforms.
export extern "magic project platform" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Add target platform(s) to the project manifest.
export extern "magic project platform add" [
    ...platforms: string@$MAGIC_PLATFORMS  # Platforms to add
    --feature(-f): magic-feature-arg    # Target feature
    ...magic-manifest-flags
    ...magic-install-flags
    ...magic-global-flags
]

# List configured project platforms.
export extern "magic project platform list" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Remove target platform(s) from the project manifest.
export extern "magic project platform remove" [
    ...platforms: string@$MAGIC_PLATFORMS  # Platforms to remove
    --feature(-f): magic-feature-arg    # Target feature
    ...magic-manifest-flags
    ...magic-install-flags
    ...magic-global-flags
]

# Manage named project environments.
export extern "magic project environment" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Add or update a project environment.
export extern "magic project environment add" [
    name: string                       # Environment name
    --feature(-f)*: magic-feature-arg   # Features included in environment
    --solve-group: string              # Shared solve-group name
    --no-default-feature               # Exclude the default feature
    --force                            # Overwrite existing environment
    ...magic-manifest-flags
    ...magic-global-flags
]

# List project environments.
export extern "magic project environment list" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Remove a project environment.
export extern "magic project environment remove" [
    name: magic-env-arg                 # Environment name to remove
    ...magic-manifest-flags
    ...magic-global-flags
]

# Inspect or set the project semantic version.
export extern "magic project version" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Print the project version.
export extern "magic project version get" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Set the project version.
export extern "magic project version set" [
    version: string                    # Semantic version string
    ...magic-manifest-flags
    ...magic-global-flags
]

# Inspect or set the project description.
export extern "magic project description" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Inspect or set the project name.
export extern "magic project name" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Export project environments to conda specifications.
export extern "magic project export" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Search Modular and conda channels for packages.
export extern "magic search" [
    package: string                    # Package name or wildcard query (e.g. `max*`, `mojo*`)
    --channel(-c)*: magic-channel-arg   # Channels to query
    --platform(-p): string@$MAGIC_PLATFORMS  # Target platform
    --limit(-l): int                   # Max results displayed
    --json                             # Emit JSON output
    ...magic-manifest-flags
    ...magic-config-flags
    ...magic-global-flags
]

# Update the `magic` CLI binary itself.
export extern "magic self-update" [
    --version: string                  # Target Magic version to install
    --dry-run                          # Check available release without updating
    --force                            # Force reinstall
    ...magic-global-flags
]

# Launch an interactive shell inside the activated Mojo/MAX environment.
export extern "magic shell(s)" [
    --change-ps1[=]: bool              # Show environment name in shell prompt
    ...magic-env-flags
    ...magic-manifest-flags
    ...magic-lock-flags
    ...magic-install-flags
    ...magic-config-flags
    ...magic-global-flags
]

# Print shell activation script for the Mojo/MAX environment.
export extern "magic shell-hook" [
    --shell(-s): string@$MAGIC_SHELLS   # Target shell syntax
    --change-ps1[=]: bool              # Include PS1 modification
    --json                             # Emit activation variables as JSON
    ...magic-env-flags
    ...magic-manifest-flags
    ...magic-lock-flags
    ...magic-install-flags
    ...magic-config-flags
    ...magic-global-flags
]

# Manage tasks in `mojoproject.toml` or `pixi.toml`.
export extern "magic task" [
    ...magic-manifest-flags
    ...magic-global-flags
]

# Add a task to `mojoproject.toml` or `pixi.toml`.
export extern "magic task add(a)" [
    name: string                       # Task name
    ...commands: string                # Shell command(s) for the task
    --depends-on*: string@magic-tasks | string  # Prerequisite task(s)
    --platform(-p): string@$MAGIC_PLATFORMS  # Platform-specific task
    --feature(-f): magic-feature-arg    # Feature table to place task under
    --cwd: directory                   # Working directory for task
    --env*: [var: string "=" val: text]  # Environment variable (`KEY=VALUE`)
    --description: string              # Task description
    --clean-env                        # Run task in clean environment
    ...magic-manifest-flags
    ...magic-global-flags
]

# Remove task(s) from `mojoproject.toml` or `pixi.toml`.
export extern "magic task remove(rm)" [
    ...names: string@magic-tasks | string  # Task names to remove
    --platform(-p): string@$MAGIC_PLATFORMS  # Remove platform-specific task
    --feature(-f): magic-feature-arg    # Remove from specific feature
    ...magic-manifest-flags
    ...magic-global-flags
]

# Define an alias task triggering one or more tasks.
export extern "magic task alias" [
    alias: string                      # New alias name
    ...depends_on: string@magic-tasks | string  # Target tasks
    --platform(-p): string@$MAGIC_PLATFORMS  # Platform override
    --description: string              # Alias description
    ...magic-manifest-flags
    ...magic-global-flags
]

# List tasks configured in `mojoproject.toml` or `pixi.toml`.
export extern "magic task list(ls)" [
    --summary(-s)                      # Concise task list
    --json                             # Emit tasks as JSON
    ...magic-env-flags
    ...magic-manifest-flags
    ...magic-global-flags
]

# Display dependency tree of the Mojo/MAX environment.
export extern "magic tree(t)" [
    regex?: string                     # Filter package names matching regular expression
    --invert(-i)                       # Show reverse dependency tree
    --platform(-p): string@$MAGIC_PLATFORMS  # Target platform
    --json                             # Emit dependency tree as JSON
    ...magic-env-flags
    ...magic-manifest-flags
    ...magic-lock-flags
    ...magic-install-flags
    ...magic-global-flags
]

# Update lockfile dependencies within manifest constraints.
export extern "magic update" [
    ...packages: magic-dep-arg          # Specific packages to update (all if omitted)
    --environment(-e)*: magic-env-arg   # Restrict to environment(s)
    --platform(-p)*: string@$MAGIC_PLATFORMS  # Restrict to platform(s)
    --dry-run(-n)                      # Preview lockfile diff without writing
    --json                             # Emit JSON report
    ...magic-manifest-flags
    ...magic-install-flags
    ...magic-config-flags
    ...magic-global-flags
]

# Upgrade manifest version constraints and lockfile to newest releases.
export extern "magic upgrade" [
    ...packages: magic-dep-arg          # Dependencies to upgrade (all if omitted)
    --exclude*: magic-dep-arg           # Dependencies to keep unchanged
    --feature(-f): magic-feature-arg    # Upgrade within specific feature
    --dry-run(-n)                      # Preview upgrades without modifying files
    --json                             # Emit JSON report
    ...magic-env-flags
    ...magic-manifest-flags
    ...magic-lock-flags
    ...magic-install-flags
    ...magic-config-flags
    ...magic-global-flags
]

# Clean project `.magic` / `.pixi` environment directories.
export extern "magic clean" [
    --activation-cache                 # Clean activation cache only
    ...magic-env-flags
    ...magic-manifest-flags
    ...magic-global-flags
]

# Clean global package, repodata, PyPI, and exec caches.
export extern "magic clean cache" [
    --yes(-y)                          # Skip interactive confirmation
    --pypi                             # Clean PyPI wheel cache
    --conda                            # Clean conda package cache
    --exec                             # Clean temporary `exec` environments
    --repodata                         # Clean channel repodata cache
    ...magic-global-flags
]

# Generate shell completions for Magic.
export extern "magic completion" [
    --shell(-s): string@$MAGIC_SHELLS   # Target shell
    ...magic-global-flags
]

# Execute a command inside a temporary cached package environment.
export extern "magic exec(x)" [
    --spec(-s)*: string                # Explicit package matchspec(s)
    --with(-w)*: string                # Companion packages to install
    --channel(-c)*: magic-channel-arg   # Channels to resolve from
    --platform(-p): string@$MAGIC_PLATFORMS  # Target platform
    --force-reinstall                  # Recreate temporary environment
    --list                             # List cached `exec` environments
    --no-modify-ps1                    # Leave shell PS1 unmodified
    ...magic-config-flags
    ...magic-global-flags
    ...command: string@command         # Command and arguments to run
]

# Solve dependencies and update lockfile without installing environments.
export extern "magic lock" [
    --check                            # Verify lockfile matches manifest
    --dry-run                          # Preview lockfile solve without writing
    --json                             # Emit JSON summary
    ...magic-manifest-flags
    ...magic-install-flags
    ...magic-config-flags
    ...magic-global-flags
]
