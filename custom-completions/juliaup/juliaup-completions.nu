# Completions for juliaup, the Julia version manager (from JuliaLang/juliaup src/cli.rs).
# Load with `use juliaup-completions.nu *`.

# Resolve the path to juliaup.json respecting JULIAUP_DEPOT_PATH.
def juliaup-config-path []: nothing -> string {
    let depot = ($env.JULIAUP_DEPOT_PATH? | default "" | str trim)
    if ($depot | is-empty) {
        "~/.julia/juliaup/juliaup.json" | path expand
    } else {
        $depot | path expand | path join "juliaup" "juliaup.json"
    }
}

# Installed Julia channels read directly from ~/.julia/juliaup/juliaup.json in pure Nushell.
@refresh --watch [~/.julia/juliaup/juliaup.json]
def juliaup-installed []: nothing -> table<value: string, description: string> {
    try {
        let cfg_path = (juliaup-config-path)
        if not ($cfg_path | path exists) { return [] }
        let cfg = (open $cfg_path)
        let default_ch = ($cfg.Default? | default "")
        $cfg.InstalledChannels?
        | default {}
        | transpose value info
        | each {|row|
            let detail = if ($row.info.Version? != null) {
                $"Julia ($row.info.Version)"
            } else if ($row.info.Command? != null) {
                $"Linked to ($row.info.Command)"
            } else if ($row.info.Target? != null) {
                $"Alias to +($row.info.Target)"
            } else {
                "Installed channel"
            }
            let suffix = if $row.value == $default_ch { " (default)" } else { "" }
            {value: $row.value, description: $"($detail)($suffix)"}
        }
        | sort-by value
    } catch { [] }
}

const JULIAUP_STD_CHANNELS = {
    release: "Latest stable Julia release"
    lts: "Long-term support Julia release"
    beta: "Latest Julia beta release"
    alpha: "Latest Julia alpha release"
    rc: "Latest Julia release candidate"
    nightly: "Latest nightly build from Julia master"
}

const JULIAUP_ARCHS = {
    x64: "64-bit x86_64 architecture"
    x86: "32-bit i686 architecture"
    aarch64: "64-bit ARM64 architecture"
}

const JULIAUP_VARIANTS = {
    opt: "Optimized nightly or release build variant"
    assert: "Assertions-enabled build variant"
}

const JULIAUP_SELF_CHANNELS = {
    release: "Stable juliaup release channel"
    releasepreview: "Pre-release juliaup preview channel"
    dev: "Development juliaup build channel"
}

const JULIAUP_SHELLS = {
    bash: "Bourne Again SHell"
    elvish: "Elvish shell"
    fish: "Friendly Interactive SHell"
    nushell: "Nushell"
    powershell: "PowerShell"
    zsh: "Z shell"
}

const JULIAUP_AUTOINSTALL = {
    true: "Automatically install missing Julia channels requested via +channel"
    false: "Never auto-install missing Julia channels"
    default: "Prompt interactively in terminals and error in non-interactive runs"
}

type juliaup-channel-spec = [base: oneof<string@juliaup-installed, string@$JULIAUP_STD_CHANNELS> ("+" variant: string@$JULIAUP_VARIANTS)* ("~" arch: string@$JULIAUP_ARCHS)?] | string
type juliaup-installed-channel = string@juliaup-installed | string
type juliaup-link-target = path | ["+" channel: juliaup-installed-channel]

# The Julia Version Manager.
export extern juliaup [
    --help(-h)  # Print help information
    --version(-V)  # Print version information
]

# Set the default Julia version.
export extern "juliaup default" [
    channel: juliaup-installed-channel  # Installed Julia channel to make default
    --help(-h)  # Print help information
]

# Add one or more Julia versions or channels to your system.
export extern "juliaup add" [
    --help(-h)  # Print help information
    (...channels: juliaup-channel-spec)+  # Julia channels or versions to install (e.g. release, lts, 1.11, nightly~x64)
]

# Link an existing Julia binary or +channel alias to a custom channel name.
@options-first
export extern "juliaup link" [
    --help(-h)  # Print help information
    channel: string  # Name of the new custom channel to create
    target: juliaup-link-target  # Path to Julia executable or +channel alias target
    ...args: string@(argv-of julia)  # Additional command-line arguments passed to the linked Julia binary
]

# List all available Julia channels in the version database.
export extern "juliaup list(ls)" [
    --help(-h)  # Print help information
]

# Update all installed channels or a specific channel to the latest Julia version.
export extern "juliaup update(up)" [
    channel?: juliaup-installed-channel  # Specific installed channel to update (updates all if omitted)
    --help(-h)  # Print help information
]

# Remove one or more Julia versions or channels from your system.
export extern "juliaup remove(rm)" [
    --help(-h)  # Print help information
    (...channels: juliaup-installed-channel)+  # Installed channels or glob patterns to remove
]

# Show all installed Julia versions and active overrides.
export extern "juliaup status(st)" [
    --help(-h)  # Print help information
]

# Garbage-collect unused Julia versions on disk.
export extern "juliaup gc" [
    --prune-linked  # Also remove linked channels whose target binary no longer exists
    --help(-h)  # Print help information
]

# View or modify Juliaup configuration settings.
export extern "juliaup config" [
    --help(-h)  # Print help information
]

# Create a separate `julia-<channel>` symlink per installed channel.
export extern "juliaup config channelsymlinks" [
    value?: bool  # Enable or disable per-channel symlinks (prints current setting if omitted)
    --help(-h)  # Print help information
]

# Set minutes between automatic background updates of Juliaup (0 disables).
export extern "juliaup config backgroundselfupdateinterval" [
    value?: int  # Interval in minutes (0 to disable)
    --help(-h)  # Print help information
]

# Set minutes between automatic startup version/self-update checks (0 disables).
export extern "juliaup config startupversioncheckinterval" [
    value?: int  # Interval in minutes (0 to disable)
    --help(-h)  # Print help information
]

# Set minutes between automatic updates at Julia startup of Juliaup (0 disables).
export extern "juliaup config startupselfupdateinterval" [
    value?: int  # Interval in minutes (0 to disable)
    --help(-h)  # Print help information
]

# Add Julia binaries to PATH by modifying shell startup scripts.
export extern "juliaup config modifypath" [
    value?: bool  # Enable or disable modifying shell startup PATH
    --help(-h)  # Print help information
]

# Set minutes between automatic updates of the versions database (0 disables).
export extern "juliaup config versionsdbupdateinterval" [
    value?: int  # Interval in minutes (0 to disable)
    --help(-h)  # Print help information
]

# Configure automatic installation of missing `+channel` Julia versions.
export extern "juliaup config autoinstallchannels" [
    value?: string@$JULIAUP_AUTOINSTALL  # Auto-install policy (true, false, or default)
    --help(-h)  # Print help information
]

# Enable automatic Julia version selection from project Manifest.toml files.
export extern "juliaup config manifestversiondetect" [
    value?: bool  # Enable or disable manifest version detection
    --help(-h)  # Print help information
]

# Print help for a juliaup config subcommand.
export extern "juliaup config help" [
    subcommand?: string@[channelsymlinks backgroundselfupdateinterval startupversioncheckinterval startupselfupdateinterval modifypath versionsdbupdateinterval autoinstallchannels manifestversiondetect]  # Config setting to describe
]

# Query structured JSON configuration data for editor and IDE integrations.
export extern "juliaup api" [
    command: string@[getconfig1]  # JSON API endpoint name
    --help(-h)  # Print help information
]

# Manage this juliaup installation.
export extern "juliaup self" [
    --help(-h)  # Print help information
]

# Update the Julia versions database and juliaup itself.
export extern "juliaup self update(up)" [
    --help(-h)  # Print help information
]

# Configure the release channel used for juliaup self-updates.
export extern "juliaup self channel" [
    channel?: string@$JULIAUP_SELF_CHANNELS  # Juliaup self-update channel (prints current if omitted)
    --help(-h)  # Print help information
]

# Uninstall juliaup and managed Julia installations from the system.
export extern "juliaup self uninstall" [
    --help(-h)  # Print help information
]

# Print help for a juliaup self subcommand.
export extern "juliaup self help" [
    subcommand?: string@[update channel uninstall]  # Subcommand to describe
]

# Generate tab-completion scripts for a shell.
export extern "juliaup completions" [
    shell: string@$JULIAUP_SHELLS  # Target shell to generate completions for
    --help(-h)  # Print help information
]

# Print diagnostic path and version information about juliaup.
export extern "juliaup info" [
    --help(-h)  # Print help information
]

# Launch the Juliaup graphical user interface.
export extern "juliaup gui" [
    --help(-h)  # Print help information
]

# Manage directory-specific Julia channel overrides.
export extern "juliaup override" [
    --help(-h)  # Print help information
]

# List all active directory overrides.
export extern "juliaup override status" [
    --help(-h)  # Print help information
]

# Set the Julia channel override for a directory.
export extern "juliaup override set" [
    channel: juliaup-installed-channel  # Julia channel to use in the directory
    --path(-p): directory  # Target directory (defaults to current working directory)
    --help(-h)  # Print help information
]

# Remove directory Julia channel overrides.
export extern "juliaup override unset" [
    --nonexistent(-n)  # Remove overrides for all directories that no longer exist
    --path(-p): directory  # Target directory whose override to remove
    --help(-h)  # Print help information
]

# Print help for a juliaup override subcommand.
export extern "juliaup override help" [
    subcommand?: string@[status set unset]  # Subcommand to describe
]

# Print help for juliaup or one of its subcommands.
export extern "juliaup help" [
    subcommand?: string@[default add link list update remove status gc config api self completions info gui override]  # Subcommand to describe
]
