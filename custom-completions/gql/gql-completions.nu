# Completions for gql / gitql (Git Query Language CLI @ 3a76cfe), in the completion language.
# Load with `use custom-completions/gql/gql-completions.nu *`.
#
# Models `parse_arguments()` in `crates/gitql-cli/src/arguments.rs`. Exports both `gql` and
# `gitql` (upstream `[package] name = "gitql"`).

const GQL_OUTPUT_FORMATS = {
    render: "Render formatted ASCII/Unicode table (default)"
    table: "Render formatted ASCII/Unicode table"
    json: "Serialize query results as JSON"
    csv: "Serialize query results as CSV"
    yaml: "Serialize query results as YAML"
}

# Shared flags for `gql` and `gitql` (`gitql_cli::arguments::parse_arguments`).
type gql-flags = (
    --repos(-r)*: ...directory # Local Git repositories to query
    (
        --query(-q): string # GitQL query string to execute
        | --script(-s): path # Script file containing GitQL queries
    )?
    --pagination(-p) # Enable paginated output printing
    --pagesize(-ps): int # Set pagination page size (default 10)
    --output(-o): string@$GQL_OUTPUT_FORMATS # Result output format
    --analysis(-a) # Print query execution time analysis
    --editor(-e) # Enable GitQL rich interactive line editor
    --help(-h) # Print GitQL usage help
    --version(-v) # Print GitQL version
)

# Run SQL-like GitQL queries on local `.git` repositories.
@no-terminator
export extern gql [
    ...gql-flags
]

# Run SQL-like GitQL queries on local `.git` repositories (`gitql` binary name).
@no-terminator
export extern gitql [
    ...gql-flags
]
