# Completions for cargo-cyclonedx, which writes CycloneDX software bills of materials
# (`cargo cyclonedx`), in the completion language.

const CARGO_CYCLONEDX_FORMATS = {
    xml: "CycloneDX XML (default)"
    json: "CycloneDX JSON"
}

const CARGO_CYCLONEDX_DESCRIBE = {
    crate: "One SBOM per crate, its targets as subcomponents (default)"
    binaries: "One SBOM per binary or cdylib target"
    all-cargo-targets: "One SBOM per target, libraries included"
}

const CARGO_CYCLONEDX_SPEC_VERSIONS = {
    "1.3": "CycloneDX 1.3 (default)"
    "1.4": "CycloneDX 1.4"
    "1.5": "CycloneDX 1.5"
}

# The features of the workspace's manifests.
@refresh --watch [Cargo.toml]
def cargo-cyclonedx-features [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, description: string> {
    let m = if ($manifest_path | is-not-empty) { $manifest_path } else { ($env.PWD | path join Cargo.toml) }
    if not ($m | path exists) { return [] }
    let root_dir = $m | path expand | path dirname
    let doc = try { open --raw $m | from toml } catch { {} }
    let members = ($doc.workspace?.members? | default [])
        | each {|pat| try { glob ($root_dir | path join $pat | path join Cargo.toml) } catch { [] } }
        | flatten
    ([$m] ++ $members)
    | uniq
    | where { path exists }
    | each {|f|
        try {
            let sdoc = open --raw $f | from toml
            let pkg = $sdoc.package?.name? | default 'workspace'
            ($sdoc | get -o features | default {} | columns) | each {|feat| {name: $feat, description: $"feature of ($pkg)"} }
        } catch { [] }
    }
    | flatten
    | uniq-by name
}

# `all` and the target triples rustc knows.
@refresh once
def cargo-cyclonedx-targets []: nothing -> table<value: string, description: string> {
    let out = try { ^rustc --print target-list | complete } catch { {exit_code: 1, stdout: ''} }
    let triples = if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    [{value: all, description: "Dependencies of every target platform"}] ++ ($triples | each {|t| {value: $t, description: ''} })
}

# Write a software bill of materials for each crate.
@at-most-one [--all --top-level]
@at-most-one [--describe --override-filename]
@at-most-one [--verbose --quiet]
export extern "cargo cyclonedx" [
    --manifest-path: path  # Path to Cargo.toml
    --format(-f): string@$CARGO_CYCLONEDX_FORMATS  # Format of the SBOM
    --describe: string@$CARGO_CYCLONEDX_DESCRIBE  # What each SBOM describes
    --spec-version: string@$CARGO_CYCLONEDX_SPEC_VERSIONS | string  # CycloneDX specification version
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --features(-F)*: list<string@cargo-cyclonedx-features.name>  # Features to activate
    --target: string@cargo-cyclonedx-targets.value  # Target triple of the dependencies, or `all`
    --target-in-filename  # Put the target triple in the file name
    --all(-a)  # Include every transitive dependency (default)
    --top-level  # Include only the direct dependencies
    --override-filename: string  # File name of the SBOM, without extension
    --license-strict  # Reject licenses that aren't valid SPDX expressions
    --license-accept-named*: string  # Accept this non-SPDX license name
    --no-build-deps  # Leave out build-dependencies
    --verbose(-v)*  # More output (repeatable)
    --quiet(-q)*  # Less output (repeatable)
    --version(-V)  # Print the version
    --help(-h)  # Print help
]
