# Completions for elan, the Lean version manager, in the completion language.
# Load with `use elan-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# elan's home directory: $ELAN_HOME, else ~/.elan.
def elan-home []: nothing -> path {
    $env.ELAN_HOME? | default ($nu.home-dir | path join .elan)
}

# The installed toolchains (`elan toolchain list`), the default one described as such.
# elan keeps them under ~/.elan/toolchains, so a change there refreshes the list.
@refresh --watch [lean-toolchain ~/.elan/toolchains ~/.elan/settings.toml]
def elan-installed []: nothing -> table<value: string, description: string> {
    let out = try { ^elan toolchain list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout
    | lines
    | where $it != "no installed toolchains" and $it != ""
    | parse --regex '^(?<value>\S+)\s*(?:\((?<description>[^)]*)\))?$'
    | update description {|r|
        if ($r.description | is-empty) { "installed" } else { $"installed, ($r.description)" }
    }
}

# The directories with a toolchain override in settings.toml, described by their toolchain.
def elan-overrides []: nothing -> table<value: string, description: string> {
    try {
        open (elan-home | path join settings.toml)
        | get -o overrides
        | default {}
        | transpose value description
    } catch { [] }
}

# Release channels elan resolves to a concrete toolchain.
const ELAN_CHANNELS = {
    stable: "Latest stable Lean release"
    beta: "Latest release candidate"
    nightly: "Latest nightly build"
}

# Where toolchains come from.
const ELAN_ORIGINS = {
    "leanprover/lean4": "Lean 4 releases"
    "leanprover/lean4-nightly": "Lean 4 nightly builds"
}

# The programs a toolchain provides.
const ELAN_BINARIES = {
    lean: "The Lean compiler and theorem prover"
    lake: "Lean's build tool and package manager"
    leanc: "The C compiler wrapper"
    leanchecker: "The kernel checker"
    leanmake: "The Makefile wrapper"
    leanpkg: "The Lean 3 package manager"
}

# A release: a channel, a dated nightly (nightly-2026-01-15) or a version (v4.15.0).
type elan-release = string@$ELAN_CHANNELS
    | ["nightly-" year: int "-" month: int "-" day: int]
    | [("v")? major: int "." minor: int ("." patch: int)? ("-" prerelease: string)?]
    | string

# A toolchain to install: `[origin:]release` (stable, leanprover/lean4:v4.15.0).
type elan-toolchain = [
    ((origin: string@$ELAN_ORIGINS | [owner: string "/" repo: string]) ":")?
    release: elan-release
]

# Any toolchain: an installed one, or one to install.
type elan-any-toolchain = string@elan-installed | elan-toolchain

# --- elan -----------------------------------------------------------------------------------------

# Print help or the version.
export extern elan [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version information
    )
]

# Manage Lean toolchains.
export extern elan [
    --verbose(-v)  # Enable verbose output
]

# Show the active and installed toolchains.
export extern "elan show" [
    --help(-h)  # Print help
]

# Install toolchains (and make the first the default if there is none).
export extern "elan install" [
    ...toolchains: elan-toolchain  # Toolchains to install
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

# Install toolchains.
export extern "elan toolchain install(add)" [
    ...toolchains: elan-toolchain  # Toolchains to install
    --no-self-update  # Don't update elan while installing
    --help(-h)  # Print help
]

# Uninstall toolchains.
export extern "elan toolchain uninstall(remove)" [
    ...toolchains: string@elan-installed  # Toolchains to uninstall
    --help(-h)  # Print help
]

# Create a custom toolchain by symlinking to a directory.
export extern "elan toolchain link" [
    toolchain: string  # Name of the custom toolchain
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
export extern "elan override set(add)" [
    toolchain: elan-any-toolchain  # Toolchain to use in this directory
    --help(-h)  # Print help
]

# Remove the override toolchain for a directory.
export extern "elan override unset(remove)" [
    (
        --path: string@elan-overrides | directory  # Directory whose override to remove (default: the current one)
        | --nonexistent  # Remove the overrides of all directories that no longer exist
    )?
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
    command: string@$ELAN_BINARIES  # Command to look up
    --help(-h)  # Print help
]

# Dump elan's current toolchain state as JSON.
export extern "elan dump-state" [
    --no-net  # Don't resolve channels over the network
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
    --help(-h)  # Print help
]

# Describe elan or one of its subcommands.
export extern "elan help" [
    subcommand?: string@[show install uninstall default toolchain override run which self completions]  # Subcommand to describe
]
