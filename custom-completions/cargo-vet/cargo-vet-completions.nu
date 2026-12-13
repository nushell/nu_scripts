# Completions for cargo-vet, which records audits of third-party crates (`cargo vet`), in the
# completion language.

const CARGO_VET_VERBOSE_LEVELS = {
    off: "No logging"
    error: "Errors only"
    warn: "Warnings and errors (default)"
    info: "Informational messages too"
    debug: "Debug messages too"
    trace: "Everything"
}

const CARGO_VET_OUTPUT_FORMATS = {
    human: "Human-readable (default)"
    json: "JSON"
}

const CARGO_VET_GRAPH_DEPTHS = {
    roots: "Only the roots of the build graph"
    workspace: "The workspace members"
    first-party: "The first-party crates (default)"
    first-party-and-directs: "First-party crates and their direct dependencies"
    full: "The whole graph"
}

const CARGO_VET_WELL_KNOWN_PEERS = [
    mozilla
    google
    bytecode-alliance
    embark-studios
    fermyon
    isrg
    zcash
]

# The supply-chain store: `--store-path`, or the nearest `supply-chain` directory.
def cargo-vet-store-dir [store_path?: string]: nothing -> string {
    if ($store_path | is-not-empty) { return ($store_path | path expand) }
    mut at = $env.PWD
    loop {
        let candidate = $at | path join supply-chain
        if ($candidate | path exists) { return $candidate }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    $env.PWD | path join supply-chain
}

# The packages and versions of Cargo.lock and of the exemptions in `supply-chain/config.toml`.
@refresh --watch [Cargo.lock supply-chain/config.toml]
def cargo-vet-packages [
    --manifest-path: string  # Path to Cargo.toml
    --store-path: string  # Path to supply-chain directory
]: nothing -> table<package: string, version: string, description: string> {
    mut at = if ($manifest_path | is-not-empty) { $manifest_path | path expand | path dirname } else { $env.PWD }
    mut lock = ''
    loop {
        let candidate = $at | path join Cargo.lock
        if ($candidate | path exists) { $lock = $candidate; break }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    let from_lock = if ($lock | is-not-empty) {
        try {
            open --raw $lock | from toml | get -o package | default []
            | each {|p|
                let src = if ($p.source? | is-empty) { 'workspace' } else if ($p.source | str starts-with 'git+') { 'git' } else { 'crates.io' }
                {package: $p.name, version: $p.version, description: $"v($p.version) · ($src)"}
            }
        } catch { [] }
    } else {
        []
    }
    let cfg_path = (cargo-vet-store-dir $store_path) | path join config.toml
    let from_cfg = if ($cfg_path | path exists) {
        try {
            open --raw $cfg_path | from toml | get -o exemptions | default {} | transpose pkg entries
            | each {|row|
                ($row.entries | default []) | each {|e|
                    let ver = $e.version? | default ''
                    if ($ver | is-not-empty) {
                        [{package: $row.pkg, version: $ver, description: $"v($ver) · exempted in config.toml"}]
                    } else {
                        []
                    }
                } | flatten
            } | flatten
        } catch { [] }
    } else {
        []
    }
    ($from_lock ++ $from_cfg) | uniq
}

# The versions of `package` in Cargo.lock, `config.toml` and `audits.toml`.
@refresh --watch [Cargo.lock supply-chain/config.toml supply-chain/audits.toml]
def cargo-vet-versions [
    package?: string  # Package name on the line
    --manifest-path: string  # Path to Cargo.toml
    --store-path: string  # Path to supply-chain directory
]: nothing -> table<value: string, description: string> {
    let lock_rows = cargo-vet-packages --manifest-path ($manifest_path | default '') --store-path ($store_path | default '')
        | where {|r| ($package | is-empty) or $r.package == $package }
        | each {|r| {value: $r.version, description: $"($r.package) ($r.description)"} }
    let audits_path = (cargo-vet-store-dir $store_path) | path join audits.toml
    let audit_rows = if ($audits_path | path exists) {
        try {
            open --raw $audits_path | from toml | get -o audits | default {} | transpose pkg entries
            | where {|r| ($package | is-empty) or $r.pkg == $package }
            | each {|r|
                ($r.entries | default []) | each {|e|
                    let direct = if ($e.version? | is-not-empty) { [{value: $e.version, description: $"($r.pkg) audited"}] } else { [] }
                    let delta = if ($e.delta? | is-not-empty) {
                        ($e.delta | split row '->' | each {|v| {value: ($v | str trim), description: $"($r.pkg) delta audit"} })
                    } else {
                        []
                    }
                    $direct ++ $delta
                } | flatten
            } | flatten
        } catch { [] }
    } else {
        []
    }
    ($lock_rows ++ $audit_rows) | uniq-by value
}

# The built-in criteria and those `supply-chain/audits.toml` defines.
@refresh --watch [supply-chain/audits.toml supply-chain/config.toml]
def cargo-vet-criteria [
    --store-path: string  # Path to supply-chain directory
]: nothing -> table<value: string, description: string> {
    let builtin = [
        {value: safe-to-deploy, description: "Safe to deploy, with untrusted input"}
        {value: safe-to-run, description: "Safe to run locally, in builds and tests"}
    ]
    let store = cargo-vet-store-dir $store_path
    let audits_path = $store | path join audits.toml
    let from_audits = if ($audits_path | path exists) {
        try {
            open --raw $audits_path | from toml | get -o criteria | default {} | transpose name info
            | each {|c| {value: $c.name, description: ($c.info.description? | default "custom criteria" | lines | first)} }
        } catch { [] }
    } else {
        []
    }
    ($builtin ++ $from_audits) | uniq-by value
}

# The imports of `supply-chain/config.toml` and the peers of the cargo-vet registry.
@refresh --watch [supply-chain/config.toml]
def cargo-vet-imports [
    --store-path: string  # Path to supply-chain directory
]: nothing -> table<value: string, description: string> {
    let cfg_path = (cargo-vet-store-dir $store_path) | path join config.toml
    let configured = if ($cfg_path | path exists) {
        try {
            open --raw $cfg_path | from toml | get -o imports | default {} | transpose name info
            | each {|i|
                let url = $i.info.url? | default 'configured peer'
                let desc = if ($url | describe) == 'string' { $url } else { $url | str join ', ' }
                {value: $i.name, description: $desc}
            }
        } catch { [] }
    } else {
        []
    }
    let known = $CARGO_VET_WELL_KNOWN_PEERS | each {|p| {value: $p, description: "registry peer"} }
    ($configured ++ $known) | uniq-by value
}

# How `cargo vet inspect --mode` shows the source.
type cargo-vet-inspect-mode = [
    "local"
    | "diff.rs"
    | "crates.io"
    | "custom_url=" url: string
]

# How `cargo vet diff --mode` shows the diff.
type cargo-vet-diff-mode = [
    "local"
    | "diff.rs"
    | "custom_url=" url: string
]

# A filter of the build graph, `include(QUERY)` or `exclude(QUERY)`.
type cargo-vet-graph-filter = [("include(" | "exclude(") query: cargo-vet-graph-query ")"]

# A query of `--filter-graph`.
type cargo-vet-graph-query = [
    ("any(" | "all(") first: cargo-vet-graph-query ("," rest: cargo-vet-graph-query)* ")"
    | "not(" inner: cargo-vet-graph-query ")"
    | "name(" crate: string@cargo-vet-packages.package ")"
    | "version(" ver: string@cargo-vet-versions.value ")"
    | ("is_root(" | "is_workspace_member(" | "is_third_party(" | "is_dev_only(") flag: bool ")"
]

# Check that every dependency is audited; the options also follow the subcommands.
@global
@requires [--frozen] [--locked]
export extern "cargo vet" [
    --manifest-path: path  # Path to Cargo.toml
    --store-path: directory  # Path to the supply-chain store
    --no-all-features  # Don't pass --all-features to cargo metadata
    --no-default-features  # Don't activate the `default` feature
    --features*: string  # Features to activate (space-separated)
    --locked  # Don't fetch imported audits
    --frozen  # Don't access the network at all (needs --locked)
    --no-minimize-exemptions  # Don't remove unused exemptions
    --no-registry-suggestions  # Don't suggest imports from the registry
    --verbose: string@$CARGO_VET_VERBOSE_LEVELS  # How much to log
    --output-file: path  # Write the output to this file
    --log-file: path  # Write the log to this file
    --output-format: string@$CARGO_VET_OUTPUT_FORMATS  # Output format
    --cache-dir: directory  # Directory of the global cache
    --filter-graph*: cargo-vet-graph-filter  # Filter the build graph
    --cargo-arg*: string  # Pass this argument to cargo
    --version(-V)  # Print the version
    --help(-h)  # Print help
]

# Check that every dependency is audited (the default).
export extern "cargo vet check" []

# Suggest the audits that would make the check pass.
export extern "cargo vet suggest" []

# Set up cargo-vet for the project.
export extern "cargo vet init" []

# Show the source of a crate version.
export extern "cargo vet inspect" [
    package: string@cargo-vet-packages.package  # Crate to inspect
    version: string@cargo-vet-packages.version  # Version to inspect
    --mode: cargo-vet-inspect-mode  # How to show the source
]

# Show the changes between two versions of a crate.
export extern "cargo vet diff" [
    package: string@cargo-vet-packages.package  # Crate to diff
    from: string@cargo-vet-versions.value  # Version to diff from
    to: string@cargo-vet-versions.value  # Version to diff to
    --mode: cargo-vet-diff-mode  # How to show the diff
]

# Record an audit of a crate version, or of the changes between two.
export extern "cargo vet certify" [
    package?: string@cargo-vet-packages.package  # Crate audited (default: the last inspected)
    version?: string@cargo-vet-versions.value  # Version audited, or the one a delta starts from
    to?: string@cargo-vet-versions.value  # Version a delta audit ends at
    --criteria*: string@cargo-vet-criteria.value  # Criteria the audit certifies
    --who*: string  # Auditor (`Name <email>`)
    --notes: string  # Notes on the audit
    --accept-all  # Accept the criteria without asking
    --force  # Certify even if the crate isn't in the graph
    --no-collapse  # Don't collapse adjacent git deltas
]

# Record a wildcard audit trusting every version a publisher released.
export extern "cargo vet certify" [
    package: string@cargo-vet-packages.package  # Crate audited
    (--wildcard: string)  # Crates.io user or trusted publisher (`github:org/repo`)
    --criteria*: string@cargo-vet-criteria.value  # Criteria the audit certifies
    --who*: string  # Auditor (`Name <email>`)
    --notes: string  # Notes on the audit
    --start-date: string  # First day of the audit (`YYYY-MM-DD`)
    --end-date: string  # Last day of the audit (`YYYY-MM-DD`, at most a year away)
    --accept-all  # Accept the criteria without asking
    --force  # Certify even if the crate isn't in the graph
]

# Import the audits of a peer.
export extern "cargo vet import" [
    name: string@cargo-vet-imports.value  # Peer of the registry, or a name for the URLs
    ...url: string  # URLs of the `audits.toml` to import
]

# Trust the versions of a crate that a publisher released.
export extern "cargo vet trust" [
    package: string@cargo-vet-packages.package  # Crate to trust
    publisher?: string  # Crates.io user or trusted publisher (`github:org/repo`)
    --criteria*: string@cargo-vet-criteria.value  # Criteria to grant
    --start-date: string  # First day of the trust (`YYYY-MM-DD`)
    --end-date: string  # Last day of the trust (`YYYY-MM-DD`, at most a year away)
    --notes: string  # Notes on the trust
]

# Trust every exempted or failing crate a publisher released.
export extern "cargo vet trust" [
    (--all: string)  # Crates.io user or trusted publisher to trust
    --allow-multiple-publishers  # Also crates others published too
    --criteria*: string@cargo-vet-criteria.value  # Criteria to grant
    --start-date: string  # First day of the trust (`YYYY-MM-DD`)
    --end-date: string  # Last day of the trust (`YYYY-MM-DD`, at most a year away)
    --notes: string  # Notes on the trust
]

# Regenerate the parts of the store that are generated.
export extern "cargo vet regenerate" []

# Regenerate the exemptions, so the check passes.
export extern "cargo vet regenerate exemptions" []

# Regenerate the imports, fetching new audits.
export extern "cargo vet regenerate imports" []

# Regenerate the `audit-as-crates-io` entries.
export extern "cargo vet regenerate audit-as-crates-io" []

# Regenerate the unpublished entries.
export extern "cargo vet regenerate unpublished" []

# Exempt a crate version from review.
export extern "cargo vet add-exemption" [
    package: string@cargo-vet-packages.package  # Crate to exempt
    version: string@cargo-vet-packages.version  # Version to exempt
    --criteria*: string@cargo-vet-criteria.value  # Criteria to assume
    --notes: string  # Why it is exempt
    --no-suggest  # Leave it out of suggestions
    --force  # Exempt it even if it isn't in the graph
]

# Record that some versions of a crate violate criteria.
export extern "cargo vet record-violation" [
    package: string@cargo-vet-packages.package  # Crate that violates criteria
    versions: string  # Versions that do (a version requirement, `<1.2.0`)
    --criteria*: string@cargo-vet-criteria.value  # Criteria violated
    --who*: string  # Auditor (`Name <email>`)
    --notes: string  # Notes on the violation
    --force  # Record it even if the crate isn't in the graph
]

# Reformat the store's files.
export extern "cargo vet fmt" []

# Remove the unused exemptions, imports and audits.
export extern "cargo vet prune" [
    --no-imports  # Keep the unused imports
    --no-exemptions  # Keep the unused exemptions
    --no-audits  # Keep the unused git audits
]

# Merge the `audits.toml` of several URLs into one.
export extern "cargo vet aggregate" [
    sources: path  # File of `audits.toml` URLs, one per line
]

# Explain how a crate version is certified.
export extern "cargo vet explain-audit" [
    package: string@cargo-vet-packages.package  # Crate to explain
    version?: string@cargo-vet-packages.version  # Version to explain
    criteria?: string@cargo-vet-criteria.value  # Criteria to explain (default: safe-to-deploy)
]

# Print the build graph cargo-vet sees.
export extern "cargo vet dump-graph" [
    --depth: string@$CARGO_VET_GRAPH_DEPTHS  # How much of the graph to print
]

# Clean the cache of crate sources.
export extern "cargo vet gc" [
    --max-package-age-days: number  # Remove sources unused for this many days (default: 30)
    --clean  # Delete the whole cache
]

# Extend the end date of a wildcard audit.
export extern "cargo vet renew" [
    crate: string@cargo-vet-packages.package  # Crate whose wildcard audit to renew
]

# Extend every wildcard audit that expires within six weeks.
export extern "cargo vet renew" [
    (--expiring)  # Renew every wildcard audit that expires soon
    --include-inactive  # Also those of crates inactive for over four months
]
