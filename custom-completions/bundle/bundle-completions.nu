# Completions for `bundle` and `bundler`, derived from `ruby/rubygems`
# `lib/bundler/cli.rb`, `lib/bundler/cli/*.rb`, and `lib/bundler/settings.rb`.
#
# Includes `export alias bundler = bundle`, all Bundler subcommands and command
# aliases (`i`, `c`, `ls`, `e`/`ex`/`exe`, `package`/`pack`), real `Bundler::Settings`
# configuration keys with relational `key -> val` completion on `bundle config set`,
# and pure-Nushell providers for `Gemfile` / `Gemfile.lock` / `.bundle/config`.

const bundle_trust_policies = [
    [value description];
    [NoSecurity "Do not verify cryptographic gem signatures"]
    [AlmostNoSecurity "Verify signatures if present, allow unsigned gems"]
    [LowSecurity "Verify signed gems against embedded certificates"]
    [MediumSecurity "Require valid trusted signatures on signed gems"]
    [HighSecurity "Only install cryptographically signed and trusted gems"]
]

const bundle_platforms = [
    [value description];
    [ruby "Pure-Ruby or source-compiled platform"]
    [x86_64-linux "64-bit x86 Linux (glibc)"]
    [x86_64-linux-musl "64-bit x86 Linux (musl)"]
    [aarch64-linux "64-bit ARM Linux (glibc)"]
    [aarch64-linux-musl "64-bit ARM Linux (musl)"]
    [arm64-darwin "Apple Silicon macOS"]
    [x86_64-darwin "Intel macOS"]
    [x64-mingw-ucrt "64-bit Windows (UCRT)"]
    [java "JRuby JVM platform"]
]

const bundle_ext_langs = [
    [value description];
    [c "C native extension boilerplate"]
    [rust "Rust (rb-sys / magnus) native extension boilerplate"]
    [go "Go native extension boilerplate"]
]

const bundle_test_frameworks = [
    [value description];
    [rspec "RSpec behaviour-driven test suite"]
    [minitest "Minitest unit test suite"]
    [test-unit "test-unit xUnit test suite"]
]

const bundle_ci_providers = [
    [value description];
    [github "GitHub Actions workflow"]
    [gitlab "GitLab CI pipeline"]
    [circle "CircleCI configuration"]
]

const bundle_linters = [
    [value description];
    [rubocop "RuboCop linter and formatter"]
    [standard "StandardRB zero-config linter"]
]

const bundle_viz_formats = [png jpg svg dot ps pdf]

const bundle_help_topics = [
    [value description];
    [gemfile "Bundler Gemfile DSL manual"]
    [install "Install the current environment to the system"]
    [update "Update gems in the current environment"]
    [cache "Cache .gem archives into vendor/cache"]
    [package "Alias for cache"]
    [exec "Run a command in the context of the bundle"]
    [config "Retrieve or set Bundler configuration values"]
    [add "Add gems to Gemfile and install"]
    [binstubs "Generate binstubs for bundled gem executables"]
    [check "Verify all Gemfile dependencies are installed"]
    [show "Show source path of a bundled gem"]
    [outdated "List bundled gems with newer versions available"]
    [open "Open a bundled gem in $EDITOR"]
    [lock "Create or update Gemfile.lock without installing"]
    [env "Print Bundler diagnostic environment details"]
    [init "Generate a fresh Gemfile in the current directory"]
    [gem "Scaffold a new RubyGem project"]
    [platform "Display platform compatibility information"]
    [clean "Remove unused gems from the bundle path"]
    [doctor "Check the bundle and OS libraries for issues"]
    [remove "Remove gems from the Gemfile"]
    [list "List all gems in the current bundle"]
    [info "Show detailed metadata for a bundled gem"]
    [pristine "Restore bundled gems to pristine condition"]
    [fund "List gems seeking funding assistance"]
    [licenses "Print licenses of all gems in the bundle"]
    [plugin "Manage Bundler plugins"]
    [console "Open an IRB/REPL session with the bundle preloaded"]
    [issue "Instructions for reporting a Bundler bug"]
    [version "Print Bundler version information"]
]

const bundle_config_keys = [
    [value description];
    [auto_install "Automatically run bundle install before commands when gems are missing"]
    [bin "Directory for generated binstubs"]
    [cache_all "Cache all gem sources including git and path gems"]
    [cache_all_platforms "Cache gems for every platform in Gemfile.lock"]
    [cache_path "Directory where bundle cache stores .gem files (default vendor/cache)"]
    [clean "Automatically run bundle clean after installing"]
    [console "REPL command launched by bundle console (e.g. irb, pry)"]
    [cooldown "Minimum age in days required for newly published gem versions"]
    [credential_store "Credential store backend for source authentication"]
    [default_cli_command "Default subcommand when running bare `bundle` (install or cli_help)"]
    [deployment "Disallow Gemfile.lock changes and install into vendor/bundle"]
    [disable_checksum_validation "Skip SHA-256 verification of downloaded gems"]
    [disable_exec_load "Always spawn a new Ruby process in bundle exec"]
    [disable_local_branch_check "Allow local.<gem> overrides without matching git branch"]
    [disable_local_revision_check "Allow local.<gem> overrides without matching git revision"]
    [disable_shared_gems "Isolate bundle gems from system RubyGems"]
    [disable_version_check "Stop checking rubygems.org for newer Bundler versions"]
    [force_ruby_platform "Ignore precompiled native gems and compile from source (ruby platform)"]
    [frozen "Disallow updating Gemfile.lock during installation"]
    ["gem.bundle" "Run bundle install automatically after bundle gem"]
    ["gem.changelog" "Generate CHANGELOG.md in bundle gem"]
    ["gem.ci" "Default CI workflow template for bundle gem (github, gitlab, circle)"]
    ["gem.coc" "Generate CODE_OF_CONDUCT.md in bundle gem"]
    ["gem.github_username" "GitHub handle substituted into bundle gem templates"]
    ["gem.linter" "Default linter for bundle gem (rubocop, standard)"]
    ["gem.mit" "Generate MIT LICENSE.txt in bundle gem"]
    ["gem.rubocop" "Legacy RuboCop toggle for bundle gem"]
    ["gem.test" "Default test framework for bundle gem (rspec, minitest, test-unit)"]
    [gemfile "Path to the Gemfile Bundler should read"]
    ["git.allow_insecure" "Allow unencrypted git:// URLs"]
    [global_gem_cache "Share downloaded gem cache across all projects on machine"]
    [ignore_messages "Suppress post-install messages for all gems (`ignore_messages.<gem>` for one)"]
    [init_gems_rb "Generate gems.rb instead of Gemfile in bundle init"]
    [inline "Enable bundler/inline mode"]
    [jobs "Number of parallel worker threads for gem installation"]
    [keep_outdated_cache "Keep stale .gem files in vendor/cache"]
    [lockfile "Custom lockfile path instead of Gemfile.lock"]
    [lockfile_checksums "Record SHA-256 checksums in Gemfile.lock"]
    [no_build_extension "Skip compiling native C/Rust extensions"]
    [no_install "Skip installing gems during bundle cache"]
    [no_install_plugin "Skip installing RubyGems plugins"]
    [no_prune "Legacy alias of keep_outdated_cache"]
    [only "Space- or colon-separated groups to install exclusively"]
    [path "Directory to install bundled gems into (e.g. vendor/bundle)"]
    ["path.system" "Install gems into default system GEM_HOME"]
    [plugins "Enable Bundler plugin system"]
    [prefer_patch "Prefer patch-level upgrades during bundle update"]
    [prune "Prune unused cached gems"]
    [redirect "Maximum number of HTTP redirects allowed"]
    [retry "Number of retries for failed network requests"]
    [shebang "Ruby executable name written into binstub shebangs"]
    [silence_deprecations "Silence Bundler deprecation warnings"]
    [silence_root_warning "Silence warning when running Bundler as root"]
    [simulate_version "Simulate target Bundler major version behavior"]
    [ssl_ca_cert "Path to custom CA certificate file or directory"]
    [ssl_client_cert "Path to X.509 client certificate and key"]
    [ssl_verify_mode "OpenSSL verification mode integer (0=none, 1=peer)"]
    [system_bindir "System executable directory override"]
    [timeout "Network read/open timeout in seconds"]
    [trust-policy "RubyGems cryptographic signature verification policy"]
    [update_requires_all_flag "Require explicit --all when running bare bundle update"]
    [verbose "Print debug diagnostics on every Bundler command"]
    [version "Bundler version selection mode (lockfile or system)"]
    [with "Additional optional Gemfile groups to include"]
    [without "Gemfile groups to exclude from installation"]
]

const bundle_config_values = [
    [key val description];
    [auto_install "true" "Enable automatic bundle install"]
    [auto_install "false" "Disable automatic bundle install"]
    [cache_all "true" "Include git and path gems in vendor/cache"]
    [cache_all "false" "Cache only .gem packages"]
    [cache_all_platforms "true" "Cache gems for all locked platforms"]
    [cache_all_platforms "false" "Cache gems only for current platform"]
    [clean "true" "Automatically clean unused gems after install"]
    [clean "false" "Do not clean automatically"]
    [console irb "Standard Interactive Ruby REPL"]
    [console pry "Pry developer console"]
    [console ripl "Ripl lightweight shell"]
    [default_cli_command install "Run bundle install on bare `bundle`"]
    [default_cli_command cli_help "Show command help on bare `bundle`"]
    [deployment "true" "Enable deployment mode"]
    [deployment "false" "Disable deployment mode"]
    [disable_checksum_validation "true" "Skip checksum validation"]
    [disable_checksum_validation "false" "Validate gem checksums"]
    [disable_exec_load "true" "Disable Kernel.load fast-path in bundle exec"]
    [disable_exec_load "false" "Allow Kernel.load fast-path in bundle exec"]
    [disable_local_branch_check "true" "Skip local git branch check"]
    [disable_local_branch_check "false" "Enforce local git branch check"]
    [disable_local_revision_check "true" "Skip local git revision check"]
    [disable_local_revision_check "false" "Enforce local git revision check"]
    [disable_shared_gems "true" "Isolate gems from system GEM_HOME"]
    [disable_shared_gems "false" "Allow shared system gems"]
    [disable_version_check "true" "Disable outdated-Bundler warning"]
    [disable_version_check "false" "Check rubygems.org for newer Bundler"]
    [force_ruby_platform "true" "Compile all gems from source (ruby platform)"]
    [force_ruby_platform "false" "Allow precompiled native platform gems"]
    [frozen "true" "Forbid Gemfile.lock modifications"]
    [frozen "false" "Allow Gemfile.lock updates"]
    ["gem.bundle" "true" "Run bundle install after bundle gem"]
    ["gem.bundle" "false" "Skip bundle install after bundle gem"]
    ["gem.changelog" "true" "Generate CHANGELOG.md by default"]
    ["gem.changelog" "false" "Omit CHANGELOG.md by default"]
    ["gem.ci" github "GitHub Actions"]
    ["gem.ci" gitlab "GitLab CI"]
    ["gem.ci" circle "CircleCI"]
    ["gem.ci" "false" "No CI configuration"]
    ["gem.coc" "true" "Generate CODE_OF_CONDUCT.md by default"]
    ["gem.coc" "false" "Omit CODE_OF_CONDUCT.md by default"]
    ["gem.linter" rubocop "RuboCop"]
    ["gem.linter" standard "StandardRB"]
    ["gem.linter" "false" "No linter"]
    ["gem.mit" "true" "Generate MIT license by default"]
    ["gem.mit" "false" "Omit MIT license by default"]
    ["gem.rubocop" "true" "Enable RuboCop"]
    ["gem.rubocop" "false" "Disable RuboCop"]
    ["gem.test" rspec "RSpec"]
    ["gem.test" minitest "Minitest"]
    ["gem.test" test-unit "test-unit"]
    ["gem.test" "false" "No test framework"]
    ["git.allow_insecure" "true" "Allow unencrypted git://"]
    ["git.allow_insecure" "false" "Disallow unencrypted git://"]
    [global_gem_cache "true" "Enable machine-wide gem cache"]
    [global_gem_cache "false" "Use per-project gem cache"]
    [ignore_messages "true" "Suppress all post-install messages"]
    [ignore_messages "false" "Show post-install messages"]
    [init_gems_rb "true" "Create gems.rb in bundle init"]
    [init_gems_rb "false" "Create Gemfile in bundle init"]
    [inline "true" "Enable inline mode"]
    [inline "false" "Disable inline mode"]
    [keep_outdated_cache "true" "Retain outdated cached .gem files"]
    [keep_outdated_cache "false" "Prune outdated cached .gem files"]
    [lockfile_checksums "true" "Write CHECKSUMS section to Gemfile.lock"]
    [lockfile_checksums "false" "Omit CHECKSUMS section"]
    [no_build_extension "true" "Skip compiling native extensions"]
    [no_build_extension "false" "Compile native extensions"]
    [no_install "true" "Do not install gems during bundle cache"]
    [no_install "false" "Install gems normally"]
    [no_install_plugin "true" "Skip gem plugin installation"]
    [no_install_plugin "false" "Install gem plugins"]
    [no_prune "true" "Keep stale gems in vendor/cache"]
    [no_prune "false" "Prune stale gems from vendor/cache"]
    ["path.system" "true" "Install gems into system GEM_HOME"]
    ["path.system" "false" "Use configured bundle path"]
    [plugins "true" "Enable Bundler plugins"]
    [plugins "false" "Disable Bundler plugins"]
    [prefer_patch "true" "Prefer patch updates by default"]
    [prefer_patch "false" "Allow major/minor updates by default"]
    [silence_deprecations "true" "Silence deprecation warnings"]
    [silence_deprecations "false" "Show deprecation warnings"]
    [silence_root_warning "true" "Silence root-user install warning"]
    [silence_root_warning "false" "Warn when installing as root"]
    [ssl_verify_mode "0" "OpenSSL::SSL::VERIFY_NONE"]
    [ssl_verify_mode "1" "OpenSSL::SSL::VERIFY_PEER"]
    [trust-policy NoSecurity "Do not verify signatures"]
    [trust-policy AlmostNoSecurity "Verify signatures if present"]
    [trust-policy LowSecurity "Verify signed gems"]
    [trust-policy MediumSecurity "Require valid signatures on signed gems"]
    [trust-policy HighSecurity "Only install signed trusted gems"]
    [update_requires_all_flag "true" "Require --all for full bundle update"]
    [update_requires_all_flag "false" "Allow bare bundle update"]
    [verbose "true" "Enable verbose output"]
    [verbose "false" "Disable verbose output"]
    [version lockfile "Run exact Bundler version from BUNDLED WITH"]
    [version system "Run active system Bundler version"]
]

# Walk upward from `start` to locate the nearest matching project file.
def bundle-find-up [start: path, files: list<string>]: nothing -> any {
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

# Resolve active `Gemfile` (from `--gemfile`, `$BUNDLE_GEMFILE`, or walking up).
def bundle-gemfile-path [gemfile?: path]: nothing -> any {
    if $gemfile != null and ($gemfile | path exists) {
        return ($gemfile | path expand)
    }
    if ($env.BUNDLE_GEMFILE? | default "") != "" and ($env.BUNDLE_GEMFILE | path exists) {
        return ($env.BUNDLE_GEMFILE | path expand)
    }
    bundle-find-up $env.PWD ["Gemfile" "gems.rb"]
}

# Resolve active `Gemfile.lock` / `gems.locked`.
def bundle-lockfile-path [gemfile?: path, lockfile?: path]: nothing -> any {
    if $lockfile != null and ($lockfile | path exists) {
        return ($lockfile | path expand)
    }
    if ($env.BUNDLE_LOCKFILE? | default "") != "" and ($env.BUNDLE_LOCKFILE | path exists) {
        return ($env.BUNDLE_LOCKFILE | path expand)
    }
    let gf = (bundle-gemfile-path $gemfile)
    if $gf != null {
        let candidate = if ($gf | path basename) == "gems.rb" {
            ($gf | path dirname | path join "gems.locked")
        } else {
            $"($gf).lock"
        }
        if ($candidate | path exists) {
            return $candidate
        }
    }
    bundle-find-up $env.PWD ["Gemfile.lock" "gems.locked"]
}

# Direct dependencies declared in `Gemfile` / `gems.rb` (for `bundle remove`, etc.).
def bundle-direct-gems [--gemfile: path]: nothing -> table<value: string, description: string> {
    let gf = (bundle-gemfile-path $gemfile)
    if $gf == null { return [] }
    let lines = (try { open --raw $gf | lines } catch { [] })
    mut rows = []
    mut cur_groups = []
    mut block_depth = 0
    for line in $lines {
        let trimmed = ($line | str trim)
        if ($trimmed =~ '^group\b') and ($trimmed =~ '\bdo\b') {
            let syms = ($trimmed | parse --regex ':(?<g>[A-Za-z0-9_]+)' | get g)
            let strs = ($trimmed | parse --regex '[''"](?<g>[A-Za-z0-9_]+)[''"]' | get g)
            $cur_groups = ($syms | append $strs)
            $block_depth = 1
        } else if $block_depth > 0 and ($trimmed == "end" or ($trimmed =~ '^end\s*(#.*)?$')) {
            $block_depth = ($block_depth - 1)
            if $block_depth == 0 {
                $cur_groups = []
            }
        } else if ($trimmed =~ '^gem\s+[''"]') {
            let parsed = ($trimmed | parse --regex '^gem\s+[''"](?<name>[A-Za-z0-9._-]+)[''"](?:\s*,\s*[''"](?<ver>[^''"]+)[''"])?')
            if ($parsed | is-not-empty) {
                let item = ($parsed | first)
                let ver_desc = if ($item.ver? | default "") != "" { $item.ver } else { "Gemfile" }
                let grp_desc = if ($cur_groups | is-not-empty) {
                    $" [($cur_groups | str join ', ')]"
                } else { "" }
                $rows = ($rows | append {value: $item.name, description: $"($ver_desc)($grp_desc)"})
            }
        }
    }
    $rows | uniq-by value
}

# All bundled gems (combining resolved `Gemfile.lock` specs and direct `Gemfile` gems).
def bundle-gems [--gemfile: path, --lockfile: path]: nothing -> table<value: string, description: string> {
    mut rows = []
    let lf = (bundle-lockfile-path $gemfile $lockfile)
    if $lf != null {
        let locked = (
            try {
                open --raw $lf
                | lines
                | parse --regex '^\s{4}(?<name>[A-Za-z0-9._-]+)\s+\((?<ver>[^)]+)\)\s*$'
                | each {|r| {value: $r.name, description: $"locked (($r.ver))"} }
            } catch { [] }
        )
        $rows = ($rows | append $locked)
    }
    let direct = (bundle-direct-gems --gemfile $gemfile)
    $rows | append $direct | uniq-by value
}

# Groups declared in `Gemfile` / `gems.rb`.
def bundle-groups [--gemfile: path]: nothing -> table<value: string, description: string> {
    let gf = (bundle-gemfile-path $gemfile)
    if $gf == null {
        return [
            {value: default, description: "Default unscoped group"}
            {value: development, description: "Development group"}
            {value: test, description: "Test group"}
        ]
    }
    let lines = (try { open --raw $gf | lines } catch { [] })
    mut groups = ["default"]
    for line in $lines {
        if ($line =~ '^\s*group\b') {
            let syms = ($line | parse --regex ':(?<g>[A-Za-z0-9_]+)' | get g)
            let strs = ($line | parse --regex '[''"](?<g>[A-Za-z0-9_]+)[''"]' | get g)
            $groups = ($groups | append $syms | append $strs)
        } else if ($line =~ '\bgroups?:') {
            let tail = ($line | split row --regex '\bgroups?:' | last)
            let syms = ($tail | parse --regex ':(?<g>[A-Za-z0-9_]+)' | get g)
            let strs = ($tail | parse --regex '[''"](?<g>[A-Za-z0-9_]+)[''"]' | get g)
            $groups = ($groups | append $syms | append $strs)
        }
    }
    $groups | uniq | each {|g| {value: $g, description: "Gemfile group"} }
}

# Gem sources (`remote:` URLs, git repos, local paths) from `Gemfile` and `Gemfile.lock`.
def bundle-sources [--gemfile: path]: nothing -> table<value: string, description: string> {
    mut rows = []
    let lf = (bundle-lockfile-path $gemfile)
    if $lf != null {
        let remotes = (
            try {
                open --raw $lf
                | lines
                | parse --regex '^\s*remote:\s*(?<src>\S+)\s*$'
                | each {|r| {value: $r.src, description: "Locked source"} }
            } catch { [] }
        )
        $rows = ($rows | append $remotes)
    }
    let gf = (bundle-gemfile-path $gemfile)
    if $gf != null {
        let srcs = (
            try {
                open --raw $gf
                | lines
                | parse --regex '^\s*(?:source|git|path)\s+[''"](?<src>[^''"]+)[''"]'
                | each {|r| {value: $r.src, description: "Gemfile source"} }
            } catch { [] }
        )
        $rows = ($rows | append $srcs)
    }
    $rows | uniq-by value
}

# Platforms currently recorded in `Gemfile.lock`'s `PLATFORMS` section.
def bundle-locked-platforms [--gemfile: path, --lockfile: path]: nothing -> table<value: string, description: string> {
    let lf = (bundle-lockfile-path $gemfile $lockfile)
    if $lf == null { return $bundle_platforms }
    let lines = (try { open --raw $lf | lines } catch { [] })
    mut in_platforms = false
    mut plats = []
    for line in $lines {
        if $line == "PLATFORMS" {
            $in_platforms = true
        } else if $in_platforms {
            if ($line =~ '^\s{2}\S') {
                $plats = ($plats | append ($line | str trim))
            } else if ($line | str trim) == "" or ($line =~ '^[A-Z]') {
                $in_platforms = false
            }
        }
    }
    if ($plats | is-empty) {
        $bundle_platforms
    } else {
        $plats | uniq | each {|p| {value: $p, description: "Locked platform in Gemfile.lock"} }
    }
}

# Config keys combining built-in `Bundler::Settings` keys and any keys in `.bundle/config`
# or `~/.bundle/config`.
def bundle-active-config-keys []: nothing -> table<value: string, description: string> {
    mut extra = []
    mut files = []
    let local_cfg = (bundle-find-up $env.PWD [".bundle/config"])
    if $local_cfg != null {
        $files = ($files | append $local_cfg)
    }
    if ($env.HOME? | default "") != "" {
        let global_cfg = ($env.HOME | path join ".bundle" "config")
        if ($global_cfg | path exists) {
            $files = ($files | append $global_cfg)
        }
    }
    for cfg in $files {
        let parsed = (
            try {
                open --raw $cfg
                | lines
                | parse --regex '^\s*BUNDLE_(?<raw>[A-Za-z0-9_]+)\s*:\s*(?<val>.*)$'
                | each {|r|
                    let key = (
                        $r.raw
                        | str replace --all "___" "-"
                        | str replace --all "__" "."
                        | str lowercase
                    )
                    {value: $key, description: $"configured: ($r.val | str trim | str trim --char '"')"}
                }
            } catch { [] }
        )
        $extra = ($extra | append $parsed)
    }
    $extra | append $bundle_config_keys | uniq-by value
}

# Local `*.gemspec` files for `bundle init --gemspec`.
def bundle-gemspecs []: nothing -> table<value: string, description: string> {
    try {
        glob *.gemspec --no-dir
        | each {|p| {value: ($p | path basename), description: "Local gemspec"} }
    } catch { [] }
}

type bundle-gem-name = string@bundle-gems.value | string
type bundle-config-key = string@bundle-active-config-keys.value | ["build." gem: bundle-gem-name | "local." gem: bundle-gem-name | "ignore_messages." gem: bundle-gem-name | "mirror." url: string] | string

# Manage Ruby application gem dependencies with Bundler.
@global [--no-color --retry --verbose --help]
export extern bundle [
    --no-color  # Disable ANSI colorization in output
    --retry(-r): int  # Number of times to retry failed network commands
    --verbose(-V)  # Enable verbose diagnostic output mode
    --version(-v)  # Print Bundler version information
    --help(-h)  # Display Bundler help summary
]

export alias bundler = bundle

# Install the gems specified in `Gemfile` and `Gemfile.lock`.
export extern "bundle install(i)" [
    --binstubs?: directory  # Generate binstubs for bundled gems (legacy)
    --clean  # Run bundle clean automatically after install (legacy)
    --deployment  # Install using defaults tuned for deployment environments (legacy)
    --frozen  # Disallow Gemfile.lock updates after install (legacy)
    --full-index  # Fall back to single-file modern index of all gems
    --gemfile: path  # Use the specified Gemfile instead of default `Gemfile`
    --jobs(-j): int  # Number of parallel worker jobs for installing gems
    --local  # Use local gem cache without fetching remotely
    --lockfile: path  # Use the specified lockfile path instead of default
    --prefer-local  # Prefer cached local gems over newer remote versions
    --no-cache  # Do not update `vendor/cache` with newly bundled gems
    --no-lock  # Do not write a lockfile
    --force(--redownload)  # Force redownloading and reinstalling every gem
    --no-prune  # Do not remove stale gems from `vendor/cache` (legacy)
    --path: directory  # Install bundled gems to directory instead of system GEM_HOME (legacy)
    --quiet  # Only output warnings and errors
    --shebang: string  # Ruby executable name for generated binstub shebangs (legacy)
    --standalone?: ...string@bundle-groups.value  # Build bundle usable without Bundler at runtime
    --system  # Install to default system GEM_HOME location (legacy)
    --trust-policy(-P): string@$bundle_trust_policies  # RubyGems security policy for gem signatures
    --target-rbconfig: path  # Path to `rbconfig.rb` for target deployment platform
    --without: ...string@bundle-groups.value  # Exclude named Gemfile groups (legacy)
    --with: ...string@bundle-groups.value  # Include optional Gemfile groups (legacy)
    --cooldown: int  # Only consider gem versions published at least N days ago
]

# Update gems in the current bundle to their newest allowed versions.
@example "Update all gems by the rules defined in the `Gemfile` and regenerate `Gemfile.lock`" "bundle update --all"
@example "Update one or more specific gem(s) defined in the `Gemfile`" "bundle update <gem_name1> <gem_name2>"
@example "Update one or more specific gems(s) defined in the `Gemfile` but only to the next patch version" "bundle update --patch <gem_name1> <gem_name2>"
@example "Update all gems within the given group in the `Gemfile`" "bundle update --group <development>"
export extern "bundle update" [
    --all  # Update all gems specified in the Gemfile
    --full-index  # Fall back to single-file modern index of all gems
    --gemfile: path  # Use the specified Gemfile
    --group(-g)*: string@bundle-groups.value  # Update gems belonging to a specific group
    --jobs(-j): int  # Number of parallel worker jobs
    --local  # Resolve updates from local gem cache only
    --quiet  # Only output warnings and errors
    --source*: string@bundle-sources.value | string  # Update a specific `:git` or `:path` source
    --force(--redownload)  # Force reinstalling updated gems even if already present
    --ruby  # Update the locked Ruby version in Gemfile.lock
    --bundler?: string  # Update the `BUNDLED WITH` Bundler version in Gemfile.lock
    (
        --patch  # Prefer updating only to next patch version
        | --minor  # Prefer updating only to next minor version
        | --major  # Prefer updating to latest major version
    )?
    --pre  # Allow prerelease versions when updating gems
    --strict  # Never update any gem past `--patch` / `--minor` / `--major`
    --conservative  # Do not update shared transitive dependencies
    --cooldown: int  # Only consider gem versions published at least N days ago
    ...gems: string@bundle-gems.value | string  # Specific bundled gems to update
]

# Lock and cache all `.gem` archives into `vendor/cache`.
export extern "bundle cache(package pack)" [
    --[no-]all  # Include git and path sources in cache (legacy)
    --all-platforms  # Cache gems for every platform listed in Gemfile.lock
    --cache-path: directory  # Custom cache directory instead of `vendor/cache`
    --gemfile: path  # Use the specified Gemfile
    --no-install  # Only update `vendor/cache` without installing gems
    --no-prune  # Do not remove stale gems from `vendor/cache` (legacy)
    --path: directory  # Specify bundle installation directory (legacy)
    --quiet  # Only output warnings and errors
    --frozen  # Forbid Gemfile.lock updates during cache (legacy)
    --cooldown: int  # Only consider gem versions published at least N days ago
]

# Run a command in the context of the current bundle.
@example "Execute a command in the context of the current bundle" "bundle exec <command> <arguments>"
export extern "bundle exec(e ex exe)" [
    --keep-file-descriptors  # Pass open file descriptors through to executed process
    --gemfile: path  # Use the specified Gemfile
    ...command: string@command  # Command and arguments to run inside the bundle
]

# Retrieve, list, set, or unset Bundler configuration values.
export extern "bundle config" [
    --parseable  # Format output as minimal `key=value` lines
    (
        --global  # Operate on user-wide `~/.bundle/config`
        | --local  # Operate on project `.bundle/config`
    )?
    --delete  # Delete the given configuration key (legacy)
    key?: bundle-config-key  # Bundler configuration key
    ...value: string  # Configuration value to store (legacy interface)
]

# List all active Bundler configuration settings and their locations.
export extern "bundle config list" [
    --parseable  # Format output as minimal `key=value` lines
]

# Print the configured value and precedence chain for a Bundler setting.
export extern "bundle config get" [
    --parseable  # Format output as minimal `key=value` line
    key: bundle-config-key  # Bundler configuration key to read
]

# Store a Bundler configuration setting locally or globally.
export extern "bundle config set" [
    --parseable  # Format output as minimal `key=value` line
    (
        --local  # Write to project `.bundle/config`
        | --global  # Write to user-wide `~/.bundle/config`
    )?
    key: bundle-config-key  # Bundler configuration key to set
    val: string@$bundle_config_values.val | string  # Configuration value
    ...extra_values: string  # Additional space-separated list elements
]

# Store a Bundler configuration value that itself begins with `-` (e.g. `build.nokogiri --use-system-libraries`).
@options-first
export extern "bundle config set" [
    --parseable  # Format output as minimal `key=value` line
    (
        --local  # Write to project `.bundle/config`
        | --global  # Write to user-wide `~/.bundle/config`
    )?
    key: bundle-config-key  # Bundler configuration key to set
    val: string@$bundle_config_values.val | string  # Configuration value
    ...extra_values: string  # Additional flags or list elements stored in the value
]

# Remove a Bundler configuration setting from local and/or global config.
export extern "bundle config unset" [
    --parseable  # Format output minimally
    (
        --local  # Remove only from project `.bundle/config`
        | --global  # Remove only from user-wide `~/.bundle/config`
    )?
    key: bundle-config-key  # Bundler configuration key to unset
]

# Add one or more gems to `Gemfile` and run `bundle install`.
export extern "bundle add" [
    --version(-v): string  # Version constraint for added gem (e.g. `~> 7.2`)
    --group(-g): list<string@bundle-groups.value> | string  # Gemfile group(s) to place gem in
    --source(-s): string@bundle-sources.value | string  # Gem server source URL
    --require(-r): string  # Custom `require:` path or `false`
    --path: directory  # Local filesystem path to gem
    --git: string  # Git repository URL
    --github: string  # GitHub `owner/repo` shorthand
    --branch: string  # Git branch to track
    --ref: string  # Git commit SHA or tag reference
    --glob: string  # Relative glob pattern to `.gemspec` inside git/path source
    --quiet  # Only output warnings and errors
    --skip-install  # Add gem to Gemfile without running `bundle install`
    --optimistic  # Use optimistic `>=` version constraint
    --pessimistic  # Use pessimistic `~>` version constraint
    --strict  # Use exact `=` version constraint
    --cooldown: int  # Only consider gem versions published at least N days ago
    (...gems: string)+  # Gem names to add to Gemfile
]

# Generate executable binstubs for gems in the bundle.
export extern "bundle binstubs" [
    --force  # Overwrite existing binstubs in destination directory
    --path: directory  # Binstub destination directory (default `bin`)
    --shebang: string  # Custom Ruby executable name for shebang line
    --standalone  # Generate binstubs that run without Bundler runtime
    --all  # Generate binstubs for all gems in the bundle
    --all-platforms  # Generate binstubs for all platforms
    ...gems: string@bundle-gems.value | string  # Bundled gems to generate binstubs for
]

# Verify that all dependencies required by `Gemfile` are satisfied locally.
export extern "bundle check(c)" [
    --dry-run  # Lock the Gemfile before checking
    --gemfile: path  # Use the specified Gemfile
    --path: directory  # Bundle installation path to check (legacy)
]

# Show all gems in the bundle or the installation directory of one gem.
export extern "bundle show" [
    --paths  # List installation paths of all gems in the bundle
    --outdated  # Include outdated status (legacy)
    --exact-match  # Only match gems whose name equals the argument
    gem?: string@bundle-gems.value | string  # Bundled gem name
]

# List all gems in the current bundle.
export extern "bundle list(ls)" [
    --name-only  # Print only gem names without versions
    --only-group*: string@bundle-groups.value  # Only print gems in the given groups
    --without-group*: string@bundle-groups.value  # Exclude gems in the given groups
    --format: string@[json]  # Output format (`json`)
    --paths  # Print full filesystem path to each gem
]

# Show detailed metadata or installation path for a bundled gem.
export extern "bundle info" [
    --path  # Print full filesystem path to the gem
    --version  # Print only the locked gem version
    --exact-match  # Match gem name exactly
    gem: string@bundle-gems.value | string  # Bundled gem to inspect
]

# List bundled gems that have newer versions available.
export extern "bundle outdated" [
    --group*: string@bundle-groups.value  # Check gems in specific Gemfile groups
    --groups  # Group outdated report by Gemfile group
    --local  # Compare against local gem cache instead of remote index
    --pre  # Check for newer prerelease versions
    --source*: string@bundle-sources.value | string  # Check against specific source
    --filter-strict(--strict)  # Only list versions allowed by Gemfile constraints
    --update-strict  # Do not allow updates past `--patch` / `--minor` / `--major`
    (
        --major  # Prefer updating to latest major version
        | --minor  # Prefer updating only to next minor version
        | --patch  # Prefer updating only to next patch version
    )?
    (
        --filter-major  # Only list major version updates
        | --filter-minor  # Only list minor version updates
        | --filter-patch  # Only list patch version updates
    )?
    --parseable(--porcelain)  # Minimal machine-readable output
    --only-explicit  # Only list direct Gemfile dependencies
    --cooldown: int  # Ignore versions published within the last N days
    ...gems: string@bundle-gems.value | string  # Specific bundled gems to check
]

# Open the source directory of a bundled gem in `$EDITOR` / `$BUNDLER_EDITOR`.
export extern "bundle open" [
    --path?: string  # Relative subpath inside the gem directory to open
    --exact-match  # Only match exact gem name
    gem: string@bundle-gems.value | string  # Bundled gem to open
]

# Create or update `Gemfile.lock` without installing gems.
export extern "bundle lock" [
    --update*: string@bundle-gems.value | string  # Re-resolve all gems (or specified gems)
    --local  # Resolve using local gem cache only
    --print  # Print resolved lockfile to stdout instead of writing file
    --gemfile: path  # Use the specified Gemfile
    --lockfile: path  # Write resolved lockfile to custom path
    --full-index  # Use single-file modern index of all gems
    --add-checksums  # Record SHA-256 gem checksums in lockfile
    --add-platform*: string@$bundle_platforms | string  # Add target platform to lockfile
    --remove-platform*: string@bundle-locked-platforms.value | string  # Remove platform from lockfile
    --normalize-platforms  # Normalize platform identifiers in lockfile
    --add-ruby-abi*: string  # Lock content-addressed gems for Ruby ABI (`X.Y`)
    --remove-ruby-abi*: string  # Remove locked content-addressed gems for Ruby ABI (`X.Y`)
    (
        --patch  # When updating, prefer next patch version
        | --minor  # When updating, prefer next minor version
        | --major  # When updating, prefer latest major version
    )?
    --pre  # When updating, consider prerelease versions
    --strict  # When updating, enforce `--patch` / `--minor` / `--major` ceiling
    --conservative  # When updating, keep shared transitive dependencies locked
    --bundler?: string  # Update `BUNDLED WITH` version in lockfile
    --cooldown: int  # Only consider gem versions published at least N days ago
]

# Print diagnostic information about the Bundler and Ruby environment.
export extern "bundle env" []

# Generate a new `Gemfile` in the current working directory.
export extern "bundle init" [
    --gemspec: string@bundle-gemspecs.value | path  # Populate Gemfile dependencies from `.gemspec`
    --gemfile: path  # Custom filename instead of `Gemfile`
]

# Scaffold a new RubyGem project directory.
@example "Create a new gem skeleton" "bundle gem <gem_name>"
export extern "bundle gem" [
    --[no-]exe(--bin -b)  # Generate an executable binary in `exe/`
    --[no-]coc  # Include a `CODE_OF_CONDUCT.md` file
    --edit(-e)?: string@command  # Open generated `.gemspec` in editor
    --ext: string@$bundle_ext_langs  # Generate native extension boilerplate (`c`, `rust`, `go`)
    --[no-]git  # Initialize a Git repository in the new gem directory
    --[no-]mit  # Include an MIT `LICENSE.txt` file
    --[no-]changelog  # Include a `CHANGELOG.md` file
    (
        --test(-t)?: string@$bundle_test_frameworks  # Generate test directory (`rspec`, `minitest`, `test-unit`)
        | --no-test  # Do not generate a test suite
    )?
    (
        --ci?: string@$bundle_ci_providers  # Generate CI config (`github`, `gitlab`, `circle`)
        | --no-ci  # Do not generate CI configuration
    )?
    (
        --linter?: string@$bundle_linters  # Configure linter (`rubocop`, `standard`)
        | --no-linter  # Do not configure a linter
    )?
    --github-username: string  # GitHub handle filled into generated README and gemspec
    --[no-]bundle  # Run `bundle install` automatically after scaffolding
    name: string  # Name of the new gem to create
]

# Display platform compatibility requirements from `Gemfile` and `Gemfile.lock`.
export extern "bundle platform" [
    --ruby  # Display only Ruby version directive information
]

# Clean up unused gems from the Bundler installation directory.
export extern "bundle clean" [
    --dry-run  # Only print gems that would be removed
    --force  # Clean unused system gems even without an isolated bundle path
]

# Legacy alias for `bundle clean`.
export extern "bundle cleanup" [
    --dry-run  # Only print gems that would be removed
    --force  # Clean unused system gems even without an isolated bundle path
]

# Check the bundle and shared C libraries for common problems.
export extern "bundle doctor" [
    --gemfile: path  # Use the specified Gemfile
    --quiet  # Only output warnings and errors
    --ssl  # Run SSL/TLS connectivity diagnostics
]

# Scan installed gems in the bundle for missing OS libraries or broken files.
export extern "bundle doctor diagnose" [
    --gemfile: path  # Use the specified Gemfile
    --quiet  # Only output warnings and errors
    --ssl  # Also run SSL/TLS connectivity diagnostics
]

# Diagnose SSL certificate and TLS handshake problems against a gem host.
export extern "bundle doctor ssl" [
    --host: string  # Gem host domain to test (default `rubygems.org`)
    --tls-version: string@["1.1" "1.2" "1.3"]  # TLS protocol version to test
    --verify-mode: string@[peer none]  # OpenSSL certificate verification mode
]

# Remove one or more gems from `Gemfile`.
export extern "bundle remove" [
    --install  # Run `bundle install` after removal (legacy)
    (...gems: string@bundle-direct-gems.value | string)+  # Direct Gemfile dependencies to remove
]

# Restore bundled gems to pristine condition from cached `.gem` files or git.
export extern "bundle pristine" [
    ...gems: string@bundle-gems.value | string  # Bundled gems to restore (all if omitted)
]

# List funding links for gems in the bundle seeking sponsorship.
export extern "bundle fund" [
    --group(-g)*: string@bundle-groups.value  # Restrict funding check to specific groups
]

# Print Bundler version and build metadata.
export extern "bundle version" []

# Display detailed documentation for a Bundler command or manual page.
export extern "bundle help" [
    command?: string@$bundle_help_topics | string  # Bundler subcommand or manual topic
]

# Manage Bundler plugins.
export extern "bundle plugin" []

# Install one or more Bundler plugins from RubyGems, Git, or a local path.
export extern "bundle plugin install" [
    --source: string  # RubyGems server URL to fetch plugin from
    --version: string  # Version constraint of plugin to install
    --git: string  # Git repository URL to install plugin from
    --branch: string  # Git branch to checkout
    --ref: string  # Git commit SHA or tag to checkout
    --path: directory  # Local filesystem path to plugin gem
    (...plugins: string)+  # Plugin gem names to install
]

# Uninstall Bundler plugins.
export extern "bundle plugin uninstall" [
    --all  # Uninstall all installed Bundler plugins
    ...plugins: string  # Installed plugin names to remove
]

# List installed Bundler plugins and their registered commands.
export extern "bundle plugin list" []

# Show help for a `bundle plugin` subcommand.
export extern "bundle plugin help" [
    subcommand?: string@[install uninstall list]  # Plugin subcommand
]

# Print instructions and environment diagnostics for reporting a Bundler issue.
export extern "bundle issue" []

# Start an interactive REPL (`irb` / `pry`) with the bundle preloaded.
export extern "bundle console" [
    group?: string@bundle-groups.value  # Optional Gemfile group to preload
]

# Print the software license of every gem in the current bundle.
export extern "bundle licenses" []

# Generate a dependency graph (moved to `bundler-graph` plugin).
export extern "bundle viz" [
    --file(-f): path  # Output filename for generated graph
    --version(-v)  # Show gem version numbers on graph nodes
    --requirements(-r)  # Show dependency version constraints on edges
    --format(-F): string@$bundle_viz_formats | string  # Graph output format
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
