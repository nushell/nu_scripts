# Completions for cargo-leptos, the build tool for Leptos full-stack apps, in the completion language.
# Load with `use cargo-leptos-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_LEPTOS_LOGS = {
    wasm: "WASM build logs (wasm, wasm-opt, walrus)"
    server: "Internal reload and CSR server logs (hyper, axum)"
}

const CARGO_LEPTOS_SIGNALS = {
    SIGINT: "Send SIGINT on graceful shutdown (default)"
    SIGTERM: "Send SIGTERM on graceful shutdown"
}

const CARGO_LEPTOS_SHELLS = {
    bash: "Bash"
    elvish: "Elvish"
    fish: "fish"
    powershell: "PowerShell"
    zsh: "Zsh"
}

const CARGO_LEPTOS_TEMPLATES = {
    "leptos-rs/start-axum": "Full-stack Leptos starter with Axum"
    "leptos-rs/start-axum-workspace": "Workspace Leptos starter with Axum"
    "leptos-rs/start-actix": "Full-stack Leptos starter with Actix Web"
    "leptos-rs/start-csr": "Client-side rendered Leptos starter"
    "leptos-rs/start-trunk": "Client-side Leptos starter built with Trunk"
    "leptos-rs/start-aws": "Leptos starter for AWS Lambda"
    "leptos-rs/start-spin": "Leptos starter for Fermyon Spin"
    "leptos-rs/start-wasi": "Leptos starter for WASI"
}

# The Cargo.toml files of `--manifest-path`, or those above the working directory.
def cargo-leptos-manifests [manifest_path?: string]: nothing -> list<string> {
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
    $found
}

# The Leptos projects of `[[workspace.metadata.leptos]]` and `[package.metadata.leptos]`.
@refresh --watch [Cargo.toml]
def cargo-leptos-projects [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let manifests = cargo-leptos-manifests $manifest_path
    if ($manifests | is-empty) { return [] }
    let parsed = $manifests | each {|m| try { {path: $m, data: (open $m)} } catch { null } } | compact
    let ws_rows = $parsed | each {|m|
        let entries = $m.data | get -o workspace.metadata.leptos | default []
        let list_entries = if ((($entries | describe) | str starts-with "list") or (($entries | describe) | str starts-with "table")) { $entries } else { [] }
        $list_entries | each {|p|
            let name = $p.name? | default ""
            if ($name | is-empty) { null } else {
                let pair = [($p."bin-package"? | default "") ($p."lib-package"? | default "")] | where $it != "" | str join " + "
                let addr = $p."site-addr"? | default ""
                let desc = ([$pair $addr] | where $it != "" | str join " · ")
                {value: $name, description: (if ($desc | is-empty) { "workspace.metadata.leptos project" } else { $desc })}
            }
        } | compact
    } | flatten
    let member_manifests = $parsed | each {|m|
        let root_dir = $m.path | path dirname
        let globs = $m.data | get -o workspace.members | default []
        $globs | each {|g|
            try { glob ($root_dir | path join $g "Cargo.toml") } catch { [] }
        } | flatten
    } | flatten
    let all_pkg_files = (($manifests ++ $member_manifests) | uniq)
    let pkg_rows = $all_pkg_files | each {|f|
        try {
            let d = open $f
            let meta = $d | get -o package.metadata.leptos
            let name = $d | get -o package.name | default ""
            if ($meta != null) and ($name | is-not-empty) {
                let addr = $meta."site-addr"? | default ""
                {value: $name, description: (if ($addr | is-empty) { "package.metadata.leptos project" } else { $"package.metadata.leptos · ($addr)" })}
            } else { null }
        } catch { null }
    } | compact
    ($ws_rows ++ $pkg_rows) | uniq-by value
}

# The features of the workspace's Cargo.toml files.
@refresh --watch [Cargo.toml]
def cargo-leptos-features [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let manifests = cargo-leptos-manifests $manifest_path
    if ($manifests | is-empty) { return [] }
    let member_manifests = $manifests | each {|m|
        let root_dir = $m | path dirname
        let globs = try { open $m | get -o workspace.members | default [] } catch { [] }
        $globs | each {|g| try { glob ($root_dir | path join $g "Cargo.toml") } catch { [] } } | flatten
    } | flatten
    (($manifests ++ $member_manifests) | uniq) | each {|f|
        try {
            let d = open $f
            let pkg = $d | get -o package.name | default ($f | path dirname | path basename)
            $d | get -o features | default {} | transpose value enables | each {|feat|
                let deps = $feat.enables | default []
                let summary = if ($deps | is-empty) { $pkg } else { $"($pkg) · enables ($deps | str join ', ')" }
                {value: $feat.value, description: $summary}
            }
        } catch { [] }
    } | flatten | uniq-by value
}

# Options of build, serve, watch, test and end-to-end
type cargo-leptos-build-flags = (
    --release(-r)  # Build with optimizations
    --precompress(-P)  # Compress static assets with gzip and brotli (release only)
    --hot-reload  # Turn on partial hot-reloading (requires Rust nightly)
    --project(-p): string@cargo-leptos-projects  # Project of the workspace metadata to build
    --features*: list<string@cargo-leptos-features>  # Features to use when compiling all targets
    --lib-features*: list<string@cargo-leptos-features>  # Features to use when compiling the lib target
    --lib-cargo-args*: string  # Extra cargo flags when compiling the lib target
    --bin-features*: list<string@cargo-leptos-features>  # Features to use when compiling the bin target
    --bin-cargo-args*: string  # Extra cargo flags when compiling the bin target
    --cargo-locked  # Pass --locked to cargo
    --cargo-offline  # Pass --offline to cargo
    --cargo-frozen  # Pass --frozen to cargo
    --wasm-debug  # Include source maps and DWARF debug info in Wasm output
    -v*  # Increase logging verbosity (-v: verbose, -vv: very verbose)
    --clear(-c)  # Clear the terminal before rebuilding
    --js-minify: bool  # Minify JavaScript assets with SWC in release builds (default: true)
    --split  # Split WASM binary based on #[lazy] macros
    (
        --frontend-only  # Only build or test the frontend
        | --server-only  # Only build or test the server
    )?
    --graceful-shutdown: bool  # Gracefully terminate the server process on exit or reload
    --graceful-shutdown-timeout-secs: int  # Seconds to wait for graceful shutdown before SIGKILL
    --graceful-shutdown-unix-signal: string@$CARGO_LEPTOS_SIGNALS  # Unix signal for graceful shutdown
)

# --- cargo leptos ---------------------------------------------------------------------------------

# Build and serve Leptos applications.
export extern "cargo leptos" [
    --manifest-path: path  # Path to Cargo.toml
    --log*: string@$CARGO_LEPTOS_LOGS  # Output logs from dependencies (repeatable)
]

# Print help or the version.
export extern "cargo leptos" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Build the server (feature ssr) and the client (wasm with feature hydrate).
export extern "cargo leptos build" [
    ...cargo-leptos-build-flags
    --help(-h)  # Print help
]

# Serve the built site and server binary (defaults to hydrate mode).
export extern "cargo leptos serve" [
    ...cargo-leptos-build-flags
    --help(-h)  # Print help
    --
    ...bin_args: string  # Trailing arguments passed to the server binary
]

# Serve and automatically reload when files change.
export extern "cargo leptos watch" [
    ...cargo-leptos-build-flags
    --help(-h)  # Print help
    --
    ...bin_args: string  # Trailing arguments passed to the server binary
]

# Start the server and run end-to-end tests.
export extern "cargo leptos end-to-end" [
    ...cargo-leptos-build-flags
    --help(-h)  # Print help
]

# Run cargo tests for app, client, and server.
export extern "cargo leptos test" [
    ...cargo-leptos-build-flags
    --no-run  # Compile tests without running them
    --help(-h)  # Print help
]

# Print the help of `cargo leptos new`.
export extern "cargo leptos new" [
    --help(-h)  # Print help
]

# Create a Leptos project from a template, with cargo-generate.
@requires [--branch --tag] [--git]
export extern "cargo leptos new" [
    (
        --git(-g): string@$CARGO_LEPTOS_TEMPLATES | string  # Template repository, or a Leptos starter
        | --path(-p): directory  # Template directory
    )
    (
        --branch(-b): string  # Branch of the template repository
        | --tag(-t): string  # Tag of the template repository
    )?
    --name(-n): string  # Name of the project and its directory
    --force(-f)  # Don't convert the name to kebab-case
    --verbose(-v)  # Enable more verbose output
    --init  # Generate into the working directory
]

# Print the completion script of a shell.
export extern "cargo leptos completions" [
    shell: string@$CARGO_LEPTOS_SHELLS  # Shell to generate completions for
    --help(-h)  # Print help
]
