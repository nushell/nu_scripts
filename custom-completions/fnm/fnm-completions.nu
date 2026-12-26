# Completions for fnm (Fast Node Manager), the cross-platform Node.js version manager.
# Load with `use fnm-completions.nu *`.

# --- Constant value sets --------------------------------------------------------------------------

const FNM_LOG_LEVELS = {
    info: "Standard informational and error messages (default)"
    all: "Alias for info"
    error: "Display error messages only"
    quiet: "Suppress all console output"
}

const FNM_ARCHS = {
    x64: "64-bit x86_64 architecture"
    arm64: "64-bit ARMv8 / Apple Silicon architecture"
    x86: "32-bit x86 architecture"
    x64-musl: "64-bit x86_64 unofficial musl libc build"
    x64-glibc-217: "64-bit x86_64 unofficial glibc 2.17 build"
    armv7l: "32-bit ARMv7 architecture"
    ppc64le: "64-bit PowerPC Little Endian"
    ppc64: "64-bit PowerPC Big Endian"
    s390x: "64-bit IBM System z"
}

const FNM_STRATEGIES = {
    local: "Read .node-version / .nvmrc in the current working directory only (default)"
    recursive: "Walk parent directories upward for .node-version / .nvmrc or fallback to default"
}

const FNM_SHELLS = {
    bash: "Bourne Again SHell"
    zsh: "Z shell"
    fish: "Friendly Interactive SHell"
    powershell: "PowerShell"
    power-shell: "Alias for powershell"
    cmd: "Windows Command Prompt"
}

const FNM_PROGRESS = {
    auto: "Display download progress bar on interactive terminals (default)"
    always: "Always display download progress bar"
    never: "Never display download progress bar"
}

const FNM_SORTS = {
    asc: "Sort versions ascending from oldest to newest (default)"
    desc: "Sort versions descending from newest to oldest"
}

const FNM_LTS_CODENAMES = {
    krypton: "Node.js 24 LTS (Krypton)"
    jod: "Node.js 22 LTS (Jod)"
    iron: "Node.js 20 LTS (Iron)"
    hydrogen: "Node.js 18 LTS (Hydrogen)"
    gallium: "Node.js 16 LTS (Gallium)"
    fermium: "Node.js 14 LTS (Fermium)"
}

# --- Dynamic providers reading `--fnm-dir`, `$FNM_DIR`, `$XDG_DATA_HOME/fnm`, or `~/.local/share/fnm`

def fnm-resolve-base-dir [override?: string]: nothing -> string {
    if not ($override | is-empty) {
        return ($override | path expand)
    }
    let env_dir = ($env | get -o FNM_DIR | default "")
    if not ($env_dir | is-empty) {
        return ($env_dir | path expand)
    }
    let xdg_data = ($env | get -o XDG_DATA_HOME | default "")
    if not ($xdg_data | is-empty) {
        let candidate = ($xdg_data | path join "fnm")
        if ($candidate | path exists) { return $candidate }
    }
    let home = ($nu.home-dir | default ($env | get -o HOME | default ""))
    for rel in [
        ".local/share/fnm"
        ".fnm"
        "Library/Application Support/fnm"
    ] {
        let candidate = ($home | path join $rel)
        if ($candidate | path exists) {
            return $candidate
        }
    }
    ($home | path join ".local/share/fnm")
}

# Locally installed Node.js versions under `<fnm-dir>/node-versions`.
export def fnm-installed [--fnm-dir: string]: nothing -> table<version: string, description: string> {
    let base = (fnm-resolve-base-dir $fnm_dir)
    let versions_dir = ($base | path join "node-versions")
    if not ($versions_dir | path exists) { return [] }
    try {
        %ls $versions_dir
        | where type == dir
        | each {|entry|
            let ver = ($entry.name | path basename)
            {version: $ver, description: $"Installed in ($base)"}
        }
    } catch { [] }
}

# Configured fnm aliases under `<fnm-dir>/aliases`.
export def fnm-aliases [--fnm-dir: string]: nothing -> table<alias: string, description: string> {
    let base = (fnm-resolve-base-dir $fnm_dir)
    let aliases_dir = ($base | path join "aliases")
    if not ($aliases_dir | path exists) { return [] }
    try {
        %ls -l $aliases_dir
        | each {|entry|
            let name = ($entry.name | path basename)
            let target = ($entry | get -o target | default "")
            let target_ver = if ($target | is-empty) {
                "fnm alias"
            } else {
                let parent = ($target | path dirname | path basename)
                $"Alias -> ($parent)"
            }
            {alias: $name, description: $target_ver}
        }
    } catch { [] }
}

# Combined version targets for `fnm use`, `fnm exec --using`, `fnm alias`, and `fnm default`.
export def fnm-targets [--fnm-dir: string]: nothing -> table<target: string, description: string> {
    let installed = (fnm-installed --fnm-dir $fnm_dir | rename target description)
    let aliases = (fnm-aliases --fnm-dir $fnm_dir | rename target description)
    let special = [[target description]; [system "Bypass fnm and use system Node.js"]]
    $aliases | append $installed | append $special | uniq-by target
}

# --- Named types ----------------------------------------------------------------------------------

type fnm-version-or-path = string@fnm-targets.target | path
type fnm-install-spec = ["lts/" codename: string@$FNM_LTS_CODENAMES] | string@[lts-latest latest] | string

# --- Root `fnm` readings (`@global` options + local `--version`) ----------------------------------

# Global configuration flags accepted before or after any fnm subcommand.
@global
export extern fnm [
    --node-dist-mirror: string                          # Node.js distribution mirror URL (default https://nodejs.org/dist)
    --fnm-dir: directory                                # Root directory for fnm Node.js installations and aliases
    --multishell-path(--fnm-multishell-path): directory  # Active shell session symlink directory ($FNM_MULTISHELL_PATH)
    --log-level: string@$FNM_LOG_LEVELS                 # Log output level
    --arch: string@$FNM_ARCHS                           # Override target Node.js binary CPU architecture
    --version-file-strategy: string@$FNM_STRATEGIES     # Version file lookup strategy (local or recursive)
    --corepack-enabled                                  # Run `corepack enable` automatically on new Node installations
    --resolve-engines?: bool                            # Resolve package.json engines.node when dotfiles are absent
    --help(-h)                                          # Print help information
]

# Print fnm version information.
export extern fnm [
    --version(-V)                                       # Print fnm version and exit
]

# --- Subcommands ----------------------------------------------------------------------------------

# List remote Node.js versions available from the distribution mirror.
export extern "fnm list-remote(ls-remote)" [
    --filter: string                                    # Filter remote versions by semver prefix or range
    --lts?: string@$FNM_LTS_CODENAMES | string          # Show LTS versions only (optionally filtered by codename)
    --sort: string@$FNM_SORTS                           # Sort order (asc or desc)
    --latest                                            # Display only the single newest matching version
]

# List all locally installed Node.js versions and their aliases.
@example "List all available Node.js versions and highlight the default one" "fnm ls"
export extern "fnm list(ls)" []

# Download and install a Node.js version by semver, LTS codename, or dotfile.
@example "Install a specific version of Node.js" "fnm i <node_version>"
@example "Install Node.js LTS" "fnm i --lts"
export extern "fnm install(i)" [
    (
        --lts                                           # Install the latest LTS Node.js release
        | --latest                                      # Install the latest current Node.js release
        | version: fnm-install-spec                     # Version (e.g. 22, v22.14.0, lts/jod; omit to read .nvmrc/.node-version)
    )?
    --progress: string@$FNM_PROGRESS                    # Download progress bar display policy
    --use                                               # Switch active shell to the installed version immediately
]

# Switch the active Node.js version in the current shell session.
@example "Use a specific version of Node.js in the current shell" "fnm use <node_version>"
export extern "fnm use" [
    --install-if-missing                                # Automatically install the requested version if not present
    --silent-if-unchanged                               # Suppress output when active Node.js version does not change
    version?: fnm-version-or-path                       # Installed version, alias, 'system', or version file path
]

# Print shell initialization commands or JSON environment variables for fnm.
export extern "fnm env" [
    (
        --shell: string@$FNM_SHELLS                     # Target shell syntax
        | --json                                        # Emit environment variables as a JSON object
    )?
    --use-on-cd                                         # Emit directory-change hook to run `fnm use` automatically
    --multi                                             # Deprecated multishell flag (enabled by default)
]

# Generate shell completion scripts for fnm to stdout.
export extern "fnm completions" [
    --shell: string@$FNM_SHELLS                         # Target shell syntax (inferred if omitted)
]

# Create or update a symbolic alias pointing to an installed Node.js version.
export extern "fnm alias" [
    to_version: string@fnm-targets.target               # Installed Node.js version or existing alias
    name: string                                        # Alias name to create or update
]

# Remove an existing fnm alias definition.
export extern "fnm unalias" [
    requested_alias: string@fnm-aliases.alias           # Alias name to remove
]

# Set an installed Node.js version as the default alias, or print the current default.
@example "Set the default Node.js version" "fnm default <node_version>"
export extern "fnm default" [
    version?: string@fnm-targets.target                 # Installed version to set as default (omit to print current)
]

# Print the currently active Node.js version in this shell.
export extern "fnm current" []

# Execute a command within the PATH context of a specific Node.js version.
export extern "fnm exec" [
    --using: fnm-version-or-path                        # Explicit Node.js version, alias, or version file path
    --using-file                                        # Deprecated flag (version files are detected automatically)
    ...command: string@command                          # Command and arguments to run under the selected Node.js version
]

# Uninstall a locally installed Node.js version and remove its aliases.
@example "Uninstall a given Node.js version" "fnm uni <node_version>"
export extern "fnm uninstall(uni)" [
    version?: string@fnm-installed.version              # Installed Node.js version to remove
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
