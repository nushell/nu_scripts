# Completions for duckdb (from DuckDB shell_command_line_option.cpp & shell.cpp @ b7012bb).
# Load with `use custom-completions/duckdb/duckdb-completions.nu *`.
#
# `RunShell()` strips one or two leading `-` from an option, so each is declared `--opt(-opt)`,
# and `--` ends nothing.

const DUCKDB_STORAGE_VERSIONS = {
    "v0.10.0": "DuckDB 0.10.0 storage compatibility (default)"
    "v1.0.0": "DuckDB 1.0.0 storage format"
    "v1.1.0": "DuckDB 1.1.0 storage format"
    "v1.2.0": "DuckDB 1.2.0 storage format"
    "v1.3.0": "DuckDB 1.3.0 storage format"
    "v1.4.0": "DuckDB 1.4.0 storage format"
    "v1.5.0": "DuckDB 1.5.0 storage format"
    latest: "Latest DuckDB storage format version"
}

const DUCKDB_CONNECT_TYPES = {
    quack: "DuckDB remote quack server (default)"
    md: "MotherDuck cloud service"
    motherduck: "MotherDuck cloud service"
    postgres: "PostgreSQL database via postgres extension"
    mysql: "MySQL database via mysql extension"
    sqlite: "SQLite database via sqlite extension"
}

const DUCKDB_MD_PARAMS = {
    motherduck_token: "MotherDuck authentication token"
    attach_mode: "Attachment mode (workspace or single)"
    access_mode: "Access mode (read_only or read_write)"
    saas_mode: "Restrict local filesystem/extension access"
}

const DUCKDB_MANUAL_FUNCS = {
    read_csv: "Read CSV files into a table relation"
    read_parquet: "Read Apache Parquet files"
    read_json: "Read JSON or NDJSON files"
    read_text: "Read raw file contents as text rows"
    strftime: "Format timestamp using strftime pattern"
    strptime: "Parse timestamp from text and pattern"
    regexp_matches: "Test whether string matches regex"
    regexp_extract: "Extract regex capture group from string"
    unnest: "Expand list or struct into rows/columns"
    generate_series: "Generate range of numbers or timestamps"
    range: "Generate half-open numeric or temporal sequence"
    list_agg: "Aggregate column values into a list"
    string_agg: "Concatenate column values with separator"
    approx_count_distinct: "HyperLogLog approximate distinct count"
    struct_pack: "Construct a STRUCT value from named fields"
}

# DuckDB storage compatibility version (known release or custom tag).
type duckdb-storage-ver = string@$DUCKDB_STORAGE_VERSIONS | string

# SQL function name for `-manual` (common built-ins or any `schema.func`).
type duckdb-manual-fn = string@$DUCKDB_MANUAL_FUNCS | string

# Connection target `TYPE[:SECRET]` for `-connect` (`ParseConnectionTarget`).
type duckdb-connect-target = [
    kind: oneof<string@$DUCKDB_CONNECT_TYPES, string>
    (":" secret: string)?
]

# Server target `quack[:SECRET]` for `-serve` (`SERVE_TYPE = "quack"`).
type duckdb-serve-target = [
    "quack"
    (":" secret: string)?
]

# Query parameter inside a MotherDuck `md:...` connection string.
type duckdb-md-param = [
    ("attach_mode=" mode: string@[workspace single])
    | ("access_mode=" access: string@[read_only read_write])
    | ("saas_mode=" saas: string@[true false])
    | (key: string@$DUCKDB_MD_PARAMS "=" val: text)
    | (custom_key: text "=" custom_val: text)
]

# Database positional: `:memory:`, `md:...` MotherDuck URI, or local path.
type duckdb-db = [
    ":memory:"
    | ("md:" (md_db: text)? "?" duckdb-md-param ("&" duckdb-md-param)*)
    | ("md:" (md_db: string)?)
    | path
]

# Shared output mode, execution, formatting, and engine flags (`command_line_options[]`).
type duckdb-common-flags = (
    (
        --ascii(-ascii) # Set output mode to ASCII unit/record separators
        | --box(-box) # Set output mode to Unicode box-drawing tables
        | --column(-column) # Set output mode to aligned columns
        | --csv(-csv) # Set output mode to CSV
        | --html(-html) # Set output mode to HTML table
        | --json(-json) # Set output mode to JSON array
        | --jsonlines(-jsonlines) # Set output mode to newline-delimited JSON
        | --line(-line) # Set output mode to one column per line
        | --list(-list) # Set output mode to separator-delimited list
        | --markdown(-markdown) # Set output mode to Markdown pipe table
        | --quote(-quote) # Set output mode to SQL literal quoting
        | --table(-table) # Set output mode to ASCII MySQL-style table
    )?
    (
        --agent(-agent) # Render compact bounded output for AI coding agents
        | --no-agent(-no-agent) # Never render output for AI coding agents
    )?
    (
        --batch(-batch) # Force batch I/O
        | --interactive(-interactive) # Force interactive I/O
    )?
    (
        --dark-mode(-dark-mode) # Use dark-mode syntax highlighting colors
        | --light-mode(-light-mode) # Use light-mode syntax highlighting colors
    )?
    (
        --header(-header) # Turn column headers on
        | --noheader(-noheader) # Turn column headers off
    )?
    (
        --init(-init): path # Read and process named startup file
        | --no-init(-no-init) # Skip processing ~/.duckdbrc init file
    )?
    --c(-c)*: string # Run SQL or dot-command and exit
    --s(-s)*: string # Run SQL or dot-command and exit
    --cmd(-cmd)*: string # Run SQL or dot-command before reading stdin
    --f(-f)*: path # Read and execute SQL file and exit
    --bail(-bail) # Stop after hitting an error
    --echo(-echo) # Print commands before execution
    --format(-format) # Format SQL read from stdin to stdout
    --format-file(-format-file): path # Format SQL in file and write to stdout
    --help(-h -help --h) # Show DuckDB CLI help message
    --manual(-manual): duckdb-manual-fn # Show manual page for a SQL function and exit
    --newline(-newline): string # Set output row separator (default '\n')
    --no-builtin-extensions(-no-builtin-extensions) # Skip loading built-in extensions and autoloads
    --no-stdin(-no-stdin) # Exit after processing options instead of stdin
    --nullvalue(-nullvalue): string # Set text printed for NULL values (default 'NULL')
    --readonly(-readonly) # Open the database read-only
    --safe(-safe) # Enable safe-mode restrictions
    --separator(-separator): string # Set output column separator (default '|')
    --storage-version(-storage-version): duckdb-storage-ver # Database storage compatibility version
    --thread-stack-size(-thread-stack-size): int # Default worker thread stack size in bytes
    --ui(-ui) # Launch local web UI using the ui extension
    --unredacted(-unredacted) # Allow printing unredacted secrets
    --unsigned(-unsigned) # Allow loading unsigned extensions
    --version(-version) # Show DuckDB version and source ID
)

# Interactive analytical SQL shell, MotherDuck client, or batch query runner.
@no-terminator
@example "Start an interactive shell on a database file" "duckdb <path_to_dbfile>"
@example "Query a CSV, JSON, or Parquet file using SQL" 'duckdb -c "<SELECT_FROM_data_source_ext>"'
@example "Directly query a CSV, JSON, or Parquet file using the `file` view" 'duckdb <data_source_ext> -c "<SELECT_FROM_file>"'
@example "Run an SQL script" "duckdb -f <path_to_script_sql>"
@example "Run query on database file and keep the interactive shell open" 'duckdb <path_to_dbfile> -cmd "<SELECT_DISTINCT_FROM_tbl>"'
@example "Start the DuckDB UI, a web interface with notebooks" "duckdb -ui"
export extern duckdb [
    ...duckdb-common-flags
    --serve(-serve)?: duckdb-serve-target # Serve this database via quack[:SECRET]
    database?: duckdb-db # Database file, ':memory:', or 'md:...' URI
    ...sql: string # SQL statements, '.dot' commands, or '!shell' commands
]

# Remote client mode (`-connect` / `--connect`), which forbids a local DB argument.
@no-terminator
export extern duckdb [
    ...duckdb-common-flags
    (--connect(-connect)?: duckdb-connect-target) # Connect to remote server TYPE[:SECRET]
    ...sql: string # SQL statements or dot-commands
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
