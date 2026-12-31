# Completions for `cpan` (CPAN.pm / `App::Cpan` CLI), derived from `andk/cpanpm`
# `scripts/cpan` and `lib/App/Cpan.pm`.
#
# Covers all 31 `Getopt::Std` switches and value options (`-a`, `-A`, `-c`, `-C`,
# `-D`, `-f`, `-F`, `-g`, `-G`, `-h`, `-i`, `-I`, `-j`, `-J`, `-l`, `-L`, `-m`,
# `-M`, `-n`, `-o`, `-O`, `-p`, `-P`, `-r`, `-s`, `-t`, `-T`, `-u`, `-v`, `-V`,
# `-w`, `-x`, `-X`), short-flag clustering (`-fi`, `-Ti`), `$CPAN::Config` `key=val`
# overrides on `-o`, and pure-Nushell module discovery from `cpanfile`,
# `cpanfile.snapshot`, `META.json`, and `lib/**/*.pm`.

const cpan_config_keys = [
    [value description];
    [auto_commit "Always commit changes to config variables to disk"]
    [build_cache "Size of build cache in megabytes"]
    [build_dir "Directory where distributions are unpacked and built"]
    [build_requires_install_policy "Install build_requires modules (yes, no, ask/yes)"]
    [connect_to_internet_ok "Allow connecting to remote CPAN mirrors without prompting"]
    [cpan_home "Base directory for CPAN.pm metadata and build cache"]
    [ftp_passive "Use passive FTP transfers"]
    [halt_on_failure "Stop processing remaining targets after first failure"]
    [http_proxy "HTTP proxy URL for mirror downloads"]
    [index_expire "Days before cached CPAN index files are refreshed"]
    [inhibit_startup_message "Suppress interactive CPAN shell startup banner"]
    [install_help "Preferred installation target (`site`, `local::lib`, `manual`)"]
    [keep_source_where "Directory where downloaded source tarballs are cached"]
    [load_module_verbosity "Verbosity level when CPAN.pm loads helper modules"]
    [make_arg "Extra arguments passed to `make`"]
    [make_install_arg "Extra arguments passed to `make install`"]
    [make_install_make_command "Command used for `make install` (e.g. `sudo make`)"]
    [makepl_arg "Extra arguments passed to `perl Makefile.PL`"]
    [mbuild_arg "Extra arguments passed to `./Build`"]
    [mbuild_install_arg "Extra arguments passed to `./Build install`"]
    [mbuild_install_build_command "Command used for `./Build install`"]
    [mbuildpl_arg "Extra arguments passed to `perl Build.PL`"]
    [no_proxy "Comma-separated domains excluded from HTTP proxy"]
    [prefer_external_tar "Prefer external `tar` command over `Archive::Tar`"]
    [prefer_installer "Preferred installer when both exist (`MB` or `EUMM`)"]
    [prefs_dir "Directory containing distroprefs YAML/Storable files"]
    [prerequisites_policy "How to handle prerequisites (`follow`, `ask`, `ignore`)"]
    [pushy_https "Prefer HTTPS mirrors via HTTP::Tiny / LWP"]
    [recommends_policy "Install recommended dependencies (`1` or `0`)"]
    [scan_cache "When to scan build cache (`atstart`, `atexit`, `never`)"]
    [shell "Default subshell launched by `look` command"]
    [show_upload_date "Display CPAN upload date in `d` / `m` details"]
    [suggests_policy "Install suggested dependencies (`1` or `0`)"]
    [tar_verbosity "Verbosity flag for `tar` extraction"]
    [test_report "Send test reports via CPAN::Reporter (`1` or `0`)"]
    [trust_test_report_history "Skip re-testing distributions that already passed"]
    [urllist "Space-separated CPAN mirror URLs"]
    [use_prompt_default "Accept default answers in ExtUtils::MakeMaker prompts"]
    [use_sqlite "Cache CPAN indexes in SQLite via CPAN::SQLite"]
    [version_timeout "Seconds before unresponsive module version checks time out"]
    [yaml_module "YAML serializer module (`YAML::XS`, `YAML::Syck`, `YAML`)"]
]

const cpan_common_modules = [
    [value description];
    ["." "Install distribution in current working directory"]
    [CPAN "Query, download and build perl modules from CPAN sites"]
    ["App::cpanminus" "Zero-configuration CPAN client (`cpanm`)"]
    [Carton "Perl module dependency manager (`cpanfile.snapshot`)"]
    ["local::lib" "Create and use a local directory for Perl modules"]
    ["CPAN::Reporter" "Send test results to CPAN Testers"]
    ["YAML::XS" "Perl YAML Serialization using XS and libyaml"]
    ["Cpanel::JSON::XS" "Fast and correct JSON serializer and deserializer"]
    ["LWP::Protocol::https" "HTTPS support for LWP::UserAgent"]
    ["Module::Build" "Build and install Perl modules"]
    ["ExtUtils::MakeMaker" "Create a module Makefile"]
    [Mojolicious "Real-time web framework"]
    [Plack "PSGI toolkit and superglue for Perl web frameworks"]
    [DBI "Database independent interface for Perl"]
    ["DBIx::Class" "Extensible and flexible object <-> relational mapper"]
    [Moose "Postmodern object system for Perl 5"]
    [Moo "Minimalist Object Orientation (with Moose compatibility)"]
    ["Path::Tiny" "Fast small file path utility"]
    ["Try::Tiny" "Minimal try/catch with proper preservation of $@"]
    ["Test::More" "Standard framework for writing test scripts"]
    ["Test2::V0" "Modern Test2 testing bundle"]
    ["Devel::NYTProf" "Statement and subroutine Perl profiler"]
]

# Walk upward from `$env.PWD` for `file`.
def cpan-find-up [file: string]: nothing -> any {
    mut dir = ($env.PWD | path expand)
    loop {
        let candidate = ($dir | path join $file)
        if ($candidate | path exists) {
            return $candidate
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return null
        }
        $dir = $parent
    }
}

# Discover Perl modules from `cpanfile`, `cpanfile.snapshot`, `META.json`, `lib/**/*.pm`,
# and well-known CPAN distributions.
def cpan-modules []: nothing -> table<value: string, description: string> {
    mut rows = []

    let cf = (cpan-find-up "cpanfile")
    if $cf != null {
        let declared = (
            try {
                open --raw $cf
                | lines
                | parse --regex '^\s*(?:requires|recommends|suggests|test_requires|build_requires|configure_requires)\s+[''"](?<mod>[A-Za-z0-9_:]+)[''"]'
                | where $it.mod != "perl"
                | each {|r| {value: $r.mod, description: "cpanfile dependency"} }
            } catch { [] }
        )
        $rows = ($rows | append $declared)
    }

    let meta = (cpan-find-up "META.json")
    if $meta != null {
        let meta_mods = (
            try {
                let prereqs = (open $meta | get -o prereqs | default {})
                $prereqs
                | values
                | each {|phase| $phase | values | each {|tbl| $tbl | columns } }
                | flatten
                | flatten
                | where $it != "perl"
                | uniq
                | each {|m| {value: $m, description: "META.json prerequisite"} }
            } catch { [] }
        )
        $rows = ($rows | append $meta_mods)
    }

    let snap = (cpan-find-up "cpanfile.snapshot")
    if $snap != null {
        let locked = (
            try {
                open --raw $snap
                | lines
                | parse --regex '^\s{6}(?<mod>[A-Za-z0-9_:]+)\s+(?<ver>\S+)\s*$'
                | where $it.mod != "perl"
                | each {|r| {value: $r.mod, description: $"snapshot (($r.ver))"} }
            } catch { [] }
        )
        $rows = ($rows | append $locked)
    }

    if ("lib" | path exists) {
        let local_pms = (
            try {
                glob lib/**/*.pm --no-dir
                | each {|p|
                    let rel = ($p | path relative-to ("lib" | path expand))
                    let mod = ($rel | str replace --regex '\.pm$' '' | str replace --all '/' '::' | str replace --all '\' '::')
                    {value: $mod, description: "Local lib/ module"}
                }
            } catch { [] }
        )
        $rows = ($rows | append $local_pms)
    }

    $rows | append $cpan_common_modules | uniq-by value
}

type cpan-config-override = [
    key: oneof<string@$cpan_config_keys, string> "=" val: text
]

# Interact with CPAN from the command line or launch the interactive `CPAN.pm` shell.
@example "Install a module (`-i` is optional)" "cpan <-i> <module_name>"
@example "Force install a module (`-i` is not optional)" "cpan -fi <module_name>"
@example "Upgrade all installed modules" "cpan -u"
@example "Recompile modules" "cpan -r"
@example "Install one or more modules" "cpan <Some::Module> [Another::Module]"
@example "Force install a module" "cpan -fi <Some::Module>"
@example "Install a module in local::lib" "cpan -I <Some::Module>"
@example "Install a module while skipping all tests" "cpan -T <Some::Module>"
@example "See a module changes, without installing it" "cpan -C <Some::Module>"
@example "See a module's details, without installing it" "cpan -D <Some::Module>"
@example "List close matches to a module's name" "cpan -x <Some::Mdule>"
@example "Download a distro, without installing it" "cpan -g <Some::Module>"
@example "List all installed modules with their versions" "cpan -l <Some::Module>"
@example "Create a CPAN Autobundle" "cpan -a"
@example "Install the module in the current distro directory" "cpan ."
@example "Start the CPAN shell" "cpan -s"
export extern cpan [
    -a  # Create a CPAN.pm autobundle (`CPAN::Shell->autobundle`)
    -A*  # Show the primary PAUSE maintainers for the specified modules
    -c  # Run `make clean` in the specified modules' build directories
    -C*  # Show the `Changes` files for the specified modules
    -D*  # Show module details (local version, CPAN version, and author)
    -f  # Force the specified action even when tests or prerequisites fail
    -F  # Turn off CPAN.pm lockfile checks
    -g  # Download the latest distribution tarball to the current directory
    -G  # Download latest distribution and initialize a Git repository (unimplemented)
    -h  # Print help message and exit
    -i*  # Install the specified modules (default when modules are given)
    -I  # Activate `local::lib` for installing into user-local library directory
    -j: path  # Load custom Perl `CPAN/Config.pm` configuration file
    -J  # Dump active `$CPAN::Config` hash in `CPAN/Config.pm` format
    -l  # List all locally installed modules with their versions
    -L  # List CPAN distributions uploaded by the specified PAUSE author IDs
    -m  # Build (`make`) the specified modules without testing or installing
    -M: list<string>  # Comma-separated list of CPAN mirror URLs for this run
    -n  # Perform a dry run without installing (unimplemented)
    -o*: list<cpan-config-override>  # Override `$CPAN::Config` `key=value` entries for this session
    -O  # List locally installed modules that are out of date compared to CPAN
    -p  # Ping configured mirrors and print a latency report
    -P  # Automatically discover and select best mirrors for this session
    -r  # Recompile dynamically loaded XS modules (`CPAN::Shell->recompile`)
    -s  # Drop into the interactive CPAN.pm shell
    -t*  # Run `make test` on the specified modules without installing
    -T  # Do not test modules before installing them
    -u  # Upgrade all out-of-date installed modules
    -v  # Print `cpan` script version and `CPAN.pm` version, then exit
    -V  # Print detailed environment and configuration summary for `cpan`
    -w  # Enable CPAN configuration and directory-permission warnings
    -x  # Suggest close Levenshtein namespace matches for mistyped module names
    -X  # Dump all known CPAN namespaces to standard output
    ...targets: string@cpan-modules.value | path  # Modules (`Foo::Bar`), `AUTHOR/Dist.tar.gz`, PAUSE IDs, or `.`
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
