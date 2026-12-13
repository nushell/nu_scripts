# Completions for cargo-about, which writes the licenses of a crate's dependencies into a
# document (`cargo about`), in the completion language.

const CARGO_ABOUT_LOG_LEVELS = {
    off: "No logging"
    error: "Errors only"
    warn: "Warnings and errors (default)"
    info: "Informational messages too"
    debug: "Debug messages too"
    trace: "Everything"
}

const CARGO_ABOUT_COLORS = {
    auto: "Color when writing to a terminal (default)"
    always: "Always color"
    never: "Never color"
}

const CARGO_ABOUT_FORMATS = {
    handlebars: "Render Handlebars templates (default)"
    json: "The license data as JSON"
}

# The about.toml of `--config`, or the nearest one above the manifest or current directory.
def cargo-about-read-config [config?: string, manifest_path?: string]: nothing -> record {
    if ($config | is-not-empty) and ($config | path exists) {
        return (try { open --raw $config | from toml } catch { {} })
    }
    mut at = if ($manifest_path | is-not-empty) {
        $manifest_path | path expand | path dirname
    } else {
        $env.PWD
    }
    loop {
        let candidate = $at | path join about.toml
        if ($candidate | path exists) {
            return (try { open --raw $candidate | from toml } catch { {} })
        }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    {}
}

# The targets of about.toml and the target triples rustc knows.
@refresh --watch [about.toml]
def cargo-about-targets [
    --config(-c): string  # Path to about.toml
    --manifest-path(-m): string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let doc = cargo-about-read-config $config $manifest_path
    let from_cfg = ($doc.targets? | default []) | each {|t| {value: $t, description: "in about.toml"} }
    let out = try { ^rustc --print target-list | complete } catch { {exit_code: 1, stdout: ''} }
    let triples = if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    ($from_cfg ++ ($triples | each {|t| {value: $t, description: ''} })) | uniq-by value
}

# The features of Cargo.toml and of its workspace members.
@refresh --watch [Cargo.toml about.toml]
def cargo-about-features [
    --manifest-path(-m): string  # Path to Cargo.toml
]: nothing -> list<string> {
    let m = if ($manifest_path | is-not-empty) { $manifest_path } else { ($env.PWD | path join Cargo.toml) }
    if not ($m | path exists) { return [] }
    let root_dir = $m | path expand | path dirname
    let doc = try { open --raw $m | from toml } catch { {} }
    let direct = ($doc | get -o features) | default {} | columns
    let members = ($doc.workspace?.members? | default [])
        | each {|pat| try { glob ($root_dir | path join $pat | path join Cargo.toml) } catch { [] } }
        | flatten
        | each {|sub| try { open --raw $sub | from toml | get -o features | default {} | columns } catch { [] } }
        | flatten
    ($direct ++ $members) | uniq
}

# The Handlebars templates (`*.hbs`) of the current directory.
@refresh --watch [about.hbs]
def cargo-about-templates []: nothing -> list<string> {
    try {
        glob '*.hbs' | each {|p| $p | path parse | get stem } | uniq
    } catch { [] }
}

# The locked crates, as `NAME-VERSION`.
@refresh --watch [Cargo.lock]
def cargo-about-crate-specs []: nothing -> table<value: string, description: string> {
    mut at = $env.PWD
    loop {
        let lock = $at | path join Cargo.lock
        if ($lock | path exists) {
            return (try {
                open --raw $lock | from toml | get -o package | default []
                | each {|p| {value: $"($p.name)-($p.version)", description: $"($p.name) v($p.version)"} }
                | uniq-by value
            } catch { [] })
        }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    []
}

# A part of a license file, `[START]!![END]`.
type cargo-about-subsection = [(start: text)? "!!" (end: text)?]

# Write the licenses of the dependencies; the options come before the subcommand.
export extern "cargo about" [
    -L: string@$CARGO_ABOUT_LOG_LEVELS  # Lowest level to log
    --color(-c): string@$CARGO_ABOUT_COLORS  # When to color the output
]

# Print help or the version.
export extern "cargo about" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Write a default about.toml and about.hbs.
export extern "cargo about init" [
    --no-handlebars  # Don't write about.hbs
    --overwrite  # Replace existing files
    --help(-h)  # Print help
]

# Render the licenses of the dependencies with templates.
export extern "cargo about generate" [
    templates?: path  # Template, or directory of templates (needless with --format json)
    --config(-c): path  # Path to about.toml
    --threshold: number  # Confidence a license text must reach, 0.0 to 1.0 (default: 0.8)
    --features*: string@cargo-about-features  # Features to activate (space-separated)
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --target*: string@cargo-about-targets.value  # Only dependencies of this target triple
    --offline  # Run without accessing the network
    --locked  # Assert that Cargo.lock will remain unchanged
    --frozen  # Same as --locked and --offline
    --manifest-path(-m): path  # Path to Cargo.toml
    --workspace  # Use every package of the workspace
    --fail  # Fail if a license can't be found or clarified
    --name(-n): string@cargo-about-templates  # Template to render, from a directory of them
    --output-file(-o): path  # Write the output to this file
    --format: string@$CARGO_ABOUT_FORMATS  # Output format
    --help(-h)  # Print help
]

# Print the clarification of a license file read from a local directory.
export extern "cargo about clarify" [
    file: path  # License file, relative to the root
    "path"
    root: directory  # Directory the file is in
    --subsections(-s)*: cargo-about-subsection  # Only this part of the file
    --threshold: number  # Confidence the license text must reach, 0.0 to 1.0
    --help(-h)  # Print help
]

# Print the clarification of a license file read from a git repository.
export extern "cargo about clarify" [
    file: path  # License file, relative to the repository
    "repo"
    rev: string  # Commit or tag to read it at
    repo: string  # URL of the repository
    --subsections(-s)*: cargo-about-subsection  # Only this part of the file
    --threshold: number  # Confidence the license text must reach, 0.0 to 1.0
    --help(-h)  # Print help
]

# Print the clarification of a license file read from a crate in cargo's cache.
export extern "cargo about clarify" [
    file: path  # License file, relative to the crate
    "crate"
    spec: string@cargo-about-crate-specs.value  # Crate, `NAME-VERSION`
    --subsections(-s)*: cargo-about-subsection  # Only this part of the file
    --threshold: number  # Confidence the license text must reach, 0.0 to 1.0
    --help(-h)  # Print help
]
