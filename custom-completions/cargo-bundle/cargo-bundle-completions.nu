# Completions for cargo-bundle, which wraps a Rust binary into an app bundle or an installer, in
# the completion language. Load with `use cargo-bundle-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_BUNDLE_FORMATS = {
    deb: "Debian package"
    ios: "iOS app bundle"
    msi: "Windows installer"
    osx: "macOS app bundle"
    rpm: "RPM package"
}

const CARGO_BUNDLE_PROFILES = {
    dev: "The dev profile (default)"
    release: "The release profile"
}

# The output of a program, or nothing when it fails or is missing; never installs toolchains.
def cargo-bundle-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The packages, binaries, examples and features of the workspace (`cargo metadata --no-deps`).
def cargo-bundle-workspace []: nothing -> table<name: string, kind: string, description: string> {
    let meta = try { cargo-bundle-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never } | from json } catch { {} }
    $meta.packages? | default [] | each {|p|
        let targets = $p.targets | where {|t| ($t.kind | first) in [bin example] }
            | each {|t| {name: $t.name, kind: ($t.kind | first), description: $p.name} }
        let features = $p.features | columns | each {|f| {name: $f, kind: feature, description: $p.name} }
        [{name: $p.name, kind: package, description: $"v($p.version)"}] ++ $targets ++ $features
    } | flatten
}

# The profiles of Cargo.toml, and Cargo's own.
def cargo-bundle-profiles []: nothing -> table<value: string, description: string> {
    let custom = if ('Cargo.toml' | path exists) {
        try { open Cargo.toml | get -o profile | default {} | columns | each {|p| {value: $p, description: 'profile of Cargo.toml'} } } catch { [] }
    } else { [] }
    $custom ++ ($CARGO_BUNDLE_PROFILES | transpose value description) | uniq-by value
}

# The targets rustc knows, the installed ones described as such.
@refresh once
def cargo-bundle-targets []: nothing -> table<value: string, description: string> {
    let installed = cargo-bundle-quietly { ^rustup target list --installed } | lines
    cargo-bundle-quietly { ^rustc --print target-list } | lines
    | each {|t| {value: $t, description: (if $t in $installed { 'installed' } else { '' })} }
}

# --- cargo bundle ---------------------------------------------------------------------------------

# Build the binary and wrap it into an app bundle or an installer.
@at-most-one [--bin --example]
@at-most-one [--release --profile]
export extern "cargo bundle" [
    --bin: string@cargo-bundle-workspace.name(kind: bin)  # Bundle this binary
    --example: string@cargo-bundle-workspace.name(kind: example)  # Bundle this example
    --format: string@$CARGO_BUNDLE_FORMATS  # Bundle format (default: the platform's)
    --release  # Bundle the binary built in release mode
    --profile: string@cargo-bundle-profiles  # Bundle the binary built with this profile
    --target: string@cargo-bundle-targets  # Build for this target
    --features: list<string@cargo-bundle-workspace.name(kind: feature)>  # Features to enable
    --all-features  # Enable every feature
    --no-default-features  # Don't enable the default features
    --package(-p): string@cargo-bundle-workspace.name(kind: package)  # Package of the workspace to bundle
    --help(-h)  # Print help
    --version(-V)  # Print the version
]
