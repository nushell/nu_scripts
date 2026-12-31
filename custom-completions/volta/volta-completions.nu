# Completions for volta, the hassle-free JavaScript toolchain manager and launcher.
# Load with `use volta-completions.nu *`.

# --- Constant value sets --------------------------------------------------------------------------

const VOLTA_CORE_TOOLS = {
    node: "Node.js JavaScript runtime"
    npm: "Node Package Manager"
    yarn: "Yarn package manager"
    pnpm: "Performant npm package manager"
}

const VOLTA_LIST_TOOLS = {
    all: "Show every runtime, package manager, and package in the toolchain"
    node: "Show cached and active Node.js versions"
    npm: "Show cached and active npm versions"
    yarn: "Show cached and active Yarn versions"
    pnpm: "Show cached and active pnpm versions"
}

const VOLTA_LIST_FORMATS = {
    human: "Formatted human-readable summary (TTY default)"
    plain: "Machine-parseable plain line output (non-TTY default)"
}

const VOLTA_SHELLS = {
    bash: "Bourne Again SHell completions"
    zsh: "Z shell completions"
    fish: "Friendly Interactive SHell completions"
    powershell: "PowerShell completions"
    elvish: "Elvish shell completions"
}

const VOLTA_VERSION_TAGS = {
    lts: "Latest Long-Term Support release"
    latest: "Latest current release"
}

# --- Dynamic `$VOLTA_HOME` / `~/.volta` providers -------------------------------------------------

def volta-resolve-home []: nothing -> string {
    let env_home = ($env | get -o VOLTA_HOME | default "")
    if not ($env_home | is-empty) {
        return ($env_home | path expand)
    }
    let home = ($nu.home-dir | default ($env | get -o HOME | default ""))
    ($home | path join ".volta")
}

# Installed tool versions in `$VOLTA_HOME/tools/image/<tool>/<version>`, keyed by `tool` for joins.
export def volta-tool-versions []: nothing -> table<tool: string, version: string, description: string> {
    let image_dir = ((volta-resolve-home) | path join "tools" "image")
    if not ($image_dir | path exists) { return [] }
    [node npm yarn pnpm]
    | each {|kind|
        let kind_dir = ($image_dir | path join $kind)
        if ($kind_dir | path exists) {
            try {
                %ls $kind_dir
                | where type == dir
                | each {|entry|
                    let ver = ($entry.name | path basename)
                    {tool: $kind, version: $ver, description: $"Cached ($kind) ($ver)"}
                }
            } catch { [] }
        } else {
            []
        }
    }
    | flatten
}

# Globally installed packages in `$VOLTA_HOME/tools/user/packages`.
export def volta-packages []: nothing -> table<tool: string, description: string> {
    let pkg_dir = ((volta-resolve-home) | path join "tools" "user" "packages")
    if not ($pkg_dir | path exists) { return [] }
    try {
        %ls $pkg_dir
        | where {|e| ($e.name | str ends-with ".json") }
        | each {|entry|
            let data = (try { open $entry.name } catch { {} })
            let name = ($data | get -o name | default ($entry.name | path parse | get stem))
            let ver = ($data | get -o version | default "")
            let desc = if ($ver | is-empty) { "Volta user package" } else { $"Installed v($ver)" }
            {tool: $name, description: $desc}
        }
    } catch { [] }
}

# Shims available in `$VOLTA_HOME/bin`.
export def volta-shims []: nothing -> table<name: string, description: string> {
    let bin_dir = ((volta-resolve-home) | path join "bin")
    if not ($bin_dir | path exists) { return [] }
    try {
        %ls $bin_dir
        | each {|entry|
            let n = ($entry.name | path basename)
            {name: $n, description: "Volta toolchain shim"}
        }
        | where {|r| not ($r.name in ["volta" "volta-shim" "volta-migrate"]) }
    } catch { [] }
}

# --- Structured `tool[@version]` and `KEY=val` sequences ------------------------------------------

type volta-tool-spec = [
    (
        tool: string@$VOLTA_CORE_TOOLS
        | tool: string@volta-packages.tool
        | tool: text
    )
    (
        "@"
        (
            version: string@volta-tool-versions.version
            | version: string@$VOLTA_VERSION_TAGS
            | version: text
        )
    )?
]

type volta-env-assignment = [(key: string@env | key: text) "=" value: text]

type volta-npm-version = string@volta-tool-versions.version(tool: npm) | string@[latest] | string
type volta-yarn-version = string@volta-tool-versions.version(tool: yarn) | string@[latest] | string
type volta-pnpm-version = string@volta-tool-versions.version(tool: pnpm) | string@[latest] | string

# --- Root `volta` readings (`@global` verbosity/quiet + local `--version`) ------------------------

# Global diagnostic verbosity flags accepted before or after any volta subcommand.
@global
@at-most-one [--verbose --quiet]
@example "Display help" "volta help"
@example "Display help for a subcommand" "volta help <fetch_install_uninstall_pin_list_completions_which_setup_run_help>"
export extern volta [
    --verbose                                           # Enable verbose diagnostic logging
    --very-verbose                                      # Enable trace-level diagnostic logging
    --quiet(--silent)                                   # Suppress unnecessary console output
    --help(-h)                                          # Print help information
]

# Print the current version of Volta.
export extern volta [
    --version(-v)                                       # Print the current version of Volta
]

# --- Subcommands ----------------------------------------------------------------------------------

# Fetch one or more tools into the local Volta cache without activating them.
export extern "volta fetch" [
    ...tools: volta-tool-spec                           # Tools to fetch (e.g. node@lts, yarn@latest, typescript@^5)
]

# Set the default version of a runtime, package manager, or global package in your toolchain.
@example "Install the latest version of a tool" "volta install <node_npm_yarn_package_name>"
@example "Install a specific version of a tool" "volta install <node_npm_yarn>@version"
export extern "volta install" [
    ...tools: volta-tool-spec                           # Tools to install (e.g. node@22, pnpm@latest, tsx)
]

# Uninstall a global package tool from your Volta toolchain.
export extern "volta uninstall" [
    tool: string@volta-packages.tool | string@$VOLTA_CORE_TOOLS | string  # Tool or package name to uninstall
]

# Pin the current project's Node.js runtime or package manager in package.json.
@example "Choose a tool version for a project (will store it in `package.json`)" "volta pin <node_npm_yarn>@version"
export extern "volta pin" [
    ...tools: volta-tool-spec                           # Runtime or package manager to pin (e.g. node@lts, yarn@1)
]

# Display installed runtimes, package managers, and packages in the Volta toolchain.
export extern "volta list(ls)" [
    --format: string@$VOLTA_LIST_FORMATS                # Output format (human or plain)
    (
        --current(-c)                                   # Show currently active tool(s) only
        | --default(-d)                                 # Show user default tool(s) only
    )?
    tool?: string@$VOLTA_LIST_TOOLS | string@volta-packages.tool | string@volta-shims.name | string  # Filter by 'all', 'node', 'npm', 'yarn', 'pnpm', or package/bin
]

# Generate shell completion scripts for Volta.
export extern "volta completions" [
    --output(-o): path                                  # Write generated completions to file instead of stdout
    --force(-f)                                         # Overwrite existing output file if present
    shell: string@$VOLTA_SHELLS                         # Target shell
]

# Locate the actual underlying binary resolved and invoked by Volta's shim.
export extern "volta which" [
    binary: string@volta-shims.name | string@$VOLTA_CORE_TOOLS | string  # Binary name to resolve (e.g. node, npm, tsc)
]

# Configure shell profile scripts and regenerate Volta shims for the current user.
export extern "volta setup" []

# Run a command with custom Node, npm, npx, Yarn, pnpm versions and environment variables.
@options-first
export extern "volta run" [
    --node: string@volta-tool-versions.version(tool: node) | string@$VOLTA_VERSION_TAGS | string  # Custom Node.js version to run with
    (
        --npm: volta-npm-version                        # Custom npm version to run with
        | --bundled-npm                                 # Force using the npm version bundled with Node.js
    )?
    --npx: string                                       # Custom npx version override
    (
        --yarn: volta-yarn-version                      # Custom Yarn version to run with
        | --no-yarn                                     # Hide Yarn from PATH during execution
    )?
    (
        --pnpm: volta-pnpm-version                      # Custom pnpm version to run with
        | --no-pnpm                                     # Hide pnpm from PATH during execution
    )?
    --env*: volta-env-assignment                        # Set NAME=value environment variable (repeatable)
    ...command: string@command                          # Command and arguments to execute in the custom toolchain
]

# Deprecated Volta `use` subcommand (replaced by `volta install` and `volta pin`).
export extern "volta use" [
    ...args: string                                     # Deprecated arguments
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
