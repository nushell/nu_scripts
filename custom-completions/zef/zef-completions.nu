# Completions for zef, the Raku module manager, written in the completion language.
#
# zef reads Raku-style options: values are attached with `=` (`--to=site`, `--exclude=Foo`) and
# a phase is skipped with `--/phase` (`--/test`). The logging options, `--config-path` and
# `--help` may come anywhere on the line. Installed distributions come from `zef list --installed`.

const zef_repositories = {
    auto: "Use site if writable, otherwise home (default)"
    site: "The site repository"
    home: "The repository in the user's home directory"
    vendor: "The vendor repository"
    core: "Raku's core repository"
}

const zef_nuke_targets = {
    StoreDir: "Zef's persistent package store directory"
    TempDir: "Zef's temporary build and extract directory"
    site: "Installed distributions in the site repository"
    home: "Installed distributions in the user's home repository"
    vendor: "Installed distributions in the vendor repository"
}

# The installed distributions, from `zef list --installed`; empty without zef.
@refresh 30sec
def zef-installed []: nothing -> table<value: string> {
    let out = try { ^zef list --installed | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where {|l| $l != '' and not ($l starts-with '===>') } | wrap value
}

# Options of install, upgrade and smoke
type zef-pipeline-flags = (
    (--fetch | --/fetch)?                              # Run or skip the fetching phase
    (--build | --/build)?                              # Run or skip the building phase
    (--test | --/test)?                                # Run or skip the testing phase
    (--depends | --/depends)?                          # Fetch runtime dependencies, or skip them
    (--build-depends | --/build-depends)?              # Fetch build dependencies, or skip them
    (--test-depends | --/test-depends)?                # Fetch test dependencies, or skip them
    (--precompile-install | --/precompile-install)?    # Precompile Raku code on install, or skip
    --force                                            # Ignore errors in every phase
    --force-resolve                                    # Ignore name resolution errors
    --force-fetch                                      # Ignore fetch errors
    --force-extract                                    # Ignore extraction errors
    --force-build                                      # Ignore build errors
    --force-test                                       # Ignore test errors
    --force-install                                    # Ignore installation errors
    --timeout=: int                      # Per-action timeout in seconds (0 = none)
    --fetch-timeout=: int                # Fetch phase timeout in seconds
    --extract-timeout=: int              # Extract phase timeout in seconds
    --build-timeout=: int                # Build phase timeout in seconds
    --test-timeout=: int                 # Test phase timeout in seconds
    --install-timeout=: int              # Install phase timeout in seconds
    --degree=: int                          # Default parallel job count
    --fetch-degree=: int                    # Maximum distributions fetched in parallel
    --test-degree=: int                     # Maximum distributions tested in parallel
    --dry                                              # Run all phases except final installation
    --serial                                           # Install each dependency right after its tests pass
    (
        --update[=]: string                       # Refresh the module indexes (or one ecosystem's), or don't
        | --/update[=]: string                    # Skip refreshing all indexes (or one ecosystem)
    )?
    --exclude*=: string                     # Exclude a matching dependency identity
    (
        --to*=: string@$zef_repositories         # Target CompUnit::Repository to install to
        | --install-to*=: string@$zef_repositories  # Target CompUnit::Repository to install to
    )*
)

# --- zef ------------------------------------------------------------------------------------------

# Manage Raku distributions.
@global [--fatal --error --warn --info --verbose --debug --trace --config-path --help]
export extern zef [
    (
        --fatal        # Log fatal errors only
        | --error      # Log errors only
        | --warn       # Log warnings and errors
        | --info       # Log informational messages (default)
        | --verbose(-v)  # Log verbose output
        | --debug      # Log debug output
        | --trace      # Log trace output
    )?
    (
        --config-path=: path  # Load a specific Zef configuration file
        | --config-path: path       # Load a specific Zef configuration file
    )?
    (
        --help(-h)     # Print help
        | --version    # Print the version
    )?
]

# Install distributions by name or path.
export extern "zef install" [
    ...identities: path  # Distribution names or paths
    --upgrade            # Upgrade installed distributions
    --deps-only          # Install only the dependencies of the distributions
    --contained          # Install every dependency, even those installed globally
    ...zef-pipeline-flags
]

# Uninstall distributions.
export extern "zef uninstall" [
    ...identities: string@zef-installed                    # Distributions to uninstall
    (
        --from*=: string@$zef_repositories           # Repository to uninstall from
        | --uninstall-from*=: string@$zef_repositories  # Repository to uninstall from
    )*
]

# Run the tests in module paths.
export extern "zef test" [
    ...paths: path                                 # Module paths to test
    --force                                        # Ignore errors
    --force-test                                   # Ignore test errors
    (
        --timeout=: int              # Test timeout in seconds
        | --test-timeout=: int       # Test timeout in seconds
    )?
    (
        --degree=: int                  # Parallel test jobs
        | --test-degree=: int           # Parallel test jobs
    )?
]

# Fetch and extract module sources.
export extern "zef fetch" [
    ...identities: string                     # Distributions to fetch
    --force                                        # Ignore errors
    --force-fetch                                  # Ignore fetch errors
    (
        --timeout=: int              # Fetch timeout in seconds
        | --fetch-timeout=: int      # Fetch timeout in seconds
    )?
    (
        --degree=: int                  # Parallel fetch jobs
        | --fetch-degree=: int          # Parallel fetch jobs
    )?
    (
        --update[=]: string                   # Refresh the module indexes (or one ecosystem's), or don't
        | --/update[=]: string                # Skip refreshing all indexes (or one ecosystem)
    )?
]

# Run Build.pm in module paths.
export extern "zef build" [
    ...paths: path                                 # Module paths to build
    --force                                        # Ignore errors
    --force-build                                  # Ignore build errors
    (
        --timeout=: int              # Build timeout in seconds
        | --build-timeout=: int      # Build timeout in seconds
    )?
]

# Fetch a distribution and open a shell in its directory.
export extern "zef look" [
    identity: string  # Distribution
]

# Update the package indexes.
export extern "zef update" [
    ...ecosystems: string  # Ecosystems to refresh
]

# Upgrade distributions, all of them if none is given.
export extern "zef upgrade" [
    ...identities: string@zef-installed  # Distributions to upgrade
    ...zef-pipeline-flags
]

# Search the distribution candidates for terms.
export extern "zef search" [
    ...terms: string              # Search terms
    (
        --wrap[=]: int            # Wrap table output (or max character width)
        | --/wrap                      # Disable table wrapping
    )?
    (
        --update[=]: string       # Refresh the module indexes (or one ecosystem's), or don't
        | --/update[=]: string    # Skip refreshing all indexes (or one ecosystem)
    )?
]

# Show detailed distribution information.
export extern "zef info" [
    identity: string              # Distribution identity to inspect
    (
        --wrap[=]: int            # Wrap table output (or max character width)
        | --/wrap                      # Disable table wrapping
    )?
    (
        --update[=]: string       # Refresh the module indexes (or one ecosystem's), or don't
        | --/update[=]: string    # Skip refreshing all indexes (or one ecosystem)
    )?
]

# Open a support URL of a distribution in the browser.
export extern "zef browse" [
    identity: string                       # Distribution
    url_type: string@[homepage bugtracker source]  # Support URL resource to open
    (--open | --/open)?                         # Open the URL in a browser
]

# List the known distributions, or the installed ones.
export extern "zef list" [
    ...repositories: string@$zef_repositories  # Repositories to list
    --max=: int                    # Maximum results per repository
    (--installed(-i) | --/installed)?          # Only list installed distributions
    (
        --update[=]: string               # Refresh the module indexes (or one ecosystem's), or don't
        | --/update[=]: string            # Skip refreshing all indexes (or one ecosystem)
    )?
]

# List every dependency of a distribution, direct and transitive.
export extern "zef depends" [
    identity: path                                 # Distribution
    (--depends | --/depends)?                      # Include runtime dependencies, or don't
    (--build-depends | --/build-depends)?          # Include build dependencies, or don't
    (--test-depends | --/test-depends)?            # Include test dependencies, or don't
]

# List the distributions that depend directly on a distribution.
export extern "zef rdepends" [
    identity: string                          # Distribution
    (--depends | --/depends)?                      # Include runtime dependencies, or don't
    (--build-depends | --/build-depends)?          # Include build dependencies, or don't
    (--test-depends | --/test-depends)?            # Include test dependencies, or don't
]

# Look up installed modules by short name, name-path or sha1.
export extern "zef locate" [
    identity: string@zef-installed  # Module short name, name-path or sha1
    (--sha1 | --/sha1)?             # Treat the argument as a sha1
]

# Smoke-test the available modules.
export extern "zef smoke" [
    --upgrade  # Allow upgrading distributions during smoke test
    ...zef-pipeline-flags
]

# Delete a config path or a repository prefix.
export extern "zef nuke" [
    ...targets: string@$zef_nuke_targets  # Config path names or repository names
    (--confirm | --/confirm)?             # Prompt before deleting (default), or delete without prompting
]
