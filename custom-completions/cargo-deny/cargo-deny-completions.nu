# Completions for cargo-deny, which checks a crate graph's advisories, bans, licenses and
# sources (`cargo deny`), in the completion language.

const CARGO_DENY_LOG_LEVELS = {
    off: "No logging"
    error: "Errors only"
    warn: "Warnings and errors (default)"
    info: "Informational messages too"
    debug: "Debug messages too"
    trace: "Everything"
}

const CARGO_DENY_FORMATS = {
    human: "Human-readable diagnostics (default)"
    json: "Newline-delimited JSON"
    sarif: "SARIF"
}

const CARGO_DENY_COLORS = {
    auto: "Color when writing to a terminal"
    always: "Always color"
    never: "Never color"
}

const CARGO_DENY_CHECKS = {
    advisories: "Security, unmaintained, unsound and yanked advisories"
    bans: "Banned, allowed and duplicate crates"
    licenses: "License expressions"
    sources: "Registries and git repositories crates come from"
    all: "Every check"
}

const CARGO_DENY_FETCH_SOURCES = {
    db: "The advisory databases"
    index: "The registry indices"
    all: "Both"
}

const CARGO_DENY_LIST_FORMATS = {
    human: "Human-readable (default)"
    json: "JSON"
    tsv: "Tab-separated values"
}

const CARGO_DENY_LIST_LAYOUTS = {
    license: "Crates grouped under each license (default)"
    crate: "Licenses listed under each crate"
}

# Diagnostic codes, and `warnings`, for -A, -W and -D.
const CARGO_DENY_CODES = {
    allowed: "bans: A crate was explicitly allowed"
    warnings: "Every warning"
    accepted: "licenses: A license was explicitly accepted"
    advisory-ignored: "advisories: An advisory was ignored"
    advisory-not-detected: "advisories: An ignored advisory was not encountered in the graph"
    advisory-withdrawn: "advisories: Detected an advisory that has been withdrawn"
    allowed-by-organization: "sources: Git source allowed via organization/owner rule"
    allowed-by-wrapper: "bans: Banned crate allowed via an approved wrapper crate"
    allowed-source: "sources: A crate's source was explicitly allowed"
    banned: "bans: Detected an explicitly banned crate"
    build-script-not-allowed: "bans: Crate has a build script not in allow-build-scripts"
    checksum-match: "bans: File matched expected SHA-256 checksum"
    checksum-mismatch: "bans: File failed expected SHA-256 checksum"
    default-feature-enabled: "bans: Default feature was enabled when disallowed"
    denied-by-extension: "bans: Native file matched a denied file extension"
    detected-executable: "bans: Detected an executable binary in crate source"
    detected-executable-script: "bans: Detected an executable script in crate source"
    duplicate: "bans: Detected two or more versions of the same crate"
    empty-license-field: "licenses: A crate declared an empty license field"
    exact-features-mismatch: "bans: Enabled features did not match exact feature set"
    feature-banned: "bans: Detected an explicitly banned crate feature"
    features-enabled: "bans: Features enabled on crate where features are restricted"
    gather-failure: "licenses: Error gathering license file from crate source"
    git-source-underspecified: "sources: Git source uses a looser spec than required-git-spec"
    index-cache-load-failure: "advisories: Failed to load cached registry index metadata"
    index-failure: "advisories: Failed to read registry index metadata"
    license-exception-not-encountered: "licenses: Configured license exception was unused"
    license-not-encountered: "licenses: Configured allowed license was unused"
    missing-clarification-file: "licenses: Clarification file was missing from crate source"
    no-license-field: "licenses: Crate manifest lacked a license field"
    non-root-path: "bans: Bypass path was not relative to crate root"
    non-utf8-path: "bans: Encountered a non-UTF-8 path in crate source"
    not-allowed: "bans: Crate was not in the explicit allow list"
    notice: "advisories: A notice advisory was detected"
    parse-error: "licenses: Failed to parse an SPDX license expression"
    patched: "advisories: A patched crate version is available for an ignored advisory"
    path-bypassed: "bans: Executable check bypassed by explicit file path"
    path-bypassed-by-glob: "bans: Executable check bypassed by glob pattern"
    rejected: "licenses: A license was not explicitly accepted"
    skipped: "bans: Crate version was skipped during duplicate version checks"
    skipped-by-root: "bans: Crate version was skipped via skip-tree root"
    skipped-private-workspace-crate: "licenses: Private workspace crate skipped during license check"
    source-not-allowed: "sources: Crate registry or git URL was not explicitly allowed"
    unable-to-check-path: "bans: Unable to inspect file during build-script/executable scan"
    unknown-advisory: "advisories: Ignored advisory ID does not exist in any database"
    unknown-feature: "bans: Configured feature rule names a non-existent crate feature"
    unlicensed: "licenses: Unable to determine any license expression for crate"
    unmaintained: "advisories: An unmaintained advisory was detected"
    unmatched-bypass: "bans: Build-script bypass entry matched no crate in graph"
    unmatched-glob: "bans: Bypass glob pattern matched no files"
    unmatched-organization: "sources: Allowed organization matched no git sources"
    unmatched-path-bypass: "bans: Bypass file path matched no files"
    unmatched-skip: "bans: Duplicate skip entry matched no crates in graph"
    unmatched-skip-root: "bans: Duplicate skip-tree entry matched no crates in graph"
    unmatched-source: "sources: Allowed source URL matched no crates in graph"
    unmatched-wrapper: "bans: Wrapper entry was not a direct parent of banned crate"
    unnecessary-skip: "bans: Skip entry matched a crate with only one version"
    unresolved-workspace-dependency: "bans: Workspace dependency could not be resolved"
    unsound: "advisories: An unsoundness advisory was detected"
    unused-workspace-dependency: "bans: Declared [workspace.dependencies] entry is unused"
    unused-wrapper: "bans: Configured wrapper allowance was unused"
    vulnerability: "advisories: A security vulnerability advisory was detected"
    wildcard: "bans: Dependency was declared with a `*` wildcard version"
    workspace-duplicate: "bans: Multiple versions exist among workspace dependencies"
    yanked: "advisories: Crate version has been yanked from its registry"
    yanked-ignored: "advisories: A yanked crate version was ignored"
    yanked-not-detected: "advisories: Ignored yanked crate was not encountered"
}

# The deny.toml of `--config`, or the nearest one above the current directory.
def cargo-deny-config-doc [config?: string]: nothing -> record {
    if ($config | is-not-empty) and ($config | path exists) {
        return (try { open --raw $config | from toml } catch { {} })
    }
    mut at = $env.PWD
    loop {
        let candidate = $at | path join deny.toml
        if ($candidate | path exists) { return (try { open --raw $candidate | from toml } catch { {} }) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    {}
}

# The targets of deny.toml (`[graph] targets`) and the target triples rustc knows.
@refresh --watch [deny.toml]
def cargo-deny-targets []: nothing -> table<value: string, description: string> {
    let doc = cargo-deny-config-doc
    let from_cfg = ($doc.graph?.targets? | default ($doc.targets? | default []))
        | each {|t| if ($t | describe) == 'string' { $t } else { $t.triple? | default '' } }
        | where $it != ''
        | each {|t| {value: $t, description: 'in deny.toml'} }
    let out = try { ^rustc --print target-list | complete } catch { {exit_code: 1, stdout: ''} }
    let from_rustc = if $out.exit_code == 0 { $out.stdout | lines | where $it != '' | each {|t| {value: $t, description: ''} } } else { [] }
    ($from_cfg ++ $from_rustc) | uniq-by value
}

# The workspace's crates, the locked dependencies of Cargo.lock and the exclusions of deny.toml.
@refresh --watch [Cargo.toml Cargo.lock deny.toml]
def cargo-deny-crates [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let doc = cargo-deny-config-doc
    let excluded = ($doc.graph?.exclude? | default ($doc.exclude? | default []))
        | each {|c| {value: ($c | split row '@' | first), description: 'excluded in deny.toml'} }
    mut at = if ($manifest_path | is-not-empty) { $manifest_path | path expand | path dirname } else { $env.PWD }
    mut crates = []
    loop {
        let m = $at | path join Cargo.toml
        if ($m | path exists) {
            let parsed = try { open --raw $m | from toml } catch { {} }
            if ($parsed.package?.name? | is-not-empty) {
                $crates = ($crates | append {value: $parsed.package.name, description: 'workspace crate'})
            }
            for member in ($parsed.workspace?.members? | default []) {
                for sub in (try { glob ($at | path join $member | path join Cargo.toml) } catch { [] }) {
                    let sdoc = try { open --raw $sub | from toml } catch { {} }
                    if ($sdoc.package?.name? | is-not-empty) {
                        $crates = ($crates | append {value: $sdoc.package.name, description: 'workspace member'})
                    }
                }
            }
        }
        let lock = $at | path join Cargo.lock
        if ($lock | path exists) {
            let pkgs = try {
                open --raw $lock | from toml | get -o package | default []
                | each {|p| {value: $p.name, description: $"locked v($p.version)"} }
            } catch { [] }
            $crates = ($crates ++ $pkgs)
            break
        }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    ($excluded ++ $crates) | uniq-by value
}

# The features of Cargo.toml and of deny.toml (`[graph] features`).
@refresh --watch [Cargo.toml deny.toml]
def cargo-deny-features [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let doc = cargo-deny-config-doc
    let from_cfg = ($doc.graph?.features? | default []) | each {|f| {value: $f, description: 'in deny.toml'} }
    let m = if ($manifest_path | is-not-empty) { $manifest_path } else { 'Cargo.toml' }
    let from_manifest = if ($m | path exists) {
        try { open --raw $m | from toml | get -o features | default {} | columns | each {|f| {value: $f, description: 'feature'} } } catch { [] }
    } else { [] }
    ($from_cfg ++ $from_manifest) | uniq-by value
}

# Check the crate graph against deny.toml; the options come before the subcommand.
export extern "cargo deny" [
    --log-level(-L): string@$CARGO_DENY_LOG_LEVELS  # Lowest level to log
    --format(-f): string@$CARGO_DENY_FORMATS  # Format of the diagnostics
    --color(-c): string@$CARGO_DENY_COLORS  # When to color the output
    --manifest-path: path  # Path to Cargo.toml
    --workspace  # Use every package of the workspace as a root
    --exclude*: string@cargo-deny-crates.value  # Leave this crate out of the graph
    --target(-t)*: string@cargo-deny-targets.value  # Only dependencies of this target triple
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --features*: list<string@cargo-deny-features.value>  # Features to activate
    --frozen  # Same as --locked and --offline
    --offline  # Run without accessing the network
    --locked  # Assert that Cargo.lock will remain unchanged
    --allow-git-index  # Use the git index of crates.io rather than the sparse one
    --exclude-dev  # Leave out the dev-dependencies of workspace crates
    --exclude-unpublished  # Leave out workspace crates with `publish = false`
]

# Print help or the version.
export extern "cargo deny" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Run the checks deny.toml configures.
@at-most-one [--hide-inclusion-graph --feature-depth]
export extern "cargo deny check" [
    ...which: string@$CARGO_DENY_CHECKS  # Checks to run (default: all)
    --config: path  # Path to deny.toml
    --graph(-g): directory  # Write the graphs of duplicate crates here as `.dot` files
    --hide-inclusion-graph  # Don't show how each crate is included
    --disable-fetch(-d)  # Don't fetch the advisory databases
    --audit-compatible-output  # Also print advisories as cargo-audit JSON
    --show-stats(-s)  # Show the statistics of each check
    --warn(-W)*: string@$CARGO_DENY_CODES | string  # Make this diagnostic a warning
    --allow(-A)*: string@$CARGO_DENY_CODES | string  # Allow this diagnostic
    --deny(-D)*: string@$CARGO_DENY_CODES | string  # Make this diagnostic an error
    --feature-depth: int  # How deep to show feature edges in inclusion graphs
    --help(-h)  # Print help
]

# Fetch the advisory databases and the registry indices.
export extern "cargo deny fetch" [
    ...sources: string@$CARGO_DENY_FETCH_SOURCES  # What to fetch (default: all)
    --config: path  # Path to deny.toml
    --help(-h)  # Print help
]

# Write a deny.toml with every option and its documentation.
export extern "cargo deny init" [
    config?: path  # Where to write it (default: ./deny.toml)
    --help(-h)  # Print help
]

# List the licenses of the crates.
export extern "cargo deny list" [
    --config: path  # Path to deny.toml
    --threshold(-t): number  # Confidence a license text must reach, 0.0 to 1.0 (default: 0.8)
    --format(-f): string@$CARGO_DENY_LIST_FORMATS  # Output format
    --layout(-l): string@$CARGO_DENY_LIST_LAYOUTS  # Group by license or by crate
    --help(-h)  # Print help
]
