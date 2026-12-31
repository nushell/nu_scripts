# Completions for cargo-deb, which builds a Debian package from a Cargo project and its
# `[package.metadata.deb]`, in the completion language. Load with `use cargo-deb-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_DEB_MULTIARCH = {
    none: "No multiarch (default)"
    same: "Libraries under /usr/lib/<triple>, Multi-Arch: same"
    foreign: "Multi-Arch: foreign"
}

const CARGO_DEB_DEBUG_COMPRESSION = {
    zlib: "zlib, which backtraces can read"
    zstd: "Zstandard"
}

const CARGO_DEB_DEBUG = {
    none: "No debug info"
    line-tables-only: "Line tables only"
    limited: "Limited debug info"
    full: "Full debug info"
}

const CARGO_DEB_BUILD_COMMANDS = {
    build: "cargo build (default)"
    zigbuild: "cargo zigbuild"
}

const CARGO_DEB_PROFILES = {
    release: "The release profile (default)"
    dev: "The dev profile"
}

# The output of a program, or nothing when it fails or is missing; never installs toolchains.
def cargo-deb-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The packages of the workspace (`cargo metadata --no-deps --offline`), with their features.
def cargo-deb-manifests [manifest_path?: string]: nothing -> list<record<name: string, path: string, version: string, features: list<string>>> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try { cargo-deb-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json } catch { {} }
    $meta.packages? | default [] | each {|p| {name: $p.name, path: $p.manifest_path, version: $p.version, features: ($p.features | columns)} }
}

# The packages of the workspace.
def cargo-deb-packages [--manifest-path: string]: nothing -> table<value: string, description: string> {
    cargo-deb-manifests $manifest_path | each {|p| {value: $p.name, description: $"v($p.version)"} }
}

# The features of the package given with -p, or of every package.
def cargo-deb-features [--manifest-path: string, --package(-p): string]: nothing -> table<value: string, description: string> {
    cargo-deb-manifests $manifest_path
    | where {|m| ($package | is-empty) or $m.name == $package }
    | each {|m| $m.features | each {|f| {value: $f, description: $m.name} } }
    | flatten | uniq-by value
}

# The variants of `[package.metadata.deb.variants]`.
def cargo-deb-variants [--manifest-path: string, --package(-p): string]: nothing -> table<value: string, description: string> {
    cargo-deb-manifests $manifest_path
    | where {|m| ($package | is-empty) or $m.name == $package }
    | each {|m|
        try {
            open $m.path | get -o package.metadata.deb.variants | default {} | columns
            | each {|v| {value: $v, description: $"variant of ($m.name)"} }
        } catch { [] }
    }
    | flatten | uniq-by value
}

# The profiles of Cargo.toml, and Cargo's own.
def cargo-deb-profiles [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let file = $manifest_path | default 'Cargo.toml'
    let custom = if ($file | path exists) {
        try { open $file | get -o profile | default {} | columns | each {|p| {value: $p, description: 'profile of Cargo.toml'} } } catch { [] }
    } else { [] }
    $custom ++ ($CARGO_DEB_PROFILES | transpose value description) | uniq-by value
}

# The targets rustc knows, the installed ones described as such.
@refresh once
def cargo-deb-targets []: nothing -> table<value: string, description: string> {
    let installed = cargo-deb-quietly { ^rustup target list --installed } | lines
    cargo-deb-quietly { ^rustc --print target-list } | lines
    | each {|t| {value: $t, description: (if $t in $installed { 'installed' } else { '' })} }
}

# --- cargo deb ------------------------------------------------------------------------------------

# Build the project and package it as a .deb.
@at-most-one [--verbose --quiet]
@example "Write the `.deb` file to the specified file or directory" "cargo deb -o <path_to_file_or_directory>"
@example "Compile for the specified Rust target triple" "cargo deb --target <x86_64-unknown-linux-gnu>"
@example "Select which package to use in a Cargo workspace" "cargo deb -p <package_name>"
@example "Immediately install the created package" "cargo deb --install"
export extern "cargo deb" [
    --output(-o): path  # File or directory to write the .deb to (default: target/debian)
    --package(-p): string@cargo-deb-packages  # Package of the workspace
    --manifest-path: path  # Cargo.toml of the project
    --variant: string@cargo-deb-variants  # Variant of `[package.metadata.deb.variants]` to build
    --target: string@cargo-deb-targets  # Build for this target
    --multiarch: string@$CARGO_DEB_MULTIARCH  # Multiarch layout of the libraries
    --profile: string@cargo-deb-profiles  # Build with this profile (default: release)
    --deb-version: string  # Version of the package, revision included
    --deb-revision: string  # Revision of the package (default: 1)
    --install  # Install the package with dpkg -i once it is built
    --no-build  # Package binaries already built
    --cargo-build: string@$CARGO_DEB_BUILD_COMMANDS | string  # Cargo subcommand to build with
    --[no-]strip  # Strip the debug symbols from the binaries
    --[no-]separate-debug-symbols  # Move the debug symbols into separate files
    --[no-]dbgsym  # Put the separate debug symbols into a -dbgsym package
    --compress-debug-symbols[=]: string@$CARGO_DEB_DEBUG_COMPRESSION  # Compress the separate debug symbols
    --override-debug: string@$CARGO_DEB_DEBUG  # Debug info level, overriding the profile
    --override-lto: string@[off thin fat]  # LTO mode, overriding the profile
    --fast  # Compress faster, into a larger package
    --compress-type(-Z): string@[xz gzip]  # Compression of the package (default: xz)
    --compress-system  # Compress with the system's xz or gzip
    --system-xz  # Same as --compress-system (deprecated)
    --rsyncable  # Compress so that rsync can transfer changes efficiently
    --features(-F)*: list<string@cargo-deb-features>  # Features to enable
    --all-features  # Enable every feature
    --no-default-features  # Don't enable the default features
    --offline  # Build without the network
    --locked  # Require Cargo.lock to be up to date
    --frozen  # Require Cargo.lock and the cache to be up to date
    --quiet(-q)  # Don't print warnings
    --verbose(-v)*  # Say more (-vv: also cargo's build output)
    --color: string@[auto always never]  # When to color the output
    --help(-h)  # Print help
    --version(-V)  # Print the version
    --
    ...cargo_args: string  # Arguments for cargo build
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
