# Completions for pecl, the PHP Extension Community Library installer (pear-core scripts/peclcmd.php & PEAR/Command/*.php).
# Load with `use pecl-completions.nu *`.

const PECL_CONFIG_KEYS = {
    default_channel: "Default channel used for unqualified package operations (pecl.php.net)"
    preferred_mirror: "Preferred mirror server for the active channel"
    remote_config: "URL (ftp/ftps/http/ssh) of a remote PEAR/PECL configuration file"
    auto_discover: "Automatically discover unknown channels on install (0 or 1)"
    master_server: "Master PEAR/PECL channel server hostname"
    http_proxy: "HTTP proxy (host:port or http://user:pass@host:port) for downloads"
    php_dir: "Directory where PEAR PHP files and registry metadata are installed"
    ext_dir: "Directory where compiled PHP C extensions (.so / .dll) are installed"
    doc_dir: "Directory where package documentation files are installed"
    bin_dir: "Directory where package executable scripts are installed"
    data_dir: "Directory where package data files are installed"
    cfg_dir: "Directory where user-editable package configuration files are installed"
    www_dir: "Directory where package web frontend files are installed"
    man_dir: "Directory where Unix manual pages are installed"
    test_dir: "Directory where package test scripts are installed"
    cache_dir: "Directory used for XML-RPC and REST channel metadata cache"
    temp_dir: "Directory used for temporary build and extraction directories"
    download_dir: "Directory where downloaded package tarballs are stored"
    php_bin: "Full path to the CLI PHP binary used to run scripts and tests"
    php_prefix: "Optional program-prefix prepended to phpize / php-config"
    php_suffix: "Optional program-suffix appended to phpize / php-config"
    php_ini: "Path to php.ini updated when enabling newly installed PECL extensions"
    metadata_dir: "Directory where PEAR registry metadata (.registry, .channels) resides"
    username: "Authenticated username for the active channel"
    password: "Authenticated password for the active channel"
    verbose: "Verbosity level (0 = quiet, 1 = normal, 2 = verbose, 3 = debug)"
    preferred_state: "Minimum release stability accepted (stable, beta, alpha, devel, snapshot)"
    umask: "Octal file creation mask applied when installing files"
    cache_ttl: "Time-to-live in seconds for cached channel REST responses"
    sig_type: "Package signature tool type (gpg)"
    sig_bin: "Path to the GnuPG (gpg) executable"
    sig_keyid: "GnuPG key ID used by 'pecl sign'"
    sig_keydir: "Directory containing trusted GnuPG keyrings"
}

const PECL_CONFIG_LAYERS = {
    user: "Per-user configuration layer (~/.pearrc)"
    system: "System-wide configuration layer (pear.conf)"
    default: "Built-in fallback configuration values"
}

const PECL_STATES = {
    stable: "Production-ready stable releases"
    beta: "Feature-complete beta test releases"
    alpha: "Early alpha preview releases"
    devel: "In-development releases"
    snapshot: "Automated VCS snapshot builds"
}

const PECL_CHANNELS = {
    "pecl.php.net": "Official PHP Extension Community Library channel (alias: pecl)"
    pecl: "Official PECL channel alias"
    "pear.php.net": "Official PHP Extension and Application Repository channel (alias: pear)"
    pear: "Official PEAR channel alias"
    __uri: "Pseudo-channel for direct URI package installations"
    "doc.php.net": "PHP documentation channel"
}

const PECL_PACKAGES = [
    apcu
    ast
    amqp
    couchbase
    decimal
    ds
    ev
    event
    excimer
    gearman
    gnupg
    grpc
    igbinary
    imagick
    inotify
    lzf
    mailparse
    maxminddb
    mcrypt
    memcache
    memcached
    mongodb
    msgpack
    oauth
    opencensus
    opentelemetry
    openswoole
    parallel
    pcov
    pq
    protobuf
    psr
    raphf
    rdkafka
    redis
    Scrypt
    simdjson
    solr
    spx
    ssh2
    stomp
    swoole
    timezonedb
    uopz
    uploadprogress
    uuid
    vips
    xdebug
    xhprof
    xlswriter
    yaml
    yar
    zstd
]

const PECL_RELATIONS = [
    "<"
    lt
    "<="
    le
    ">"
    gt
    ">="
    ge
    "=="
    "="
    eq
    "!="
    "<>"
    ne
]

const PECL_HELP_SUBJECTS = [
    options
    shortcuts
    version
    build
    bundle
    channel-add
    channel-alias
    channel-delete
    channel-discover
    channel-info
    channel-login
    channel-logout
    channel-update
    clear-cache
    config-create
    config-get
    config-help
    config-set
    config-show
    convert
    cvsdiff
    cvstag
    download
    download-all
    info
    install
    list
    list-all
    list-channels
    list-files
    list-upgrades
    login
    logout
    makerpm
    package
    package-dependencies
    package-validate
    pickle
    remote-info
    remote-list
    run-scripts
    run-tests
    search
    shell-test
    sign
    svntag
    uninstall
    update-channels
    upgrade
    upgrade-all
]

type pecl-cfg-key = string@$PECL_CONFIG_KEYS | string
type pecl-cfg-assign = [key: pecl-cfg-key "=" value: text]
type pecl-ver-or-state = string@$PECL_STATES | text
type pecl-package-spec = [
    pkg: string@$PECL_PACKAGES ("-" ver_or_state: pecl-ver-or-state)?
    | chan: string@$PECL_CHANNELS "/" pkg: oneof<string@$PECL_PACKAGES, string> ("-" ver_or_state: pecl-ver-or-state)?
]
type pecl-package-or-file = pecl-package-spec | path | string

# PECL command-line installer for PHP C extensions (root flags precede the subcommand).
export extern pecl [
    -c: path  # Read user configuration from this file instead of ~/.pearrc
    -C: path  # Read system configuration from this file
    -d*: pecl-cfg-assign  # Set user configuration variable (foo=bar)
    -D*: pecl-cfg-assign  # Set system configuration variable (foo=bar)
    -G  # Start in graphical (Gtk2) frontend mode
    -s  # Store modified user configuration and exit if no command is given
    -S  # Store modified system configuration and exit if no command is given
    -u*: pecl-cfg-key  # Unset variable in the user configuration
    -v*  # Increase verbosity level (default: 1)
    -q*  # Be quiet: decrease verbosity level
    -V  # Print PECL, PEAR, PHP, and Zend Engine version information
    -h(-?)  # Display command list and usage help
]

# Build a PHP C extension from source using phpize, configure, and make.
export extern "pecl build(b)" [
    --configureoptions(-D): string  # Space-delimited configure options (OPTION1=VAL ...)
    package_xml?: path  # Path to package.xml (defaults to ./package.xml)
]

# Unpack a PECL extension tarball into the current directory or ext/.
export extern "pecl bundle(bun)" [
    --destination(-d): directory  # Destination directory for unpacking
    --force(-f)  # Force unpacking even if package validation reports errors
    package: pecl-package-or-file  # PECL package name or local tarball
]

# Register a private channel from a local file or remote channel.xml URL.
export extern "pecl channel-add(ca)" [
    channel_xml: path | string  # Local path or URL to channel.xml
]

# Assign a short alias to an existing registered channel.
export extern "pecl channel-alias(cha)" [
    channel: string@$PECL_CHANNELS | string  # Registered channel name
    alias: string  # New short alias for the channel
]

# Remove a registered channel that has no installed packages.
export extern "pecl channel-delete(cde)" [
    channel: string@$PECL_CHANNELS | string  # Registered channel name to remove
]

# Discover and initialize a channel directly from its server hostname.
export extern "pecl channel-discover(di)" [
    channel: string@$PECL_CHANNELS | string  # Channel server hostname (or user:pass@host)
]

# Display detailed metadata and REST endpoints of a registered channel.
export extern "pecl channel-info(ci)" [
    channel: string@$PECL_CHANNELS | string  # Registered channel name or alias
]

# Authenticate and store credentials for a remote channel server.
export extern "pecl channel-login(cli)" [
    channel?: string@$PECL_CHANNELS | string  # Channel name (defaults to default_channel)
]

# Delete stored authentication credentials for a remote channel server.
export extern "pecl channel-logout(clo)" [
    channel?: string@$PECL_CHANNELS | string  # Channel name (defaults to default_channel)
]

# Refresh channel.xml metadata for an existing registered channel.
export extern "pecl channel-update(cu)" [
    --force(-f)  # Force download of channel.xml even if unchanged
    --channel(-c): string@$PECL_CHANNELS | string  # Channel name to update
    channel?: path | string@$PECL_CHANNELS | string  # Channel name or channel.xml path/URL
]

# Clear the local REST and XML-RPC web services metadata cache.
export extern "pecl clear-cache(cc)" [
]

# Create a default PEAR/PECL configuration file rooted under <root_path>.
export extern "pecl config-create(coc)" [
    --windows(-w)  # Create a configuration file using Windows directory layout
    root_path: directory  # Base root prefix directory for all subdirectories
    filename: path  # Output path for the new configuration file
]

# Print the value of a single PECL/PEAR configuration setting.
export extern "pecl config-get(cg)" [
    --channel(-c): string@$PECL_CHANNELS | string  # Query configuration for a specific channel
    parameter: pecl-cfg-key  # Configuration parameter name
    layer?: string@$PECL_CONFIG_LAYERS  # Configuration layer (user, system, default)
]

# Display documentation for one or all configuration parameters.
export extern "pecl config-help(ch)" [
    parameter?: pecl-cfg-key  # Configuration parameter name (omit to list all)
]

# Change the value of a PECL/PEAR configuration parameter.
export extern "pecl config-set(cs)" [
    --channel(-c): string@$PECL_CHANNELS | string  # Update configuration for a specific channel
    parameter: pecl-cfg-key  # Configuration parameter name
    value: string  # New value for the parameter
    layer?: string@$PECL_CONFIG_LAYERS  # Target layer to modify (default: user)
]

# Show all configuration settings in the active or chosen layer.
export extern "pecl config-show(csh)" [
    --channel(-c): string@$PECL_CHANNELS | string  # Show configuration for a specific channel
    layer?: string@$PECL_CONFIG_LAYERS  # Configuration layer (user, system, default)
]

# Convert a legacy package.xml 1.0 manifest to package.xml 2.0 format.
export extern "pecl convert(c2)" [
    --flat(-f)  # Do not group/beautify the generated filelist hierarchy
    descfile?: path  # Input package.xml 1.0 path (default: package.xml)
    descfile2?: path  # Output package.xml 2.0 path (default: package2.xml)
]

# Run `cvs diff` across all files listed in a package.xml manifest.
export extern "pecl cvsdiff(cd)" [
    (
        --quiet(-q)  # Suppress non-essential CVS status messages
        | --reallyquiet(-Q)  # Suppress all CVS status messages
    )?
    --date(-D): string  # Diff against revision as of DATE
    --release(-R): string  # Diff against the tag for package release REL
    --revision(-r): string  # Diff against CVS revision REV
    (
        --context(-c)  # Generate context diff
        | --unified(-u)  # Generate unified diff
    )?
    --ignore-case(-i)  # Ignore upper/lower case differences
    --ignore-whitespace(-b)  # Ignore changes in amount of whitespace
    --ignore-blank-lines(-B)  # Ignore insertions or deletions of blank lines
    --brief  # Report only whether files differ
    --dry-run(-n)  # Print commands without executing them
    (...files: path)+  # package.xml file(s) to diff
]

# Set or delete a CVS release tag on all files in a package.xml manifest.
export extern "pecl cvstag(ct)" [
    (
        --quiet(-q)  # Suppress non-essential CVS messages
        | --reallyquiet(-Q)  # Suppress all CVS messages
    )?
    (
        --slide(-F)  # Move (slide) existing release tag
        | --delete(-d)  # Delete existing release tag
    )?
    --dry-run(-n)  # Print CVS tag commands without executing them
    package_xml: path  # Package manifest file (package.xml)
    ...files: path  # Additional files to include in the tag operation
]

# Download one or more PECL extension tarballs without installing them.
export extern "pecl download(d)" [
    --nocompress(-Z)  # Download uncompressed (.tar) archive instead of .tgz
    (...packages: pecl-package-or-file)+  # Packages to download (e.g. redis, redis-6.0.2, xdebug-beta)
]

# Mirror all available packages within preferred_state from a channel.
export extern "pecl download-all(da)" [
    --channel(-c): string@$PECL_CHANNELS | string  # Channel to download all packages from
]

# Display detailed metadata about an installed package or local tarball.
@example "Display information about a specific package" "pecl info <package>"
export extern "pecl info(in)" [
    package: pecl-package-or-file  # Installed package name, local tarball, or package.xml
]

# Download, compile, and install one or more PECL extensions.
@example "Install a package" "pecl install <package>"
export extern "pecl install(i)" [
    --force(-f)  # Overwrite newer or already installed package versions
    --loose(-l)  # Do not enforce recommended dependency version checks
    (
        --nodeps(-n)  # Ignore all dependencies and install anyway
        | --alldeps(-a)  # Install all required and optional dependencies
        | --onlyreqdeps(-o)  # Install all required dependencies automatically
    )?
    --register-only(-r)  # Register package in the registry without installing files
    --soft(-s)  # Fail silently or upgrade if already installed
    --nobuild(-B)  # Install source files without compiling C extensions
    --configureoptions(-D): string  # Space-delimited ./configure options (e.g. enable-redis-igbinary=yes)
    --nocompress(-Z)  # Request uncompressed (.tar) archives when downloading
    --installroot(-R): directory  # Prefix root directory (INSTALL_ROOT) for staged installs
    --packagingroot(-P): directory  # Prefix root directory for RPM/deb binary packaging
    --ignore-errors  # Continue installation even when errors occur
    --offline(-O)  # Do not contact remote channel servers or download URLs
    --pretend(-p)  # Dry run: only list packages that would be downloaded
    (...packages: pecl-package-or-file)+  # Packages, tarballs, URLs, or package.xml manifests to install
]

# List installed packages in the default channel (or files in one package).
export extern "pecl list(l)" [
    --channel(-c): string@$PECL_CHANNELS | string  # List installed packages from this channel
    --allchannels(-a)  # List installed packages across all registered channels
    --channelinfo(-i)  # Output full channel-qualified package data
    package?: string@$PECL_PACKAGES | string  # Optional installed package name to list files for
]

# List all packages available on the remote channel server.
export extern "pecl list-all(la)" [
    --channel(-c): string@$PECL_CHANNELS | string  # Specify channel other than default_channel
    --channelinfo(-i)  # Output full channel-qualified metadata
]

# List all channels currently registered in the local registry.
export extern "pecl list-channels(lc)" [
]

# List every installed file belonging to an installed package.
export extern "pecl list-files(fl)" [
    package: string@$PECL_PACKAGES | string  # Name of the installed package
]

# List installed packages that have newer releases on their channel server.
export extern "pecl list-upgrades(lu)" [
    --channelinfo(-i)  # Output full channel-qualified upgrade metadata
    preferred_state?: string@$PECL_STATES  # Release stability threshold
]

# Authenticate with a remote server (deprecated alias for channel-login).
export extern "pecl login(li)" [
    channel?: string@$PECL_CHANNELS | string  # Remote channel name
]

# Delete stored remote server credentials (deprecated alias for channel-logout).
export extern "pecl logout(lo)" [
]

# Generate an RPM .spec file from a PEAR/PECL package archive.
export extern "pecl makerpm(rpm)" [
    --spec-template(-t): path  # Custom RPM .spec template file
    --rpm-pkgname(-p): string  # Format string for RPM package name (default: PEAR::%s)
    package_file: path  # Input package tarball (.tgz / .tar)
]

# Build a distributable .tgz/.tar package archive from package.xml.
export extern "pecl package(p)" [
    --nocompress(-Z)  # Produce an uncompressed .tar archive instead of .tgz
    --showname(-n)  # Print the filename of the generated package archive
    descfile?: path  # Primary package description file (default: package.xml)
    descfile2?: path  # Secondary package description file (for v1 + v2 dual archives)
]

# List all required and optional dependencies of a package.
export extern "pecl package-dependencies(pd)" [
    package: pecl-package-or-file  # Package archive, package.xml, or installed package name
]

# Validate syntax and file consistency of package.xml or a package archive.
export extern "pecl package-validate(pv)" [
    ...files: path  # package.xml or .tgz files to validate (default: package.xml)
]

# Build a PECL extension release tarball from package2.xml.
export extern "pecl pickle(pi)" [
    --nocompress(-Z)  # Produce an uncompressed .tar archive instead of .tgz
    --showname(-n)  # Print the filename of the generated package archive
    descfile?: path  # Path to package2.xml (default: package2.xml)
]

# Query the channel server for full details about a remote package.
export extern "pecl remote-info(ri)" [
    package: string@$PECL_PACKAGES | string  # Remote package name (optionally channel/package)
]

# List all packages available on the remote channel server.
export extern "pecl remote-list(rl)" [
    --channel(-c): string@$PECL_CHANNELS | string  # Channel server to query
]

# Run bundled post-installation scripts for an installed package.
export extern "pecl run-scripts(rs)" [
    package: string@$PECL_PACKAGES | string  # Installed package name
]

# Execute PHPT or PHPUnit regression tests using PEAR's test runner.
export extern "pecl run-tests(rt)" [
    --recur(-r)  # Recursively run tests in subdirectories (up to 4 levels)
    --ini(-i): string  # Extra INI flags passed to php (e.g. "-d extension=redis.so")
    --realtimelog(-l)  # Log test execution and results in real time
    --quiet(-q)  # Only display detailed output for failed tests
    --simple(-s)  # Display simple one-line output for all tests
    --package(-p)  # Interpret arguments as installed package names whose tests should run
    --phpunit(-u)  # Run PHPUnit AllTests.php suite instead of .phpt files
    --tapoutput(-t)  # Write run-tests.log in TAP-compliant format
    --cgi(-c): path  # Path to php-cgi binary (required for POST/GET .phpt sections)
    --coverage(-x)  # Generate code coverage report (requires Xdebug)
    --showdiff(-d)  # Print expected-vs-actual diff on test failures
    ...targets: path | string  # .phpt test files, test directories, or package names (with -p)
]

# Search the remote channel package database by name and summary.
export extern "pecl search(sp)" [
    --channel(-c): string@$PECL_CHANNELS | string  # Channel to search
    --allchannels(-a)  # Search across all registered channels
    --channelinfo(-i)  # Output full channel-qualified results
    packagename?: string  # Substring or regex fragment matching package names
    packageinfo?: string  # Substring or regex fragment matching package summaries
]

# Test in shell scripts whether a package (and optional version relation) is installed.
export extern "pecl shell-test(st)" [
    package: string@$PECL_PACKAGES | string  # Package name to check
    relation?: string@$PECL_RELATIONS | string  # Comparison operator (e.g. >=, ge, ==) or version
    version?: string  # Target version to compare against
]

# Cryptographically sign a package distribution (.tgz / .tar) with GnuPG.
export extern "pecl sign(si)" [
    --verbose(-v)  # Display GnuPG diagnostic output
    package_file: path  # Package archive (.tgz or .tar) to sign
]

# Set or delete an SVN release tag on all files in a package.xml manifest.
export extern "pecl svntag(sv)" [
    --quiet(-q)  # Suppress non-essential SVN output
    (
        --slide(-F)  # Move (slide) release tag if it already exists
        | --delete(-d)  # Delete release tag
    )?
    --dry-run(-n)  # Print SVN commands without executing them
    package_xml: path  # Package manifest file (package.xml)
    ...files: path  # Additional files to include in the SVN tag
]

# Uninstall one or more installed PECL extensions.
@example "Uninstall a specific package" "pecl uninstall <package>"
export extern "pecl uninstall(un)" [
    --nodeps(-n)  # Ignore reverse dependencies and uninstall anyway
    --register-only(-r)  # Remove from registry only without deleting extension files
    --installroot(-R): directory  # Prefix root directory (INSTALL_ROOT)
    --ignore-errors  # Continue uninstallation even if errors occur
    --offline(-O)  # Do not contact remote channel servers
    (...packages: string@$PECL_PACKAGES | string)+  # Installed packages to uninstall
]

# Update the channel definitions for all registered public channels.
export extern "pecl update-channels(uc)" [
]

# Upgrade one or more installed PECL packages (or all packages if none specified).
@example "Upgrade a specific package" "pecl upgrade <package>"
export extern "pecl upgrade(up)" [
    --channel(-c): string@$PECL_CHANNELS | string  # Upgrade packages from a specific channel
    --force(-f)  # Overwrite newer or same-version installed packages
    --loose(-l)  # Do not enforce recommended dependency version checks
    (
        --nodeps(-n)  # Ignore dependencies and upgrade anyway
        | --alldeps(-a)  # Install all required and optional dependencies
        | --onlyreqdeps(-o)  # Install all required dependencies
    )?
    --register-only(-r)  # Update registry metadata only without replacing files
    --nobuild(-B)  # Do not compile C extensions
    --nocompress(-Z)  # Request uncompressed (.tar) archives
    --installroot(-R): directory  # Prefix root directory (INSTALL_ROOT)
    --ignore-errors  # Continue upgrade even if errors occur
    --offline(-O)  # Do not contact remote channel servers
    --pretend(-p)  # Dry run: only list packages that would be downloaded
    ...packages: pecl-package-or-file  # Packages to upgrade (omit to upgrade all)
]

# Upgrade all installed packages that have newer releases within preferred_state.
export extern "pecl upgrade-all(ua)" [
    --channel(-c): string@$PECL_CHANNELS | string  # Upgrade packages from a specific channel
    --nodeps(-n)  # Ignore dependencies
    --register-only(-r)  # Update registry only without installing files
    --nobuild(-B)  # Do not compile C extensions
    --nocompress(-Z)  # Request uncompressed (.tar) archives
    --installroot(-R): directory  # Prefix root directory (INSTALL_ROOT)
    --ignore-errors  # Continue even if errors occur
    --loose  # Do not enforce recommended dependency version checks
]

# Display help for a PECL subcommand, 'options', 'shortcuts', or 'version'.
export extern "pecl help" [
    subject?: string@$PECL_HELP_SUBJECTS  # Subcommand or help topic
]

# Display PECL, PEAR, PHP, and Zend Engine version information.
export extern "pecl version" [
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
