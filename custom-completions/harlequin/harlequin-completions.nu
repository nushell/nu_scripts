# Completions for Harlequin (Terminal SQL IDE) and hsql (headless SQL CLI).
# Load with `use custom-completions/harlequin/harlequin-completions.nu *`.

const HARLEQUIN_ADAPTERS = {
    duckdb: "In-process analytical SQL engine (default)"
    sqlite: "Embedded SQLite 3 database adapter"
    postgres: "PostgreSQL server database adapter"
    mysql: "MySQL and MariaDB server adapter"
    odbc: "ODBC driver connection string adapter"
    adbc: "Apache Arrow ADBC driver adapter"
    bigquery: "Google BigQuery cloud warehouse adapter"
    cassandra: "Apache Cassandra cluster adapter"
    clickhouse: "ClickHouse analytical database adapter"
    databricks: "Databricks SQL warehouse adapter"
    nebulagraph: "NebulaGraph distributed graph adapter"
    risingwave: "RisingWave streaming SQL adapter"
    snowflake: "Snowflake cloud warehouse adapter"
    trino: "Trino distributed SQL query adapter"
    wren: "Wren AI semantic SQL engine adapter"
}

const HARLEQUIN_THEMES = {
    harlequin: "Default Harlequin high-contrast dark theme"
    textual-dark: "Textual built-in dark theme"
    textual-light: "Textual built-in light theme"
    nord: "Nord arctic bluish dark color theme"
    gruvbox: "Gruvbox warm retro dark color theme"
    catppuccin-mocha: "Catppuccin Mocha pastel dark theme"
    catppuccin-latte: "Catppuccin Latte pastel light theme"
    dracula: "Dracula dark purple color theme"
    tokyo-night: "Tokyo Night dark blue color theme"
    monokai: "Monokai classic dark syntax theme"
    flexoki: "Flexoki inky warm color theme"
    solarized-light: "Solarized warm light color theme"
    solarized-dark: "Solarized cyan-tinted dark theme"
    rose-pine: "Rose Pine muted dark color theme"
    rose-pine-moon: "Rose Pine Moon deep dark theme"
    rose-pine-dawn: "Rose Pine Dawn warm light theme"
    atom-one-dark: "Atom One Dark editor theme"
    atom-one-light: "Atom One Light editor theme"
}

const HARLEQUIN_KEYMAPS = {
    vscode: "Default VS Code-style IDE key bindings"
    vim: "Vim modal key bindings plug-in"
    emacs: "Emacs key bindings plug-in"
}

const HARLEQUIN_DEFAULT_HOSTS = {
    localhost: "Local database host"
    "127.0.0.1": "IPv4 loopback database host"
}

const HARLEQUIN_CONN_SCHEMES = {
    ":memory:": "In-memory DuckDB or SQLite database"
    "md:": "MotherDuck cloud DuckDB database"
    "postgres://": "PostgreSQL connection URI"
    "postgresql://": "PostgreSQL connection URI"
    "mysql://": "MySQL connection URI"
    "sqlite:///": "SQLite file URI"
}

const HARLEQUIN_DUCKDB_EXTENSIONS = {
    arrow: "Apache Arrow IPC and streaming support"
    aws: "AWS credentials and S3 configuration"
    azure: "Azure Blob and Data Lake storage"
    delta: "Delta Lake table read support"
    excel: "Excel .xlsx formatting and import/export"
    fts: "BM25 full-text search index extension"
    httpfs: "HTTP, HTTPS, and S3 remote filesystem"
    iceberg: "Apache Iceberg table format support"
    icu: "Locale-aware collations and timezones"
    inet: "IPv4 and IPv6 network address types"
    json: "JSON parsing and table functions"
    motherduck: "MotherDuck cloud DuckDB integration"
    mysql: "Attach and query MySQL databases directly"
    parquet: "Columnar Apache Parquet read/write"
    postgres: "Attach and query PostgreSQL databases"
    spatial: "Geospatial types, GDAL, and GEOS functions"
    sqlite: "Attach and query SQLite database files"
    tpcds: "TPC-DS benchmark schema and data generator"
    tpch: "TPC-H benchmark schema and data generator"
    vss: "HNSW vector similarity search index"
}

const HARLEQUIN_SQLITE_MODES = {
    ro: "Read-only access (database must exist)"
    rw: "Read-write access without creating file"
    rwc: "Read-write access, creating file if missing"
    memory: "Pure in-memory SQLite database"
}

const HARLEQUIN_SQLITE_ISOLATION = {
    DEFERRED: "Acquire locks lazily on first read/write"
    IMMEDIATE: "Acquire reserved write lock immediately"
    EXCLUSIVE: "Prevent all other connections while open"
}

const HARLEQUIN_PG_AUTH = {
    password: "Plain-text password authentication"
    md5: "MD5-hashed password authentication"
    gss: "GSSAPI / Kerberos authentication"
    sspi: "Windows SSPI authentication"
    scram-sha-256: "SCRAM-SHA-256 challenge authentication"
    none: "Require unauthenticated trust connection"
}

const HARLEQUIN_PG_CHANNEL_BINDING = {
    require: "Connection must employ TLS channel binding"
    prefer: "Use TLS channel binding when available"
    disable: "Prevent use of TLS channel binding"
}

const HARLEQUIN_PG_SSLMODES = {
    disable: "Unencrypted TCP connection only"
    allow: "Try non-SSL first, fall back to SSL"
    prefer: "Try SSL first, fall back to non-SSL"
    require: "Require SSL encryption without CA check"
    verify-ca: "Require SSL and verify CA certificate"
    verify-full: "Require SSL and verify CA and hostname"
}

const HSQL_FORMATS = {
    table: "Unicode box-drawn table layout (default)"
    markdown: "GitHub-flavored Markdown pipe table"
    md: "Shorthand alias for markdown table"
    vertical: "Expanded vertical key/value record view"
    csv: "Comma-separated values (RFC 4180)"
    tsv: "Tab-separated values"
    json: "JSON array of row objects"
    jsonl: "Newline-delimited JSON objects"
    ndjson: "Alias for newline-delimited JSON"
    parquet: "Apache Parquet binary columnar file"
    orc: "Apache ORC binary columnar file"
    feather: "Apache Arrow Feather v2 file"
    arrow: "Apache Arrow IPC stream format"
    none: "Execute SQL without emitting row output"
}

const HSQL_CONFIG_MODES = {
    show: "Show merged config files and provenance"
    list-profiles: "List discovered profile names and adapters"
    validate: "Validate every discovered config file"
    schema: "Emit the JSON Schema for Harlequin TOML"
    init: "Write a starter profile into a config file"
}

const HSQL_ON_ERROR = {
    stop: "Abort remaining statements on first error"
    continue: "Record error and run remaining statements"
}

const HSQL_COLORS = {
    auto: "Colorize on terminal unless NO_COLOR is set"
    always: "Always emit ANSI color sequences"
    never: "Disable ANSI colors (default)"
}

const HSQL_RESULTS = {
    all: "Emit every result set produced"
    last: "Emit only the final statement result set"
}

# Discover Harlequin TOML files in upstream config.py priority order.
def harlequin-discover-configs [explicit?: path]: nothing -> list<record<path: string, is_pyproject: bool>> {
    let env_cfg = ($env.HARLEQUIN_CONFIG_PATH? | default "" | str trim)
    let chosen = if $explicit != null {
        ($explicit | into string)
    } else if $env_cfg != "" {
        $env_cfg
    } else {
        ""
    }
    let home = ($env.HOME? | default $nu.home-dir)
    let xdg = ($env.XDG_CONFIG_HOME? | default "" | str trim)
    let user_cfg_dir = if $xdg != "" {
        ($xdg | path join "harlequin")
    } else {
        ($home | path join ".config" "harlequin")
    }
    let candidates = [
        ...(if $chosen != "" { [$chosen] } else { [] })
        ($env.PWD | path join "harlequin.toml")
        ($env.PWD | path join ".harlequin.toml")
        ($env.PWD | path join "pyproject.toml")
        ($user_cfg_dir | path join "harlequin.toml")
        ($user_cfg_dir | path join ".harlequin.toml")
        ($user_cfg_dir | path join "config.toml")
        ($home | path join "harlequin.toml")
        ($home | path join ".harlequin.toml")
        ($home | path join "pyproject.toml")
    ]
    $candidates
    | uniq
    | where {|p| ($p | path exists) and (($p | path type) == "file") }
    | each {|p|
        {
            path: $p
            is_pyproject: ((($p | path parse).stem? | default "") == "pyproject")
        }
    }
}

def harlequin-load-section [entry: record<path: string, is_pyproject: bool>]: nothing -> record {
    let parsed = try { open --raw $entry.path | from toml } catch { {} }
    if $entry.is_pyproject {
        $parsed | get -o tool.harlequin | default {}
    } else {
        $parsed
    }
}

# Saved `[profiles.<name>]` entries across Harlequin TOML config files.
@refresh 10sec --watch [harlequin.toml .harlequin.toml pyproject.toml]
def harlequin-profiles [--config-path: path]: nothing -> table<profile: string, adapter: string, description: string> {
    let sections = (harlequin-discover-configs $config_path | each {|e| harlequin-load-section $e })
    let default_prof = (
        $sections
        | each {|s| $s | get -o default_profile | default "" | into string }
        | where $it != ""
        | first
        | default ""
    )
    let discovered = (
        $sections
        | each {|sec|
            let profs = ($sec | get -o profiles | default {})
            $profs
            | transpose profile cfg
            | each {|row|
                let adapter = ($row.cfg | get -o adapter | default "duckdb" | into string)
                let target = (
                    $row.cfg
                    | get -o conn_str
                    | default ($row.cfg | get -o dbname | default ($row.cfg | get -o database | default ($row.cfg | get -o host | default "")))
                )
                let target_txt = if ($target | describe) =~ '^list' {
                    ($target | each {|x| $x | into string } | str join ", ")
                } else {
                    ($target | into string)
                }
                let is_def = ($row.profile == $default_prof)
                let def_tag = if $is_def { ", default" } else { "" }
                let desc = if $target_txt != "" {
                    $"($adapter) profile \(($target_txt)($def_tag)\)"
                } else if $is_def {
                    $"($adapter) profile \(default\)"
                } else {
                    $"($adapter) profile"
                }
                {profile: $row.profile, adapter: $adapter, description: $desc}
            }
        }
        | flatten
        | uniq-by profile
    )
    $discovered
    | append [{
        profile: "None"
        adapter: "duckdb"
        description: "Ignore default_profile and use built-in defaults"
    }]
    | uniq-by profile
}

# User-defined `[keymaps.<name>]` entries from Harlequin TOML config files.
@refresh 10sec --watch [harlequin.toml .harlequin.toml pyproject.toml]
def harlequin-user-keymaps [--config-path: path]: nothing -> table<keymap: string, description: string> {
    harlequin-discover-configs $config_path
    | each {|e|
        let sec = (harlequin-load-section $e)
        let kms = ($sec | get -o keymaps | default {})
        $kms
        | transpose keymap bindings
        | each {|row|
            let n = try { $row.bindings | length } catch { 0 }
            {keymap: $row.keymap, description: $"User keymap \(($n) bindings\)"}
        }
    }
    | flatten
    | uniq-by keymap
}

type harlequin-host = string@hosts | string@$HARLEQUIN_DEFAULT_HOSTS | string
type harlequin-adapter-name = string@$HARLEQUIN_ADAPTERS | string
type harlequin-theme-name = string@$HARLEQUIN_THEMES | string
type harlequin-keymap-spec = string@$HARLEQUIN_KEYMAPS | string@harlequin-user-keymaps.keymap | string
type harlequin-duckdb-ext = string@$HARLEQUIN_DUCKDB_EXTENSIONS | string
type harlequin-pg-port = int | string
type harlequin-pg-sslkey = path | string
type hsql-file-source = ["-" | path]

# SSH destination (`Host` alias, `[user@]host`, or `ssh://[user@]host[:port]`).
type harlequin-ssh-host = [
    "ssh://" (user: string@users "@")? host: harlequin-host (":" port: int)?
] | [
    (user: string@users "@")? host: harlequin-host
]

# SSH local port forward (`[bind_addr:]local_port:remote_host:remote_port`).
type harlequin-ssh-forward = [
    local_port: int ":" remote_host: harlequin-host ":" remote_port: int
] | [
    bind_addr: string ":" local_port: int ":" remote_host: harlequin-host ":" remote_port: int
]

# S3 catalog target (`all`, `s3://bucket[/prefix]`, or bucket name).
type harlequin-s3-target = ["all"] | ["s3://" bucket: text] | [bucket: string]

# Connection string, database URI, `:memory:`, MotherDuck `md:`, or file path.
type harlequin-conn = [":memory:"] | [
    scheme: string@$HARLEQUIN_CONN_SCHEMES (target: text)?
] | path

# SSH tunnel options
type harlequin-ssh-flags = (
    --ssh-host: harlequin-ssh-host             # Open SSH tunnel to host before connecting
    --ssh-forward*: harlequin-ssh-forward      # Local port forward LOCAL:HOST:REMOTE
    --ssh-batch-mode                           # Fail instead of prompting for SSH auth
    --ssh-allow-reuse                          # Reuse already-bound local forward port
    --ssh-timeout: number                      # Seconds to wait for SSH tunnel forwards
)

# Harlequin IDE options
type harlequin-core-flags = (
    --profile(-P): string@harlequin-profiles.profile                       # Load named profile from config (or None)
    --config-path: path                                                    # Path to Harlequin TOML config file
    --read-only(-r)                                                        # Connect in read-only mode
    --output(-o): path                                                     # Default path for the Data Exporter
    --theme(-t): harlequin-theme-name                                      # Set Textual or Harlequin color theme
    --keymap-name*: harlequin-keymap-spec                                  # Load keymap plug-in or user keymap
    --viewer-max-rows: int                                                 # Max rows loaded in Results Viewer (-1 all)
    --limit: int                                                           # Default query fetch row limit (-1 none)
    --show-files(-f): directory                                            # Show local directory tree in Data Catalog
    --show-s3(--s3): harlequin-s3-target                                   # Show S3 bucket, URI, or all in Catalog
    --locale: string                                                       # Locale string for number formatting
    --no-download-tzdata                                                   # Skip IANA tzdata download on Windows
    --no-write-history                                                     # Do not record queries in shared history
    ...harlequin-ssh-flags
    --config                                                               # Launch interactive configuration wizard
    --keys                                                                 # Launch interactive keymap configuration app
    --version                                                              # Print Harlequin and adapter versions
    --help                                                                 # Show help message and exit
)

# DuckDB adapter options
type harlequin-duckdb-flags = (
    --init-path(-i -init): path                                            # Initialization SQL script run on startup
    --no-init                                                              # Skip running the initialization script
    --allow-unsigned-extensions(-u -unsigned)                              # Allow loading unsigned DuckDB extensions
    --extension(-e)*: harlequin-duckdb-ext                                 # Install and load DuckDB extension
    --force-install-extensions                                             # Force reinstall extensions passed with -e
    --custom-extension-repo: string                                        # Custom DuckDB extension repository URL
    --md_token: string                                                     # MotherDuck authentication service token
    --md_saas                                                              # Run MotherDuck in SaaS mode (no local IO)
)

# SQLite adapter options
type harlequin-sqlite-flags = (
    --init-path(-i -init): path                                            # Initialization SQL script run on startup
    --no-init                                                              # Skip running the initialization script
    --mode(-m -mode): string@$HARLEQUIN_SQLITE_MODES                       # SQLite open mode
    --lock-timeout: number                                                 # Seconds to wait on a locked SQLite table
    --detect-types: int                                                    # SQLite PARSE_DECLTYPES/COLNAMES bitmask
    --cached-statements: int                                               # Statements cached internally per session
    --isolation-level: string@$HARLEQUIN_SQLITE_ISOLATION                  # Legacy SQLite transaction isolation level
    --extension(-e)*: path                                                 # Load SQLite extension from library path
)

# PostgreSQL adapter options
type harlequin-postgres-flags = (
    --host(-h): harlequin-host                                             # PostgreSQL server host or socket directory
    --port(-p): harlequin-pg-port                                          # PostgreSQL TCP port or socket extension
    --dbname(-d): string                                                   # PostgreSQL database name to connect to
    --user(-u -U --username): string@users                                 # PostgreSQL user name to authenticate as
    --password: string                                                     # Password for PostgreSQL authentication
    --passfile: path                                                       # Path to pgpass password file
    --require_auth: string@$HARLEQUIN_PG_AUTH                              # Required server authentication method
    --channel_binding: string@$HARLEQUIN_PG_CHANNEL_BINDING                # TLS channel binding policy
    --connect_timeout: int                                                 # Maximum connection wait time in seconds
    --sslmode: string@$HARLEQUIN_PG_SSLMODES                               # SSL/TLS connection negotiation priority
    --sslcert: path                                                        # Client SSL certificate file path
    --sslkey: harlequin-pg-sslkey                                          # Client SSL secret key path or engine:key
)

# MySQL adapter options
type harlequin-mysql-flags = (
    --host(-h): harlequin-host                                             # MySQL server host name or IP address
    --port(-p): int                                                        # MySQL server TCP port number
    --unix_socket: path                                                    # Path to MySQL Unix domain socket file
    --database(-d -db): string                                             # MySQL database name to connect to
    --user(-u -U --username): string@users                                 # MySQL user name to authenticate as
    --password(--password1): string                                        # Primary MySQL authentication password
    --password2: string                                                    # Second-factor MySQL MFA password
    --password3: string                                                    # Third-factor MySQL MFA password
    --connection_timeout(--connect_timeout): int                           # TCP/Unix socket connection timeout (sec)
    --ssl-ca: path                                                         # SSL Certificate Authority bundle file
    --ssl-cert(--sslcert): path                                            # Client SSL certificate file path
    --ssl-disabled                                                         # Disable SSL/TLS encryption for MySQL
    --ssl-key(--sslkey): path                                              # Client SSL private key file path
    --openid-token-file(--oid): path                                       # File containing MySQL OpenID token
    --pool-size(-n): int                                                   # Concurrent MySQL connection pool size
    --enable-cleartext-plugin                                              # Enable MySQL cleartext auth plug-in
)

# Terminal SQL IDE for DuckDB (default) and pluggable database adapters.
export extern harlequin [
    ...harlequin-core-flags
    ...harlequin-duckdb-flags
    ...conn_str: harlequin-conn                # Connection strings or local DB file paths
]

# Terminal SQL IDE with an explicit database adapter selection.
export extern harlequin [
    (--adapter(-a): harlequin-adapter-name)*   # Database adapter plug-in name (the last opens its options)
    ...harlequin-core-flags
    ...conn_str: harlequin-conn                # Connection strings or local DB file paths
]

# DuckDB adapter connection options.
export extern "harlequin --adapter duckdb" [
    ...harlequin-duckdb-flags
]

# SQLite adapter connection options.
export extern "harlequin --adapter sqlite" [
    ...harlequin-sqlite-flags
]

# PostgreSQL adapter connection options.
export extern "harlequin --adapter postgres" [
    ...harlequin-postgres-flags
]

# MySQL adapter connection options.
export extern "harlequin --adapter mysql" [
    ...harlequin-mysql-flags
]

# ODBC adapter (configured via positional ODBC connection string).
export extern "harlequin --adapter odbc" []

# Result-set selector (`all`, `last`, or integer index).
type hsql-result = [string@$HSQL_RESULTS] | [index: int]

# Headless hsql options
type hsql-core-flags = (
    --command(-c)*: string                                                 # Execute SQL statement (repeatable)
    --file(-f)*: hsql-file-source                                          # Execute SQL from file or `-` for stdin
    --output(-o): path                                                     # Write results to file or directory path
    --format: string@$HSQL_FORMATS                                         # Result output format (default: table)
    --csv                                                                  # Shorthand for --format csv
    --json                                                                 # Shorthand for --format json
    --jsonl                                                                # Shorthand for --format jsonl
    --markdown                                                             # Shorthand for --format markdown
    --vertical(-x)                                                         # Shorthand for --format vertical
    --tuples-only(-t)                                                      # Emit rows only without header or footer
    --no-align(-A)                                                         # Emit unaligned text output
    --no-header                                                            # Omit header row while keeping footer
    --no-footer                                                            # Omit row-count footer
    --null-string: string                                                  # Text rendered for SQL NULL values
    --profile(-P): string@harlequin-profiles.profile                       # Load named profile from config (or None)
    --read-only(-r)                                                        # Connect read-only or fail if unsupported
    --timeout: number                                                      # Cancel query after SECONDS (exit code 4)
    ...harlequin-ssh-flags
    --config-path: path                                                    # Path to Harlequin TOML config file
    --config: string@$HSQL_CONFIG_MODES                                    # Inspect, validate, or initialize config
    --catalog                                                              # List catalog objects below --path
    --catalog-search: string                                               # Search catalog objects matching term
    --path: string                                                         # Dotted catalog scope for --catalog
    --history                                                              # List shared Harlequin/hsql query history
    --history-search: string                                               # Filter logged query history by substring
    --spec                                                                 # Emit CLI and adapter option spec as JSON
    --info                                                                 # Emit versions, config, and capabilities
    --skill                                                                # Emit Markdown Agent Skill for hsql
    --serve: string                                                        # Hold connection open as named session
    --session: string                                                      # Send invocation to named --serve session
    --session-reset                                                        # Reconnect named session and exit
    --session-status                                                       # Poll named session status as JSON
    --queue-timeout: number                                                # Max seconds queued on --serve session
    --idle-timeout: number                                                 # Idle seconds before stopping --serve
    --max-lifetime: number                                                 # Total seconds before stopping --serve
    --limit: int                                                           # Max rows fetched per result set (-1 all)
    --display-rows: int                                                    # Max rows printed in text layouts (-1 all)
    --result: hsql-result                                                  # Which result set(s) to emit
    --on-error: string@$HSQL_ON_ERROR                                      # Statement failure policy (stop/continue)
    --no-write-history                                                     # Do not record run in shared history
    --stats                                                                # Write one-line JSON run summary to stderr
    --color: string@$HSQL_COLORS                                           # ANSI color output policy
    --version                                                              # Print hsql and adapter versions
    --help                                                                 # Show help message and exit
)

# Harlequin headless SQL CLI (default DuckDB adapter).
@at-most-one [--format --csv --json --jsonl --markdown --vertical]
@at-most-one [--config --catalog --catalog-search --history --history-search --spec --info --skill --serve]
@requires [--session-reset --session-status] [--session]
@requires [--queue-timeout --idle-timeout --max-lifetime] [--serve]
export extern hsql [
    ...hsql-core-flags
    ...harlequin-duckdb-flags
    ...conn_str: harlequin-conn                # Connection strings or local DB file paths
]

# Harlequin headless SQL CLI with an explicit database adapter.
@at-most-one [--format --csv --json --jsonl --markdown --vertical]
@at-most-one [--config --catalog --catalog-search --history --history-search --spec --info --skill --serve]
@requires [--session-reset --session-status] [--session]
@requires [--queue-timeout --idle-timeout --max-lifetime] [--serve]
export extern hsql [
    (--adapter(-a): harlequin-adapter-name)*   # Database adapter plug-in name (the last opens its options)
    ...hsql-core-flags
    ...conn_str: harlequin-conn                # Connection strings or local DB file paths
]

export extern "hsql --adapter duckdb" [...harlequin-duckdb-flags]
export extern "hsql --adapter sqlite" [...harlequin-sqlite-flags]
export extern "hsql --adapter postgres" [...harlequin-postgres-flags]
export extern "hsql --adapter mysql" [...harlequin-mysql-flags]
export extern "hsql --adapter odbc" []
