# Completions for usql (universal SQL database CLI), in the completion language.
# Load with `use custom-completions/usql/usql-completions.nu *`.

const USQL_HELP_TOPICS = {
    options: "Command-line options"
    commands: "Backslash meta-commands"
    variables: "Variables, settings, and environment"
}

const USQL_SCHEMES = {
    cockroachdb: "CockroachDB (PostgreSQL wire driver)"
    cratedb: "CrateDB distributed SQL"
    csvq: "CSVQ SQL queries over CSV/TSV files"
    duckdb: "DuckDB analytical database"
    duckdbwasm: "DuckDB WebAssembly driver"
    hdb: "SAP HANA database (hdb://)"
    saphana: "SAP HANA database alias"
    influxdb: "InfluxDB v3 Flight SQL / HTTP driver"
    influxql: "InfluxDB InfluxQL query driver"
    libpq: "PostgreSQL via lib/pq driver"
    pq: "PostgreSQL via lib/pq driver (pq://)"
    memsql: "SingleStore / MemSQL (MySQL wire driver)"
    moderncsqlite: "SQLite 3 pure-Go (modernc) driver"
    mysql: "MySQL / MariaDB database"
    mariadb: "MariaDB database (MySQL driver)"
    pgx: "PostgreSQL via pgx driver"
    postgres: "PostgreSQL database (pgx default)"
    postgresql: "PostgreSQL database alias"
    questdb: "QuestDB time-series database"
    redshift: "Amazon Redshift data warehouse"
    sqlite3: "SQLite 3 CGO database driver"
    sqlite: "SQLite 3 database alias"
    sq: "SQLite 3 short scheme alias"
    sqlite3wasm: "SQLite 3 WebAssembly driver"
    sqlserver: "Microsoft SQL Server"
    mssql: "Microsoft SQL Server alias"
    tidb: "PingCAP TiDB distributed SQL"
    vertica: "OpenText Vertica analytical database"
    vitess: "Vitess horizontal MySQL cluster"
    ydb: "YDB distributed SQL database"
    oracle: "Oracle Database (dburl scheme)"
    clickhouse: "ClickHouse analytical database"
    snowflake: "Snowflake cloud data warehouse"
    bigquery: "Google BigQuery"
    trino: "Trino distributed SQL query engine"
    presto: "Presto distributed SQL query engine"
    athena: "Amazon Athena"
    spanner: "Google Cloud Spanner"
    cassandra: "Apache Cassandra"
    firebird: "Firebird SQL database"
    odbc: "ODBC data source"
    adodb: "OLE DB / ADODB data source"
    file: "Local database file URI"
}

const USQL_HAS_SUPPORT = {
    "cockroachdb-support": "Check CockroachDB driver build support"
    "cratedb-support": "Check CrateDB driver build support"
    "csvq-support": "Check CSVQ driver build support"
    "duckdb-support": "Check DuckDB driver build support"
    "duckdbwasm-support": "Check DuckDB Wasm driver build support"
    "hdb-support": "Check SAP HANA (hdb) driver build support"
    "saphana-support": "Check SAP HANA driver build support"
    "influxdb-support": "Check InfluxDB driver build support"
    "influxql-support": "Check InfluxQL driver build support"
    "libpq-support": "Check PostgreSQL lib/pq driver build support"
    "pq-support": "Check PostgreSQL pq driver build support"
    "memsql-support": "Check SingleStore/MemSQL driver build support"
    "moderncsqlite-support": "Check ModernC SQLite3 driver build support"
    "mysql-support": "Check MySQL driver build support"
    "pgx-support": "Check PostgreSQL pgx driver build support"
    "postgres-support": "Check PostgreSQL driver build support"
    "questdb-support": "Check QuestDB driver build support"
    "redshift-support": "Check Amazon Redshift driver build support"
    "sqlite3-support": "Check SQLite3 CGO driver build support"
    "sqlite3wasm-support": "Check SQLite3 Wasm driver build support"
    "sqlserver-support": "Check Microsoft SQL Server build support"
    "tidb-support": "Check TiDB driver build support"
    "vertica-support": "Check Vertica driver build support"
    "vitess-support": "Check Vitess driver build support"
    "ydb-support": "Check YDB driver build support"
    "oracle-support": "Check Oracle driver build support"
    "clickhouse-support": "Check ClickHouse driver build support"
    "snowflake-support": "Check Snowflake driver build support"
    "bigquery-support": "Check BigQuery driver build support"
    "trino-support": "Check Trino driver build support"
    "odbc-support": "Check ODBC driver build support"
}

const USQL_DUMP_FORMATS = {
    sql: "Write SQL/usql reproduction script with rows (default)"
    json: "Write schema snapshot without rows as JSON"
    yaml: "Write schema snapshot without rows as YAML"
}

const USQL_BOOL = {
    on: "Enable setting"
    off: "Disable setting"
    "true": "Enable setting"
    "false": "Disable setting"
    yes: "Enable setting"
    no: "Disable setting"
    "1": "Enable setting"
    "0": "Disable setting"
}

const USQL_EXPANDED = {
    on: "Enable expanded vertical output"
    off: "Disable expanded vertical output"
    auto: "Use expanded output when wider than terminal"
}

const USQL_PAGER = {
    on: "Use pager when output exceeds terminal"
    off: "Disable external pager"
    always: "Always pipe output through pager"
}

const USQL_FORMATS = {
    aligned: "Standard aligned ASCII/Unicode table"
    asciidoc: "AsciiDoc table markup"
    csv: "Comma-separated values"
    html: "HTML table markup"
    json: "JSON array of objects"
    latex: "LaTeX tabular environment"
    "latex-longtable": "LaTeX longtable environment"
    markdown: "GitHub-flavored Markdown table"
    "troff-ms": "troff -ms table macros"
    unaligned: "Unaligned separator-delimited fields"
    vertical: "MySQL-style vertical \\G record blocks"
    wrapped: "Word-wrapped aligned table"
}

const USQL_HEADER_ALIGN = {
    center: "Center column names (default)"
    left: "Left-align column names"
    right: "Right-align column names"
    column: "Align column names with column data type"
}

const USQL_LINESTYLES = {
    ascii: "Standard ASCII borders"
    "old-ascii": "Legacy PostgreSQL ASCII borders"
    unicode: "Unicode box-drawing borders"
}

const USQL_UNICODE_STYLES = {
    single: "Single-line Unicode box drawing"
    double: "Double-line Unicode box drawing"
}

const USQL_XHEADER_WIDTHS = {
    full: "Full width of expanded record"
    column: "Width of first column"
    page: "Width of terminal screen"
}

const USQL_ECHO_MODES = {
    none: "Do not echo queries (default)"
    errors: "Echo failed statements to stderr"
    queries: "Echo every query sent to database"
    all: "Echo all input lines from scripts"
}

const USQL_ECHO_HIDDEN = {
    on: "Display internal metadata queries"
    off: "Hide internal metadata queries"
    noexec: "Print internal queries without running them"
}

const USQL_PSET_KEYS = [[name description];
    [border "Border style width (0..3)"]
    [columns "Target width for wrapped output"]
    [csv_fieldsep "Field separator for CSV output"]
    [expanded "Expanded output mode (on, off, auto)"]
    [fieldsep "Field separator for unaligned output"]
    [fieldsep_zero "Set unaligned field separator to zero byte"]
    [footer "Display (N rows) table footer"]
    [format "Result output table format"]
    [header_align "Column header alignment (center, left, right, column)"]
    [json_indent "Spaces to indent JSON output (N, on, off)"]
    [linestyle "Border line drawing style (ascii, old-ascii, unicode)"]
    [locale "Locale for numericlocale digit grouping"]
    ["null" "String printed in place of NULL values"]
    [numericlocale "Enable locale-specific digit grouping"]
    [pager "External pager policy (on, off, always)"]
    [pager_min_lines "Minimum lines before starting pager"]
    [recordsep "Record separator for unaligned output"]
    [recordsep_zero "Set unaligned record separator to zero byte"]
    [tableattr "HTML table attributes or longtable column widths"]
    [time "Go time layout or constant for date/time columns"]
    [timezone "Time zone used for timestamptz display"]
    [title "Table title for subsequent query results"]
    [tuples_only "Show table data rows only"]
    [unicode_border_linestyle "Unicode outer border line style"]
    [unicode_column_linestyle "Unicode column separator line style"]
    [unicode_header_linestyle "Unicode header separator line style"]
    [xheader_width "Maximum header width in expanded output"]
]

const USQL_USET_KEYS = [[name description];
    [echo "Echo policy (none, errors, queries, all)"]
    [echo_hidden "Display internal backslash queries (on, off, noexec)"]
    [editor "External editor command for \\e, \\ef, and \\ev"]
    [encoding "Script input encoding for -f and pipes"]
    [fetch_count "Batch size for cursor row fetching (0 = all)"]
    [on_error_stop "Stop batch or script execution on error"]
    [pager "External pager program"]
    [password_command "Shell command supplying connection passwords"]
    [prompt1 "Primary interactive usql prompt"]
    [prompt2 "Continuation prompt for multi-line statements"]
    [prompt3 "Prompt for COPY ... FROM STDIN rows"]
    [quiet "Suppress non-query informational output"]
    [show_host_information "Show server host info upon connecting"]
    [sslmode "Fallback SSL mode (e.g. retry)"]
    [term_graphics "Terminal graphics protocol override"]
]

const USQL_CONFIG_KEYS = {
    "charts.path": "Directory containing \\chart spec files"
    "history.file": "Command history file path"
    "history.size": "Maximum history entries kept in memory"
    "history.file_size": "Maximum history lines saved to disk"
    "history.control": "Colon-separated history filters (ignoreboth, erasedups)"
    "history.ignore": "Colon-separated history ignore patterns"
    "history.extglob": "Enable extglob patterns in history.ignore"
    "editor.vi": "Use vi keybindings in line editor"
    "editor.color": "Enable syntax coloring in line editor"
    "editor.style": "Syntax highlighting color scheme"
    "editor.bindings": "Readline inputrc keybinding line"
}

# Locate usql's config.yaml (--config flag, $USQL_CONFIG, or XDG/macOS config directory).
def usql-resolve-config [explicit?: string]: nothing -> string {
    if ($explicit != null) and not ($explicit | str trim | is-empty) {
        return ($explicit | path expand)
    }
    if ('USQL_CONFIG' in $env) and not ($env.USQL_CONFIG | str trim | is-empty) {
        return ($env.USQL_CONFIG | path expand)
    }
    let xdg_dir = if ('XDG_CONFIG_HOME' in $env) and not ($env.XDG_CONFIG_HOME | is-empty) {
        ($env.XDG_CONFIG_HOME | path expand) | path join 'usql'
    } else {
        '~/.config/usql' | path expand
    }
    let mac_dir = ('~/Library/Application Support/usql' | path expand)
    for dir in [$xdg_dir $mac_dir] {
        for ext in ['config.yaml' 'config.yml'] {
            let candidate = ($dir | path join $ext)
            if ($candidate | path exists) {
                return $candidate
            }
        }
    }
    ''
}

# Read named connections from config.yaml `connections:` and non-sensitive entries from ~/.usqlpass.
@refresh 30sec
def usql-connections [--config: path]: nothing -> table<name: string, description: string> {
    mut rows = []
    let cfg_path = (usql-resolve-config $config)
    if not ($cfg_path | is-empty) and ($cfg_path | path exists) {
        let parsed = try { open $cfg_path } catch { {} }
        if (($parsed | describe) | str starts-with 'record') and ('connections' in $parsed) {
            let conns = $parsed.connections
            if (($conns | describe) | str starts-with 'record') {
                for entry in ($conns | transpose key val) {
                    let vtype = ($entry.val | describe)
                    let desc = if $vtype == 'string' {
                        # Redact any embedded user:password@ credentials in URLs
                        $entry.val | str replace --regex '://([^:/@]+):[^@]*@' '://$1:xxxxx@'
                    } else if ($vtype | str starts-with 'record') {
                        let proto = ($entry.val | get -o protocol | default 'db')
                        let host = ($entry.val | get -o hostname | default ($entry.val | get -o host | default 'localhost'))
                        $"Named ($proto) connection to ($host)"
                    } else {
                        "Named connection from config.yaml"
                    }
                    $rows = ($rows | append {name: $entry.key, description: $desc})
                }
            }
        }
    }

    # Also read legacy ~/.usqlpass (protocol:host:port:dbname:user:pass), redacting password!
    let passfile = if ('USQLPASSFILE' in $env) and not ($env.USQLPASSFILE | is-empty) {
        $env.USQLPASSFILE | path expand
    } else {
        '~/.usqlpass' | path expand
    }
    if ($passfile | path exists) {
        let raw = try { open --raw $passfile } catch { '' }
        for line in ($raw | lines) {
            let s = ($line | str trim)
            if ($s | is-empty) or ($s | str starts-with '#') { continue }
            let parts = (
                $s
                | str replace --all '\\\\' "\u{0001}"
                | str replace --all '\:' "\u{0002}"
                | split row ':'
                | each { str replace --all "\u{0002}" ':' | str replace --all "\u{0001}" '\' }
            )
            if ($parts | length) >= 6 {
                let proto = if $parts.0 == '*' { 'postgres' } else { $parts.0 }
                let host = if $parts.1 == '*' { 'localhost' } else { $parts.1 }
                let port_seg = if ($parts.2 == '*') or ($parts.2 == '') { '' } else { $":($parts.2)" }
                let db_seg = if ($parts.3 == '*') or ($parts.3 == '') { '' } else { $"/($parts.3)" }
                let user_seg = if ($parts.4 == '*') or ($parts.4 == '') { '' } else { $"($parts.4)@" }
                let uri = $"($proto)://($user_seg)($host)($port_seg)($db_seg)"
                $rows = ($rows | append {name: $uri, description: "From ~/.usqlpass"})
            }
        }
    }
    $rows | uniq-by name
}

# Universal DSN: scheme://rest URI, opaque file scheme (sq::memory:), named connection, or file.
type usql-dsn = [scheme: string@$USQL_SCHEMES "://" (rest: text)?]
    | [scheme: string@[sqlite3 sqlite sq moderncsqlite duckdb csvq file] ":" rest: text]
    | string@usql-connections.name
    | path
    | string

# Structured --pset(-P) option VAR[=ARG].
type usql-pset = [
    param: string@$USQL_PSET_KEYS.name(name: border) ("=" style: int)?
    | param: string@$USQL_PSET_KEYS.name(name: columns) ("=" cols: int)?
    | param: string@$USQL_PSET_KEYS.name(name: csv_fieldsep) ("=" sep: string)?
    | param: string@$USQL_PSET_KEYS.name(name: expanded) ("=" mode: string@$USQL_EXPANDED)?
    | param: string@$USQL_PSET_KEYS.name(name: fieldsep) ("=" sep: string)?
    | param: string@$USQL_PSET_KEYS.name(name: fieldsep_zero) ("=" state: string@$USQL_BOOL)?
    | param: string@$USQL_PSET_KEYS.name(name: footer) ("=" state: string@$USQL_BOOL)?
    | param: string@$USQL_PSET_KEYS.name(name: format) ("=" fmt: string@$USQL_FORMATS)?
    | param: string@$USQL_PSET_KEYS.name(name: header_align) ("=" align: string@$USQL_HEADER_ALIGN)?
    | param: string@$USQL_PSET_KEYS.name(name: json_indent) ("=" (spaces: int | state: string@$USQL_BOOL))?
    | param: string@$USQL_PSET_KEYS.name(name: linestyle) ("=" style: string@$USQL_LINESTYLES)?
    | param: string@$USQL_PSET_KEYS.name(name: locale) ("=" loc: string)?
    | param: string@$USQL_PSET_KEYS.name(name: "null") ("=" null_str: string)?
    | param: string@$USQL_PSET_KEYS.name(name: numericlocale) ("=" state: string@$USQL_BOOL)?
    | param: string@$USQL_PSET_KEYS.name(name: pager) ("=" mode: string@$USQL_PAGER)?
    | param: string@$USQL_PSET_KEYS.name(name: pager_min_lines) ("=" lines: int)?
    | param: string@$USQL_PSET_KEYS.name(name: recordsep) ("=" sep: string)?
    | param: string@$USQL_PSET_KEYS.name(name: recordsep_zero) ("=" state: string@$USQL_BOOL)?
    | param: string@$USQL_PSET_KEYS.name(name: tableattr) ("=" attrs: string)?
    | param: string@$USQL_PSET_KEYS.name(name: time) ("=" layout: string)?
    | param: string@$USQL_PSET_KEYS.name(name: timezone) ("=" tz: string)?
    | param: string@$USQL_PSET_KEYS.name(name: title) ("=" title: string)?
    | param: string@$USQL_PSET_KEYS.name(name: tuples_only) ("=" state: string@$USQL_BOOL)?
    | param: string@$USQL_PSET_KEYS.name(name: unicode_border_linestyle) ("=" style: string@$USQL_UNICODE_STYLES)?
    | param: string@$USQL_PSET_KEYS.name(name: unicode_column_linestyle) ("=" style: string@$USQL_UNICODE_STYLES)?
    | param: string@$USQL_PSET_KEYS.name(name: unicode_header_linestyle) ("=" style: string@$USQL_UNICODE_STYLES)?
    | param: string@$USQL_PSET_KEYS.name(name: xheader_width) ("=" (width: string@$USQL_XHEADER_WIDTHS | cols: int))?
]

# Structured --uset(-U) application setting NAME[=VALUE].
type usql-uset = [
    setting: string@$USQL_USET_KEYS.name(name: echo) ("=" mode: string@$USQL_ECHO_MODES)?
    | setting: string@$USQL_USET_KEYS.name(name: echo_hidden) ("=" mode: string@$USQL_ECHO_HIDDEN)?
    | setting: string@$USQL_USET_KEYS.name(name: editor) ("=" cmd: string)?
    | setting: string@$USQL_USET_KEYS.name(name: encoding) ("=" enc: string)?
    | setting: string@$USQL_USET_KEYS.name(name: fetch_count) ("=" rows: int)?
    | setting: string@$USQL_USET_KEYS.name(name: on_error_stop) ("=" state: string@$USQL_BOOL)?
    | setting: string@$USQL_USET_KEYS.name(name: pager) ("=" cmd: string)?
    | setting: string@$USQL_USET_KEYS.name(name: password_command) ("=" cmd: string)?
    | setting: string@$USQL_USET_KEYS.name(name: prompt1) ("=" fmt: string)?
    | setting: string@$USQL_USET_KEYS.name(name: prompt2) ("=" fmt: string)?
    | setting: string@$USQL_USET_KEYS.name(name: prompt3) ("=" fmt: string)?
    | setting: string@$USQL_USET_KEYS.name(name: quiet) ("=" state: string@$USQL_BOOL)?
    | setting: string@$USQL_USET_KEYS.name(name: show_host_information) ("=" state: string@$USQL_BOOL)?
    | setting: string@$USQL_USET_KEYS.name(name: sslmode) ("=" mode: string)?
    | setting: string@$USQL_USET_KEYS.name(name: term_graphics) ("=" mode: string)?
]

# Structured --set(-v) script variable NAME[=VALUE].
type usql-var = [name: string ("=" value: string)?]

# Structured --cset(-N) named connection assignment NAME=DSN (or NAME to remove).
type usql-cset = [name: string ("=" dsn: usql-dsn)?]

# Structured --option(-O) SECTION.NAME[=VALUE] assignment.
type usql-option = [
    key: string@$USQL_CONFIG_KEYS ("=" value: string)?
    | "print." pset: usql-pset
    | "usql." uset: usql-uset
    | "vars." var: usql-var
    | "connections." conn: usql-cset
    | "env." env_name: string@env ("=" value: string)?
    | section: string@[charts history editor env] "." key: string ("=" value: string)?
]

# Shared usql CLI options
type usql-common-flags = (
    --command(-c)*: string # Run single SQL or internal command and exit
    --file(-f)*: path # Execute commands from file, then exit
    --list(-l) # List available databases, then exit
    --set(-v --variable)*: usql-var # Set script variable NAME to VALUE
    --option(-O)*: usql-option # Set config option SECTION.NAME to VALUE
    --uset(-U)*: usql-uset # Set usql application setting NAME to VALUE
    --cset(-N)*: usql-cset # Set named connection NAME to DSN
    --config: path # Path to usql YAML configuration file
    --version(-V) # Output version information, then exit
    --no-init(-X --no-rc) # Do not execute initialization scripts
    --single-transaction(-1) # Execute non-interactive run as one transaction
    --help(-?)[=]: string@$USQL_HELP_TOPICS # Show help topic, then exit
    --echo-all(-a) # Echo all input from script
    --echo-errors(-b) # Echo failed commands to stderr
    --echo-queries(-e) # Echo commands sent to server
    --echo-hidden(-E) # Display queries generated by internal commands
    --output(-o --out): path # Send query results to file
    --quiet(-q) # Run quietly (no messages, only query output)
    --no-align(-A) # Unaligned table output mode
    --csv(-C) # CSV table output mode
    --field-separator(-F): string # Field separator for unaligned and CSV output
    --vertical(-G) # Vertical record output mode
    --html(-H) # HTML table output mode
    --json(-J) # JSON output mode
    --markdown(-M) # Markdown table output mode
    --pset(-P)*: usql-pset # Set printing option VAR to ARG (see \pset)
    --record-separator(-R): string # Record separator for unaligned and CSV output
    --tuples-only(-t) # Print rows only
    --table-attr(-T): string # Set HTML table tag attributes
    --expanded(-x) # Turn on expanded table output
    --field-separator-zero(-z) # Set field separator to zero byte
    --record-separator-zero(-0) # Set record separator to zero byte
    --no-password(-w) # Never prompt for password
    --password(-W) # Force password prompt before connecting
    --dump # Write database as script or schema snapshot and exit
    --format: string@$USQL_DUMP_FORMATS # Dump output format (sql, json, yaml)
    --target: string@$USQL_SCHEMES # Target database dialect for --dump
    --schema-only # Dump schema definitions without rows
    --data-only # Dump table rows without schema definitions
    --schema*: string # Dump schemas matching pattern
    --exclude-schema*: string # Exclude schemas matching pattern from dump
    --table*: string # Dump tables matching pattern
    --exclude-table*: string # Exclude tables matching pattern from dump
    --allow-lossy # Allow narrower target column types in dump
    --allow-text # Allow text fallback for unsupported types in dump
    --restrict-key: string # Key for \restrict line in dump output
)

# Universal command-line interface for SQL databases (positional DSN)
@at-most-one [--no-password --password]
@at-most-one [--schema-only --data-only]
@at-most-one [--dump --command]
@at-most-one [--dump --file]
@at-most-one [--dump --list]
@at-most-one [--dump --single-transaction]
@requires [--format --target --schema-only --data-only --schema --exclude-schema --table --exclude-table --allow-lossy --allow-text --restrict-key] [--dump]
@example "Connect to a specific database" "usql <sqlserver_mysql_postgres_sqlite3>://<username>:<password>@<host>:<port>/<database_name>"
@example "Execute commands from a file" "usql -f <path_to_query_sql>"
@example "Execute a specific SQL command" 'usql -c "<sql_command>"'
export extern usql [
    ...usql-common-flags
    dsn?: usql-dsn # Database URL, named connection, or database file
]

# Universal command-line interface for SQL databases (--dbname / -d flag)
@at-most-one [--no-password --password]
@at-most-one [--schema-only --data-only]
@at-most-one [--dump --command]
@at-most-one [--dump --file]
@at-most-one [--dump --list]
@at-most-one [--dump --single-transaction]
@requires [--format --target --schema-only --data-only --schema --exclude-schema --table --exclude-table --allow-lossy --allow-text --restrict-key] [--dump]
export extern usql [
    ...usql-common-flags
    (--dbname(-d): usql-dsn) # Database URL or connection name to connect to
]

# Query whether usql was built with a specific database driver (--has-<driver>-support)
export extern usql [
    (--has-<driver>: string@$USQL_HAS_SUPPORT) # Check if database driver is compiled in
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
