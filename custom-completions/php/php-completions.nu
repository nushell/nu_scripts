# Completions for php, the PHP CLI interpreter and built-in web server (php-src sapi/cli/php_cli.c).
# Load with `use php-completions.nu *`.

const PHP_INI_KEYS = {
    memory_limit: "Maximum amount of memory a script may consume (e.g. 512M, 1G, -1)"
    error_reporting: "Error reporting bitmask level (e.g. E_ALL, -1, 0)"
    display_errors: "Print errors to stdout/stderr (On, Off, stderr)"
    display_startup_errors: "Display errors occurring during PHP startup sequence"
    log_errors: "Log script errors to the server or file error log"
    error_log: "File path or 'syslog' destination for logged PHP errors"
    max_execution_time: "Maximum time in seconds a script may run (0 = unlimited in CLI)"
    max_input_time: "Maximum time in seconds spent parsing request input"
    max_input_vars: "Maximum number of GET/POST/COOKIE input variables accepted"
    post_max_size: "Maximum size of POST request data"
    upload_max_filesize: "Maximum allowed size for uploaded files"
    file_uploads: "Whether to allow HTTP file uploads (On or Off)"
    default_charset: "Default character encoding sent in Content-Type header (UTF-8)"
    "date.timezone": "Default timezone used by all date/time functions (e.g. UTC)"
    include_path: "Colon/semicolon-separated list of directories for require/include"
    extension: "Dynamic loadable PHP extension (.so / .dll) to enable"
    zend_extension: "Full path or name of Zend engine extension (e.g. opcache, xdebug)"
    extension_dir: "Directory in which loadable extensions reside"
    auto_prepend_file: "File automatically parsed before the main script"
    auto_append_file: "File automatically parsed after the main script"
    open_basedir: "Limit file operations to the specified directory tree"
    allow_url_fopen: "Allow treatment of URLs as files by fopen wrappers"
    allow_url_include: "Allow include/require of remote URL streams"
    disable_functions: "Comma-separated list of built-in functions to disable"
    disable_classes: "Comma-separated list of built-in classes to disable"
    expose_php: "Include X-Powered-By PHP version header in responses"
    short_open_tag: "Allow the <? short PHP open tag"
    "zend.assertions": "Compile and execute assert() calls (1 = active, 0 = skip, -1 = production)"
    "assert.exception": "Throw AssertionError on failed assertions (1 or 0)"
    "zend.detect_unicode": "Check for BOM and multibyte characters in source files"
    "zend.multibyte": "Enable parsing of source files in multibyte encodings"
    realpath_cache_size: "Size of realpath() lookup cache (e.g. 4096K)"
    realpath_cache_ttl: "Duration in seconds to cache realpath() information"
    "opcache.enable": "Enable Zend OPcache bytecode caching"
    "opcache.enable_cli": "Enable Zend OPcache for the PHP CLI binary"
    "opcache.jit": "OPcache JIT mode or CRTO flags (tracing, function, 1255, off)"
    "opcache.jit_buffer_size": "Shared memory reserved for compiled JIT code (e.g. 128M)"
    "opcache.memory_consumption": "OPcache shared memory storage size in megabytes"
    "opcache.max_accelerated_files": "Maximum number of scripts in the OPcache hash table"
    "opcache.validate_timestamps": "Check script timestamps for updates in OPcache"
    "phar.readonly": "Disallow creation or modification of Phar archives (0 to enable writes)"
    "xdebug.mode": "Xdebug active modes (off, develop, coverage, debug, gcstats, profile, trace)"
    "xdebug.start_with_request": "Start Xdebug feature at request beginning (yes, no, trigger, default)"
    "xdebug.client_host": "Host where Xdebug connects for step debugging"
    "xdebug.client_port": "TCP port where Xdebug connects for step debugging (default: 9003)"
    "pcov.enabled": "Enable PCOV code-coverage driver (1 or 0)"
    "session.save_handler": "Handler used to store and retrieve session data (files, redis)"
    "session.save_path": "Directory or DSN argument passed to the session storage handler"
    "curl.cainfo": "Path to CA bundle file for CURLOPT_CAINFO"
    "openssl.cafile": "Location of Certificate Authority file on local filesystem"
}

const PHP_EXTENSIONS = [
    bcmath
    bz2
    calendar
    Core
    ctype
    curl
    date
    dom
    exif
    FFI
    fileinfo
    filter
    ftp
    gd
    gettext
    gmp
    hash
    iconv
    intl
    json
    ldap
    libxml
    mbstring
    mysqli
    mysqlnd
    openssl
    pcntl
    pcre
    PDO
    pdo_mysql
    pdo_pgsql
    pdo_sqlite
    pgsql
    Phar
    posix
    random
    readline
    redis
    Reflection
    session
    shmop
    SimpleXML
    soap
    sockets
    sodium
    SPL
    sqlite3
    standard
    tidy
    tokenizer
    xdebug
    xml
    xmlreader
    xmlwriter
    xsl
    "Zend OPcache"
    zip
    zlib
]

const PHP_ZEND_EXTENSIONS = [
    "Zend OPcache"
    xdebug
    blackfire
]

type php-ini-directive = [directive: oneof<string@$PHP_INI_KEYS, string> ("=" value: text)?]
type php-server-addr = [
    host: oneof<string@hosts, string> ":" port: int
    | "[" ipv6: text "]:" port: int
]

# Shared PHP startup, INI, and execution flags from sapi/cli/php_cli.c OPTIONS[]
type php-base-flags = (
    --php-ini(-c): path  # Look for php.ini in this directory or use this specific INI file
    --no-php-ini(-n)  # Do not load any php.ini configuration file
    --define(-d)*: php-ini-directive  # Define INI entry foo[=bar]
    --zend-extension(-z)*: path  # Load Zend extension file
    --profile-info(-e)  # Generate extended opcode information for debuggers and profilers
    --no-chdir(-C)  # Do not chdir to the script directory (CGI compatibility no-op)
    --no-header(-q)  # Quiet-mode: suppress HTTP header output (CGI compatibility no-op)
    --hide-args(-H)  # Hide script name and passed arguments from external process tools (ps)
    --repeat: int  # Repeat script execution N times
)

type php-file-mode = (
    (
        --syntax-check(-l)  # Syntax check only (lint)
        | --syntax-highlight(-s --syntax-highlighting)  # Output HTML syntax-highlighted source
        | --strip(-w)  # Output source with stripped comments and whitespace
    )?
)

# Parse and execute a PHP script file (or read script from STDIN), passing trailing args in $argv.
@options-first
@example "Start PHP's built-in web server for the current Laravel application" "php artisan serve"
@example "Start an interactive PHP command-line interface" "php artisan tinker"
@example "Generate a new Eloquent model class with a migration, factory, and resource controller" "php artisan make:model <ModelName> --all"
@example "Display a list of all available commands" "php artisan help"
@example "Start PHP's built-in web server for the current Yii application" "php yii <serve>"
@example "Generate a controller, views, and related files for the CRUD actions on the specified model class" "php yii <gii_crud> --modelClass=<ModelName> --controllerClass=<ControllerName>"
@example "Display help" "php yii <help>"
@example "Parse and execute a PHP script" "php <path_to_file>"
@example "Check syntax on (i.e. lint) a PHP script" "php -l <path_to_file>"
@example "Run PHP interactively" "php -a"
@example "Run PHP code (Notes: Don't use `<? ?>` tags; escape double quotes with backslash)" 'php -r "<code>"'
@example "Start a PHP built-in web server in the current directory" "php -S <host>:<port>"
@example "List installed PHP extensions" "php -m"
@example "Display information about the current PHP configuration" "php -i"
@example "Display information about a specific function" "php --rf <function_name>"
@example "View the php version" "php -v"
@example "Lint a php file" "php -l file.php"
@example "Locate the system's php.ini files" 'php -i | grep "php.ini"'
@example "Start a local webserver for the cwd on port 3000 (requires php >= 5.4)" "php -S localhost:3000"
export extern php [
    ...php-base-flags
    ...php-file-mode
    script?: path  # PHP script file to execute
    ...args: string  # Arguments passed to the PHP script in $argv
]

# Parse and execute an explicit `-f <file>` PHP script, passing trailing args in $argv.
@options-first
export extern php [
    ...php-base-flags
    ...php-file-mode
    (--file(-f): path)  # Parse and execute the specified PHP file
    ...args: string  # Arguments passed to the PHP script in $argv
]

# Run inline PHP `<code>` directly without `<?php ... ?>` tags (`-r`).
@options-first
export extern php [
    ...php-base-flags
    (--run(-r): string)  # Run PHP code directly without script tags
    ...args: string  # Arguments passed to the evaluated code in $argv
]

# Process STDIN line-by-line with optional begin (`-B`) and end (`-E`) blocks (`-R` or `-F`).
@options-first
export extern php [
    ...php-base-flags
    --process-begin(-B): string  # PHP code to run before processing STDIN lines
    (
        --process-code(-R): string  # PHP code to run for every input line ($argn, $argi)
        | --process-file(-F): path  # PHP file to parse and execute for every input line
    )
    --process-end(-E): string  # PHP code to run after processing all input lines
    ...args: string  # Arguments available in $argv during STDIN processing
]

# Start the built-in PHP HTTP development web server (`-S <addr>:<port> [-t <docroot>] [router]`).
@options-first
export extern php [
    ...php-base-flags
    (--server(-S): php-server-addr)  # Built-in web server bind address and TCP port (<host>:<port>)
    --docroot(-t): directory  # Document root directory for the built-in web server
    router?: path  # Optional PHP router script invoked on every HTTP request
]

# Run interactive shell (`-a`) or inspect PHP build, INI, module, and Reflection metadata.
export extern php [
    ...php-base-flags
    (
        --interactive(-a)  # Run PHP interactively (readline shell)
        | --info(-i)  # Print phpinfo() diagnostic configuration dump
        | --modules(-m)  # List compiled-in and loaded PHP and Zend modules
        | --version(-v)  # Print PHP version and Zend Engine details
        | --help(-h -? --usage)  # Display CLI usage summary
        | --ini[=]: string@[diff]  # Show loaded php.ini file paths, or --ini=diff for non-default settings
        | --rf(--rfunction): string  # Show Reflection signature and details for function <name>
        | --rc(--rclass): string  # Show Reflection details for class, interface, trait, or enum <name>
        | --re(--rextension): string@$PHP_EXTENSIONS | string  # Show Reflection constants, functions, and classes of extension <name>
        | --rz(--rzendextension): string@$PHP_ZEND_EXTENSIONS | string  # Show Reflection information for Zend extension <name>
        | --ri(--rextinfo): string@$PHP_EXTENSIONS | string  # Show phpinfo() configuration section for extension <name>
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
