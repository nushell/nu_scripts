# Completions for wasm-pack, which builds Rust crates as WebAssembly packages, written in the
# completion language.

const WASM_PACK_TARGETS = {
    bundler: "ES modules for a bundler (default)"
    nodejs: "CommonJS modules for Node.js"
    web: "ES modules a browser loads directly"
    no-modules: "A script that sets a global wasm_bindgen"
    deno: "ES modules for Deno"
}

const WASM_PACK_MODES = {
    normal: "Install wasm-bindgen and wasm-opt when missing (default)"
    no-install: "Use the installed tools only"
    force: "Skip the rustc version check"
}

# The cargo profiles of the crate: dev, release and those of its Cargo.toml.
def wasm-pack-profiles []: nothing -> table<value: string, description: string> {
    let custom = if ('Cargo.toml' | path exists) {
        try { open --raw Cargo.toml | from toml | get -o profile | default {} | columns } catch { [] }
    } else { [] }
    let builtin = [[value description]; [dev 'Development profile'] [release 'Release profile']]
    $builtin ++ ($custom | where $it not-in [dev release] | each {|p| {value: $p, description: 'Profile of Cargo.toml'} })
}

# Print help or the version.
export extern wasm-pack [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Build, test, pack and publish Rust WebAssembly packages.
export extern wasm-pack [
    --verbose(-v)*                           # Log more (repeatable)
    --quiet(-q)                              # Print nothing to stdout
    --log-level: string@[info warn error]    # The most detailed messages to log
]

# Build a package from a crate.
export extern "wasm-pack build(init)" [
    path?: directory                         # The crate's directory (default: .)
    --scope(-s): string                      # The npm scope of the package
    --mode(-m): string@$WASM_PACK_MODES      # Whether to install missing tools
    --no-typescript                          # Don't write TypeScript declarations
    --weak-refs                              # Use JavaScript weak references
    --reference-types                        # Use WebAssembly reference types
    --target(-t): string@$WASM_PACK_TARGETS  # The JavaScript environment to build for
    (
        --dev(--debug)                       # Build with debug info, unoptimized
        | --release                          # Build optimized, without debug info (default)
        | --profiling                        # Build optimized, with debug info
        | --profile: string@wasm-pack-profiles.value  # Build with this cargo profile
    )?
    --out-dir(-d): directory                 # Where to write the package (default: pkg)
    --out-name: string                       # The base name of the output files
    --no-pack(--no-package)                  # Don't write package.json
    --no-opt(--no-optimization)              # Don't run wasm-opt
    --help(-h)                               # Print help
    --
    ...cargo_args: string@(argv-of "cargo build")  # Options for cargo build
]

# Pack a built package into a tarball.
export extern "wasm-pack pack" [
    path?: directory                         # The crate's directory (default: .)
    --pkg-dir(-d): directory                 # The built package's directory (default: pkg)
    --help(-h)                               # Print help
]

# Create a project from a template.
export extern "wasm-pack new" [
    name: string                             # The project's name
    --template: string                       # The cargo-generate template to use
    --mode(-m): string@$WASM_PACK_MODES      # Whether to install missing tools
    --help(-h)                               # Print help
]

# Pack and publish a built package to npm.
export extern "wasm-pack publish" [
    path?: directory                         # The crate's directory (default: .)
    --target(-t): string@$WASM_PACK_TARGETS  # The environment to build for, if it isn't built
    --access(-a): string@[public restricted] # Who may install the package
    --tag: string                            # The dist-tag to publish under
    --pkg-dir(-d): directory                 # The built package's directory (default: pkg)
    --help(-h)                               # Print help
]

# Log in to an npm registry.
export extern "wasm-pack login(adduser add-user)" [
    --registry(-r): string                   # The registry's URL
    --scope(-s): string                      # The scope to use the registry for
    --auth-type(-t): string@[legacy sso saml oauth]  # How to log in
    --help(-h)                               # Print help
]

# Run the tests in Node.js or a browser.
export extern "wasm-pack test" [
    path?: directory                         # The crate's directory (default: .)
    --node                                   # Run them in Node.js
    --firefox                                # Run them in Firefox
    --geckodriver: path                      # The geckodriver to use
    --chrome                                 # Run them in Chrome
    --chromedriver: path                     # The chromedriver to use
    --safari                                 # Run them in Safari
    --safaridriver: path                     # The safaridriver to use
    --headless                               # Run the browser without a window
    --mode(-m): string@$WASM_PACK_MODES      # Whether to install missing tools
    --release(-r)                            # Build the tests optimized
    --help(-h)                               # Print help
    --
    ...cargo_args: string@(argv-of "cargo test")  # Options for cargo test
]
