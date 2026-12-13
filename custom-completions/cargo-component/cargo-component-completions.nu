# Completions for cargo-component, which builds WebAssembly components with Cargo, in the completion
# language.
# Load with `use cargo-component-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_COMPONENT_COLORS = {
    auto: "Colour on a terminal (default)"
    always: "Always colour"
    never: "Never colour"
}

const CARGO_COMPONENT_VCS = {
    git: "Git"
    hg: "Mercurial"
    pijul: "Pijul"
    fossil: "Fossil"
    none: "No version control"
}

const CARGO_COMPONENT_EDITIONS = {
    "2015": "Rust 2015"
    "2018": "Rust 2018"
    "2021": "Rust 2021"
    "2024": "Rust 2024"
}

const CARGO_COMPONENT_EDITORS = {
    vscode: "Write .vscode/settings.json for rust-analyzer (default)"
    emacs: "Write .dir-locals.el for lsp-mode"
    none: "Write no editor settings"
}

const CARGO_COMPONENT_TARGETS = {
    "wasm32-wasip1": "WASI 0.1, adapted to a component (default)"
    "wasm32-wasip2": "WASI 0.2"
    "wasm32-wasi": "Old name of wasm32-wasip1"
    "wasm32-unknown-unknown": "Bare WebAssembly"
}

const CARGO_COMPONENT_MESSAGE_FORMATS = {
    human: "Text"
    short: "One line per diagnostic"
    json: "JSON"
    "json-diagnostic-short": "JSON, with short rendered diagnostics"
    "json-diagnostic-rendered-ansi": "JSON, with coloured rendered diagnostics"
    "json-render-diagnostics": "JSON, with diagnostics rendered by cargo"
}

# A target triple: a WebAssembly one, or any other.
type cargo-component-target = string@$CARGO_COMPONENT_TARGETS | string

# The Cargo.toml of `--manifest-path`, or those above the working directory, with workspace members.
def cargo-component-manifests [manifest_path?: string]: nothing -> list<string> {
    if ($manifest_path | is-not-empty) {
        return (if ($manifest_path | path exists) { [$manifest_path] } else { [] })
    }
    mut at = $env.PWD
    mut found = []
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) { $found = ($found | append $candidate) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    let members = $found | each {|m|
        let dir = $m | path dirname
        let globs = try { open $m | get -o workspace.members | default [] } catch { [] }
        $globs | each {|g| try { glob ($dir | path join $g "Cargo.toml") } catch { [] } } | flatten
    } | flatten
    ($found ++ $members) | uniq
}

# The packages of the workspace.
@refresh --watch [Cargo.toml]
def cargo-component-packages [--manifest-path: string]: nothing -> table<value: string, description: string> {
    cargo-component-manifests $manifest_path | each {|f|
        try {
            let d = open $f
            let name = $d | get -o package.name | default ""
            if ($name | is-empty) { null } else {
                let comp_pkg = $d | get -o package.metadata.component.package | default ""
                let ver = $d | get -o package.version | default ""
                let desc = ([($"v($ver)" | if $ver == "" { "" } else { $in }) $comp_pkg] | where $it != "" | str join " · ")
                {value: $name, description: (if ($desc | is-empty) { "Workspace package" } else { $desc })}
            }
        } catch { null }
    } | compact | uniq-by value
}

# The features of the workspace.
@refresh --watch [Cargo.toml]
def cargo-component-features [--manifest-path: string]: nothing -> table<value: string, description: string> {
    cargo-component-manifests $manifest_path | each {|f|
        try {
            let d = open $f
            let pkg = $d | get -o package.name | default ""
            $d | get -o features | default {} | columns | each {|feat|
                {value: $feat, description: (if ($pkg | is-empty) { "Cargo feature" } else { $"Feature of ($pkg)" })}
            }
        } catch { [] }
    } | flatten | uniq-by value
}

# The component dependencies of `[package.metadata.component]`.
@refresh --watch [Cargo.toml]
def cargo-component-deps [--manifest-path: string]: nothing -> table<value: string, description: string> {
    cargo-component-manifests $manifest_path | each {|f|
        try {
            let comp = open $f | get -o package.metadata.component | default {}
            let d1 = $comp | get -o dependencies | default {} | columns | each {|c| {value: $c, description: "component.dependencies"} }
            let d2 = $comp | get -o target.dependencies | default {} | columns | each {|c| {value: $c, description: "component.target.dependencies"} }
            $d1 ++ $d2
        } catch { [] }
    } | flatten | uniq-by value
}

# The registries of `[package.metadata.component.registries]`.
@refresh --watch [Cargo.toml]
def cargo-component-registries [--manifest-path: string]: nothing -> table<value: string, description: string> {
    cargo-component-manifests $manifest_path | each {|f|
        try {
            open $f | get -o package.metadata.component.registries | default {} | transpose value url | each {|r|
                {value: $r.value, description: ($r.url | into string)}
            }
        } catch { [] }
    } | flatten | uniq-by value
}

# Options of every command
type cargo-component-common-flags = (
    --quiet(-q)  # Don't print log messages
    --verbose(-v)*  # Say more (-vv: even more)
    --color: string@$CARGO_COMPONENT_COLORS  # When to colour the output
    --cache-dir: directory  # Cache of component dependencies
    --config: path  # wasm-pkg-tools configuration file
)

# Options of the cargo commands cargo-component wraps
type cargo-component-cargo-flags = (
    --package(-p)*: string@cargo-component-packages  # Package to build
    --workspace(--all)                           # Every package of the workspace
    --exclude*: string@cargo-component-packages  # Leave out this package
    --lib  # The library
    --bins  # Every binary
    --bin*: string  # This binary
    --examples  # Every example
    --example*: string  # This example
    --tests  # Every test target
    --test*: string  # This integration test
    --benches  # Every benchmark
    --bench*: string  # This benchmark
    --all-targets  # Every target
    --features(-F)*: list<string@cargo-component-features>  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the default feature
    --release(-r)  # Build with the release profile
    --profile: string  # Build with this profile
    --target*: cargo-component-target  # Target triple (default: wasm32-wasip1)
    --target-dir: directory  # Directory for build artifacts
    --manifest-path: path  # Path to Cargo.toml
    --message-format: string@$CARGO_COMPONENT_MESSAGE_FORMATS  # Diagnostic format
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Build as much as possible after an error
    --frozen  # Require Cargo.lock and the cache to be up to date
    --locked  # Require Cargo.lock to be up to date
    --offline  # Run without network access
    --quiet(-q)  # Don't print cargo's log
    --verbose(-v)*  # Say more
    --color: string@$CARGO_COMPONENT_COLORS  # When to colour the output
)

# --- cargo component ------------------------------------------------------------------------------

# Build WebAssembly components with Cargo.
export extern "cargo component" [
    ...cargo-component-common-flags
]

# Print help or the version.
export extern "cargo component" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Print the help of `cargo component new`.
export extern "cargo component new" [
    --help(-h)  # Print help
]

# Create a component package.
@at-most-one [--bin --lib]
@at-most-one [--bin --proxy]
@at-most-one [--bin --lib]
@at-most-one [--bin --lib]
@at-most-one [--bin --proxy]
@requires [--proxy] [--lib]
export extern "cargo component new" [
    path: directory  # Directory of the new package
    --vcs: string@$CARGO_COMPONENT_VCS  # Version control to set up
    --bin(--command)                    # A command component (default)
    --lib(--reactor)  # A library (reactor) component
    --proxy  # Use the wasi:http/proxy adapter (with --lib)
    --edition: string@$CARGO_COMPONENT_EDITIONS  # Rust edition
    --namespace: string  # Namespace of the component package (default: component)
    --name: string  # Name of the Cargo package
    --editor: string@$CARGO_COMPONENT_EDITORS  # Editor settings to write
    --target(-t): string  # WIT world to target, `<package>[/<world>][@<version>]`
    --registry: string@cargo-component-registries  # Registry to resolve the target from
    --no-rustfmt  # Don't format the generated code
    ...cargo-component-common-flags
]

# Print the help of `cargo component add`.
export extern "cargo component add" [
    --help(-h)  # Print help
]

# Add a component dependency.
export extern "cargo component add" [
    package: string  # Package to depend on, `<namespace>:<name>[@<version>]`
    --manifest-path: path  # Path to Cargo.toml
    --dry-run  # Print the change without writing it
    --package(-p): string@cargo-component-packages  # Workspace package to add it to
    --registry(-r): string@cargo-component-registries  # Registry to use
    --name: string  # Name to give the dependency
    --target  # Add it to the target dependencies
    --path: path  # Depend on this WIT file or directory
    ...cargo-component-common-flags
    --help(-h)  # Print help
]

# Remove a component dependency.
export extern "cargo component remove(rm)" [
    package?: string@cargo-component-deps  # Dependency to remove
    --manifest-path: path  # Path to Cargo.toml
    --dry-run  # Print the change without writing it
    --package(-p): string@cargo-component-packages  # Workspace package to remove it from
    --target  # Remove it from the target dependencies
    ...cargo-component-common-flags
    --help(-h)  # Print help
]

# Generate the WIT bindings without building.
export extern "cargo component bindings" [
    --manifest-path: path  # Path to Cargo.toml
    --package(-p)*: string@cargo-component-packages  # Only this package
    --workspace  # Every package of the workspace
    --frozen  # Require the lock file and the cache to be up to date
    --locked  # Require the lock file to be up to date
    --offline  # Run without network access
    ...cargo-component-common-flags
    --help(-h)  # Print help
]

# Update the dependencies of Cargo-component.lock.
export extern "cargo component update" [
    --dry-run  # Print the changes without writing them
    --frozen  # Require the lock file and the cache to be up to date
    --manifest-path: path  # Path to Cargo.toml
    --locked  # Require the lock file to be up to date
    --offline  # Run without network access
    ...cargo-component-common-flags
    --help(-h)  # Print help
]

# Publish the component to a registry.
@at-most-one [--all-features --no-default-features]
export extern "cargo component publish" [
    --target: cargo-component-target  # Target triple (default: wasm32-wasip1)
    --frozen  # Require the lock file and the cache to be up to date
    --target-dir: directory  # Directory for build artifacts
    --locked  # Require the lock file to be up to date
    --package(-p): string@cargo-component-packages  # Package to publish
    --manifest-path: path  # Path to Cargo.toml
    --offline  # Run without network access
    --features*: list<string@cargo-component-features>  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the default feature
    --jobs(-j): int  # Number of parallel jobs
    --dry-run  # Do everything but publish
    --registry: string@cargo-component-registries  # Registry to publish to
    ...cargo-component-common-flags
    --help(-h)  # Print help
]

# --- Wrapped cargo commands -----------------------------------------------------------------------

# Build the package as a WebAssembly component.
export extern "cargo component build(b)" [
    ...cargo-component-cargo-flags
    --help(-h)  # Print help
]

# Check the package and its bindings without building.
export extern "cargo component check(c)" [
    ...cargo-component-cargo-flags
    --help(-h)  # Print help
]

# Build the tests as components and run them.
export extern "cargo component test(t)" [
    filter?: string  # Only tests whose name contains this
    ...cargo-component-cargo-flags
    --no-run  # Build the tests without running them
    --no-fail-fast  # Run every test even after a failure
    --doc  # Only the documentation tests
    --help(-h)  # Print help
    --
    ...test_args: string  # Arguments of the test runner
]

# Build the benchmarks as components and run them.
export extern "cargo component bench" [
    filter?: string  # Only benchmarks whose name contains this
    ...cargo-component-cargo-flags
    --no-run  # Build the benchmarks without running them
    --no-fail-fast  # Run every benchmark even after a failure
    --help(-h)  # Print help
    --
    ...bench_args: string  # Arguments of the benchmarks
]

# Build the documentation, after updating the bindings.
export extern "cargo component doc" [
    ...cargo-component-cargo-flags
    --no-deps  # Don't document the dependencies
    --document-private-items  # Document private items too
    --open  # Open the documentation in a browser
    --help(-h)  # Print help
]

# Run Clippy, after updating the bindings.
export extern "cargo component clippy" [
    ...cargo-component-cargo-flags
    --no-deps  # Only lint the given packages
    --fix  # Apply the suggestions
    --allow-dirty  # Fix even with uncommitted changes
    --allow-staged  # Fix even with staged changes
    --help(-h)  # Print help
    --
    ...clippy_args: string  # Lint flags for clippy-driver
]

# Print the workspace's metadata as JSON, after updating the bindings.
export extern "cargo component metadata" [
    --features(-F)*: list<string@cargo-component-features>  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the default feature
    --filter-platform*: cargo-component-target  # Only dependencies of this target triple
    --format-version: string@[1]  # Format version
    --manifest-path: path  # Path to Cargo.toml
    --no-deps  # Only the workspace members
    --frozen  # Require Cargo.lock and the cache to be up to date
    --locked  # Require Cargo.lock to be up to date
    --offline  # Run without network access
    --quiet(-q)  # Don't print cargo's log
    --verbose(-v)*  # Say more
    --color: string@$CARGO_COMPONENT_COLORS  # When to colour the output
    --help(-h)  # Print help
]

# Build a command component and run it with Wasmtime.
export extern "cargo component run(r)" [
    ...cargo-component-cargo-flags
    --help(-h)  # Print help
    --
    ...args: string  # Arguments of the component
]

# Build an HTTP proxy component and serve it with `wasmtime serve`.
export extern "cargo component serve" [
    ...cargo-component-cargo-flags
    --help(-h)  # Print help
    --
    ...args: string  # Arguments of `wasmtime serve`
]
