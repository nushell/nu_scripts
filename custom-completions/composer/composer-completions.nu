# Completions for Composer, the PHP dependency manager (Composer 2.9+), in the completion language.
# Load with `use composer-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# composer.json or composer.lock of the project (in `--working-dir` if given; COMPOSER renames
# them) as a record; {} when it is missing or unreadable.
def composer-file [kind: string, dir?: string]: nothing -> record {
    let json = $env.COMPOSER? | default composer.json
    let name = if $kind == lock { ($json | str replace --regex '\.json$' '') + '.lock' } else { $json }
    try { open --raw ($dir | default . | path join $name) | from json | default {} } catch { {} }
}

# The locked packages, dev ones marked.
def composer-locked [dir?: string]: nothing -> list<record> {
    let lock = composer-file lock $dir
    ($lock.packages? | default [] | each { insert dev false })
    | append ($lock.packages-dev? | default [] | each { insert dev true })
}

const COMPOSER_PREFER_INSTALL = {
    dist: "From the package dist (default)"
    source: "From the package source, with its VCS information"
    auto: "From source for dev versions, from dist for the rest"
}

const COMPOSER_AUDIT_FORMATS = {
    table: "A table (default of audit)"
    plain: "Plain text"
    json: "JSON"
    summary: "A summary (default after install and update)"
}

const COMPOSER_PACKAGE_TYPES = {
    library: "A library (default)"
    project: "A project, such as an application"
    metapackage: "An empty package that only requires others"
    composer-plugin: "A Composer plugin"
}

const COMPOSER_STABILITIES = {
    stable: "Stable releases (default)"
    RC: "Release candidates and above"
    beta: "Beta releases and above"
    alpha: "Alpha releases and above"
    dev: "Development versions and above"
}

const COMPOSER_HELP_FORMATS = {
    txt: "Text (default)"
    xml: "XML"
    json: "JSON"
    md: "Markdown"
}

const COMPOSER_SEVERITIES = {
    low: "Low-severity advisories"
    medium: "Medium-severity advisories"
    high: "High-severity advisories"
    critical: "Critical advisories"
}

# Settings `composer config` reads and writes: config options, and composer.json properties.
const COMPOSER_CONFIG_KEYS = {
    allow-plugins: "Plugins allowed to run (vendor/plugin true|false)"
    process-timeout: "Seconds a process may run (default 300)"
    preferred-install: "dist, source or auto, or a map of package patterns"
    sort-packages: "Keep require sorted when adding packages"
    optimize-autoloader: "Always optimize the autoloader"
    classmap-authoritative: "Load classes from the classmap only"
    apcu-autoloader: "Cache found and missing classes in APCu"
    platform: "Platform packages to assume (php, ext-*)"
    platform-check: "Generate a platform check (php-only, true or false)"
    vendor-dir: "Where dependencies are installed (default vendor)"
    bin-dir: "Where binaries are linked (default vendor/bin)"
    data-dir: "Where Composer keeps its data"
    cache-dir: "Where Composer keeps its caches"
    cache-files-ttl: "Seconds the files cache is kept"
    cache-files-maxsize: "The largest size of the files cache (300MiB)"
    cache-read-only: "Use the caches read-only"
    secure-http: "Allow only HTTPS and secure git URLs (default true)"
    disable-tls: "Disable TLS (unsafe)"
    cafile: "A CA bundle file"
    capath: "A directory of CA certificates"
    github-protocols: "Protocols for github.com clones (https ssh git)"
    github-oauth: "GitHub OAuth tokens by domain"
    gitlab-domains: "GitLab domains"
    gitlab-token: "GitLab tokens by domain"
    bitbucket-oauth: "Bitbucket OAuth consumers by domain"
    http-basic: "HTTP basic credentials by domain"
    bearer: "Bearer tokens by domain"
    store-auths: "Store prompted credentials (true, false or prompt)"
    discard-changes: "Modified dependencies on update (true, false or stash)"
    lock: "Write composer.lock (default true)"
    bump-after-update: "Run bump after update (true, dev or no-dev)"
    archive-format: "The default format of archive (tar)"
    archive-dir: "The default directory of archive (.)"
    "audit.abandoned": "Abandoned packages in audits (ignore, report or fail)"
    "audit.ignore": "Advisories audits ignore"
    name: "composer.json: the package name"
    description: "composer.json: the package description"
    type: "composer.json: the package type"
    license: "composer.json: the license"
    homepage: "composer.json: the homepage"
    keywords: "composer.json: the keywords"
    version: "composer.json: the version"
    minimum-stability: "composer.json: the lowest stability allowed"
    prefer-stable: "composer.json: prefer stable versions"
}

# The installed packages (composer.lock), with their version and description; without a lock
# file, the requirements of composer.json.
@refresh --watch [composer.json composer.lock]
def composer-installed [--working-dir(-d): string]: nothing -> table<value: string, description: string> {
    let locked = composer-locked $working_dir
    if ($locked | is-empty) { return (composer-requirements $working_dir) }
    $locked | each {|p|
        let dev = if $p.dev { ' (dev)' } else { '' }
        {value: $p.name, description: $"($p.version)($dev) ($p.description? | default '')"}
    }
}

# The requirements of composer.json with their constraints: those of require (--prod),
# require-dev (--dev), or both.
def composer-requirements [dir?: string, --prod, --dev]: nothing -> table<value: string, description: string> {
    let json = composer-file json $dir
    let both = $prod == $dev
    let require = if $prod or $both { $json.require? | default {} | transpose value description } else { [] }
    let require_dev = if $dev or $both {
        $json.require-dev? | default {} | transpose value description | update description { $in + ' (dev)' }
    } else { [] }
    $require | append $require_dev
}

# The requirements remove can drop: those of require-dev with --dev.
@refresh --watch [composer.json]
def composer-removable [--working-dir(-d): string, --dev]: nothing -> table<value: string, description: string> {
    composer-requirements $working_dir --dev=$dev
}

# The requirements bump can raise: only those of require-dev with --dev-only, of require with
# --no-dev-only.
@refresh --watch [composer.json]
def composer-bumpable [--working-dir(-d): string, --dev-only(-D), --no-dev-only(-R)]: nothing -> table<value: string, description: string> {
    composer-requirements $working_dir --prod=$no_dev_only --dev=$dev_only
}

# Packages the installed ones suggest and that are not installed yet, for require.
@refresh --watch [composer.lock]
def composer-suggestions [--working-dir(-d): string]: nothing -> table<value: string, description: string> {
    let locked = composer-locked $working_dir
    $locked | each {|p| $p.suggest? | default {} | transpose value reason | insert by $p.name } | flatten
    | where value not-in $locked.name
    | uniq-by value
    | each {|s| {value: $s.value, description: $"($s.reason) \(suggested by ($s.by)\)"} }
}

# The platform requirements (php, ext-*, lib-*) of the project and its locked packages, with
# their constraints.
@refresh --watch [composer.json composer.lock]
def composer-platform-reqs [--working-dir(-d): string]: nothing -> table<value: string, description: string> {
    let json = composer-file json $working_dir
    [($json.require? | default {}) ($json.require-dev? | default {})]
    | append (composer-locked $working_dir | each { $in.require? | default {} })
    | each { transpose value constraint } | flatten
    | where value =~ '^(php(-[a-z0-9]+)?|hhvm|composer(-[a-z-]+)?)$|^(ext|lib)-'
    | group-by value
    | items {|requirement, rows| {value: $requirement, description: ($rows.constraint | uniq | str join ', ')} }
}

# The scripts of composer.json and their aliases, described by scripts-descriptions or their
# first command.
@refresh --watch [composer.json]
def composer-scripts [--working-dir(-d): string]: nothing -> table<value: string, description: string> {
    let json = composer-file json $working_dir
    let described = $json.scripts-descriptions? | default {}
    let scripts = $json.scripts? | default {} | transpose value commands
    | each {|s|
            let first = [$s.commands] | flatten | get -o 0 | default '' | into string
            {value: $s.value, description: ($described | get -o $s.value | default $first)}
        }
    let aliases = $json.scripts-aliases? | default {} | transpose script names
    | each {|a| $a.names | each {|name| {value: $name, description: $"Alias for ($a.script)"} } } | flatten
    $scripts | append $aliases
}

# The binaries of the installed packages, by the package that provides them.
@refresh --watch [composer.lock]
def composer-binaries [--working-dir(-d): string]: nothing -> table<value: string, description: string> {
    composer-locked $working_dir
    | each {|p| $p.bin? | default [] | each {|bin| {value: ($bin | path basename), description: $p.name} } }
    | flatten
}

# The repositories of composer.json, by name.
@refresh --watch [composer.json]
def composer-repositories [--working-dir(-d): string]: nothing -> table<value: string, description: string> {
    let repositories = composer-file json $working_dir | get -o repositories | default {}
    let named = if ($repositories | describe) starts-with list {
        $repositories | enumerate | each {|r| {name: ($r.item.name? | default ($r.index | into string)), repo: $r.item} }
    } else {
        $repositories | transpose name repo
    }
    $named | each {|r| {value: $r.name, description: $"($r.repo.type? | default '') ($r.repo.url? | default '')"} }
}

# Custom dependency policies defined under `config.policy` in composer.json.
@refresh --watch [composer.json]
def composer-policies [--working-dir(-d): string]: nothing -> table<value: string, description: string> {
    let policy = composer-file json $working_dir | get -o config.policy | default {}
    if not (($policy | describe) =~ '^record') { return [] }
    $policy | transpose value cfg
    | where value not-in [advisories malware abandoned]
    | each {|p| {value: $p.value, description: 'Custom dependency policy'} }
}

# Composer's commands, including those plugins add (`composer list --format=json`).
@refresh once
def composer-commands []: nothing -> table<value: string, description: string> {
    let out = try { ^composer list --format=json --no-interaction --no-ansi | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    try {
        $out.stdout | from json | get commands | where {|c| not ($c.hidden? | default false) }
        | each {|c| {value: $c.name, description: $c.description} }
    } catch { [] }
}

# A package to require, with an optional version constraint: vendor/package[:constraint].
type composer-requirement = [package: string (":" constraint: string)?]

# A package spec for `composer require`, offering suggested packages: vendor/package[:constraint].
type composer-require-spec = [package: string@composer-suggestions (":" constraint: string)?]

# A temporary constraint on an installed package: vendor/package:constraint.
type composer-constraint = [package: string@composer-installed ":" constraint: string]

# Composer shared options
type composer-flags-1 = (
    (
        --prefer-install: string@$COMPOSER_PREFER_INSTALL  # Where to install packages from
        | --prefer-source                                  # Install from source (--prefer-install=source)
        | --prefer-dist                                    # Install from dist (--prefer-install=dist)
    )?
    --dry-run                                              # Show the operations without running them (implies --verbose)
    --no-progress                                          # Do not show download progress
    --audit-format: string@$COMPOSER_AUDIT_FORMATS         # The format of the audit (default: summary)
    --no-blocking(--no-security-blocking)                  # Do not block packages by policy (advisories, abandoned, cooldown)
    --optimize-autoloader(-o)                              # Optimize the autoloader: PSR-0/4 classes into the classmap
    --classmap-authoritative(-a)                           # Load classes from the classmap only (implies -o)
    --apcu-autoloader                                      # Cache found and missing classes in APCu
    --apcu-autoloader-prefix: string                  # The prefix of the APCu cache (implies --apcu-autoloader)
    --ignore-platform-req*: string@composer-platform-reqs  # Ignore a platform requirement (wildcards, php+ for the upper bound)
    --ignore-platform-reqs                                 # Ignore all platform requirements (php, ext-*, lib-*)
    --help(-h)                                             # Display help for the command
)

# --- composer -------------------------------------------------------------------------------------

# Help or version instead of a command.
@prefix
export extern composer [
    (
        --help(-h)       # Display help for the given command (or for list)
        | --version(-V)  # Display the application version
    )
]

# The PHP dependency manager; a script of composer.json also runs as a command.
@prefix
@global [--verbose --quiet --ansi --no-interaction --profile --no-plugins --no-scripts --working-dir --no-cache]
@at-most-one [--quiet --verbose]
export extern composer [
    script?: string@composer-scripts      # A script of composer.json, run as a command
    --verbose(-v)*                        # Increase the verbosity (-vv: more verbose, -vvv: debug)
    --quiet(-q)                           # Do not output any message
    --[no-]ansi                           # Force (or disable) ANSI output
    --no-interaction(-n)                  # Do not ask any interactive question
    --profile                             # Display timing and memory usage information
    --no-plugins                          # Disable plugins
    --no-scripts                          # Skip the scripts of composer.json
    --working-dir(-d): directory@cwd      # Use this directory as the working directory
    --no-cache                            # Do not use the cache directory
    --help(-h)                            # Display help for the given command (or for list)
    ...script_arguments: string           # Arguments for the script
]

# --- composer: dependencies -----------------------------------------------------------------------

# Install the dependencies from composer.lock if present, else resolve composer.json.
@at-most-one [--ignore-platform-req --ignore-platform-reqs]
export extern "composer install(i)" [
    ...composer-flags-1
    --download-only        # Download the packages without installing them
    --[no-]dev             # Install the require-dev packages (default), or skip them
    --no-autoloader        # Skip generating the autoloader
    --audit                # Audit the packages after installing them
    --strict-psr-autoloader  # Fail on PSR-0/4 mapping errors (with -o or -a)
]

# Update the dependencies (all, or the given ones) and composer.lock.
@at-most-one [--ignore-platform-req --ignore-platform-reqs]
@example "Update only `composer.lock` after updating `composer.json` manually" "composer update --lock"
export extern "composer update(u upgrade)" [
    ...packages: string@composer-installed         # The packages to update (wildcards: vendor/*; mirrors, lock or nothing: --lock)
    --with*: composer-constraint                   # A temporary constraint for this update (vendor/package:1.0.0)
    ...composer-flags-1
    --[no-]dev                                     # Install the require-dev packages (default), or skip them
    --lock                                         # Only update the lock file hash (and mirrors and URLs), not the versions
    --no-install                                   # Update composer.lock without installing
    --no-audit                                     # Do not audit after updating
    --no-cooldown                                  # Do not hold back releases that are still in their cooldown period
    --no-autoloader                                # Skip generating the autoloader
    (
        --with-dependencies(-w)                    # Also update the dependencies of the packages, except root requirements
        | --with-all-dependencies(-W)              # Also update the dependencies of the packages, root requirements too
    )?
    --minimal-changes(-m)                          # Only change transitive dependencies where needed (with -w or -W)
    --patch-only                                   # Only allow patch-level updates of the installed packages
    --prefer-stable                                # Prefer stable versions
    --prefer-lowest                                # Prefer the lowest versions (to test minimal constraints)
    --interactive(-i)                              # Pick the packages to update interactively
    --root-reqs                                    # Only update the direct requirements
    --bump-after-update[=]: string@[dev no-dev]    # Run bump afterwards (=dev or =no-dev: only those requirements)
    --strict-psr-autoloader                        # Fail on PSR-0/4 mapping errors (with -o or -a)
]

# Add packages to composer.json and install them.
@at-most-one [--ignore-platform-req --ignore-platform-reqs]
@example "Add a package as a dependency for this project, adding an entry to `composer.json`" "composer require <user_package>"
export extern "composer require(r)" [
    ...packages: composer-require-spec     # The packages, with optional constraints (vendor/package:^2.0)
    --dev                                  # Add the packages to require-dev
    ...composer-flags-1
    --fixed                                # Write the exact version picked, not a range (projects, or with --dev)
    --no-update                            # Do not update the dependencies (implies --no-install)
    --no-install                           # Update composer.lock without installing
    --no-audit                             # Do not audit after updating
    --no-cooldown                          # Do not hold back releases that are still in their cooldown period
    --update-no-dev                        # Update with --no-dev
    (
        --update-with-dependencies(-w --with-dependencies)  # Also update the dependencies of the new packages, except root requirements
        | --update-with-all-dependencies(-W --with-all-dependencies)  # Also update the dependencies of the new packages, root requirements too
    )?
    --minimal-changes(-m)                  # Only change transitive dependencies where needed (with -w or -W)
    --prefer-stable                        # Prefer stable versions
    --prefer-lowest                        # Prefer the lowest versions (to test minimal constraints)
    --sort-packages                        # Keep the packages of composer.json sorted
]

# Remove packages from require (or require-dev) and uninstall them.
@at-most-one [--ignore-platform-req --ignore-platform-reqs]
@example "Uninstall a package from this project, removing it as a dependency from `composer.json` and `composer.lock`" "composer remove <user_package>"
export extern "composer remove(rm uninstall)" [
    ...packages: string@composer-removable         # The packages to remove
    --dev                                          # Remove the packages from require-dev
    --unused                                       # Remove the locked packages nothing requires any more
    --dry-run                                      # Show the operations without running them (implies --verbose)
    --no-progress                                  # Do not show download progress
    --no-update                                    # Do not update the dependencies (implies --no-install)
    --no-install                                   # Update composer.lock without installing
    --no-audit                                     # Do not audit after updating
    --audit-format: string@$COMPOSER_AUDIT_FORMATS # The format of the audit (default: summary)
    --no-blocking(--no-security-blocking)          # Do not block packages by policy (advisories, abandoned, cooldown)
    --no-cooldown                                  # Do not hold back releases that are still in their cooldown period
    --update-no-dev                                # Update with --no-dev
    (
        --update-with-dependencies(-w)             # Also update the dependencies of the packages (now the default)
        | --update-with-all-dependencies(-W --with-all-dependencies)  # Also update the dependencies, root requirements too
        | --no-update-with-dependencies            # Do not update inherited dependencies
    )?
    --minimal-changes(-m)                          # Only change transitive dependencies where needed (with -w or -W)
    --optimize-autoloader(-o)                      # Optimize the autoloader: PSR-0/4 classes into the classmap
    --classmap-authoritative(-a)                   # Load classes from the classmap only (implies -o)
    --apcu-autoloader                              # Cache found and missing classes in APCu
    --apcu-autoloader-prefix: string          # The prefix of the APCu cache (implies --apcu-autoloader)
    --ignore-platform-req*: string@composer-platform-reqs  # Ignore a platform requirement (wildcards, php+ for the upper bound)
    --ignore-platform-reqs                         # Ignore all platform requirements (php, ext-*, lib-*)
    --help(-h)                                     # Display help for the command
]

# Uninstall and reinstall packages, by name or by type.
@at-most-one [--ignore-platform-req --ignore-platform-reqs]
export extern "composer reinstall" [
    ...packages: string@composer-installed         # The packages to reinstall (wildcards: acme/*)
    --type*: string@$COMPOSER_PACKAGE_TYPES        # Reinstall the packages of this type instead
    (
        --prefer-install: string@$COMPOSER_PREFER_INSTALL  # Where to install packages from
        | --prefer-source                          # Install from source (--prefer-install=source)
        | --prefer-dist                            # Install from dist (--prefer-install=dist)
    )?
    --no-autoloader                                # Skip generating the autoloader
    --no-progress                                  # Do not show download progress
    --optimize-autoloader(-o)                      # Optimize the autoloader: PSR-0/4 classes into the classmap
    --classmap-authoritative(-a)                   # Load classes from the classmap only (implies -o)
    --apcu-autoloader                              # Cache found and missing classes in APCu
    --apcu-autoloader-prefix: string          # The prefix of the APCu cache (implies --apcu-autoloader)
    --ignore-platform-req*: string@composer-platform-reqs  # Ignore a platform requirement for the autoloader
    --ignore-platform-reqs                         # Ignore all platform requirements for the autoloader
    --help(-h)                                     # Display help for the command
]

# Raise the lower bounds of the requirements to the installed versions.
export extern "composer bump" [
    ...packages: string@composer-bumpable  # Only bump these requirements
    (
        --dev-only(-D)                     # Only bump require-dev
        | --no-dev-only(-R)                # Only bump require
    )?
    --dry-run                              # Show the requirements to bump without changing them
    --help(-h)                             # Display help for the command
]

# Show information about packages: the installed ones, or one package in detail.
@at-most-one [--ignore-platform-req --ignore-platform-reqs]
@at-most-one [--all --locked --installed --platform --available --self]
export extern "composer show(info)" [
    package?: string@composer-installed            # The package to show, or a mask with wildcards (monolog/*)
    version?: string                          # The version to show
    --all                                          # List the packages of all repositories
    --locked                                       # List the packages of composer.lock
    --installed(-i)                                # List installed packages (default, deprecated switch)
    --platform(-p)                                 # List the platform packages only (php and extensions)
    --available(-a)                                # List the available packages only
    --self(-s)                                     # Show the root package
    --name-only(-N)                                # List the package names only
    --path(-P)                                     # Show the package paths
    --tree(-t)                                     # Show the dependency tree
    --latest(-l)                                   # Show the latest version of each package
    --outdated(-o)                                 # Show only the packages with a newer version (implies --latest)
    --ignore*: string@composer-installed           # Ignore this package with --outdated (wildcards allowed)
    (
        --major-only(-M)                           # Only the packages with a major update (with --latest or --outdated)
        | --minor-only(-m)                         # Only the packages with a minor update (with --latest or --outdated)
        | --patch-only                             # Only the packages with a patch update (with --latest or --outdated)
    )?
    --sort-by-age(-A)                              # Show the age of the installed versions, oldest first (with --latest or --outdated)
    --cooldown-period: string                 # Override the cooldown period of version lookups (0 disables it)
    --direct(-D)                                   # Only the direct dependencies
    --strict                                       # Exit non-zero when a package is outdated
    --format(-f): string@[text json]               # The output format (default: text)
    --no-dev                                       # Leave out the require-dev packages
    --ignore-platform-req*: string@composer-platform-reqs  # Ignore a platform requirement with --outdated
    --ignore-platform-reqs                         # Ignore all platform requirements with --outdated
    --help(-h)                                     # Display help for the command
]

# List the installed packages with updates available, and their latest versions (show -lo).
@at-most-one [--ignore-platform-req --ignore-platform-reqs]
export extern "composer outdated" [
    package?: string@composer-installed            # The package to inspect, or a mask with wildcards
    --outdated(-o)                                 # Show only the outdated packages (the default)
    --all(-a)                                      # Show all the installed packages with their latest versions
    --locked                                       # Show the packages of composer.lock, whatever vendor holds
    --direct(-D)                                   # Only the direct dependencies
    --strict                                       # Exit non-zero when a package is outdated
    (
        --major-only(-M)                           # Only the packages with a major update
        | --minor-only(-m)                         # Only the packages with a minor update
        | --patch-only(-p)                         # Only the packages with a patch update
    )?
    --sort-by-age(-A)                              # Show the age of the installed versions, oldest first
    --cooldown-period: string                 # Override the cooldown period (0 shows the newest releases)
    --format(-f): string@[text json]               # The output format (default: text)
    --ignore*: string@composer-installed           # Ignore this package (wildcards allowed)
    --no-dev                                       # Leave out the require-dev packages
    --ignore-platform-req*: string@composer-platform-reqs  # Ignore a platform requirement
    --ignore-platform-reqs                         # Ignore all platform requirements
    --help(-h)                                     # Display help for the command
]

# Show which packages cause a package to be installed.
export extern "composer depends(why)" [
    package: string@composer-installed  # The package to inspect
    constraint?: string            # A version constraint to check
    --recursive(-r)                     # Resolve recursively up to the root package
    --tree(-t)                          # Print a nested tree (implies --recursive)
    --locked                            # Read the dependencies from composer.lock
    --help(-h)                          # Display help for the command
]

# Show which packages prevent a package (or version) from being installed.
@example "Learn more about why a dependency can't be installed" "composer why-not <user_package>"
export extern "composer prohibits(why-not)" [
    package: string@composer-installed  # The package to inspect (or php, ext-*)
    version?: string               # The version you expected to be installed
    --recursive(-r)                     # Resolve recursively up to the root package
    --tree(-t)                          # Print a nested tree (implies --recursive)
    --locked                            # Read the dependencies from composer.lock
    --help(-h)                          # Display help for the command
]

# Show the packages the installed ones suggest.
export extern "composer suggests" [
    ...packages: string@composer-installed  # Only the suggestions of these packages
    (
        --by-package                        # Group by the suggesting package (default)
        | --by-suggestion                   # Group by the suggested package
        | --list                            # Only list the suggested package names
    )?
    --all(-a)                               # Include the suggestions of transitive dependencies
    --no-dev                                # Leave out the suggestions of require-dev packages
    --help(-h)                              # Display help for the command
]

# Check that the platform (PHP and its extensions) satisfies the requirements.
export extern "composer check-platform-reqs" [
    --lock                            # Check the requirements of composer.lock only, not of the installed packages
    --no-dev                          # Leave out the require-dev requirements
    --format(-f): string@[text json]  # The output format (default: text)
    --help(-h)                        # Display help for the command
]

# Audit the installed packages for security advisories and other policies.
@example "Omit dev dependencies in the audit" "composer audit --no-dev"
@example "Filter vulnerabilities by output format" "composer audit --format <table_plain_json_summary>"
@example "Output audit results to a file in JSON format" "composer audit --format json o> audit_report.json"
@example "Verify whether a specific package in your project is affected by security issues" "composer audit <vendor>/<package>"
export extern "composer audit" [
    --no-dev                                       # Leave out the require-dev packages
    --direct(-D)                                   # Only audit the direct requirements
    --format(-f): string@$COMPOSER_AUDIT_FORMATS   # The output format (default: table)
    --locked                                       # Audit the packages of composer.lock, not the installed ones
    --abandoned: string@[ignore report fail]       # What to do with abandoned packages
    --ignore-severity*: string@$COMPOSER_SEVERITIES  # Ignore the advisories of this severity
    --ignore-unreachable                           # Ignore unreachable repositories and policy sources
    --help(-h)                                     # Display help for the command
]

# Show the licenses of the installed packages.
export extern "composer licenses" [
    --format(-f): string@[text json summary]  # The output format (default: text)
    --locked                                  # Read composer.lock, whatever vendor holds
    --no-dev                                  # Leave out the require-dev packages
    --help(-h)                                # Display help for the command
]

# List how to fund the maintenance of the dependencies.
export extern "composer fund" [
    --format(-f): string@[text json]  # The output format (default: text)
    --help(-h)                        # Display help for the command
]

# Open a package's repository or homepage in the browser.
export extern "composer browse(home)" [
    ...packages: string@composer-installed  # The packages to browse (default: the root package)
    --homepage(-H)                          # Open the homepage instead of the repository
    --show(-s)                              # Only print the URL
    --help(-h)                              # Display help for the command
]

# Search the repositories for packages.
export extern "composer search" [
    ...tokens: string                      # The words to search for
    --only-name(-N)                             # Search the package names only
    --only-vendor(-O)                           # Search for vendors (organizations) only
    --type(-t): string@$COMPOSER_PACKAGE_TYPES  # Only packages of this type
    --format(-f): string@[text json]            # The output format (default: text)
    --help(-h)                                  # Display help for the command
]

# List the locally modified packages installed from source.
export extern "composer status" [
    --help(-h)  # Display help for the command
]

# --- composer: the project ------------------------------------------------------------------------

# Create a composer.json interactively.
export extern "composer init" [
    --name: string                         # The package name (vendor/name)
    --description: string                  # The package description
    --author: string                       # The author (Name <email>)
    --type: string@$COMPOSER_PACKAGE_TYPES      # The package type
    --homepage: string                     # The homepage
    --require*: composer-requirement            # A package to require (vendor/package:1.0.0)
    --require-dev*: composer-requirement        # A package to require for development
    --stability(-s): string@$COMPOSER_STABILITIES  # The minimum stability
    --license(-l): string                  # The license
    --repository*: string                  # A custom repository: a composer repository URL or a JSON definition
    --autoload(-a): directory                   # Map the package namespace to this directory (PSR-4)
    --help(-h)                                  # Display help for the command
]

# Create a project from a package in a new directory (a clone, then install).
@at-most-one [--ignore-platform-req --ignore-platform-reqs]
export extern "composer create-project" [
    package?: string                          # The package (none: the composer.json here)
    directory?: path                               # The directory to create
    version?: string                          # The version (default: the latest)
    --stability(-s): string@$COMPOSER_STABILITIES  # The minimum stability (default: stable)
    (
        --prefer-install: string@$COMPOSER_PREFER_INSTALL  # Where to install packages from
        | --prefer-source                          # Install from source (--prefer-install=source)
        | --prefer-dist                            # Install from dist (--prefer-install=dist)
    )?
    --repository*: string                     # A repository to find the package in: URL, packages.json or JSON
    --repository-url: string                  # Deprecated alias of --repository
    --add-repository                               # Add the repository to composer.json
    --[no-]dev                                     # Install the require-dev packages, or skip them
    --no-custom-installers                         # Disable custom installers during project setup
    --no-scripts                                   # Do not run the scripts of the root package
    --no-progress                                  # Do not show download progress
    --no-secure-http                               # Disable secure-http while installing the root package (unsafe)
    (
        --keep-vcs                                 # Keep the VCS metadata
        | --remove-vcs                             # Remove the VCS metadata without asking
    )?
    --no-install                                   # Do not install the dependencies
    --no-audit                                     # Do not audit the installed dependencies
    --audit-format: string@$COMPOSER_AUDIT_FORMATS # The format of the audit (default: summary)
    --no-blocking(--no-security-blocking)          # Do not block packages by policy (advisories, abandoned, cooldown)
    --no-cooldown                                  # Do not hold back releases that are still in their cooldown period
    --require*: composer-requirement               # Also require this package (vendor/package:1.0.0)
    --ignore-platform-req*: string            # Ignore a platform requirement (wildcards, php+ for the upper bound)
    --ignore-platform-reqs                         # Ignore all platform requirements (php, ext-*, lib-*)
    --ask                                          # Ask for the target directory
    --help(-h)                                     # Display help for the command
]

# Check composer.json, and that composer.lock is up to date.
export extern "composer validate" [
    file?: path                # The composer.json to validate
    --no-check-all             # Do not warn about unbound or overly strict constraints
    --[no-]check-lock          # Check that the lock file is up to date (even with lock: false), or do not
    --no-check-publish         # Do not fail when the package is unfit for publishing
    --no-check-version         # Do not fail when the version field is present
    --with-dependencies(-A)    # Also validate the composer.json of the installed dependencies
    --strict                   # Fail on warnings as well as errors
    --help(-h)                 # Display help for the command
]

# Read and change config settings and composer.json properties.
@at-most-one [--global --file]
export extern "composer config" [
    key?: string@$COMPOSER_CONFIG_KEYS  # The setting (repositories.NAME, extra.KEY, ... too)
    ...values: string              # Its value (several for arrays)
    --global(-g)                        # Use the global config ($COMPOSER_HOME/config.json)
    --editor(-e)                        # Open the config file in the editor
    --auth(-a)                          # Use the auth config file (with --editor)
    --unset                             # Remove the setting
    --list(-l)                          # List the settings
    --file(-f): path                    # Use this file instead of composer.json
    --absolute                          # Print *-dir settings as absolute paths
    --json(-j)                          # Decode the value as JSON (extra.*, policy.*, audit.ignore*)
    --merge(-m)                         # Merge the value with the current one instead of replacing it
    --append                            # Add a repository with the lowest priority instead of the highest
    --source                            # Show where the setting comes from
    --help(-h)                          # Display help for the command
]

# Run a script of composer.json.
export extern "composer run-script(run)" [
    script?: string@composer-scripts  # The script to run
    --timeout: int               # The script timeout in seconds (0: none)
    --[no-]dev                        # Run in dev mode, or not
    --list(-l)                        # List the scripts
    --help(-h)                        # Display help for the command
    --
    ...script_arguments: string  # Arguments for the script
]

# Run a binary of the installed packages (with bin-dir first on PATH).
export extern "composer exec" [
    binary?: string@composer-binaries  # The binary to run
    --list(-l)                         # List the binaries
    --help(-h)                         # Display help for the command
    --
    ...binary_arguments: string   # Arguments for the binary (put -- before options)
]

# Regenerate the autoloader.
@at-most-one [--ignore-platform-req --ignore-platform-reqs]
export extern "composer dump-autoload(dumpautoload)" [
    --optimize(-o)                                         # Optimize: PSR-0/4 classes into the classmap
    --classmap-authoritative(-a)                           # Load classes from the classmap only (implies --optimize)
    --apcu                                                 # Cache found and missing classes in APCu
    --apcu-prefix: string                             # The prefix of the APCu cache (implies --apcu)
    --dry-run                                              # Show the operations without running them
    --[no-]dev                                             # Use the autoload-dev rules, or not (default: as the last install or update)
    --ignore-platform-req*: string@composer-platform-reqs  # Ignore a platform requirement (wildcards allowed)
    --ignore-platform-reqs                                 # Ignore all platform requirements and skip the platform check
    --strict-psr                                           # Fail on PSR-0/4 mapping errors (with --optimize)
    --strict-ambiguous                                     # Fail when a class is in several files (with --optimize)
    --help(-h)                                             # Display help for the command
]

# Create an archive of the project, or of a package at a version.
export extern "composer archive" [
    package?: string@composer-installed            # The package to archive (default: the project)
    version?: string                          # A version constraint for the package
    --format(-f): string@[tar tar.gz tar.bz2 zip]  # The archive format (default: tar)
    --dir: directory                               # Write the archive to this directory
    --file: string                            # The archive's file name (the extension is added)
    --ignore-filters                               # Ignore export-ignore and archive.exclude
    --help(-h)                                     # Display help for the command
]

# --- composer repository --------------------------------------------------------------------------

# Manage the repositories of composer.json.
@at-most-one [--global --file]
export extern "composer repository(repo)" [
    --global(-g)      # Change the global config ($COMPOSER_HOME/config.json)
    --file(-f): path  # Change this file instead of composer.json
    --help(-h)        # Display help for the command
]

# List the repositories.
@at-most-one [--global --file]
export extern "composer repository list(ls show)" [
    --global(-g)      # Read the global config ($COMPOSER_HOME/config.json)
    --file(-f): path  # Read this file instead of composer.json
    --help(-h)        # Display help for the command
]

# Add a repository: a name, then a type and URL, or a JSON definition.
@at-most-one [--append --before --after]
@at-most-one [--global --file]
export extern "composer repository add" [
    name: string                                       # The name of the repository
    type: string@[composer vcs git path package artifact]   # Its type (or a JSON definition)
    url?: string                                       # Its URL
    --append                                                # Add it with the lowest priority (default: the highest)
    --before: string@composer-repositories                  # Insert it before this repository
    --after: string@composer-repositories                   # Insert it after this repository
    --global(-g)                                            # Change the global config ($COMPOSER_HOME/config.json)
    --file(-f): path                                        # Change this file instead of composer.json
    --help(-h)                                              # Display help for the command
]

# Remove a repository.
@at-most-one [--global --file]
export extern "composer repository remove(rm delete)" [
    name: string@composer-repositories  # The repository to remove
    --global(-g)                        # Change the global config ($COMPOSER_HOME/config.json)
    --file(-f): path                    # Change this file instead of composer.json
    --help(-h)                          # Display help for the command
]

# Change the URL of a repository.
@at-most-one [--global --file]
export extern "composer repository set-url(seturl)" [
    name: string@composer-repositories  # The repository
    url: string                    # Its new URL
    --global(-g)                        # Change the global config ($COMPOSER_HOME/config.json)
    --file(-f): path                    # Change this file instead of composer.json
    --help(-h)                          # Display help for the command
]

# Print the URL of a repository.
@at-most-one [--global --file]
export extern "composer repository get-url(geturl)" [
    name: string@composer-repositories  # The repository
    --global(-g)                        # Read the global config ($COMPOSER_HOME/config.json)
    --file(-f): path                    # Read this file instead of composer.json
    --help(-h)                          # Display help for the command
]

# Enable packagist.org.
@at-most-one [--global --file]
export extern "composer repository enable" [
    name: string@[packagist.org packagist]  # The repository to enable
    --global(-g)                            # Change the global config ($COMPOSER_HOME/config.json)
    --file(-f): path                        # Change this file instead of composer.json
    --help(-h)                              # Display help for the command
]

# Disable packagist.org.
@at-most-one [--global --file]
export extern "composer repository disable" [
    name: string@[packagist.org packagist]  # The repository to disable
    --append                                # Append disabled entry at lowest priority
    --global(-g)                            # Change the global config ($COMPOSER_HOME/config.json)
    --file(-f): path                        # Change this file instead of composer.json
    --help(-h)                              # Display help for the command
]

# --- composer policy ------------------------------------------------------------------------------

# Manage custom dependency policies and their sources.
@at-most-one [--global --file]
export extern "composer policy" [
    --global(-g)      # Apply command to the global config file
    --file(-f): path  # Operate on a specific composer.json or config.json
    --help(-h)        # Display help for the command
]

# Add a source to a custom dependency policy.
@at-most-one [--global --file]
export extern "composer policy add-source" [
    name: string@composer-policies  # Custom dependency policy name
    type: string@[url]              # Source type ('url') or JSON object
    url?: string               # Policy list URL
    --global(-g)                    # Apply command to the global config file
    --file(-f): path                # Operate on a specific composer.json or config.json
    --help(-h)                      # Display help for the command
]

# --- composer: Composer itself --------------------------------------------------------------------

# Run a command in the global Composer directory ($COMPOSER_HOME).
export extern "composer global" [
    --help(-h)                                # Display help for the command
    ...command: string@(argv-of composer)     # The command
]

# Display help for a command.
export extern "composer help" [
    command?: string@composer-commands       # The command (default: help)
    --format: string@$COMPOSER_HELP_FORMATS  # The output format (default: txt)
    --raw                                    # Print the raw help
    --help(-h)                               # Display help for the command
]

# List the commands.
export extern "composer list" [
    namespace?: string                  # Only the commands of this namespace
    --format: string@$COMPOSER_HELP_FORMATS  # The output format (default: txt)
    --raw                                    # Print the raw command list
    --short                                  # Leave out the arguments of the commands
    --help(-h)                               # Display help for the command
]

# Update Composer itself (composer.phar) to the latest or a given version.
export extern "composer self-update(selfupdate)" [
    version?: string  # The version to update to (2.8.0, 2.9.0-RC1)
    --rollback(-r)         # Go back to the previously installed version
    --clean-backups        # Delete the old backups, keeping only the current version
    --no-progress          # Do not show download progress
    --update-keys          # Ask for new public keys
    (
        --stable           # Use the stable channel
        | --preview        # Use the preview channel
        | --snapshot       # Use the snapshot channel
        | --1              # Use the stable channel, 1.x versions only
        | --2              # Use the stable channel, 2.x versions only
        | --2.2            # Use the stable channel, 2.2.x LTS versions only
    )?
    --set-channel-only     # Only store the channel as the default, then exit
    --help(-h)             # Display help for the command
]

# Delete the content of Composer's caches.
export extern "composer clear-cache(clearcache cc)" [
    --gc        # Only collect garbage, do not clear the caches
    --help(-h)  # Display help for the command
]

# Check the system for common problems.
export extern "composer diagnose" [
    --help(-h)  # Display help for the command
]

# Show short information about Composer.
export extern "composer about" [
    --help(-h)  # Display help for the command
]

# Print the shell completion script.
export extern "composer completion" [
    shell?: string@[bash fish zsh]  # The shell (default: from $SHELL)
    --debug                         # Tail the completion debug log
    --help(-h)                      # Display help for the command
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
