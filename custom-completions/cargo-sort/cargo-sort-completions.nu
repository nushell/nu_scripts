# Completions for cargo-sort, which sorts the dependency tables of Cargo.toml, in the completion
# language. Load with `use cargo-sort-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_SORT_TABLES = [
    package lib bin example test bench features dependencies dev-dependencies build-dependencies
    target workspace lints profile patch replace badges
]

# The top-level tables for `--order`: those of tomlfmt.toml's `table_order`, of Cargo.toml, and
# Cargo's standard ones.
def cargo-sort-tables []: nothing -> list<string> {
    let configured = [tomlfmt.toml .tomlfmt.toml] | where { path exists }
        | each {|f| try { open --raw $f | from toml | get -o table_order | default [] } catch { [] } }
        | flatten
    let present = if ('Cargo.toml' | path exists) {
        try { open --raw Cargo.toml | from toml | columns } catch { [] }
    } else { [] }
    $configured ++ $present ++ $CARGO_SORT_TABLES | uniq
}

# --- cargo sort -----------------------------------------------------------------------------------

# Sort the dependencies of Cargo.toml, and format it.
export extern "cargo sort" [
    ...cwd: path  # Crate directories or Cargo.toml files (default: the current directory)
    --check(-c)  # Only check, and exit non-zero when a table is unsorted
    --check-format  # With --check, also fail when the formatting differs
    --print(-p)  # Print the sorted Cargo.toml instead of writing it
    --no-format(-n)  # Sort without formatting
    --workspace(-w)  # Also sort every member of the workspace
    --grouped(-g)  # Keep the blank-line groups within a table
    --order(-o): list<string@cargo-sort-tables>  # The order of the top-level tables
    --help(-h)  # Print help
    --version(-V)  # Print the version
]
