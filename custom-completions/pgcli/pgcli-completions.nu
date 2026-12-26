# Completions for pgcli (PostgreSQL CLI with auto-completion), in the completion language.
# Load with `use custom-completions/pgcli/pgcli-completions.nu *`.

const PGCLI_URI_SCHEMES = {
    postgres: "PostgreSQL connection URI"
    postgresql: "PostgreSQL connection URI"
}

const PGCLI_WARN_LEVELS = {
    all: "Warn on all destructive queries including UPDATE"
    moderate: "Warn on DROP, DELETE, TRUNCATE, ALTER, unconditional UPDATE"
    off: "Disable destructive query warnings"
    "true": "Enable all destructive query warnings"
    "false": "Disable destructive query warnings"
    drop: "Warn before DROP statements"
    shutdown: "Warn before SHUTDOWN statements"
    delete: "Warn before DELETE statements"
    truncate: "Warn before TRUNCATE statements"
    alter: "Warn before ALTER statements"
    unconditional_update: "Warn before UPDATE statements without WHERE"
    update: "Warn before all UPDATE statements"
}

# Split a ~/.pgpass line respecting backslash-escaped colons; drops password field.
def pgcli-parse-pgpass-line [line: string]: nothing -> list<string> {
    let trimmed = ($line | str trim)
    if ($trimmed | is-empty) or ($trimmed | str starts-with '#') {
        return []
    }
    let parts = (
        $trimmed
        | str replace --all '\\\\' "\u{0001}"
        | str replace --all '\:' "\u{0002}"
        | split row ':'
        | each { str replace --all "\u{0002}" ':' | str replace --all "\u{0001}" '\' }
    )
    if ($parts | length) < 5 { [] } else { $parts | first 4 }
}

# Read non-sensitive host, port, dbname, and user entries from ~/.pgpass or $PGPASSFILE.
@refresh 30sec
def pgcli-pgpass-entries []: nothing -> table<host: string, port: string, dbname: string, user: string> {
    let passfile = if ('PGPASSFILE' in $env) and not ($env.PGPASSFILE | is-empty) {
        $env.PGPASSFILE | path expand
    } else {
        '~/.pgpass' | path expand
    }
    if not ($passfile | path exists) {
        return []
    }
    try { open --raw $passfile } catch { return [] }
    | lines
    | each {|line| pgcli-parse-pgpass-line $line }
    | where ($it | length) == 4
    | each {|f| {host: $f.0, port: $f.1, dbname: $f.2, user: $f.3} }
}

# Parse ~/.pg_service.conf ($PGSERVICEFILE / $PGSYSCONFDIR) sections and non-password settings.
@refresh 30sec
def pgcli-service-entries []: nothing -> table<name: string, host: string, port: string, dbname: string, user: string, description: string> {
    mut files = []
    if ('PGSERVICEFILE' in $env) and not ($env.PGSERVICEFILE | is-empty) {
        $files = ($files | append ($env.PGSERVICEFILE | path expand))
    } else {
        $files = ($files | append ('~/.pg_service.conf' | path expand))
    }
    if ('PGSYSCONFDIR' in $env) and not ($env.PGSYSCONFDIR | is-empty) {
        $files = ($files | append (($env.PGSYSCONFDIR | path expand) | path join '.pg_service.conf'))
        $files = ($files | append (($env.PGSYSCONFDIR | path expand) | path join 'pg_service.conf'))
    }
    mut rows = []
    for file in ($files | uniq) {
        if not ($file | path exists) { continue }
        let raw = try { open --raw $file } catch { continue }
        mut cur = ''
        mut host = ''
        mut port = ''
        mut dbname = ''
        mut user = ''
        for line in ($raw | lines) {
            let s = ($line | str trim)
            if ($s | is-empty) or ($s | str starts-with '#') or ($s | str starts-with ';') {
                continue
            }
            if ($s | str starts-with '[') and ($s | str ends-with ']') {
                if not ($cur | is-empty) {
                    let summary = ([$host $port $dbname $user] | where $it != '' | str join ':')
                    let desc = if ($summary | is-empty) { "pg_service.conf entry" } else { $"pg_service ($summary)" }
                    $rows = ($rows | append {name: $cur, host: $host, port: $port, dbname: $dbname, user: $user, description: $desc})
                }
                $cur = ($s | str substring 1..<-1 | str trim)
                $host = ''
                $port = ''
                $dbname = ''
                $user = ''
            } else if not ($cur | is-empty) and ('=' in $s) {
                let kv = ($s | split row --number 2 '=')
                let k = ($kv.0 | str trim)
                let v = ($kv.1 | str trim)
                if $k == 'host' { $host = $v }
                if $k == 'port' { $port = $v }
                if $k == 'dbname' { $dbname = $v }
                if $k == 'user' { $user = $v }
            }
        }
        if not ($cur | is-empty) {
            let summary = ([$host $port $dbname $user] | where $it != '' | str join ':')
            let desc = if ($summary | is-empty) { "pg_service.conf entry" } else { $"pg_service ($summary)" }
            $rows = ($rows | append {name: $cur, host: $host, port: $port, dbname: $dbname, user: $user, description: $desc})
        }
    }
    $rows | uniq-by name
}

# Resolve pgclirc config paths (--pgclirc flag, $PGCLIRC, $XDG_CONFIG_HOME/pgcli/config, ~/.config/pgcli/config, ~/.pgclirc).
def pgcli-config-files [explicit?: string]: nothing -> list<string> {
    if ($explicit != null) and not ($explicit | str trim | is-empty) {
        return [($explicit | path expand)]
    }
    if ('PGCLIRC' in $env) and not ($env.PGCLIRC | str trim | is-empty) {
        return [($env.PGCLIRC | path expand)]
    }
    let xdg_cfg = if ('XDG_CONFIG_HOME' in $env) and not ($env.XDG_CONFIG_HOME | is-empty) {
        ($env.XDG_CONFIG_HOME | path expand) | path join 'pgcli' 'config'
    } else {
        '~/.config/pgcli/config' | path expand
    }
    [$xdg_cfg ('~/.config/pgcli/config' | path expand) ('~/.pgclirc' | path expand)] | uniq
}

# Read [alias_dsn] entries from pgcli config ($XDG_CONFIG_HOME/pgcli/config or --pgclirc).
@refresh 30sec
def pgcli-dsn-aliases [--pgclirc: path]: nothing -> table<name: string, description: string> {
    mut rows = []
    for file in (pgcli-config-files $pgclirc) {
        if not ($file | path exists) { continue }
        let raw = try { open --raw $file } catch { continue }
        mut in_alias = false
        for line in ($raw | lines) {
            let s = ($line | str trim)
            if ($s | is-empty) or ($s | str starts-with '#') or ($s | str starts-with ';') {
                continue
            }
            if ($s | str starts-with '[') and ($s | str ends-with ']') {
                let sec = ($s | str replace --regex '^\[+\s*' '' | str replace --regex '\s*\]+$' '')
                $in_alias = ($sec == 'alias_dsn')
            } else if $in_alias and ('=' in $s) {
                let kv = ($s | split row --number 2 '=')
                let key = ($kv.0 | str trim | str trim --char '"' | str trim --char "'")
                let val = ($kv.1 | str trim | str trim --char '"' | str trim --char "'")
                let redacted = ($val | str replace --regex '://([^:/@]+):[^@]*@' '://$1:xxxxx@')
                if not ($key | is-empty) {
                    $rows = ($rows | append {name: $key, description: $redacted})
                }
            }
        }
        if not ($rows | is-empty) { break }
    }
    $rows | uniq-by name
}

# Known PostgreSQL hosts from ~/.pgpass and ~/.pg_service.conf.
@refresh 30sec
def pgcli-hosts []: nothing -> table<host: string, description: string> {
    let from_pass = (pgcli-pgpass-entries | where host != '*' and host != '' | each {|r| {host: $r.host, description: "From pgpass"} })
    let from_svc = (pgcli-service-entries | where host != '' | each {|r| {host: $r.host, description: $"From service ($r.name)"} })
    $from_pass | append $from_svc | uniq-by host
}

# Known PostgreSQL ports from ~/.pgpass and ~/.pg_service.conf.
@refresh 30sec
def pgcli-ports []: nothing -> table<port: string, description: string> {
    let from_pass = (pgcli-pgpass-entries | where port != '*' and port != '' | each {|r| {port: $r.port, description: "From pgpass"} })
    let from_svc = (pgcli-service-entries | where port != '' | each {|r| {port: $r.port, description: $"From service ($r.name)"} })
    [{port: "5432", description: "Default PostgreSQL port"}] | append $from_pass | append $from_svc | uniq-by port
}

# Known PostgreSQL database names from ~/.pgpass and ~/.pg_service.conf.
@refresh 30sec
def pgcli-dbs []: nothing -> table<dbname: string, description: string> {
    let from_pass = (pgcli-pgpass-entries | where dbname != '*' and dbname != '' | each {|r| {dbname: $r.dbname, description: "From pgpass"} })
    let from_svc = (pgcli-service-entries | where dbname != '' | each {|r| {dbname: $r.dbname, description: $"From service ($r.name)"} })
    $from_pass | append $from_svc | uniq-by dbname
}

# Known PostgreSQL user names from ~/.pgpass and ~/.pg_service.conf.
@refresh 30sec
def pgcli-users []: nothing -> table<user: string, description: string> {
    let from_pass = (pgcli-pgpass-entries | where user != '*' and user != '' | each {|r| {user: $r.user, description: "From pgpass"} })
    let from_svc = (pgcli-service-entries | where user != '' | each {|r| {user: $r.user, description: $"From service ($r.name)"} })
    $from_pass | append $from_svc | uniq-by user
}

# Hostname from pgpass/pg_service/SSH config, or socket directory.
type pgcli-host = string@pgcli-hosts.host | string@hosts | string

# TCP port from pgpass/pg_service, or any integer port.
type pgcli-port = string@pgcli-ports.port | int

# Database user from pgpass/pg_service/OS users, or any role name.
type pgcli-user = string@pgcli-users.user | string@users | string

# SSH tunnel URL: [ssh://][user[:password]@]host[:port]
type pgcli-ssh-tunnel = [
    ("ssh://")?
    (user: string@users (":" text)? "@")?
    host: string@hosts
    (":" port: int)?
] | string

# DSN alias from [alias_dsn] in pgclirc, or custom alias name.
type pgcli-dsn-alias = string@pgcli-dsn-aliases.name | string

# Connection target: postgres:// URI, service=<name>, pgpass dbname, or conninfo.
type pgcli-target = [scheme: string@$PGCLI_URI_SCHEMES "://" (rest: text)?]
    | ["service=" service: string@pgcli-service-entries.name]
    | string@pgcli-dbs.dbname
    | string

# Shared pgcli Click options
type pgcli-common-flags = (
    --host(-h): pgcli-host # Host address of the Postgres database
    --port(-p): pgcli-port # Port number where Postgres is listening
    --timeout: int # Connection timeout in seconds (0 waits forever)
    --password(-W) # Force password prompt before connecting
    --no-password(-w) # Never prompt for password
    --single-connection # Reuse main connection for completions
    --version(-v) # Print pgcli version and exit
    --pgclirc: path # Location of pgclirc configuration file
    --list-dsn # List DSNs in [alias_dsn] section and exit
    --row-limit: int # Row count threshold for confirmation prompt
    --application-name: string # Application name sent to Postgres
    --less-chatty # Skip startup intro and exit goodbye message
    --tuples-only(-t) # Print rows only without headers or footer
    --prompt: string # Interactive prompt format string
    --prompt-dsn: string # Prompt format when connected via DSN alias
    --list(-l) # List available databases, then exit
    --ping # Check database connectivity, then exit
    --auto-vertical-output # Auto-switch to vertical mode on wide results
    --warn?: list<string@$PGCLI_WARN_LEVELS> # Destructive query warning level or keywords
    --no-warn # Disable warnings before destructive queries
    --ssh-tunnel: pgcli-ssh-tunnel # Open SSH tunnel to host before connecting
    --log-file: path # Write all queries and output to log file
    --init-command: string # SQL statement executed right after connecting
    --command(-c)*: string # Run SQL or internal command and exit
    --yes(-y) # Force destructive commands without confirmation
    --file(-f)*: path # Execute SQL commands from file, then exit
    --help # Show help message and exit
)

# Postgres CLI with auto-completion and syntax highlighting (positional dbname and username)
@at-most-one [--password --no-password]
@at-most-one [--warn --no-warn]
@example "Connect to a PostgreSQL database using a connection string" "pgcli postgresql://<user>@<host>/<database>"
@example "Connect to a database using flags" "pgcli -h <host> -U <username> -d <database>"
@example "Display help" "pgcli --help"
export extern pgcli [
    ...pgcli-common-flags
    --dsn(-D): pgcli-dsn-alias # Connect using [alias_dsn] entry from pgclirc
    dbname?: pgcli-target # Database name, postgres:// URI, or service=<name>
    username?: pgcli-user # Username to connect to the Postgres database
]

# Postgres CLI (-d/--dbname flag with optional positional username)
@at-most-one [--password --no-password]
@at-most-one [--warn --no-warn]
export extern pgcli [
    ...pgcli-common-flags
    --dsn(-D): pgcli-dsn-alias # Connect using [alias_dsn] entry from pgclirc
    (--dbname(-d): pgcli-target) # Database name, postgres:// URI, or service=<name>
    username?: pgcli-user # Username to connect to the Postgres database
]

# Postgres CLI (-U/-u username flag with optional positional dbname)
@at-most-one [--password --no-password]
@at-most-one [--warn --no-warn]
export extern pgcli [
    ...pgcli-common-flags
    --dsn(-D): pgcli-dsn-alias # Connect using [alias_dsn] entry from pgclirc
    (--username(-U -u --user): pgcli-user) # Username to connect to Postgres
    dbname?: pgcli-target # Database name, postgres:// URI, or service=<name>
]

# Postgres CLI (explicit -d/--dbname and -U/-u username flags)
@at-most-one [--password --no-password]
@at-most-one [--warn --no-warn]
export extern pgcli [
    ...pgcli-common-flags
    --dsn(-D): pgcli-dsn-alias # Connect using [alias_dsn] entry from pgclirc
    (--dbname(-d): pgcli-target) # Database name, postgres:// URI, or service=<name>
    (--username(-U -u --user): pgcli-user) # Username to connect to Postgres
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
