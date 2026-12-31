# Completions for cargo-contract (`cargo contract`), the tool of ink! smart contracts, written in
# the completion language.
#
# Constructors and messages come from the metadata of a built contract (target/ink).

const CARGO_CONTRACT_ARTIFACTS = {
    all: "The code, the metadata and the .contract bundle (default)"
    "code-only": "The code only"
    "check-only": "Nothing: only check that it compiles"
}

const CARGO_CONTRACT_OPT_PASSES = {
    "0": "No optimization"
    "1": "One quick pass"
    "2": "Two passes"
    "3": "Three passes"
    "4": "Four passes, flattening the IR"
    s: "Optimize for size"
    z: "Optimize harder for size (default)"
}

const CARGO_CONTRACT_TARGETS = {
    wasm: "WebAssembly (default)"
    riscv: "RISC-V for PolkaVM (experimental)"
}

const CARGO_CONTRACT_CHAINS = {
    "aleph-zero": "Aleph Zero"
    astar: "Astar"
    shiden: "Shiden"
    krest: "Krest (peaq)"
}

const CARGO_CONTRACT_CHAIN_CONFIGS = {
    Polkadot: "Polkadot (default)"
    Substrate: "A Substrate node"
}

const CARGO_CONTRACT_SCHEMA_METADATA = {
    outer: "The whole metadata (default)"
    inner: "The ink! part: constructors and messages"
}

const CARGO_CONTRACT_UNSTABLE = {
    "original-manifest": "Build with the Cargo.toml as it is"
}

const CARGO_CONTRACT_DEV_SURIS = {
    "//Alice": "Development account"
    "//Bob": "Development account"
    "//Charlie": "Development account"
    "//Dave": "Development account"
    "//Eve": "Development account"
    "//Ferdie": "Development account"
}

# The features of the contract, from its Cargo.toml.
@refresh --watch [Cargo.toml]
def cargo-contract-features [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let file = if ($manifest_path | is-not-empty) { $manifest_path } else { "Cargo.toml" }
    if not ($file | path exists) { return [] }
    try {
        open $file | get -o features | default {} | transpose value enables | each {|f|
            let deps = $f.enables | default []
            {value: $f.value, description: (if ($deps | is-empty) { "Feature" } else { $"enables ($deps | str join ', ')" })}
        }
    } catch { [] }
}

# The constructors and messages of the built contract (target/ink), or `new` and `default`.
@refresh --watch [target/ink]
def cargo-contract-messages []: nothing -> table<name: string, kind: string, description: string> {
    let files = try { glob "target/ink/*.{contract,json}" } catch { [] }
    if ($files | is-empty) {
        return [
            {name: new, kind: constructor, description: "The usual constructor"}
            {name: default, kind: constructor, description: "The default constructor"}
        ]
    }
    $files | each {|f|
        try {
            let meta = open --raw $f | from json
            let ctors = ($meta | get -o spec.constructors | default []) | each {|c|
                {name: ($c.label? | default ""), kind: constructor, description: (($c.docs? | default [] | str join " ") | default "Constructor")}
            }
            let msgs = ($meta | get -o spec.messages | default []) | each {|m|
                {name: ($m.label? | default ""), kind: message, description: (($m.docs? | default [] | str join " ") | default "Message")}
            }
            ($ctors ++ $msgs) | where name != ""
        } catch { [] }
    } | flatten | uniq-by name
}

# Verbosity
type cargo-contract-verbosity-flags = (
    (
        --quiet  # Print nothing
        | --verbose  # Print more
    )?
)

# The node to talk to
type cargo-contract-chain-flags = (
    --url: string  # The node's WebSocket URL (default: ws://localhost:9944)
    --config: string@$CARGO_CONTRACT_CHAIN_CONFIGS  # The chain's configuration
    --chain: string@$CARGO_CONTRACT_CHAINS  # A known chain, instead of --url and --config
)

# Options of submitting a transaction
type cargo-contract-extrinsic-flags = (
    --manifest-path: path  # The contract's Cargo.toml
    --suri(-s): string@$CARGO_CONTRACT_DEV_SURIS | string  # The secret key URI to sign with
    ...cargo-contract-verbosity-flags
    --execute(-x)  # Submit it, instead of a dry run
    --storage-deposit-limit: string  # The most to pay for the storage deposit
    --skip-dry-run  # Submit without a dry run first
    --skip-confirm(-y)  # Don't ask for confirmation
    ...cargo-contract-chain-flags
)

# --- cargo contract -------------------------------------------------------------------------------

# Build, deploy and call ink! smart contracts.
export extern "cargo contract" []

# Print help or the version.
export extern "cargo contract" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Create a contract project.
export extern "cargo contract new" [
    name: string  # The contract's name
    --target-dir(-t): directory  # Create it in this directory
    --help(-h)  # Print help
]

# Build the contract, its metadata and its bundle.
@at-most-one [--output-json --verbose]
@requires [--image] [--verifiable]
export extern "cargo contract build" [
    --manifest-path: path  # The contract's Cargo.toml
    --release  # Build for production, without debug assertions
    --offline  # Don't access the network
    --lint  # Run the ink! lints too
    --generate: string@$CARGO_CONTRACT_ARTIFACTS  # What to produce
    --features*: list<string@cargo-contract-features>  # Enable these features
    ...cargo-contract-verbosity-flags
    --unstable-options(-Z)*: string@$CARGO_CONTRACT_UNSTABLE  # An unstable option
    --optimization-passes: string@$CARGO_CONTRACT_OPT_PASSES  # How wasm-opt optimizes
    --keep-debug-symbols  # Keep the debug symbols
    --output-json  # Print the result as JSON
    --skip-wasm-validation  # Don't validate the Wasm imports
    --target: string@$CARGO_CONTRACT_TARGETS  # What to compile to
    --max-memory-pages: int  # The most 64 KiB memory pages the contract may use
    --verifiable  # Build in a deterministic Docker container
    --image: string  # The Docker image of a --verifiable build
    --help(-h)  # Print help
]

# Check that the contract compiles.
export extern "cargo contract check" [
    --manifest-path: path  # The contract's Cargo.toml
    ...cargo-contract-verbosity-flags
    --help(-h)  # Print help
]

# Upload the contract's code, without instantiating it.
@at-most-one [--output-json --verbose]
@at-most-one [--chain --url]
@at-most-one [--chain --config]
export extern "cargo contract upload" [
    file?: path  # The contract: its .wasm, .contract or metadata .json
    ...cargo-contract-extrinsic-flags
    --output-json  # Print the result as JSON
    --help(-h)  # Print help
]

# Instantiate the contract on the chain.
@at-most-one [--output-json --verbose]
@at-most-one [--chain --url]
@at-most-one [--chain --config]
export extern "cargo contract instantiate" [
    file?: path  # The contract: its .wasm, .contract or metadata .json
    ...cargo-contract-extrinsic-flags
    --constructor: string@cargo-contract-messages.name(kind: constructor)  # The constructor to call (default: new)
    --args*: ...string  # The constructor's arguments
    --value: string  # The balance to give the contract (default: 0)
    --gas: int  # The most ref_time to use
    --proof-size: int  # The largest proof size
    --salt: string  # A hex salt for the contract's address
    --output-json  # Print the result as JSON
    --help(-h)  # Print help
]

# Call a message of an instantiated contract.
@at-most-one [--output-json --verbose]
@at-most-one [--chain --url]
@at-most-one [--chain --config]
export extern "cargo contract call" [
    file?: path  # The contract: its .wasm, .contract or metadata .json
    ...cargo-contract-extrinsic-flags
    --contract: string  # The contract's address
    --message(-m): string@cargo-contract-messages.name(kind: message)  # The message to call
    --args*: ...string  # The message's arguments
    --gas: int  # The most ref_time to use
    --proof-size: int  # The largest proof size
    --value: string  # The balance to send with the call (default: 0)
    --output-json  # Print the result as JSON
    --help(-h)  # Print help
]

# Encode a call of a message or constructor as hex.
export extern "cargo contract encode" [
    file?: path  # The contract: its .wasm, .contract or metadata .json
    --manifest-path: path  # The contract's Cargo.toml
    --message(-m): string@cargo-contract-messages.name  # The message or constructor
    --args*: ...string  # Its arguments
    --help(-h)  # Print help
]

# Decode hex data of a message, constructor or event.
export extern "cargo contract decode" [
    --help(-h)  # Print help
]

# Decode the data of a message call.
export extern "cargo contract decode message" [
    --data(-d): string  # The data, as 0x hex
    --help(-h)  # Print help
]

# Decode the data of a constructor call.
export extern "cargo contract decode constructor" [
    --data(-d): string  # The data, as 0x hex
    --help(-h)  # Print help
]

# Decode the data of an event.
export extern "cargo contract decode event" [
    --signature-topic(-s): string  # The event's signature topic, as 0x hex
    --data(-d): string  # The data, as 0x hex
    --help(-h)  # Print help
]

# Remove uploaded code from the chain.
@at-most-one [--output-json --verbose]
@at-most-one [--chain --url]
@at-most-one [--chain --config]
export extern "cargo contract remove" [
    file?: path  # The contract: its .wasm, .contract or metadata .json
    ...cargo-contract-extrinsic-flags
    --code-hash: string  # The code hash to remove, as 0x hex
    --output-json  # Print the result as JSON
    --help(-h)  # Print help
]

# Show what the chain knows of a contract.
@at-most-one [--binary --all]
@at-most-one [--chain --url]
@at-most-one [--chain --config]
export extern "cargo contract info" [
    --contract: string  # The contract's address
    --output-json  # Print the result as JSON
    --binary  # Print the contract's code
    --all  # List all contracts on the node
    ...cargo-contract-chain-flags
    --help(-h)  # Print help
]

# Show the storage of a contract.
@at-most-one [--output-json --raw]
@at-most-one [--chain --url]
@at-most-one [--chain --config]
export extern "cargo contract storage" [
    file?: path  # The contract: its .wasm, .contract or metadata .json
    --contract: string  # The contract's address
    --raw  # Print the keys and values undecoded
    --output-json  # Print the result as JSON
    --manifest-path: path  # The contract's Cargo.toml
    --version(-v)  # Print the version of the contracts pallet
    ...cargo-contract-chain-flags
    --help(-h)  # Print help
]

# Check that the contract builds to the same code as a reference.
@at-most-one [--contract --wasm]
@at-most-one [--output-json --verbose]
export extern "cargo contract verify" [
    --manifest-path: path  # The contract's Cargo.toml
    --contract: path  # The reference .contract bundle
    --wasm: path  # The reference .wasm
    ...cargo-contract-verbosity-flags
    --output-json  # Print the result as JSON
    --help(-h)  # Print help
]

# Print the JSON schema of the metadata.
export extern "cargo contract generate-schema" [
    --metadata: string@$CARGO_CONTRACT_SCHEMA_METADATA  # Which schema to print
    --help(-h)  # Print help
]

# Check a bundle or metadata against a JSON schema.
@at-most-one [--bundle --metadata]
@at-most-one [--output-json --verbose]
export extern "cargo contract verify-schema" [
    --schema: path  # The JSON schema
    --bundle: path  # The .contract bundle to check
    --metadata: path  # The metadata.json to check
    ...cargo-contract-verbosity-flags
    --output-json  # Print the result as JSON
    --help(-h)  # Print help
]

# Make a JSON-RPC call to the node.
@at-most-one [--chain --url]
@at-most-one [--chain --config]
export extern "cargo contract rpc" [
    method: string  # The method, as system_chain
    ...params: string  # Its parameters
    --output-json  # Print the result as JSON
    ...cargo-contract-chain-flags
    --help(-h)  # Print help
]
