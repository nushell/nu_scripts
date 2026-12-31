# Completions for cargo-rdme, which writes a crate's doc comment into its README, in the completion
# language. Load with `use cargo-rdme-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_RDME_ENTRYPOINTS = {
    auto: "The library, or the only binary (default)"
    lib: "The library"
    bin: "The binary"
}

# The output of a program, or nothing when it fails or is missing; never installs toolchains.
def cargo-rdme-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The packages of the workspace and their binaries (`cargo metadata --no-deps --offline`).
def cargo-rdme-workspace []: nothing -> table<name: string, kind: string, package: string, description: string> {
    let meta = try { cargo-rdme-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never } | from json } catch { {} }
    $meta.packages? | default [] | each {|p|
        let bins = $p.targets | where {|t| 'bin' in $t.kind } | each {|t| {name: $t.name, kind: bin, package: $p.name, description: $p.name} }
        [{name: $p.name, kind: package, package: $p.name, description: $"v($p.version)"}] ++ $bins
    } | flatten
}

# --- cargo rdme -----------------------------------------------------------------------------------

# Write the crate's doc comment into the README, between its cargo-rdme markers.
export extern "cargo rdme" [
    --workspace-project(-w): string@cargo-rdme-workspace.name(kind: package)  # Package of the workspace
    --entrypoint: string@$CARGO_RDME_ENTRYPOINTS | ["bin:" bin: string@cargo-rdme-workspace.name(kind: bin)]  # Target whose doc comment to use, or bin:NAME
    --readme-path(-r): path  # README to update
    --line-terminator: string@[auto lf crlf]  # Line endings to write (default: auto)
    --heading-base-level: int  # Level of the doc comment's top headings
    --check(-c)  # Only check that the README is up to date
    --no-fail-on-warnings  # With --check, don't fail on warnings
    --force(-f)  # Update the README even when it has uncommitted changes
    --intralinks-strip-links  # Drop intralinks instead of resolving them
    --help(-h)  # Print help
    --version(-V)  # Print the version
]
