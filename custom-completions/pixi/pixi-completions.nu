# Completions for pixi, the fast Conda & PyPI workspace and global tool manager, in the completion language.
# Load with `use pixi-completions.nu *`.

const PIXI_COLORS = {
    auto: "Color logs only when connected to a terminal (default)"
    always: "Always emit colored logs"
    never: "Never emit colored logs"
}

const PIXI_PLATFORMS = {
    linux-64: "64-bit x86 Linux"
    linux-aarch64: "64-bit ARM Linux (aarch64)"
    linux-ppc64le: "64-bit Little-Endian PowerPC Linux"
    linux-riscv64: "64-bit RISC-V Linux"
    linux-s390x: "IBM Z (s390x) Linux"
    osx-arm64: "Apple Silicon macOS (arm64)"
    osx-64: "64-bit Intel macOS (x86_64)"
    win-64: "64-bit x86 Windows"
    win-arm64: "64-bit ARM Windows"
    noarch: "Platform-independent architecture"
}

const PIXI_SHELLS = {
    bash: "Bourne Again SHell"
    zsh: "Z shell"
    fish: "Friendly Interactive SHell"
    nushell: "Nushell"
    powershell: "PowerShell"
    xonsh: "Xonsh Python-powered shell"
    cmd: "Windows Command Prompt"
    elvish: "Elvish shell"
}

const PIXI_MANIFEST_FORMATS = {
    pixi: "Standard `pixi.toml` manifest"
    pyproject: "PEP 621 `pyproject.toml` manifest with `[tool.pixi]`"
    mojoproject: "Modular `mojoproject.toml` manifest"
    pep723: "Inline PEP 723 script metadata block"
    conda-script: "Inline `/// conda-script` metadata block"
}

const PIXI_SCM_HOSTS = {
    github: "GitHub `.gitattributes` linguist rules"
    gitlab: "GitLab `.gitattributes` rules"
    codeberg: "Codeberg `.gitattributes` rules"
}

const PIXI_IMPORT_FORMATS = {
    conda-env: "Conda `environment.yml` specification"
    pypi-txt: "Pip `requirements.txt` file"
}

const PIXI_SORT_BY = {
    name: "Sort packages alphabetically by name (default)"
    size: "Sort packages by installed size"
    kind: "Sort packages by ecosystem (`conda` vs `pypi`)"
}

const PIXI_GLOBAL_SORT_BY = {
    name: "Sort packages alphabetically by name (default)"
    size: "Sort packages by installed size"
}

const PIXI_LIST_FIELDS = {
    arch: "CPU architecture"
    build: "Build string"
    build-number: "Numeric build number"
    constrains: "Package version constraints"
    depends: "Runtime package dependencies"
    file-name: "Archive filename"
    is-editable: "Whether PyPI package is installed editable"
    kind: "Package ecosystem (`conda` or `pypi`)"
    license: "SPDX license expression"
    license-family: "Broad license family"
    md5: "MD5 archive digest"
    name: "Package name"
    noarch: "Noarch package type"
    platform: "Target OS platform"
    requested-spec: "Explicitly requested manifest spec"
    sha256: "SHA-256 archive digest"
    size: "Installed or archive size"
    source: "Channel URL or PyPI index source"
    subdir: "Conda channel subdirectory"
    timestamp: "Package build timestamp"
    track-features: "Tracked conda features"
    url: "Download URL"
    version: "Resolved package version"
}

const PIXI_KEYRING_PROVIDERS = {
    disabled: "Do not query keyring for PyPI credentials"
    subprocess: "Query external `keyring` executable for PyPI credentials"
}

const PIXI_PINNING_STRATEGIES = {
    semver: "Pin according to semantic versioning compatibility (default)"
    minor: "Pin to compatible minor version (`>=X.Y,<X.Y+1`)"
    major: "Pin to compatible major version (`>=X,<X+1`)"
    latest-up: "Allow any version greater than or equal to resolved (`>=X.Y.Z`)"
    exact-version: "Pin to exact resolved version (`==X.Y.Z`)"
    no-pin: "Write `*` without version constraint"
}

const PIXI_TLS_ROOT_CERTS = {
    native: "Load root certificates from the operating system trust store"
    webpki: "Use bundled Mozilla WebPKI root certificates"
    all: "Combine native OS and bundled WebPKI root certificates"
}

const PIXI_PREVIEW_FLAGS = {
    pixi-build: "Enable experimental `pixi-build` source package backends"
}

const PIXI_S3_ADDRESSING = {
    virtual-host: "Bucket name in hostname (`bucket.s3.amazonaws.com`)"
    path: "Bucket name in URL path (`s3.amazonaws.com/bucket`)"
}

const PIXI_CHANNELS = {
    conda-forge: "Community-driven conda-forge package channel"
    bioconda: "Bioinformatics conda package channel"
    pytorch: "PyTorch conda package channel"
    nvidia: "NVIDIA CUDA conda package channel"
    defaults: "Anaconda default channels"
    "https://conda.modular.com/max": "Modular MAX and Mojo channel"
    "https://conda.modular.com/max-nightly": "Modular MAX and Mojo nightly channel"
}

const PIXI_CONFIG_KEYS = {
    default-channels: "Default list of conda channels for new workspaces"
    authentication-override-file: "Custom path to authentication credentials JSON"
    tls-no-verify: "Disable TLS certificate verification"
    tls-root-certs: "TLS root certificate store (`native`, `webpki`, `all`)"
    mirrors: "Channel mirror URL redirection map"
    change-ps1: "Modify shell prompt (`PS1`) when activating environments"
    force-activate: "Bypass environment activation script cache"
    pinning-strategy: "Default dependency version pinning strategy for `pixi add`"
    detached-environments: "Store `.pixi/envs` outside workspace directories"
    "pypi-config.index-url": "Default PyPI base index URL"
    "pypi-config.extra-index-urls": "Additional PyPI package index URLs"
    "pypi-config.keyring-provider": "Keyring credential lookup mode (`disabled` or `subprocess`)"
    "pypi-config.allow-insecure-host": "PyPI hosts allowed without TLS verification"
    "concurrency.solves": "Maximum concurrent environment solves"
    "concurrency.downloads": "Maximum concurrent package downloads"
    "repodata-config.disable-jlap": "Disable JLAP incremental repodata patching"
    "repodata-config.disable-bzip2": "Disable `.json.bz2` repodata downloads"
    "repodata-config.disable-zstd": "Disable `.json.zst` repodata downloads"
    "repodata-config.disable-sharded": "Disable CEP-16 sharded repodata fetching"
    "experimental.use-environment-activation-cache": "Cache environment activation variables"
}

# Resolve the workspace manifest directory from `--manifest-path` or by walking upwards
def pixi-find-root [manifest_path?: path]: nothing -> any {
    if ($manifest_path | is-not-empty) {
        let p = ($manifest_path | path expand)
        if ($p | path type) == file {
            return ($p | path dirname)
        } else if ($p | path exists) {
            return $p
        }
    }
    mut dir = ($env.PWD | path expand)
    loop {
        for f in [pixi.toml mojoproject.toml pyproject.toml] {
            if ($dir | path join $f | path exists) { return $dir }
        }
        let parent = ($dir | path dirname)
        if $parent == $dir { return null }
        $dir = $parent
    }
}

# Read unified Pixi manifest tables from `pixi.toml`, `mojoproject.toml`, or `pyproject.toml` (`[tool.pixi]`)
def pixi-manifest [manifest_path?: path]: nothing -> record {
    let root = (pixi-find-root $manifest_path)
    if $root == null { return {} }
    if ($manifest_path | is-not-empty) and (($manifest_path | path expand | path type) == file) {
        let file = ($manifest_path | path expand)
        let doc = (try { open $file } catch { {} })
        if ($file | path basename) == "pyproject.toml" {
            return (($doc | get -o tool.pixi | default {}) | merge {pyproject_root: $doc})
        }
        return $doc
    }
    for f in [pixi.toml mojoproject.toml] {
        let fp = ($root | path join $f)
        if ($fp | path exists) {
            return (try { open $fp } catch { {} })
        }
    }
    let py = ($root | path join pyproject.toml)
    if ($py | path exists) {
        let doc = (try { open $py } catch { {} })
        return (($doc | get -o tool.pixi | default {}) | merge {pyproject_root: $doc})
    }
    {}
}

# Format a Pixi task entry (string or record) into a concise 1-line description
def pixi-describe-task [entry: any, scope: string]: nothing -> string {
    let kind = ($entry | describe)
    if $kind == string {
        $"($scope) · ($entry)"
    } else if ($kind =~ '^record') {
        let desc = ($entry | get -o description | default "")
        let cmd = ($entry | get -o cmd | default "")
        let deps = ($entry | get -o depends-on | default [])
        if ($desc | is-not-empty) {
            $"($scope) · ($desc)"
        } else if ($cmd | is-not-empty) {
            $"($scope) · ($cmd | into string)"
        } else if ($deps | is-not-empty) {
            $"($scope) · depends-on: ($deps | each { into string } | str join ', ')"
        } else {
            $"($scope) task"
        }
    } else {
        $"($scope) task"
    }
}

# Tasks defined in `pixi.toml` or `pyproject.toml` (`[tasks]`, `[feature.*.tasks]`, `[target.*.tasks]`)
@refresh --watch [pixi.toml pyproject.toml]
def pixi-tasks [--manifest-path(-m): path]: nothing -> table<name: string, description: string> {
    let doc = (pixi-manifest $manifest_path)
    let top = (
        $doc
        | get -o tasks
        | default {}
        | transpose name spec
        | each {|t| {name: $t.name, description: (pixi-describe-task $t.spec "workspace")} }
    )
    let feat = (
        $doc
        | get -o feature
        | default {}
        | transpose fname fcfg
        | each {|f|
            $f.fcfg
            | get -o tasks
            | default {}
            | transpose name spec
            | each {|t| {name: $t.name, description: (pixi-describe-task $t.spec $"feature:($f.fname)")} }
        }
        | flatten
    )
    let targ = (
        $doc
        | get -o target
        | default {}
        | transpose tname tcfg
        | each {|tg|
            $tg.tcfg
            | get -o tasks
            | default {}
            | transpose name spec
            | each {|t| {name: $t.name, description: (pixi-describe-task $t.spec $"target:($tg.tname)")} }
        }
        | flatten
    )
    ($top ++ $feat ++ $targ) | uniq-by name
}

# Environments declared in `pixi.toml` or `pyproject.toml` (`[environments]` / `[tool.pixi.environments]`)
@refresh --watch [pixi.toml pyproject.toml]
def pixi-environments [--manifest-path(-m): path]: nothing -> table<name: string, description: string> {
    let doc = (pixi-manifest $manifest_path)
    let envs = (
        $doc
        | get -o environments
        | default {}
        | transpose name cfg
        | each {|e|
            let kind = ($e.cfg | describe)
            let feats = if ($kind =~ '^list') {
                $e.cfg | str join ", "
            } else if ($kind =~ '^record') {
                $e.cfg | get -o features | default [] | str join ", "
            } else {
                ""
            }
            let desc = if ($feats | is-not-empty) { $"features: ($feats)" } else { "workspace environment" }
            {name: $e.name, description: $desc}
        }
    )
    if ("default" in ($envs | get -o name | default [])) {
        $envs
    } else {
        [{name: "default", description: "Default workspace environment"}] ++ $envs
    }
}

# Features declared in `pixi.toml` or `pyproject.toml` (`[feature.*]` / `[tool.pixi.feature.*]`)
@refresh --watch [pixi.toml pyproject.toml]
def pixi-features [--manifest-path(-m): path]: nothing -> table<name: string, description: string> {
    let doc = (pixi-manifest $manifest_path)
    let pixi_feats = (
        $doc
        | get -o feature
        | default {}
        | transpose name cfg
        | each {|f| {name: $f.name, description: "workspace feature"} }
    )
    let py_groups = (
        $doc
        | get -o pyproject_root.dependency-groups
        | default {}
        | transpose name _
        | each {|g| {name: $g.name, description: "pyproject dependency-group"} }
    )
    ($pixi_feats ++ $py_groups) | uniq-by name
}

# Dependencies declared in `pixi.toml` or `pyproject.toml`
@refresh --watch [pixi.toml pyproject.toml]
def pixi-dependencies [--manifest-path(-m): path]: nothing -> table<name: string, description: string> {
    let doc = (pixi-manifest $manifest_path)
    let conda_deps = (
        $doc | get -o dependencies | default {} | transpose name ver
        | each {|d| {name: $d.name, description: $"conda · ($d.ver | into string)"} }
    )
    let pypi_deps = (
        $doc | get -o pypi-dependencies | default {} | transpose name ver
        | each {|d| {name: $d.name, description: $"pypi · ($d.ver | into string)"} }
    )
    let feat_deps = (
        $doc | get -o feature | default {} | transpose fname fcfg
        | each {|f|
            let c = ($f.fcfg | get -o dependencies | default {} | transpose name _ | each {|d| {name: $d.name, description: $"conda · feature:($f.fname)"} })
            let p = ($f.fcfg | get -o pypi-dependencies | default {} | transpose name _ | each {|d| {name: $d.name, description: $"pypi · feature:($f.fname)"} })
            $c ++ $p
        }
        | flatten
    )
    ($conda_deps ++ $pypi_deps ++ $feat_deps) | uniq-by name
}

# The channels of the workspace manifest, then the common ones.
@refresh --watch [pixi.toml pyproject.toml]
def pixi-channels [--manifest-path(-m): path]: nothing -> table<name: string, description: string> {
    let doc = (pixi-manifest $manifest_path)
    let configured = (
        $doc.workspace?.channels? | default ($doc.project?.channels? | default [])
        | each {|ch| if ($ch | describe) =~ '^record' { $ch.channel? | default '' } else { $ch | into string } }
        | where $it != ''
        | each {|ch| {name: $ch, description: "channel of the workspace"} }
    )
    $configured ++ ($PIXI_CHANNELS | transpose name description) | uniq-by name
}

# Global environments declared in `$PIXI_HOME/manifests/pixi-global.toml` (`~/.pixi/manifests/pixi-global.toml`)
@refresh 10sec
def pixi-global-envs []: nothing -> table<name: string, description: string> {
    let home = ($env.PIXI_HOME? | default ($nu.home-dir | path join ".pixi") | path expand)
    let manifest = ($home | path join "manifests/pixi-global.toml")
    if not ($manifest | path exists) { return [] }
    try {
        open $manifest
        | get -o envs
        | default {}
        | transpose name cfg
        | each {|e|
            let deps = ($e.cfg | get -o dependencies | default {} | columns | str join ", ")
            {name: $e.name, description: (if ($deps | is-not-empty) { $"packages: ($deps)" } else { "global env" })}
        }
    } catch { [] }
}

# Open platform / conda subdir (`linux-64`, `osx-arm64`, ..., or custom workspace platform name)
type pixi-platform = string@$PIXI_PLATFORMS | string

# Open workspace environment name
type pixi-env-name = string@pixi-environments.name | string

# Open workspace feature name
type pixi-feature-name = string@pixi-features.name | string

# Open workspace dependency / package spec
type pixi-package-spec = string@pixi-dependencies.name | path | string

# Open task name for `pixi task`
type pixi-task-name = string@pixi-tasks.name | string

# Open global environment name
type pixi-global-env = string@pixi-global-envs.name | string

# Open channel name or URL
type pixi-channel = string@pixi-channels.name | string

# Open configuration key
type pixi-config-key = string@$PIXI_CONFIG_KEYS | string

# `KEY=VALUE` pair (used for `--env`, `--variant`, `--package`, `expose` mappings)
type pixi-kv = [key: string "=" value: text]

# Binary expose mapping (`exposed=executable` or `executable`)
type pixi-expose-mapping = [exposed: string "=" executable: string] | string

# Shared workspace selector flags (`--manifest-path` vs `--workspace`)
type pixi-workspace-flags = (
    (
        --manifest-path(-m): path                      # Path to `pixi.toml`, `pyproject.toml`, or workspace directory
        | --workspace(-w): string                      # Name of a registered workspace
    )?
)

# Shared workspace or PEP 723 script selector flags (`--manifest-path`, `--workspace`, or `--script`)
type pixi-script-workspace-flags = (
    (
        --manifest-path(-m): path                      # Path to `pixi.toml`, `pyproject.toml`, or workspace directory
        | --workspace(-w): string                      # Name of a registered workspace
        | --script(-s): path                           # Path to a script containing PEP 723 or `conda-script` metadata
    )?
)

# Shared configuration source flags
type pixi-config-source-flags = (
    --no-config                                        # Do not load user or system configuration files
    --config(-C)*: path                                # Additional Pixi configuration file(s) to load
)

# Shared network, auth, concurrency, and solver runtime configuration flags
type pixi-runtime-config-flags = (
    --tls-no-verify                                    # Do not verify server TLS certificates
    --tls-root-certs: string@$PIXI_TLS_ROOT_CERTS      # Root certificate store (`native`, `webpki`, or `all`)
    --auth-file: path                                  # Path to JSON file storing authentication credentials
    --pypi-keyring-provider: string@$PIXI_KEYRING_PROVIDERS # Keyring mode for PyPI credentials (`disabled` or `subprocess`)
    --concurrent-solves: int                           # Maximum number of concurrent environment solves
    --concurrent-downloads: int                        # Maximum number of concurrent package downloads
    --pinning-strategy: string@$PIXI_PINNING_STRATEGIES # Default version pinning strategy
    --run-post-link-scripts                            # Allow running conda post-link scripts
    --use-environment-activation-cache                 # Reuse cached environment activation variables
)

# Shared lockfile usage flags (`--frozen` / `--locked`)
type pixi-lock-usage-flags = (
    --frozen                                           # Install from lockfile as-is without updating (`PIXI_FROZEN`)
    --locked                                           # Abort if `pixi.lock` is out of date with the manifest (`PIXI_LOCKED`)
)

# Shared lockfile + no-install flags
type pixi-lock-update-flags = (
    ...pixi-lock-usage-flags
    --no-install                                       # Update `pixi.lock` without modifying `.pixi/envs` (`PIXI_NO_INSTALL`)
    --no-lockfile-update                               # Deprecated: skip lockfile updates
)

# Shared lock, install, and `--as-is` flags for `run`, `shell`, and `shell-hook`
type pixi-lock-and-install-flags = (
    ...pixi-lock-update-flags
    --as-is                                            # Shorthand for `--no-install --frozen`
)

# Shared git dependency revision flags
type pixi-git-flags = (
    --git(-g): string                                  # Git repository URL for a VCS dependency
    (
        --branch: string                               # Git branch to check out (requires `--git`)
        | --tag: string                                # Git tag to check out (requires `--git`)
        | --rev: string                                # Git commit revision to check out (requires `--git`)
    )?
    --subdirectory: string                             # Subdirectory inside the git repository (requires `--git`)
)

# Shared `pixi config` scope flags
type pixi-config-scope-flags = (
    (
        --local(-l)                                    # Operate on workspace-local `.pixi/config.toml`
        | --global(-g)                                 # Operate on user-global Pixi configuration
        | --system(-s)                                 # Operate on system-wide Pixi configuration
        | --shared                                     # Operate on shared Rattler tool configuration
        | --path(-p): path                             # Operate on an explicit configuration file path
    )?
    ...pixi-workspace-flags
)

# Shared virtual package overrides for `pixi workspace platform add`/`edit`
type pixi-virtual-pkg-flags = (
    --cuda: string                                     # Declare `__cuda` driver version (`VERSION[=BUILD]`)
    --cuda-arch: string                                # Declare `__cuda_arch` GPU compute capability (e.g. `8.6`)
    --amdgpu                                           # Declare `__amdgpu` presence
    --amdgpu-arch: string                              # Declare `__amdgpu_arch` target (e.g. `gfx90a`)
    --archspec: string                                 # Declare `__archspec` microarchitecture (e.g. `x86_64_v3`)
    --glibc: string                                    # Declare `__glibc` version on Linux subdirs (e.g. `2.28`)
    --linux: string                                    # Declare `__linux` kernel version on Linux subdirs (e.g. `5.10`)
    --macos(--osx): string                             # Declare `__osx` version on macOS subdirs (e.g. `14.0`)
    --windows: string                                  # Declare `__win` version on Windows subdirs (e.g. `10`)
)

# Shared activation target location flags (`--feature` vs `--environment`, plus `--target`)
type pixi-activation-location-flags = (
    (
        --feature(-f): pixi-feature-name               # Feature whose activation table should be modified
        | --environment(-e): pixi-env-name             # Environment whose inline activation table should be modified
    )?
    --target(-t): pixi-platform                        # Target platform selector (e.g. `linux-64`, `unix`)
)

# Package management and workflow tool built on the Conda and PyPI ecosystems
@global
@example "Display help" "pixi <command> --help"
export extern pixi [
    --help(-h)                                         # Display help information
    --verbose(-v)*                                     # Increase logging verbosity (`-v` warn, `-vv` info, `-vvv` debug, `-vvvv` trace)
    --quiet(-q)*                                       # Decrease logging verbosity (quiet mode)
    --color: string@$PIXI_COLORS                       # Control colored log output (`PIXI_COLOR`)
    --no-progress                                      # Hide all progress bars (`PIXI_NO_PROGRESS`)
]

# Show Pixi version, help, or installed built-in/extension commands
export extern pixi [
    (
        --version(-V)                                  # Print version and exit
        | --list                                       # List all built-in and `pixi-*` extension commands
        | --help(-h)                                   # Display help information
    )
]

# Create a new `pixi.toml`, `pyproject.toml`, or inline script manifest
@at-most-one [--script --import]
@at-most-one [--script --platform]
@at-most-one [--script --scm]
@at-most-one [--script --conda-pypi-map]
@at-most-one [--import --channel]
@at-most-one [--import --format]
@example "Initialize a new project" "pixi init <path_to_project>"
export extern "pixi init" [
    --script(-s): path                                 # Initialize inline PEP 723 / `conda-script` metadata in a script file
    --channel(-c)*: pixi-channel                       # Conda channel(s) to configure in the manifest
    --platform(-p)*: pixi-platform                     # Target platform(s) the workspace supports
    --import(-i): path                                 # Bootstrap the workspace from an existing `environment.yml`
    (
        --format: string@$PIXI_MANIFEST_FORMATS        # Manifest format
        | --pyproject                                  # Create a `pyproject.toml` manifest instead of `pixi.toml`
    )?
    --scm: string@$PIXI_SCM_HOSTS                      # Generate `.gitattributes` template for `github`, `gitlab`, or `codeberg`
    --conda-pypi-map: string                           # Set conda-to-PyPI mapping (`false` or `CHANNEL=URL`)
    path?: directory                                   # Directory in which to initialize the workspace (default: `.`)
]

# Add Conda or PyPI dependencies to the workspace manifest
@at-most-one [--path --git]
@at-most-one [--index --git]
@at-most-one [--index --path]
@requires [--editable] [--pypi]
@requires [--index] [--pypi]
@requires [--branch --tag --rev --subdirectory] [--git]
@example "Add project dependencies" "pixi add <dependency1> <dependency2>"
export extern "pixi add(a)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    ...pixi-git-flags
    (
        --pypi                                         # Add dependencies as PyPI packages rather than Conda packages
        | --host                                       # Add dependencies as Conda `host-dependencies`
        | --build                                      # Add dependencies as Conda `build-dependencies`
    )?
    --platform(-p)*: pixi-platform                     # Restrict dependency addition to specific target platform(s)
    (
        --feature(-f): pixi-feature-name               # Feature table to add the dependency to (default: `default`)
        | --environment(-e): pixi-env-name             # Environment to write inline dependencies onto
    )?
    --path: path                                       # Local filesystem path for a path dependency
    --editable                                         # Install local PyPI dependency in editable mode (requires `--pypi`)
    --index: string                                    # Custom PyPI index URL for this dependency (requires `--pypi`)
    ...specs: pixi-package-spec                        # Conda MatchSpecs, PyPI requirements, or `.conda`/`.tar.bz2` files
]

# Remove dependencies from the workspace manifest
export extern "pixi remove(rm)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    ...pixi-git-flags
    (
        --pypi                                         # Remove from PyPI dependencies rather than Conda dependencies
        | --host                                       # Remove from Conda `host-dependencies`
        | --build                                      # Remove from Conda `build-dependencies`
    )?
    --platform(-p)*: pixi-platform                     # Platform(s) from which to remove the dependency
    (
        --feature(-f): pixi-feature-name               # Feature from which to remove the dependency
        | --environment(-e): pixi-env-name             # Environment from which to remove inline dependencies
    )?
    ...specs: pixi-package-spec                        # Dependency package name(s) to remove
]

# Install an environment from the workspace manifest and lockfile
export extern "pixi install(i)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-usage-flags
    (
        --environment(-e)*: pixi-env-name              # Specific environment(s) to install (default: `default`)
        | --all(-a)                                    # Install all environments compatible with the current machine
    )?
    --platform(-p): pixi-platform                      # Install for a specific target platform
    --skip*: string                                    # Soft-skip installing specific locked package(s) while keeping dependencies
    --skip-with-deps*: string                          # Hard-skip specific locked package(s) and their unshared dependency subtrees
    --only*: string                                    # Install only the named package(s) and their dependencies
]

# Reinstall one or all environments or specific packages in an environment
export extern "pixi reinstall" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-usage-flags
    (
        --environment(-e)*: pixi-env-name              # Specific environment(s) to reinstall
        | --all(-a)                                    # Reinstall all environments
    )?
    --platform(-p): pixi-platform                      # Reinstall for a specific target platform
    ...packages: pixi-package-spec                     # Optional subset of packages to reinstall
]

# Run a Pixi task or executable command inside a workspace environment
@options-first
@requires [--experimental] [--script]
@example "Run a task in the project environment" "pixi run <task>"
export extern "pixi run(r)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-and-install-flags
    --executable(-x)                                   # Bypass task lookup and execute directly as a `PATH` binary
    --experimental                                     # Enable experimental `--script` features (`conda-script`)
    --force-activate                                   # Re-run activation scripts instead of using the activation cache
    --environment(-e): pixi-env-name                   # Environment in which to run the task or command
    --platform(-p): pixi-platform                      # Platform for which to resolve and run the environment
    --clean-env                                        # Isolate execution from parent shell environment variables
    --skip-deps                                        # Skip running `depends-on` prerequisite tasks
    --templated                                        # Render `{{ pixi.* }}` templates in CLI task arguments
    --dry-run(-n)                                      # Print the resolved command without executing it
    task?: string@pixi-tasks.name | path | string      # Pixi task name or executable command to run
    ...args: string                                    # Arguments forwarded to the task or executable
]

# Run an executable in a temporary cached Conda environment (`pixi-x`)
@options-first
@at-most-one [--spec --with]
export extern "pixi exec(x)" [
    ...pixi-runtime-config-flags
    --spec(-s)*: string                                # Explicit package MatchSpec(s) to install into the temporary environment
    --with(-w)*: string                                # Extra package MatchSpec(s) alongside the inferred command package
    --channel(-c)*: pixi-channel                       # Conda channel(s) to resolve packages from
    --platform(-p): pixi-platform                      # Target Conda subdir (e.g. `linux-64`, `osx-arm64`)
    --force-reinstall                                  # Recreate the cached environment from scratch
    --list[=]: string                                  # List installed packages before executing (optional `=REGEX` filter)
    --no-modify-ps1                                    # Do not modify `PS1` inside the temporary environment
    command: string                                    # Executable command to run
    ...args: string                                    # Arguments forwarded directly to the executable
]

# Start an interactive subshell inside a Pixi workspace environment
export extern "pixi shell(s)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-and-install-flags
    --environment(-e): pixi-env-name                   # Environment to activate in the shell
    --change-ps1: bool                                 # Whether to prepend the environment name to the shell prompt
    --force-activate                                   # Re-run activation scripts instead of using cached variables
]

# Print an activation script or JSON variable dump for a workspace environment
@at-most-one [--shell --json]
export extern "pixi shell-hook" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-and-install-flags
    --shell(-s): string@$PIXI_SHELLS                   # Target shell syntax
    --environment(-e): pixi-env-name                   # Environment to generate activation script for
    --json                                             # Emit activated environment variables as JSON
    --change-ps1: bool                                 # Include shell prompt modification in the hook output
    --force-activate                                   # Bypass cached activation variables
]

# Display system, virtual package, cache, and workspace environment information
export extern "pixi info" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --tls-no-verify                                    # Do not verify server TLS certificates
    --tls-root-certs: string@$PIXI_TLS_ROOT_CERTS      # Root certificate store (`native`, `webpki`, or `all`)
    --extended                                         # Calculate cache and `.pixi` environment disk sizes
    --json                                             # Emit machine-readable JSON output
]

# List installed/locked packages of a workspace environment
@at-most-one [--json --sort-by]
@at-most-one [--json --fields]
export extern "pixi list(ls)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-lock-update-flags
    --platform: pixi-platform                          # Platform for which to list locked packages
    --json(--json-pretty)                              # Output package list in JSON format
    --sort-by: string@$PIXI_SORT_BY                    # Sort package rows by `name`, `size`, or `kind`
    --fields: list<string@$PIXI_LIST_FIELDS>           # Comma-separated columns to display
    --environment(-e): pixi-env-name                   # Environment to list packages for (default: `default`)
    --explicit(-x)                                     # List only packages explicitly declared in the manifest
    regex?: string                                     # Optional regular expression filtering package names
]

# Display a dependency tree of workspace packages
@requires [--invert] [regex]
export extern "pixi tree(t)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-lock-update-flags
    --platform(-p): pixi-platform                      # Platform to render the dependency tree for
    --environment(-e): pixi-env-name                   # Environment to render the dependency tree for
    --invert(-i)                                       # Invert tree to show reverse dependents of `<regex>`
    --json                                             # Output dependency tree as JSON
    regex?: string                                     # Optional regex filtering root package names
]

# Search Conda channels for packages matching a MatchSpec
@at-most-one [--json --limit]
@at-most-one [--json --limit-packages]
export extern "pixi search" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    --channel(-c)*: pixi-channel                       # Conda channel(s) to search
    --platform(-p): pixi-platform                      # Target platform subdir to search
    --limit(-l): int                                   # Maximum number of versions displayed per package (`-1` for unlimited)
    --limit-packages(-n): int                          # Maximum number of matching packages displayed (`-1` for unlimited)
    --json                                             # Output search results in JSON format
    package: string                                    # Package name, glob, or MatchSpec to search for
]

# Update locked dependencies to newer versions allowed by manifest constraints
export extern "pixi update" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    --no-install                                       # Only update `pixi.lock` without installing environments
    --dry-run(-n)                                      # Show lockfile diff without writing changes
    --json                                             # Output lockfile diff in JSON format
    --environment(-e)*: pixi-env-name                  # Restrict updates to specific environment(s)
    --platform(-p)*: pixi-platform                     # Restrict updates to specific platform(s)
    ...packages: pixi-package-spec                     # Optional subset of packages to update
]

# Loosen manifest version pins and upgrade packages to their latest releases
export extern "pixi upgrade" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    (
        --feature(-f): pixi-feature-name               # Feature whose dependencies should be upgraded
        | --environment(-e): pixi-env-name             # Environment whose inline dependencies should be upgraded
    )?
    --exclude*: pixi-package-spec                      # Packages to exclude from upgrading
    --json                                             # Output upgrade report as JSON
    --dry-run(-n)                                      # Preview manifest and lockfile upgrades without writing
    ...packages: pixi-package-spec                     # Optional subset of packages to upgrade
]

# Solve workspace environments and write `pixi.lock` without installing
export extern "pixi lock" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    --no-install                                       # Do not install build/pypi solve helper environments
    --json                                             # Output lockfile changes as JSON
    --check                                            # Exit non-zero if `pixi.lock` would change (implies `--dry-run`)
    --dry-run                                          # Solve in memory without writing `pixi.lock`
    --with-constraint*: string                         # Temporary Conda MatchSpec constraint for this solve
    --with-pypi-constraint*: string                    # Temporary PEP 508 PyPI requirement constraint for this solve
]

# Import an `environment.yml` or `requirements.txt` file into the workspace
export extern "pixi import" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    --format: string@$PIXI_IMPORT_FORMATS              # File format (`conda-env` or `pypi-txt`)
    --platform(-p)*: pixi-platform                     # Target platform(s) for the imported dependencies
    --environment(-e): pixi-env-name                   # Target environment name to create or populate
    --feature(-f): pixi-feature-name                   # Target feature name to create or populate
    file: path                                         # Path to `environment.yml` or `requirements.txt`
]

# Generate shell completion script for Pixi
export extern "pixi completion" [
    --shell(-s): string@$PIXI_SHELLS                   # Shell to generate completions for
]

# Update the `pixi` executable itself to the latest or a specified version
@at-most-one [--nightly --from-url]
export extern "pixi self-update" [
    ...pixi-config-source-flags
    --offline[=]: bool                                 # Run in offline mode (fails fast since network is required)
    --tls-no-verify                                    # Do not verify server TLS certificates
    --tls-root-certs: string@$PIXI_TLS_ROOT_CERTS      # Root certificate store (`native`, `webpki`, or `all`)
    --version: string                                  # Specific Pixi version to upgrade or downgrade to
    --dry-run                                          # Display release notes without replacing the binary
    --force                                            # Force re-downloading even if version matches
    --no-release-note                                  # Skip printing release notes after updating
    --from-url: string                                 # Custom GitHub releases URL or mirror
    --nightly                                          # Install a development build from `pixi-nightly`
]

# Build a Conda package from a Pixi package manifest
export extern "pixi build" [
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-and-install-flags
    --target-platform(-t): pixi-platform               # Target platform to build package for
    --build-platform: pixi-platform                    # Build host platform
    --output-dir(-o): directory                        # Output directory for built `.conda` / `.tar.bz2` artifacts
    --build-dir(-b): directory                         # Directory for incremental build artifacts
    --clean(-c)                                        # Clean build directory before building
    --path: path                                       # Package directory or manifest path (`pixi.toml`, `recipe.yaml`, `pyproject.toml`)
]

# Build workspace Conda packages and publish them to a channel or directory
export extern "pixi publish" [
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    --target-platform(-t): pixi-platform               # Target platform to build for
    --build-platform: pixi-platform                    # Build host platform
    --build-string-prefix: string                      # Prefix prepended to the generated build string
    --build-number: int                                # Override package build number
    --build-dir(-b): directory                         # Directory for incremental build artifacts
    --clean(-c)                                        # Clean build directory before building
    --path*: path                                      # Specific package directory or manifest path(s) to publish
    (
        --target-channel(--to): string                 # Destination channel URL (`prefix.dev`, `anaconda.org`, `s3://`, `quetz://`, ...)
        | --target-dir: directory                      # Local directory to copy built archives into without indexing
    )?
    --force                                            # Overwrite packages that already exist on the target channel
    --no-skip-existing                                 # Fail instead of skipping packages that already exist
    --dry-run                                          # Resolve and print publish order without building or uploading
    --generate-attestation                             # Generate Sigstore attestation (prefix.dev only)
    --variant*: pixi-kv                                # Override build variant (`KEY=VAL1,VAL2`)
    --variant-config(-m)*: path                        # Additional `variants.yaml` configuration file(s)
    --package-format: string                           # Archive format and compression (`conda`, `tar-bz2`, `conda:max`, `conda:15`)
]

# Remove workspace `.pixi` environments, activation caches, or build caches
@at-most-one [--environment --build]
export extern "pixi clean" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --environment(-e): pixi-env-name                   # Remove only the specified environment directory
    --activation-cache                                 # Remove only the environment activation cache
    --build                                            # Remove only the `pixi-build` cache
    --workspaces-registry                              # Prune disassociated entries from the workspace registry
]

# Remove Pixi's shared global caches across all workspaces
export extern "pixi clean cache" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --pypi                                             # Clean only the PyPI wheel/source cache
    --conda                                            # Clean only the Conda package cache
    --mapping                                          # Clean only the conda-to-PyPI mapping cache
    --exec                                             # Clean only cached `pixi exec` temporary environments
    --repodata                                         # Clean only the Conda repodata cache
    --virtual-package-detectors                        # Clean only virtual package detector environments
    --notices                                          # Clean only viewed channel notices cache
    --build-backends                                   # Clean only `pixi-build` backend environments
    --build                                            # Clean only build artifact caches
    --yes(-y --assume-yes)                             # Answer yes to all confirmation prompts
]

# Manage authentication credentials for Conda channels and S3 buckets
export extern "pixi auth" []

# Store authentication credentials for a Conda host, Prefix.dev, Anaconda.org, or S3
export extern "pixi auth login" [
    --token: string                                    # Bearer / Prefix.dev / Artifactory authentication token
    --username: string                                 # HTTP Basic authentication username
    --password: string                                 # HTTP Basic authentication password
    --conda-token: string                              # Anaconda.org / Conda channel token
    --s3-access-key-id: string                         # AWS S3 access key ID
    --s3-secret-access-key: string                     # AWS S3 secret access key
    --s3-session-token: string                         # Optional temporary AWS S3 session token
    host: string                                       # Hostname or `s3://bucket` URL to authenticate against
]

# Remove stored authentication credentials for a host
export extern "pixi auth logout" [
    host: string                                       # Hostname or `s3://bucket` URL to log out from
]

# Inspect and edit local, user, or system Pixi configuration
export extern "pixi config" []

# Open a Pixi configuration file in `$EDITOR`
export extern "pixi config edit(e)" [
    ...pixi-config-scope-flags
    editor?: string                                    # Editor command override (defaults to `$EDITOR`)
]

# List effective Pixi configuration values
export extern "pixi config list(ls l)" [
    ...pixi-config-source-flags
    ...pixi-config-scope-flags
    --json                                             # Emit configuration values in JSON format
    --describe                                         # Include option types, defaults, and explanations
    key?: pixi-config-key                              # Optional dotted configuration key to display
]

# Prepend an element to a list-valued Pixi configuration key
@example "Prepend a value to a list configuration key" "pixi config prepend <key> <value>"
export extern "pixi config prepend" [
    ...pixi-config-scope-flags
    key: pixi-config-key                               # List configuration key (e.g. `default-channels`)
    value: string                                      # Value to prepend
]

# Append an element to a list-valued Pixi configuration key
@example "Append a value to a list configuration key" "pixi config append <key> <value>"
export extern "pixi config append" [
    ...pixi-config-scope-flags
    key: pixi-config-key                               # List configuration key (e.g. `default-channels`)
    value: string                                      # Value to append
]

# Set a Pixi configuration key to a value
@example "Set a configuration key to a value" "pixi config set <key> <value>"
export extern "pixi config set" [
    ...pixi-config-scope-flags
    key: pixi-config-key                               # Dotted configuration key to set
    value?: string                                     # Value to set (unsets key when omitted)
]

# Unset (remove) a Pixi configuration key
@example "Unset a configuration key" "pixi config unset <key>"
export extern "pixi config unset" [
    ...pixi-config-scope-flags
    key: pixi-config-key                               # Dotted configuration key to remove
]

# Manage tasks declared in the workspace manifest
@example "Manage tasks in the project environment" "pixi task <command>"
export extern "pixi task" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Add a task definition to the workspace manifest
@example "Create a new task" "pixi task add <task_name> <task_command>"
export extern "pixi task add(a)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --depends-on*: pixi-task-name                      # Prerequisite task(s) to execute before this task
    --platform(-p): pixi-platform                      # Target platform scope for this task
    (
        --feature(-f): pixi-feature-name               # Feature table to add the task to
        | --environment(-e): pixi-env-name             # Environment to define the task inline on
    )?
    --cwd: directory                                   # Working directory relative to the workspace root
    --env*: pixi-kv                                    # Environment variable (`KEY=VALUE`) set when running the task
    --default-environment: pixi-env-name               # Default environment selected when running this task
    --description: string                              # Human-readable description of the task
    --clean-env                                        # Run the task in an isolated environment
    --arg*: string                                     # Task parameter definition (`name` or `name=default`)
    name: string                                       # Name of the new task
    ...commands: string                                # Shell command(s) executed by the task
]

# Create a task alias that runs one or more existing tasks
@example "Create an alias for a task" "pixi task alias <alias_name> <task1> <task2>"
export extern "pixi task alias" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --platform(-p): pixi-platform                      # Target platform scope for this alias
    --environment(-e): pixi-env-name                   # Environment to define the alias inline on
    --description: string                              # Human-readable description of the alias task
    alias: string                                      # Alias task name
    ...depends_on: pixi-task-name                      # Target task(s) invoked by the alias
]

# Remove one or more tasks from the workspace manifest
@example "Remove a task" "pixi task remove <task_name>"
export extern "pixi task remove(rm)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --platform(-p): pixi-platform                      # Target platform from which to remove the task
    (
        --feature(-f): pixi-feature-name               # Feature from which to remove the task
        | --environment(-e): pixi-env-name             # Environment from which to remove inline tasks
    )?
    ...names: pixi-task-name                           # Task name(s) to remove
]

# List tasks available in the workspace
export extern "pixi task list(ls l)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --summary(-s)                                      # Show compact per-environment summary for the current machine
    --machine-readable                                 # Space-delimited task names
    --environment(-e): pixi-env-name                   # Filter tasks to a specific environment
    --json                                             # Emit task definitions in JSON format
]

# Inspect and modify workspace manifest metadata (`pixi project` alias)
@example "Manage project channels" "pixi project channel <command>"
@example "Manage project description" "pixi project description <command>"
@example "Manage project platform" "pixi project platform <command>"
@example "Manage project version" "pixi project version <command>"
@example "Manage project environment" "pixi project environment <command>"
export extern "pixi workspace(project)" [
    ...pixi-workspace-flags
]

# Manage workspace environment activation scripts and variables
export extern "pixi workspace activation" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# List activation scripts and environment variables in the manifest
export extern "pixi workspace activation list(ls)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-activation-location-flags
]

# Manage `activation.scripts` entries in the manifest
export extern "pixi workspace activation script(scripts)" []

# Append script(s) to `activation.scripts`
export extern "pixi workspace activation script add(a)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-activation-location-flags
    ...scripts: path                                   # Activation script path(s) relative to workspace root
]

# Prepend script(s) to the front of `activation.scripts`
export extern "pixi workspace activation script prepend" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-activation-location-flags
    ...scripts: path                                   # Activation script path(s) relative to workspace root
]

# Remove script(s) from `activation.scripts`
export extern "pixi workspace activation script remove(rm)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-activation-location-flags
    ...scripts: path                                   # Activation script path(s) to remove
]

# List `activation.scripts` entries
export extern "pixi workspace activation script list(ls)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-activation-location-flags
]

# Manage `activation.env` variables in the manifest
export extern "pixi workspace activation env" []

# Set one or more `KEY=VALUE` activation environment variables
export extern "pixi workspace activation env set(add)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-activation-location-flags
    ...vars: pixi-kv                                   # `KEY=VALUE` variable assignment(s)
]

# Remove activation environment variable(s) by name
export extern "pixi workspace activation env remove(rm unset)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-activation-location-flags
    ...keys: string                                    # Environment variable name(s) to remove
]

# List `activation.env` variables
export extern "pixi workspace activation env list(ls)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-activation-location-flags
]

# Manage Conda channels configured in the workspace manifest
export extern "pixi workspace channel" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
]

# Add Conda channel(s) to the workspace manifest and update `pixi.lock`
export extern "pixi workspace channel add(a)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    --priority: int                                    # Explicit numeric channel priority
    --prepend                                          # Insert channel(s) at the start of the channel list
    (
        --feature(-f): pixi-feature-name               # Feature whose channel list should be modified
        | --environment(-e): pixi-env-name             # Environment whose inline channel list should be modified
    )?
    ...channels: pixi-channel                          # Channel name(s) or URL(s) to add
]

# Prepend Conda channel(s) to the front of the manifest's channel list
export extern "pixi workspace channel prepend" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    --priority: int                                    # Explicit numeric channel priority
    (
        --feature(-f): pixi-feature-name               # Feature whose channel list should be modified
        | --environment(-e): pixi-env-name             # Environment whose inline channel list should be modified
    )?
    ...channels: pixi-channel                          # Channel name(s) or URL(s) to prepend
]

# List Conda channels configured in the workspace manifest
export extern "pixi workspace channel list(ls)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    --urls                                             # Display resolved channel URLs instead of short names
]

# Remove Conda channel(s) from the workspace manifest
export extern "pixi workspace channel remove(rm)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    --priority: int                                    # Channel priority filter
    (
        --feature(-f): pixi-feature-name               # Feature from which to remove the channel(s)
        | --environment(-e): pixi-env-name             # Environment from which to remove inline channel(s)
    )?
    ...channels: pixi-channel                          # Channel name(s) or URL(s) to remove
]

# Manage shared `[workspace.dependencies]` entries
export extern "pixi workspace dependencies(dependency dep)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Add dependencies to `[workspace.dependencies]`
@at-most-one [--path --git]
@requires [--branch --tag --rev --subdirectory] [--git]
export extern "pixi workspace dependencies add(a)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --path: path                                       # Local path for a workspace source dependency
    ...pixi-git-flags
    ...specs: string                                   # Conda MatchSpecs to add to `[workspace.dependencies]`
]

# List dependencies in `[workspace.dependencies]`
export extern "pixi workspace dependencies list(ls)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Remove dependencies from `[workspace.dependencies]`
export extern "pixi workspace dependencies remove(rm)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...packages: pixi-package-spec                     # Package name(s) to remove
]

# Get or set the workspace description
export extern "pixi workspace description" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Print the workspace description
export extern "pixi workspace description get" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Set the workspace description string
export extern "pixi workspace description set" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    description: string                                # New workspace description text
]

# Manage environments declared in the workspace manifest
export extern "pixi workspace environment" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Add or update an environment definition in the workspace manifest
export extern "pixi workspace environment add(a)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --feature(-f)*: pixi-feature-name                  # Feature(s) included in the environment
    --solve-group: string                              # Solve-group name to share package resolution across environments
    --no-default-feature                               # Exclude the `default` feature from this environment
    --force                                            # Update the environment definition if it already exists
    name: pixi-env-name                                # Environment name to create or update
]

# List environments declared in the workspace manifest
export extern "pixi workspace environment list(ls)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Remove an environment definition from the workspace manifest
export extern "pixi workspace environment remove(rm)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    name: pixi-env-name                                # Environment name to remove
]

# Manage `exclude-newer` upload-cutoff settings of the workspace
export extern "pixi workspace exclude-newer" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Show current `exclude-newer` and `pypi-exclude-newer` settings
export extern "pixi workspace exclude-newer get" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Set the package upload-date cutoff (`YYYY-MM-DD`, RFC 3339, or relative duration `7d`)
export extern "pixi workspace exclude-newer set" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    --pypi                                             # Configure `pypi-exclude-newer` instead of `exclude-newer`
    cutoff: string                                     # Cutoff date, RFC 3339 timestamp, or duration such as `7d`
]

# Remove the `exclude-newer` cutoff
export extern "pixi workspace exclude-newer unset" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    --pypi                                             # Remove `pypi-exclude-newer` instead of `exclude-newer`
]

# Exempt specific packages or releases from the `exclude-newer` cutoff
export extern "pixi workspace exclude-newer exempt" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    --pypi                                             # Exempt PyPI packages
    --cutoff: string                                   # Per-exemption cutoff date or timestamp
    ...specs: string                                   # Package names or MatchSpecs to exempt
]

# Remove `exclude-newer` exemptions for packages
export extern "pixi workspace exclude-newer unexempt" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    --pypi                                             # Remove PyPI exemptions
    ...packages: string                                # Package names whose exemptions should be removed
]

# Remove stale `exclude-newer` exemptions
export extern "pixi workspace exclude-newer prune" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    --dry-run                                          # List stale exemptions without modifying the manifest
]

# Export workspace environments to Conda `environment.yml` or explicit spec files
export extern "pixi workspace export" [
    ...pixi-workspace-flags
]

# Export a workspace environment to a Conda `environment.yml` file
export extern "pixi workspace export conda-environment" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    --platform(-p): pixi-platform                      # Target platform subdir to render
    --environment(-e): pixi-env-name                   # Workspace environment to export (default: `default`)
    --name(-n): string                                 # Name field written into the exported `environment.yml`
    --no-pypi                                          # Omit `pip:` PyPI dependencies from the exported YAML
    --from-lock-file                                   # Pin packages to exact versions resolved in `pixi.lock`
    output_path?: path                                 # Destination file path (prints to stdout when omitted)
]

# Export workspace environment(s) to Conda `@EXPLICIT` lock specification files
export extern "pixi workspace export conda-explicit-spec(ces)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    ...pixi-runtime-config-flags
    ...pixi-lock-update-flags
    --environment(-e)*: pixi-env-name                  # Environment(s) to export
    --platform(-p)*: pixi-platform                     # Platform(s) to export
    --ignore-pypi-errors                               # Omit PyPI dependencies instead of failing
    --ignore-source-errors                             # Omit source packages instead of failing
    --sha256                                           # Emit SHA-256 package hashes instead of MD5
    output_dir: directory                              # Output directory for rendered explicit spec files
]

# Inspect and remove features declared in the workspace manifest
export extern "pixi workspace feature" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# List features declared in the workspace manifest
export extern "pixi workspace feature list(ls)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Remove a feature section from the workspace manifest
export extern "pixi workspace feature remove(rm)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    feature: pixi-feature-name                         # Feature name to remove
]

# Get or set the workspace name
export extern "pixi workspace name" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Print the workspace name
export extern "pixi workspace name get" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Set the workspace name in the manifest
export extern "pixi workspace name set" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    name: string                                       # New workspace name (`[a-z0-9_-]+`)
]

# Manage target platforms and virtual packages in the workspace manifest
export extern "pixi workspace platform" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
]

# Add target platform(s) and optional virtual packages to the workspace
export extern "pixi workspace platform add(a)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    --auto-detect(--auto-detected --current)           # Auto-detect the current machine's subdir and virtual packages
    ...pixi-virtual-pkg-flags
    --no-install                                       # Only update `pixi.lock` without installing the environment
    (
        --feature(-f): pixi-feature-name               # Feature to add the platform(s) to
        | --environment(-e): pixi-env-name             # Environment to add inline platform(s) to
    )?
    ...platforms: pixi-platform                        # Conda subdirs (`linux-64`), `name=subdir`, or `__pkg=ver` specs
]

# Edit an existing workspace platform's subdir or virtual packages
export extern "pixi workspace platform edit(e)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    --subdir: string@$PIXI_PLATFORMS                   # New Conda subdir for this platform
    ...pixi-virtual-pkg-flags
    --remove-virtual-package*: string                  # Remove virtual package by canonical `__name`
    --clear-virtual-packages                           # Clear all virtual packages before applying updates
    --no-install                                       # Only update `pixi.lock` without installing
    name: pixi-platform                                # Workspace platform name to edit
    ...raw_virtual_packages: string                    # Additional `__name[=version[=build]]` specs
]

# Reorder a workspace platform to change its selection priority
export extern "pixi workspace platform move(mv)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    (
        --before: pixi-platform                        # Move directly before `<PLATFORM>`
        | --after: pixi-platform                       # Move directly after `<PLATFORM>`
        | --to-top                                     # Move to the top of the platform list (highest priority)
        | --to-bottom                                  # Move to the bottom of the platform list (lowest priority)
    )
    --no-install                                       # Only update `pixi.lock` without installing
    name: pixi-platform                                # Workspace platform name to move
]

# List declared workspace platforms and auto-detected host details
export extern "pixi workspace platform list(ls)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    --json                                             # Emit platform details in JSON format
]

# Remove target platform(s) from the workspace manifest
export extern "pixi workspace platform remove(rm)" [
    ...pixi-script-workspace-flags
    ...pixi-config-source-flags
    --no-install                                       # Only update `pixi.lock` without modifying installed environments
    (
        --feature(-f): pixi-feature-name               # Feature from which to remove the platform(s)
        | --environment(-e): pixi-env-name             # Environment from which to remove inline platform(s)
    )?
    ...platforms: pixi-platform                        # Platform name(s) to remove
]

# Manage `[system-requirements]` virtual package minimums in the workspace manifest
export extern "pixi workspace system-requirements" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Add or update `[system-requirements]` in the workspace manifest
export extern "pixi workspace system-requirements add(a)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --feature(-f): pixi-feature-name                   # Feature whose `system-requirements` table should be updated
    --linux: string                                    # Minimum Linux kernel version (e.g. `5.10`)
    --cuda: string                                     # Minimum CUDA version (e.g. `12.0`)
    --macos: string                                    # Minimum macOS version (e.g. `13.0`)
    --glibc: string                                    # Minimum glibc version (e.g. `2.28`)
    --unix                                             # Require a Unix-family operating system
    --archspec: string                                 # Required CPU microarchitecture (e.g. `x86_64_v3`)
]

# List `[system-requirements]` configured in the workspace manifest
export extern "pixi workspace system-requirements list(ls)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --feature(-f): pixi-feature-name                   # Filter system requirements by feature
]

# Manage opt-in workspace preview feature flags
export extern "pixi workspace preview" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Enable preview flag(s) in the workspace manifest
export extern "pixi workspace preview add(a)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    ...flags: string@$PIXI_PREVIEW_FLAGS | string      # Preview flag(s) to enable (e.g. `pixi-build`)
]

# List enabled preview flags in the workspace manifest
export extern "pixi workspace preview list(ls)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Remove preview flag(s) from the workspace manifest
export extern "pixi workspace preview remove(rm)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --force                                            # Remove flag(s) even if the manifest fails validation without them
    ...flags: string@$PIXI_PREVIEW_FLAGS | string      # Preview flag(s) to remove
]

# Manage Pixi's user-level registry of named workspaces
export extern "pixi workspace register" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --name(-n): string                                 # Registry alias for the workspace
    --path(-p): directory                              # Workspace directory path to register
    --force(-f)                                        # Overwrite an existing workspace registry entry with the same name
]

# List registered workspaces
export extern "pixi workspace register list(ls)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    --json                                             # Emit registered workspaces as JSON
]

# Unregister a named workspace
export extern "pixi workspace register remove(rm)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    name: string                                       # Registered workspace name to remove
]

# Prune missing/deleted workspaces from the registry
export extern "pixi workspace register prune(pr)" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Manage the `requires-pixi` minimum Pixi version constraint in the manifest
export extern "pixi workspace requires-pixi" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Print the `requires-pixi` version constraint
export extern "pixi workspace requires-pixi get" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Set the `requires-pixi` version constraint
export extern "pixi workspace requires-pixi set" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    version: string                                    # Minimum Pixi version specifier (e.g. `>=0.42`)
]

# Remove `requires-pixi` from the manifest
export extern "pixi workspace requires-pixi unset" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Check whether the running Pixi satisfies `requires-pixi`
export extern "pixi workspace requires-pixi verify" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Get, set, or bump the workspace version
export extern "pixi workspace version" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Print the current workspace version
export extern "pixi workspace version get" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Set the workspace version explicitly
export extern "pixi workspace version set" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
    version: string                                    # New version string (e.g. `1.2.0`)
]

# Bump the workspace major version (`X.Y.Z` -> `X+1.0.0`)
export extern "pixi workspace version major" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Bump the workspace minor version (`X.Y.Z` -> `X.Y+1.0`)
export extern "pixi workspace version minor" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Bump the workspace patch version (`X.Y.Z` -> `X.Y.Z+1`)
export extern "pixi workspace version patch" [
    ...pixi-workspace-flags
    ...pixi-config-source-flags
]

# Manage globally installed CLI tools and environments under `$PIXI_HOME` (`~/.pixi`)
export extern "pixi global(g)" []

# Install packages into isolated global environments and expose their binaries
@at-most-one [--path --git]
@requires [--branch --tag --rev --subdirectory] [--git]
@example "Install a package globally and add to path" "pixi global install <package1> <package2>"
export extern "pixi global install(i)" [
    ...pixi-runtime-config-flags
    ...pixi-git-flags
    --path: path                                       # Local package directory or `.conda` archive path
    --build-backend: string                            # Explicit `pixi-build-*` backend when building from source
    --package*: pixi-kv                                # Inline `DOTTED_KEY=TOML_VALUE` package fields
    --channel(-c)*: pixi-channel                       # Conda channel(s) to install from
    --platform(-p): string@$PIXI_PLATFORMS             # Target Conda subdir (e.g. `linux-64`, `osx-64`)
    --environment(-e): pixi-global-env                 # Shared global environment name
    --expose*: pixi-expose-mapping                     # Binary exposure mapping (`exposed=executable` or `executable`)
    --with*: string                                    # Companion package MatchSpecs installed without exposing binaries
    --force-reinstall                                  # Reinstall the global environment even if up to date
    --no-shortcuts(--no-shortcut)                      # Do not create desktop application shortcuts
    ...packages: string                                # Package name(s) or Conda MatchSpecs to install globally
]

# Add packages to an existing global environment
@at-most-one [--path --git]
@requires [--branch --tag --rev --subdirectory] [--git]
export extern "pixi global add(a)" [
    ...pixi-runtime-config-flags
    ...pixi-git-flags
    --path: path                                       # Local package directory or `.conda` archive path
    --build-backend: string                            # Explicit `pixi-build-*` backend when building from source
    --package*: pixi-kv                                # Inline `DOTTED_KEY=TOML_VALUE` package fields
    (--environment(-e): pixi-global-env)               # Target global environment to add dependencies to (required)
    --expose*: pixi-expose-mapping                     # Binary exposure mapping (`exposed=executable` or `executable`)
    ...packages: string                                # Package name(s) or Conda MatchSpecs to add
]

# Remove dependencies from a global environment
@example "Uninstall a package globally" "pixi global remove <package1> <package2>"
export extern "pixi global remove(rm)" [
    ...pixi-runtime-config-flags
    --environment(-e): pixi-global-env                 # Global environment to remove dependencies from
    ...packages: pixi-global-env                       # Package name(s) to remove
]

# Uninstall one or more global environments completely
export extern "pixi global uninstall" [
    ...pixi-runtime-config-flags
    ...environments: pixi-global-env                   # Global environment(s) to uninstall
]

# List global environments or packages inside a global environment
@requires [--sort-by] [--environment]
export extern "pixi global list(ls)" [
    ...pixi-runtime-config-flags
    --environment(-e): pixi-global-env                 # Inspect packages inside a specific global environment
    --sort-by: string@$PIXI_GLOBAL_SORT_BY             # Sort environment package rows (`name` or `size`)
    --json                                             # Emit global environments or packages as JSON
    regex?: string                                     # Optional regex filtering environments or packages
]

# Sync `pixi-global.toml` manifest with installed global environments
export extern "pixi global sync(s)" [
    ...pixi-runtime-config-flags
]

# Open `pixi-global.toml` in an editor
export extern "pixi global edit" [
    editor?: string                                    # Editor command override (defaults to `$EDITOR`)
]

# Show the dependency tree of a global environment
@requires [--invert] [regex]
export extern "pixi global tree(t)" [
    (--environment(-e): pixi-global-env)               # Global environment to inspect (required)
    --invert(-i)                                       # Show reverse dependents of `<regex>`
    --json                                             # Emit dependency tree as JSON
    regex?: string                                     # Optional regex filtering package names
]

# Update one or all global environments to latest compatible package versions
export extern "pixi global update" [
    ...pixi-runtime-config-flags
    ...environments: pixi-global-env                   # Optional subset of global environments to update
]

# Upgrade specific globally installed packages (legacy alias for `pixi global update`)
@example "Update a globally installed package" "pixi global upgrade <package>"
export extern "pixi global upgrade" [
    --channel(-c)*: pixi-channel                       # Conda channel(s)
    --platform: string@$PIXI_PLATFORMS                 # Target Conda subdir
    ...specs: pixi-global-env                          # Global package(s) to upgrade
]

# Upgrade all globally installed packages (legacy alias for `pixi global update`)
export extern "pixi global upgrade-all(ua)" [
    ...pixi-runtime-config-flags
    --channel(-c)*: pixi-channel                       # Conda channel(s)
    --platform: string@$PIXI_PLATFORMS                 # Target Conda subdir
]

# Manage exposed binaries from global environments
export extern "pixi global expose(e)" []

# Expose binaries from a global environment onto `PATH`
export extern "pixi global expose add" [
    ...pixi-runtime-config-flags
    --environment(-e): pixi-global-env                 # Source global environment providing the executable(s)
    ...mappings: pixi-expose-mapping                   # `exposed_name=executable_name` or `executable_name`
]

# Remove exposed binary links from the global bin directory
export extern "pixi global expose remove" [
    ...pixi-runtime-config-flags
    ...exposed_names: string                           # Exposed executable name(s) to unexpose
]

# Manage desktop application shortcuts of globally installed packages
export extern "pixi global shortcut" []

# Add desktop application shortcuts from a global environment
export extern "pixi global shortcut add" [
    ...pixi-runtime-config-flags
    --environment(-e): pixi-global-env                 # Global environment providing the shortcut package(s)
    ...packages: string                                # Package name(s) to create shortcuts for
]

# Remove desktop application shortcuts
export extern "pixi global shortcut remove" [
    ...pixi-runtime-config-flags
    ...shortcuts: string                               # Shortcut package name(s) to remove
]

# Manage global `exclude-newer` package upload cutoffs
export extern "pixi global exclude-newer" []

# Show global `exclude-newer` cutoff settings
export extern "pixi global exclude-newer get" []

# Set global `exclude-newer` cutoff (`YYYY-MM-DD`, RFC 3339, or `7d`)
export extern "pixi global exclude-newer set" [
    ...pixi-runtime-config-flags
    --no-sync                                          # Edit `pixi-global.toml` without syncing environments
    cutoff: string                                     # Cutoff date, timestamp, or duration (`7d`)
]

# Remove global `exclude-newer` cutoff
export extern "pixi global exclude-newer unset" [
    ...pixi-runtime-config-flags
    --no-sync                                          # Edit `pixi-global.toml` without syncing environments
]

# Exempt package releases from the global `exclude-newer` cutoff
export extern "pixi global exclude-newer exempt" [
    ...pixi-runtime-config-flags
    --no-sync                                          # Edit `pixi-global.toml` without syncing environments
    --cutoff: string                                   # Per-exemption cutoff date or timestamp
    ...specs: string                                   # Package names or MatchSpecs to exempt
]

# Remove global `exclude-newer` package exemptions
export extern "pixi global exclude-newer unexempt" [
    ...pixi-runtime-config-flags
    --no-sync                                          # Edit `pixi-global.toml` without syncing environments
    ...packages: string                                # Package names to unexempt
]

# Remove stale global `exclude-newer` exemptions
export extern "pixi global exclude-newer prune" [
    ...pixi-runtime-config-flags
    --dry-run                                          # Show stale exemptions without removing them
]

# Upload built Conda `.conda` / `.tar.bz2` packages to remote package servers
export extern "pixi upload" [
    ...pixi-config-source-flags
    --offline[=]: bool                                 # Run without network access
    --auth-file: path                                  # Path to authentication credentials JSON file
]

# Upload Conda package archives to Anaconda.org
export extern "pixi upload anaconda" [
    ...pixi-config-source-flags
    --offline[=]: bool                                 # Run without network access
    --auth-file: path                                  # Path to authentication credentials JSON file
    --owner(-o): string                                # Anaconda.org user or organization owner
    --channel(-c)*: string                             # Target label / channel name(s) (default: `main`)
    --api-key(-a): string                              # Anaconda.org API key
    --url(-u): string                                  # Anaconda server URL override
    --force(-f)                                        # Overwrite existing package files on conflict
    ...package_files: path                             # `.conda` or `.tar.bz2` package files to upload
]

# Upload Conda package archives to Prefix.dev
export extern "pixi upload prefix" [
    ...pixi-config-source-flags
    --offline[=]: bool                                 # Run without network access
    --auth-file: path                                  # Path to authentication credentials JSON file
    --url(-u): string                                  # Prefix.dev server URL (default: `https://prefix.dev`)
    --channel(-c): string                              # Target channel name on Prefix.dev
    --api-key(-a): string                              # Prefix.dev API key or bearer token
    --attestation: path                                # Path to pre-computed Sigstore attestation bundle
    --generate-attestation                             # Generate and upload a Sigstore attestation automatically
    --skip-existing                                    # Skip upload when identical package already exists
    --force                                            # Overwrite existing package files
    ...package_files: path                             # `.conda` or `.tar.bz2` package files to upload
]

# Upload Conda package archives to a Quetz server
export extern "pixi upload quetz" [
    ...pixi-config-source-flags
    --offline[=]: bool                                 # Run without network access
    --auth-file: path                                  # Path to authentication credentials JSON file
    --url(-u): string                                  # Base URL of the Quetz server
    --channel(-c): string                              # Target Quetz channel name
    --api-key(-a): string                              # Quetz API key
    ...package_files: path                             # `.conda` or `.tar.bz2` package files to upload
]

# Upload Conda package archives to an S3-compatible channel bucket
export extern "pixi upload s3" [
    ...pixi-config-source-flags
    --offline[=]: bool                                 # Run without network access
    --auth-file: path                                  # Path to authentication credentials JSON file
    --channel(-c): string                              # S3 channel URL (`s3://bucket/channel`)
    --endpoint-url: string                             # Custom S3 endpoint URL (e.g. Cloudflare R2, MinIO)
    --region: string                                   # S3 bucket region (e.g. `us-east-1`)
    --access-key-id: string                            # S3 access key ID
    --secret-access-key: string                        # S3 secret access key
    --session-token: string                            # Optional temporary S3 session token
    --addressing-style: string@$PIXI_S3_ADDRESSING     # S3 bucket addressing style (`virtual-host` or `path`)
    --force                                            # Overwrite existing objects in S3
    ...package_files: path                             # `.conda` or `.tar.bz2` package files to upload
]

# Upload Conda package archives to JFrog Artifactory
export extern "pixi upload artifactory" [
    ...pixi-config-source-flags
    --offline[=]: bool                                 # Run without network access
    --auth-file: path                                  # Path to authentication credentials JSON file
    --url(-u): string                                  # Base URL of the Artifactory server
    --channel(-c): string                              # Target Artifactory repository/channel path
    --token(-t): string                                # Artifactory bearer/API token
    ...package_files: path                             # `.conda` or `.tar.bz2` package files to upload
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
