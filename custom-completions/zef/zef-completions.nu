# Completions for zef, the Raku module manager, written in the completion language.
#
# zef reads Raku-style options: values are attached with `=` (`--to=site`, `--exclude=Foo`) and
# a phase is skipped with `--/phase` (`--/test`). Everything is static; distribution names are
# free text.

const zef_repositories = [
    [value description];
    [site "The site repository (the default)"]
    [home "The repository in the user's home"]
    [vendor "The vendor repository"]
    [core "Raku's core repository"]
]

# Manage Raku distributions.
export extern zef [
    (
        --help(-h)   # Print help
        | --version  # Print the version
    )?
]

# Install distributions by name or path.
export extern "zef install" [
    (--fetch | --/fetch)?                                # Run or skip the fetching phase
    (--build | --/build)?                                # Run or skip the building phase
    (--test | --/test)?                                  # Run or skip the testing phase
    (--depends | --/depends)?                            # Fetch runtime dependencies, or don't
    (--build-depends | --/build-depends)?                # Fetch build dependencies, or don't
    (--test-depends | --/test-depends)?                  # Fetch test dependencies, or don't
    --force                                              # Ignore errors in every phase
    --force-resolve                                      # Ignore resolve errors
    --force-fetch                                        # Ignore fetch errors
    --force-extract                                      # Ignore extract errors
    --force-build                                        # Ignore build errors
    --force-test                                         # Ignore test errors
    --force-install                                      # Ignore install errors
    --dry                                                # Run every phase except the installation
    --serial                                             # Install each dependency before building and testing the next
    (--update[=]: string@none | --/update[=]: string@none)?  # Refresh the module indexes (or one ecosystem's), or don't
    --exclude=<identity>*: string@none                   # Exclude a dependency
    (
        --to=<repo>: string@$zef_repositories            # Repository to install to
        | --install-to=<repo>: string@$zef_repositories  # Repository to install to
    )?
    --upgrade                                            # Upgrade installed distributions
    --deps-only                                          # Install only the dependencies of the distributions
    --contained                                          # Install every dependency, even those installed globally
    --from=<repo>: string@$zef_repositories              # Repository to install from
    --uninstall-from=<repo>: string@$zef_repositories    # Repository to uninstall from
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path                           # Use this config file
    --help(-h)                                           # Print help
    ...identities: path                                  # Distribution names or paths
]

# Uninstall distributions.
export extern "zef uninstall" [
    (
        --from=<repo>: string@$zef_repositories # Repository to uninstall from
        | --uninstall-from=<repo>: string@$zef_repositories  # Repository to uninstall from
    )?
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path  # Use this config file
    --help(-h)                  # Print help
    ...identities: string@none  # Distributions to uninstall
]

# Run the tests in module paths.
export extern "zef test" [
    --force                     # Ignore errors
    --force-test                # Ignore test errors
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path  # Use this config file
    --help(-h)                  # Print help
    ...paths: directory         # Module paths to test
]

# Fetch and extract module sources.
export extern "zef fetch" [
    --force                     # Ignore errors
    --force-fetch               # Ignore fetch errors
    (--update[=]: string@none | --/update[=]: string@none)?  # Refresh the module indexes (or one ecosystem's), or don't
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path  # Use this config file
    --help(-h)                  # Print help
    ...identities: string@none  # Distributions to fetch
]

# Run Build.pm in module paths.
export extern "zef build" [
    --force                     # Ignore errors
    --force-build               # Ignore build errors
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path  # Use this config file
    --help(-h)                  # Print help
    ...paths: directory         # Module paths to build
]

# Fetch a distribution and open a shell in its directory.
export extern "zef look" [
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path  # Use this config file
    --help(-h)                  # Print help
    identity: string@none       # Distribution
]

# Update the package indexes.
export extern "zef update" [
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path  # Use this config file
    --help(-h)                  # Print help
    ...ecosystems: string@none  # Ecosystems to refresh
]

# Upgrade distributions, all of them if none is given.
export extern "zef upgrade" [
    (--fetch | --/fetch)?                                # Run or skip the fetching phase
    (--build | --/build)?                                # Run or skip the building phase
    (--test | --/test)?                                  # Run or skip the testing phase
    (--depends | --/depends)?                            # Fetch runtime dependencies, or don't
    (--build-depends | --/build-depends)?                # Fetch build dependencies, or don't
    (--test-depends | --/test-depends)?                  # Fetch test dependencies, or don't
    --force                                              # Ignore errors in every phase
    --force-resolve                                      # Ignore resolve errors
    --force-fetch                                        # Ignore fetch errors
    --force-extract                                      # Ignore extract errors
    --force-build                                        # Ignore build errors
    --force-test                                         # Ignore test errors
    --force-install                                      # Ignore install errors
    --dry                                                # Run every phase except the installation
    --serial                                             # Install each dependency before building and testing the next
    (--update[=]: string@none | --/update[=]: string@none)?  # Refresh the module indexes (or one ecosystem's), or don't
    --exclude=<identity>*: string@none                   # Exclude a dependency
    (
        --to=<repo>: string@$zef_repositories            # Repository to install to
        | --install-to=<repo>: string@$zef_repositories  # Repository to install to
    )?
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path                           # Use this config file
    --help(-h)                                           # Print help
    ...identities: string@none                           # Distributions to upgrade
]

# Search the distribution candidates for terms.
export extern "zef search" [
    (--update[=]: string@none | --/update[=]: string@none)?  # Refresh the module indexes (or one ecosystem's), or don't
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path  # Use this config file
    --help(-h)                  # Print help
    ...terms: string@none       # Search terms
]

# Show detailed distribution information.
export extern "zef info" [
    (--update[=]: string@none | --/update[=]: string@none)?  # Refresh the module indexes (or one ecosystem's), or don't
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path  # Use this config file
    --help(-h)                  # Print help
    ...terms: string@none       # Distribution
]

# Open a support URL of a distribution in the browser.
export extern "zef browse" [
    --open                                      # Open the URL in a browser
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path                  # Use this config file
    --help(-h)                                  # Print help
    identity: string@none                       # Distribution
    type?: string@[bugtracker homepage source]  # Support URL to browse
]

# List the known distributions, or the installed ones.
export extern "zef list" [
    (--update[=]: string@none | --/update[=]: string@none)?  # Refresh the module indexes (or one ecosystem's), or don't
    --installed(-i)                            # Only list installed distributions
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path                 # Use this config file
    --help(-h)                                 # Print help
    ...repositories: string@$zef_repositories  # Repositories to list
]

# List every dependency of a distribution, direct and transitive.
export extern "zef depends" [
    (--depends | --/depends)?              # Include runtime dependencies, or don't
    (--build-depends | --/build-depends)?  # Include build dependencies, or don't
    (--test-depends | --/test-depends)?    # Include test dependencies, or don't
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path             # Use this config file
    --help(-h)                             # Print help
    identity: string@none                  # Distribution
]

# List the distributions that depend directly on a distribution.
export extern "zef rdepends" [
    (--depends | --/depends)?              # Include runtime dependencies, or don't
    (--build-depends | --/build-depends)?  # Include build dependencies, or don't
    (--test-depends | --/test-depends)?    # Include test dependencies, or don't
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path             # Use this config file
    --help(-h)                             # Print help
    identity: string@none                  # Distribution
]

# Look up installed modules by short name, name-path or sha1.
export extern "zef locate" [
    --sha1                      # Treat the argument as a sha1
    --confirm                   # Confirm the result
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path  # Use this config file
    --help(-h)                  # Print help
    identity: string@none       # Module short name, name-path or sha1
]

# Smoke-test the available modules.
export extern "zef smoke" [
    (--fetch | --/fetch)?                                # Run or skip the fetching phase
    (--build | --/build)?                                # Run or skip the building phase
    (--test | --/test)?                                  # Run or skip the testing phase
    (--depends | --/depends)?                            # Fetch runtime dependencies, or don't
    (--build-depends | --/build-depends)?                # Fetch build dependencies, or don't
    (--test-depends | --/test-depends)?                  # Fetch test dependencies, or don't
    --force                                              # Ignore errors in every phase
    --force-resolve                                      # Ignore resolve errors
    --force-fetch                                        # Ignore fetch errors
    --force-extract                                      # Ignore extract errors
    --force-build                                        # Ignore build errors
    --force-test                                         # Ignore test errors
    --force-install                                      # Ignore install errors
    --dry                                                # Run every phase except the installation
    --serial                                             # Install each dependency before building and testing the next
    (--update[=]: string@none | --/update[=]: string@none)?  # Refresh the module indexes (or one ecosystem's), or don't
    --exclude=<identity>*: string@none                   # Exclude a dependency
    (
        --to=<repo>: string@$zef_repositories            # Repository to install to
        | --install-to=<repo>: string@$zef_repositories  # Repository to install to
    )?
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path                           # Use this config file
    --help(-h)                                           # Print help
    ...identities: string@none                           # Distributions to smoke-test
]

# Delete a config path or a repository prefix.
export extern "zef nuke" [
    (--error | --warn | --info | --verbose | --debug | --quiet)?  # Verbosity
    --config-path=<file>: path  # Use this config file
    --help(-h)                  # Print help
    ...targets: string@[TempDir StoreDir RootDir home site vendor]  # Config path names or repository names
]
