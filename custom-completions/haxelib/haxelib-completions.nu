# Completions for haxelib, the Haxe library manager (from HaxeFoundation/haxelib Main.hx & Args.hx).
# Load with `use haxelib-completions.nu *`.

# Resolve the active Haxelib repository directory (local `.haxelib` walking up from PWD, or global repo).
def haxelib-repo-dir []: nothing -> string {
    try {
        mut cur = $env.PWD
        while true {
            let local_repo = ($cur | path join ".haxelib")
            if ($local_repo | path exists) and (($local_repo | path type) == "dir") {
                return $local_repo
            }
            let parent = ($cur | path dirname)
            if $parent == $cur { break }
            $cur = $parent
        }

        let env_repo = ($env.HAXELIB_PATH? | default "" | str trim)
        if ($env_repo | is-not-empty) {
            let expanded = ($env_repo | path expand)
            if ($expanded | path exists) { return $expanded }
        }

        for cfg in [("~/.haxelib" | path expand) "/etc/.haxelib"] {
            if ($cfg | path exists) and (($cfg | path type) == "file") {
                let p = (open --raw $cfg | str trim | path expand)
                if ($p | is-not-empty) and ($p | path exists) { return $p }
            }
        }

        for fallback in ["/usr/share/haxe/lib" "/usr/local/lib/haxe/lib" "/usr/lib/haxe/lib"] {
            if ($fallback | path exists) { return $fallback }
        }
        ""
    } catch { "" }
}

# Installed Haxelib libraries and versions discovered from `.haxelib` or the global repository.
@refresh 5sec
def haxelib-installed []: nothing -> table<lib: string, ver: string, description: string> {
    try {
        let repo = (haxelib-repo-dir)
        if ($repo | is-empty) or not ($repo | path exists) { return [] }
        %ls --short-names $repo
        | where type == dir
        | get name
        | where {|n| not ($n | str starts-with ".") }
        | each {|raw_lib|
            let lib_dir = ($repo | path join $raw_lib)
            let lib_name = ($raw_lib | str replace --all "," ".")
            let cur_file = ($lib_dir | path join ".current")
            let dev_file = ($lib_dir | path join ".dev")
            let cur_ver = if ($cur_file | path exists) { open --raw $cur_file | str trim } else { "" }
            let dev_rows = if ($dev_file | path exists) {
                let dev_target = (open --raw $dev_file | str trim)
                [{lib: $lib_name, ver: "dev", description: $"Development directory: ($dev_target)"}]
            } else { [] }
            let ver_rows = (
                try {
                    %ls --short-names $lib_dir
                    | where type == dir
                    | get name
                    | where {|rv| not ($rv | str starts-with ".") }
                    | each {|raw_v|
                        let v = ($raw_v | str replace --all "," ".")
                        let desc = if $v == $cur_ver { $"Installed ($lib_name), active" } else { $"Installed ($lib_name)" }
                        {lib: $lib_name, ver: $v, description: $desc}
                    }
                } catch { [] }
            )
            $dev_rows | append $ver_rows
        }
        | flatten
        | sort-by lib ver
    } catch { [] }
}

type haxelib-lib-name = string@haxelib-installed.lib | string
type haxelib-lib-ver = string@haxelib-installed.ver | string
type haxelib-lib-spec = [lib: haxelib-lib-name (":" ver: haxelib-lib-ver)?]
type haxelib-install-target = string@["all"] | path | haxelib-lib-name

# Haxe Library Manager.
@global
export extern haxelib [
    --remote(-R -remote): string  # Set Haxelib server address (`host:port[/dir]`) instead of lib.haxe.org
    --cwd(-cwd)*: directory@cwd  # Run haxelib relative to working directory
    (
        --always(-always)  # Answer all confirmation prompts with yes
        | --never(-never)  # Answer all confirmation prompts with no
    )?
    (
        --quiet(-quiet)  # Print fewer messages
        | --debug(-debug)  # Print verbose debug output and stack traces
    )?
    --flat(-flat)  # Do not use `--recursive` submodule cloning for git repositories
    --skip-dependencies(--no-dependencies -skip-dependencies)  # Do not install library dependencies
    --no-timeout(--notimeout -notimeout)  # Disable HTTP timeout when connecting to server
    --global(-global)  # Force global repository even if a local `.haxelib` exists
    --system(-system)  # Run bundled system haxelib instead of self-updated haxelib library
    --help(-h)  # Display usage and command list
]

# Install a library from Haxelib, a `.zip`/`.hxml`/`haxelib.json` file, or `all` `.hxml` files.
@example "Install a Haxe library" "haxelib install <libname>"
@example "Install a specific version of a Haxe library" "haxelib install <libname> <version>"
export extern "haxelib install" [
    target: haxelib-install-target  # Library name, `all`, `.hxml`, `.zip`, or `haxelib.json`
    version?: string  # Specific library version to install
]

# Update a single installed library or all installed libraries to their latest versions.
@example "Upgrade all installed Haxe libraries" "haxelib upgrade"
export extern "haxelib update(upgrade)" [
    lib?: haxelib-lib-name  # Installed library to update (updates all if omitted)
]

# Remove an installed library or a specific version of it.
@example "Uninstall a Haxe library" "haxelib remove <libname>"
export extern "haxelib remove" [
    lib: haxelib-lib-name  # Installed library name to remove
    ver?: haxelib-lib-ver  # Specific installed version to remove (removes all versions if omitted)
]

# List all installed libraries and their versions in the active repository.
export extern "haxelib list" [
    filter?: haxelib-lib-name  # Substring filter for library names
]

# Set the active version for an installed library (installing it if needed).
export extern "haxelib set" [
    lib: haxelib-lib-name  # Library name
    ver: haxelib-lib-ver  # Version to activate
]

# Search lib.haxe.org for libraries matching a keyword.
@example "Search for a Haxe library" "haxelib search <keyword>"
export extern "haxelib search" [
    word: string  # Search keyword
]

# Display metadata and release history of a library from lib.haxe.org.
export extern "haxelib info" [
    lib: haxelib-lib-name  # Library name to query
]

# Display profile information and published libraries for a Haxelib user.
export extern "haxelib user" [
    user: string  # Haxelib username
]

# Register a new user account on lib.haxe.org.
export extern "haxelib register" [
    username?: string  # Username to register
    email?: string  # Account email address
    fullname?: string  # User's full display name
    password?: string  # Account password
    confirm?: string  # Password confirmation
]

# Submit or update a `.zip` library package on lib.haxe.org.
export extern "haxelib submit" [
    package: path  # Path to `.zip` library archive
    user?: string  # Contributor username when package lists multiple contributors
    password?: string  # Account password
]

# Configure the global Haxelib repository directory path.
export extern "haxelib setup" [
    repo_path?: directory  # Directory path for global haxelib storage
]

# Print the path of the active Haxelib repository.
export extern "haxelib config" [
]

# Print compiler class paths and `-D` build flags for one or more libraries.
export extern "haxelib path" [
    (...libs: haxelib-lib-spec)+  # Libraries (`name[:version]`) to resolve
]

# Print the root installation directory path for one or more libraries.
export extern "haxelib libpath" [
    (...libs: haxelib-lib-spec)+  # Libraries (`name[:version]`) to resolve
]

# Print the currently running haxelib version.
export extern "haxelib version" [
]

# Display detailed help and available commands.
export extern "haxelib help" [
]

# Install and track a library directly from a Git repository.
@example "Install the development version of a library from a Git repository" "haxelib git <libname> <git_url>"
export extern "haxelib git" [
    library: haxelib-lib-name  # Library name to install as
    url: string  # Git repository URL or path
    branch_or_commit?: string  # Branch name or commit SHA
    subdir?: string  # Subdirectory inside repository containing `haxelib.json`
    tag?: string  # Git tag name
]

# Install and track a library directly from a Mercurial (hg) repository.
export extern "haxelib hg" [
    library: haxelib-lib-name  # Library name to install as
    url: string  # Mercurial repository URL or path
    branch_or_commit?: string  # Branch name or changeset hash
    subdir?: string  # Subdirectory inside repository containing `haxelib.json`
    tag?: string  # Mercurial tag name
]

# Point a library at a local development directory (or omit directory to disable).
export extern "haxelib dev" [
    lib: haxelib-lib-name  # Library name
    dir?: directory  # Local development source directory (omit to disable dev mode)
]

# Run an installed library's `run.n` or `Run.hx` script with parameters.
@options-first
export extern "haxelib run" [
    lib: haxelib-lib-spec  # Library (`name[:version]`) to execute
    ...args: string  # Arguments passed directly to the library's run script
]

# Configure or disable the HTTP proxy used by haxelib.
export extern "haxelib proxy" [
    host?: string@hosts | string  # Proxy hostname (empty string disables proxy)
    port?: int  # Proxy port number
    user?: string  # Proxy authentication username
    password?: string  # Proxy authentication password
]

# Create a new project-local `.haxelib` repository in the working directory.
export extern "haxelib newrepo" [
]

# Delete the project-local `.haxelib` repository in the working directory.
export extern "haxelib deleterepo" [
]

# Convert a legacy `haxelib.xml` file in the current directory to `haxelib.json`.
export extern "haxelib convertxml" [
]

# Reformat the active repository directory structure for compatibility.
export extern "haxelib fixrepo" [
]

# Save or load reproducible library state manifests.
export extern "haxelib state" [
]

# Generate a manifest file recording all installed libraries and active versions.
export extern "haxelib state save" [
    manifest: path  # Output manifest file path
]

# Install exact library versions listed in a saved state manifest file.
export extern "haxelib state load" [
    manifest: path  # Input manifest file path
]

# Install a local `.zip` package (deprecated: prefer `haxelib install <file>`).
export extern "haxelib local" [
    package: path  # Local `.zip` package archive
]

# Update haxelib itself in the global repository (deprecated: prefer `haxelib --global update haxelib`).
export extern "haxelib selfupdate" [
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
