# Completions for `carton` (Perl module dependency manager), derived from
# `perl-carton/carton` `lib/Carton/CLI.pm`.
#
# Covers all `Carton::CLI` subcommands (`install`, `update`, `exec`, `run`, `show`,
# `list`, `tree`, `check`, `bundle`, `fatpack`, `version`, `help`), delegates
# `carton exec` and `carton run` via `@command` (with or without `--`), and provides
# live pure-Nushell completions from `cpanfile` and `cpanfile.snapshot`.

const carton_phases = [
    [value description];
    [develop "Development-only dependencies (`on 'develop'`)"]
    [test "Test-suite dependencies (`on 'test'`)"]
    [build "Build-time dependencies (`on 'build'`)"]
    [configure "Configure-time dependencies (`on 'configure'`)"]
    [runtime "Runtime dependencies"]
]

const carton_help_topics = [
    [value description];
    [install "Install the dependencies specified in cpanfile"]
    [update "Update dependencies to the latest version allowed by cpanfile"]
    [exec "Run a command in the local carton library environment"]
    [run "Run a command via system() in the carton environment"]
    [show "Show distribution version locked for a module in cpanfile.snapshot"]
    [list "List all distributions tracked in cpanfile.snapshot"]
    [tree "Display all dependencies as a hierarchical tree"]
    [check "Check if cpanfile requirements match cpanfile.snapshot"]
    [bundle "Bundle cached tarballs from local into vendor/cache"]
    [fatpack "Generate a self-contained fatpacked carton executable in vendor/bin"]
    [version "Print Carton version"]
    [faq "Frequently asked questions (`Carton::Doc::Faq`)"]
    [upgrading "Guide for upgrading Carton (`Carton::Doc::Upgrading`)"]
]

# Walk upward from `$env.PWD` (respecting `$PERL_CARTON_CPANFILE` for `cpanfile`).
def carton-find-up [file: string]: nothing -> any {
    if $file == "cpanfile" and ($env.PERL_CARTON_CPANFILE? | default "") != "" {
        if ($env.PERL_CARTON_CPANFILE | path exists) {
            return ($env.PERL_CARTON_CPANFILE | path expand)
        }
    }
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

# Modules explicitly required in `cpanfile` (for `carton update`).
def carton-cpanfile-modules []: nothing -> table<value: string, description: string> {
    let cf = (carton-find-up "cpanfile")
    if $cf == null { return [] }
    try {
        open --raw $cf
        | lines
        | parse --regex '^\s*(?:requires|recommends|suggests|test_requires|build_requires|author_requires|configure_requires)\s+[''"](?<mod>[A-Za-z0-9_:]+)[''"](?:\s*,\s*[''"](?<ver>[^''"]+)[''"])?'
        | where $it.mod != "perl"
        | each {|r|
            let d = if ($r.ver? | default "") != "" { $"cpanfile (($r.ver))" } else { "cpanfile dependency" }
            {value: $r.mod, description: $d}
        }
        | uniq-by value
    } catch { [] }
}

# Modules locked inside `cpanfile.snapshot` (falling back to `cpanfile` modules).
def carton-snapshot-modules []: nothing -> table<value: string, description: string> {
    mut rows = []
    let cf = (carton-find-up "cpanfile")
    let snap = if $cf != null and ($"($cf).snapshot" | path exists) {
        $"($cf).snapshot"
    } else {
        carton-find-up "cpanfile.snapshot"
    }

    if $snap != null {
        let locked = (
            try {
                open --raw $snap
                | lines
                | parse --regex '^\s{6}(?<mod>[A-Za-z0-9_:]+)\s+(?<ver>\S+)\s*$'
                | where $it.mod != "perl"
                | each {|r| {value: $r.mod, description: $"locked (($r.ver))"} }
            } catch { [] }
        )
        $rows = ($rows | append $locked)
    }

    $rows | append (carton-cpanfile-modules) | uniq-by value
}

# Manage Perl application dependencies with `cpanfile` and `cpanfile.snapshot`.
@global [--verbose --help]
export extern carton [
    --[no-]verbose(--noverbose)  # Enable or disable verbose diagnostic output
    --version(-v)  # Print Carton version and exit
    --help(-h)  # Display Carton usage help
]

# Install dependencies from `cpanfile` and `cpanfile.snapshot` into `local/`.
export extern "carton install" [
    --path(-p): directory  # Installation path for local library (default `local`)
    --cpanfile: path  # Alternative path to `cpanfile`
    --without*: list<string@$carton_phases>  # Comma-separated dependency phases to skip
    --[no-]deployment(--nodeployment)  # Require exact `cpanfile.snapshot` versions without cascading
    --[no-]cached(--nocached)  # Install distributions from `vendor/cache` instead of remote mirrors
]

# Update dependencies to the newest versions permitted by `cpanfile`.
export extern "carton update" [
    ...modules: string@carton-cpanfile-modules.value | string  # Direct `cpanfile` modules to update (all if omitted)
]

# Execute a command in the isolated Carton `PERL5LIB` and `PATH` environment.
export extern "carton exec" [
    -I*: directory  # Prepend library path (deprecated; prefer `carton exec -- perl -Ilib`)
    ...command: string@command  # Command and arguments to execute (after optional `--`)
]

# Run a command via `system()` in the isolated Carton `PERL5LIB` and `PATH` environment.
export extern "carton run" [
    -I*: directory  # Prepend library path
    ...command: string@command  # Command and arguments to run (after optional `--`)
]

# Show the locked distribution name in `cpanfile.snapshot` for one or more modules.
export extern "carton show" [
    (...modules: string@carton-snapshot-modules.value | string)+  # Locked module names to inspect
]

# List all distributions recorded in `cpanfile.snapshot`.
export extern "carton list" [
    --distfile  # Print `AUTHOR/Dist-Version.tar.gz` paths instead of distribution names
]

# Print all resolved dependencies from `cpanfile` and `cpanfile.snapshot` as a tree.
export extern "carton tree" []

# Verify that `cpanfile` requirements are satisfied by `cpanfile.snapshot` and `local/`.
export extern "carton check" [
    --cpanfile: path  # Alternative path to `cpanfile`
]

# Copy cached distribution tarballs from `local/` into `vendor/cache`.
export extern "carton bundle" []

# Build a self-contained fatpacked `carton` executable inside `vendor/bin`.
export extern "carton fatpack" []

# Print the Carton version string.
export extern "carton version" []

# Display `perldoc` documentation for Carton or one of its subcommands.
export extern "carton help" [
    topic?: string@$carton_help_topics | string  # Carton command or manual topic
]
