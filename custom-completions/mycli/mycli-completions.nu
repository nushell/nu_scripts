# Completions for mycli (MySQL/MariaDB CLI with auto-completion), in the completion language.
# Load with `use custom-completions/mycli/mycli-completions.nu *`.

const MYCLI_URI_SCHEMES = {
    mysql: "Standard MySQL / MariaDB connection URI"
    mysqlx: "MySQL X Protocol connection URI"
}

const MYCLI_SSL_MODES = {
    auto: "Prefer SSL over TCP/IP when available"
    on: "Require encrypted SSL/TLS connection"
    off: "Disable SSL/TLS encryption"
}

const MYCLI_TLS_VERSIONS = {
    TLSv1: "TLS protocol version 1.0"
    "TLSv1.1": "TLS protocol version 1.1"
    "TLSv1.2": "TLS protocol version 1.2"
    "TLSv1.3": "TLS protocol version 1.3"
}

const MYCLI_SHELLS = {
    bash: "Print Bash completion script"
    zsh: "Print Zsh completion script"
    fish: "Print Fish completion script"
}

const MYCLI_FORMATS = {
    default: "Default configured tabular output"
    csv: "Comma-separated values"
    tsv: "Tab-separated values"
    table: "ASCII/Unicode bordered table"
}

const MYCLI_KEYRING_MODES = {
    auto: "Use system keyring except over SSH sessions"
    "true": "Store and read passwords from system keyring"
    "false": "Never access system keyring"
    reset: "Overwrite stored keyring entry with new password"
}

const MYCLI_CHARSETS = {
    utf8mb4: "Full 4-byte UTF-8 Unicode (default)"
    utf8mb3: "3-byte BMP UTF-8 Unicode"
    utf8: "UTF-8 alias"
    latin1: "cp1252 Western European"
    ascii: "US ASCII"
    binary: "Binary byte strings"
}

# Resolve candidate myclirc paths (--myclirc flag, $XDG_CONFIG_HOME/mycli/myclirc, ~/.myclirc, /etc/myclirc).
def mycli-config-files [explicit?: string]: nothing -> list<string> {
    if ($explicit != null) and not ($explicit | str trim | is-empty) {
        return [($explicit | path expand)]
    }
    let xdg_cfg = if ('XDG_CONFIG_HOME' in $env) and not ($env.XDG_CONFIG_HOME | is-empty) {
        ($env.XDG_CONFIG_HOME | path expand) | path join 'mycli' 'myclirc'
    } else {
        '~/.config/mycli/myclirc' | path expand
    }
    let user_cfg = if ($xdg_cfg | path exists) { $xdg_cfg } else { '~/.myclirc' | path expand }
    [$user_cfg ('~/.myclirc' | path expand) '/etc/myclirc'] | uniq
}

# Extract [alias_dsn] entries (and optional shared_dsns_file) from myclirc.
def mycli-read-alias-file [file: string]: nothing -> list<record<name: string, description: string, shared: string>> {
    if not ($file | path exists) { return [] }
    let raw = try { open --raw $file } catch { return [] }
    mut section = ''
    mut shared_file = ''
    mut rows = []
    for line in ($raw | lines) {
        let s = ($line | str trim)
        if ($s | is-empty) or ($s | str starts-with '#') or ($s | str starts-with ';') {
            continue
        }
        if ($s | str starts-with '[') and ($s | str ends-with ']') {
            $section = ($s | str replace --regex '^\[+\s*' '' | str replace --regex '\s*\]+$' '')
        } else if ('=' in $s) {
            let kv = ($s | split row --number 2 '=')
            let key = ($kv.0 | str trim | str trim --char '"' | str trim --char "'")
            let val = ($kv.1 | str trim | str trim --char '"' | str trim --char "'")
            if $section == 'main' and $key == 'shared_dsns_file' and not ($val | is-empty) {
                $shared_file = ($val | path expand)
            } else if $section == 'alias_dsn' and not ($key | is-empty) and not ($key | str starts-with '-') {
                let redacted = ($val | str replace --regex '://([^:/@]+):[^@]*@' '://$1:xxxxx@')
                $rows = ($rows | append {name: $key, description: $redacted, shared: ''})
            }
        }
    }
    if not ($shared_file | is-empty) {
        $rows = ($rows | append {name: '', description: '', shared: $shared_file})
    }
    $rows
}

# Read DSN aliases from [alias_dsn] in ~/.myclirc / $XDG_CONFIG_HOME/mycli/myclirc (and shared_dsns_file).
@refresh 30sec
def mycli-dsn-aliases [--myclirc: path]: nothing -> table<name: string, description: string> {
    mut rows = []
    mut shared_files = []
    for file in (mycli-config-files $myclirc) {
        let parsed = (mycli-read-alias-file $file)
        for item in $parsed {
            if not ($item.shared | is-empty) {
                $shared_files = ($shared_files | append $item.shared)
            } else if not ($item.name | is-empty) {
                $rows = ($rows | append {name: $item.name, description: $item.description})
            }
        }
    }
    for sfile in ($shared_files | uniq) {
        let parsed = (mycli-read-alias-file $sfile)
        for item in $parsed {
            if not ($item.name | is-empty) {
                $rows = ($rows | append {name: $item.name, description: $item.description})
            }
        }
    }
    $rows | uniq-by name
}

# Parse MySQL option files (~/.my.cnf, $MYSQL_HOME/my.cnf, /etc/my.cnf, /etc/mysql/my.cnf, and plaintext $MYSQL_TEST_LOGIN_FILE).
@refresh 30sec
def mycli-cnf-sections []: nothing -> table<section: string, host: string, port: string, user: string, database: string> {
    mut files = [('~/.my.cnf' | path expand)]
    if ('MYSQL_HOME' in $env) and not ($env.MYSQL_HOME | is-empty) {
        $files = ($files | append (($env.MYSQL_HOME | path expand) | path join 'my.cnf'))
    }
    if ('MYSQL_TEST_LOGIN_FILE' in $env) and not ($env.MYSQL_TEST_LOGIN_FILE | is-empty) {
        $files = ($files | prepend ($env.MYSQL_TEST_LOGIN_FILE | path expand))
    }
    $files = ($files | append ['/etc/mysql/my.cnf' '/etc/my.cnf'])

    mut rows = []
    for file in ($files | uniq) {
        if not ($file | path exists) { continue }
        let raw = try { open --raw $file } catch { continue }
        mut cur = ''
        mut host = ''
        mut port = ''
        mut user = ''
        mut database = ''
        for line in ($raw | lines) {
            let s = ($line | str trim)
            if ($s | is-empty) or ($s | str starts-with '#') or ($s | str starts-with ';') {
                continue
            }
            if ($s | str starts-with '[') and ($s | str ends-with ']') {
                if not ($cur | is-empty) {
                    $rows = ($rows | append {section: $cur, host: $host, port: $port, user: $user, database: $database})
                }
                $cur = ($s | str substring 1..<-1 | str trim)
                $host = ''
                $port = ''
                $user = ''
                $database = ''
            } else if not ($cur | is-empty) and ('=' in $s) {
                let kv = ($s | split row --number 2 '=')
                let k = ($kv.0 | str trim)
                let v = ($kv.1 | str trim | str trim --char '"' | str trim --char "'")
                if $k == 'host' { $host = $v }
                if $k == 'port' { $port = $v }
                if $k == 'user' { $user = $v }
                if $k == 'database' { $database = $v }
            }
        }
        if not ($cur | is-empty) {
            $rows = ($rows | append {section: $cur, host: $host, port: $port, user: $user, database: $database})
        }
    }
    $rows
}

# Login paths and [client] group names/suffixes from ~/.my.cnf (and $MYSQL_TEST_LOGIN_FILE).
@refresh 30sec
def mycli-login-paths []: nothing -> table<name: string, description: string> {
    mut rows = [{name: "client", description: "Default MySQL [client] login group"}]
    for sec in (mycli-cnf-sections) {
        let name = $sec.section
        let summary = ([$sec.user $sec.host $sec.port $sec.database] | where $it != '' | str join ':')
        let desc = if ($summary | is-empty) { $"MySQL option group [($name)]" } else { $"MySQL group [($name)] (($summary))" }
        $rows = ($rows | append {name: $name, description: $desc})
        if ($name | str starts-with 'client') and (($name | str length) > 6) {
            let suffix = ($name | str substring 6.. | str trim --left --char '-' | str trim --left --char '_' | str trim --left --char '.')
            if not ($suffix | is-empty) {
                $rows = ($rows | append {name: $suffix, description: $"Suffix of [($name)] in my.cnf"})
            }
        }
    }
    $rows | uniq-by name
}

# Known MySQL hosts from ~/.my.cnf.
@refresh 30sec
def mycli-hosts []: nothing -> table<host: string, description: string> {
    mycli-cnf-sections
    | where host != ''
    | each {|r| {host: $r.host, description: $"From [($r.section)] in my.cnf"} }
    | uniq-by host
}

# Known MySQL ports from ~/.my.cnf.
@refresh 30sec
def mycli-ports []: nothing -> table<port: string, description: string> {
    let from_cnf = (
        mycli-cnf-sections
        | where port != ''
        | each {|r| {port: $r.port, description: $"From [($r.section)] in my.cnf"} }
    )
    [{port: "3306", description: "Default MySQL port"} {port: "33060", description: "Default MySQL X Protocol port"}]
    | append $from_cnf
    | uniq-by port
}

# Known MySQL user names from ~/.my.cnf.
@refresh 30sec
def mycli-users []: nothing -> table<user: string, description: string> {
    mycli-cnf-sections
    | where user != ''
    | each {|r| {user: $r.user, description: $"From [($r.section)] in my.cnf"} }
    | uniq-by user
}

# Known MySQL database names from ~/.my.cnf.
@refresh 30sec
def mycli-dbs []: nothing -> table<database: string, description: string> {
    mycli-cnf-sections
    | where database != ''
    | each {|r| {database: $r.database, description: $"From [($r.section)] in my.cnf"} }
    | uniq-by database
}

# MySQL server host from ~/.my.cnf or ~/.ssh/config.
type mycli-host = string@mycli-hosts.host | string@hosts | string

# MySQL server TCP port from ~/.my.cnf or integer.
type mycli-port = string@mycli-ports.port | int

# MySQL user from ~/.my.cnf, OS users, or arbitrary username.
type mycli-user = string@mycli-users.user | string@users | string

# SSH jump host specification [user@]host[:port].
type mycli-ssh-target = [(user: string@users "@")? host: string@hosts (":" port: int)?] | string

# MySQL URI sequence: mysql[x][+driver]://[user[:pass]@]host[:port][/db][?params]
type mycli-uri = [scheme: string@$MYCLI_URI_SCHEMES ("+" driver: string)? "://" (rest: text)?]

# DSN alias from ~/.myclirc or full mysql:// URI.
type mycli-dsn = mycli-uri | string@mycli-dsn-aliases.name | string

# Database target: mysql:// URI, [alias_dsn] alias, my.cnf database, or database name.
type mycli-target = mycli-uri
    | string@mycli-dsn-aliases.name
    | string@mycli-dbs.database
    | string

# Login path or [client] group from ~/.my.cnf.
type mycli-login-path = string@mycli-login-paths.name | string

# MySQL session character set.
type mycli-charset = string@$MYCLI_CHARSETS | string

# SSH host from ~/.ssh/config or hostname.
type mycli-ssh-host = string@hosts | string

# Shared mycli Click options
type mycli-common-flags = (
    --host(-h --hostname): mycli-host # Host address of the MySQL server
    --port(-P): mycli-port # Port number on the MySQL server
    --user(-u --username): mycli-user # User name to connect to the MySQL server
    --socket(-S): path # Unix socket path to connect to MySQL
    --password(-p --pass)?: string # Password (omit value at end to prompt)
    --password-file: path # File or FIFO containing server password
    --vault-address: string # HashiCorp Vault address ($VAULT_ADDR)
    --vault-mount: string # Vault KV mount name
    --vault-secret: string # Vault KV secret name
    --vault-password-field: string # Vault secret field holding password
    --vault-username-field: string # Vault secret field holding username
    --ssl-mode: string@$MYCLI_SSL_MODES # Desired SSL behavior (auto, on, off)
    --ssl-ca: path # CA certificate file in PEM format
    --ssl-capath: directory # Directory of CA certificates
    --ssl-cert: path # X509 client certificate in PEM format
    --ssl-key: path # X509 client private key in PEM format
    --ssl-cipher: string # SSL cipher list to use
    --tls-version: string@$MYCLI_TLS_VERSIONS # TLS protocol version for secure connection
    --ssl-verify-server-cert # Verify server Common Name against hostname
    --verbose(-v)* # Increase output verbosity (repeatable)
    --quiet(-q) # Less verbose output and feedback
    --dsn(-d): mycli-dsn # DSN alias in ~/.myclirc or mysql:// URI
    --list-dsn # List DSN aliases in [alias_dsn] and exit
    --completions: string@$MYCLI_SHELLS # Print completion script for selected shell
    --prompt(-R): string # Interactive prompt format string
    --toolbar: string # Bottom toolbar format string
    --logfile(-l): path # Log every query and its results to file
    --checkpoint: path # Log successful batch queries for --resume
    --resume # Resume batch mode after --checkpoint replay
    --myclirc: path # Location of myclirc configuration file
    --auto-vertical-output # Switch to vertical mode when wider than TTY
    --[no-]show-warnings # Show warnings after executing SQL statements
    --table(-t) # Shorthand for --format=table
    --csv # Shorthand for --format=csv
    --[no-]warn # Warn before running a destructive query
    --warn-batch # Warn on destructive queries in batch scripts
    --local-infile: bool # Enable or disable LOAD DATA LOCAL INFILE
    --login-path(-g): mycli-login-path # Read login path or client group
    --execute(-e): string # Execute SQL command and quit
    --init-command: string # Initial SQL statement executed on connect
    --unbuffered # Fetch rows as needed instead of buffering all
    --charset(--character-set): mycli-charset # Character set for MySQL session
    --batch: path # SQL script to execute in batch mode
    --format: string@$MYCLI_FORMATS # Output format for --batch or --execute
    --throttle: number # Pause in seconds between batch queries
    --progress # Show batch execution progress on stderr
    --use-keyring: string@$MYCLI_KEYRING_MODES # System keyring policy for passwords
    --keepalive-ticks: int # Send connection keepalive pings every N seconds
    --ssh-jump: mycli-ssh-target # Open SSH tunnel via [user@]host[:port]
    --ssh-options: string # Extra SSH CLI arguments for --ssh-jump
    --kubectl-resource: string # Open kubectl port-forward tunnel to resource
    --kubectl-options: string # Extra kubectl CLI arguments for port-forward
    --boundary-id: string # Open HashiCorp Boundary tunnel to target ID
    --checkup # Run a checkup on mycli configuration
    --version(-V) # Output mycli version and exit
    --help # Show help message and exit
    --noninteractive # Deprecated: see --warn-batch
    --[no-]ssl # Deprecated: see --ssl-mode
    --ssh-user: string # Deprecated: see --ssh-jump
    --ssh-host: mycli-ssh-host # Deprecated: see --ssh-jump
    --ssh-port: int # Deprecated: see --ssh-jump
    --ssh-password: string # Deprecated: see --ssh-jump
    --ssh-key-filename: path # Deprecated: see --ssh-jump
    --ssh-config-path: path # Deprecated: see --ssh-jump
    --ssh-config-host: mycli-ssh-host # Deprecated: see --ssh-jump
    --list-ssh-config # Deprecated: see --ssh-jump
    --ssh-warning-off # Deprecated: see --ssh-jump
)

# MySQL/MariaDB terminal client with auto-completion (positional database/DSN)
@at-most-one [--verbose --quiet]
@at-most-one [--table --csv]
@requires [--resume] [--checkpoint]
@requires [--resume] [--batch]
@example "Connect to a local database on port 3306, using the current user's username" "mycli <database_name>"
@example "Connect to a database (user will be prompted for a password)" "mycli -u <username> <database_name>"
@example "Connect to a database on another host" "mycli -h <database_host> -P <port> -u <username> <database_name>"
export extern mycli [
    ...mycli-common-flags
    database?: mycli-target # Database name, DSN alias, or mysql:// URI
]

# MySQL/MariaDB terminal client (--database / -D flag)
@at-most-one [--verbose --quiet]
@at-most-one [--table --csv]
@requires [--resume] [--checkpoint]
@requires [--resume] [--batch]
export extern mycli [
    ...mycli-common-flags
    (--database(-D): mycli-target) # Database name, DSN alias, or mysql:// URI
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
