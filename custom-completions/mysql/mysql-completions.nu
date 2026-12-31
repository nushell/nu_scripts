# Completions for the MySQL and MariaDB command-line client, written in the completion language.
#
# Databases (`--database` and the positional) are listed by the server itself, reached with the
# host, port, socket, user and option files written on the line; the query never asks for a
# password, so it lists nothing when one is needed beyond the option files (~/.my.cnf).
# Contradicting options (`--column-names`/`--skip-column-names`, `--ssl`/`--skip-ssl`, the output
# formats …) exclude each other.

# Character sets the client is commonly built with.
const mysql_charsets = {
    utf8mb4: "UTF-8, up to 4 bytes per character"
    utf8mb3: "UTF-8, up to 3 bytes per character"
    utf8: "Alias of utf8mb3 (utf8mb4 on newer servers)"
    latin1: "cp1252 West European"
    ascii: "US ASCII"
    binary: "Binary pseudo charset"
    utf16: "UTF-16 Unicode"
    utf32: "UTF-32 Unicode"
    ucs2: "UCS-2 Unicode"
    cp1250: "Windows Central European"
    cp1251: "Windows Cyrillic"
    gbk: "GBK Simplified Chinese"
    big5: "Big5 Traditional Chinese"
    sjis: "Shift-JIS Japanese"
    euckr: "EUC-KR Korean"
}

# The SSL modes of `--ssl-mode` (MySQL).
const mysql_ssl_modes = {
    DISABLED: "Unencrypted connection"
    PREFERRED: "Encrypt if the server supports it (default)"
    REQUIRED: "Encrypt, without verifying the server"
    VERIFY_CA: "Encrypt and verify the server's certificate"
    VERIFY_IDENTITY: "Encrypt and verify the certificate and host name"
}

# The protocol compression algorithms of `--compression-algorithms` (MySQL).
const mysql_compression_algorithms = {
    zlib: "zlib compression"
    zstd: "Zstandard compression"
    uncompressed: "No compression"
}

# The databases the server shows to the connection written on the line; none when it cannot
# be reached within a second or wants a password.
@refresh 30sec
def mysql-databases [
    --host: string
    --port: int
    --socket: path
    --user: string
    --defaults-file: path
    --defaults-extra-file: path
    --login-path: string
]: nothing -> table<value: string, description: string> {
    let options = [
        (if $defaults_file != null { $'--defaults-file=($defaults_file)' })
        (if $defaults_extra_file != null { $'--defaults-extra-file=($defaults_extra_file)' })
        (if $login_path != null { $'--login-path=($login_path)' })
        (if $host != null { $'--host=($host)' })
        (if $port != null { $'--port=($port)' })
        (if $socket != null { $'--socket=($socket)' })
        (if $user != null { $'--user=($user)' })
    ] | compact
    let out = try {
        ^mysql ...$options --batch --skip-column-names --connect-timeout=1 -e 'show databases' | complete
    } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it != '' | each {|db| {value: $db, description: 'database'} }
}

# Run SQL statements on a MySQL or MariaDB server.
@at-most-one [--skip-ssl --ssl-mode]
@at-most-one [--no-defaults --defaults-file]
@at-most-one [--no-defaults --defaults-extra-file]
@example "Connect to a database" "mysql <database_name>"
@example "Connect to a database, user will be prompted for a password" "mysql -u <user> -p <database_name>"
@example "Connect to a database on another host" "mysql -h <database_host> <database_name>"
@example "Connect to a database through a Unix socket" "mysql -S <path_to_socket_sock>"
@example "Execute SQL statements in a script file (batch file)" 'mysql -e "source <filename_sql>" <database_name>'
@example "Restore a database from a backup created with `mysqldump` (user will be prompted for a password)" "open --raw <path_to_backup_sql> | mysql -u <user> -p <database_name>"
@example "Restore all databases from a backup (user will be prompted for a password)" "open --raw <path_to_backup_sql> | mysql -u <user> -p"
@example "Connect to a database" "mysql -h <host> -u <username> -p"
@example "Restore all databases" "mysql -u <username> -p  < ~/fulldump.sql"
@example "Create database" 'mysql -u <user> -p -e "create database <database> character set UTF8mb4 collate utf8mb4_bin"'
@example "Import database" "mysql -u <user> -p <database> <path>"
export extern mysql [
    --host(-h): string@hosts                         # Connect to this host
    --user(-u): string@users                         # Log in as this user
    --port(-P): int                                  # Port to connect to
    --database(-D): string@mysql-databases           # Database to use
    --execute(-e): string                       # Run one statement and exit
    (
        | --socket(-S): path                         # Socket to connect through
        | --pipe(-W)                                 # Connect via a named pipe
    )?
    --protocol: string@[tcp socket pipe memory] # Protocol to use
    --bind-address: string                           # Connect from this local address
    --default-auth: string                           # Client authentication plugin to use
    --plugin-dir: directory                          # Directory of client plugins
    --default-character-set: string@$mysql_charsets  # Character set to use
    --connect-timeout: int                           # Seconds to wait for the connection
    --defaults-file: path                            # Only read default options from this file
    --defaults-extra-file: path                      # Read this file after the global option files
    --login-path: string                        # Read this path from the login file
    --no-defaults                                    # Do not read default options from any option file
    --init-command: string                      # SQL to run after connecting
    --ssl-ca: path                                   # CA file in PEM format
    --ssl-cert: path                                 # X509 certificate in PEM format
    --ssl-key: path                                  # X509 key in PEM format
    --ssl-mode: string@$mysql_ssl_modes              # SSL connection mode (MySQL)
    (
        | --ssl                                      # Enable SSL for the connection
        | --skip-ssl                                 # Disable SSL for the connection
    )?
    --ssl-verify-server-cert                         # Verify the server's Common Name against its host name
    --ssl-capath: directory                          # Directory of trusted CA certificates
    --ssl-cipher: string                             # Ciphers allowed for TLSv1.2 and below
    --ssl-crl: path                                  # Certificate revocation list
    --ssl-crlpath: directory                         # Directory of certificate revocation lists
    --tls-version: list<string@[TLSv1.2 TLSv1.3]>    # TLS versions allowed (MySQL)
    --tls-ciphersuites: string                       # Ciphersuites allowed for TLSv1.3 (MySQL)
    --compression-algorithms: list<string@$mysql_compression_algorithms>  # Compression algorithms allowed (MySQL)
    --zstd-compression-level: int                    # Compression level for zstd, 1 to 22 (MySQL)
    --delimiter: string                              # Statement delimiter (default ;)
    --max-allowed-packet: string                     # Largest packet to send or receive, e.g. 64M
    --net-buffer-length: string                      # Size of the communication buffer
    --select-limit: int                              # Most rows a SELECT returns with --safe-updates
    --max-join-size: int                             # Most rows a join reads with --safe-updates
    --defaults-group-suffix: string                  # Also read option groups with this suffix
    --character-sets-dir: directory                  # Directory of the character set definitions
    --binary-as-hex                                  # Show binary values in hexadecimal
    --tee: path                                      # Append everything to this file
    --abort-source-on-error                          # Abort `source` operations on an error
    (
        | --auto-rehash                              # Enable automatic rehashing
        | --disable-auto-rehash(-A)                  # Disable automatic rehashing
    )?
    --auto-vertical-output                           # Switch to vertical output when a result is too wide
    --batch(-B)                                      # Batch mode results
    --binary-mode                                    # Binary input mode
    (
        | --column-names                             # Write column names in results
        | --skip-column-names(-N)                    # Do not write column names in results
    )?
    --column-type-info(-m)                           # Display result set metadata
    (
        | --comments(-c)                             # Preserve comments in statements
        | --skip-comments                            # Discard comments in statements
    )?
    --compress(-C)                                   # Compress all information
    --debug                                          # Write a debugging log
    --debug-check                                    # Print some debugging information
    --debug-info(-T)                                 # Print debugging information and memory and CPU usage
    (
        | --named-commands(-G)                       # Enable named mysql commands
        | --skip-named-commands                      # Disable named commands
        | --disable-named-commands                   # Disable named commands
    )?
    --force(-f)                                      # Continue even if an SQL error occurs
    (
        | --html(-H)                                 # Produce HTML output
        | --xml(-X)                                  # Produce XML output
        | --table(-t)                                # Display output in table format
        | --vertical(-E)                             # Print query output rows vertically
    )?
    --ignore-spaces(-i)                              # Ignore spaces after function names
    (
        | --line-numbers                             # Write line numbers for errors
        | --skip-line-numbers(-L)                    # Do not write line numbers for errors
    )?
    --local-infile                                   # Enable LOCAL capability for LOAD DATA INFILE
    --no-beep(-b)                                    # Do not beep when errors occur
    --one-database(-o)                               # Ignore statements for other databases
    (
        | --pager[=]: string                    # Page query output through this command
        | --skip-pager                               # Disable paging
    )?
    --password(-p)[=]: string                   # Password (prompted for if none is attached)
    (
        | --progress-reports                         # Get progress reports for long running commands
        | --skip-progress-reports                    # Disable progress reports
    )?
    --quick(-q)                                      # Print each row as it is received
    --raw(-r)                                        # Disable character escaping
    (
        | --reconnect                                # Reconnect when the connection is lost
        | --disable-reconnect                        # Do not reconnect when the connection is lost
    )?
    --safe-updates(-U --i-am-a-dummy)                # Only allow statements that specify which rows to modify
    --secure-auth                                    # Do not send passwords in the old format
    --show-warnings                                  # Show warnings after every statement
    --sigint-ignore                                  # Ignore SIGINT signals
    (
        | --silent(-s)*                              # Silent mode
        | --verbose(-v)*                             # Verbose mode
    )?
    --unbuffered(-n)                                 # Flush the buffer after each query
    --wait(-w)                                       # Wait and retry if the connection cannot be established
    database?: string@mysql-databases                # Database to use when --database is not given
]

# Print help, the version or the default options.
export extern mysql [
    (
        | --help            # Display a help message
        | --version(-V)     # Display version information
        | --print-defaults  # Print the program argument list and exit
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
