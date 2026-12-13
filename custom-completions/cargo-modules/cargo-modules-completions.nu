# Completions for cargo-modules, which shows a crate's module tree, the dependencies between its
# items, and its orphaned source files, in the completion language.
# Load with `use cargo-modules-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_MODULES_LAYOUTS = {
    none: "No layout attribute"
    dot: "Hierarchical"
    neato: "Spring model (default)"
    twopi: "Radial"
    circo: "Circular"
    fdp: "Force-directed"
    sfdp: "Force-directed, for large graphs"
}

const CARGO_MODULES_SPLINES = {
    none: "No edges"
    line: "Straight lines (default)"
    spline: "Curves"
    ortho: "Right angles"
}

# The output of a program, or nothing when it fails or is missing; never installs toolchains.
def cargo-modules-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The packages, binaries and features of the workspace (`cargo metadata --no-deps --offline`).
def cargo-modules-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try { cargo-modules-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json } catch { {} }
    $meta.packages? | default [] | each {|p|
        let bins = $p.targets | where {|t| 'bin' in $t.kind } | each {|t| {name: $t.name, kind: bin, description: $p.name} }
        let features = $p.features | columns | each {|f| {name: $f, kind: feature, description: $p.name} }
        [{name: $p.name, kind: package, description: $"v($p.version)"}] ++ $bins ++ $features
    } | flatten
}

# The module paths of the crate (`crate::a::b`), from the files under src.
def cargo-modules-paths []: nothing -> list<string> {
    let src = $env.PWD | path join src
    if not ($src | path exists) { return [crate] }
    let modules = glob ($src | path join '**/*.rs') | each {|f|
        let parts = $f | path relative-to $src | path split
        let stem = $parts | last | str replace --regex '\.rs$' ''
        let segments = if $stem in [lib main mod] { $parts | drop 1 } else { ($parts | drop 1) ++ [$stem] }
        if ($segments | is-empty) { null } else { $"crate::($segments | str join '::')" }
    } | compact
    [crate] ++ $modules | uniq
}

# The targets rustc knows.
@refresh once
def cargo-modules-targets []: nothing -> list<string> {
    cargo-modules-quietly { ^rustc --print target-list } | lines
}

# Which crate to analyze, and how
type cargo-modules-crate-flags = (
    --lib  # Analyze the library
    --bin: string@cargo-modules-workspace.name(kind: bin)  # Analyze this binary
    --package(-p): string@cargo-modules-workspace.name(kind: package)  # Package of the workspace
    --features: list<string@cargo-modules-workspace.name(kind: feature)>  # Features to enable
    --all-features  # Enable every feature
    --no-default-features  # Don't enable the default features
    --target: string@cargo-modules-targets  # Analyze for this target
    --manifest-path: path  # Cargo.toml of the project
    --cfg-test  # Analyze with cfg(test) set
    --verbose  # Say more
    --help(-h)  # Print help
)

# What the tree or graph starts from and how deep it goes
type cargo-modules-focus-flags = (
    --focus-on: string@cargo-modules-paths  # Module path or use tree to start from
    --max-depth: int  # Depth to go to, from the crate or the focus
)

# --- cargo modules --------------------------------------------------------------------------------

# Print help or the version.
export extern "cargo modules" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Print the crate's modules and items as a tree.
@at-most-one [--lib --bin]
export extern "cargo modules structure" [
    ...cargo-modules-crate-flags
    ...cargo-modules-focus-flags
    --sort-by: string@[name visibility kind]  # Order of the items (default: name)
    --sort-reversed  # Reverse the order
    --no-fns  # Leave out functions
    --no-traits  # Leave out traits
    --no-types  # Leave out structs, enums and unions
]

# Print the dependencies between the crate's items as a Graphviz graph.
@at-most-one [--lib --bin]
@at-most-one [--acyclic --focus-on]
export extern "cargo modules dependencies" [
    ...cargo-modules-crate-flags
    ...cargo-modules-focus-flags
    --acyclic  # Fail when the graph has a cycle
    --layout: string@$CARGO_MODULES_LAYOUTS  # Graphviz layout
    --splines: string@$CARGO_MODULES_SPLINES  # How to draw the edges
    --no-externs  # Leave out the items of other crates
    --no-fns  # Leave out functions
    --no-modules  # Leave out modules
    --no-owns  # Leave out the edges of ownership
    --no-private  # Leave out private items
    --no-pub-crate  # Leave out pub(crate) items
    --no-pub-module  # Leave out pub(in path) items
    --no-sysroot  # Leave out std, core and alloc
    --no-traits  # Leave out traits
    --no-types  # Leave out structs, enums and unions
    --no-uses  # Leave out the edges of use
]

# List the source files of the crate that no module includes.
@at-most-one [--lib --bin]
export extern "cargo modules orphans" [
    ...cargo-modules-crate-flags
    --deny  # Fail when there are orphans
]
