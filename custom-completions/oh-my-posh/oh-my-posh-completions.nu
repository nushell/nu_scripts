# Completions for oh-my-posh, in the completion language.

const omp_shells = {
    bash: "Bourne Again SHell",
    cmd: "Windows Command Prompt (Clink)",
    elvish: "Elvish shell",
    fish: "Friendly Interactive Shell",
    nu: "Nushell",
    powershell: "Windows PowerShell",
    pwsh: "PowerShell Core",
    xonsh: "Xonsh shell",
    yash: "Yet Another SHell",
    zsh: "Z shell",
}

const omp_auth_services = {
    copilot: "Authenticate against the GitHub Copilot API",
    pear: "Authenticate against the Pear Desktop API",
    ytmda: "Authenticate against the YouTube Music Desktop App (YTMDA) API",
}

const omp_config_formats = {
    json: "Export configuration as JSON (default)",
    jsonc: "Export configuration as JSON with comments (normalized to JSON)",
    toml: "Export configuration as TOML",
    tml: "Short alias for TOML format",
    yaml: "Export configuration as YAML",
    yml: "Short alias for YAML format",
}

const omp_toggle_features = {
    upgradenotice: "Automatic notification when a new oh-my-posh version is available",
    autoupgrade: "Automatic background upgrade when a new oh-my-posh version is available",
    reload: "Automatic configuration reload on every prompt render",
}

const omp_get_values = {
    accent: "Current OS accent color as #RRGGBB hex",
    millis: "Current UNIX epoch timestamp in milliseconds",
    shell: "Detected name of the current shell",
    toggles: "List of segments currently toggled off in the session cache",
    ttl: "Configured cache time-to-live in days",
    width: "Detected width of the current terminal in columns",
}

const omp_prompt_types = {
    cursor: "Cursor shape escape sequence for the current shell/vi mode",
    debug: "Debug prompt timing and segment breakdown",
    error: "Error validation prompt for invalid command lines",
    preview: "Theme preview prompt",
    primary: "Primary left prompt",
    right: "Right-aligned rprompt",
    secondary: "Multiline continuation secondary prompt",
    tooltip: "Command-specific tooltip right prompt",
    transient: "Transient collapsed prompt after command execution",
    "transient-right": "Transient right-aligned prompt after command execution",
    valid: "Valid command line prompt indicator",
}

const omp_dsc_subcommands = {
    export: "Export current resource state as JSON",
    get: "Retrieve current resource state",
    schema: "Print the JSON schema for this DSC resource",
    set: "Apply desired resource state",
    test: "Test whether current state matches desired state",
}

const omp_subcommands = {
    antigravity: "Render a prompt for Antigravity CLI statusline",
    auth: "Authenticate against an external service",
    cache: "Interact with the oh-my-posh cache",
    claude: "Render a prompt for Claude Code statusline",
    config: "Edit, export, or manage oh-my-posh configuration",
    copilot: "Render a prompt for GitHub Copilot CLI statusline",
    debug: "Print the prompt in debug mode",
    disable: "Disable an oh-my-posh feature",
    enable: "Enable an oh-my-posh feature",
    font: "List and install Nerd Fonts",
    get: "Get a runtime value from oh-my-posh",
    init: "Initialize your shell and config",
    notice: "Print the upgrade notice when a new version is available",
    print: "Print one of the prompts for a location or use-case",
    serve: "Start a persistent prompt server streaming updates over stdio",
    shell: "Retrieve or configure the current shell",
    stream: "Stream the primary prompt with incremental segment updates",
    toggle: "Toggle one or more prompt segments on or off",
    upgrade: "Upgrade oh-my-posh when a new version is available",
    version: "Print the version number of oh-my-posh",
    help: "Print help for any command",
}

# Open provider of popular Nerd Font names accepted by `oh-my-posh font install`.
@refresh once
def omp-nerd-fonts []: nothing -> table<value: string, description: string> {
    [
        {value: "0xProto", description: "0xProto Nerd Font"}
        {value: "3270", description: "IBM 3270 Nerd Font"}
        {value: "CascadiaCode", description: "Cascadia Code Nerd Font"}
        {value: "CascadiaMono", description: "Cascadia Mono Nerd Font"}
        {value: "CommitMono", description: "CommitMono Nerd Font"}
        {value: "DroidSansMono", description: "Droid Sans Mono Nerd Font"}
        {value: "FiraCode", description: "Fira Code Nerd Font"}
        {value: "FiraMono", description: "Fira Mono Nerd Font"}
        {value: "GeistMono", description: "Geist Mono Nerd Font"}
        {value: "Go-Mono", description: "Go Mono Nerd Font"}
        {value: "Hack", description: "Hack Nerd Font"}
        {value: "IBMPlexMono", description: "IBM Plex Mono Nerd Font"}
        {value: "Inconsolata", description: "Inconsolata Nerd Font"}
        {value: "Iosevka", description: "Iosevka Nerd Font"}
        {value: "IosevkaTerm", description: "Iosevka Term Nerd Font"}
        {value: "JetBrainsMono", description: "JetBrains Mono Nerd Font"}
        {value: "Lilex", description: "Lilex Nerd Font"}
        {value: "Meslo", description: "Meslo LG Nerd Font"}
        {value: "Monaspace", description: "GitHub Monaspace Nerd Font"}
        {value: "Mononoki", description: "Mononoki Nerd Font"}
        {value: "Noto", description: "Noto Nerd Font"}
        {value: "RobotoMono", description: "Roboto Mono Nerd Font"}
        {value: "SourceCodePro", description: "SauceCodePro / Source Code Pro Nerd Font"}
        {value: "UbuntuMono", description: "Ubuntu Mono Nerd Font"}
        {value: "VictorMono", description: "Victor Mono Nerd Font"}
        {value: "ZedMono", description: "Zed Mono Nerd Font"}
    ]
}

# Open provider of oh-my-posh segment names for `oh-my-posh toggle`.
@refresh once
def omp-segments []: nothing -> table<value: string, description: string> {
    [
        {value: "angular", description: "Angular CLI version"}
        {value: "argocd", description: "ArgoCD current context"}
        {value: "aws", description: "AWS profile and region"}
        {value: "az", description: "Azure subscription"}
        {value: "azd", description: "Azure Developer CLI environment"}
        {value: "azfunc", description: "Azure Functions Core Tools version"}
        {value: "battery", description: "Battery percentage and state"}
        {value: "bazel", description: "Bazel version"}
        {value: "brewfather", description: "Brewfather batch status"}
        {value: "buf", description: "Buf CLI version"}
        {value: "bun", description: "Bun runtime version"}
        {value: "carbonintensity", description: "Regional grid carbon intensity"}
        {value: "cds", description: "SAP CAP CDS version"}
        {value: "cf", description: "Cloud Foundry version"}
        {value: "cftarget", description: "Cloud Foundry target org/space"}
        {value: "claude", description: "Claude Code session metrics"}
        {value: "cmake", description: "CMake version"}
        {value: "command", description: "Custom shell command output"}
        {value: "connection", description: "Active network connection info"}
        {value: "copilot", description: "GitHub Copilot usage quota"}
        {value: "crystal", description: "Crystal version"}
        {value: "dart", description: "Dart SDK version"}
        {value: "deno", description: "Deno version"}
        {value: "docker", description: "Docker context"}
        {value: "dotnet", description: ".NET SDK version"}
        {value: "elixir", description: "Elixir version"}
        {value: "executiontime", description: "Previous command execution duration"}
        {value: "exit", description: "Previous command exit code"}
        {value: "firebase", description: "Active Firebase project"}
        {value: "flutter", description: "Flutter SDK version"}
        {value: "fossil", description: "Fossil repository status"}
        {value: "gcp", description: "Google Cloud active config/project"}
        {value: "git", description: "Git repository branch and status"}
        {value: "gitversion", description: "GitVersion semantic version"}
        {value: "go", description: "Go version"}
        {value: "haskell", description: "GHC Haskell version"}
        {value: "helm", description: "Helm version"}
        {value: "ipify", description: "Public IP address"}
        {value: "java", description: "Java runtime version"}
        {value: "jujutsu", description: "Jujutsu working-copy change and bookmarks"}
        {value: "julia", description: "Julia version"}
        {value: "kotlin", description: "Kotlin version"}
        {value: "kubectl", description: "Kubernetes context and namespace"}
        {value: "lua", description: "Lua version"}
        {value: "mercurial", description: "Mercurial repository status"}
        {value: "mojo", description: "Mojo version"}
        {value: "mvn", description: "Apache Maven version"}
        {value: "nbgv", description: "Nerdbank.GitVersioning version"}
        {value: "nightscout", description: "Nightscout glucose reading"}
        {value: "nim", description: "Nim version"}
        {value: "nix-shell", description: "Active Nix shell indicator"}
        {value: "node", description: "Node.js version"}
        {value: "npm", description: "npm version"}
        {value: "nx", description: "Nx workspace version"}
        {value: "ocaml", description: "OCaml version"}
        {value: "os", description: "Operating system icon"}
        {value: "owm", description: "OpenWeatherMap current weather"}
        {value: "path", description: "Current working directory"}
        {value: "perl", description: "Perl version"}
        {value: "php", description: "PHP version"}
        {value: "plastic", description: "Plastic SCM status"}
        {value: "pnpm", description: "pnpm version"}
        {value: "project", description: "Project package metadata version"}
        {value: "pulumi", description: "Pulumi stack and account"}
        {value: "python", description: "Python version and virtual environment"}
        {value: "quasar", description: "Quasar CLI version"}
        {value: "r", description: "R version"}
        {value: "react", description: "React package version"}
        {value: "root", description: "Elevated/root privileges indicator"}
        {value: "ruby", description: "Ruby version"}
        {value: "rust", description: "Rust toolchain version"}
        {value: "sapling", description: "Sapling SCM commit and bookmark"}
        {value: "session", description: "User and host session info"}
        {value: "shell", description: "Current shell name and version"}
        {value: "sitecore", description: "Sitecore environment"}
        {value: "spotify", description: "Currently playing Spotify track"}
        {value: "status", description: "Last exit status"}
        {value: "strava", description: "Recent Strava activity"}
        {value: "svn", description: "Subversion working copy status"}
        {value: "swift", description: "Swift version"}
        {value: "sysinfo", description: "System memory and CPU load"}
        {value: "talosctl", description: "Talos Kubernetes OS context"}
        {value: "tauri", description: "Tauri version"}
        {value: "terraform", description: "Terraform workspace and version"}
        {value: "text", description: "Static or template text segment"}
        {value: "time", description: "Current clock time"}
        {value: "ui5tooling", description: "SAP UI5 Tooling version"}
        {value: "umbraco", description: "Umbraco version"}
        {value: "unity", description: "Unity project editor and C# version"}
        {value: "upgrade", description: "Available oh-my-posh upgrade indicator"}
        {value: "v", description: "V language version"}
        {value: "vala", description: "Vala compiler version"}
        {value: "wakatime", description: "WakaTime tracked coding duration"}
        {value: "winget", description: "Available WinGet package upgrades"}
        {value: "withings", description: "Withings health metrics"}
        {value: "xmake", description: "XMake version"}
        {value: "yarn", description: "Yarn version"}
        {value: "ytm", description: "YouTube Music Desktop currently playing track"}
        {value: "zig", description: "Zig compiler version"}
    ]
}

# Shared shell runtime context flags accepted by `print` and `stream`.
type omp-render-flags = (
    --pwd: directory                 # Current physical working directory
    --pswd: string                   # Current working directory as reported by PowerShell
    --shell: string@$omp_shells      # Target shell to escape and render for
    --shell-version: string          # Version string of the calling shell
    --status: int                    # Exit status code of the last command
    --no-status                      # Indicate no command has run yet or input was cancelled
    --pipestatus: string             # Space-separated pipeline exit codes ($PIPESTATUS)
    --execution-time: number         # Execution duration of the last command in milliseconds
    --stack-count(-s): int           # Number of directory stack entries (pushd/popd)
    --terminal-width(-w): int        # Width of the terminal in columns
    --max-columns-less: int          # Columns to subtract from terminal width
    --cleared                        # Indicate whether the terminal screen was just cleared
    --eval                           # Format output suitable for shell eval
    --column: int                    # Current 1-based cursor column position
    --job-count: int                 # Number of active background jobs
    --save-cache                     # Persist updated segment cache to disk
    --escape[=]: bool                # Escape ANSI sequences for the target shell (default true)
    --force(-f)                      # Force rendering all segments regardless of conditions
)

# Shared Desired State Configuration (DSC) resource options.
type omp-dsc-flags = (
    --state(-s): string              # Inline JSON state payload for DSC operation
    --input(-i): path                # Path to JSON state file for DSC operation
    --output(-o): path               # Output file path for DSC result
    --pretty(-p)                     # Pretty-print JSON output
)

# Cross-platform prompt theme engine for any shell.
@global [--config --plain --silent --trace --help]
export extern oh-my-posh [
    --config(-c): path               # Configuration file path, built-in theme, or URL
    --plain                          # Render plain text output without ANSI color sequences
    --silent                         # Suppress all standard output
    --trace                          # Enable verbose execution trace logging
    --version                        # Print the version number and exit
    --init(-i)                       # Initialize shell (deprecated; prefer `oh-my-posh init`)
    --shell(-s): string@$omp_shells  # Target shell name (deprecated on root command)
    --help(-h)                       # Print help information
]

# Render a prompt for Antigravity CLI statusline integration (reads JSON from stdin).
export extern "oh-my-posh antigravity" [
    --max-columns-less: int          # Columns to subtract from terminal width
]

# Authenticate interactively against a supported external service API.
export extern "oh-my-posh auth" [
    service?: string@$omp_auth_services  # Service to authenticate against
]

# Interact with the oh-my-posh device and session cache.
@global [--session]
export extern "oh-my-posh cache" [
    --session(-s)                    # Operate on the session cache rather than the device cache
]

# Print the directory path used by the oh-my-posh cache.
export extern "oh-my-posh cache path" []

# Remove all cached values from the oh-my-posh cache.
export extern "oh-my-posh cache clear" []

# Print a detailed dump of cached values.
export extern "oh-my-posh cache show" []

# Set the device cache time-to-live (TTL) in days.
export extern "oh-my-posh cache ttl" [
    days: int                        # Cache time-to-live duration in days
]

# Render a prompt for Claude Code statusline integration (reads JSON from stdin).
export extern "oh-my-posh claude" [
    --max-columns-less: int          # Columns to subtract from terminal width
]

# Interact with the active oh-my-posh configuration.
export extern "oh-my-posh config" []

# Open the active session configuration file in $EDITOR.
export extern "oh-my-posh config edit" []

# Export or migrate your configuration to JSON, TOML, or YAML.
export extern "oh-my-posh config export" [
    --format(-f): string@$omp_config_formats  # Target configuration format (default json)
    --output(-o): path                        # Destination file path (prints to stdout if omitted)
]

# Record live segment and template context data into a deterministic fixture file.
@requires [--themes] [--sanitize]
export extern "oh-my-posh config export data" [
    --output(-o): path               # Data file path to write recorded JSON to
    --sanitize                       # Scrub user, host, path, and cloud identity from recorded data
    --data: path                     # Existing template data file to seed recording with
    --themes: directory              # Directory of themes to record and merge (requires --sanitize)
]

# Export your rendered prompt configuration to a crisp SVG image.
@at-most-one [--data-derive --data-only]
export extern "oh-my-posh config export image" [
    --output(-o): path               # Output .svg image file path
    --font-family: string            # CSS font-family stack for the exported SVG
    --data: path                     # Template data file (json/yaml/toml) to render deterministically
    --data-derive                    # Derive live segment state before overlaying --data
    --data-only                      # Render exclusively from --data without probing live machine
    --terminal-width: int            # Number of terminal columns to render canvas at (default 120)
    --cell-width: number             # Horizontal cell advance as a multiple of font-size
    --line-height: number            # Vertical row advance as a multiple of font-size
    --fill-ascent: number            # Segment background reach above baseline as font-size multiple
    --fill-descent: number           # Segment background reach below baseline as font-size multiple
    --background-color: string       # Fallback #RRGGBB canvas background color
]

# Manage oh-my-posh configuration via Desired State Configuration (DSC).
export extern "oh-my-posh config dsc" [
    action?: string@$omp_dsc_subcommands  # DSC operation to run
    ...omp-dsc-flags
]

# Render a prompt for GitHub Copilot CLI statusline integration (reads JSON from stdin).
export extern "oh-my-posh copilot" [
    --max-columns-less: int          # Columns to subtract from terminal width
]

# Print the prompt with per-segment timing and debug diagnostics.
export extern "oh-my-posh debug" [
    --pwd: directory                 # Working directory to evaluate segments in
    --shell: string@$omp_shells      # Shell name (deprecated hidden flag)
]

# Disable an oh-my-posh runtime feature in the persistent device cache.
@example "Disable live reloading" "oh-my-posh disable reload"
export extern "oh-my-posh disable" [
    feature?: string@$omp_toggle_features  # Feature to disable
]

# Enable an oh-my-posh runtime feature in the persistent device cache.
@example "Enable live reloading" "oh-my-posh enable reload"
export extern "oh-my-posh enable" [
    feature?: string@$omp_toggle_features  # Feature to enable
]

# Manage Nerd Fonts installation and inspection.
export extern "oh-my-posh font" []

# List all available Nerd Fonts one per line.
export extern "oh-my-posh font list" []

# Install a Nerd Font by name, HTTPS URL, or local .zip archive.
export extern "oh-my-posh font install" [
    font: [string@omp-nerd-fonts | path]   # Nerd Font name, URL, or local .zip file path
    --zip-folder: string                   # Subfolder inside the zip archive to install fonts from
]

# Manage installed Nerd Fonts via Desired State Configuration (DSC).
export extern "oh-my-posh font dsc" [
    action?: string@$omp_dsc_subcommands   # DSC operation to run
    ...omp-dsc-flags
]

# Get a runtime variable or cache setting from oh-my-posh.
@example "Display current shell name" "oh-my-posh get shell"
export extern "oh-my-posh get" [
    value?: string@$omp_get_values   # Runtime variable to retrieve
]

# Initialize shell integration script for a target shell.
@example "Initialize for PowerShell" "oh-my-posh init pwsh --config <path_to_theme> | Invoke-Expression"
export extern "oh-my-posh init" [
    shell?: string@$omp_shells       # Shell to generate initialization code for
    --print(-p)                      # Print the full initialization script directly
    --strict(-s)                     # Resolve the oh-my-posh executable strictly via PATH
    --debug                          # Output initialization debug diagnostics
    --eval                           # Emit full initialization script suitable for eval
]

# Print the upgrade notice when a newer oh-my-posh release is available.
export extern "oh-my-posh notice" []

# Print a prompt variant for the given prompt location or use-case.
@at-most-one [--data-derive --data-only]
export extern "oh-my-posh print" [
    type?: string@$omp_prompt_types  # Prompt kind to render
    ...omp-render-flags
    --command: string                # Command word to look up when rendering `tooltip`
    --data: path                     # Template data file (json/yaml/toml) to render with
    --data-derive                    # Derive live segment state before overlaying --data
    --data-only                      # Render exclusively from --data without probing live machine
    --vi-modes: string               # Comma-separated vi modes to render as a JSON map
    --interrupted                    # Indicate that the previous command was interrupted
]

# Start a persistent prompt server streaming prompt updates over stdio or a FIFO.
export extern "oh-my-posh serve" [
    --shell: string@$omp_shells      # Shell to serve prompts for
    --request-pipe: path             # Named FIFO pipe to read requests from instead of stdin
    --json                           # Exchange newline-delimited JSON requests and prompt records
]

# Inspect or configure the current shell integration.
export extern "oh-my-posh shell" []

# Print the detected name of the current shell.
export extern "oh-my-posh shell get" []

# Manage shell rc initialization via Desired State Configuration (DSC).
export extern "oh-my-posh shell dsc" [
    action?: string@$omp_dsc_subcommands   # DSC operation to run
    ...omp-dsc-flags
]

# Stream the primary prompt with incremental NUL-delimited updates as segments resolve.
export extern "oh-my-posh stream" [
    ...omp-render-flags
]

# Toggle one or more segments on or off in the current session cache.
export extern "oh-my-posh toggle" [
    segment: string@omp-segments     # First segment name to toggle
    ...segments: string@omp-segments # Additional segment names to toggle
]

# Upgrade the oh-my-posh binary when a new release is available.
export extern "oh-my-posh upgrade" [
    --force(-f)                      # Force re-installation even when already on the latest version
    --auto                           # Respect the configured cache check interval for auto-upgrades
    --debug                          # Print upgrade timing and debug logs
]

# Print the version number (and build date with --verbose) of oh-my-posh.
export extern "oh-my-posh version" [
    --verbose(-v)                    # Also print build date metadata
]

# Print help for oh-my-posh or one of its subcommands.
export extern "oh-my-posh help" [
    subcommand?: string@$omp_subcommands   # Subcommand to display help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
