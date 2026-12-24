# Completions for cargo-update, which updates the crates `cargo install` installed
# (`cargo install-update`, `cargo install-update-config`), in the completion language.

const CARGO_UPDATE_PROFILES = {
    dev: "Unoptimized, with debug info"
    release: "Optimized"
}

# The installation root: `--cargo-dir`, `$CARGO_INSTALL_ROOT`, `$CARGO_HOME` or ~/.cargo.
def cargo-update-home [cargo_dir?: string]: nothing -> string {
    if ($cargo_dir | is-not-empty) {
        $cargo_dir | path expand
    } else if ($env.CARGO_INSTALL_ROOT? | is-not-empty) {
        $env.CARGO_INSTALL_ROOT | path expand
    } else if ($env.CARGO_HOME? | is-not-empty) {
        $env.CARGO_HOME | path expand
    } else {
        $nu.home-dir | path join .cargo
    }
}

# The installed crates, from `.crates2.json` (or the older `.crates.toml`) of the installation
# root, with their versions and binaries.
@refresh 30sec
def cargo-update-installed [
    --cargo-dir(-c): string  # The installation root
]: nothing -> table<value: string, description: string> {
    let dir = cargo-update-home $cargo_dir
    let entries = if ($dir | path join .crates2.json | path exists) {
        try {
            open --raw ($dir | path join .crates2.json) | from json | get -o installs | default {}
            | transpose key info
            | each {|e| {key: $e.key, bins: ($e.info.bins? | default [])} }
        } catch { [] }
    } else if ($dir | path join .crates.toml | path exists) {
        try {
            open --raw ($dir | path join .crates.toml) | from toml | get -o v1 | default {}
            | transpose key bins
        } catch { [] }
    } else { [] }
    $entries | each {|e|
        let parts = $e.key | split row ' '
        let source = if ($parts | skip 2 | str join ' ' | str contains 'git+') { 'git' } else { 'registry' }
        let bins = $e.bins | default [] | str join ', '
        {value: ($parts | first), description: ([$"v($parts | get -o 1)" $source $bins] | where $it != '' | str join ', ')}
    } | uniq-by value
}

# The installed rustup toolchains, and the channels.
@refresh 1min
def cargo-update-toolchains []: nothing -> list<string> {
    let dir = $env.RUSTUP_HOME? | default ($nu.home-dir | path join .rustup) | path join toolchains
    let installed = if ($dir | path exists) { try { %ls $dir | get name | path basename } catch { [] } } else { [] }
    [stable beta nightly] ++ $installed | uniq
}

# An installed crate, `NAME[:VERSION]`.
type cargo-update-spec = [crate: string@cargo-update-installed.value (":" version: string)?]

# Update the installed crates that have newer versions.
export extern "cargo install-update" [
    ...packages: cargo-update-spec  # Crates to update (`name[:version]`)
    --all(-a)  # Update every installed crate
    --list(-l)  # Only list the crates and whether they need an update
    --force(-f)  # Update even the crates that are up to date
    --downdate(-d)  # Go back to the newest version that isn't yanked
    --allow-no-update(-i)  # Install the named crates that aren't installed yet
    --git(-g)  # Also update the crates installed from git
    --quiet(-q)  # No output
    --locked  # Use the crates' own Cargo.lock
    --cooldown: [amount: int (unit: string@[s m h d w y])?]  # Only versions released at least this long ago
    --filter(-s)*: ["toolchain=" toolchain: string@cargo-update-toolchains]  # Only crates set to build with this toolchain
    --cargo-dir(-c --root): directory  # Installation root (default: $CARGO_HOME or ~/.cargo)
    --temp-dir(-t): directory  # Directory for git clones
    --install-cargo(-r): path  # Cargo to install with
    --jobs(-j): int | string@[default]  # Number of parallel jobs, or `default`
    --recursive-jobs(-J)[=]: int  # Build up to this many crates at once
    --version(-V)  # Print the version
    --help(-h)  # Print help
]

# Show or change how cargo-update builds an installed crate.
export extern "cargo install-update-config" [
    package: string@cargo-update-installed.value  # Installed crate to configure
    --cargo-dir(-c): directory  # Installation root (default: $CARGO_HOME or ~/.cargo)
    --toolchain(-t): string@cargo-update-toolchains  # Toolchain to build with (empty: the default)
    --feature(-f)*: string  # Enable this feature
    --no-feature(-n)*: string  # Disable this feature
    --default-features(-d): string@[1 yes true 0 no false]  # Whether to enable the default features
    (
        --debug  # Build with the dev profile
        | --release  # Build with the release profile
        | --build-profile: string@$CARGO_UPDATE_PROFILES | string  # Build with this profile
    )?
    --[no-]install-prereleases  # Whether to install pre-release versions
    --[no-]enforce-lock  # Whether to require the crate's Cargo.lock to be up to date
    --[no-]respect-binaries  # Whether to update only the binaries that are installed
    (
        --version(-v): string  # Only versions matching this requirement
        | --any-version(-a)  # Any version
    )?
    --environment(-e)*: [name: string@env "=" value: string]  # Set this variable (`NAME=VALUE`) while building
    --clear-environment(-E)*: string@env  # Remove this variable from the configuration
    --inherit-environment*: string@env  # Take this variable from the environment
    --reset(-r)  # Go back to the default configuration
    --help(-h)  # Print help
]
