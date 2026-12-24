# Completions for starship, in the completion language. `custom.<name>` and `env_var.<name>`
# modules complete from starship.toml and the environment.

const starship_completion_shells = {
    bash: "Bourne Again SHell completions",
    elvish: "Elvish shell completions",
    fish: "Friendly Interactive Shell completions",
    nushell: "Nushell completions",
    powershell: "PowerShell completions",
    pwsh: "PowerShell completions (alias)",
    "power-shell": "PowerShell completions (alias)",
    zsh: "Z shell completions",
}

const starship_init_shells = {
    bash: "Bourne Again SHell init script",
    cmd: "Windows Command Prompt (Clink Lua) init script",
    elvish: "Elvish shell init script",
    fish: "Friendly Interactive Shell init script",
    ion: "Ion shell init script",
    nu: "Nushell init script",
    powershell: "PowerShell init script",
    tcsh: "TENEX C Shell init script",
    xonsh: "Xonsh shell init script",
    zsh: "Z shell init script",
}

const starship_presets = {
    "bracketed-segments": "Preset wrapping module outputs in square brackets",
    "catppuccin-powerline": "Catppuccin-themed powerline prompt preset",
    "gruvbox-rainbow": "Gruvbox Dark rainbow powerline prompt preset",
    jetpack: "Minimalist pseudo-minimalist prompt inspired by Geometry and Spaceship",
    "nerd-font-symbols": "Use Nerd Font glyphs across all prompt modules",
    "no-empty-icons": "Hide language/tool icons when no version is detected",
    "no-nerd-font": "Use plain Unicode symbols without Nerd Font glyphs",
    "no-runtime-versions": "Hide language runtime version numbers in the prompt",
    "pastel-powerline": "Pastel-colored powerline prompt preset",
    "plain-text-symbols": "Plain ASCII text symbols for environments without Unicode",
    "pure-preset": "Emulate the Pure zsh prompt layout and colors",
    "tokyo-night": "Tokyo Night powerline prompt preset",
}

const starship_statusline_providers = {
    "claude-code": "Render statusline profile consuming Claude Code JSON from stdin",
    claude: "Alias for claude-code statusline provider",
}

const starship_modules = {
    aws: "Current AWS profile, region, and credentials expiration",
    azure: "Current Azure subscription",
    battery: "Device battery charge percentage and charging state",
    buf: "Installed Buf CLI version",
    bun: "Installed Bun runtime version",
    c: "Detected C compiler name and version",
    character: "Prompt character indicating previous command success, error, or vi mode",
    claude_context: "Claude Code context window usage",
    claude_cost: "Claude Code session cost",
    claude_model: "Active Claude Code model",
    cmake: "Installed CMake version",
    cmd_duration: "Execution duration of the previous command",
    cobol: "Installed COBOL compiler version",
    conda: "Active Conda virtual environment",
    container: "Containerized environment indicator (Docker, Podman, LXC, systemd-nspawn)",
    cpp: "Detected C++ compiler name and version",
    crystal: "Installed Crystal version",
    custom: "All user-defined [custom.<name>] modules",
    daml: "Active Daml SDK version",
    dart: "Installed Dart SDK version",
    deno: "Installed Deno runtime version",
    directory: "Current working directory path and repo root truncation",
    direnv: "Current direnv allow/load status",
    docker_context: "Active Docker context",
    dotnet: "Pinned or installed .NET SDK version",
    elixir: "Installed Elixir and OTP versions",
    elm: "Installed Elm version",
    env_var: "Environment variable value(s) configured under [env_var]",
    erlang: "Installed Erlang/OTP version",
    fennel: "Installed Fennel compiler version",
    fill: "Horizontal filler padding between left and right modules",
    fortran: "Detected Fortran compiler name and version",
    fossil_branch: "Active Fossil branch",
    fossil_metrics: "Added, deleted, and modified line counts in Fossil checkout",
    gcloud: "Active Google Cloud account, project, and region",
    git_branch: "Active Git branch and remote tracking target",
    git_commit: "Current Git commit hash and tag",
    git_metrics: "Added and deleted line counts in the Git working tree",
    git_state: "In-progress Git operation (rebase, merge, cherry-pick, bisect)",
    git_status: "Git working tree status symbols (staged, modified, untracked, ahead/behind)",
    gleam: "Installed Gleam version",
    golang: "Installed Go toolchain version",
    gradle: "Detected Gradle version",
    guix_shell: "Active GNU Guix shell environment indicator",
    haskell: "Detected GHC / Stack / Cabal Haskell version",
    haxe: "Installed Haxe compiler version",
    helm: "Installed Helm CLI version",
    hg_branch: "Active Mercurial branch or bookmark",
    hg_state: "In-progress Mercurial state (merge, rebase, histedit, bisect)",
    hostname: "System hostname (always or over SSH)",
    java: "Installed Java runtime version",
    jj_bookmark: "Nearest Jujutsu bookmarks on working-copy ancestors",
    jj_change: "Current Jujutsu change ID and commit description",
    jj_metrics: "Added and removed bytes/lines in current Jujutsu change",
    jj_status: "Current Jujutsu working-copy status (conflict, divergent, empty, immutable)",
    jobs: "Count of running background shell jobs",
    julia: "Installed Julia version",
    kotlin: "Installed Kotlin compiler version",
    kubernetes: "Active Kubernetes context and namespace",
    line_break: "Line break splitting multi-line prompts",
    localip: "Local IPv4 address of the host",
    lua: "Installed Lua / LuaJIT version",
    maven: "Detected Apache Maven version",
    memory_usage: "System RAM and swap usage percentage",
    meson: "Active Meson build environment and version",
    mise: "Active mise-en-place runtime manager health status",
    mojo: "Installed Mojo version",
    nats: "Active NATS context",
    netns: "Active Linux network namespace",
    nim: "Installed Nim compiler version",
    nix_shell: "Active Nix shell environment (pure, impure, name)",
    nodejs: "Installed Node.js version",
    ocaml: "Installed OCaml version and opam switch",
    odin: "Installed Odin compiler version",
    opa: "Installed Open Policy Agent version",
    openstack: "Active OpenStack cloud and project",
    os: "Current operating system icon or name",
    package: "Current project package version (Cargo.toml, package.json, pyproject.toml, etc.)",
    perl: "Installed Perl version",
    php: "Installed PHP version",
    pijul_channel: "Active Pijul channel",
    pixi: "Active Pixi environment and version",
    pulumi: "Active Pulumi stack, organization, and version",
    purescript: "Installed PureScript version",
    python: "Installed Python version and active virtualenv",
    quarto: "Installed Quarto CLI version",
    raku: "Installed Raku and Rakudo VM version",
    red: "Installed Red version",
    rlang: "Installed R language version",
    ruby: "Installed Ruby version and gemset/rbenv variables",
    rust: "Active Rust toolchain version",
    scala: "Installed Scala compiler version",
    scaleway: "Active Scaleway profile",
    shell: "Current interactive shell indicator",
    shlvl: "Current shell nesting depth ($SHLVL)",
    singularity: "Active Singularity / Apptainer container image",
    solidity: "Detected Solidity compiler (solc) version",
    spack: "Active Spack environment",
    status: "Exit code or signal name of the previous command",
    sudo: "Cached sudo credentials indicator",
    swift: "Installed Swift toolchain version",
    terraform: "Active Terraform workspace and version",
    time: "Current local or UTC clock time",
    typst: "Installed Typst CLI version",
    username: "Current user name (root, SSH, or always)",
    vagrant: "Installed Vagrant version",
    vcs: "Umbrella version-control discovery module",
    vcsh: "Active vcsh repository",
    vlang: "Installed V language version",
    xmake: "Installed XMake build utility version",
    zig: "Installed Zig compiler version",
}

const starship_subcommands = {
    "bug-report": "Create a pre-populated GitHub issue with your configuration",
    completions: "Generate starship shell completions to stdout",
    config: "Edit the starship configuration file or set a key",
    "config-schema": "Generate JSON schema for starship configuration",
    explain: "Explain the currently showing prompt modules",
    init: "Print the shell function used to execute starship",
    module: "Print a specific prompt module or list all modules",
    preset: "Print or write a built-in preset configuration",
    "print-config": "Print the computed or default starship configuration",
    prompt: "Print the full starship prompt",
    session: "Generate a random 16-character session key",
    statusline: "Print a statusline using a provider profile",
    time: "Print current epoch time in milliseconds",
    timings: "Print execution timings of all active modules",
    toggle: "Toggle a boolean configuration key on a starship module",
    help: "Print help for starship or a subcommand",
}

# Read user-defined `[custom.<name>]` module names from starship.toml when present.
def starship-custom-modules []: nothing -> list<string> {
    let cfg_path = $env.STARSHIP_CONFIG? | default ([$nu.home-dir ".config" "starship.toml"] | path join)
    if not ($cfg_path | path exists) {
        return []
    }
    try {
        open $cfg_path | get -o custom | default {} | columns
    } catch {
        []
    }
}

# Open provider of common root and module configuration keys for `config` and `print-config`.
@refresh once
def starship-config-keys []: nothing -> table<value: string, description: string> {
    let root_keys = [
        {value: "format", description: "Left prompt format string"}
        {value: "right_format", description: "Right prompt format string"}
        {value: "continuation_prompt", description: "Continuation prompt string"}
        {value: "scan_timeout", description: "Timeout for scanning files in milliseconds"}
        {value: "command_timeout", description: "Timeout for commands executed by starship in milliseconds"}
        {value: "add_newline", description: "Insert blank line between shell prompts"}
        {value: "follow_symlinks", description: "Follow symlinks when checking directories"}
        {value: "palette", description: "Active color palette name"}
        {value: "palettes", description: "Custom color palette tables"}
        {value: "profiles", description: "Named prompt format profiles"}
        {value: "custom", description: "Custom command module definitions"}
    ]
    let mod_keys = ($starship_modules | transpose value description)
    $root_keys | append $mod_keys
}

# Open provider of common keymap names passed by zsh/fish/cmd hooks.
@refresh once
def starship-keymaps []: nothing -> table<value: string, description: string> {
    [
        {value: "viins", description: "Vi insert mode / default keymap"}
        {value: "vicmd", description: "Vi normal/command mode"}
        {value: "visual", description: "Vi visual selection mode"}
        {value: "replace", description: "Vi replace mode"}
        {value: "replace_one", description: "Vi single-character replace mode"}
        {value: "emacs", description: "Emacs keymap"}
        {value: "main", description: "Primary shell keymap"}
    ]
}

# Open provider of boolean module keys commonly toggled via `starship toggle`.
@refresh once
def starship-toggle-keys []: nothing -> table<value: string, description: string> {
    [
        {value: "disabled", description: "Toggle whether the module is disabled (default)"}
        {value: "truncate_to_repo", description: "Toggle repo-root path truncation on directory"}
        {value: "show_always", description: "Toggle always displaying username/hostname"}
        {value: "ssh_only", description: "Toggle SSH-only display"}
    ]
}

# A built-in module name, `custom.<name>`, or `env_var.<name>`.
type starship-module-name = [
    name: string@$starship_modules
    | "custom." custom: string@starship-custom-modules
    | "env_var." var: string@env
]

# Shell context properties flattened into prompt-rendering subcommands.
type starship-properties = (
    --status(-s): oneof<int, string>             # Status code of the previously run command
    --pipestatus: string                         # Space-separated exit status codes of pipeline stages
    --terminal-width(-w): oneof<int, string>     # Width of the current interactive terminal
    --path(-p): directory                        # Physical working directory path to render for
    --logical-path(-P): directory                # Logical working directory path ($PWD) to render for
    --cmd-duration(-d): oneof<int, string>       # Execution duration of the last command in milliseconds
    --keymap(-k): string@starship-keymaps        # Current shell keymap (fish/zsh/cmd)
    --jobs(-j): oneof<int, string>               # Number of currently running background jobs
    --shlvl: oneof<int, string>                  # Current value of $SHLVL
)

# The cross-shell prompt for astronauts.
@global [--help]
@example "Display help for a subcommand" "starship <subcommand> --help"
export extern starship [
    --help(-h)       # Print help information
    --version(-V)    # Print version information
]

# Create a pre-populated GitHub issue with information about your configuration.
export extern "starship bug-report" []

# Generate starship shell completions for your shell to stdout.
@example "Print the completion script for the specified shell" "starship completions <bash_elvish_fish_powershell_zsh>"
export extern "starship completions" [
    shell: string@$starship_completion_shells   # Shell to generate completions for
]

# Open the starship configuration file in $VISUAL / $EDITOR.
export extern "starship config" []

# Set a starship configuration key to a value in starship.toml.
export extern "starship config" [
    name: string@starship-config-keys           # Dotted TOML configuration key to update
    value: string                               # TOML or string value to assign
]

# Generate a JSON schema for the starship configuration.
export extern "starship config-schema" []

# Explain the currently showing prompt modules and their durations.
export extern "starship explain" [
    ...starship-properties
]

# Print the shell function used to execute starship.
@example "Print the starship integration code for the specified shell" "starship init <bash_elvish_fish_ion_powershell_tcsh_zsh>"
@example "Append the `starship` integration code to `~/.bashrc`" "starship init <bash> o>> <bashrc>"
@example "Append the `starship` integration code to `~/.zshrc`" "starship init <zsh> o>> <zshrc>"
@example "Display help" "starship init --help"
@example "Print the starship integration code for the specified shell" "starship init <bash_elvish_fish_ion_powershell_tcsh_zsh_nu_xonsh_cmd>"
export extern "starship init" [
    shell: [string@$starship_init_shells | path]   # Target shell name or executable path
    --print-full-init                              # Print the main phase-two initialization script
]

# Print a specific prompt module.
@example "List supported modules" "starship module --list"
export extern "starship module" [
    name: starship-module-name                     # Module to render (built-in, custom.<name>, or env_var.<name>)
    --list(-l)                                     # Also list all supported built-in modules
    ...starship-properties
]

# List all supported built-in prompt modules.
export extern "starship module" [
    (--list(-l))                                   # List all supported built-in modules
    name?: starship-module-name                    # Optional module to render after listing
    ...starship-properties
]

# Print a built-in preset config to stdout or write it to a file.
@requires [--force] [--output]
export extern "starship preset" [
    name: string@$starship_presets                 # Built-in preset name to print or export
    --output(-o): path                             # Write the preset to a file instead of stdout
    --force(-f)                                    # Overwrite the output file if it already exists
]

# List all available built-in preset names.
export extern "starship preset" [
    (--list(-l))                                   # List all built-in preset names
    name?: string@$starship_presets                # Optional preset name
]

# Print the computed or default starship configuration.
export extern "starship print-config" [
    --default(-d)                                  # Print the default instead of the computed config
    ...name: string@starship-config-keys           # Configuration sections or dotted keys to print
]

# Print the full starship prompt.
export extern "starship prompt" [
    (
        --right                                    # Print the right prompt instead of the left prompt
        | --profile: string                        # Print the prompt with the specified profile name
        | --continuation                           # Print the continuation prompt
    )?
    ...starship-properties
]

# Generate a random 16-character alphanumeric session key.
export extern "starship session" []

# Print the statusline for a statusline provider consuming stdin metadata.
export extern "starship statusline" [
    provider: string@$starship_statusline_providers  # Statusline provider format to parse from stdin
    --profile: string                                # Override prompt profile name (defaults to provider)
    ...starship-properties
]

# Print current UNIX epoch time in milliseconds.
export extern "starship time" []

# Print execution timings of all active prompt modules.
export extern "starship timings" [
    ...starship-properties
]

# Toggle a boolean configuration key for a given starship module.
export extern "starship toggle" [
    name: starship-module-name                     # Module table in starship.toml to toggle
    value?: string@starship-toggle-keys            # Boolean key inside the module table (default 'disabled')
]

# Print help for starship or one of its subcommands.
export extern "starship help" [
    subcommand?: string@$starship_subcommands      # Subcommand to show help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
