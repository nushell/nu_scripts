# Completions for `rbenv` and `ruby-build` (`rbenv install` / `rbenv uninstall`), derived
# from `rbenv/rbenv` `libexec/rbenv*` and `rbenv/ruby-build` `bin/rbenv-*`.
#
# Covers all 24 `rbenv` subcommands, delegates `rbenv exec` via `@command`, and uses
# pure-Nushell filesystem providers for `$RBENV_ROOT/versions` (`~/.rbenv/versions`),
# `.ruby-version`, `$RBENV_ROOT/shims`, and `ruby-build` definition directories.

const rbenv_subcommands = [
    [value description];
    [commands "List all available rbenv commands"]
    [completions "List completions for an rbenv command"]
    [exec "Run an executable with the selected Ruby version"]
    [global "Set or show the global Ruby version"]
    [help "Display help for an rbenv command"]
    [hooks "List hook scripts for a given rbenv command"]
    [init "Configure the shell environment for rbenv"]
    [install "Install a Ruby version using ruby-build"]
    [local "Set or show the local application-specific Ruby version"]
    [prefix "Display the directory where a Ruby version is installed"]
    [rehash "Regenerate rbenv shims"]
    [root "Display the root directory where versions and shims are kept"]
    [shell "Set or show the shell-specific Ruby version"]
    [shims "List existing rbenv shims"]
    [uninstall "Uninstall a specific Ruby version"]
    [version "Show the current Ruby version and its origin"]
    [version-file "Detect the file that sets the current rbenv version"]
    [version-file-read "Read the Ruby version string from a version file"]
    [version-file-write "Write a Ruby version string to a version file"]
    [version-name "Show the current Ruby version name"]
    [version-origin "Explain how the current Ruby version is set"]
    [versions "List all Ruby versions known to rbenv"]
    [whence "List all Ruby versions that contain the given executable"]
    [which "Display the full path to an executable"]
]

const rbenv_hook_events = [
    [value description];
    [exec "Hooks sourced before running `rbenv exec`"]
    [rehash "Hooks sourced while regenerating shims"]
    [uninstall "Hooks sourced around `rbenv uninstall`"]
    [version-name "Hooks sourced when resolving the active Ruby version"]
    [version-origin "Hooks sourced when reporting version origin"]
    [which "Hooks sourced when resolving an executable path"]
]

const rbenv_init_args = [
    [value description];
    ["-" "Print shell initialization script to stdout"]
    [bash "Configure Bash initialization"]
    [zsh "Configure Zsh initialization"]
    [fish "Configure Fish initialization"]
    [ksh "Configure KornShell initialization"]
]

const rbenv_fallback_definitions = [
    [value description];
    ["3.4.2" "MRI Ruby 3.4"]
    ["3.4.1" "MRI Ruby 3.4"]
    ["3.4.0" "MRI Ruby 3.4"]
    ["3.3.7" "MRI Ruby 3.3"]
    ["3.3.6" "MRI Ruby 3.3"]
    ["3.2.7" "MRI Ruby 3.2"]
    ["4.0.0" "MRI Ruby 4.0"]
    ["jruby-9.4.9.0" "JRuby on JVM"]
    ["truffleruby-24.1.1" "GraalVM TruffleRuby"]
    ["mruby-3.3.0" "Lightweight embeddable mruby"]
    ["picoruby-3.0.0" "Microcontroller PicoRuby"]
]

const rbenv_fallback_shims = [
    ruby
    irb
    gem
    bundle
    bundler
    rake
    rdoc
    ri
    erb
    racc
    rdbg
    rbs
    typeprof
    syntax_suggest
]

# Resolve active `$RBENV_ROOT` (`~/.rbenv` by default).
def rbenv-root-dir []: nothing -> string {
    if ($env.RBENV_ROOT? | default "") != "" {
        $env.RBENV_ROOT | path expand
    } else if ($env.HOME? | default "") != "" {
        $env.HOME | path join ".rbenv"
    } else {
        ".rbenv"
    }
}

# Walk upward from `$env.PWD` for a `.ruby-version` file.
def rbenv-find-ruby-version []: nothing -> any {
    mut dir = ($env.PWD | path expand)
    loop {
        let candidate = ($dir | path join ".ruby-version")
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

# Installed Ruby versions inside `$RBENV_ROOT/versions` (without `system`).
def rbenv-removable-versions []: nothing -> table<value: string, description: string> {
    let root = (rbenv-root-dir)
    let vdir = ($root | path join "versions")
    mut rows = []
    if ($vdir | path exists) {
        let entries = (
            try {
                %ls -s $vdir
                | where type in [dir symlink]
                | get name
                | each {|n| {value: $n, description: $"installed in ($vdir)"} }
            } catch { [] }
        )
        $rows = ($rows | append $entries)
    }
    $rows | uniq-by value
}

# Installed Ruby versions plus `system` and any version referenced by `.ruby-version`
# or `$RBENV_ROOT/version`.
def rbenv-installed-versions []: nothing -> table<value: string, description: string> {
    mut rows = [{value: system, description: "Default system Ruby on PATH"}]
    $rows = ($rows | append (rbenv-removable-versions))

    let local_vf = (rbenv-find-ruby-version)
    if $local_vf != null {
        let v = (try { open --raw $local_vf | lines | where ($it | str trim) != "" | first | str trim } catch { "" })
        if $v != "" {
            $rows = ($rows | prepend {value: $v, description: "active in .ruby-version"})
        }
    }

    let global_vf = ((rbenv-root-dir) | path join "version")
    if ($global_vf | path exists) {
        let v = (try { open --raw $global_vf | lines | where ($it | str trim) != "" | first | str trim } catch { "" })
        if $v != "" {
            $rows = ($rows | append {value: $v, description: "configured global version"})
        }
    }

    $rows | uniq-by value
}

# Build definitions discovered from `ruby-build` share directories or curated defaults.
def rbenv-definitions []: nothing -> table<value: string, description: string> {
    let root = (rbenv-root-dir)
    mut def_dirs = [
        ($root | path join "plugins" "ruby-build" "share" "ruby-build")
        "/usr/local/share/ruby-build"
        "/opt/homebrew/share/ruby-build"
        "/usr/share/ruby-build"
    ]
    if ($env.RUBY_BUILD_DEFINITIONS? | default "") != "" {
        let extra = ($env.RUBY_BUILD_DEFINITIONS | split row ":" | where $it != "")
        $def_dirs = ($def_dirs | prepend $extra)
    }

    mut rows = []
    for dir in ($def_dirs | uniq) {
        if ($dir | path exists) {
            let defs = (
                try {
                    %ls -s $dir
                    | where type == file
                    | get name
                    | each {|n| {value: $n, description: "ruby-build definition"} }
                } catch { [] }
            )
            $rows = ($rows | append $defs)
        }
    }

    if ($rows | is-empty) {
        $rbenv_fallback_definitions
    } else {
        $rows | uniq-by value
    }
}

# Shimmed executables inside `$RBENV_ROOT/shims`.
def rbenv-shim-commands []: nothing -> table<value: string, description: string> {
    let shims_dir = ((rbenv-root-dir) | path join "shims")
    if ($shims_dir | path exists) {
        let found = (
            try {
                %ls -s $shims_dir
                | where not ($it.name | str starts-with ".")
                | get name
                | each {|n| {value: $n, description: "rbenv shim"} }
            } catch { [] }
        )
        if ($found | is-not-empty) {
            return ($found | uniq-by value)
        }
    }
    $rbenv_fallback_shims | each {|s| {value: $s, description: "Ruby executable"} }
}

# Manage multiple Ruby versions and per-project `.ruby-version` environments.
@global [--debug]
export extern rbenv [
    --debug  # Enable bash xtrace debugging (`RBENV_DEBUG=1`)
    --version(-v)  # Display rbenv version and exit
    --help(-h)  # Display rbenv usage help and exit
]

# List all available rbenv commands.
export extern "rbenv commands" [
    (
        --sh  # List only shell-integration commands (`rbenv-sh-*`)
        | --no-sh  # Exclude shell-integration commands
    )?
]

# List completion candidates for an rbenv subcommand.
export extern "rbenv completions" [
    command: string@$rbenv_subcommands  # rbenv subcommand to complete
    ...args: string  # Partial arguments passed to subcommand completer
]

# Run an executable with the selected Ruby version's `bin` prepended to `PATH`.
export extern "rbenv exec" [
    ...command: string@command  # Executable and arguments to run
]

# Set or show the global Ruby version (`$RBENV_ROOT/version`).
@example "Use a specific Ruby version across the whole system" "rbenv global <version>"
export extern "rbenv global" [
    version?: string@rbenv-installed-versions.value | string  # Installed Ruby version or `system`
]

# Display documentation or usage synopsis for an rbenv command.
export extern "rbenv help" [
    --usage  # Print brief command usage synopsis only
    command?: string@$rbenv_subcommands | string  # rbenv subcommand name
]

# List hook scripts installed for a given rbenv command.
export extern "rbenv hooks" [
    command: string@$rbenv_hook_events  # Hookable rbenv command name
]

# Configure the shell environment for rbenv.
export extern "rbenv init" [
    --no-rehash  # Skip automatic `rbenv rehash` on shell startup
    ...shells: string@$rbenv_init_args  # `-` to print eval script, and/or target shell names
]

# Install a Ruby version using the `ruby-build` plugin.
@example "Install a Ruby version" "rbenv install <version>"
@example "Display a list of the latest stable versions for each Ruby" "rbenv install --list"
export extern "rbenv install" [
    (
        --force(-f)  # Overwrite an existing installed Ruby version
        | --skip-existing(-s)  # Do not reinstall if the version is already present
    )?
    --list(-l)  # List latest stable releases for each Ruby implementation
    --list-all(-L)  # List all known ruby-build definitions, including older releases
    --keep(-k)  # Keep compiled source tree in `$RBENV_BUILD_ROOT` after installation
    --patch(-p)  # Apply a patch read from standard input before building
    --verbose(-v)  # Stream full build output to stdout and stderr
    --version  # Show `ruby-build` version
    --help(-h)  # Show `rbenv install` usage help
    definition?: string@rbenv-definitions.value | path  # Ruby version definition or custom file
    --
    ...configure_args: string  # Extra arguments forwarded to `./configure`
]

# Set or show the local application-specific Ruby version (`.ruby-version`).
@example "Use a specific Ruby version for an application/project directory" "rbenv local <version>"
export extern "rbenv local" [
    (
        --unset  # Remove `.ruby-version` from the current directory
        | version: string@rbenv-installed-versions.value | string  # Installed Ruby version or `system`
    )?
]

# Display the installation prefix directory for a Ruby version.
export extern "rbenv prefix" [
    version?: string@rbenv-installed-versions.value | string  # Installed Ruby version or `system`
]

# Regenerate rbenv shims for all installed Ruby executables.
export extern "rbenv rehash" []

# Display the root directory (`$RBENV_ROOT`) where versions and shims are stored.
export extern "rbenv root" []

# Set or show the shell-specific Ruby version (`$RBENV_VERSION`).
export extern "rbenv shell" [
    (
        --unset  # Unset `$RBENV_VERSION` in the current shell
        | version: string@["-"] | string@rbenv-installed-versions.value | string  # Ruby version, `system`, or `-` (previous)
    )?
]

# List existing rbenv shims.
export extern "rbenv shims" [
    --short  # Print shim basenames only instead of full paths
]

# Uninstall a specific Ruby version from `$RBENV_ROOT/versions`.
@example "Uninstall a Ruby version" "rbenv uninstall <version>"
export extern "rbenv uninstall" [
    --force(-f)  # Remove version without prompting and ignore missing versions
    --help(-h)  # Show `rbenv uninstall` usage help
    version: string@rbenv-removable-versions.value | string  # Installed Ruby version to remove
]

# Show the current Ruby version and the file or variable that selected it.
export extern "rbenv version" []

# Detect and print the file that sets the current rbenv version.
export extern "rbenv version-file" [
    dir?: directory  # Directory to search upward from (defaults to `$RBENV_DIR` / `$PWD`)
]

# Read and validate the Ruby version string from a version file.
export extern "rbenv version-file-read" [
    file: path  # Version file to read (e.g. `.ruby-version`)
]

# Validate and write a Ruby version string to a version file.
export extern "rbenv version-file-write" [
    file: path  # Destination version file (e.g. `.ruby-version`)
    version: string@rbenv-installed-versions.value | string  # Installed Ruby version or `system`
]

# Print only the currently active Ruby version name.
export extern "rbenv version-name" []

# Explain how the active Ruby version was chosen.
export extern "rbenv version-origin" []

# List all Ruby versions installed in `$RBENV_ROOT/versions`.
export extern "rbenv versions" [
    --bare  # Print version names only without current-version marker
    --skip-aliases  # Skip symlinked alias directories in `versions/`
]

# List all installed Ruby versions that provide the given executable.
@example "Display all Ruby versions that contain the specified executable" "rbenv whence <executable>"
export extern "rbenv whence" [
    --path  # Print full executable paths instead of version names
    command: string@rbenv-shim-commands.value | string  # Executable command name
]

# Display the full path to the executable rbenv will invoke.
export extern "rbenv which" [
    command: string@rbenv-shim-commands.value | string  # Executable command name
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
