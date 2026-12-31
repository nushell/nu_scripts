# Completions for psql (PostgreSQL interactive terminal), in the completion language.
# Load with `use custom-completions/psql/psql-completions.nu *`.

const PSQL_HELP_TOPICS = {
    options: "Command-line options"
    commands: "Backslash meta-commands"
    variables: "Special psql and display variables"
}

const PSQL_URI_SCHEMES = {
    postgres: "PostgreSQL connection URI"
    postgresql: "PostgreSQL connection URI"
}

const PSQL_BOOL = {
    on: "Enable setting"
    off: "Disable setting"
    "true": "Enable setting"
    "false": "Disable setting"
    yes: "Enable setting"
    no: "Disable setting"
    "1": "Enable setting"
    "0": "Disable setting"
}

const PSQL_EXPANDED = {
    on: "Enable expanded vertical output"
    off: "Disable expanded vertical output"
    auto: "Use expanded output when wider than screen"
    "true": "Enable expanded vertical output"
    "false": "Disable expanded vertical output"
    yes: "Enable expanded vertical output"
    no: "Disable expanded vertical output"
    "1": "Enable expanded vertical output"
    "0": "Disable expanded vertical output"
}

const PSQL_PAGER = {
    on: "Use pager when output does not fit screen"
    off: "Never use external pager"
    always: "Always use external pager"
    yes: "Use pager when output does not fit screen"
    no: "Never use external pager"
    "true": "Use pager when output does not fit screen"
    "false": "Never use external pager"
    "1": "Use pager when output does not fit screen"
    "0": "Never use external pager"
}

const PSQL_FORMATS = {
    aligned: "Standard human-readable aligned text table"
    asciidoc: "AsciiDoc table markup"
    csv: "Comma-separated values"
    html: "HTML table markup"
    latex: "LaTeX tabular environment"
    "latex-longtable": "LaTeX longtable environment"
    "troff-ms": "troff -ms table macros"
    unaligned: "Unaligned separator-delimited fields"
    wrapped: "Word-wrapped aligned text table"
}

const PSQL_LINESTYLES = {
    ascii: "Standard ASCII +, -, and | borders"
    "old-ascii": "PostgreSQL 8.1-style ASCII borders"
    unicode: "Unicode box-drawing borders"
}

const PSQL_UNICODE_STYLES = {
    single: "Single-line Unicode box drawing"
    double: "Double-line Unicode box drawing"
}

const PSQL_XHEADER_WIDTHS = {
    full: "Full screen or output width (default)"
    column: "Match width of first column"
    page: "Match terminal page width"
}

const PSQL_BORDERS = {
    0: "No borders"
    1: "Internal dividing lines only (default)"
    2: "Internal lines and outer table frame"
    3: "All internal and outer lines"
}

const PSQL_PSET_KEYS = [[name description];
    [border "Border style width (0..3)"]
    [columns "Target width for wrapped format"]
    [csv_fieldsep "Single-byte field separator for CSV output"]
    [display_false "String printed for boolean false"]
    [display_true "String printed for boolean true"]
    [expanded "Expanded vertical table mode (on, off, auto)"]
    [fieldsep "Field separator for unaligned output"]
    [fieldsep_zero "Set unaligned field separator to zero byte"]
    [footer "Display (N rows) table footer"]
    [format "Table output format"]
    [linestyle "Border line drawing style"]
    ["null" "String printed in place of NULL values"]
    [numericlocale "Locale-specific digit group separators"]
    [pager "Control external pager usage (on, off, always)"]
    [pager_min_lines "Minimum output lines before invoking pager"]
    [recordsep "Record separator for unaligned output"]
    [recordsep_zero "Set unaligned record separator to zero byte"]
    [tableattr "HTML table attributes or longtable widths"]
    [title "Table title for subsequent query results"]
    [tuples_only "Print rows only without headers or footers"]
    [unicode_border_linestyle "Unicode outer border line style"]
    [unicode_column_linestyle "Unicode column separator line style"]
    [unicode_header_linestyle "Unicode header separator line style"]
    [xheader_width "Maximum header width in expanded mode"]
    [x "Alias for expanded output mode"]
    [vertical "Alias for expanded output mode"]
    [t "Alias for tuples_only"]
    [C "Alias for title"]
    [T "Alias for tableattr"]
]

const PSQL_COMP_CASE = {
    lower: "Complete SQL keywords in lowercase"
    upper: "Complete SQL keywords in uppercase"
    "preserve-lower": "Match typed case, defaulting to lowercase"
    "preserve-upper": "Match typed case, defaulting to uppercase"
}

const PSQL_ECHO_MODES = {
    all: "Echo all input lines from scripts"
    errors: "Echo failed SQL commands to stderr"
    none: "Do not echo commands"
    queries: "Echo queries sent to the server"
}

const PSQL_ECHO_HIDDEN = {
    on: "Display internal backslash queries before running"
    off: "Hide internal backslash queries"
    noexec: "Display internal queries without executing them"
}

const PSQL_HISTCONTROL = {
    ignorespace: "Ignore lines starting with a space"
    ignoredups: "Ignore lines matching previous history entry"
    ignoreboth: "Combine ignorespace and ignoredups"
    none: "Record every interactive command"
}

const PSQL_ON_ERROR_ROLLBACK = {
    on: "Use implicit savepoints on statement errors"
    off: "Abort transaction on error (default)"
    interactive: "Use implicit savepoints only in interactive mode"
}

const PSQL_SHOW_CONTEXT = {
    never: "Never display CONTEXT error fields"
    errors: "Display CONTEXT fields only on errors"
    always: "Always display CONTEXT fields"
}

const PSQL_VERBOSITY = {
    default: "Standard error verbosity"
    verbose: "Show all error fields"
    terse: "Single-line error messages"
    sqlstate: "Show only error severity and SQLSTATE code"
}

const PSQL_SPECIAL_VARS = [[name description];
    [AUTOCOMMIT "Automatically commit successful SQL commands"]
    [COMP_KEYWORD_CASE "Case used when completing SQL keywords"]
    [ECHO "Control which input or queries are echoed"]
    [ECHO_HIDDEN "Show queries run by backslash commands"]
    [ENCODING "Client character set encoding"]
    [FETCH_COUNT "Fetch and display rows in batches of N"]
    [HIDE_TABLEAM "Hide table access methods in \\d output"]
    [HIDE_TOAST_COMPRESSION "Hide TOAST compression methods in \\d output"]
    [HISTCONTROL "Control command history filtering"]
    [HISTFILE "File path storing command history"]
    [HISTSIZE "Maximum commands stored in history"]
    [IGNOREEOF "Consecutive EOFs required to exit session"]
    [ON_ERROR_ROLLBACK "Continue transactions past errors via savepoints"]
    [ON_ERROR_STOP "Stop script or batch execution on first error"]
    [PROMPT1 "Primary interactive psql prompt format"]
    [PROMPT2 "Continuation prompt format for multi-line SQL"]
    [PROMPT3 "Prompt format during COPY ... FROM STDIN"]
    [QUIET "Suppress non-query informational messages"]
    [SHOW_ALL_RESULTS "Show all results of combined (\\;) queries"]
    [SHOW_CONTEXT "Control display of message CONTEXT fields"]
    [SINGLELINE "Terminate SQL commands at end of each line"]
    [SINGLESTEP "Confirm each query before execution"]
    [VERBOSITY "Error report verbosity level"]
    [WATCH_INTERVAL "Default seconds between \\watch executions"]
]

# Split a ~/.pgpass line respecting backslash-escaped colons; drops password field.
def psql-parse-pgpass-line [line: string]: nothing -> list<string> {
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
def psql-pgpass-entries []: nothing -> table<host: string, port: string, dbname: string, user: string> {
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
    | each {|line| psql-parse-pgpass-line $line }
    | where ($it | length) == 4
    | each {|f| {host: $f.0, port: $f.1, dbname: $f.2, user: $f.3} }
}

# Parse ~/.pg_service.conf ($PGSERVICEFILE / $PGSYSCONFDIR) sections and non-password settings.
@refresh 30sec
def psql-service-entries []: nothing -> table<name: string, host: string, port: string, dbname: string, user: string, description: string> {
    mut files = []
    if ('PGSERVICEFILE' in $env) and not ($env.PGSERVICEFILE | is-empty) {
        $files = ($files | append ($env.PGSERVICEFILE | path expand))
    } else {
        $files = ($files | append ('~/.pg_service.conf' | path expand))
    }
    if ('PGSYSCONFDIR' in $env) and not ($env.PGSYSCONFDIR | is-empty) {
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

# Known PostgreSQL hosts from ~/.pgpass and ~/.pg_service.conf.
@refresh 30sec
def psql-hosts []: nothing -> table<host: string, description: string> {
    let from_pass = (psql-pgpass-entries | where host != '*' and host != '' | each {|r| {host: $r.host, description: "From pgpass"} })
    let from_svc = (psql-service-entries | where host != '' | each {|r| {host: $r.host, description: $"From service ($r.name)"} })
    $from_pass | append $from_svc | uniq-by host
}

# Known PostgreSQL ports from ~/.pgpass and ~/.pg_service.conf.
@refresh 30sec
def psql-ports []: nothing -> table<port: string, description: string> {
    let from_pass = (psql-pgpass-entries | where port != '*' and port != '' | each {|r| {port: $r.port, description: "From pgpass"} })
    let from_svc = (psql-service-entries | where port != '' | each {|r| {port: $r.port, description: $"From service ($r.name)"} })
    [{port: "5432", description: "Default PostgreSQL port"}] | append $from_pass | append $from_svc | uniq-by port
}

# Known PostgreSQL database names from ~/.pgpass and ~/.pg_service.conf.
@refresh 30sec
def psql-dbs []: nothing -> table<dbname: string, description: string> {
    let from_pass = (psql-pgpass-entries | where dbname != '*' and dbname != '' | each {|r| {dbname: $r.dbname, description: "From pgpass"} })
    let from_svc = (psql-service-entries | where dbname != '' | each {|r| {dbname: $r.dbname, description: $"From service ($r.name)"} })
    $from_pass | append $from_svc | uniq-by dbname
}

# Known PostgreSQL user names from ~/.pgpass and ~/.pg_service.conf.
@refresh 30sec
def psql-users []: nothing -> table<user: string, description: string> {
    let from_pass = (psql-pgpass-entries | where user != '*' and user != '' | each {|r| {user: $r.user, description: "From pgpass"} })
    let from_svc = (psql-service-entries | where user != '' | each {|r| {user: $r.user, description: $"From service ($r.name)"} })
    $from_pass | append $from_svc | uniq-by user
}

# Hostname from pgpass/pg_service/SSH config, or any socket path/host.
type psql-host = string@psql-hosts.host | string@hosts | string

# Port from pgpass/pg_service, or any TCP port number.
type psql-port = string@psql-ports.port | int

# Database user from pgpass/pg_service/system users, or any role name.
type psql-user = string@psql-users.user | string@users | string

# PostgreSQL connection target: postgres:// URI, service=<name>, pgpass dbname, or conninfo.
type psql-target = [scheme: string@$PSQL_URI_SCHEMES "://" (rest: text)?]
    | ["service=" service: string@psql-service-entries.name]
    | string@psql-dbs.dbname
    | string

# Structured \pset printing assignment VAR[=ARG].
type psql-pset = [
    param: string@$PSQL_PSET_KEYS.name(name: border) ("=" style: int@$PSQL_BORDERS)?
    | param: string@$PSQL_PSET_KEYS.name(name: columns) ("=" cols: int)?
    | param: string@$PSQL_PSET_KEYS.name(name: csv_fieldsep) ("=" sep: string)?
    | param: string@$PSQL_PSET_KEYS.name(name: display_false) ("=" text_val: string)?
    | param: string@$PSQL_PSET_KEYS.name(name: display_true) ("=" text_val: string)?
    | param: string@$PSQL_PSET_KEYS.name(name: expanded) ("=" mode: string@$PSQL_EXPANDED)?
    | param: string@$PSQL_PSET_KEYS.name(name: x) ("=" mode: string@$PSQL_EXPANDED)?
    | param: string@$PSQL_PSET_KEYS.name(name: vertical) ("=" mode: string@$PSQL_EXPANDED)?
    | param: string@$PSQL_PSET_KEYS.name(name: fieldsep) ("=" sep: string)?
    | param: string@$PSQL_PSET_KEYS.name(name: fieldsep_zero)
    | param: string@$PSQL_PSET_KEYS.name(name: footer) ("=" state: string@$PSQL_BOOL)?
    | param: string@$PSQL_PSET_KEYS.name(name: format) ("=" fmt: string@$PSQL_FORMATS)?
    | param: string@$PSQL_PSET_KEYS.name(name: linestyle) ("=" style: string@$PSQL_LINESTYLES)?
    | param: string@$PSQL_PSET_KEYS.name(name: "null") ("=" null_str: string)?
    | param: string@$PSQL_PSET_KEYS.name(name: numericlocale) ("=" state: string@$PSQL_BOOL)?
    | param: string@$PSQL_PSET_KEYS.name(name: pager) ("=" mode: string@$PSQL_PAGER)?
    | param: string@$PSQL_PSET_KEYS.name(name: pager_min_lines) ("=" lines: int)?
    | param: string@$PSQL_PSET_KEYS.name(name: recordsep) ("=" sep: string)?
    | param: string@$PSQL_PSET_KEYS.name(name: recordsep_zero)
    | param: string@$PSQL_PSET_KEYS.name(name: tableattr) ("=" attrs: string)?
    | param: string@$PSQL_PSET_KEYS.name(name: T) ("=" attrs: string)?
    | param: string@$PSQL_PSET_KEYS.name(name: title) ("=" title: string)?
    | param: string@$PSQL_PSET_KEYS.name(name: C) ("=" title: string)?
    | param: string@$PSQL_PSET_KEYS.name(name: tuples_only) ("=" state: string@$PSQL_BOOL)?
    | param: string@$PSQL_PSET_KEYS.name(name: t) ("=" state: string@$PSQL_BOOL)?
    | param: string@$PSQL_PSET_KEYS.name(name: unicode_border_linestyle) ("=" style: string@$PSQL_UNICODE_STYLES)?
    | param: string@$PSQL_PSET_KEYS.name(name: unicode_column_linestyle) ("=" style: string@$PSQL_UNICODE_STYLES)?
    | param: string@$PSQL_PSET_KEYS.name(name: unicode_header_linestyle) ("=" style: string@$PSQL_UNICODE_STYLES)?
    | param: string@$PSQL_PSET_KEYS.name(name: xheader_width) ("=" (width: string@$PSQL_XHEADER_WIDTHS | cols: int))?
]

# Structured psql variable assignment NAME=VALUE (or bare NAME to unset).
type psql-var = [
    var: string@$PSQL_SPECIAL_VARS.name(name: AUTOCOMMIT) ("=" state: string@$PSQL_BOOL)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: COMP_KEYWORD_CASE) ("=" case_mode: string@$PSQL_COMP_CASE)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: ECHO) ("=" mode: string@$PSQL_ECHO_MODES)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: ECHO_HIDDEN) ("=" mode: string@$PSQL_ECHO_HIDDEN)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: ENCODING) ("=" enc: string)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: FETCH_COUNT) ("=" rows: int)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: HIDE_TABLEAM) ("=" state: string@$PSQL_BOOL)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: HIDE_TOAST_COMPRESSION) ("=" state: string@$PSQL_BOOL)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: HISTCONTROL) ("=" mode: string@$PSQL_HISTCONTROL)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: HISTFILE) ("=" file: path)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: HISTSIZE) ("=" count: int)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: IGNOREEOF) ("=" count: int)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: ON_ERROR_ROLLBACK) ("=" mode: string@$PSQL_ON_ERROR_ROLLBACK)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: ON_ERROR_STOP) ("=" state: string@$PSQL_BOOL)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: PROMPT1) ("=" fmt: string)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: PROMPT2) ("=" fmt: string)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: PROMPT3) ("=" fmt: string)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: QUIET) ("=" state: string@$PSQL_BOOL)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: SHOW_ALL_RESULTS) ("=" state: string@$PSQL_BOOL)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: SHOW_CONTEXT) ("=" mode: string@$PSQL_SHOW_CONTEXT)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: SINGLELINE) ("=" state: string@$PSQL_BOOL)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: SINGLESTEP) ("=" state: string@$PSQL_BOOL)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: VERBOSITY) ("=" level: string@$PSQL_VERBOSITY)?
    | var: string@$PSQL_SPECIAL_VARS.name(name: WATCH_INTERVAL) ("=" secs: number)?
] | [name: string ("=" value: string)?]

# Shared psql options across connection target readings
type psql-common-flags = (
    --command(-c)*: string # Run single SQL or internal command and exit
    --file(-f)*: path # Execute commands from file, then exit
    --list(-l) # List available databases, then exit
    --set(-v --variable)*: psql-var # Set psql variable NAME=VALUE (or unset NAME)
    --version(-V) # Output version information, then exit
    --no-psqlrc(-X) # Do not read startup file (~/.psqlrc)
    --single-transaction(-1) # Execute non-interactive run as one transaction
    --help(-?)?: string@$PSQL_HELP_TOPICS # Show help topic, then exit
    --echo-all(-a) # Echo all input from script
    --echo-errors(-b) # Echo failed SQL commands to stderr
    --echo-queries(-e) # Echo commands sent to server
    --echo-hidden(-E) # Display queries generated by internal commands
    --log-file(-L): path # Send session log to file
    --no-readline(-n) # Disable enhanced readline command editing
    --output(-o): path # Send query results to file or |pipe
    --quiet(-q) # Run quietly (no messages, only query output)
    --single-step(-s) # Confirm each query before running
    --single-line(-S) # Newline terminates SQL command
    --no-align(-A) # Unaligned table output mode
    --csv # CSV (Comma-Separated Values) table output mode
    --field-separator(-F): string # Field separator for unaligned output
    --html(-H) # HTML table output mode
    --pset(-P)*: psql-pset # Set printing option VAR to ARG (see \pset)
    --record-separator(-R): string # Record separator for unaligned output
    --tuples-only(-t) # Print rows only
    --table-attr(-T): string # Set HTML table tag attributes
    --expanded(-x) # Turn on expanded vertical table output
    --field-separator-zero(-z) # Set unaligned field separator to zero byte
    --record-separator-zero(-0) # Set unaligned record separator to zero byte
    --host(-h): psql-host # Database server host or socket directory
    --port(-p): psql-port # Database server TCP port
    --no-password(-w) # Never prompt for password
    --password(-W) # Force password prompt before connecting
)

# PostgreSQL interactive terminal (positional dbname and username)
@prefix
@at-most-one [--no-password --password]
@example "Connect to the database" "psql <database>"
@example "Connect to the database on given server host running on given port with given username, without a password prompt" "psql -h <host> -p <port> -U <username> <database>"
@example "Connect to the database; user will be prompted for password" "psql -h <host> -p <port> -U <username> -W <database>"
@example "Execute a single SQL query or PostgreSQL command on the given database (useful in shell scripts)" "psql -c '<query>' <database>"
@example "Execute commands from a file on the given database" "psql <database> -f <path_to_file_sql>"
@example "Connect to database" "psql database"
@example "Connect to database on given server host running on given port with given username, without a password prompt" "psql -h host -p port -U username database"
@example "Connect to database; user will be prompted for password" "psql -h host -p port -U username -W database"
@example "Execute a single SQL query or PostgreSQL command on the given database (useful in shell scripts)" "psql -c 'query' database"
@example "Execute commands from a file on the given database" "psql database -f file.sql"
@example "Connect to a specific database" "psql -U <username> -h <host> -d <database>"
@example "Get databases on a server" "psql -U <username> -h <host> --list"
@example "Execute sql query and save output to file" "psql -U <username> -d <database> -c 'select * from tableName;' -o <outfile>"
@example "Execute query and get tabular html output" "psql -U <username> -d <database> -H -c 'select * from tableName;'"
@example "Execute query and save resulting rows to csv file: (if column names in the first row are not needed, remove the word 'header')" "psql -U <username> -d <database> -c 'copy (select * from tableName) to stdout with csv header;' -o <outfile>"
@example "Read commands from file" "psql -f <outfile>"
@example "Restore databases from file" "psql -f <outfile> <username>"
export extern psql [
    ...psql-common-flags
    dbname?: psql-target # Database name, URI, service, or conninfo
    username?: psql-user # Database user name
]

# PostgreSQL interactive terminal (-d dbname with optional positional username)
@prefix
@at-most-one [--no-password --password]
export extern psql [
    ...psql-common-flags
    (--dbname(-d): psql-target) # Database name, URI, service, or conninfo
    username?: psql-user # Database user name
]

# PostgreSQL interactive terminal (-U username with optional positional dbname)
@prefix
@at-most-one [--no-password --password]
export extern psql [
    ...psql-common-flags
    (--username(-U): psql-user) # Database user name
    dbname?: psql-target # Database name, URI, service, or conninfo
]

# PostgreSQL interactive terminal (explicit -d dbname and -U username)
@prefix
@at-most-one [--no-password --password]
export extern psql [
    ...psql-common-flags
    (--dbname(-d): psql-target) # Database name, URI, service, or conninfo
    (--username(-U): psql-user) # Database user name
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
