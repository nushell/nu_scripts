# Completions for sqlite3 (from SQLite shell.c.in @ 453b6df), in the completion language.
# Load with `use custom-completions/sqlite3/sqlite3-completions.nu *`.
#
# The shell takes `-opt` and `--opt` alike (`if (z[1]=='-') z++`), so each is declared
# `--opt(-opt)`; `-A` opens the `.archive` options.

const SQLITE_SIZE_UNITS = {options: {case_sensitive: false}, completions: {
    K: "Kilobytes (1,000 bytes)"
    KB: "Kilobytes (1,000 bytes)"
    KiB: "Kibibytes (1,024 bytes)"
    M: "Megabytes (1,000,000 bytes)"
    MB: "Megabytes (1,000,000 bytes)"
    MiB: "Mebibytes (1,048,576 bytes)"
    G: "Gigabytes (1,000,000,000 bytes)"
    GB: "Gigabytes (1,000,000,000 bytes)"
    GiB: "Gibibytes (1,073,741,824 bytes)"
}}

const SQLITE_ESCAPES = {
    auto: "Mode-dependent control-character escaping"
    symbol: "Render control chars as Unicode symbols"
    ascii: "Render control chars with C-style ASCII escapes"
    off: "Disable control-character escaping"
}

const SQLITE_BOOL = {
    on: "Enable setting"
    off: "Disable setting"
    yes: "Enable setting"
    no: "Disable setting"
    "1": "Enable setting"
    "0": "Disable setting"
}

const SQLITE_THREADSAFE = {
    "0": "Single-thread mode (SQLITE_CONFIG_SINGLETHREAD)"
    "1": "Serialized mode (SQLITE_CONFIG_SERIALIZED)"
    "2": "Multi-thread mode (SQLITE_CONFIG_MULTITHREAD)"
}

# What a statement or a dot-command begins with.
const SQLITE_STATEMENTS = {options: {case_sensitive: false}, completions: {
    ".tables": "List the tables and views"
    ".schema": "Show the CREATE statements"
    ".indexes": "List the indexes"
    ".databases": "List the attached databases"
    ".dump": "Write the database out as SQL"
    ".import": "Read a file into a table"
    ".read": "Run the SQL of a file"
    ".backup": "Back the database up to a file"
    "select": "Read rows"
    "insert into": "Add rows"
    "update": "Change rows"
    "delete from": "Remove rows"
    "create table": "Make a table"
    "create index": "Make an index"
    "alter table": "Change a table"
    "drop table": "Remove a table"
    "explain query plan": "Show how a query is run"
    "pragma": "Read or set a setting of the database"
    "vacuum": "Rebuild the file without its free pages"
}}

const SQLITE_VFS = {
    unix: "Standard POSIX advisory-locking VFS"
    "unix-dotfile": "POSIX VFS using dotfile locking"
    "unix-excl": "POSIX VFS acquiring exclusive file locks"
    "unix-none": "POSIX VFS with all file locking disabled"
    "unix-namedsem": "POSIX VFS using named semaphores (VxWorks/macOS)"
    memdb: "In-memory database VFS"
    apndvfs: "Append VFS storing DB at end of another file"
    win32: "Standard Windows VFS"
    "win32-longpath": "Windows VFS supporting long paths"
    "win32-none": "Windows VFS with file locking disabled"
}

const SQLITE_URI_KEYS = {
    mode: "Access mode (ro, rw, rwc, memory)"
    cache: "Page cache sharing mode (shared, private)"
    vfs: "Override VFS implementation for this URI"
    immutable: "Treat database file as immutable (0 or 1)"
    nolock: "Disable file locking on open (0 or 1)"
    psow: "Enable or disable powersafe overwrite (0 or 1)"
}

const SQLITE_URI_MODES = {
    ro: "Read-only access"
    rw: "Read-write access (file must exist)"
    rwc: "Read-write access, creating file if missing"
    memory: "In-memory database"
}

const SQLITE_URI_CACHE = {
    shared: "Participate in shared page cache"
    private: "Use isolated private page cache"
}

const SQLITE_URI_BOOL = {
    "0": "Disabled"
    "1": "Enabled"
}

# Integer byte/page count with optional unit suffix (`integerValue()`).
type sqlite-size = [n: int (unit: string@$SQLITE_SIZE_UNITS)?]

# Built-in VFS module name or path/name of a VFS extension.
type sqlite-vfs = string@$SQLITE_VFS | string

# Single `key=value` query parameter inside a `file:...` URI.
type sqlite-uri-param = [
    ("mode=" mode: string@$SQLITE_URI_MODES)
    | ("cache=" cache: string@$SQLITE_URI_CACHE)
    | ("vfs=" vfs: sqlite-vfs)
    | ("immutable=" flag: string@$SQLITE_URI_BOOL)
    | ("nolock=" flag: string@$SQLITE_URI_BOOL)
    | ("psow=" flag: string@$SQLITE_URI_BOOL)
    | (key: string@$SQLITE_URI_KEYS "=" val: text)
    | (custom_key: text "=" custom_val: text)
]

# Database target: `:memory:`, `file:...` URI, or filesystem path.
type sqlite-db = [
    ":memory:"
    | ("file:" (":memory:" | uri_path: text) "?" sqlite-uri-param ("&" sqlite-uri-param)*)
    | ("file:" (":memory:" | uri_path: path))
    | path
]

# Engine, VFS, memory, and safety flags shared across SQLite modes.
type sqlite-engine-flags = (
    --bail(-bail) # Stop after hitting an error
    (
        --batch(-batch) # Force batch I/O
        | --interactive(-interactive) # Force interactive I/O
    )?
    --cmdline-edit(-cmdline-edit): string@$SQLITE_BOOL # Enable or disable line editing
    --exclusive(-exclusive) # Open database in exclusive access mode
    --heap(-heap): sqlite-size # Heap size for memsys3 or memsys5 allocator
    --ifexists(-ifexists) # Only open if database file already exists
    --init(-init): path # Read and process startup file
    --lookaside(-lookaside): (size: sqlite-size, slots: int) # Lookaside slot size and slot count
    --maxsize(-maxsize): sqlite-size # Maximum byte size for deserialized DB
    --memtrace(-memtrace) # Trace all memory allocations to stderr
    --mmap(-mmap): sqlite-size # Set default mmap I/O size
    --multiplex(-multiplex) # Enable the multiplexor VFS
    --no-rowid-in-view(-no-rowid-in-view) # Disable rowid columns inside views
    (
        --utf8(-utf8) # Enable UTF-8 console I/O mode
        | --no-utf8(-no-utf8) # Disable UTF-8 console translation
    )?
    --nofollow(-nofollow) # Refuse to open symlinked database files
    --noinit(-noinit) # Skip reading ~/.sqliterc at startup
    --nonce(-nonce): string # Set safe-mode escape nonce string
    --pagecache(-pagecache): (size: sqlite-size, pages: int) # Page cache slot size and page count
    --pcachetrace(-pcachetrace) # Trace all page cache operations to stderr
    --readonly(-readonly) # Open the database read-only
    (
        --safe(-safe) # Enable safe-mode restrictions
        | --unsafe-testing(-unsafe-testing --unsafe -unsafe) # Allow unsafe dot-commands and modes for testing
    )?
    --sorterref(-sorterref): sqlite-size # Sorter references threshold size
    --threadsafe(-threadsafe): string@$SQLITE_THREADSAFE # Configure threading mode (0, 1, or 2)
    --vfs(-vfs): sqlite-vfs # Use named VFS or extension file as default VFS
    --vfstrace(-vfstrace) # Trace all VFS method calls
)

# Output format, separator, and query execution flags.
type sqlite-query-flags = (
    (
        --ascii(-ascii) # Set output mode to ASCII unit/record separators
        | --box(-box) # Set output mode to Unicode box-drawing tables
        | --column(-column) # Set output mode to aligned columns
        | --csv(-csv) # Set output mode to CSV with limits off
        | --html(-html) # Set output mode to HTML table rows
        | --json(-json) # Set output mode to JSON array
        | --line(-line) # Set output mode to one value per line
        | --list(-list) # Set output mode to delimiter-separated list
        | --markdown(-markdown) # Set output mode to Markdown pipe table
        | --psql(-psql) # Set output mode to PostgreSQL psql table
        | --quote(-quote) # Set output mode to SQL literal quoting
        | --table(-table) # Set output mode to ASCII MySQL-style table
        | --tabs(-tabs) # Set output mode to tab-separated values
    )?
    (
        --append(-append) # Append database to end of file (apndvfs)
        | --deserialize(-deserialize) # Open database into memory via sqlite3_deserialize()
        | --zip(-zip) # Open target file as a ZIP archive
    )?
    (
        --header(-header) # Display column headers in query results
        | --noheader(-noheader) # Omit column headers in query results
    )?
    (
        --eqp(-eqp) # Automatically run EXPLAIN QUERY PLAN
        | --eqpfull(-eqpfull) # Run full bytecode + EXPLAIN QUERY PLAN
    )?
    --cmd(-cmd)*: string # Run SQL or dot-command before reading stdin
    --backslash(-backslash) # Evaluate C-style backslash escapes in SQL input
    --echo(-echo) # Print inputs before execution
    --escape(-escape): string@$SQLITE_ESCAPES # Control-character escaping mode
    --help(-help) # Show command-line usage help
    --newline(-newline): string # Set output row separator (default '\n')
    --nullvalue(-nullvalue): string # Set text printed for NULL values
    --scanstats(-scanstats) # Print query planner scan statistics
    --screenwidth(-screenwidth): int # Set default terminal width (minimum 2)
    --separator(-separator): string # Set output column separator (default '|')
    --stats(-stats) # Print memory stats before each statement finalize
    --test-argv(-test-argv) # Print parsed argv[] entries and exit
    --test-parse(-test-parse) # Summarize parsed SQL blocks without executing
    --v(-v) # Show each passing .check dot-command
    --version(-version) # Show SQLite library version and source ID
)

# Options for `.archive` / `sqlar` mode (`arParseCommand` in `shell.c.in`).
type sqlite-sqlar-flags = (
    (
        --create(-c) # Create a new SQL archive
        | --extract(-x) # Extract files from archive
        | --insert(-i) # Insert or overwrite files unconditionally
        | --list(-t) # List contents of archive
        | --remove(-r) # Remove entries from archive
        | --update(-u) # Add new or modified files to archive
        | --help(-h) # Show SQLite archive mode help
    )
    --verbose(-v) # Print each filename as it is processed
    --file(-f): path # Operate on specified archive file
    --append(-a): path # Open archive file using apndvfs VFS
    --directory(-C): directory@cwd # Read or extract files relative to directory
    --dryrun(-n) # Show SQL statements without executing them
    --debug # Show multi-pass dry-run SQL trace
    --glob(-g) # Match archive entry names with GLOB patterns
)

# Interactive SQLite shell or batch SQL / dot-command runner.
@example "Open an interactive shell against an existing database" "sqlite3 <path_to_database_sqlite3>"
@example "Execute an SQL statement against a database and then exit" "sqlite3 <path_to_database_sqlite3> '<SELECT_FROM_some_table>'"
@example "Create database and launch interactive shell" "sqlite3 <database>"
@example "Create table" 'sqlite3 <database> "create table os(id integer primary key, name text, year integer);"'
@example "Insert data" r#'sqlite3 <database> "insert into 'os' values(1,'linux',1991);"'#
@example "List tables" 'sqlite3 <database> ".tables"'
@example "Describe table" r#'sqlite3 <database> ".schema 'os'"'#
@example "View records in table" r#'sqlite3 <database> "select * from 'os';"'#
@example "View records in table conditionally" r#'sqlite3 <database> "select * from 'os' where year='1991';"'#
@example "View records with fuzzy matching" r#'sqlite3 <database> "select * from 'os' where year like '19%';"'#
@example "Create a table named `cities` and import a csv into it" 'sqlite3 <database> ".import /path/to/city.csv cities"'
export extern sqlite3 [
    ...sqlite-engine-flags
    ...sqlite-query-flags
    database?: sqlite-db # Database file, ':memory:', or 'file:...' URI
    ...sql: string@$SQLITE_STATEMENTS # SQL statements or dot-commands
]

# SQLite Archive (`sqlar` / ZIP) management mode (`-A` / `--A`).
export extern sqlite3 [
    ...sqlite-engine-flags
    (
        --append(-append) # Append database to end of file (apndvfs)
        | --deserialize(-deserialize) # Open database via sqlite3_deserialize()
        | --zip(-zip) # Open target file as a ZIP archive
    )?
    (--A(-A)) # Run '.archive' command and exit
    database?: sqlite-db # Database or archive file when -f is omitted
    ...files: path # Files or archive member paths
]

@prefix
export extern "sqlite3 --A" [
    ...sqlite-sqlar-flags
]

# Subprocess `.sql` test runner mode (`-runtests` / `--runtests`).
export extern sqlite3 [
    ...sqlite-engine-flags
    ...sqlite-query-flags
    (--runtests(-runtests)) # Run SQL test scripts in subprocesses
    ...scripts: path # SQL test script files to execute
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
