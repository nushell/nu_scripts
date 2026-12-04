# Completions for elan, the Lean version manager, in the completion language.
# Load with `use elan-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# The installed toolchains (`elan toolchain list`), the default one described as such.
# elan keeps them under ~/.elan/toolchains, so a change there refreshes the list.
@refresh --watch [~/.elan/toolchains ~/.elan/settings.toml]
def elan-installed []: nothing -> table<value: string, description: string> {
    let out = try { ^elan toolchain list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it != "no installed toolchains" and $it != ""
    | parse --regex '^(?<value>\S+)\s*(?:\((?<description>[^)]*)\))?$'
    | update description {|r| if ($r.description | is-empty) { "installed" } else { $"installed, ($r.description)" } }
}

# Release channels elan resolves to a concrete toolchain.
const ELAN_CHANNELS = [[value description];
    [stable "Latest stable Lean release"]
    [beta "Latest release candidate"]
    [nightly "Latest nightly build"]
]

# A toolchain to install: a channel, or a release (`leanprover/lean4:v4.9.0`).
type elan-toolchain = string@$ELAN_CHANNELS | [origin: string@[leanprover/lean4 leanprover/lean4-nightly] ":" version: string@[stable beta nightly]]

# Any toolchain: an installed one, or one to install.
type elan-any-toolchain = string@elan-installed | elan-toolchain

# --- elan -----------------------------------------------------------------------------------------

# Manage Lean toolchains.
export extern elan [
    --verbose(-v)  # Enable verbose output
    --version(-V)  # Print version information
    --help(-h)  # Print help
]

# Show the active and installed toolchains.
export extern "elan show" [
    --help(-h)  # Print help
]

# Install a toolchain (and make it the default if there is none).
export extern "elan install" [
    toolchain: elan-toolchain  # Toolchain to install
    --help(-h)  # Print help
]

# Uninstall toolchains.
export extern "elan uninstall" [
    ...toolchains: string@elan-installed  # Toolchains to uninstall
    --help(-h)  # Print help
]

# Set the default toolchain.
export extern "elan default" [
    toolchain: elan-any-toolchain  # Toolchain to use by default
    --help(-h)  # Print help
]

# Modify or query the installed toolchains.
export extern "elan toolchain" [
    --help(-h)  # Print help
]

# List the installed toolchains.
export extern "elan toolchain list" [
    --help(-h)  # Print help
]

# Install a toolchain.
@alias [add]
export extern "elan toolchain install" [
    ...toolchains: elan-toolchain  # Toolchains to install
    --no-self-update  # Don't update elan while installing
    --help(-h)  # Print help
]

# Uninstall a toolchain.
@alias [remove]
export extern "elan toolchain uninstall" [
    ...toolchains: string@elan-installed  # Toolchains to uninstall
    --help(-h)  # Print help
]

# Create a custom toolchain by symlinking to a directory.
export extern "elan toolchain link" [
    toolchain: string@none  # Name of the custom toolchain
    path: directory  # Directory of a Lean build to link
    --help(-h)  # Print help
]

# Garbage-collect toolchains not used by any known project.
export extern "elan toolchain gc" [
    --delete  # Delete the collected toolchains instead of only reporting them
    --json  # Format the output as JSON
    --help(-h)  # Print help
]

# Describe a toolchain subcommand.
export extern "elan toolchain help" [
    subcommand?: string@[list install uninstall link gc]  # Subcommand to describe
]

# Modify directory toolchain overrides.
export extern "elan override" [
    --help(-h)  # Print help
]

# List directory toolchain overrides.
export extern "elan override list" [
    --help(-h)  # Print help
]

# Set the override toolchain for a directory.
@alias [add]
export extern "elan override set" [
    toolchain: elan-any-toolchain  # Toolchain to use in this directory
    --help(-h)  # Print help
]

# Remove the override toolchain for a directory.
@alias [remove]
export extern "elan override unset" [
    --nonexistent  # Remove the overrides of all directories that no longer exist
    --path: directory  # Directory whose override to remove (default: the current one)
    --help(-h)  # Print help
]

# Describe an override subcommand.
export extern "elan override help" [
    subcommand?: string@[list set unset]  # Subcommand to describe
]

# Run a command with an environment configured for a given toolchain.
export extern "elan run" [
    toolchain: elan-any-toolchain  # Toolchain to run with
    ...command: string@command  # Command to run
    --install  # Install the requested toolchain if needed
    --help(-h)  # Print help
]

# Show which binary will run for a command.
export extern "elan which" [
    command: string@[lean lake leanc leanmake leanpkg]  # Command to look up
    --help(-h)  # Print help
]

# Modify the elan installation.
export extern "elan self" [
    --help(-h)  # Print help
]

# Download and install updates to elan.
export extern "elan self update" [
    --help(-h)  # Print help
]

# Uninstall elan.
export extern "elan self uninstall" [
    -y  # Don't ask for confirmation
    --help(-h)  # Print help
]

# Describe a self subcommand.
export extern "elan self help" [
    subcommand?: string@[update uninstall]  # Subcommand to describe
]

# Generate a completion script for a shell.
export extern "elan completions" [
    shell: string@[zsh bash fish powershell elvish]  # Shell to generate the script for
]

# Describe elan or one of its subcommands.
export extern "elan help" [
    subcommand?: string@[show install uninstall default toolchain override run which self completions]  # Subcommand to describe
]
