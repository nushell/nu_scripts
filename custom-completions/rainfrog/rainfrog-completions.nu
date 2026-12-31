# Completions for rainfrog (TUI database management tool for Postgres/MySQL/SQLite/Oracle/DuckDB).
# Load with `use custom-completions/rainfrog/rainfrog-completions.nu *`.

const RAINFROG_DRIVERS = {
    postgres: "PostgreSQL database driver"
    postgresql: "PostgreSQL database driver (alias)"
    mysql: "MySQL and MariaDB database driver"
    sqlite: "SQLite 3 embedded database driver"
    oracle: "Oracle database driver"
    duckdb: "DuckDB analytical database driver"
}

const RAINFROG_SUBCOMMANDS = {
    edit: "Edit rainfrog_config.toml in $EDITOR"
    help: "Print help for rainfrog or a subcommand"
}

const RAINFROG_DEFAULT_HOSTS = {
    localhost: "Local database host"
    "127.0.0.1": "IPv4 loopback database host"
}

const RAINFROG_NET_SCHEMES = {
    "postgres://": "PostgreSQL connection URL"
    "postgresql://": "PostgreSQL connection URL"
    "mysql://": "MySQL connection URL"
    "oracle://": "Oracle connection URL"
}

const RAINFROG_JDBC_NET_SCHEMES = {
    "jdbc:postgresql://": "JDBC PostgreSQL connection URL"
    "jdbc:postgres://": "JDBC PostgreSQL connection URL"
    "jdbc:mysql://": "JDBC MySQL connection URL"
    "jdbc:mysql:loadbalance://": "JDBC MySQL load-balanced URL"
    "jdbc:oracle:thin:@": "JDBC Oracle Thin connection URL"
    "jdbc:oracle:oci:@": "JDBC Oracle OCI connection URL"
}

const RAINFROG_FILE_SCHEMES = {
    "sqlite://": "SQLite file or memory URL"
    "duckdb://": "DuckDB database file URL"
    "jdbc:sqlite:": "JDBC SQLite file path or URL"
    "jdbc:duckdb:": "JDBC DuckDB file path"
}

# Locate `rainfrog_config.toml` via `$RAINFROG_CONFIG`, `$XDG_CONFIG_HOME`, or platform defaults.
def rainfrog-discover-configs []: nothing -> list<string> {
    let rf_env = ($env.RAINFROG_CONFIG? | default "" | str trim)
    let env_candidates = if $rf_env != "" {
        if ($rf_env | path exists) and (($rf_env | path type) == "file") {
            [$rf_env]
        } else {
            [($rf_env | path join "rainfrog_config.toml")]
        }
    } else {
        []
    }
    let home = ($env.HOME? | default $nu.home-dir)
    let xdg = ($env.XDG_CONFIG_HOME? | default "" | str trim)
    let xdg_dir = if $xdg != "" {
        ($xdg | path join "rainfrog")
    } else {
        ($home | path join ".config" "rainfrog")
    }
    [
        ...$env_candidates
        ($xdg_dir | path join "rainfrog_config.toml")
        ($home | path join "Library" "Application Support" "dev.rainfrog.rainfrog" "rainfrog_config.toml")
        ($env.PWD | path join ".config" "rainfrog_config.toml")
    ]
    | uniq
    | where {|p| ($p | path exists) and (($p | path type) == "file") }
}

def rainfrog-redact-url [url: string]: nothing -> string {
    $url | str replace --regex '^((?:jdbc:)?[A-Za-z0-9+.:-]+://[^/\s:@]+:)[^@\s/]+@' '${1}***@'
}

def rainfrog-parse-raw-entries []: nothing -> list<record<name: string, driver: string, url: string, host: string, port: int, database: string, username: string, description: string>> {
    let cfg_path = (rainfrog-discover-configs | first | default "")
    if $cfg_path == "" {
        return []
    }
    let doc = try { open --raw $cfg_path | from toml } catch { {} }
    let dbs = ($doc | get -o db | default {})
    $dbs
    | transpose name entry
    | each {|row|
        let raw_driver = ($row.entry | get -o driver | default "" | into string | str lowercase)
        let norm_driver = if $raw_driver == "postgresql" { "postgres" } else { $raw_driver }
        let is_default = ($row.entry | get -o default | default false)
        let def_tag = if $is_default == true { ", default" } else { "" }

        let raw_conn = ($row.entry | get -o connection_string | default "" | into string)
        let host = ($row.entry | get -o host | default "" | into string)
        let port_val = try { $row.entry | get -o port | default 0 | into int } catch { 0 }
        let database = ($row.entry | get -o database | default "" | into string)
        let username = ($row.entry | get -o username | default "" | into string)

        if $raw_conn != "" {
            let safe_url = (rainfrog-redact-url $raw_conn)
            let parsed = (
                $safe_url
                | parse --regex '^(?:jdbc:)?[A-Za-z0-9+.-]+://(?:(?<u_user>[^@/:]+)(?::[^@/]*)?@)?(?://)?(?<u_host>[^:/?#]+)?(?::(?<u_port>\d+))?(?:/(?<u_db>[^?#]*))?'
            )
            let p_user = if ($parsed | is-not-empty) { $parsed.0.u_user? | default "" } else { "" }
            let p_host = if ($parsed | is-not-empty) { $parsed.0.u_host? | default "" } else { "" }
            let p_port = if ($parsed | is-not-empty) {
                try { $parsed.0.u_port? | default "0" | into int } catch { 0 }
            } else {
                0
            }
            let p_db = if ($parsed | is-not-empty) { $parsed.0.u_db? | default "" } else { "" }
            {
                name: $row.name
                driver: $norm_driver
                url: $safe_url
                host: $p_host
                port: $p_port
                database: $p_db
                username: $p_user
                description: $"($row.name) \(($norm_driver)($def_tag)\)"
            }
        } else {
            let synth_url = match $norm_driver {
                "postgres" => $"postgresql://($username)@($host):($port_val)/($database)"
                "mysql" => $"mysql://($username)@($host):($port_val)/($database)"
                "oracle" => $"jdbc:oracle:thin:($username)@//($host):($port_val)/($database)"
                _ => ""
            }
            {
                name: $row.name
                driver: $norm_driver
                url: $synth_url
                host: $host
                port: $port_val
                database: $database
                username: $username
                description: $"($row.name) \(($norm_driver): ($host):($port_val)/($database)($def_tag)\)"
            }
        }
    }
}

# Saved `[db.<name>]` connections from `rainfrog_config.toml`, joined across CLI flags.
@refresh 10sec
def rainfrog-connections []: nothing -> table<name: string, driver: string, url: string, host: string, database: string, username: string, description: string> {
    let base = (
        rainfrog-parse-raw-entries
        | select name driver url host database username description
    )
    let pg_aliases = (
        $base
        | where driver == "postgres"
        | update driver "postgresql"
    )
    $base | append $pg_aliases
}

# Saved connection TCP ports from `rainfrog_config.toml`, joined with driver/host/database.
@refresh 10sec
def rainfrog-ports []: nothing -> table<driver: string, host: string, database: string, username: string, port: int, description: string> {
    let base = (
        rainfrog-parse-raw-entries
        | where port > 0
        | select driver host database username port description
    )
    let pg_aliases = (
        $base
        | where driver == "postgres"
        | update driver "postgresql"
    )
    $base | append $pg_aliases
}

type rainfrog-host = string@rainfrog-connections.host | string@hosts | string@$RAINFROG_DEFAULT_HOSTS | string
type rainfrog-username = string@rainfrog-connections.username | string@users | string
type rainfrog-port = int@rainfrog-ports.port | int
type rainfrog-database = string@rainfrog-connections.database | path | string

# Connection URL, JDBC URL, saved connection URL, or `.sqlite`/`.duckdb` path.
type rainfrog-url = string@rainfrog-connections.url | [
    scheme: string@$RAINFROG_NET_SCHEMES
    (user: string@users (":" pass: text)? "@")?
    ("//")?
    (host: rainfrog-host)?
    (":" port: int)?
    ("/" db_path: text)?
] | [
    prefix: string@$RAINFROG_JDBC_NET_SCHEMES
    ("//")?
    host: rainfrog-host
    (":" port: int)?
    ("/" db_path: text)?
] | [
    scheme: string@$RAINFROG_FILE_SCHEMES file: path
] | path

# Database management TUI for Postgres, MySQL, SQLite, Oracle, and DuckDB.
@at-most-one [--url --host]
@at-most-one [--url --port]
@at-most-one [--url --database]
@at-most-one [--reenter-password --url]
@at-most-one [--reenter-password --driver]
@at-most-one [--reenter-password --username]
@at-most-one [--reenter-password --password]
@at-most-one [--reenter-password --host]
@at-most-one [--reenter-password --port]
@at-most-one [--reenter-password --database]
export extern rainfrog [
    --mouse(-M): bool                                                           # Enable or disable TUI mouse event handling
    --url(-u): rainfrog-url                                                     # Full database URL, JDBC URL, or DB file
    --username: rainfrog-username                                               # Username for database authentication
    --password: string                                                          # Password for database authentication
    --reenter-password(-R)                                                      # Re-enter keyring password for saved DB
    --host: rainfrog-host                                                       # Host name or IP for database connection
    --port: rainfrog-port                                                       # TCP port for database connection
    --database: rainfrog-database                                               # Database name or SQLite/DuckDB file path
    --driver: string@$RAINFROG_DRIVERS                                          # Explicit database driver selection
    --enable-cleartext-plugin                                                   # Enable MySQL cleartext auth plug-in
    --ssl-required                                                              # Require SSL/TLS (Postgres, MySQL, Oracle)
    --help(-h)                                                                  # Print help information and exit
    --version(-V)                                                               # Print version and directory paths
]

# Edit rainfrog_config.toml in $EDITOR (creating default config if missing).
export extern "rainfrog edit" [
    --help(-h)                                                                  # Print help for edit subcommand
]

# Print help information for rainfrog or a subcommand.
export extern "rainfrog help" [
    subcommand?: string@$RAINFROG_SUBCOMMANDS                                   # Subcommand to display help for
]
