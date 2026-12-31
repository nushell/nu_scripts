# Completions for cargo-shear, which removes unused dependencies (`cargo shear`), in the
# completion language.

# The packages of the workspace around the current directory.
@refresh --watch [Cargo.toml]
def cargo-shear-packages []: nothing -> table<name: string, description: string> {
    mut at = $env.PWD
    mut chain = []
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) { $chain = ($chain | append $candidate) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    if ($chain | is-empty) { return [] }
    let root = $chain
        | where {|m| (try { (open --raw $m | from toml).workspace? != null } catch { false }) }
        | last
        | default ($chain | first)
    let root_dir = $root | path dirname
    let members = try {
        let doc = open --raw $root | from toml
        ($doc.workspace?.members? | default [])
        | each {|pat| try { glob ($root_dir | path join $pat | path join Cargo.toml) } catch { [] } }
        | flatten
    } catch { [] }
    ([$root] ++ $chain ++ $members)
    | uniq
    | where { path exists }
    | each {|m|
        try {
            let doc = open --raw $m | from toml
            if ($doc.package?.name? | is-not-empty) {
                [{name: $doc.package.name, description: ($m | path relative-to $env.PWD | default $m)}]
            } else {
                []
            }
        } catch { [] }
    }
    | flatten
    | uniq-by name
}

# Find the unused dependencies of a package or workspace, and remove them with --fix.
export extern "cargo shear" [
    path?: directory  # Directory of the package or workspace (default: the current one)
    --fix  # Remove the unused dependencies
    --expand  # Expand macros with `cargo expand` (needs nightly) to find their uses
    --package(-p)*: string@cargo-shear-packages.name  # Check only this package
    --exclude*: string@cargo-shear-packages.name  # Don't check this package
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --frozen  # Same as --locked and --offline
    --version(-V)  # Print the version
    --help(-h)  # Print help
]
