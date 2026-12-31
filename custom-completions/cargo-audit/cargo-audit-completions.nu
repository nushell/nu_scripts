# Completions for cargo-audit, which checks Cargo.lock against the RustSec advisory database
# (`cargo audit`), in the completion language.

const CARGO_AUDIT_COLORS = {
    auto: "Color when writing to a terminal"
    always: "Always color"
    never: "Never color"
}

const CARGO_AUDIT_DENY = {
    warnings: "Fail on any warning"
    unmaintained: "Fail on unmaintained crates"
    unsound: "Fail on unsound crates"
    yanked: "Fail on yanked crates"
}

const CARGO_AUDIT_ARCHES = [x86_64 aarch64 arm x86 riscv64 powerpc64 s390x loongarch64 wasm32]
const CARGO_AUDIT_OSES = [linux macos windows freebsd netbsd openbsd android ios illumos solaris]

# The advisory ids of the local advisory database and of the ignore lists of `audit.toml`. Reads
# files only, never fetches.
@refresh 1min --watch [.cargo/audit.toml]
def cargo-audit-advisories [
    --db(-d): string  # Path to the advisory database
]: nothing -> table<value: string, description: string> {
    let home = $env.CARGO_HOME? | default ($nu.home-dir | path join .cargo)
    let from_cfg = [('.cargo' | path join audit.toml) ($home | path join audit.toml)]
        | where { path exists }
        | each {|f|
            try {
                open --raw $f | from toml | get -o advisories.ignore | default []
                | each {|id| {value: $id, description: $"ignored in ($f)"} }
            } catch { [] }
        }
        | flatten
    let crates_dir = (if ($db | is-not-empty) { $db | path expand } else { $home | path join advisory-db }) | path join crates
    let from_db = if ($crates_dir | path exists) {
        try {
            glob ($crates_dir | path join '*' '*.md')
            | each {|p| {value: ($p | path parse | get stem), description: $"advisory for ($p | path dirname | path basename)"} }
        } catch { [] }
    } else { [] }
    ($from_cfg ++ $from_db) | uniq-by value
}

# Options of `cargo audit` and its subcommands
type cargo-audit-flags = (
    --color(-c): string@$CARGO_AUDIT_COLORS  # When to color the output
    --db(-d): directory  # Path to the advisory database
    --deny(-D)*: string@$CARGO_AUDIT_DENY  # Fail on these kinds of warnings too
    --ignore*: string@cargo-audit-advisories.value  # Ignore this advisory (RUSTSEC-YYYY-NNNN)
    --no-fetch(-n)  # Don't fetch the advisory database
    --stale  # Allow a stale advisory database
    --target-arch*: string@$CARGO_AUDIT_ARCHES | string  # Only advisories for this CPU architecture
    --target-os*: string@$CARGO_AUDIT_OSES | string  # Only advisories for this operating system
    --url(-u): string  # Git URL of the advisory database
    --quiet(-q)  # Print less
    --json  # Print the report as JSON
    --version(-V)  # Print the version
    --help(-h)  # Print help
)

# Audit Cargo.lock for crates with security advisories.
export extern "cargo audit" [
    --file(-f): path  # Cargo.lock to audit (`-` for stdin)
    --no-yanked  # Don't check for yanked crates
    ...cargo-audit-flags
]

# Audit binaries built with `cargo auditable` for crates with security advisories.
export extern "cargo audit bin" [
    ...binaries: path  # Binaries to audit
    ...cargo-audit-flags
]

# Update Cargo.lock to versions that fix the advisories (if built with the `fix` feature).
export extern "cargo audit fix" [
    --file(-f): path  # Cargo.lock to fix
    --dry-run  # Show the changes without making them
    ...cargo-audit-flags
]
