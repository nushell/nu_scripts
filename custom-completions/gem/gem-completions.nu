# Completions for `gem` (RubyGems CLI), derived from `ruby/rubygems`
# `lib/rubygems/command_manager.rb`, `command.rb`, `local_remote_options.rb`,
# `version_option.rb`, `install_update_options.rb`, `security_option.rb`,
# `query_utils.rb`, `gemcutter_utilities.rb`, `cooldown_option.rb`, and
# `lib/rubygems/commands/*.rb`.
#
# Covers all 37 `gem` subcommands (35 built-in commands in RubyGems 4 + `setup` +
# `query`), command aliases (`i`, `login`, `logout`) and `@prefix` matching
# (`gem env`, `gem spec`), plus pure-Nushell providers for local `*.gemspec` and
# `*.gem` files, `Gemfile` / `Gemfile.lock` dependencies and groups, and installed
# gems from `$GEM_HOME` / `$GEM_PATH` / user gem specification directories.

const gem_trust_policies = [
    [value description];
    [NoSecurity "Do not verify cryptographic gem signatures"]
    [AlmostNoSecurity "Verify signatures if present, allow unsigned gems"]
    [LowSecurity "Verify signed gems against embedded certificates"]
    [MediumSecurity "Require valid trusted signatures on signed gems"]
    [HighSecurity "Only install cryptographically signed and trusted gems"]
]

const gem_doc_types = [
    [value description];
    [ri "RI terminal documentation"]
    [rdoc "RDoc HTML documentation"]
]

const gem_platforms = [
    [value description];
    [ruby "Pure-Ruby or source-compiled platform"]
    [x86_64-linux "64-bit x86 Linux"]
    [x86_64-linux-musl "64-bit x86 Alpine/musl Linux"]
    [aarch64-linux "64-bit ARM Linux"]
    [aarch64-linux-musl "64-bit ARM Alpine/musl Linux"]
    [arm64-darwin "Apple Silicon macOS"]
    [x86_64-darwin "Intel macOS"]
    [x64-mingw-ucrt "64-bit Windows (UCRT)"]
    [java "JRuby JVM platform"]
]

const gem_key_algorithms = [
    [value description];
    [rsa "RSA asymmetric key"]
    [ec "Elliptic Curve (ECDSA) key"]
    [dsa "DSA key"]
]

const gem_env_fields = [
    [value description];
    [home "Path where gems are installed"]
    [gemhome "Alias for home"]
    [gemdir "Alias for home"]
    [GEM_HOME "Alias for home"]
    [path "Search paths for installed gems"]
    [gempath "Alias for path"]
    [GEM_PATH "Alias for path"]
    [user_gemhome "Path where --user-install gems are installed"]
    [user_gemdir "Alias for user_gemhome"]
    [version "RubyGems package format and version"]
    [remotesources "Configured remote gem servers"]
    [platform "Supported gem platforms"]
    [credentials "Path to RubyGems credentials file"]
]

const gem_help_topics = [
    [value description];
    [commands "List all available gem commands"]
    [options "Summary of global gem command-line options"]
    [examples "Command-line usage examples"]
    [gem_dependencies "Gemfile / gem.deps.rb format reference"]
    [platforms "RubyGems platform specification guide"]
    [build "Build a gem from a gemspec"]
    [cert "Manage RubyGems certificates and signing"]
    [check "Check a gem repository for added or missing files"]
    [cleanup "Clean up old versions of installed gems"]
    [contents "Display the contents of installed gems"]
    [dependency "Show the dependencies of an installed gem"]
    [environment "Display information about the RubyGems environment"]
    [exec "Run a command from a gem"]
    [fetch "Download a gem and place it in the current directory"]
    [generate_index "Generate index files for a gem server directory"]
    [info "Show information for the given gem"]
    [install "Install a gem into the local repository"]
    [list "Display local gems whose name matches REGEXP"]
    [lock "Generate a lockdown list of gems"]
    [mirror "Mirror all gem files"]
    [open "Open gem sources in editor"]
    [outdated "Display all gems that need updates"]
    [owner "Manage gem owners of a gem on the push server"]
    [pristine "Restore installed gems to pristine condition"]
    [push "Push a gem up to the gem server"]
    [query "Query gem information in local or remote repositories"]
    [rdoc "Generate RDoc/RI for pre-installed gems"]
    [rebuild "Attempt to reproduce a build of a gem"]
    [search "Display remote gems whose name matches REGEXP"]
    [server "Start a web server hosting RDoc"]
    [setup "Install or upgrade RubyGems from source"]
    [signin "Sign in to a gemcutter-compatible host"]
    [signout "Sign out from all current sessions"]
    [sources "Manage the sources and cache RubyGems uses"]
    [specification "Display gem specification in YAML, Ruby, or Marshal"]
    [stale "List gems along with last access times"]
    [uninstall "Uninstall gems from the local repository"]
    [unpack "Unpack an installed gem to the current directory"]
    [update "Update installed gems to the latest version"]
    [which "Find the location of a library file you can require"]
    [yank "Remove a pushed gem version from the index"]
]

# Walk upward from `start` to find the closest directory containing any of `files`.
def gem-find-up [start: path, files: list<string>]: nothing -> any {
    mut dir = ($start | path expand)
    loop {
        for f in $files {
            let candidate = ($dir | path join $f)
            if ($candidate | path exists) {
                return $candidate
            }
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return null
        }
        $dir = $parent
    }
}

# Local `*.gemspec` files in the working directory.
def gem-gemspecs []: nothing -> table<value: string, description: string> {
    try {
        glob *.gemspec --no-dir
        | each {|p|
            let rel = ($p | path basename)
            {value: $rel, description: "Gem specification"}
        }
    } catch { [] }
}

# Local `*.gem` package archives in the working directory.
def gem-packages []: nothing -> table<value: string, description: string> {
    try {
        glob *.gem --no-dir
        | each {|p|
            let rel = ($p | path basename)
            {value: $rel, description: "Built .gem package"}
        }
    } catch { [] }
}

# Installed and project gems discovered from `$GEM_HOME`, `$GEM_PATH`, standard user
# gem specification directories, and local `Gemfile.lock` / `Gemfile` / `gem.deps.rb`.
def gem-installed []: nothing -> table<value: string, description: string> {
    mut rows = []

    let sep = if ($nu.os-info.name? | default "linux") == "windows" { ";" } else { ":" }
    mut spec_dirs = []
    if ($env.GEM_HOME? | default "") != "" {
        $spec_dirs = ($spec_dirs | append ($env.GEM_HOME | path join "specifications"))
    }
    if ($env.GEM_PATH? | default "") != "" {
        for p in ($env.GEM_PATH | split row $sep | where $it != "") {
            $spec_dirs = ($spec_dirs | append ($p | path join "specifications"))
        }
    }
    let vendor_specs = (try { glob vendor/bundle/ruby/*/specifications --no-file } catch { [] })
    $spec_dirs = ($spec_dirs | append $vendor_specs)

    if ($env.HOME? | default "") != "" {
        let home_gem = (try { glob $"($env.HOME)/.gem/ruby/*/specifications" --no-file } catch { [] })
        let xdg_gem = (try { glob $"($env.HOME)/.local/share/gem/ruby/*/specifications" --no-file } catch { [] })
        let rbenv_gem = (try { glob $"($env.HOME)/.rbenv/versions/*/lib/ruby/gems/*/specifications" --no-file } catch { [] })
        $spec_dirs = ($spec_dirs | append $home_gem | append $xdg_gem | append $rbenv_gem)
    }

    for dir in ($spec_dirs | uniq) {
        if ($dir | path exists) {
            let specs = (try { %ls -s $dir | where name =~ '\.gemspec$' | get name } catch { [] })
            for s in $specs {
                let parsed = ($s | parse --regex '^(?<name>.+?)-(?<ver>\d[0-9A-Za-z._-]*)\.gemspec$')
                if ($parsed | is-not-empty) {
                    let item = ($parsed | first)
                    $rows = ($rows | append {value: $item.name, description: $"installed (($item.ver))"})
                }
            }
        }
    }

    let lock_path = (gem-find-up $env.PWD ["Gemfile.lock" "gems.locked"])
    if $lock_path != null {
        let locked = (
            try {
                open --raw $lock_path
                | lines
                | parse --regex '^\s{4}(?<name>[A-Za-z0-9._-]+)\s+\((?<ver>[^)]+)\)\s*$'
                | each {|r| {value: $r.name, description: $"locked (($r.ver))"} }
            } catch { [] }
        )
        $rows = ($rows | append $locked)
    }

    let gemfile_path = (gem-find-up $env.PWD ["Gemfile" "gem.deps.rb" "gems.rb"])
    if $gemfile_path != null {
        let declared = (
            try {
                open --raw $gemfile_path
                | lines
                | parse --regex '^\s*gem\s+[''"](?<name>[A-Za-z0-9._-]+)[''"]'
                | each {|r| {value: $r.name, description: "Gemfile dependency"} }
            } catch { [] }
        )
        $rows = ($rows | append $declared)
    }

    $rows | uniq-by value
}

# Groups declared in `Gemfile` / `gem.deps.rb` (`group :dev, :test do` or `group: :test`).
def gem-groups [--file(-g): path]: nothing -> table<value: string, description: string> {
    let target = if $file != null and ($file | path exists) {
        $file
    } else {
        gem-find-up $env.PWD ["Gemfile" "gem.deps.rb" "gems.rb"]
    }
    if $target == null {
        return [
            {value: development, description: "Development dependencies"}
            {value: test, description: "Test dependencies"}
        ]
    }
    let lines = (try { open --raw $target | lines } catch { [] })
    mut groups = []
    for line in $lines {
        if ($line =~ '^\s*group\b') {
            let syms = ($line | parse --regex ':(?<g>[A-Za-z0-9_]+)' | get g)
            let strs = ($line | parse --regex '[''"](?<g>[A-Za-z0-9_]+)[''"]' | get g)
            $groups = ($groups | append $syms | append $strs)
        } else if ($line =~ '\bgroups?:') {
            let after = ($line | split row --regex '\bgroups?:' | last)
            let syms = ($after | parse --regex ':(?<g>[A-Za-z0-9_]+)' | get g)
            $groups = ($groups | append $syms)
        }
    }
    let uniq_groups = ($groups | uniq)
    if ($uniq_groups | is-empty) {
        [
            {value: development, description: "Development dependencies"}
            {value: test, description: "Test dependencies"}
        ]
    } else {
        $uniq_groups | each {|g| {value: $g, description: "Gemfile group"} }
    }
}

# Common RubyGems options accepted by every `gem` subcommand
type gem-common-flags = (
    --help(-h)  # Show command usage and options
    --[no-]verbose(-V)  # Set verbose level of output
    --quiet(-q)  # Silence command progress meter
    --silent  # Silence RubyGems output completely
    --config-file: path  # Use this `.gemrc` configuration file instead of default
    --backtrace  # Show stack backtrace on errors
    --debug  # Turn on Ruby debugging
    --norc  # Avoid loading any `.gemrc` file
)

# Local and remote source query options
type gem-local-remote-flags = (
    --local(-l)  # Restrict operations to the LOCAL domain
    --remote(-r)  # Restrict operations to the REMOTE domain
    --both(-b)  # Allow LOCAL and REMOTE operations
    --bulk-threshold(-B): int  # Threshold for switching to bulk synchronization (default 1000)
    --clear-sources  # Clear the gem sources list
    --source(-s)*: string  # Append URL as a remote source for gems
    (
        --http-proxy(-p)?: string  # Use HTTP proxy for remote operations
        | --no-http-proxy  # Do not use an HTTP proxy
    )?
    --[no-]update-sources(-u)  # Deprecated: update local source cache
)

# Gem version, platform, and prerelease selection options
type gem-version-flags = (
    --version(-v)*: string  # Specify version requirement of gem
    --platform*: string@$gem_platforms | string  # Specify the target platform of gem
    --[no-]prerelease  # Allow prerelease versions of a gem
)

# Query options shared by `info`, `list`, `query`, and `search`
type gem-query-flags = (
    --[no-]installed(-i)  # Check whether matching gem is installed
    -I  # Equivalent to --no-installed
    --[no-]details(-d)  # Display detailed gem metadata
    --[no-]versions  # Display gem names with or without version numbers
    --all(-a)  # Display all available gem versions
    --exact(-e)  # Match exact gem names rather than regular expressions
    ...gem-version-flags
    ...gem-local-remote-flags
)

# Gemcutter API authentication options
type gem-cutter-flags = (
    --key(-k): string  # Named API key from RubyGems credentials file
    --otp: string  # Multifactor authentication digit code
    --host: string  # Push or query an alternative gemcutter-compatible host
)

# Install and update shared options
type gem-install-update-flags = (
    --install-dir(-i): directory  # Gem repository directory to get installed gems
    --bindir(-n): directory  # Directory where executables will be placed
    --build-jobs(-j): int  # Number of parallel jobs for native extension builds
    (
        --document?: list<string@$gem_doc_types>  # Generate documentation types (rdoc, ri)
        | --no-document(-N)  # Disable documentation generation
    )?
    --build-root: directory  # Temporary installation root for packaging gems
    --vendor  # Install gem into the vendor directory
    --[no-]env-shebang(-E)  # Rewrite executable shebang lines to `/usr/bin/env`
    --[no-]force(-f)  # Force gem to install, bypassing dependency checks
    --[no-]wrappers(-w)  # Use bin wrappers for executables
    --trust-policy(-P): string@$gem_trust_policies  # Specify gem signature security policy
    --ignore-dependencies  # Do not install any required dependent gems
    --[no-]format-executable  # Make installed executable names match Ruby executable format
    --[no-]user-install  # Install in user's home gem directory instead of GEM_HOME
    --development  # Install additional development dependencies
    --development-all  # Install development dependencies for all gems
    --conservative  # Don't attempt to upgrade already-satisfied gems
    --[no-]minimal-deps  # Don't upgrade any dependencies that already meet version requirements
    --[no-]post-install-message  # Print post-install message from gems
    --file(-g)?: path  # Read from a gem dependencies file (`Gemfile` / `gem.deps.rb`)
    --without: list<string@gem-groups.value>  # Omit the named groups when installing via `-g`
    --default  # Add the gem's full specification to specifications/default
    --explain  # Print the gems that would be installed without installing
    --[no-]lock  # Create a lock file when installing with `-g` / `--file`
    --[no-]suggestions  # Suggest alternate gems when a gem is not found
    --target-rbconfig?: path  # Path to rbconfig.rb for cross-compiling native extensions
    --[no-]build-extension  # Build native gem extensions during installation
    --[no-]install-plugin  # Install RubyGems plugins packaged in gems
)

# Manage Ruby packages with RubyGems.
@prefix
export extern gem [
    --help(-h)  # Print RubyGems usage information and quit
    --version(-v)  # Print RubyGems version and quit
]

# Build a `.gem` package from a `.gemspec` file.
export extern "gem build" [
    ...gem-common-flags
    --platform: string@$gem_platforms | string  # Platform of gem to build
    --ruby-abi: string  # Target Ruby ABI version for built gem
    --force  # Skip validation of the gemspec
    --strict  # Consider warnings as errors when validating the gemspec
    --output(-o): path  # Output gem archive to the given filename
    --content-addressable  # Build a reproducible content-addressable gem
    -C: directory@cwd  # Run as if `gem build` was started in directory
    gemspec?: string@gem-gemspecs.value | path  # Gemspec file to build
]

# Manage RubyGems signing certificates and private keys.
export extern "gem cert" [
    ...gem-common-flags
    --add(-a): path  # Add a trusted X.509 certificate
    --list(-l)?: string  # List trusted certificates matching optional filter
    --remove(-r): string  # Remove trusted certificates matching filter
    --build(-b): string  # Build private key and self-signed cert for email address
    --certificate(-C): path  # Signing certificate for `--sign`
    --private-key(-K): path  # Private key for `--sign` or `--build`
    --key-algorithm(-A): string@$gem_key_algorithms  # Key algorithm for `--build`
    --sign(-s)*: path  # Sign certificate with `-C` key and `-K` certificate
    --days(-d): int  # Days before the certificate expires
    --re-sign(-R)  # Re-sign an expiring certificate
]

# Check a gem repository for added, modified, or missing files.
export extern "gem check" [
    ...gem-common-flags
    --[no-]alien(-a)  # Report unmanaged or modified files in gem directories
    --[no-]doctor  # Clean up uninstalled gems and broken specifications
    --[no-]dry-run  # Do not remove files during `--doctor`, only report
    --[no-]gems  # Check installed gems for problems
    --version(-v)*: string  # Check specific version of gem
    ...gems: string@gem-installed.value | string  # Gems to check
]

# Clean up old versions of installed gems.
export extern "gem cleanup" [
    ...gem-common-flags
    --dry-run(-n -d --dryrun)  # Do not uninstall gems, only print what would be removed
    --[no-]check-development(-D)  # Check development dependencies while cleaning up
    --[no-]user-install  # Cleanup in user's home gem directory instead of GEM_HOME
    ...gems: string@gem-installed.value | string  # Specific gems to clean up
]

# Display the files contained in installed gems.
export extern "gem contents" [
    ...gem-common-flags
    --version(-v)*: string  # Specify version of gem to inspect
    --all  # Contents for all installed gems
    --spec-dir(-s): list<directory>  # Search for specifications in listed directories
    --[no-]lib-only(-l)  # Only return files in the gem's `lib_dirs`
    --[no-]prefix  # Include installed filesystem path prefix
    --[no-]show-install-dir  # Show only the gem installation directory
    ...gems: string@gem-installed.value | string  # Installed gems to list files for
]

# Show the dependencies of an installed or remote gem.
export extern "gem dependency" [
    ...gem-common-flags
    ...gem-version-flags
    ...gem-local-remote-flags
    --[no-]reverse-dependencies(-R)  # Include installed gems that depend on matching gems
    --pipe(-p)  # Pipe Format (`name --version ver`)
    gem?: string@gem-installed.value | string  # Gem name or regular expression
]

# Display information about the RubyGems environment.
export extern "gem environment" [
    ...gem-common-flags
    field?: string@$gem_env_fields  # Specific RubyGems environment attribute to print
]

# Run an executable command from a gem, installing it on demand if needed.
export extern "gem exec" [
    ...gem-common-flags
    --source(-s)*: string  # Append URL as remote gem source
    --version(-v): string  # Version requirement of the gem to execute
    --[no-]prerelease  # Allow prerelease version of the gem to be installed
    --gem(-g): string@gem-installed.value | string  # Gem providing the executable
    --conservative  # Prefer the most recent installed version over fetching newest
    ...command: string@command  # Executable and arguments to run
]

# Download a `.gem` package into the current directory without installing.
export extern "gem fetch" [
    ...gem-common-flags
    ...gem-version-flags
    --bulk-threshold(-B): int  # Threshold for switching to bulk synchronization
    (
        --http-proxy(-p)?: string  # Use HTTP proxy for remote operations
        | --no-http-proxy  # Do not use an HTTP proxy
    )?
    --source(-s)*: string  # Append URL as remote gem source
    --clear-sources  # Clear configured gem sources
    --[no-]suggestions  # Suggest alternates when gems are not found
    ...gems: string@gem-installed.value | string  # Gems to download
]

# Generate index files for a gem server directory (`rubygems-generate_index`).
export extern "gem generate_index" [
    ...gem-common-flags
    --directory(-d): directory  # Repository base dir containing `gems/` subdirectory
    --[no-]modern  # Generate modern specs/prerelease_specs indexes
    --update  # Update modern indexes with gems added since last run
]

# Provide help on `gem` commands and topics.
@example "Show help on command" "gem help <command>"
export extern "gem help" [
    ...gem-common-flags
    topic?: string@$gem_help_topics  # Command name or help topic
]

# Show detailed metadata for the given gem.
@example "Show details of a package" "gem info <package>"
export extern "gem info" [
    ...gem-common-flags
    ...gem-query-flags
    gem?: string@gem-installed.value | string  # Gem name to inspect
]

# Install one or more gems into the local repository.
@example "Install the latest version of a gem" "gem install <gem_name>"
@example "Install a specific version of a gem" "gem install <gem_name> -v <1_0_0>"
@example "Install the latest matching (SemVer) version of a gem" "gem install <gem_name> -v '~> <1_0>'"
@example "Install a package" "gem install <package>"
@example "Install a package in user space" "gem install --user-install <package>"
@example "Install specific version of a package" "gem install <package> -v <version>"
export extern "gem install(i)" [
    ...gem-common-flags
    ...gem-install-update-flags
    ...gem-local-remote-flags
    ...gem-version-flags
    --ruby-abi: string  # Target Ruby ABI version
    --cooldown: int  # Skip gem versions published within the last N days
    ...gems: string@gem-packages.value | string@gem-installed.value | path  # Gem names or `.gem` files
    --
    ...build_args: string  # Native extension build flags passed to extconf.rb
]

# Display local gems whose name matches a pattern.
@example "List local packages" "gem list --local"
export extern "gem list" [
    ...gem-common-flags
    ...gem-query-flags
    ...patterns: string@gem-installed.value | string  # Gem name regular expressions
]

# Generate a Ruby lockdown `gem` activation script for a set of gems.
export extern "gem lock" [
    ...gem-common-flags
    --[no-]strict(-s)  # Fail if unable to satisfy a dependency
    ...gems: string@gem-installed.value | string  # `gemname-version` specifications to lock
]

# Mirror remote gem files using `~/.gem/.mirrorrc` (`rubygems-mirror`).
export extern "gem mirror" [
    ...gem-common-flags
]

# Open an installed gem's source directory in `$EDITOR`.
export extern "gem open" [
    ...gem-common-flags
    --editor(-e): string@command  # Editor command to prepend to gem path
    --version(-v): string  # Specific gem version to open
    gem: string@gem-installed.value | string  # Installed gem name to open
]

# Display all installed gems that have newer remote versions.
export extern "gem outdated" [
    ...gem-common-flags
    ...gem-local-remote-flags
    --platform*: string@$gem_platforms | string  # Target platform to check
    --cooldown: int  # Ignore versions published within the last N days
]

# Manage gem owners of a gem on the push server.
export extern "gem owner" [
    ...gem-common-flags
    ...gem-cutter-flags
    (
        --http-proxy(-p)?: string  # Use HTTP proxy for remote requests
        | --no-http-proxy  # Do not use an HTTP proxy
    )?
    --add(-a)*: string  # Add an owner by email or handle
    --remove(-r)*: string  # Remove an owner by email or handle
    gem: string@gem-installed.value | string  # Gem to view or update ownership for
]

# Restore installed gems to pristine condition from cached `.gem` files.
export extern "gem pristine" [
    ...gem-common-flags
    --all  # Restore all installed gems to pristine condition
    --skip*: string@gem-installed.value | string  # Skip named gem when used with `--all`
    --[no-]extensions  # Restore gems with native extensions alongside regular gems
    --only-missing-extensions  # Only rebuild gems with missing extensions
    --only-executables  # Only restore gem executables
    --only-plugins  # Only restore RubyGems plugins
    --[no-]env-shebang(-E)  # Rewrite executables with a `/usr/bin/env` shebang
    --install-dir(-i): directory  # Gem repository to restore gems in
    --bindir(-n): directory  # Directory where executables are located
    --version(-v)*: string  # Restore specific version of gem
    ...gems: string@gem-installed.value | string  # Installed gems to restore
]

# Push a built `.gem` package up to the gem server.
export extern "gem push" [
    ...gem-common-flags
    ...gem-cutter-flags
    (
        --http-proxy(-p)?: string  # Use HTTP proxy for remote requests
        | --no-http-proxy  # Do not use an HTTP proxy
    )?
    --platform: string@$gem_platforms | string  # Expected platform of pushed gem
    --ruby-abi: string  # Ruby ABI version constraint
    --attestation*: path  # Sigstore attestation bundle file to attach
    gem?: string@gem-packages.value | path  # Built `.gem` file to publish
]

# Query gem information in local or remote repositories.
export extern "gem query" [
    ...gem-common-flags
    ...gem-query-flags
    --name-matches(-n): string  # Regexp to match against gem names
]

# Generate RDoc and RI documentation for pre-installed gems.
export extern "gem rdoc" [
    ...gem-common-flags
    --all  # Generate RDoc/RI documentation for all installed gems
    --[no-]rdoc  # Generate RDoc HTML documentation
    --[no-]ri  # Generate RI data
    --[no-]overwrite  # Overwrite installed documentation
    --version(-v)*: string  # Specify version of gem to document
    ...gems: string@gem-installed.value | string  # Installed gems to generate docs for
]

# Attempt to reproduce a bit-for-bit build of a published gem.
export extern "gem rebuild" [
    ...gem-common-flags
    --diff  # Compare mismatched archives using `diffoscope`
    --force  # Skip validation of the gemspec
    --strict  # Consider warnings as errors when validating the gemspec
    --source: string  # Gem source URL to download reference `.gem` from
    --original: string@gem-packages.value | path  # Local `.gem` file to compare against
    --gemspec: string@gem-gemspecs.value | path  # Gemspec file to build with
    -C: directory@cwd  # Run build in directory instead of current directory
    gem_name: string@gem-installed.value | string  # Gem name to rebuild
    gem_version: string  # Exact gem version to reproduce
]

# Display remote gems whose name matches a pattern.
@example "Search for remote gem(s) and show all available versions" "gem search <regex> -a"
@example "Search for a package" "gem search <package>"
export extern "gem search" [
    ...gem-common-flags
    ...gem-query-flags
    ...patterns: string  # Regular expressions to match remote gem names
]

# Start a local web server hosting RDoc (`rubygems-server`).
export extern "gem server" [
    ...gem-common-flags
    --port(-p): int  # Port to listen on (default 8808)
    --dir(-d)*: directory  # Gem installation directories from which to serve gems
    --[no-]daemon  # Run server as background daemon
    --bind(-b)*: string  # Host addresses to bind server on
]

# Install or upgrade RubyGems itself from an unpacked RubyGems source tree.
export extern "gem setup" [
    ...gem-common-flags
    --previous-version: string  # Previous RubyGems version for upgrade cleanup
    --prefix: directory  # Installation prefix path
    --destdir: directory  # Staging root directory (`DESTDIR`)
    --[no-]vendor  # Install into vendorlibdir instead of sitelibdir
    --[no-]format-executable  # Match `gem` executable name to `ruby` binary name
    --[no-]document?: list<string@$gem_doc_types>  # Generate RubyGems RDoc/RI docs
    --[no-]rdoc  # Generate RDoc HTML documentation for RubyGems
    --[no-]ri  # Generate RI documentation for RubyGems
    --[no-]regenerate-binstubs  # Regenerate installed gem executable wrappers
    --[no-]regenerate-plugins  # Regenerate installed gem plugin wrappers
    --[no-]force(-f)  # Force installation
    --[no-]env-shebang(-E)  # Rewrite executable shebang with `/usr/bin/env`
]

# Sign in to a gemcutter-compatible host and store API credentials.
export extern "gem signin(login)" [
    ...gem-common-flags
    --host: string  # Gemcutter-compatible host URL to authenticate with
    --otp: string  # Multifactor authentication digit code
]

# Sign out from all active gemcutter sessions.
export extern "gem signout(logout)" [
    ...gem-common-flags
]

# Manage the remote sources and source cache RubyGems uses to search for gems.
export extern "gem sources" [
    ...gem-common-flags
    (
        --http-proxy(-p)?: string  # Use HTTP proxy for remote operations
        | --no-http-proxy  # Do not use an HTTP proxy
    )?
    --add(-a): string  # Add remote source URI
    --append*: string  # Append remote source URI
    --prepend*: string  # Prepend remote source URI
    --list(-l)  # List configured sources
    --remove(-r): string  # Remove remote source URI
    --clear-all(-c)  # Remove all cached source indexes
    --update(-u)  # Update source index cache
    --[no-]force(-f)  # Skip interactive confirmation prompts
]

# Display a gem's specification in YAML, Ruby, or Marshal format.
export extern "gem specification" [
    ...gem-common-flags
    ...gem-version-flags
    ...gem-local-remote-flags
    --all  # Output specifications for all matching versions
    (
        --yaml  # Output YAML format (default)
        | --ruby  # Output Ruby `.gemspec` format
        | --marshal  # Output Marshal dump format
    )?
    gem?: string@gem-packages.value | string@gem-installed.value | path  # Gem name or `.gem` file
    field?: string  # Optional Gemspec attribute name (e.g. `authors`, `homepage`)
]

# List installed gems sorted by their last file access times.
export extern "gem stale" [
    ...gem-common-flags
]

# Uninstall gems from the local repository.
@example "Uninstall a gem" "gem uninstall <gem_name>"
@example "Uninstall a specific version of a gem" "gem uninstall <gem_name> -v <1_0_0>"
@example "Uninstall a package" "gem uninstall <package>"
export extern "gem uninstall" [
    ...gem-common-flags
    --[no-]all(-a)  # Uninstall all matching versions
    --[no-]ignore-dependencies(-I)  # Ignore dependency requirements while uninstalling
    --[no-]check-development(-D)  # Check development dependencies while uninstalling
    --[no-]executables(-x)  # Uninstall applicable executables without confirmation
    --install-dir(-i): directory  # Directory to uninstall gem from
    --bindir(-n): directory  # Directory to remove executables from
    --[no-]user-install  # Uninstall from user's home gem directory
    --[no-]format-executable  # Assume executable names match Ruby's program prefix/suffix
    --[no-]force  # Uninstall all versions of named gems ignoring dependencies
    --[no-]abort-on-dependent  # Prevent uninstalling gems depended on by other gems
    --version(-v)*: string  # Specify version of gem to uninstall
    --platform*: string@$gem_platforms | string  # Specify platform of gem to uninstall
    --vendor  # Uninstall gem from the vendor directory
    ...gems: string@gem-installed.value | string  # Installed gems to uninstall
]

# Unpack an installed or local `.gem` into the current or target directory.
export extern "gem unpack" [
    ...gem-common-flags
    --target: directory  # Target directory for unpacking
    --spec  # Unpack only the `.gemspec` metadata file
    --trust-policy(-P): string@$gem_trust_policies  # Gem signature security policy
    --version(-v): string  # Version of gem to unpack
    ...gems: string@gem-packages.value | string@gem-installed.value | path  # Gems or `.gem` files to unpack
]

# Update installed gems (or RubyGems itself with `--system`) to latest versions.
@example "Update a gem" "gem update <gem_name>"
@example "Upgrade a package" "gem update <package>"
export extern "gem update" [
    ...gem-common-flags
    ...gem-install-update-flags
    ...gem-local-remote-flags
    --platform*: string@$gem_platforms | string  # Target platform of gems to update
    --[no-]prerelease  # Allow prerelease versions as update targets
    --system?: string  # Update the RubyGems system software (to latest or VERSION)
    --cooldown: int  # Ignore versions published within the last N days
    ...gems: string@gem-installed.value | string  # Installed gems to update
]

# Find the filesystem location of a library file you can `require`.
export extern "gem which" [
    ...gem-common-flags
    --[no-]all(-a)  # Show all matching files across $LOAD_PATH and gems
    --[no-]gems-first(-g)  # Search gems before non-gems on $LOAD_PATH
    ...files: string  # Requireable library paths (e.g. `rake`, `json/ext`)
]

# Remove a pushed gem version from the remote gem index.
export extern "gem yank" [
    ...gem-common-flags
    ...gem-cutter-flags
    --version(-v): string  # Version of gem to remove
    --platform: string@$gem_platforms | string  # Platform of gem to remove
    --ruby-abi: string  # Ruby ABI version of gem to remove
    gem: string@gem-installed.value | string  # Gem name to yank
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
