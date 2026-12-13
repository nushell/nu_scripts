# Completions for cargo-pgrx (`cargo pgrx`), which builds PostgreSQL extensions in Rust, written in
# the completion language.
#
# Postgres versions come from ~/.pgrx/config.toml (or $PGRX_HOME), packages, features and profiles
# from the workspace's Cargo.toml files.

const CARGO_PGRX_SERVERS_STATIC = {
    pg13: "PostgreSQL 13"
    pg14: "PostgreSQL 14"
    pg15: "PostgreSQL 15"
    pg16: "PostgreSQL 16"
    pg17: "PostgreSQL 17"
    pg18: "PostgreSQL 18"
    pg19: "PostgreSQL 19"
}

const CARGO_PGRX_LINT_FORMATS = {
    text: "Text (default)"
    json: "JSON"
    github: "GitHub Actions annotations"
}

const CARGO_PGRX_PSQL_VERBOSITY = {
    default: "The usual detail"
    verbose: "Every field of the error"
    terse: "One line"
    sqlstate: "The SQLSTATE code only"
}

const CARGO_PGRX_CONTROL_PROPS = {
    extname: "The extension's name"
    git_hash: "The current commit"
    comment: "The extension's description"
    default_version: "The default version"
    module_pathname: "The shared library's path"
    relocatable: "Whether it is relocatable"
    superuser: "Whether it needs a superuser"
    schema: "Its schema"
    trusted: "Whether non-superusers may install it"
    requires: "The extensions it requires"
}

# The Postgres versions: those of ~/.pgrx/config.toml, then the others pgrx knows.
@refresh --watch [~/.pgrx/config.toml]
def cargo-pgrx-servers []: nothing -> table<value: string, description: string> {
    let pgrx_home = $env.PGRX_HOME? | default ($nu.home-dir | path join ".pgrx")
    let cfg_path = $pgrx_home | path join "config.toml"
    let configured = if ($cfg_path | path exists) {
        try {
            open $cfg_path | get -o configs | default {} | transpose value pg_config | each {|r|
                {value: $r.value, description: $r.pg_config}
            }
        } catch { [] }
    } else { [] }
    let defaults = $CARGO_PGRX_SERVERS_STATIC | transpose value description
    ($configured ++ ($defaults | where value not-in ($configured | get -o value | default [])))
}

# The Postgres versions, and `all`.
@refresh --watch [~/.pgrx/config.toml]
def cargo-pgrx-servers-all []: nothing -> table<value: string, description: string> {
    [{value: all, description: "Every configured version"}] ++ (cargo-pgrx-servers)
}

# The packages, features and profiles of the workspace, from its Cargo.toml files.
@refresh --watch [Cargo.toml]
def cargo-pgrx-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, description: string> {
    mut at = if ($manifest_path | is-empty) { $env.PWD } else { $manifest_path | path dirname }
    mut roots = []
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) { $roots = ($roots | append $candidate) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    let members = $roots | each {|m|
        let dir = $m | path dirname
        let globs = try { open $m | get -o workspace.members | default [] } catch { [] }
        $globs | each {|g| try { glob ($dir | path join $g "Cargo.toml") } catch { [] } } | flatten
    } | flatten
    let profiles = $roots | each {|m|
        try {
            open $m | get -o profile | default {} | columns | each {|pr|
                {name: $pr, kind: profile, description: "Profile of Cargo.toml"}
            }
        } catch { [] }
    } | flatten
    let items = (($roots ++ $members) | uniq) | each {|f|
        try {
            let d = open $f
            let pkg = $d | get -o package.name | default ""
            let pkg_row = if ($pkg | is-empty) { [] } else { [{name: $pkg, kind: package, description: "Package"}] }
            let feat_rows = ($d | get -o features | default {} | columns) | each {|ft|
                {name: $ft, kind: feature, description: $"Feature of ($pkg)"}
            }
            $pkg_row ++ $feat_rows
        } catch { [] }
    } | flatten
    ([
        {name: dev, kind: profile, description: "Development profile"}
        {name: release, kind: profile, description: "Release profile"}
    ] ++ $profiles ++ $items) | uniq-by name
}

# `download`, or the path of a pg_config
type cargo-pgrx-pgconfig-init = string@[download] | path

# `key=value`
type cargo-pgrx-pgconf-kv = [key: string "=" value: text]

# Features
type cargo-pgrx-feature-flags = (
    --features(-F)*: list<string@cargo-pgrx-workspace.name(kind: feature)>  # Enable these features
    --all-features  # Enable all features
    --no-default-features  # Disable the default features
)

# The package to work on
type cargo-pgrx-package-flags = (
    --package(-p): string@cargo-pgrx-workspace.name(kind: package)  # The package (default: the current one)
    --manifest-path: path  # The Cargo.toml to use
)

# --- cargo pgrx -----------------------------------------------------------------------------------

# Build, test and package PostgreSQL extensions.
@global [--verbose]
export extern "cargo pgrx" [
    --verbose(-v)*  # Log more (-vv: debug, -vvv: trace)
]

# Print help or the version.
export extern "cargo pgrx" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Set up ~/.pgrx: download or register the Postgres versions to build for.
export extern "cargo pgrx init" [
    --pg13: cargo-pgrx-pgconfig-init  # The pg_config of Postgres 13, or download
    --pg14: cargo-pgrx-pgconfig-init  # The pg_config of Postgres 14, or download
    --pg15: cargo-pgrx-pgconfig-init  # The pg_config of Postgres 15, or download
    --pg16: cargo-pgrx-pgconfig-init  # The pg_config of Postgres 16, or download
    --pg17: cargo-pgrx-pgconfig-init  # The pg_config of Postgres 17, or download
    --pg18: cargo-pgrx-pgconfig-init  # The pg_config of Postgres 18, or download
    --pg19: cargo-pgrx-pgconfig-init  # The pg_config of Postgres 19, or download
    --base-port: int  # The first port of the managed servers
    --base-testing-port: int  # The first port of the test servers
    --configure-flag*: string  # Pass this flag to Postgres's configure
    --no-run  # Don't run the built Postgres (when cross-compiling)
    --valgrind  # Build Postgres with Valgrind support
    --jobs(-j): int  # Run this many make jobs at once
    --help(-h)  # Print help
]

# Create an extension crate.
export extern "cargo pgrx new" [
    name: string  # The extension's name, in [a-z0-9_]
    --bgworker(-b)  # Create a background worker
    --help(-h)  # Print help
]

# Start a managed Postgres server.
export extern "cargo pgrx start" [
    version?: string@cargo-pgrx-servers-all  # The Postgres version, or all
    ...cargo-pgrx-package-flags
    --postgresql-conf*: cargo-pgrx-pgconf-kv  # Set a postgresql.conf setting
    --valgrind  # Run Postgres under Valgrind
    --help(-h)  # Print help
]

# Stop a managed Postgres server.
export extern "cargo pgrx stop" [
    version?: string@cargo-pgrx-servers-all  # The Postgres version, or all
    ...cargo-pgrx-package-flags
    --help(-h)  # Print help
]

# Restart a managed Postgres server.
export extern "cargo pgrx restart" [
    version?: string@cargo-pgrx-servers-all  # The Postgres version, or all
    ...cargo-pgrx-package-flags
    --postgresql-conf*: cargo-pgrx-pgconf-kv  # Set a postgresql.conf setting
    --help(-h)  # Print help
]

# Show whether the managed Postgres servers run.
export extern "cargo pgrx status" [
    version?: string@cargo-pgrx-servers-all  # The Postgres version, or all
    ...cargo-pgrx-package-flags
    --help(-h)  # Print help
]

# Build the extension and install it into the Postgres of a pg_config.
@at-most-one [--release --profile]
export extern "cargo pgrx install" [
    ...cargo-pgrx-package-flags
    --release(-r)  # Build in release mode
    --profile: string@cargo-pgrx-workspace.name(kind: profile)  # Build with this profile
    --test  # Build for testing
    --pg-config(-c): path  # The target's pg_config
    --sudo(-s)  # Copy the files with sudo
    ...cargo-pgrx-feature-flags
    --no-assemble-unreleased  # Leave out the unreleased SQL fragments
    --cargo*: string  # Pass this option to cargo
    --help(-h)  # Print help
]

# Build an installation package of the extension.
@at-most-one [--debug --profile]
@at-most-one [--bundle --pg-config]
@at-most-one [--bundle --bundle-generate]
@at-most-one [--assemble-unreleased --no-assemble-unreleased]
export extern "cargo pgrx package" [
    ...cargo-pgrx-package-flags
    --debug(-d)  # Build in debug mode
    --profile: string@cargo-pgrx-workspace.name(kind: profile)  # Build with this profile
    --test  # Build for testing
    --pg-config(-c): path  # The pg_config of the Postgres to use
    --out-dir: directory  # Where to write the package
    --prefix-dir: directory  # The prefix inside --out-dir
    ...cargo-pgrx-feature-flags
    --bundle: path  # Package against this target bundle
    --bundle-generate  # Generate a target bundle
    --assemble-unreleased  # Include the unreleased SQL fragments
    --no-assemble-unreleased  # Leave out the unreleased SQL fragments
    --no-distrib-packages  # Don't build RPM and DEB packages
    --cargo*: string  # Pass this option to cargo
    --help(-h)  # Print help
]

# Generate the extension's SQL schema.
@at-most-one [--release --profile]
export extern "cargo pgrx schema" [
    version?: string@cargo-pgrx-servers  # The Postgres version
    ...items: string  # Generate only these items
    ...cargo-pgrx-package-flags
    --test  # Build for testing
    --release(-r)  # Build in release mode
    --profile: string@cargo-pgrx-workspace.name(kind: profile)  # Build with this profile
    ...cargo-pgrx-feature-flags
    --out(-o): path  # Write the SQL here (default: stdout)
    --dot(-d): path  # Write a GraphViz graph of the entities here
    --skip-build  # Don't build: use the existing library
    --no-alter-extension  # Leave out the ALTER EXTENSION statements
    --cargo*: string  # Pass this option to cargo
    --help(-h)  # Print help
]

# Build and install the extension in a managed server, and open psql.
@at-most-one [--release --profile]
export extern "cargo pgrx run" [
    version?: string@cargo-pgrx-servers  # The Postgres version
    dbname?: string  # The database (default: the extension's name)
    ...cargo-pgrx-package-flags
    --release(-r)  # Build in release mode
    --profile: string@cargo-pgrx-workspace.name(kind: profile)  # Build with this profile
    ...cargo-pgrx-feature-flags
    --pgcli  # Use pgcli instead of psql
    --install-only  # Install, without opening psql
    --valgrind  # Run Postgres under Valgrind
    --no-assemble-unreleased  # Leave out the unreleased SQL fragments
    --cargo*: string  # Pass this option to cargo
    --help(-h)  # Print help
]

# Open psql on a managed server, without building.
export extern "cargo pgrx connect" [
    version?: string@cargo-pgrx-servers  # The Postgres version
    dbname?: string  # The database
    ...cargo-pgrx-package-flags
    --pgcli  # Use pgcli instead of psql
    --valgrind  # Run Postgres under Valgrind
    --help(-h)  # Print help
]

# Run the #[pg_test] tests.
@at-most-one [--release --profile]
export extern "cargo pgrx test" [
    version?: string@cargo-pgrx-servers-all  # The Postgres version, or all
    ...tests: string  # Run only the tests containing these
    ...cargo-pgrx-package-flags
    --release(-r)  # Build in release mode
    --profile: string@cargo-pgrx-workspace.name(kind: profile)  # Build with this profile
    --no-schema(-n)  # Don't regenerate the schema
    --runas: string@users  # Run the server as this user, with sudo
    --pgdata: directory  # Create the test cluster here
    ...cargo-pgrx-feature-flags
    --cargo*: string  # Pass this option to cargo
    --no-assemble-unreleased  # Leave out the unreleased SQL fragments
    --help(-h)  # Print help
]

# Run the #[pg_bench] benchmarks.
@at-most-one [--debug --profile]
export extern "cargo pgrx bench" [
    version?: string@cargo-pgrx-servers  # The Postgres version
    filter?: string  # Run only the benchmarks containing this
    --dbname: string  # The database (default: EXTNAME_benches)
    --group-name: string  # A name for this run
    --compare-group: string  # Compare with this earlier run
    --resetdb  # Recreate the database first
    --cascade  # Drop the extension with CASCADE
    --list  # List the benchmarks
    --report  # Print a report of earlier runs
    --json  # Print the summary as JSON
    --wait: int  # Wait this many seconds after printing the backend's pid
    ...cargo-pgrx-package-flags
    --debug  # Build in debug mode
    --profile: string@cargo-pgrx-workspace.name(kind: profile)  # Build with this profile
    ...cargo-pgrx-feature-flags
    --cargo*: string  # Pass this option to cargo
    --no-assemble-unreleased  # Leave out the unreleased SQL fragments
    --postgresql-conf*: cargo-pgrx-pgconf-kv  # Set a postgresql.conf setting
    --help(-h)  # Print help
]

# Run the SQL regression tests.
@at-most-one [--release --profile]
export extern "cargo pgrx regress" [
    version?: string@cargo-pgrx-servers  # The Postgres version
    ...tests: string  # Run only these tests
    --dbname: string  # The database
    --resetdb  # Recreate the database first
    ...cargo-pgrx-package-flags
    --release(-r)  # Build in release mode
    --profile: string@cargo-pgrx-workspace.name(kind: profile)  # Build with this profile
    --no-schema(-n)  # Don't regenerate the schema
    --runas: string@users  # Run the server as this user, with sudo
    --pgdata: directory  # Create the test cluster here
    ...cargo-pgrx-feature-flags
    --psql-verbosity: string@$CARGO_PGRX_PSQL_VERBOSITY  # How much psql prints of errors
    --postgresql-conf*: cargo-pgrx-pgconf-kv  # Set a postgresql.conf setting
    --auto(-a)  # Make the actual outputs the expected ones
    --add: string  # Add a test, taking its output as expected
    --dry-run  # Show what would run
    --repeat: int  # Run the tests this many times
    --valgrind  # Run Postgres under Valgrind
    --cargo*: string  # Pass this option to cargo
    --no-assemble-unreleased  # Leave out the unreleased SQL fragments
    --help(-h)  # Print help
]

# Print a property of the extension's .control file.
export extern "cargo pgrx get" [
    name: string@$CARGO_PGRX_CONTROL_PROPS  # The property
    ...cargo-pgrx-package-flags
    --help(-h)  # Print help
]

# Upgrade the pgrx dependencies in Cargo.toml.
export extern "cargo pgrx upgrade" [
    --to: string  # The version to upgrade to (default: the latest)
    --manifest-path(-m): path  # The Cargo.toml to use
    --include-prereleases  # Consider pre-releases too
    --package(-p): string@cargo-pgrx-workspace.name(kind: package)  # The package to upgrade
    --dry-run(-n)  # Print the new Cargo.toml instead of writing it
    --help(-h)  # Print help
]

# --- cargo pgrx info, migrate, cross --------------------------------------------------------------

# Show where pgrx's Postgres builds are.
export extern "cargo pgrx info" [
    --help(-h)  # Print help
]

# Print the installation directory of a Postgres version.
export extern "cargo pgrx info path" [
    version: string@cargo-pgrx-servers  # The Postgres version
    --help(-h)  # Print help
]

# Print the pg_config of a Postgres version.
export extern "cargo pgrx info pg-config" [
    version: string@cargo-pgrx-servers  # The Postgres version
    --help(-h)  # Print help
]

# Print the exact version of a Postgres version.
export extern "cargo pgrx info version" [
    version: string@cargo-pgrx-servers  # The Postgres version
    --help(-h)  # Print help
]

# Manage the SQL migration fragments and upgrade scripts.
export extern "cargo pgrx migrate" [
    --help(-h)  # Print help
]

# Assemble the unreleased fragments into an upgrade script.
export extern "cargo pgrx migrate assemble" [
    version?: string  # The version to upgrade to, as 0.2.0
    --prev-version: string  # The version to upgrade from
    --output-dir: directory  # Where to write the script
    --preserve-fragments  # Keep the fragments
    ...cargo-pgrx-package-flags
    --allow-empty  # Write a script even without fragments
    --update-control  # Update default_version in the .control file
    --dry-run  # Show the plan without writing anything
    --json  # Print the plan as JSON
    --help(-h)  # Print help
]

# Show the migration plan.
export extern "cargo pgrx migrate info" [
    version?: string  # The version to upgrade to
    --prev-version: string  # The version to upgrade from
    --output-dir: directory  # Where to write the script
    ...cargo-pgrx-package-flags
    --json  # Print the plan as JSON
    --help(-h)  # Print help
]

# Lint the migration fragments and upgrade scripts.
export extern "cargo pgrx migrate check(lint)" [
    ...cargo-pgrx-package-flags
    --base(--diff): string  # Compare with this git ref
    --upstream: string  # Require the same fragments as this git ref
    --deny-mixed-objects  # Fail on fragments mixing released and unreleased objects
    --format: string@$CARGO_PGRX_LINT_FORMATS  # How to print the findings
    --help(-h)  # Print help
]

# Cross-compile extensions.
export extern "cargo pgrx cross" [
    --help(-h)  # Print help
]

# Collect a target bundle on the target's Postgres host.
export extern "cargo pgrx cross pgrx-target" [
    --pg-config(-c): path  # Path to target `pg_config`
    --out(-o): path  # Write the bundle here
    --manifest-path: path  # Path to Cargo.toml
    --help(-h)  # Print help
]
