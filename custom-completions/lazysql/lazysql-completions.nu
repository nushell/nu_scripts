# Completions for lazysql (cross-platform TUI database management tool).
# Load with `use custom-completions/lazysql/lazysql-completions.nu *`.

const LAZYSQL_LOG_LEVELS = {
    debug: "Verbose debug and performance operation logs"
    info: "Standard operational log messages (default)"
    warn: "Warning conditions and recoverable issues"
    error: "Error conditions only"
}

const LAZYSQL_THEME_PRESETS = {
    default: "Terminal-native LazySQL color palette"
    light: "GitHub-inspired light background palette"
    dracula: "Dracula dark purple color scheme"
    gruvbox-dark: "Gruvbox medium-contrast warm dark palette"
    solarized-light: "Solarized warm light color palette"
    nord: "Nord arctic bluish dark color palette"
    tokyo-night: "Tokyo Night dark blue color palette"
    catppuccin-mocha: "Catppuccin Mocha pastel dark palette"
}

const LAZYSQL_DEFAULT_HOSTS = {
    localhost: "Local database host"
    "127.0.0.1": "IPv4 loopback database host"
}

const LAZYSQL_NET_SCHEMES = {
    "postgres://": "PostgreSQL connection URL"
    "postgresql://": "PostgreSQL connection URL"
    "pgsql://": "PostgreSQL alias connection URL"
    "mysql://": "MySQL connection URL"
    "mariadb://": "MariaDB connection URL"
    "sqlserver://": "Microsoft SQL Server connection URL"
    "mssql://": "Microsoft SQL Server alias URL"
    "clickhouse://": "ClickHouse native/HTTP connection URL"
}

const LAZYSQL_FILE_SCHEMES = {
    "sqlite3://": "SQLite 3 file connection URL"
    "sqlite://": "SQLite alias connection URL"
    "file:": "SQLite URI filename (file:path?mode=ro)"
}

# Walk up from `$env.PWD` to find `.lazysql.toml`, stopping at `.git` per `app/config.go`.
def lazysql-find-local-config []: nothing -> string {
    mut dir = $env.PWD
    loop {
        let candidate = ($dir | path join ".lazysql.toml")
        if ($candidate | path exists) and (($candidate | path type) == "file") {
            return $candidate
        }
        if (($dir | path join ".git") | path exists) {
            return ""
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            break
        }
        $dir = $parent
    }
    ""
}

# Expand `${env:VAR}` placeholders as `app/config.go:expandEnvVars` does.
def lazysql-expand-env [raw: string]: nothing -> string {
    $raw | str replace --all --regex '\$\{env:([A-Za-z_][A-Za-z0-9_]*)\}' {|var_name|
        $env | get -o $var_name | default "" | into string
    }
}

# Strip inline `user:password@` credentials before displaying a URL in descriptions.
def lazysql-redact-url [url: string]: nothing -> string {
    $url | str replace --regex '^([A-Za-z][A-Za-z0-9+.-]*://[^/\s:@]+:)[^@\s/]+@' '${1}***@'
}

# Saved `[[database]]` connections from `.lazysql.toml` or `$XDG_CONFIG_HOME/lazysql/config.toml`.
@refresh 10sec --watch [.lazysql.toml]
def lazysql-connections [--config: path]: nothing -> table<name: string, url: string, provider: string, description: string> {
    let home = ($env.HOME? | default $nu.home-dir)
    let xdg = ($env.XDG_CONFIG_HOME? | default "" | str trim)
    let global_cfg = if $config != null {
        ($config | into string)
    } else if $xdg != "" {
        ($xdg | path join "lazysql" "config.toml")
    } else {
        ($home | path join ".config" "lazysql" "config.toml")
    }
    let local_cfg = (lazysql-find-local-config)

    let global_doc = if ($global_cfg | path exists) and (($global_cfg | path type) == "file") {
        try { lazysql-expand-env (open --raw $global_cfg) | from toml } catch { {} }
    } else {
        {}
    }
    let local_doc = if $local_cfg != "" {
        try { lazysql-expand-env (open --raw $local_cfg) | from toml } catch { {} }
    } else {
        {}
    }

    # In app/config.go:mergeValues, local `[[database]]` replaces global `[[database]]`.
    let has_local_db = (($local_doc | columns) | any {|c| $c == "database" })
    let dbs = if $has_local_db {
        ($local_doc | get -o database | default [])
    } else {
        ($global_doc | get -o database | default [])
    }
    let theme_preset = (
        $local_doc
        | get -o theme.Preset
        | default ($global_doc | get -o theme.Preset | default "")
        | into string
    )

    $dbs
    | each {|conn|
        let name = ($conn | get -o Name | default "" | into string)
        let provider = ($conn | get -o Provider | default "" | into string)
        let raw_url = ($conn | get -o URL | default "" | into string)
        let host = ($conn | get -o Hostname | default "" | into string)
        let port = ($conn | get -o Port | default "" | into string)
        let db_name = ($conn | get -o DBName | default "" | into string)
        let user = ($conn | get -o Username | default "" | into string)
        let ro = ($conn | get -o ReadOnly | default false)

        let synth_url = if $raw_url != "" {
            $raw_url
        } else if $provider == "sqlserver" and $host != "" {
            let auth = if $user != "" { $"($user)@" } else { "" }
            let port_part = if $port != "" { $":($port)" } else { "" }
            let db_part = if $db_name != "" { $"?database=($db_name)" } else { "" }
            $"sqlserver://($auth)($host)($port_part)($db_part)"
        } else {
            ""
        }

        let safe_target = if $synth_url != "" {
            (lazysql-redact-url $synth_url)
        } else if $host != "" {
            $"($host)(if $port != '' { $':($port)' } else { '' })(if $db_name != '' { $'/($db_name)' } else { '' })"
        } else {
            ""
        }
        let ro_tag = if $ro == true { ", read-only" } else { "" }
        let theme_tag = if $theme_preset != "" and ($theme_preset | str lowercase) in ($LAZYSQL_THEME_PRESETS | columns) {
            $", theme: ($theme_preset)"
        } else {
            ""
        }
        let label_provider = if $provider != "" { $provider } else { "db" }
        let desc = if $safe_target != "" {
            $"($label_provider): ($safe_target)($ro_tag)($theme_tag)"
        } else {
            $"($label_provider) saved connection($ro_tag)($theme_tag)"
        }
        {
            name: $name
            url: (if $synth_url != "" { (lazysql-redact-url $synth_url) } else { $name })
            provider: $provider
            description: $desc
        }
    }
    | where {|r| $r.name != "" or $r.url != "" }
}

# Database DSN URL supported by LazySQL (`xo/dburl` + SQLite driver).
type lazysql-dsn = [
    scheme: string@$LAZYSQL_NET_SCHEMES
    (user: string@users (":" pass: text)? "@")?
    host: oneof<string@hosts, string@$LAZYSQL_DEFAULT_HOSTS, string>
    (":" port: int)?
    ("/" db_path: text)?
    ("?" query: text)?
] | [
    scheme: string@$LAZYSQL_FILE_SCHEMES file: path
]

# Connection target: saved connection name, saved URL, DSN URL, or SQLite file.
type lazysql-target = string@lazysql-connections.name | string@lazysql-connections.url | lazysql-dsn | path

# Cross-platform TUI database management tool (omit URL for connection picker).
@options-first
export extern lazysql [
    --config(-config): path                                 # TOML configuration file to load
    --loglevel(-loglevel): string@$LAZYSQL_LOG_LEVELS       # Structured log verbosity level
    --logfile(-logfile): path                               # File path to append JSON logs to
    --read-only(-read-only)[=]: bool                        # Block mutating SQL statements
    --no-telemetry(-no-telemetry)[=]: bool                  # Disable telemetry and its disclosure
    --version(-version)[=]: bool                            # Print LazySQL version and exit
    --help(-h -help)                                        # Show usage help and exit
    connection_url?: lazysql-target                                             # Database DSN URL, file, or saved name
]
