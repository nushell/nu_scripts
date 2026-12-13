# Completions for cargo-expand, which shows the result of macro expansion, in the completion
# language.
# Load with `use cargo-expand-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_EXPAND_COLORS = {
    auto: "Colour on a terminal (default)"
    always: "Always colour"
    never: "Never colour"
}

const CARGO_EXPAND_CARGO_PROFILES = {
    dev: "Unoptimized debug profile (default)"
    release: "Optimized"
    test: "Test profile"
    bench: "Benchmark profile"
}

const CARGO_EXPAND_FALLBACK_THEMES = [
    "1337"
    "Coldark-Cold"
    "Coldark-Dark"
    "DarkNeon"
    "Dracula"
    "GitHub"
    "Monokai Extended"
    "Monokai Extended Bright"
    "Monokai Extended Light"
    "Monokai Extended Origin"
    "Nord"
    "OneHalfDark"
    "OneHalfLight"
    "Solarized (dark)"
    "Solarized (light)"
    "Sublime Snazzy"
    "TwoDark"
    "Visual Studio Dark+"
    "ansi"
    "base16"
    "base16-256"
    "gruvbox-dark"
    "gruvbox-light"
    "zenburn"
]

# Run an external command quietly and return its stdout when it succeeds.
def cargo-expand-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# The workspace root above `--manifest-path` or the working directory.
def cargo-expand-root [manifest_path?: string]: nothing -> string {
    mut at = if ($manifest_path | is-not-empty) {
        $env.PWD | path join $manifest_path | path dirname
    } else {
        $env.PWD
    }
    mut nearest = ""
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) {
            if ($nearest | is-empty) { $nearest = $at }
            let toml = try { open $candidate } catch { {} }
            if ($toml.workspace? != null) { return $at }
        }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    if ($nearest | is-empty) { $env.PWD } else { $nearest }
}

# Highlighting themes, from `cargo expand --themes` (which builds nothing) or `bat --list-themes`.
@refresh once
def cargo-expand-themes []: nothing -> table<value: string, description: string> {
    let live = cargo-expand-quiet { ^cargo expand --themes }
    let raw = if ($live | is-not-empty) {
        $live | lines
    } else {
        let bat_out = cargo-expand-quiet { ^bat --list-themes }
        if ($bat_out | is-not-empty) { $bat_out | lines } else { $CARGO_EXPAND_FALLBACK_THEMES }
    }
    $raw | where ($it | str trim) != "" | each {|t| {value: $t, description: "syntax highlighting theme"} }
}

# Workspace packages, targets and features, from `cargo metadata --no-deps --offline`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-expand-workspace [
    --manifest-path(-m): string
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-expand-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg_row = [{name: $p.name, kind: "package", package: $p.name, description: $"v($p.version)"}]
        let target_rows = $p.targets? | default [] | each {|t|
            let raw = $t.kind? | default ["lib"] | first
            let kind = if $raw in ["bin" "example" "test" "bench"] { $raw } else { "lib" }
            {name: $t.name, kind: $kind, package: $p.name, description: $"($kind) in ($p.name)"}
        }
        let feat_rows = $p.features? | default {} | transpose name deps | each {|f|
            {name: $f.name, kind: "feature", package: $p.name, description: $"feature of ($p.name)"}
        }
        $pkg_row ++ $target_rows ++ $feat_rows
    } | flatten
}

# The modules and items under src/, as paths (`foo::bar`).
@refresh --watch [Cargo.toml]
def cargo-expand-items [--manifest-path(-m): string]: nothing -> table<value: string, description: string> {
    let root = cargo-expand-root $manifest_path
    let src_dir = $root | path join src
    if not ($src_dir | path exists) { return [] }
    let files = try { glob ($src_dir | path join "**/*.rs" | into string) } catch { [] }
    $files | each {|f|
        let rel = try { $f | path relative-to $src_dir } catch { "" }
        let parts = $rel | str replace --regex '\.rs$' '' | path split
        let mod_parts = $parts | where {|seg| $seg not-in ["lib" "main" "mod"] }
        let mod_prefix = $mod_parts | str join "::"
        let mod_row = if ($mod_prefix | is-not-empty) {
            [{value: $mod_prefix, description: $"module in src/($rel)"}]
        } else { [] }
        let text = try { open --raw $f } catch { "" }
        let decls = $text | lines | parse --regex '^\s*(?:pub(?:\([^)]*\))?\s+)?(?:async\s+|const\s+|unsafe\s+)*(?<kind>fn|struct|enum|trait|type|mod|union)\s+(?<ident>[A-Za-z_][A-Za-z0-9_]*)'
        let item_rows = $decls | each {|d|
            let full = if ($mod_prefix | is-empty) { $d.ident } else { $"($mod_prefix)::($d.ident)" }
            {value: $full, description: $"($d.kind) in src/($rel)"}
        }
        $mod_row ++ $item_rows
    } | flatten | uniq-by value
}

# The profiles of Cargo.toml, and cargo's own.
@refresh --watch [Cargo.toml]
def cargo-expand-profiles [--manifest-path(-m): string]: nothing -> table<value: string, description: string> {
    let manifest = (cargo-expand-root $manifest_path) | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_EXPAND_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Target triples: installed and available from rustup, or rustc's list.
@refresh 5min
def cargo-expand-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-expand-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-expand-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# --- cargo expand ---------------------------------------------------------------------------------

# Print help, the version, or the highlighting themes.
export extern "cargo expand" [
    (
        --help(-h)  # Print help
        | --version  # Print the version
        | --themes  # Print the highlighting themes
    )
]

# Show the result of macro expansion, formatted and highlighted.
@at-most-one [--lib --bin --example --test --bench]
@at-most-one [--release --profile]
export extern "cargo expand" [
    item?: string@cargo-expand-items  # Module or item to expand, as foo::bar
    --ugly  # Don't format the expanded code
    --theme: string@cargo-expand-themes  # Highlighting theme
    --color: string@$CARGO_EXPAND_COLORS  # When to colour the output
    --verbose  # Print the `cargo rustc` commands
    --quiet(-q)  # Don't print cargo's log
    --package(-p)?: string@cargo-expand-workspace.name(kind: package)  # Package to expand
    --lib  # Expand the library
    --bin?: string@cargo-expand-workspace.name(kind: bin)  # Expand this binary
    --example?: string@cargo-expand-workspace.name(kind: example)  # Expand this example
    --test?: string@cargo-expand-workspace.name(kind: test)  # Expand this integration test
    --tests  # Include `#[cfg(test)]` code of the library or binary
    --bench?: string@cargo-expand-workspace.name(kind: bench)  # Expand this benchmark
    --features(-F)*: list<string@cargo-expand-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the default feature
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Build as much as possible after an error
    --release  # Expand with the release profile
    --profile: string@cargo-expand-profiles  # Expand with this profile
    --target: string@cargo-expand-targets  # Expand for this target triple
    --target-dir: directory  # Directory for build artifacts
    --manifest-path(-m): path  # Path to Cargo.toml
    --ignore-rust-version  # Ignore the packages' rust-version
    --locked  # Require Cargo.lock to be up to date
    --offline  # Run without network access
    --frozen  # Require Cargo.lock and the cache to be up to date
    --config*: string  # Override a Cargo configuration value (KEY=VALUE)
    -Z*: string  # Unstable (nightly-only) cargo flag
    --help(-h)  # Print help
]
