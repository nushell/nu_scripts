# Completions for `cpanm` (App::cpanminus), derived from `miyagawa/cpanminus`
# `App-cpanminus/lib/App/cpanminus/script.pm` and `Menlo-Legacy/lib/Menlo/CLI/Compat.pm`.
#
# Covers every `Getopt::Long` option in `parse_options`, `install_type_handlers`, and
# `build_args_handlers` (including both `--no-*` and `Getopt::Long`'s `--no*` negations),
# live pure-Nushell `cpanfile` / `cpanfile.snapshot` module and `feature` providers, and
# `Module[@version|~range]` target syntax alongside local paths and tarballs.

const cpanm_formats = [
    [value description];
    [tree "Hierarchical ASCII dependency tree (default)"]
    [dists "Author/Distribution tarball paths"]
    [dist "Alias for dists"]
    [json "JSON dependency graph"]
    [yaml "YAML dependency graph"]
]

const cpanm_popular_modules = [
    [value description];
    ["." "Current distribution directory (e.g. `cpanm --installdeps .`)"]
    ["App::cpanminus" "Get, unpack, build and install modules from CPAN"]
    [Carton "Perl module dependency manager (aka Bundler for Perl)"]
    ["Module::CPANfile" "Parse cpanfile dependency specifications"]
    ["local::lib" "Create and use a local lib/ for Perl modules"]
    [Mojolicious "Real-time web framework"]
    [Plack "Perl Superglue for Web frameworks and Web Servers (PSGI)"]
    [Dancer2 "Lightweight yet powerful web application framework"]
    [Catalyst "The Elegant MVC Web Application Framework"]
    [DBI "Database independent interface for Perl"]
    ["DBIx::Class" "Extensible and flexible object <-> relational mapper"]
    ["DBD::Pg" "PostgreSQL database driver for the DBI module"]
    ["DBD::SQLite" "Self-contained RDBMS in a Perl DBI driver"]
    [Moose "Postmodern object system for Perl 5"]
    [Moo "Minimalist Object Orientation (with Moose compatibility)"]
    ["Type::Tiny" "Tiny, yet Moo(se)-compatible type constraint"]
    ["Try::Tiny" "Minimal try/catch with proper preservation of $@"]
    ["Path::Tiny" "File path utility"]
    ["Cpanel::JSON::XS" "cPanel fork of JSON::XS, fast and correct serializing"]
    ["LWP::UserAgent" "Web user agent class"]
    ["LWP::Protocol::https" "Provide https support for LWP::UserAgent"]
    ["Test::More" "Standard framework for writing test scripts"]
    ["Test2::V0" "Rich set of tools built upon the Test2 framework"]
    ["Perl::Critic" "Critique Perl source code for best-practices"]
    ["Perl::Tidy" "Indent and reformat Perl scripts"]
    ["Devel::NYTProf" "Powerful fast feature-rich Perl source code profiler"]
]

# Walk upward from `$env.PWD` to locate `file`.
def cpanm-find-up [file: string]: nothing -> any {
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

# Resolve active `cpanfile` from `--cpanfile` or nearest parent directory.
def cpanm-resolve-cpanfile [cpanfile?: path]: nothing -> any {
    if $cpanfile != null and ($cpanfile | path exists) {
        return ($cpanfile | path expand)
    }
    cpanm-find-up "cpanfile"
}

# Optional `feature 'name', 'desc' => sub { ... }` entries declared in `cpanfile`.
def cpanm-features [--cpanfile: path]: nothing -> table<value: string, description: string> {
    let cf = (cpanm-resolve-cpanfile $cpanfile)
    if $cf == null { return [] }
    try {
        open --raw $cf
        | lines
        | parse --regex '^\s*feature\s+[''"](?<name>[^''"]+)[''"](?:\s*,\s*[''"](?<desc>[^''"]+)[''"])?'
        | each {|r|
            let d = if ($r.desc? | default "") != "" { $r.desc } else { "cpanfile feature" }
            {value: $r.name, description: $d}
        }
        | uniq-by value
    } catch { [] }
}

# Modules discovered from `cpanfile`, `cpanfile.snapshot`, and common CPAN distributions.
def cpanm-modules [--cpanfile: path]: nothing -> table<value: string, description: string> {
    mut rows = []
    let cf = (cpanm-resolve-cpanfile $cpanfile)
    if $cf != null {
        let declared = (
            try {
                open --raw $cf
                | lines
                | parse --regex '^\s*(?:requires|recommends|suggests|conflicts|test_requires|build_requires|author_requires|configure_requires)\s+[''"](?<mod>[A-Za-z0-9_:]+)[''"](?:\s*,\s*[''"](?<ver>[^''"]+)[''"])?'
                | each {|r|
                    let d = if ($r.ver? | default "") != "" { $"cpanfile (($r.ver))" } else { "cpanfile dependency" }
                    {value: $r.mod, description: $d}
                }
            } catch { [] }
        )
        $rows = ($rows | append $declared)
    }

    let snap = (cpanm-find-up "cpanfile.snapshot")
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

    $rows | append $cpanm_popular_modules | uniq-by value
}

# Fetch, unpack, build, test, and install Perl modules from CPAN.
@example "Install Some::Module" "cpanm <Some::Module>"
@example "Install from CPAN distribution path, like AUTHOR/Some-Module-1.00.tar.gz" "cpanm <cpan-repo-path>"
@example "Install from URL" "cpanm <URL-to-distro-file>"
@example "Install from a local file" "cpanm <path-to-distro-file>"
@example "Configure interactively" "cpanm --interactive <Some::Module>"
@example "Install from local directory" "cpanm ."
@example "Install Some::Module and all non-core deps into extlib" "cpanm -L extlib <Some::Module>"
@example "Use the fast-syncing mirror" "cpanm --mirror <mirror-url> <Some::Module>"
@example "Use only the HTTPS mirror" "cpanm --from https://some.mirror.host/ <Some::Module>"
export extern cpanm [
    --force(-f)  # Force install even if tests fail or module is up-to-date
    --[no-]notest(-n --nonotest)  # Skip running distribution test suites
    --test-only  # Run configure, build, and test phases without installing
    --[no-]sudo(-S --nosudo)  # Run `sudo` during installation into system directories
    --verbose(-v)  # Turn on verbose build and download output
    --[no-]verify(--noverify)  # Verify distribution CHECKSUMS and Module::Signature
    --[no-]quiet(-q --noquiet)  # Suppress progress output except errors
    --help(-h)  # Display cpanm usage help and exit
    --version(-V)  # Display cpanm version and exit
    --perl: path  # Path to Perl executable (deprecated; prefer `perl -S cpanm`)
    --local-lib(-l): directory  # Specify `local::lib` install base for modules
    --local-lib-contained(-L): directory  # Self-contained `local::lib` base for all non-core deps
    --[no-]self-contained(--noself-contained)  # Install all non-core dependencies even if installed globally
    --[no-]exclude-vendor(--noexclude-vendor)  # Exclude vendor directories under `--self-contained`
    --mirror*: string  # Base URL or path for CPAN mirror (repeatable)
    --[no-]mirror-only(--nomirror-only)  # Query only the mirror's `02packages.details.txt.gz` index
    --mirror-index: path  # Path to a local `02packages.details.txt` package index
    --from(-M): string  # Install exclusively from this mirror URL (implies `--mirror-only`)
    --cpanmetadb: string  # Custom CPAN MetaDB endpoint URL
    --[no-]cascade-search(--nocascade-search)  # Fall through subsequent mirrors when a module is missing
    --[no-]prompt(--noprompt)  # Prompt interactively when configure, build, or test fails
    --installdeps  # Install only dependencies of target directory, archive, or cpanfile
    --[no-]skip-installed(--noskip-installed)  # Skip distributions already satisfying the requirement
    --[no-]skip-satisfied(--noskip-satisfied)  # Skip dependencies already satisfied in `@INC`
    --reinstall  # Reinstall distributions even if the latest version is already installed
    --[no-]interactive(--nointeractive)  # Enable interactive Makefile.PL / Build.PL prompts
    --install(-i)  # Install the specified modules (default mode)
    --info  # Print `AUTHOR/Dist-Version.tar.gz` identifier from CPAN
    --look  # Download and unpack distribution, then open a subshell in its directory
    --uninstall(-U)  # Uninstall specified modules from `@INC` / `local-lib`
    --self-upgrade  # Upgrade `App::cpanminus` itself
    --[no-]uninst-shadows(--nouninst-shadows)  # Remove shadowed module files from older `@INC` paths
    --[no-]lwp(--nolwp)  # Allow or forbid using `LWP::UserAgent` for HTTP downloads
    --[no-]wget(--nowget)  # Allow or forbid using `wget` for HTTP downloads
    --[no-]curl(--nocurl)  # Allow or forbid using `curl` for HTTP downloads
    --auto-cleanup: int  # Days before old `~/.cpanm/work` build directories expire
    --[no-]man-pages(--noman-pages)  # Generate or skip `man1`/`man3` pages
    --scandeps  # Scan and print dependency tree (deprecated)
    --showdeps  # Print direct dependencies of target module or directory
    --format: string@$cpanm_formats  # Output format for `--scandeps`
    --save-dists: directory  # Copy downloaded tarballs into a local DarkPAN mirror directory
    --[no-]skip-configure(--noskip-configure)  # Skip configure phase when static metadata suffices
    --[no-]static-install(--nostatic-install)  # Use static install fast-path when supported
    --[no-]dev(--nodev)  # Allow installing developer/trial CPAN releases
    --[no-]metacpan(--nometacpan)  # Use MetaCPAN API for version queries
    --[no-]report-perl-version(--noreport-perl-version)  # Report Perl version in MetaDB User-Agent
    --configure-timeout: int  # Timeout in seconds for configure step (default 60)
    --build-timeout: int  # Timeout in seconds for build step (default 3600)
    --test-timeout: int  # Timeout in seconds for test step (default 1800)
    (
        --with-develop  # Include `develop` phase dependencies
        | --without-develop  # Exclude `develop` phase dependencies
    )?
    (
        --with-configure  # Include `configure` phase dependencies
        | --without-configure  # Exclude `configure` phase dependencies
    )?
    (
        --with-recommends  # Install `recommends` dependencies
        | --without-recommends  # Skip `recommends` dependencies
    )?
    (
        --with-suggests  # Install `suggests` dependencies
        | --without-suggests  # Skip `suggests` dependencies
    )?
    --with-feature*: string@cpanm-features.value | string  # Enable optional `cpanfile` feature
    --without-feature*: string@cpanm-features.value | string  # Disable optional `cpanfile` feature
    --with-all-features  # Enable all optional `cpanfile` features
    --[no-]pureperl(--pp --nopureperl)  # Prefer pure-Perl builds over XS extensions
    --cpanfile: path  # Read dependencies from custom `cpanfile` path
    --configure-args: string  # Extra arguments passed to `Makefile.PL` or `Build.PL`
    --build-args: string  # Extra arguments passed to `make` or `./Build`
    --test-args: string  # Extra arguments passed to `make test` or `./Build test`
    --install-args: string  # Extra arguments passed to `make install` or `./Build install`
    ...targets: [
        module: string@cpanm-modules.value (("@" | "~") version: text)?
    ] | path  # Module names (`Foo`, `Foo@1.2`, `Foo~">= 1.0"`), tarballs, git URLs, or `.`
]
