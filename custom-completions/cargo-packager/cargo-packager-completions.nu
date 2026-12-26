# Completions for cargo-packager, which packages an app as .app, .dmg, .msi, NSIS, .deb, AppImage
# or pacman packages and signs updates, in the completion language.
# Load with `use cargo-packager-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_PACKAGER_FORMATS = {
    all: "Every format of this platform"
    default: "The default formats of this platform"
    app: "macOS app bundle"
    dmg: "macOS disk image"
    wix: "Windows installer (.msi), with WiX"
    nsis: "Windows setup (.exe), with NSIS"
    deb: "Debian package"
    appimage: "AppImage"
    pacman: "Arch Linux package"
}

const CARGO_PACKAGER_CONFIGS = [Packager.toml packager.toml Packager.json packager.json]

# The output of a program, or nothing when it fails or is missing; never installs toolchains.
def cargo-packager-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The packages of the workspace (`cargo metadata --no-deps --offline`), and of Packager.toml.
def cargo-packager-packages [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try { cargo-packager-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json } catch { {} }
    let crates = $meta.packages? | default [] | each {|p| {value: ($p.metadata?.packager?.name? | default $p.name), description: $"v($p.version)"} }
    let configured = $CARGO_PACKAGER_CONFIGS | where { path exists } | each {|f|
        try {
            let config = open $f
            let items = if ($config | describe | str starts-with 'record') { [$config] } else { $config }
            $items | each {|c| $c.name? } | compact | each {|n| {value: $n, description: $f} }
        } catch { [] }
    } | flatten
    $configured ++ $crates | uniq-by value
}

# The Packager config files of this directory.
def cargo-packager-configs []: nothing -> list<string> {
    $CARGO_PACKAGER_CONFIGS | where { path exists }
}

# The profiles of Cargo.toml, and Cargo's own.
def cargo-packager-profiles [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let file = $manifest_path | default 'Cargo.toml'
    let custom = if ($file | path exists) {
        try { open $file | get -o profile | default {} | columns | each {|p| {value: $p, description: 'profile of Cargo.toml'} } } catch { [] }
    } else { [] }
    $custom ++ [{value: release, description: 'The release profile'} {value: dev, description: 'The dev profile'}] | uniq-by value
}

# The targets rustc knows, the installed ones described as such.
@refresh once
def cargo-packager-targets []: nothing -> table<value: string, description: string> {
    let installed = cargo-packager-quietly { ^rustup target list --installed } | lines
    cargo-packager-quietly { ^rustc --print target-list } | lines
    | each {|t| {value: $t, description: (if $t in $installed { 'installed' } else { '' })} }
}

# --- cargo packager -------------------------------------------------------------------------------

# Package the app of this project.
@global [--verbose --quite]
@at-most-one [--release --profile]
export extern "cargo packager" [
    --formats(-f): list<string@$CARGO_PACKAGER_FORMATS>  # Formats to package as
    --config(-c): string@cargo-packager-configs | path  # Config to read: a JSON or TOML file, or JSON text
    --private-key(-k): string  # Private key to sign the updater artifacts with, or its file
    --password: string  # Password of the private key
    --packages(-p): list<string@cargo-packager-packages>  # Packages of the workspace to package
    --out-dir(-o): directory  # Directory to write the packages to
    --binaries-dir: directory  # Directory of the built binaries
    --release(-r)  # Package the binaries built in release mode
    --profile: string@cargo-packager-profiles  # Package the binaries built with this profile
    --manifest-path: path  # Cargo.toml of the project
    --target: string@cargo-packager-targets  # Target the binaries were built for
    --verbose(-v)*  # Say more
    --quite(-q)  # Say nothing (spelled so by cargo-packager)
    --help(-h)  # Print help
    --version(-V)  # Print the version
]

# Sign files or generate a signing key.
export extern "cargo packager signer" [
    --help(-h)  # Print help
]

# Sign a file with a private key.
export extern "cargo packager signer sign" [
    file: path  # File to sign
    --private-key(-k): string  # Private key, or its file
    --password: string  # Password of the private key
    --help(-h)  # Print help
]

# Generate a key pair for signing.
export extern "cargo packager signer generate" [
    --password: string  # Password to protect the private key with
    --path(-p): path  # File to write the private key to
    --force(-f)  # Overwrite the key files that exist
    --ci  # Don't prompt
    --help(-h)  # Print help
]
