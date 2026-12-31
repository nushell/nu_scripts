# Completions for cargo-generate-rpm, which packs built binaries into an .rpm as
# `[package.metadata.generate-rpm]` describes, in the completion language.
# Load with `use cargo-generate-rpm-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_RPM_ARCHS = {
    x86_64: "64-bit x86"
    aarch64: "64-bit ARM"
    i686: "32-bit x86"
    armv7hl: "32-bit ARMv7, hard float"
    ppc64le: "64-bit POWER, little-endian"
    s390x: "IBM Z"
    riscv64: "64-bit RISC-V"
    noarch: "No architecture"
}

const CARGO_RPM_AUTO_REQ = {
    auto: "Find the shared libraries the binaries need (default)"
    builtin: "Find them with the built-in scanner"
    find-requires: "Find them with /usr/lib/rpm/find-requires"
    disabled: "Don't add requirements"
    no: "Same as disabled"
}

const CARGO_RPM_COMPRESS = {
    zstd: "Zstandard (default)"
    xz: "XZ"
    gzip: "Gzip"
    none: "No compression"
}

const CARGO_RPM_PROFILES = {
    release: "The release profile (default)"
    dev: "The dev profile"
}

# The output of a program, or nothing when it fails or is missing; never installs toolchains.
def cargo-rpm-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The packages of the workspace (`cargo metadata --no-deps --offline`), with their manifests.
def cargo-rpm-manifests []: nothing -> list<record<name: string, path: string, version: string>> {
    let meta = try { cargo-rpm-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never } | from json } catch { {} }
    $meta.packages? | default [] | each {|p| {name: $p.name, path: $p.manifest_path, version: $p.version} }
}

# The packages of the workspace.
def cargo-rpm-packages []: nothing -> table<value: string, description: string> {
    cargo-rpm-manifests | each {|p| {value: $p.name, description: $"v($p.version)"} }
}

# The variants of `[package.metadata.generate-rpm.variants]`, of the package given with -p.
def cargo-rpm-variants [--package(-p): string]: nothing -> table<value: string, description: string> {
    cargo-rpm-manifests
    | where {|m| ($package | is-empty) or $m.name == $package }
    | each {|m|
        try {
            open $m.path | get -o package.metadata.generate-rpm.variants | default {} | columns
            | each {|v| {value: $v, description: $"variant of ($m.name)"} }
        } catch { [] }
    }
    | flatten | uniq-by value
}

# The profiles of Cargo.toml, and Cargo's own.
def cargo-rpm-profiles []: nothing -> table<value: string, description: string> {
    let custom = if ('Cargo.toml' | path exists) {
        try { open Cargo.toml | get -o profile | default {} | columns | each {|p| {value: $p, description: 'profile of Cargo.toml'} } } catch { [] }
    } else { [] }
    $custom ++ ($CARGO_RPM_PROFILES | transpose value description) | uniq-by value
}

# The targets rustc knows, the installed ones described as such.
@refresh once
def cargo-rpm-targets []: nothing -> table<value: string, description: string> {
    let installed = cargo-rpm-quietly { ^rustup target list --installed } | lines
    cargo-rpm-quietly { ^rustc --print target-list } | lines
    | each {|t| {value: $t, description: (if $t in $installed { 'installed' } else { '' })} }
}

# --- cargo generate-rpm ---------------------------------------------------------------------------

# Build an .rpm package from the built binaries.
export extern "cargo generate-rpm" [
    --arch(-a): string@$CARGO_RPM_ARCHS | string  # Architecture of the package
    --output(-o): path  # File or directory to write the .rpm to
    --package(-p): string@cargo-rpm-packages  # Package of the workspace
    --auto-req: string@$CARGO_RPM_AUTO_REQ | path  # How to find requirements, or a script that finds them
    --target: string@cargo-rpm-targets  # Target the binaries were built for
    --target-dir: directory  # Target directory of the build
    --profile: string@cargo-rpm-profiles  # Profile the binaries were built with (default: release)
    --payload-compress: string@$CARGO_RPM_COMPRESS  # Compression of the payload
    --source-date: int  # Timestamp for the files and build time, for reproducible builds
    --metadata-overwrite*: list<[file: path ("#" table: string)?]>  # TOML file whose metadata overrides Cargo.toml's (`file.toml#table`)
    --set-metadata(-s)*: string  # Metadata to override, as TOML
    --variant*: list<string@cargo-rpm-variants>  # Variants to apply
    --help(-h)  # Print help
    --version(-V)  # Print the version
]
