# Completions for rustup, the Rust toolchain installer, written in the completion language.
#
# Checked against rustup 1.29. Providers run rustup with RUSTUP_AUTO_INSTALL=0, so completing never
# installs a toolchain, and they give nothing when rustup fails. Toolchains are offered as people
# type them (`stable`, `nightly-2026-04-16`, `1.90.0`): rustup adds the host tuple back.
# `rustup-toolchains`, `rustup-targets` and `rustup-components` stay user-facing commands.

# ------------------ reading rustup ------------------

# Lines rustup prints for `args`, or none when it fails, so completion never shows its errors.
def --wrapped rustup-lines [...args: string]: nothing -> list<string> {
    try {
        let result = with-env {RUSTUP_AUTO_INSTALL: '0'} { ^rustup ...$args | complete }
        if $result.exit_code == 0 { $result.stdout | lines } else { [] }
    } catch { [] }
}

# `--toolchain <name>` for rustup, when a toolchain was given on the line.
def toolchain-args [toolchain?: string]: nothing -> list<string> {
    if ($toolchain | is-empty) { [] } else { [--toolchain $toolchain] }
}

# rustup's home: RUSTUP_HOME, else ~/.rustup.
def rustup-home []: nothing -> path {
    $env.RUSTUP_HOME? | default ($nu.home-dir | path join .rustup)
}

# Read rustup's toolchain directory and settings, so that completion notices a toolchain
# installed or removed, or a new default, as soon as either changes on disk.
def stamp-rustup-home []: nothing -> nothing {
    let home = rustup-home
    try { ls ($home | path join toolchains) | ignore } catch { }
    try { open --raw ($home | path join settings.toml) | ignore } catch { }
}

# The host tuple rustup installs for, such as `aarch64-apple-darwin`; empty when unknown.
def rustup-host []: nothing -> string {
    rustup-lines show | parse 'Default host: {host}' | get 0?.host? | default ''
}

# A toolchain's or component's name without the host tuple, the way people type it.
def without-host [host: string]: string -> string {
    let name = $in
    let suffix = $'-($host)'
    if $host != '' and ($name | str ends-with $suffix) {
        $name | str substring 0..<(($name | str length) - ($suffix | str length))
    } else {
        $name
    }
}

# Rows of a rustup list command that prints `name` or `name (status, ...)` lines.
def --wrapped status-rows [...args: string]: nothing -> table<name: string, flags: string> {
    rustup-lines ...$args
    | parse --regex '^(?<name>\S+)(?: \((?<flags>[^)]*)\))?'
    | each {|row| {name: $row.name, flags: ($row.flags? | default '')} }
}

# Directory `subdir` inside the selected toolchain, or nothing when it doesn't exist.
def toolchain-dir [toolchain_args: list<string>, ...subdir: string]: nothing -> any {
    let rustc = rustup-lines which rustc ...$toolchain_args
    if ($rustc | is-empty) { return null }
    let dir = $rustc.0 | path dirname --num-levels 2 | path join ...$subdir
    if ($dir | path exists) { $dir }
}

# Names of the entries under `subdir` of the selected toolchain, without extensions.
def toolchain-entries [toolchain_args: list<string>, ...subdir: string]: nothing -> list<string> {
    let dir = toolchain-dir $toolchain_args ...$subdir
    if $dir == null { return [] }
    ls --short-names $dir | get name | path parse | get stem | uniq
}

# ------------------ user-facing data commands ------------------

# The installed toolchains, one row each: `name`, whether it is the `default` and whether it is
# the `active` one in this directory.
@example "The default toolchain" { rustup-toolchains | where default | get name }
@example "Nightly toolchains" { rustup-toolchains | where name starts-with nightly }
export def rustup-toolchains []: nothing -> table<name: string, default: bool, active: bool> {
    status-rows toolchain list
    | each {|row| {name: $row.name, default: ($row.flags | str contains 'default'), active: ($row.flags | str contains 'active')} }
}

# The targets a toolchain (the active one by default) can build for, one row each: `name` and
# whether it is `installed`.
@example "Installed targets of the active toolchain" { rustup-targets | where installed | get name }
@example "Targets of nightly" { rustup-targets nightly }
export def rustup-targets [toolchain?: string]: nothing -> table<name: string, installed: bool> {
    status-rows target list ...(toolchain-args $toolchain)
    | each {|row| {name: $row.name, installed: ($row.flags | str contains 'installed')} }
}

# The components of a toolchain (the active one by default), one row each: `name` and whether it
# is `installed`.
@example "Components not installed yet" { rustup-components | where not installed | get name }
export def rustup-components [toolchain?: string]: nothing -> table<name: string, installed: bool> {
    status-rows component list ...(toolchain-args $toolchain)
    | each {|row| {name: $row.name, installed: ($row.flags | str contains 'installed')} }
}

# ------------------ providers ------------------

# The release channels rustup can install by name.
const rustup_channels = [
    [value description];
    [stable "Release channel: the latest stable release"]
    [beta "Release channel: the next stable release"]
    [nightly "Release channel: built every night"]
]

# The installed toolchains, by the names people type, marked default and active. Reads the
# toolchain directory too, so an install or a new default shows at once.
@refresh 1min
def rustup-installed []: nothing -> table<value: string, description: string> {
    stamp-rustup-home
    let host = rustup-host
    rustup-toolchains | each {|t|
        let marks = [(if $t.default { 'default' }) (if $t.active { 'active' })] | compact
        {value: ($t.name | without-host $host), description: (['installed'] ++ $marks | str join ', ')}
    }
}

# Toolchains to install or update: the installed ones, and the release channels not installed.
@refresh 1min
def rustup-installable []: nothing -> table<value: string, description: string> {
    let installed = rustup-installed
    $installed ++ ($rustup_channels | where value not-in $installed.value)
}

# Toolchains `rustup default` takes: the installable ones, and `none`.
@refresh 1min
def rustup-defaults []: nothing -> table<value: string, description: string> {
    rustup-installable | append {value: none, description: 'Unset the default toolchain'}
}

# The targets of a toolchain (the active one when none is given), with whether each is
# installed. A toolchain not installed yet (`rustup install beta -t …`) lists the active one's.
@refresh 30sec
def rustup-target-list [--toolchain: string]: nothing -> table<value: string, state: string, description: string> {
    let rows = rustup-targets $toolchain
    let rows = if ($rows | is-empty) and ($toolchain | is-not-empty) { rustup-targets } else { $rows }
    $rows | each {|t|
        let state = if $t.installed { 'installed' } else { 'available' }
        {value: $t.name, state: $state, description: $state}
    }
}

# Targets to add: the ones not installed, and `all`.
@refresh 30sec
def rustup-targets-to-add [--toolchain: string]: nothing -> table<value: string, description: string> {
    rustup-target-list --toolchain $toolchain
    | where state == available
    | select value description
    | prepend {value: all, description: 'Every available target'}
}

# The components of a toolchain (the active one when none is given), named without the host
# tuple, with whether each is installed.
@refresh 30sec
def rustup-component-list [--toolchain: string]: nothing -> table<value: string, state: string, description: string> {
    let host = rustup-host
    let rows = rustup-components $toolchain
    let rows = if ($rows | is-empty) and ($toolchain | is-not-empty) { rustup-components } else { $rows }
    $rows | each {|c|
        let state = if $c.installed { 'installed' } else { 'available' }
        {value: ($c.name | without-host $host), state: $state, description: $state}
    }
}

# The directories with a toolchain override, read from rustup's settings.
@refresh once
def rustup-overrides []: nothing -> table<value: string, description: string> {
    try {
        open (rustup-home | path join settings.toml) | get -o overrides | default {}
        | transpose value description
    } catch { [] }
}

# Binaries in the selected toolchain's `bin` directory (for `rustup which`).
@refresh once
def rustup-binaries [--toolchain: string]: nothing -> list<string> {
    toolchain-entries (toolchain-args $toolchain) bin
    | if ($in | is-empty) { [cargo rustc rustdoc rust-gdb rust-lldb rust-analyzer rustfmt cargo-fmt cargo-clippy clippy-driver cargo-miri] } else { $in }
}

# Man pages shipped with the selected toolchain (for `rustup man`).
@refresh once
def rustup-man-pages [--toolchain: string]: nothing -> list<string> {
    toolchain-entries (toolchain-args $toolchain) share man man1
}

# Topics for `rustup doc`, read from the selected toolchain's rendered docs: the doc crates and
# their top-level modules, and std's keywords, primitives and macros by bare name.
@refresh once
def rustup-doc-topics [--toolchain: string]: nothing -> table<value: string, description: string> {
    let html = toolchain-dir (toolchain-args $toolchain) share doc rust html
    if $html == null { return [] }
    let crates = [std core alloc proc_macro test] | where {|c| ($html | path join $c) | path exists }
    let modules = $crates | each {|crate|
        ls --short-names ($html | path join $crate) | where type == dir
        | each {|dir| {value: $'($crate)::($dir.name)', description: $'module of ($crate)'} }
    } | flatten
    let bare = ls --short-names ($html | path join std) | where type == file | get name
        | parse --regex '^(?<kind>keyword|primitive|macro)\.(?<name>\w+)\.html$'
        | each {|item| {value: $'($item.name)(if $item.kind == macro { "!" } else { "" })', description: $item.kind} }
    $crates | each {|c| {value: $c, description: crate} } | append $modules | append $bare
}

const rustup_profiles = [
    [value description];
    [minimal "rustc, rust-std and cargo only"]
    [default "minimal plus rust-docs, rustfmt and clippy"]
    [complete "Every component the channel has"]
]

const rustup_shells = [bash elvish fish powershell zsh]

const rustup_commands = [
    [value description];
    [install "Install or update toolchains"]
    [uninstall "Uninstall toolchains"]
    [toolchain "Install, uninstall, or list toolchains"]
    [default "Set the default toolchain"]
    [show "Show the active and installed toolchains or profiles"]
    [update "Update Rust toolchains and rustup"]
    [check "Check for updates to Rust toolchains and rustup"]
    [target "Modify a toolchain's supported targets"]
    [component "Modify a toolchain's installed components"]
    [override "Modify toolchain overrides for directories"]
    [run "Run a command with an environment configured for a toolchain"]
    [which "Display which binary will be run for a command"]
    [doc "Open the documentation for the current toolchain"]
    [man "View the man page for a command"]
    [self "Modify the rustup installation"]
    [set "Alter rustup settings"]
    [completions "Generate tab-completion scripts for your shell"]
    [help "Print help for a subcommand"]
]

# ------------------ rustup ------------------

# The Rust toolchain installer.
export extern rustup [
    +<toolchain>: string@rustup-installed  # Run the command with this toolchain, as in +nightly
    (
        --verbose(-v)                      # Log at DEBUG level, unless RUSTUP_LOG is set
        | --quiet(-q)                      # No progress output; log only warnings, unless RUSTUP_LOG is set
    )?
]

# Print help or the version.
export extern rustup [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Print help for a subcommand.
export extern "rustup help" [
    command?: string@$rustup_commands  # The subcommand to describe
]

# Install or update the given toolchains, or by default the active toolchain.
@alias [add]
export extern "rustup install" [
    --profile: string@$rustup_profiles                   # Which set of components to install
    --component(-c): list<string@rustup-component-list>  # Components to add, comma-separated
    --target(-t): list<string@rustup-target-list>        # Targets to add, comma-separated
    --no-self-update                                     # Don't update rustup itself first
    --no-update                                          # Don't update a toolchain already installed
    --force                                              # Update even if some components are missing
    --allow-downgrade                                    # Downgrade the toolchain to satisfy the components asked for
    --force-non-host                                     # Install toolchains that require an emulator
    --override                                           # Make the toolchain the override for this directory
    --default                                            # Make the toolchain the default
    --help(-h)                                           # Print help
    ...toolchain: string@rustup-installable              # Toolchains: a channel, a version such as 1.80.0, or a dated nightly
]

# Uninstall the given toolchains.
@alias [remove rm delete del]
export extern "rustup uninstall" [
    --help(-h)                             # Print help
    ...toolchain: string@rustup-installed  # Installed toolchains to remove
]

# Update Rust toolchains and rustup.
@alias [up upgrade]
export extern "rustup update" [
    --no-self-update                         # Don't update rustup itself
    --force                                  # Update even if some components are missing
    --force-non-host                         # Install toolchains that require an emulator
    --help(-h)                               # Print help
    ...toolchain: string@rustup-installable  # Toolchains to update (default: all installed)
]

# Check for updates to Rust toolchains and rustup.
export extern "rustup check" [
    --no-self-update  # Don't check for a rustup update
    --help(-h)        # Print help
]

# Set the default toolchain.
export extern "rustup default" [
    --force-non-host                    # Install toolchains that require an emulator
    --help(-h)                          # Print help
    toolchain?: string@rustup-defaults  # The toolchain, or `none` to unset the default
]

# Show the active and installed toolchains or profiles.
export extern "rustup show" [
    --verbose(-v)  # Add rustc's version information for every toolchain
    --help(-h)     # Print help
]

# Show the active toolchain.
export extern "rustup show active-toolchain" [
    --verbose(-v)  # Add rustc's version information
    --help(-h)     # Print help
]

# Show the directory rustup keeps its toolchains in.
export extern "rustup show home" [
    --help(-h)  # Print help
]

# Show the profile used when installing toolchains.
export extern "rustup show profile" [
    --help(-h)  # Print help
]

# Print help for a show subcommand.
export extern "rustup show help" [
    command?: string@[active-toolchain home profile help]  # The subcommand to describe
]

# Install, uninstall, or list toolchains.
export extern "rustup toolchain" [
    --help(-h)  # Print help
]

# List the installed toolchains.
export extern "rustup toolchain list" [
    (
        --verbose(-v)  # Add each toolchain's path
        | --quiet(-q)  # One name per line, without status
    )?
    --help(-h)         # Print help
]

# Install or update toolchains.
@alias [add update up]
export extern "rustup toolchain install" [
    --profile: string@$rustup_profiles                   # Which set of components to install
    --component(-c): list<string@rustup-component-list>  # Components to add, comma-separated
    --target(-t): list<string@rustup-target-list>        # Targets to add, comma-separated
    --no-self-update                                     # Don't update rustup itself first
    --no-update                                          # Don't update a toolchain already installed
    --force                                              # Update even if some components are missing
    --allow-downgrade                                    # Downgrade the toolchain to satisfy the components asked for
    --force-non-host                                     # Install toolchains that require an emulator
    --override                                           # Make the toolchain the override for this directory
    --default                                            # Make the toolchain the default
    --help(-h)                                           # Print help
    ...toolchain: string@rustup-installable              # Toolchains: a channel, a version such as 1.80.0, or a dated nightly
]

# Uninstall toolchains.
@alias [remove rm delete del]
export extern "rustup toolchain uninstall" [
    --help(-h)                             # Print help
    ...toolchain: string@rustup-installed  # Installed toolchains to remove
]

# Create a custom toolchain by symlinking to a directory.
export extern "rustup toolchain link" [
    --help(-h)              # Print help
    toolchain: string@none  # Name for the custom toolchain
    path: directory         # The toolchain's directory (holding bin/rustc)
]

# Print help for a toolchain subcommand.
export extern "rustup toolchain help" [
    command?: string@[list install uninstall link help]  # The subcommand to describe
]

# Modify a toolchain's supported targets.
export extern "rustup target" [
    --help(-h)  # Print help
]

# List the targets of a toolchain.
export extern "rustup target list" [
    --toolchain: string@rustup-installed  # The toolchain (default: the active one)
    --installed                           # Only the installed targets
    --quiet(-q)                           # One name per line, without status
    --help(-h)                            # Print help
]

# Add targets to a toolchain.
@alias [install]
export extern "rustup target add" [
    --toolchain: string@rustup-installed     # The toolchain (default: the active one)
    --help(-h)                               # Print help
    ...target: string@rustup-targets-to-add  # Targets to install; `all` installs every available one
]

# Remove targets from a toolchain.
@alias [uninstall rm delete del]
export extern "rustup target remove" [
    --toolchain: string@rustup-installed  # The toolchain (default: the active one)
    --help(-h)                            # Print help
    ...target: string@rustup-target-list.value(state: installed)  # Installed targets to remove
]

# Print help for a target subcommand.
export extern "rustup target help" [
    command?: string@[list add remove help]  # The subcommand to describe
]

# Modify a toolchain's installed components.
export extern "rustup component" [
    --help(-h)  # Print help
]

# List the components of a toolchain.
export extern "rustup component list" [
    --toolchain: string@rustup-installed  # The toolchain (default: the active one)
    --installed                           # Only the installed components
    --quiet(-q)                           # One name per line, without status
    --help(-h)                            # Print help
]

# Add components to a toolchain.
export extern "rustup component add" [
    --toolchain: string@rustup-installed  # The toolchain (default: the active one)
    --target: string@rustup-target-list   # The target of a target-specific component, such as rust-std
    --help(-h)                            # Print help
    ...component: string@rustup-component-list.value(state: available)  # Components to install
]

# Remove components from a toolchain.
@alias [uninstall rm delete del]
export extern "rustup component remove" [
    --toolchain: string@rustup-installed  # The toolchain (default: the active one)
    --target: string@rustup-target-list.value(state: installed)  # The target of a target-specific component
    --help(-h)                            # Print help
    ...component: string@rustup-component-list.value(state: installed)  # Installed components to remove
]

# Print help for a component subcommand.
export extern "rustup component help" [
    command?: string@[list add remove help]  # The subcommand to describe
]

# Modify toolchain overrides for directories.
export extern "rustup override" [
    --help(-h)  # Print help
]

# List the directory overrides.
export extern "rustup override list" [
    --help(-h)  # Print help
]

# Set the override toolchain for a directory.
@alias [add]
export extern "rustup override set" [
    --path: directory                     # The directory (default: this one)
    --help(-h)                            # Print help
    toolchain: string@rustup-installable  # The toolchain the directory uses
]

# Remove the override toolchain of a directory.
@alias [remove rm delete del]
export extern "rustup override unset" [
    (
        --path: string@rustup-overrides  # The directory (default: this one)
        | --nonexistent                  # Remove the overrides of every directory that no longer exists
    )?
    --help(-h)                           # Print help
]

# Print help for an override subcommand.
export extern "rustup override help" [
    command?: string@[list set unset help]  # The subcommand to describe
]

# Run a command with an environment configured for a toolchain.
export extern "rustup run" [
    --install                           # Install the toolchain if needed
    --help(-h)                          # Print help
    toolchain: string@rustup-installed  # The toolchain, or the absolute path of one
    ...command: string@command          # The command to run with that toolchain
]

# Display which binary will be run for a command.
export extern "rustup which" [
    --toolchain: string@rustup-installed  # Look in this toolchain (default: the active one)
    --help(-h)                            # Print help
    command: string@rustup-binaries       # The binary to locate
]

# Open the documentation for the current toolchain.
export extern "rustup doc" [
    (
        --path                            # Only print the path to the documentation
        | --serve                         # Serve the documentation over a local HTTP server
    )?
    --toolchain: string@rustup-installed  # The toolchain's documentation (default: the active one)
    (
        --alloc                           # The Rust core allocation and collections library
        | --book                          # The Rust Programming Language book
        | --cargo                         # The Cargo Book
        | --clippy                        # The Clippy documentation
        | --core                          # The Rust Core Library
        | --edition-guide                 # The Rust Edition Guide
        | --embedded-book                 # The Embedded Rust Book
        | --error-codes                   # The Rust Error Codes Index
        | --nomicon                       # The Dark Arts of Advanced and Unsafe Rust Programming
        | --proc_macro                    # A support library for macro authors
        | --reference                     # The Rust Reference
        | --releases                      # Rust Release Notes
        | --rust-by-example               # A collection of runnable examples
        | --rustc                         # The compiler for the Rust programming language
        | --rustc-docs                    # The API documentation for the Rust compiler
        | --rustdoc                       # Documentation generator for Rust projects
        | --std                           # Standard library API documentation
        | --style-guide                   # The Rust Style Guide
        | --test                          # Support code for rustc's unit-test and benchmark framework
        | --unstable-book                 # The Unstable Book
    )?
    --help(-h)                            # Print help
    topic?: string@rustup-doc-topics      # Topic such as core, fn, std::fs, eprintln!
]

# View the man page for a command.
export extern "rustup man" [
    --toolchain: string@rustup-installed  # The toolchain's man pages (default: the active one)
    --help(-h)                            # Print help
    command: string@rustup-man-pages      # The command whose man page to view
]

# Modify the rustup installation.
export extern "rustup self" [
    --help(-h)  # Print help
]

# Download and install updates to rustup.
@alias [up]
export extern "rustup self update" [
    --help(-h)  # Print help
]

# Uninstall rustup.
export extern "rustup self uninstall" [
    --yes(-y)         # Don't ask for confirmation
    --no-modify-path  # Leave the PATH environment variable alone
    --help(-h)        # Print help
]

# Upgrade the internal data format.
export extern "rustup self upgrade-data" [
    --help(-h)  # Print help
]

# Print help for a self subcommand.
export extern "rustup self help" [
    command?: string@[update uninstall upgrade-data help]  # The subcommand to describe
]

# Alter rustup settings.
export extern "rustup set" [
    --help(-h)  # Print help
]

# Set the host tuple used to identify toolchains.
export extern "rustup set default-host" [
    --help(-h)                             # Print help
    host_tuple: string@rustup-target-list  # The host tuple, such as x86_64-unknown-linux-gnu
]

# Set the default profile for installing toolchains.
export extern "rustup set profile" [
    --help(-h)                              # Print help
    profile_name?: string@$rustup_profiles  # The profile (default: default)
]

# Set whether rustup updates itself.
export extern "rustup set auto-self-update" [
    --help(-h)  # Print help
    auto_self_update_mode?: string@[enable disable check-only]  # Update, never update, or only check (default: enable)
]

# Set whether rustup installs a missing toolchain when it is used.
export extern "rustup set auto-install" [
    --help(-h)  # Print help
    auto_install_mode?: string@[enable disable] # Install on demand or not (default: enable)
]

# Print help for a set subcommand.
export extern "rustup set help" [
    command?: string@[default-host profile auto-self-update auto-install help]  # The subcommand to describe
]

# Generate tab-completion scripts for your shell.
export extern "rustup completions" [
    --help(-h)                       # Print help
    shell: string@$rustup_shells     # The shell to generate for
    command?: string@[rustup cargo]  # The command to complete (default: rustup)
]
