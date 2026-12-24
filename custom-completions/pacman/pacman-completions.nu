# Completions for pacman, the Arch Linux package manager, written in the completion language.
#
# Options from pacman(8), 7.1. The operation (-Q, -S, -R, -U, -D, -F, -T) opens a section of its
# own options, also inside a cluster (`pacman -Syu`, `pacman -Qi`, `pacman -Rns`), so `-s` is
# `--search` after -S and `--recursive` after -R.

# The packages installed in the local database (`<dbpath>/local/<name>-<version>`), with their
# version, that begin with the word being completed.
@refresh --watch [/var/lib/pacman/local]
export def pacman-installed [
    token?: record    # The word being completed (`text`), handed in by completion
    --dbpath: string  # The database directory (default /var/lib/pacman)
]: nothing -> table<value: string, description: string> {
    let local = ($dbpath | default /var/lib/pacman | path join local)
    let prefix = $token.text? | default ''
    try {
        %ls $local | where type == dir | get name | path basename
        | where $it starts-with $prefix
        | parse --regex '^(?<value>.+)-(?<description>[^-]+-[^-]+)$'
    } catch { [] }
}

# The packages of the sync databases (`pacman -Sl`) that begin with the word being completed,
# described by their repository, version and whether they are installed. The databases hold more
# packages than a completion source keeps, so they are matched here.
@refresh 10min --watch [/var/lib/pacman/sync]
export def pacman-packages [
    token?: record    # The word being completed (`text`), handed in by completion
    --dbpath: string  # The database directory
    --config: string  # The pacman config file
]: nothing -> table<value: string, description: string> {
    let prefix = $token.text? | default ''
    let args = (
        (if $dbpath != null { [--dbpath $dbpath] } else { [] })
        ++ (if $config != null { [--config $config] } else { [] })
    )
    try {
        ^pacman -Sl ...$args | complete
        | if $in.exit_code == 0 { $in.stdout | lines } else { [] }
        | parse --regex '^(?<repo>\S+) (?<value>\S+) (?<version>\S+)(?: \[(?<installed>[^\]]*)\])?'
        | where value starts-with $prefix
        | each {|p|
            let installed = if ($p.installed | is-empty) { '' } else { $' [($p.installed)]' }
            {value: $p.value, description: $'($p.repo) ($p.version)($installed)'}
        }
    } catch { [] }
}

# The package groups of the sync databases (`pacman -Sg`).
@refresh 10min --watch [/var/lib/pacman/sync]
export def pacman-groups []: nothing -> list<string> {
    try {
        ^pacman -Sg | complete
        | if $in.exit_code == 0 { $in.stdout | lines | str trim | where $it != '' | uniq } else { [] }
    } catch { [] }
}

# The architectures pacman may be told to use.
const pacman_arches = {
    auto: "The architecture of the machine"
    x86_64: "64-bit x86"
    x86_64_v2: "64-bit x86, SSE4.2 microarchitecture level"
    x86_64_v3: "64-bit x86, AVX2 microarchitecture level"
    x86_64_v4: "64-bit x86, AVX-512 microarchitecture level"
    i686: "32-bit x86"
    aarch64: "64-bit ARM"
    armv7h: "32-bit ARM, hard float"
    riscv64: "64-bit RISC-V"
    any: "Architecture-independent packages"
}

# A virtual package, `package=version`.
type pacman-virtual-dep = [package: string@pacman-packages "=" version: string]

# Transaction options of -S, -R and -U
type pacman-trans-flags = (
    --nodeps(-d)*                            # Skip dependency version checks (twice: all dependency checks)
    --assume-installed*: pacman-virtual-dep  # Add a virtual package `package=version` to satisfy dependencies
    --dbonly                                 # Only modify database entries, not package files
    --noprogressbar                          # Do not show a progress bar when downloading files
    --noscriptlet                            # Do not execute the install scriptlet if one exists
    --print(-p)                              # Print the targets instead of performing the operation
    --print-format: string                   # Specify how the targets are printed (%n %v %d %l %r %s)
)

# Upgrade options of -S and -U
type pacman-upgrade-flags = (
    --downloadonly(-w)                          # Download packages but do not install or upgrade anything
    --asdeps                                    # Install packages as non-explicitly installed
    --asexplicit                                # Install packages as explicitly installed
    --ignore*: list<string@pacman-installed>    # Ignore a package upgrade (comma-separated, repeatable)
    --ignoregroup*: list<string@pacman-groups>  # Ignore a group upgrade (comma-separated, repeatable)
    --needed                                    # Do not reinstall up-to-date packages
    --overwrite*: glob                          # Overwrite conflicting files matching this glob
)

# Manage packages on Arch Linux.
@example "Check that all the package dependencies are installed" "pacman -Dk"
@example "Check the sync Database to ensure all specified dependencies of downloadable packages are available" "pacman -Dkk"
@example "Check and display in quiet mode (only error messages are displayed)" "pacman -Dkq"
@example "Display help" "pacman -Dh"
@example "Display help" "pacman -Th"
@example "Find the package that owns a specific File, using a `regex`" "pacman -Fx '<regex>'"
@example "List only the package names" "pacman -Fq <filename>"
@example "List the Files owned by a specific package" "pacman -Fl <package>"
@example "Display help" "pacman -Fh"
@example "List only packages that were explicitly installed without version numbers" "pacman -Qeq"
@example "Find which package owns a file" "pacman -Qo <filename>"
@example "Display information about an installed package" "pacman -Qi <package>"
@example "Display the list of files owned by a specific package" "pacman -Ql <package>"
@example "List orphan packages (installed as dependencies but unrequired (t) by any package and print in quiet mode (only package name is displayed))" "pacman -Qdtq"
@example "List installed packages foreign (m) to the repository database" "pacman -Qm"
@example "List packages that can be upgraded" "pacman -Qu"
@example "List and print packages that would be affected (does not Remove any packages)" "pacman -Rp <package>"
@example "Display help" "pacman -Rh"
@example "Search the package database for a `regex` or keyword" 'pacman -Ss "<search_pattern>"'
@example "Display information about a package" "pacman -Si <package>"
@example "Fetch and print packages that would be affected by upgrade (does not install any packages)" "pacman -Up <path_to_package_pkg_tar_zst>"
@example "Display help" "pacman -Uh"
@example "List only the explicitly installed packages and versions" "pacman -Qe"
@example "List orphan packages (installed as dependencies but not actually required by any package)" "pacman -Qtdq"
@example "Search for a package" "pacman -Ss <package>..."
@example "Update the local package base and upgrade all out-of-date packages" "pacman -Suy"
@example "Uninstall a package and its depedencies, removing all new orphans" "pacman -Rcs <package>..."
@example "Get information about package" "pacman -Si <package>..."
@example "List the commands provided by an installed package" r#'pacman -Ql <package>... | sed -n -e 's/.*\/bin\///p' | tail -n +2'#
@example "List orphan packages (installed as dependencies and not required anymore)" "pacman -Qdt"
export extern pacman [
    (
        --query(-Q)                    # Query the local package database
        | --sync(-S)                   # Synchronize packages
        | --remove(-R)                 # Remove packages from the system
        | --upgrade(-U)                # Upgrade or add packages from package files
        | --database(-D)               # Operate on the package database
        | --files(-F)                  # Query the files database
        | --deptest(-T)                # Check whether dependencies are satisfied
    )
    --help(-h)                         # Show help for this operation
    --dbpath(-b): directory            # Set an alternate database location
    --root(-r): directory              # Set an alternate installation root
    --verbose(-v)                      # Be verbose
    --arch: string@$pacman_arches      # Set an alternate architecture
    --cachedir*: directory             # Set an alternate package cache location
    --color: string@[always never auto]  # Colorize the output
    --config: path                     # Set an alternate configuration file
    --debug[=]: int                    # Display debug messages
    --gpgdir: directory                # Set an alternate home directory for GnuPG
    --hookdir*: directory              # Set an alternate hook location
    --logfile: path                    # Set an alternate log file
    --noconfirm                        # Do not ask for any confirmation
    --confirm                          # Always ask for confirmation
    --ask: int                         # Answer confirmation questions with this bitmask
    --disable-download-timeout         # Use relaxed timeouts for downloads
    --sysroot: directory               # Operate on a mounted guest system (root-only)
    --disable-sandbox                  # Disable the download sandbox
    --disable-sandbox-filesystem       # Disable the download sandbox's filesystem restrictions
    --disable-sandbox-syscalls         # Disable the download sandbox's syscall filter
]

# Show help or the version.
export extern pacman [
    (
        --help(-h)       # Show help
        | --version(-V)  # Show the version
    )
]

# Query the local package database.
export extern "pacman -Q" [
    --changelog(-c)                       # View the changelog of a package
    --deps(-d)*                           # List packages installed as dependencies (twice: only orphans)
    --explicit(-e)                        # List packages explicitly installed
    --groups(-g)                          # View all members of a package group
    --info(-i)*                           # View package information (twice: also backup files)
    --check(-k)*                          # Check that the package's files exist (twice: check them all)
    --list(-l)                            # List the files owned by the queried package
    --foreign(-m)                         # List packages not found in the sync databases
    --native(-n)                          # List packages found only in the sync databases
    --owns(-o): path                      # Query the package that owns this file
    --file(-p): path                      # Query a package file instead of the database
    --quiet(-q)                           # Show less information for query and search
    --search(-s)                          # Search the installed packages for the regexes given
    --unrequired(-t)*                     # List packages not required by any installed package (twice: nor optionally)
    --upgrades(-u)                        # List outdated packages
    ...packages: string@pacman-installed  # Installed packages to query
]

# Synchronize packages from the repositories.
@example "Install a package" "pacman -S <package>..."
@example "You can't directly install packages from the Arch User Database (AUR) with pacman" "pacman -S --needed base-devel git"
export extern "pacman -S" [
    --clean(-c)*                          # Remove old packages from the cache (twice: all of them)
    --groups(-g)*                         # View all members of a package group (twice: all groups and members)
    --info(-i)*                           # View package information (twice: also reverse dependencies)
    --list(-l)                            # List all packages in the repository
    --quiet(-q)                           # Show less information for query and search
    --search(-s)                          # Search the repositories for the regexes given
    --sysupgrade(-u)*                     # Upgrade installed packages (twice: allow downgrades)
    --refresh(-y)*                        # Download fresh package databases (twice: force)
    ...pacman-upgrade-flags
    ...pacman-trans-flags
    ...packages: string@pacman-packages   # Packages or groups to install
]

# Remove packages from the system.
@example "Uninstall a package" "pacman -R <package>..."
export extern "pacman -R" [
    --cascade(-c)                         # Remove packages and all packages that depend on them
    --nosave(-n)                          # Remove configuration files
    --recursive(-s)*                      # Remove unneeded dependencies (twice: also explicitly installed ones)
    --unneeded(-u)                        # Remove unneeded packages
    ...pacman-trans-flags
    ...packages: string@pacman-installed  # Installed packages to remove
]

# Upgrade or add packages from package files.
@example "Install a package from builded package file (.tar.xz)" "pacman -U <file>"
export extern "pacman -U" [
    ...pacman-upgrade-flags
    ...pacman-trans-flags
    ...files: path                        # Package files (*.pkg.tar.zst) or URLs
]

# Operate on the package database.
export extern "pacman -D" [
    --asdeps                              # Mark the packages as non-explicitly installed
    --asexplicit                          # Mark the packages as explicitly installed
    --check(-k)*                          # Check the local database is consistent (twice: also the sync databases)
    --quiet(-q)                           # Suppress messages on success
    ...packages: string@pacman-installed  # Installed packages to mark
]

# Query the files database.
@example "Find the package that owns a specific File" "pacman -F <filename>"
@example "Search the database for packages containing a specific File" 'pacman -F "<file_name>"'
export extern "pacman -F" [
    --refresh(-y)*                        # Download fresh package file databases (twice: force)
    --list(-l)                            # List the files owned by the queried package
    --regex(-x)                           # Interpret each query as a regular expression
    --quiet(-q)                           # Show less information for query and search
    --machinereadable                     # Print each match in a machine-readable format
    ...targets: string                    # Files to search for, or packages with --list
]

# Check dependencies.
@example "Print the package names of the dependencies that are not installed" "pacman -T <package1> <package2>"
@example "Check if the installed package satisfies the given minimum version" 'pacman -T "<bash_5>"'
export extern "pacman -T" [
    ...dependencies: string@pacman-installed  # Dependencies to check (`name`, `name>=version`)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
