# Completions for micromamba, the standalone statically-linked C++ Conda package manager, in the
# completion language. The environments, packages and option groups it shares with conda and mamba
# are copied here, so the module loads on its own.
# Load with `use micromamba-completions.nu *`.

# --- Shared with conda -----------------------------------------------------------------------------

const CONDA_PLATFORMS = {
    linux-64: "64-bit x86 Linux"
    linux-aarch64: "64-bit ARM Linux (aarch64)"
    linux-ppc64le: "64-bit Little-Endian PowerPC Linux"
    linux-riscv64: "64-bit RISC-V Linux"
    linux-s390x: "IBM Z (s390x) Linux"
    linux-32: "32-bit x86 Linux"
    osx-arm64: "Apple Silicon macOS (arm64)"
    osx-64: "64-bit Intel macOS (x86_64)"
    win-64: "64-bit x86 Windows"
    win-arm64: "64-bit ARM Windows"
    win-32: "32-bit x86 Windows"
    noarch: "Platform-independent package architecture"
}

const CONDA_CHANNELS = {
    conda-forge: "Community-maintained conda-forge package repository"
    bioconda: "Bioinformatics software channel"
    pytorch: "PyTorch official channel"
    nvidia: "NVIDIA CUDA toolkit channel"
    defaults: "Anaconda default channels"
    nodefaults: "Ignore default channels from `.condarc`"
}

const CONDA_CHANNEL_PRIORITIES = {
    strict: "Prefer packages from highest-priority channel containing any version"
    flexible: "Prefer higher-priority channels while falling back for dependency compatibility"
    disabled: "Rank candidates solely by highest version number across channels"
}

const CONDA_CONFIG_KEYS = {
    channels: "Ordered list of Conda channels searched for packages"
    channel_priority: "Channel precedence policy (`strict`, `flexible`, `disabled`)"
    channel_alias: "Base URL prepended to short channel names"
    default_channels: "Channels expanded when `defaults` is present"
    custom_channels: "Mapping of custom channel names to base URLs"
    migrated_custom_channels: "Historical URLs of migrated custom channels"
    override_channels_enabled: "Whether `--override-channels` is permitted"
    allowlist_channels: "Explicit allowlist of permitted Conda channels"
    auto_activate: "Automatically activate `base` environment on shell startup"
    auto_activate_base: "Automatically activate `base` environment on shell startup"
    auto_stack: "Maximum depth of automatic `--stack` activations"
    auto_update_conda: "Automatically update `conda` alongside `conda update`"
    always_yes: "Assume `--yes` on confirmation prompts"
    always_copy: "Copy files instead of hard-linking from package cache"
    always_softlink: "Soft-link files from package cache when possible"
    allow_softlinks: "Allow falling back to soft-links across filesystems"
    changeps1: "Prepend active `(env)` indicator to shell prompt"
    env_prompt: "Template string for active environment prompt prefix"
    envs_dirs: "Directories searched for named Conda environments"
    pkgs_dirs: "Directories used for Conda package caches"
    solver: "Dependency solver backend (`libmamba` or `classic`)"
    ssl_verify: "TLS certificate verification (`true`, `false`, or CA bundle path)"
    client_ssl_cert: "Client TLS certificate file path"
    client_ssl_cert_key: "Client TLS private key file path"
    proxy_servers: "HTTP and HTTPS proxy URL mapping"
    remote_connect_timeout_secs: "HTTP connection timeout in seconds"
    remote_read_timeout_secs: "HTTP read timeout in seconds"
    remote_max_retries: "Maximum HTTP retry attempts"
    local_repodata_ttl: "Repodata cache TTL in seconds (`1` uses HTTP Cache-Control)"
    repodata_fns: "Repodata filenames queried in order (e.g. `current_repodata.json`, `repodata.json`)"
    repodata_threads: "Thread pool size for repodata fetching and parsing"
    fetch_threads: "Thread pool size for parallel package archive downloads"
    verify_threads: "Thread pool size for package integrity verification"
    execute_threads: "Thread pool size for package extraction and linking"
    safety_checks: "Package verification level (`enabled`, `warn`, `disabled`)"
    extra_safety_checks: "Verify SHA-256 checksums of extracted package members"
    path_conflict: "File conflict policy (`clobber`, `warn`, `prevent`)"
    pip_interop_enabled: "Allow solver to account for pip-installed distributions"
    report_errors: "Prompt or send crash reports automatically"
    show_channel_urls: "Display channel names in `conda list` and transaction tables"
    shortcuts: "Create OS Start Menu / desktop shortcuts on package install"
    subdir: "Target platform subdirectory override (e.g. `linux-64`, `osx-arm64`)"
    subdirs: "Ordered platform subdirectories queried by solver"
    track_features: "List of Conda track-features to enable"
    use_only_tar_bz2: "Ignore `.conda` v2 archives and fetch `.tar.bz2` only"
    create_default_packages: "Packages installed automatically into every new environment"
    pinned_packages: "Package version constraints enforced on every environment transaction"
    aggressive_update_packages: "Critical security packages updated on every transaction"
    disallowed_packages: "Package specs prohibited from being installed"
}

# Derive human-friendly Conda environment name + path rows from prefix paths
def conda-prefixes-to-rows [prefixes: list<string>, root_hint?: string]: nothing -> table<name: string, prefix: string, description: string> {
    let norm_root = if ($root_hint | is-not-empty) { $root_hint | path expand } else { "" }
    $prefixes
    | where ($it | str trim | is-not-empty)
    | each {|raw| $raw | str trim | path expand }
    | uniq
    | each {|pfx|
        let parent_base = ($pfx | path dirname | path basename)
        let base_name = ($pfx | path basename)
        let env_name = if ($norm_root | is-not-empty) and ($pfx == $norm_root) {
            "base"
        } else if $parent_base == "envs" {
            $base_name
        } else if ($base_name =~ '^(miniconda|anaconda|miniforge|mambaforge|micromamba|conda)') {
            "base"
        } else {
            $base_name
        }
        {name: $env_name, prefix: $pfx, description: $pfx}
    }
    | uniq-by name
}

# Known Conda/Mamba/Micromamba environments from `~/.conda/environments.txt` and `<root>/envs/*`
@refresh 5sec
def conda-envs [
    --root-prefix(-r): directory                       # Optional Conda/Mamba root prefix override
]: nothing -> table<name: string, prefix: string, description: string> {
    let envs_txt = (
        $env.CONDA_ENVIRONMENTS_TXT?
        | default ($nu.home-dir | path join ".conda/environments.txt")
        | path expand
    )
    let from_txt = if ($envs_txt | path exists) {
        try {
            open --raw $envs_txt
            | lines
            | where {|l| ($l | str trim | is-not-empty) and not ($l | str trim | str starts-with "#") }
        } catch { [] }
    } else {
        []
    }
    let root_candidates = [
        ($root_prefix | default "")
        ($env.MAMBA_ROOT_PREFIX? | default "")
        ($env.CONDA_ROOT? | default "")
        (if ($env.CONDA_EXE? | default "" | is-not-empty) { $env.CONDA_EXE | path dirname | path dirname } else { "" })
        ($nu.home-dir | path join "miniforge3")
        ($nu.home-dir | path join "mambaforge")
        ($nu.home-dir | path join "miniconda3")
        ($nu.home-dir | path join "anaconda3")
        ($nu.home-dir | path join "micromamba")
        ($nu.home-dir | path join ".local/share/mamba")
    ]
    | where ($it | is-not-empty)
    | each { path expand }
    | uniq

    let primary_root = ($root_candidates | where ($it | path exists) | get -o 0 | default "")
    let from_dirs = (
        $root_candidates
        | where ($it | path exists)
        | each {|root|
            let base_entry = if ($root | path join "conda-meta" | path exists) { [$root] } else { [] }
            let envs_dir = ($root | path join "envs")
            let sub_entries = if ($envs_dir | path exists) {
                try {
                    %ls $envs_dir
                    | where type in [dir symlink]
                    | get name
                    | where {|d| ($d | path join "conda-meta" | path exists) }
                } catch { [] }
            } else {
                []
            }
            $base_entry ++ $sub_entries
        }
        | flatten
    )

    let rows = (conda-prefixes-to-rows ($from_txt ++ $from_dirs) $primary_root)
    if ($rows | is-empty) {
        [{name: "base", prefix: "", description: "Base Conda environment"}]
    } else if ("base" in ($rows | get name)) {
        $rows
    } else {
        [{name: "base", prefix: "", description: "Base Conda environment"}] ++ $rows
    }
}

# Installed Conda packages read directly from `<prefix>/conda-meta/*.json`
@refresh 10sec
def conda-installed [
    --name(-n): string                                 # Target environment name
    --prefix(-p): directory                            # Target environment prefix path
    --root-prefix(-r): directory                       # Optional Conda/Mamba root prefix override
]: nothing -> table<name: string, description: string> {
    let target_prefix = if ($prefix | is-not-empty) {
        $prefix | path expand
    } else if ($name | is-not-empty) {
        let matched = (
            conda-envs --root-prefix $root_prefix
            | where name == $name
            | get -o 0.prefix
            | default ""
        )
        $matched
    } else {
        $env.CONDA_PREFIX? | default ""
    }
    if ($target_prefix | is-empty) or not ($target_prefix | path join "conda-meta" | path exists) {
        return []
    }
    try {
        %ls ($target_prefix | path join "conda-meta")
        | where ($it.name | str ends-with ".json")
        | each {|entry|
            let stem = ($entry.name | path basename | str replace --regex '\.json$' '')
            let parsed = ($stem | parse --regex '^(?<pkg>.+)-(?<ver>[^-]+)-(?<build>[^-]+)$' | get -o 0)
            if $parsed != null {
                {name: $parsed.pkg, description: $"($parsed.ver) · ($parsed.build)"}
            }
        }
        | compact
        | uniq-by name
    } catch { [] }
}

# Environment name or filesystem prefix directory (for `activate` and `--clone`)
type conda-env-or-prefix = string@conda-envs.name | directory | string

# Installed Conda package name in the selected environment (open under `--strict`)
type conda-installed-pkg = string@conda-installed.name | string

# Conda platform subdirectory (`linux-64`, `osx-arm64`, `win-64`, `noarch`, ...)
type conda-platform = string@$CONDA_PLATFORMS | string

# Conda `.condarc` configuration key
type conda-config-key = string@$CONDA_CONFIG_KEYS | string

# `KEY=VALUE` environment variable assignment
type conda-kv = [key: string "=" value: text]

# Target environment selector shared across `conda`, `mamba`, and `micromamba`
type conda-target-env = (
    (
        --name(-n): string@conda-envs.name | string    # Name of target environment
        | --prefix(-p): directory                      # Full filesystem path to environment prefix
    )?
)

# Channel selection and priority options shared across `conda`, `mamba`, and `micromamba`
type conda-channel-flags = (
    --channel(-c)*: string@$CONDA_CHANNELS | string    # Additional channel(s) to search for packages
    --override-channels                                # Do not search default or `.condarc` channels
    (
        --strict-channel-priority                      # Prefer packages from highest-priority channel strictly
        | --no-channel-priority                        # Disable channel priority ranking
        | --channel-priority: string@$CONDA_CHANNEL_PRIORITIES # Set channel priority mode (`strict`, `flexible`, `disabled`)
    )?
)

# Output, confirmation, and verbosity options shared across `conda`, `mamba`, and `micromamba`
type conda-output-flags = (
    --json                                             # Report all output as machine-readable JSON
    --quiet(-q)                                        # Do not display progress bars
    --verbose(-v)*                                     # Increase output verbosity (`-v` info, `-vv` debug, `-vvv` trace)
    --yes(-y)                                          # Do not ask for interactive confirmation
    --dry-run                                          # Only display what would have been done
)

# Dependency solver mode options shared across `conda`, `mamba`, and `micromamba`
type conda-solver-flags = (
    (
        --no-deps                                      # Do not install or update transitive dependencies
        | --only-deps                                  # Only install dependencies of the requested specs
    )?
    --no-pin                                           # Ignore pinned package specs
    --exclude-newer: string                            # Exclude packages uploaded after date/timestamp or duration
)

# Package cache cleanup targets shared across `conda`, `mamba`, and `micromamba`
type conda-clean-flags = (
    --all(-a)                                          # Remove index cache, lock files, unused cache packages, and tarballs
    --index-cache(-i)                                  # Remove cached channel `repodata.json` index files
    --packages(-p)                                     # Remove unused extracted packages from writable package caches
    --tarballs(-t)                                     # Remove cached `.tar.bz2` and `.conda` package archives
    --force-pkgs-dirs(-f)                              # Remove all writable package cache directories completely
)

# --- Shared with mamba -----------------------------------------------------------------------------

const MAMBA_LOG_LEVELS = {
    critical: "Log only unrecoverable critical errors"
    error: "Log errors and critical failures"
    warning: "Log warnings and errors"
    info: "Log informational progress messages"
    debug: "Log detailed debugging messages"
    trace: "Log verbose internal trace events"
    off: "Disable all logging output"
}

const MAMBA_SAFETY_CHECKS = {
    enabled: "Abort transaction when package verification fails"
    warn: "Emit warnings on package verification mismatches and continue"
    disabled: "Skip package verification checks"
}

const MAMBA_SHELLS = {
    bash: "Bourne Again SHell"
    posix: "POSIX-compliant shell"
    powershell: "PowerShell"
    "cmd.exe": "Windows Command Prompt"
    xonsh: "Xonsh Python-powered shell"
    zsh: "Z shell"
    fish: "Friendly Interactive SHell"
    csh: "C shell"
    tcsh: "TENEX C shell"
    dash: "Debian Almquist shell"
    nu: "Nushell"
}

const MAMBA_STREAMS = {
    stdin: "Attach standard input stream"
    stdout: "Attach standard output stream"
    stderr: "Attach standard error stream"
}

# Comma-separated stream list for `mamba run --attach`
type mamba-stream-list = list<string@$MAMBA_STREAMS>

# RC configuration file flags
type mamba-rc-flags = (
    --rc-file*: path                                   # Path(s) to `.condarc` / `.mambarc` configuration files
    --no-rc                                            # Do not load any `.condarc` / `.mambarc` configuration files
    --no-env                                           # Do not read `CONDA_*` / `MAMBA_*` configuration environment variables
)

# SSL and repodata network options
type mamba-network-flags = (
    --offline                                          # Work purely from local caches without network connections
    --ssl-verify: bool | path | string                 # Verify TLS certificates (`true`, `false`, or CA bundle path)
    --ssl-no-revoke                                    # Disable TLS certificate revocation checks
    --cacert-path: path                                # Custom CA certificate bundle path
    --repodata-ttl: int                                # Local repodata cache TTL in seconds
    --retry-clean-cache                                # Clean repodata cache and retry on corrupted index failures
)

# Package linking, verification, and transaction options
type mamba-install-flags = (
    --file(-f)*: path                                  # Read package specs from YAML, txt, or `@EXPLICIT` file(s)
    --relocate-prefix: directory                       # Relocation prefix for cross-prefix installs
    --channel-alias: string                            # Base URL prepended to short channel names
    --download-only                                    # Download archives to package cache without linking
    --use-uv                                           # Install `pip:` dependencies in YAML specs using `uv`
    (
        --skip-run-link-scripts                        # Do not execute pre/post-link package scripts
        | --run-link-scripts                           # Execute pre/post-link package scripts
    )?
    (
        --no-py-pin                                    # Do not automatically pin Python minor version
        | --py-pin                                     # Automatically pin installed Python minor version
    )?
    --[no-]pyc                                         # Compile `.py` files to `.pyc` bytecode during linking
    --[no-]allow-uninstall                             # Allow solver to uninstall existing packages to satisfy specs
    --[no-]allow-downgrade                             # Allow solver to downgrade existing packages to satisfy specs
    --exclude-newer-package*: string                   # Per-package upload cutoff (`pkg=YYYY-MM-DD`)
    --[no-]allow-softlinks                             # Allow falling back to soft-links when hard-links fail
    --[no-]always-softlink                             # Always soft-link files instead of hard-linking
    (
        --always-copy(--copy)                          # Always copy files instead of hard-linking
        | --no-always-copy                             # Prefer hard-links over copying
    )?
    --lock-timeout: int                                # Maximum seconds to wait for package cache lock
    --[no-]shortcuts                                   # Create OS desktop / Start Menu shortcuts
    --safety-checks: string@$MAMBA_SAFETY_CHECKS       # Package integrity verification level (`enabled`, `warn`, `disabled`)
    --[no-]extra-safety-checks                         # Verify SHA-256 checksums of all package files
    --[no-]mamba-repodata-parsing                      # Use Mamba's SIMD/fast repodata JSON parser
    --platform: conda-platform                         # Target platform subdir (`linux-64`, `osx-arm64`, ...)
    --category*: string                                # Package categories to install from lockfile
)

# Shared `.condarc` file target selector for `config` subcommands
type mamba-config-path-flags = (
    (
        --system                                       # Operate on the system-wide `.condarc` file
        | --env                                        # Operate on the target environment's `.condarc` file
        | --file: path                                 # Operate on an explicit `.condarc` / `.mambarc` file
    )?
)

# --- micromamba ------------------------------------------------------------------------------------

# Standalone fast C++ package and environment manager for the Conda ecosystem
@global
export extern micromamba [
    --help(-h)                                         # Print help message and exit
    --root-prefix(-r): directory                       # Path to the Micromamba root prefix (`MAMBA_ROOT_PREFIX`)
    ...mamba-rc-flags
    --log-level: string@$MAMBA_LOG_LEVELS              # Set logger verbosity threshold
    --experimental                                     # Enable experimental Micromamba features
]

# Print Micromamba version or help
export extern micromamba [
    (
        --version(-V)                                  # Print Micromamba version and exit
        | --help(-h)                                   # Print help message and exit
    )
]

# Activate an environment by name or prefix path
@example "Activate an environment by name or path" "micromamba activate -p /<path_to_env>"
export extern "micromamba activate" [
    --stack                                            # Activate without first deactivating the current environment
    prefix?: conda-env-or-prefix                       # Environment name or prefix path to activate (default: `base`)
]

# Deactivate the currently active environment
export extern "micromamba deactivate" []

# Store or erase authentication credentials for private Conda hosts
export extern "micromamba auth" []

# Store login credentials for a specific Conda channel host
export extern "micromamba auth login" [
    --username(-u): string                             # Account username for HTTP Basic authentication
    --password(-p): string                             # Account password for HTTP Basic authentication
    --token(-t): string                                # Conda channel authentication token
    --bearer(-b): string                               # HTTP Bearer authentication token
    --password-stdin                                   # Read password from standard input
    --token-stdin                                      # Read Conda token from standard input
    --bearer-stdin                                     # Read Bearer token from standard input
    host: string                                       # Channel host (with optional port and path)
]

# Remove stored login credentials for a host
export extern "micromamba auth logout" [
    --all                                              # Log out from all stored hosts
    host?: string                                      # Channel host to remove credentials for
]

# Clean unused package caches, tarballs, index files, locks, and trash
export extern "micromamba clean" [
    ...conda-clean-flags
    ...conda-output-flags
    --locks(-l)                                        # Remove lock files from package caches
    --trash                                            # Remove `*.mamba_trash` files across all environments
]

# Generate shell completion scripts for Micromamba
export extern "micromamba completion" [
    --shell(-s): string@$MAMBA_SHELLS                  # Target shell type
    shell?: string@$MAMBA_SHELLS                       # Optional positional shell name
]

# Inspect and edit Micromamba / Conda configuration
export extern "micromamba config" [
    ...conda-target-env
    ...conda-output-flags
]

# List active configuration values
export extern "micromamba config list" [
    ...conda-target-env
    ...conda-output-flags
    --sources(-s)                                      # Show which configuration source defined each setting
    --all(-a)                                          # Include default/unset configuration parameters
    --descriptions(-d)                                 # Show short parameter descriptions
    --long-descriptions(-l)                            # Show detailed parameter descriptions
    --groups(-g)                                       # Group configuration parameters by category
    ...configs: conda-config-key                       # Optional configuration key(s) to display
]

# Show ordered configuration file and environment sources
export extern "micromamba config sources" [
    ...conda-target-env
    ...conda-output-flags
]

# Describe configuration keys and their types/defaults
export extern "micromamba config describe" [
    --long-descriptions(-l)                            # Show full parameter descriptions
    --groups(-g)                                       # Group configuration parameters by category
    ...configs: conda-config-key                       # Optional configuration key(s) to describe
]

# Print the resolved `.condarc` / `.mambarc` path for the chosen scope
export extern "micromamba config path" [
    ...conda-target-env
    ...conda-output-flags
    ...mamba-config-path-flags
]

# Read a single configuration key from an RC file
export extern "micromamba config get" [
    ...conda-target-env
    ...conda-output-flags
    ...mamba-config-path-flags
    key: conda-config-key                              # Configuration key to read
]

# Set a scalar configuration key in an RC file
export extern "micromamba config set" [
    ...conda-target-env
    ...conda-output-flags
    ...mamba-config-path-flags
    key: conda-config-key                              # Configuration key to set
    value: string                                      # Value to write
]

# Delete a configuration key and all its values from an RC file
export extern "micromamba config remove-key" [
    ...conda-target-env
    ...conda-output-flags
    ...mamba-config-path-flags
    key: conda-config-key                              # Configuration key to remove
]

# Remove a specific item from a list configuration key
export extern "micromamba config remove" [
    ...conda-target-env
    ...conda-output-flags
    ...mamba-config-path-flags
    key: conda-config-key                              # List configuration key (e.g. `channels`)
    value: string                                      # Element value to remove
]

# Append a value to the end of a list configuration key
export extern "micromamba config append" [
    ...conda-target-env
    ...conda-output-flags
    ...mamba-config-path-flags
    key: conda-config-key                              # List configuration key (e.g. `channels`)
    value: string                                      # Element value to append
]

# Prepend a value to the beginning of a list configuration key
export extern "micromamba config prepend" [
    ...conda-target-env
    ...conda-output-flags
    ...mamba-config-path-flags
    key: conda-config-key                              # List configuration key (e.g. `channels`)
    value: string                                      # Element value to prepend
]

# Helper commands supporting `conda/constructor` self-extracting installers
export extern "micromamba constructor" [
    --prefix(-p): directory                            # Target prefix containing `pkgs/` to extract or populate
    --extract-conda-pkgs                               # Extract `.conda` / `.tar.bz2` archives listed in `<prefix>/pkgs/urls`
    --extract-tarball                                  # Read binary tarball from stdin and extract into `<prefix>`
]

# Create a new environment and install the requested packages
@example "Create a new environment at a specific path, installing named packages into it" "micromamba create -p /<path_to_env> <python_3_11_numpy>"
export extern "micromamba create" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-solver-flags
    ...conda-output-flags
    ...mamba-network-flags
    ...mamba-install-flags
    --clone: conda-env-or-prefix                       # Existing environment name or path to clone
    ...specs: string                                   # Package MatchSpecs to install into the new environment
]

# Manage Micromamba environments (`create`, `export`, `list`, `remove`, `update`, `config`)
export extern "micromamba env" [
    ...conda-target-env
    ...conda-output-flags
]

# Create an environment from a YAML or package specification
export extern "micromamba env create" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-solver-flags
    ...conda-output-flags
    ...mamba-network-flags
    ...mamba-install-flags
    ...specs: string                                   # Optional package MatchSpecs
]

# Export an environment to YAML, JSON, or `@EXPLICIT` URLs
export extern "micromamba env export" [
    ...conda-target-env
    ...conda-output-flags
    --explicit(-e)                                     # Emit `@EXPLICIT` package archive URLs instead of YAML
    (
        --no-md5                                       # Omit `#<md5>` digests in explicit or pinned output
        | --md5                                        # Include MD5 digests
    )?
    (
        --no-build(--no-builds)                        # Omit build strings from exported specs
        | --build                                      # Include build strings in exported specs
    )?
    --channel-subdir                                   # Prefix specs with `<channel>/<subdir>::`
    --from-history                                     # Export only explicitly requested specs from history
]

# List all known environments
export extern "micromamba env list" [
    ...conda-target-env
    ...conda-output-flags
]

# Remove an entire environment and unregister its prefix
export extern "micromamba env remove" [
    ...conda-target-env
    ...conda-output-flags
    (
        --skip-run-link-scripts                        # Do not execute pre/post-unlink scripts
        | --run-link-scripts                           # Execute pre/post-unlink scripts
    )?
]

# Update an environment from an `environment.yml` specification file
export extern "micromamba env update" [
    ...conda-target-env
    ...conda-output-flags
    --file(-f)*: path                                  # Environment YAML specification file(s)
    --prune                                            # Remove installed packages absent from the environment file
    --platform: conda-platform                         # Target platform subdir override
    (
        --skip-run-link-scripts                        # Do not execute pre/post-link scripts
        | --run-link-scripts                           # Execute pre/post-link scripts
    )?
]

# Configure persistent environment settings
export extern "micromamba env config" [
    ...conda-target-env
    ...conda-output-flags
]

# Manage persistent environment variables activated with an environment
export extern "micromamba env config vars" []

# List persistent environment variables of an environment
export extern "micromamba env config vars list" [
    ...conda-target-env
    ...conda-output-flags
]

# Set persistent `KEY=VALUE` environment variables on an environment
export extern "micromamba env config vars set" [
    ...conda-target-env
    ...conda-output-flags
    ...vars: conda-kv                                  # `KEY=VALUE` environment variable assignments
]

# Unset persistent environment variables from an environment
export extern "micromamba env config vars unset" [
    ...conda-target-env
    ...conda-output-flags
    ...keys: string                                    # Environment variable names to unset
]

# Display configuration, prefix, cache, and platform details about Micromamba
export extern "micromamba info" [
    ...conda-target-env
    ...conda-output-flags
    --licenses                                         # Print bundled open-source software licenses
    --base                                             # Print the root/base environment prefix path
    --envs(-e)                                         # List all known environments
]

# Initialize shell startup files for Micromamba activation
export extern "micromamba init" [
    ...conda-output-flags
    --shell(-s): string@$MAMBA_SHELLS                  # Shell to initialize
    --all                                              # Initialize all detected shells
    (
        --user                                         # Modify current user's shell rc file
        | --no-user                                    # Do not modify user's shell rc file
        | --system                                     # Modify system-wide shell rc file
    )?
    --reverse                                          # Remove Micromamba initialization blocks from shell rc files
    ...shells: string@$MAMBA_SHELLS                    # Positional shell name(s) to initialize
]

# Install packages into an active or specified environment
@example "Install packages into the currently active environment" "micromamba install <scipy_pandas>"
export extern "micromamba install" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-solver-flags
    ...conda-output-flags
    ...mamba-network-flags
    ...mamba-install-flags
    --freeze-installed                                 # Keep already-installed packages fixed at their current versions
    --force-reinstall                                  # Reinstall requested packages even if already present
    --revision: int                                    # Revert environment to the specified history revision
    ...specs: string                                   # Package MatchSpecs to install
]

# List packages installed in an environment
export extern "micromamba list" [
    ...conda-target-env
    ...conda-output-flags
    --full-name(-f)                                    # Match `<regex>` only against full package names (`^<regex>$`)
    --no-pip                                           # Omit packages installed solely via `pip`
    --reverse                                          # List packages in reverse alphabetical order
    --explicit                                         # Emit `@EXPLICIT` package URLs
    --md5                                              # Append `#<md5>` checksums when `--explicit` is given
    --sha256                                           # Append `#<sha256>` checksums when `--explicit` is given
    --canonical(-c)                                    # Emit canonical package distribution names only
    --export(-e)                                       # Emit machine-readable `pkg=version=build` lines
    --revisions                                        # List the revision history of the environment
    regex?: string                                     # Optional regular expression filtering package names
]

# Extract, compress, or transmute `.conda` and `.tar.bz2` package archives
export extern "micromamba package" [
    ...conda-output-flags
]

# Extract a `.conda` or `.tar.bz2` archive into a directory
export extern "micromamba package extract" [
    ...conda-output-flags
    archive: path                                      # `.conda` or `.tar.bz2` archive to extract
    dest: directory                                    # Destination folder
]

# Compress a package directory into a `.conda` or `.tar.bz2` archive
export extern "micromamba package compress" [
    ...conda-output-flags
    --compression-level(-c): int                       # Compression level (`0-9` for `.tar.bz2`, `1-22` for `.conda`)
    --compression-threads: int                         # Zstandard worker threads for `.conda` compression
    folder: directory                                  # Unpacked package directory to compress
    dest: path                                         # Output `.conda` or `.tar.bz2` archive path
]

# Convert a package archive between `.tar.bz2` and `.conda` v2 formats
export extern "micromamba package transmute" [
    ...conda-output-flags
    --compression-level(-c): int                       # Compression level (`0-9` for `.tar.bz2`, `1-22` for `.conda`)
    --compression-threads: int                         # Zstandard worker threads for `.conda` compression
    infile: path                                       # Input `.tar.bz2` or `.conda` archive to convert
]

# Show, inspect, or stop detached processes spawned via `micromamba run -d`
export extern "micromamba ps" []

# List running `micromamba run` background processes
export extern "micromamba ps list" []

# Terminate a running `micromamba run` process by PID or process label
export extern "micromamba ps stop" [
    pid_or_name: int@processes | string                # Process ID or `--label` name to stop
]

# Remove packages from an environment
export extern "micromamba remove(uninstall)" [
    ...conda-target-env
    ...conda-output-flags
    --all(-a)                                          # Remove all packages in the environment
    --force(-f)                                        # Force package removal without dependency consistency checks
    --[no-]prune-deps                                  # Prune orphaned dependencies (enabled by default)
    (
        --skip-run-link-scripts                        # Do not execute pre/post-unlink scripts
        | --run-link-scripts                           # Execute pre/post-unlink scripts
    )?
    ...specs: conda-installed-pkg                      # Installed package name(s) to remove
]

# Query package dependencies, reverse dependents, and channel metadata
export extern "micromamba repoquery" []

# Search for packages matching a query across channels or local prefix
export extern "micromamba repoquery search" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-output-flags
    ...mamba-network-flags
    --tree(-t)                                         # Format output as a tree
    --pretty                                           # Display detailed single-package summary view
    --local                                            # Query installed environment packages instead of remote channels
    --platform: conda-platform                         # Target platform subdir to search
    ...specs: string                                   # Package glob or MatchSpec query
]

# List packages that require the queried package (`whoneeds`)
export extern "micromamba repoquery whoneeds" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-output-flags
    ...mamba-network-flags
    --tree(-t)                                         # Format reverse dependents as a tree
    --remote                                           # Query remote channels instead of installed prefix
    --platform: conda-platform                         # Target platform subdir to query
    ...specs: conda-installed-pkg                      # Package name or MatchSpec to inspect
]

# List dependencies of the queried package (`depends`)
@example "Query tree-like dependencies of a package" "micromamba repoquery depends -t <package_name>"
export extern "micromamba repoquery depends" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-output-flags
    ...mamba-network-flags
    --tree(-t)                                         # Format dependencies as a tree
    --recursive                                        # Show transitive dependencies recursively
    --remote                                           # Query remote channels instead of installed prefix
    --platform: conda-platform                         # Target platform subdir to query
    ...specs: conda-installed-pkg                      # Package name or MatchSpec to inspect
]

# Run an executable inside an environment
@options-first
@example "Run a command inside an environment without activating it in the shell" "micromamba run -p /<path_to_env> <pytest_tests>"
export extern "micromamba run" [
    ...conda-target-env
    --attach(-a): mamba-stream-list                    # Comma-separated streams to attach (`stdin`, `stdout`, `stderr`)
    --cwd: directory                                   # Working directory to run the command in
    --detach(-d)                                       # Detach the spawned process from the terminal
    --clean-env                                        # Start with a clean environment before activating prefix
    --env(-e)*: string                                 # Pass environment variable (`VAR` or `VAR=VALUE`)
    --label: string                                    # Custom process label for `micromamba ps`
    executable: string                                 # Executable command to run
    ...args: string                                    # Arguments passed directly to the executable
]

# Search for packages across channels (equivalent to `repoquery search`)
@example "Search for packages in channels or current environment" "micromamba search <package_name>"
export extern "micromamba search" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-output-flags
    ...mamba-network-flags
    --tree(-t)                                         # Format output as a tree
    --pretty                                           # Display detailed single-package summary view
    --local                                            # Search installed prefix instead of remote channels
    --platform: conda-platform                         # Target platform subdir to search
    ...specs: string                                   # Package glob or MatchSpec query
]

# Update the `micromamba` binary itself from configured Conda channels
export extern "micromamba self-update" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-solver-flags
    ...conda-output-flags
    ...mamba-network-flags
    ...mamba-install-flags
    --version: string                                  # Install a specific `micromamba` version
]

# Start Micromamba's local REST / RPC solver server
export extern "micromamba server" [
    ...conda-output-flags
    --port(-p): int                                    # TCP port on which to listen
    --host: string                                     # Bind address or hostname
]

# Generate shell initialization/activation scripts or launch an activated subshell
export extern "micromamba shell" [
    ...conda-target-env
    ...conda-output-flags
    --shell(-s): string@$MAMBA_SHELLS                  # Target shell type
    --stack                                            # Stack environment on top of current `PATH`
    prefix_or_name?: conda-env-or-prefix               # Environment name or prefix path to launch shell in
]

# Add Micromamba initialization snippet to shell startup files
export extern "micromamba shell init" [
    ...conda-output-flags
    --shell(-s): string@$MAMBA_SHELLS                  # Target shell type
    root_prefix?: directory                            # Optional root prefix positional path
]

# Remove Micromamba initialization snippet from shell startup files
export extern "micromamba shell deinit" [
    ...conda-output-flags
    --shell(-s): string@$MAMBA_SHELLS                  # Target shell type
    root_prefix?: directory                            # Optional root prefix positional path
]

# Restore Micromamba initialization snippet in shell startup files
export extern "micromamba shell reinit" [
    ...conda-output-flags
]

# Emit Micromamba shell hook script for evaluating in the current shell
export extern "micromamba shell hook" [
    ...conda-output-flags
    --shell(-s): string@$MAMBA_SHELLS                  # Target shell type
    root_prefix?: directory                            # Optional root prefix positional path
]

# Emit shell code to activate an environment
export extern "micromamba shell activate" [
    ...conda-target-env
    ...conda-output-flags
    --shell(-s): string@$MAMBA_SHELLS                  # Target shell type
    --stack                                            # Stack environment without deactivating current env
    prefix_or_name?: conda-env-or-prefix               # Environment name or prefix path
]

# Emit shell code to reactivate the current environment
export extern "micromamba shell reactivate" [
    ...conda-output-flags
    --shell(-s): string@$MAMBA_SHELLS                  # Target shell type
]

# Emit shell code to deactivate the active environment
export extern "micromamba shell deactivate" [
    ...conda-output-flags
    --shell(-s): string@$MAMBA_SHELLS                  # Target shell type
]

# Enable Windows long-path registry support
export extern "micromamba shell enable_long_path_support" [
    ...conda-output-flags
]

# Update installed packages in an environment to newer compatible versions
export extern "micromamba update(upgrade)" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-solver-flags
    ...conda-output-flags
    ...mamba-network-flags
    ...mamba-install-flags
    --[no-]prune-deps                                  # Prune orphaned dependencies (enabled by default)
    --all(-a)                                          # Update all installed packages in the environment
    ...specs: conda-installed-pkg                      # Installed package name(s) to update
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
