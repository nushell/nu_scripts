# Completions for cargo-near (`cargo near`), which builds and deploys NEAR smart contracts, written
# in the completion language.
#
# Features, profiles and reproducible-build variants come from the contract's Cargo.toml, account
# ids from the names of the files in ~/.near-credentials.

const CARGO_NEAR_COLORS = {
    auto: "Colour on a terminal (default)"
    always: "Always colour"
    never: "Never colour"
}

# The features of the contract, from its Cargo.toml.
@refresh --watch [Cargo.toml]
def cargo-near-features [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let file = if ($manifest_path | is-not-empty) { $manifest_path } else { "Cargo.toml" }
    if not ($file | path exists) { return [] }
    try {
        open $file | get -o features | default {} | transpose value enables | each {|f|
            let deps = $f.enables | default []
            {value: $f.value, description: (if ($deps | is-empty) { "Contract feature" } else { $"enables ($deps | str join ', ')" })}
        }
    } catch { [] }
}

# Cargo profiles: release, dev and those of Cargo.toml.
@refresh --watch [Cargo.toml]
def cargo-near-profiles [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let builtins = [
        {value: release, description: "Release profile (default)"}
        {value: dev, description: "Development profile"}
    ]
    let file = if ($manifest_path | is-not-empty) { $manifest_path } else { "Cargo.toml" }
    if not ($file | path exists) { return $builtins }
    let custom = try {
        open $file | get -o profile | default {} | columns | each {|p|
            {value: $p, description: "Profile of Cargo.toml"}
        }
    } catch { [] }
    ($builtins ++ $custom) | uniq-by value
}

# The reproducible-build variants of Cargo.toml (`[package.metadata.near.reproducible_build.variant.NAME]`).
@refresh --watch [Cargo.toml]
def cargo-near-variants [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let file = if ($manifest_path | is-not-empty) { $manifest_path } else { "Cargo.toml" }
    if not ($file | path exists) { return [] }
    try {
        open $file | get -o package.metadata.near.reproducible_build.variant | default {} | transpose value cfg | each {|v|
            let image = $v.cfg.image? | default "Variant"
            {value: $v.value, description: $image}
        }
    } catch { [] }
}

# The account ids with saved credentials, from the file names under ~/.near-credentials.
@refresh --watch [~/.near-credentials]
def cargo-near-accounts []: nothing -> table<value: string, description: string> {
    let creds = $nu.home-dir | path join ".near-credentials"
    if not ($creds | path exists) { return [] }
    try {
        glob ($creds | path join "*/*.json") | each {|f|
            let net = $f | path dirname | path basename
            let acct = $f | path parse | get stem
            {value: $acct, description: $"Credentials on ($net)"}
        } | uniq-by value
    } catch { [] }
}

# The installed rustup toolchains.
@refresh 1min
def cargo-near-toolchains []: nothing -> table<value: string, description: string> {
    let out = try { ^rustup toolchain list | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it != ""
    | parse --regex '^(?<value>\S+)(?:\s+\((?<description>[^)]*)\))?'
    | update description {|r| $r.description? | default "Toolchain" }
}

# `KEY=VALUE`
type cargo-near-env = [key: string@env "=" value: text]

# Options of a local build
type cargo-near-non-repro-flags = (
    --locked  # Pass --locked to cargo
    --no-release  # Build with the dev profile
    --profile: string@cargo-near-profiles  # Build with this profile
    --no-abi  # Don't generate the ABI
    --no-embed-abi  # Write the ABI to a file without embedding it in the Wasm
    --no-doc  # Leave the doc comments out of the ABI
    --no-wasmopt  # Don't run wasm-opt
    --out-dir: directory  # Copy the Wasm and the ABI to this directory
    --manifest-path: path  # The contract's Cargo.toml
    --features: list<string@cargo-near-features>  # Enable these features
    --abi-features: list<string@cargo-near-features>  # Enable these features for the ABI only
    --no-default-features  # Disable the default features
    --color: string@$CARGO_NEAR_COLORS  # When to use colours
    --env*: cargo-near-env  # Set an environment variable for the build
    --override-toolchain: string@cargo-near-toolchains  # Build with this toolchain
    --skip-rust-version-check  # Don't check rustc's version
)

# Options of a reproducible build in Docker
type cargo-near-repro-flags = (
    --no-locked  # Don't pass --locked to cargo (not reproducible)
    --profile: string@cargo-near-profiles  # Build with this profile
    --out-dir: directory  # Copy the Wasm to this directory
    --manifest-path: path  # The contract's Cargo.toml
    --color: string@$CARGO_NEAR_COLORS  # When to use colours
    --variant: string@cargo-near-variants  # Build this variant of Cargo.toml
)

# --- cargo near -----------------------------------------------------------------------------------

# Build and deploy NEAR smart contracts.
@global [--teach-me]
export extern "cargo near" [
    --teach-me  # Explain every step taken
]

export extern "cargo near" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Create a contract project.
export extern "cargo near new" [
    dir?: path  # The directory to create
    --help(-h)  # Print help
]

# Build a contract.
export extern "cargo near build" [
    ...cargo-near-non-repro-flags
    --help(-h)  # Print help
]

# Build a contract with the local toolchain.
@at-most-one [--no-release --profile]
@at-most-one [--no-abi --no-embed-abi]
export extern "cargo near build non-reproducible-wasm" [
    ...cargo-near-non-repro-flags
    --help(-h)  # Print help
]

# Build a contract reproducibly, in Docker.
export extern "cargo near build reproducible-wasm" [
    ...cargo-near-repro-flags
    --help(-h)  # Print help
]

# Generate the ABI of a contract, without building it.
export extern "cargo near abi" [
    --locked  # Pass --locked to cargo
    --no-doc  # Leave the doc comments out of the ABI
    --compact-abi  # Write compact JSON
    --out-dir: directory  # Copy the ABI to this directory
    --manifest-path: path  # The contract's Cargo.toml
    --features: list<string@cargo-near-features>  # Enable these features
    --color: string@$CARGO_NEAR_COLORS  # When to use colours
    --help(-h)  # Print help
]

# Check or lint a contract.
@at-most-one [--no-release --profile]
export extern "cargo near check" [
    --clippy  # Run cargo clippy instead of cargo check
    --locked  # Pass --locked to cargo
    --no-release  # Check with the dev profile
    --profile: string@cargo-near-profiles  # Check with this profile
    --manifest-path: path  # The contract's Cargo.toml
    --features: list<string@cargo-near-features>  # Enable these features
    --no-default-features  # Disable the default features
    --color: string@$CARGO_NEAR_COLORS  # When to use colours
    --env*: cargo-near-env  # Set an environment variable for the check
    --override-toolchain: string@cargo-near-toolchains  # Check with this toolchain
    --help(-h)  # Print help
]

# --- cargo near create-dev-account ----------------------------------------------------------------

# Create a testnet account, funded by the faucet.
export extern "cargo near create-dev-account" [
    --help(-h)  # Print help
]

# Create a testnet account with a random name.
export extern "cargo near create-dev-account use-random-account-id" [
    access_key_mode?: string@[autogenerate-new-keypair use-manually-provided-seed-phrase use-manually-provided-public-key use-ledger]  # How to get the account's key
    ...rest: string  # The key's and network's arguments
    --help(-h)  # Print help
]

# Create a testnet account with this name.
export extern "cargo near create-dev-account use-specific-account-id" [
    account?: string  # The account id, ending in .testnet
    access_key_mode?: string@[autogenerate-new-keypair use-manually-provided-seed-phrase use-manually-provided-public-key use-ledger]  # How to get the account's key
    ...rest: string  # The key's and network's arguments
    --help(-h)  # Print help
]

# --- cargo near deploy & self-update --------------------------------------------------------------

# Build a contract and deploy it to an account.
export extern "cargo near deploy" [
    --help(-h)  # Print help
]

# Build a contract with the local toolchain and deploy it.
@at-most-one [--no-release --profile]
export extern "cargo near deploy build-non-reproducible-wasm" [
    account?: string@cargo-near-accounts  # The account to deploy to
    init_mode?: string@[with-init-call without-init-call]  # Whether to call an init function
    ...rest: string  # The init call's and network's arguments
    ...cargo-near-non-repro-flags
    --help(-h)  # Print help
]

# Build a contract reproducibly, in Docker, and deploy it.
export extern "cargo near deploy build-reproducible-wasm" [
    account?: string@cargo-near-accounts  # The account to deploy to
    init_mode?: string@[with-init-call without-init-call]  # Whether to call an init function
    ...rest: string  # The init call's and network's arguments
    ...cargo-near-repro-flags
    --skip-git-remote-check  # Don't check that the commit is pushed
    --help(-h)  # Print help
]

# Update cargo-near to its latest release.
export extern "cargo near self-update" [
    --help(-h)  # Print help
]
