# Completions for cargo-run-bin (`cargo bin`), which builds and runs the binaries a project pins in
# its Cargo.toml, in the completion language. Load with `use cargo-run-bin-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# The binaries of `[package.metadata.bin]` or `[workspace.metadata.bin]` in the Cargo.toml files
# from here up: a package, or the binaries it lists under `bins`.
def cargo-run-bin-binaries []: nothing -> table<value: string, description: string> {
    mut at = $env.PWD
    mut manifests = []
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) { $manifests = ($manifests | append $candidate) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    $manifests | each {|m|
        try {
            let doc = open --raw $m | from toml
            let table = $doc.package?.metadata?.bin? | default ($doc.workspace?.metadata?.bin? | default {})
            $table | transpose package spec | each {|row|
                if ($row.spec | describe) == 'string' {
                    [{value: $row.package, description: $"v($row.spec)"}]
                } else {
                    let version = $row.spec.version? | default ($row.spec.git? | default ($row.spec.path? | default ''))
                    let bins = $row.spec.bins? | default []
                    if ($bins | is-empty) {
                        [{value: $row.package, description: $version}]
                    } else {
                        $bins | each {|b| {value: $b, description: $"($row.package) ($version)"} }
                    }
                }
            } | flatten
        } catch { [] }
    } | flatten | uniq-by value
}

# --- cargo bin ------------------------------------------------------------------------------------

# Install the pinned binaries, sync the cargo aliases, or print help or the version.
export extern "cargo bin" [
    (
        --install(-i)  # Build and cache every pinned binary not installed yet
        | --sync-aliases(-s)  # Write cargo aliases for the pinned cargo-* binaries to .cargo/config.toml
        | --build(-b)  # Same as --install (deprecated)
        | --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Build a pinned binary if needed and run it; the words after it are its own.
@options-first
export extern "cargo bin" [
    binary: string@cargo-run-bin-binaries  # A binary pinned in Cargo.toml
    ...args: string  # Arguments for the binary
]
