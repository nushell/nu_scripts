# Completions for pacman, the Arch Linux package manager, written in the completion language.
#
# Options from pacman(8), 6.1. Each operation (-Q, -S, -R, -U, -D, -F, -T) is a reading of its own,
# so its options cluster with it as pacman expects (`pacman -Syu`, `pacman -Qi`, `pacman -Rns`). The
# options common to every operation are repeated in each reading.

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
        ls $local | where type == dir | get name | path basename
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
const pacman_arches = [
    [value description];
    [auto "The architecture of the machine"]
    [x86_64 "64-bit x86"]
    [x86_64_v3 "64-bit x86, AVX2 microarchitecture level"]
    [i686 "32-bit x86"]
    [aarch64 "64-bit ARM"]
    [armv7h "32-bit ARM, hard float"]
    [any "Architecture-independent packages"]
]

# Query the local package database.
export extern pacman [
    --query(-Q)                           # Query the local package database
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
    --search(-s): string                  # Search locally installed packages for this regex
    --unrequired(-t)*                     # List packages not required by any installed package (twice: nor optionally)
    --upgrades(-u)                        # List outdated packages
    --help(-h)                            # Show help for this operation
    --dbpath(-b): directory               # Set an alternate database location
    --root(-r): directory                 # Set an alternate installation root
    --verbose(-v)                         # Be verbose
    --arch: string@$pacman_arches         # Set an alternate architecture
    --cachedir*: directory                # Set an alternate package cache location
    --color: string@[always never auto]   # Colorize the output
    --config: path                        # Set an alternate configuration file
    --debug                               # Display debug messages
    --gpgdir: directory                   # Set an alternate home directory for GnuPG
    --hookdir*: directory                 # Set an alternate hook location
    --logfile: path                       # Set an alternate log file
    --noconfirm                           # Do not ask for any confirmation
    --confirm                             # Always ask for confirmation
    --disable-download-timeout            # Use relaxed timeouts for downloads
    --sysroot: directory                  # Operate on a mounted guest system (root-only)
    --disable-sandbox                     # Disable the download sandbox
    ...packages: string@pacman-installed  # Installed packages to query
]

# Synchronize packages from the repositories.
export extern pacman [
    --sync(-S)                                  # Synchronize packages
    --clean(-c)*                                # Remove old packages from the cache (twice: all of them)
    --groups(-g)*                               # View all members of a package group (twice: all groups and members)
    --info(-i)*                                 # View package information (twice: also reverse dependencies)
    --list(-l)                                  # List all packages in the repository
    --quiet(-q)                                 # Show less information for query and search
    --search(-s): string                        # Search remote repositories for matching strings
    --sysupgrade(-u)*                           # Upgrade installed packages (twice: allow downgrades)
    --refresh(-y)*                              # Download fresh package databases (twice: force)
    --downloadonly(-w)                          # Download packages but do not install or upgrade anything
    --asdeps                                    # Install packages as non-explicitly installed
    --asexplicit                                # Install packages as explicitly installed
    --ignore*: list<string@pacman-installed>    # Ignore a package upgrade (comma-separated, repeatable)
    --ignoregroup*: list<string@pacman-groups>  # Ignore a group upgrade (comma-separated, repeatable)
    --needed                                    # Do not reinstall up-to-date packages
    --overwrite*: glob                          # Overwrite conflicting files matching this glob
    --nodeps(-d)*                               # Skip dependency version checks (twice: all dependency checks)
    --assume-installed*: string                 # Add a virtual package `package=version` to satisfy dependencies
    --dbonly                                    # Only modify database entries, not package files
    --noprogressbar                             # Do not show a progress bar when downloading files
    --noscriptlet                               # Do not execute the install scriptlet if one exists
    --print(-p)                                 # Print the targets instead of performing the operation
    --print-format: string                      # Specify how the targets are printed (%n %v %d %l %r %s)
    --help(-h)                                  # Show help for this operation
    --dbpath(-b): directory                     # Set an alternate database location
    --root(-r): directory                       # Set an alternate installation root
    --verbose(-v)                               # Be verbose
    --arch: string@$pacman_arches               # Set an alternate architecture
    --cachedir*: directory                      # Set an alternate package cache location
    --color: string@[always never auto]         # Colorize the output
    --config: path                              # Set an alternate configuration file
    --debug                                     # Display debug messages
    --gpgdir: directory                         # Set an alternate home directory for GnuPG
    --hookdir*: directory                       # Set an alternate hook location
    --logfile: path                             # Set an alternate log file
    --noconfirm                                 # Do not ask for any confirmation
    --confirm                                   # Always ask for confirmation
    --disable-download-timeout                  # Use relaxed timeouts for downloads
    --sysroot: directory                        # Operate on a mounted guest system (root-only)
    --disable-sandbox                           # Disable the download sandbox
    ...packages: string@pacman-packages         # Packages or groups to install
]

# Remove packages from the system.
export extern pacman [
    --remove(-R)                          # Remove packages from the system
    --cascade(-c)                         # Remove packages and all packages that depend on them
    --nosave(-n)                          # Remove configuration files
    --recursive(-s)*                      # Remove unneeded dependencies (twice: also explicitly installed ones)
    --unneeded(-u)                        # Remove unneeded packages
    --nodeps(-d)*                         # Skip dependency version checks (twice: all dependency checks)
    --assume-installed*: string           # Add a virtual package `package=version` to satisfy dependencies
    --dbonly                              # Only modify database entries, not package files
    --noprogressbar                       # Do not show a progress bar when downloading files
    --noscriptlet                         # Do not execute the install scriptlet if one exists
    --print(-p)                           # Print the targets instead of performing the operation
    --print-format: string                # Specify how the targets are printed (%n %v %d %l %r %s)
    --help(-h)                            # Show help for this operation
    --dbpath(-b): directory               # Set an alternate database location
    --root(-r): directory                 # Set an alternate installation root
    --verbose(-v)                         # Be verbose
    --arch: string@$pacman_arches         # Set an alternate architecture
    --cachedir*: directory                # Set an alternate package cache location
    --color: string@[always never auto]   # Colorize the output
    --config: path                        # Set an alternate configuration file
    --debug                               # Display debug messages
    --gpgdir: directory                   # Set an alternate home directory for GnuPG
    --hookdir*: directory                 # Set an alternate hook location
    --logfile: path                       # Set an alternate log file
    --noconfirm                           # Do not ask for any confirmation
    --confirm                             # Always ask for confirmation
    --disable-download-timeout            # Use relaxed timeouts for downloads
    --sysroot: directory                  # Operate on a mounted guest system (root-only)
    --disable-sandbox                     # Disable the download sandbox
    ...packages: string@pacman-installed  # Installed packages to remove
]

# Upgrade or add packages from package files.
export extern pacman [
    --upgrade(-U)                               # Upgrade or add packages from files or URLs
    --downloadonly(-w)                          # Download packages but do not install or upgrade anything
    --asdeps                                    # Install packages as non-explicitly installed
    --asexplicit                                # Install packages as explicitly installed
    --ignore*: list<string@pacman-installed>    # Ignore a package upgrade (comma-separated, repeatable)
    --ignoregroup*: list<string@pacman-groups>  # Ignore a group upgrade (comma-separated, repeatable)
    --needed                                    # Do not reinstall up-to-date packages
    --overwrite*: glob                          # Overwrite conflicting files matching this glob
    --nodeps(-d)*                               # Skip dependency version checks (twice: all dependency checks)
    --assume-installed*: string                 # Add a virtual package `package=version` to satisfy dependencies
    --dbonly                                    # Only modify database entries, not package files
    --noprogressbar                             # Do not show a progress bar when downloading files
    --noscriptlet                               # Do not execute the install scriptlet if one exists
    --print(-p)                                 # Print the targets instead of performing the operation
    --print-format: string                      # Specify how the targets are printed (%n %v %d %l %r %s)
    --help(-h)                                  # Show help for this operation
    --dbpath(-b): directory                     # Set an alternate database location
    --root(-r): directory                       # Set an alternate installation root
    --verbose(-v)                               # Be verbose
    --arch: string@$pacman_arches               # Set an alternate architecture
    --cachedir*: directory                      # Set an alternate package cache location
    --color: string@[always never auto]         # Colorize the output
    --config: path                              # Set an alternate configuration file
    --debug                                     # Display debug messages
    --gpgdir: directory                         # Set an alternate home directory for GnuPG
    --hookdir*: directory                       # Set an alternate hook location
    --logfile: path                             # Set an alternate log file
    --noconfirm                                 # Do not ask for any confirmation
    --confirm                                   # Always ask for confirmation
    --disable-download-timeout                  # Use relaxed timeouts for downloads
    --sysroot: directory                        # Operate on a mounted guest system (root-only)
    --disable-sandbox                           # Disable the download sandbox
    ...files: path                              # Package files (*.pkg.tar.zst) or URLs
]

# Operate on the package database.
export extern pacman [
    --database(-D)                        # Operate on the package database
    --asdeps                              # Mark the packages as non-explicitly installed
    --asexplicit                          # Mark the packages as explicitly installed
    --check(-k)*                          # Check the local database is consistent (twice: also the sync databases)
    --quiet(-q)                           # Suppress messages on success
    --help(-h)                            # Show help for this operation
    --dbpath(-b): directory               # Set an alternate database location
    --root(-r): directory                 # Set an alternate installation root
    --verbose(-v)                         # Be verbose
    --arch: string@$pacman_arches         # Set an alternate architecture
    --cachedir*: directory                # Set an alternate package cache location
    --color: string@[always never auto]   # Colorize the output
    --config: path                        # Set an alternate configuration file
    --debug                               # Display debug messages
    --gpgdir: directory                   # Set an alternate home directory for GnuPG
    --hookdir*: directory                 # Set an alternate hook location
    --logfile: path                       # Set an alternate log file
    --noconfirm                           # Do not ask for any confirmation
    --confirm                             # Always ask for confirmation
    --disable-download-timeout            # Use relaxed timeouts for downloads
    --sysroot: directory                  # Operate on a mounted guest system (root-only)
    --disable-sandbox                     # Disable the download sandbox
    ...packages: string@pacman-installed  # Installed packages to mark
]

# Query the files database.
export extern pacman [
    --files(-F)                          # Query the files database
    --refresh(-y)*                       # Download fresh package file databases (twice: force)
    --list(-l)                           # List the files owned by the queried package
    --regex(-x)                          # Interpret each query as a regular expression
    --quiet(-q)                          # Show less information for query and search
    --machinereadable                    # Print each match in a machine-readable format
    --help(-h)                           # Show help for this operation
    --dbpath(-b): directory              # Set an alternate database location
    --root(-r): directory                # Set an alternate installation root
    --verbose(-v)                        # Be verbose
    --arch: string@$pacman_arches        # Set an alternate architecture
    --cachedir*: directory               # Set an alternate package cache location
    --color: string@[always never auto]  # Colorize the output
    --config: path                       # Set an alternate configuration file
    --debug                              # Display debug messages
    --gpgdir: directory                  # Set an alternate home directory for GnuPG
    --hookdir*: directory                # Set an alternate hook location
    --logfile: path                      # Set an alternate log file
    --noconfirm                          # Do not ask for any confirmation
    --confirm                            # Always ask for confirmation
    --disable-download-timeout           # Use relaxed timeouts for downloads
    --sysroot: directory                 # Operate on a mounted guest system (root-only)
    --disable-sandbox                    # Disable the download sandbox
    ...targets: string                   # Files to search for, or packages with --list
]

# Check dependencies.
export extern pacman [
    --deptest(-T)                             # Check whether these dependencies are satisfied
    --help(-h)                                # Show help for this operation
    --dbpath(-b): directory                   # Set an alternate database location
    --root(-r): directory                     # Set an alternate installation root
    --verbose(-v)                             # Be verbose
    --arch: string@$pacman_arches             # Set an alternate architecture
    --config: path                            # Set an alternate configuration file
    --debug                                   # Display debug messages
    --sysroot: directory                      # Operate on a mounted guest system (root-only)
    ...dependencies: string@pacman-installed  # Dependencies to check (`name`, `name>=version`)
]

# Show help or the version.
export extern pacman [
    (
        --help(-h)       # Show help
        | --version(-V)  # Show the version
    )
]
