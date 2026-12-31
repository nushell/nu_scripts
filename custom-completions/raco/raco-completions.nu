# Completions for raco, the Racket command-line tool and package/build driver.
#
# Modeled directly from racket/collects/raco/, racket/collects/pkg/main.rkt,
# racket/collects/setup/setup-cmdline.rkt, racket/collects/setup/commands/link.rkt,
# and pkgs/compiler-lib/compiler/commands/*.rkt.

const RACO_PKG_TYPES = {
    file: "Local package archive file (.zip, .tgz, .plt)"
    dir: "Local package directory"
    file-url: "Remote URL to a package archive file"
    dir-url: "Remote URL to a unpacked package directory"
    git: "Git repository URL"
    git-url: "Explicit Git repository URL"
    github: "GitHub repository URL or github:// spec"
    name: "Package name resolved via configured catalogs"
}

const RACO_PKG_DEPS = {
    fail: "Cancel operation if dependencies are not installed"
    force: "Continue despite missing dependencies"
    search-ask: "Search catalogs and prompt before installing deps"
    search-auto: "Search catalogs and auto-install missing deps"
}

const RACO_PKG_SCOPES = {
    installation: "Shared across all users of the Racket installation"
    user: "User-specific for the active Racket version/name"
}

const RACO_PKG_MULTI_CLONE = {
    fail: "Abort when repository has multiple linked clones"
    force: "Proceed across multiple clones without converting"
    convert: "Convert shared clones automatically"
    ask: "Prompt interactively on multiple clones"
}

const RACO_PKG_PULL = {
    ff-only: "Fast-forward git pull only (default)"
    try: "Attempt merge git pull"
    rebase: "Rebase local commits on git pull"
}

const RACO_PKG_FORMATS = {
    zip: "ZIP archive format (default)"
    tgz: "Gzipped tar archive (.tgz)"
    plt: "Racket .plt installation archive"
    dir: "Unpacked directory copy"
}

const RACO_PKG_FAIL_MODES = {
    fail: "Abort immediately on package download failure (default)"
    skip: "Skip failed package and continue with exit 0"
    continue: "Continue archiving and exit with status 5 at end"
}

const RACO_PKG_CONFIG_KEYS = {
    catalogs: "List of package catalog URLs or paths"
    default-scope: "Default package installation scope"
    name: "Installation name used for user-scoped packages"
    download-cache-dir: "Directory path for package download cache"
    download-cache-max-files: "Maximum cached files in download cache"
    download-cache-max-bytes: "Maximum total bytes in download cache"
    git-checkout-credentials: "Credentials for HTTPS Git checkouts"
    trash-max-packages: "Maximum old packages kept in trash folder"
    trash-max-seconds: "Maximum retention age in seconds for trash"
    network-retries: "Number of retry attempts for network fetches"
    doc-open-url: "Base URL for raco docs browser documentation"
}

const RACO_HELP_TOPICS = {
    setup: "Install and build libraries and documentation"
    pkg: "Manage installed Racket packages and catalogs"
    make: "Compile Racket source files to bytecode (.zo)"
    exe: "Create a standalone executable from a Racket module"
    distribute: "Prepare executables and shared files for distribution"
    demodularize: "Flatten a module graph into a single whole-program zo"
    decompile: "Decompile compiled .zo bytecode files"
    test: "Run test submodules across files, collections, or packages"
    expand: "Macro-expand a Racket source file and pretty-print"
    read: "Read and pretty-print Racket datum/syntax from source"
    pack: "Pack files or collections into a .plt archive"
    unpack: "Unpack files or collections from a .plt archive"
    link: "Manage library collection link directories"
    docs: "Search and open Racket HTML documentation"
    scribble: "Render Scribble (.scrbl) documentation files"
    ctool: "Compile and link C extensions for Racket"
}

# Parse custom raco subcommands declared via `(define raco-commands ...)` in local info.rkt.
@refresh --watch [info.rkt]
def raco-local-commands []: nothing -> table<value: string, description: string> {
    try {
        if ("info.rkt" | path exists) {
            let raw = (open --raw info.rkt)
            if ($raw | str contains "raco-commands") {
                $raw
                | parse --regex '\(\s*"(?<value>[A-Za-z0-9_+-]+)"\s+[^\s")]+\s+"(?<description>[^"]+)"'
                | uniq-by value
            } else { [] }
        } else { [] }
    } catch { [] }
}

# Shared scope selection flags across raco pkg commands.
type raco-pkg-scope-flags = (
    (
        --scope: string@$RACO_PKG_SCOPES                                    # Select package installation scope
        | --installation(-i)                                                # Shorthand for --scope installation
        | --user(-u)                                                        # Shorthand for --scope user
        | --scope-dir: directory                                            # Use explicit directory as package scope
    )?
)

# Shared raco setup job, dry-run, trash, and quiet flags on raco pkg commands.
type raco-pkg-job-flags = (
    --dry-run                                                               # Report planned package changes without modifying disk
    --no-setup                                                              # Skip running raco setup after package changes
    --no-docs(-D)                                                           # Skip compiling .scrbl files and building docs
    --recompile-only                                                        # Expect prebuilt machine-independent bytecode
    --recompile-cache: directory                                            # Cache recompiled modules in directory
    --jobs(-j): int                                                         # Number of parallel raco setup worker jobs
    --batch                                                                 # Disable interactive prompts
    --quiet(-q)                                                             # Suppress status and progress output
)

# Shared conflict, checksum, strip, and cache force flags on raco pkg install/update/migrate.
type raco-pkg-force-flags = (
    --all-platforms                                                         # Follow package dependencies for all OS platforms
    --force                                                                 # Ignore package and module conflicts
    --force-strip                                                           # Ignore package strip-mode mismatches
    --ignore-checksums                                                      # Skip verifying package archive checksums
    --strict-doc-conflicts                                                  # Check doc-name conflicts even in user scope
    --no-cache                                                              # Bypass local package download cache
)

# Shared bundle strip mode flags on raco pkg create and catalog-archive.
type raco-pkg-bundle-flags = (
    (
        --as-is                                                             # Bundle package directory as-is (default)
        | --source                                                          # Bundle source files only without compiled code
        | --binary                                                          # Bundle compiled bytecode and rendered docs only
        | --binary-lib                                                      # Bundle compiled bytecode without sources or docs
        | --built                                                           # Bundle sources, compiled bytecode, and docs
    )?
)

# Racket command-line tool driver for compilation, packages, testing, and docs.
export extern raco [
    --help(-h)                                                              # Show available raco commands and help
    custom_cmd?: string@raco-local-commands                                 # Custom raco command from local info.rkt
    ...args: string                                                         # Arguments forwarded to custom raco command
]

# Show help for raco or a specific raco subcommand.
export extern "raco help" [
    command?: string@$RACO_HELP_TOPICS | string@raco-local-commands | string # Subcommand name to display help for
]

# Manage installed Racket packages, dependencies, and catalogs.
export extern "raco pkg" [
    --help(-h)                                                              # Print raco pkg help
]

# Install Racket packages from names, URLs, archives, directories, or Git repos.
@example "Install a package, automatically installing dependencies" "raco pkg install --auto <package_source>"
export extern "raco pkg install" [
    --type(-t): string@$RACO_PKG_TYPES                                      # Explicit package source type override
    --name(-n): string                                                      # Explicit package name (single source only)
    --checksum: string                                                      # Expected or pinned package checksum
    (
        --deps: string@$RACO_PKG_DEPS                                       # Policy for uninstalled dependencies
        | --auto                                                            # Shorthand for --deps search-auto
    )?
    --update-deps                                                           # Also update already-installed dependencies
    --ignore-implies                                                        # Treat implies entries like ordinary dependencies
    --adjacent-deps                                                         # Check sibling directories before catalogs
    (
        --link                                                              # Link local directory package in place
        | --static-link                                                     # Link directory promising collections won't change
        | --copy                                                            # Copy directory source instead of linking
        | --clone: directory                                                # Clone Git/GitHub package into directory and link
        | --attach                                                          # Attach directory already staged inside scope
        | --source                                                          # Strip built artifacts before installing
        | --binary                                                          # Strip source files before installing
        | --binary-lib                                                      # Strip sources and docs before installing
    )?
    ...raco-pkg-scope-flags
    --catalog*: string                                                      # Override package catalog URL or directory
    --skip-installed                                                        # Skip any package source already installed
    --pkgs                                                                  # Do not link current directory when args empty
    --no-promote                                                            # Mark installed packages as auto-installed
    ...raco-pkg-force-flags
    --multi-clone: string@$RACO_PKG_MULTI_CLONE                             # Policy when multiple repo clones share a source
    --pull: string@$RACO_PKG_PULL                                           # Git pull mode for cloned repositories
    --destdir: directory                                                    # Stage installation into directory
    ...raco-pkg-job-flags
    --no-trash                                                              # Delete replaced packages instead of using trash
    --fail-fast                                                             # Stop raco setup on the first error encountered
    --help(-h)                                                              # Print raco pkg install help
    ...pkg_sources: path | string                                           # Package names, directories, archives, or URLs
]

# Update installed Racket packages and optionally their dependencies.
export extern "raco pkg update" [
    --all(-a)                                                               # Update all installed packages in scope
    --lookup                                                                # Look up named packages in catalogs
    --type(-t): string@$RACO_PKG_TYPES                                      # Explicit package source type override
    --name(-n): string                                                      # Explicit package name override
    --checksum: string                                                      # Expected or target checksum
    (
        --deps: string@$RACO_PKG_DEPS                                       # Policy for uninstalled dependencies
        | --auto                                                            # Shorthand for --deps search-auto --update-deps
    )?
    --update-deps                                                           # Also update transitive dependencies
    --ignore-implies                                                        # Treat implies entries like ordinary dependencies
    (
        --link                                                              # Link local directory package in place
        | --static-link                                                     # Link directory promising collections won't change
        | --copy                                                            # Copy directory source instead of linking
        | --clone: directory                                                # Clone Git/GitHub source to directory and link
        | --unclone                                                         # Convert cloned git link back to catalog install
        | --source                                                          # Strip built artifacts before installing
        | --binary                                                          # Strip source files before installing
        | --binary-lib                                                      # Strip sources and docs before installing
    )?
    ...raco-pkg-scope-flags
    --catalog*: string                                                      # Override package catalog URL or directory
    --skip-uninstalled                                                      # Skip named packages that are not installed
    ...raco-pkg-force-flags
    --multi-clone: string@$RACO_PKG_MULTI_CLONE                             # Policy when multiple repo clones share a source
    --pull: string@$RACO_PKG_PULL                                           # Git pull mode for cloned repositories
    ...raco-pkg-job-flags
    --no-trash                                                              # Delete old package versions instead of trashing
    --help(-h)                                                              # Print raco pkg update help
    ...pkg_sources: path | string                                           # Installed package names or new package sources
]

# Uninstall installed Racket packages from the selected scope.
export extern "raco pkg uninstall(remove)" [
    --demote                                                                # Demote package to auto-installed instead of removing
    --force                                                                 # Uninstall even when other packages depend on it
    --auto                                                                  # Also remove orphaned auto-installed packages
    ...raco-pkg-scope-flags
    ...raco-pkg-job-flags
    --no-trash                                                              # Permanently delete instead of moving to trash
    --help(-h)                                                              # Print raco pkg uninstall help
    (...pkgs: string)+                                                      # Installed package names to remove
]

# Populate a new directory with stub files for a Racket package.
export extern "raco pkg new" [
    --help(-h)                                                              # Print raco pkg new help
    pkg: path                                                               # Directory/package name to scaffold
]

# Show installed Racket packages, checksums, and installation scopes.
export extern "raco pkg show" [
    --all(-a)                                                               # Include auto-installed dependency packages
    --long(-l)                                                              # Print full untruncated column values
    --full-checksum                                                         # Print complete commit/archive checksums
    --rx                                                                    # Interpret package arguments as regexes
    --dir(-d)                                                               # Show filesystem installation directory
    (
        --scope: string@$RACO_PKG_SCOPES                                    # Filter by package installation scope
        | --installation(-i)                                                # Show installation-scoped packages only
        | --user(-u)                                                        # Show user-scoped packages only
        | --scope-dir: directory                                            # Show packages in explicit scope directory
        | --version(-v): string                                             # Show user-scoped packages for Racket version
    )?
    --help(-h)                                                              # Print raco pkg show help
    ...pkgs: string                                                         # Optional package names or regex patterns
]

# Migrate user-installed packages from a previous Racket version/name.
export extern "raco pkg migrate" [
    (
        --deps: string@$RACO_PKG_DEPS                                       # Policy for uninstalled dependencies
        | --auto                                                            # Shorthand for --deps search-auto
    )?
    (
        --source                                                            # Strip built artifacts before installing
        | --binary                                                          # Strip source files before installing
        | --binary-lib                                                      # Strip sources and docs before installing
    )?
    ...raco-pkg-scope-flags
    --catalog*: string                                                      # Override package catalog URL or directory
    ...raco-pkg-force-flags
    ...raco-pkg-job-flags
    --help(-h)                                                              # Print raco pkg migrate help
    from_version?: string                                                   # Source Racket installation version/name
]

# Bundle a package archive or manifest from a directory or installed package.
export extern "raco pkg create" [
    (
        --from-dir                                                          # Treat target arguments as directories (default)
        | --from-install                                                    # Treat target arguments as installed package names
    )?
    (
        --format: string@$RACO_PKG_FORMATS                                  # Archive format
        | --manifest                                                        # Write MANIFEST file instead of archive
    )?
    ...raco-pkg-bundle-flags
    --original: string                                                      # Record original package source string
    --dest: directory                                                       # Destination directory for generated bundle
    --adjacent-deps                                                         # Also bundle adjacent sibling dependencies
    --quiet(-q)                                                             # Suppress progress output
    --help(-h)                                                              # Print raco pkg create help
    ...sources: path | string                                               # Directories or installed package names
]

# View or modify raco pkg configuration settings.
export extern "raco pkg config" [
    --set                                                                   # Set configuration key to provided value(s)
    ...raco-pkg-scope-flags
    --help(-h)                                                              # Print raco pkg config help
    key?: string@$RACO_PKG_CONFIG_KEYS | string                             # Configuration key name
    ...vals: string                                                         # Values to assign when --set is given
]

# Search configured package catalogs for matching terms.
export extern "raco pkg search" [
    --catalog*: string                                                      # Override package catalog URL or directory
    --help(-h)                                                              # Print raco pkg search help
    ...terms: string                                                        # Search terms
]

# Display detailed package metadata reported by package catalogs.
export extern "raco pkg catalog-show" [
    --catalog*: string                                                      # Override package catalog URL or directory
    --all                                                                   # Show metadata for all packages in catalog
    --only-names                                                            # Print package names only
    --modules                                                               # List modules implemented by each package
    --version(-v): string                                                   # Query catalog as seen by Racket version
    --help(-h)                                                              # Print raco pkg catalog-show help
    ...pkg_names: string                                                    # Package names to query
]

# Copy or merge package catalogs into a local directory or SQLite catalog.
export extern "raco pkg catalog-copy" [
    --from-config                                                           # Append currently configured catalogs as sources
    (
        --force                                                             # Replace existing destination catalog
        | --merge                                                           # Merge entries into existing destination catalog
    )?
    --override                                                              # Prefer new source entries when merging
    --relative                                                              # Record relative package source paths
    --version(-v): string                                                   # Filter entries for specific Racket version
    --help(-h)                                                              # Print raco pkg catalog-copy help
    (...catalogs: path | string)+                                           # Source catalog(s) followed by destination
]

# Archive a catalog together with downloaded package archives.
export extern "raco pkg catalog-archive" [
    --from-config                                                           # Include currently configured catalogs
    --state: path                                                           # SQLite state file tracking archived packages
    --version(-v): string                                                   # Archive packages for specific Racket version
    --relative                                                              # Use relative paths in generated catalog
    --pkg-fail: string@$RACO_PKG_FAIL_MODES                                 # Failure handling mode for package downloads
    --include*: string                                                      # Include specific package in archived catalog
    --include-deps                                                          # Include transitive dependencies of included pkgs
    --include-deps-platform: (sys: string, subpath: path)                   # Include dependencies for specific platform
    --exclude*: string                                                      # Exclude named package from archived catalog
    ...raco-pkg-bundle-flags
    --fast-file-copy                                                        # Copy local file packages verbatim
    --quiet(-q)                                                             # Suppress progress output
    --help(-h)                                                              # Print raco pkg catalog-archive help
    dest_dir: directory                                                     # Destination archive directory
    ...src_catalogs: path | string                                          # Source catalog URLs or paths
]

# Create a catalog directory from currently installed packages.
export extern "raco pkg archive" [
    --include-deps                                                          # Include dependencies of specified packages
    --exclude*: string                                                      # Exclude named package from archive
    --relative                                                              # Use relative paths in catalog entries
    --quiet(-q)                                                             # Suppress progress output
    --help(-h)                                                              # Print raco pkg archive help
    dest_dir: directory                                                     # Destination catalog directory
    (...pkgs: string)+                                                      # Installed packages to archive
]

# Empty or list old package installations in the package trash directory.
export extern "raco pkg empty-trash" [
    ...raco-pkg-scope-flags
    --list(-l)                                                              # List trash contents without deleting
    --quiet(-q)                                                             # Suppress output
    --help(-h)                                                              # Print raco pkg empty-trash help
]

# Install and build Racket collections, bytecode, launchers, and documentation.
@example "Build (or rebuild) bytecode, documentation, executables, and metadata indexes for collections" "raco setup <collection1> <collection2>"
export extern "raco setup" [
    --only                                                                  # Set up only explicitly specified collections/pkgs
    -l*: ...string                                                          # Set up specific named collections
    --pkgs*: ...string                                                      # Set up specific named packages
    -P*: (owner: string, package_name: string, maj: int, min: int)          # Set up specific PLaneT package spec
    --doc-index                                                             # Rebuild global documentation search index
    --tidy                                                                  # Remove stale references outside specified targets
    --clean(-c)                                                             # Delete compiled .zo files before setup
    --fast-clean                                                            # Non-bootstrapping fast clean of compiled files
    --no-zo(-n)                                                             # Skip generating compiled .zo bytecode files
    --trust-zos                                                             # Trust timestamps on existing .zo files
    --recompile-only                                                        # Fail if compilation must fall back to source
    --recompile-cache: directory                                            # Cache recompiled bytecode in directory
    --sync-docs-only                                                        # Sync documentation paths without rendering
    --no-launcher(-x)                                                       # Skip generating executable launcher programs
    --no-foreign-libs(-F)                                                   # Skip installing foreign shared libraries
    --only-foreign-libs                                                     # Install foreign libraries only
    --no-install(-i)                                                        # Skip collection pre-installer hooks
    --no-post-install(-I)                                                   # Skip collection post-installer hooks
    --no-info-domain(-d)                                                    # Skip updating info-domain cache files
    --no-docs(-D)                                                           # Skip compiling Scribble documentation
    --only-extra-docs                                                       # Build only requested PDF/Markdown outputs
    --doc-pdf: directory                                                    # Render PDF documentation via LaTeX into dir
    --doc-xelatex: directory                                                # Render PDF documentation via XeLaTeX into dir
    --doc-typst-pdf: directory                                              # Render PDF documentation via Typst into dir
    --doc-markdown: directory                                               # Render Markdown documentation into dir
    --no-pkg-deps(-K)                                                       # Skip checking package dependency declarations
    --check-pkg-deps                                                        # Verify package dependencies for collections
    --fix-pkg-deps                                                          # Automatically repair missing package deps
    --unused-pkg-deps                                                       # Report unused package dependencies
    --chain: (path: path, dir: directory)                                   # Chain continuation module path and dir
    --boot: (path: path, dir: directory)                                    # Boot continuation using compiled files in dir
    --no-user(-U)                                                           # Skip user-specific collections and PLaneT
    --no-planet                                                             # Skip setting up PLaneT packages
    --avoid-main                                                            # Avoid writing files in main installation
    --force-user-docs                                                       # Build user-specific docs even if main exists
    --jobs(-j --workers): int                                               # Number of parallel build workers
    (
        --places                                                            # Run parallel workers using Racket places
        | --processes                                                       # Run parallel workers using OS processes
    )?
    --quiet(-q)                                                             # Suppress status and progress messages
    --verbose(-v)                                                           # Print compiled file names and info messages
    --make-verbose(-m)                                                      # Show make and compiler progress messages
    --compile-verbose(-r)                                                   # Show detailed compiler diagnostic messages
    --mode: string                                                          # Select compilation mode (e.g. errortrace)
    --fail-fast                                                             # Break immediately on first setup error
    --error-out: path                                                       # Write continuable errors to file and exit 0
    --error-in: path                                                        # Read previous error report from file
    --pause(-p)                                                             # Pause before exiting if errors occurred
    -A*: ...path                                                            # Unpack and install .plt archive files
    --force                                                                 # Treat .plt version mismatches as warnings
    --all-users(-a)                                                         # Install .plt archives into main installation
    --help(-h)                                                              # Print raco setup help
    ...collections: string                                                  # Optional collection names to set up
]

# Manage library collection directory links.
export extern "raco link" [
    --list(-l)                                                              # Display link table after applying changes
    (
        --name(-n): string                                                  # Single collection name to add or remove
        | --root(-d)                                                        # Treat each directory as a collection root
        | --static-root(-D)                                                 # Treat directory as static collection root
    )?
    --version-regexp(-x): string                                            # Restrict link to Racket versions matching regex
    --remove(-r)                                                            # Remove links matching specified directories
    (
        --user(-u)                                                          # Modify or list user-specific collection links
        | --installation(-i)                                                # Modify or list installation-wide links
        | --file(-f): path                                                  # Use explicit links.rktd file
    )?
    --version(-v): string                                                   # Target specific Racket version for user links
    --repair                                                                # Repair corrupted entries in links file
    --help(-h)                                                              # Print raco link help
    ...dirs: directory                                                      # Collection directories to link or unlink
]

# Compile Racket source files to up-to-date .zo bytecode.
export extern "raco make" [
    -l*: string                                                             # Compile collection-based module path
    -j: int                                                                 # Compile using up to N parallel tasks
    --disable-inline                                                        # Disable procedure inlining during compilation
    --disable-constant                                                      # Disable enforcement of module constants
    --no-deps                                                               # Compile target files without checking imports
    --prefix(-p): path                                                      # Elaboration-time prefix file for --no-deps
    --no-prim                                                               # Do not assume scheme bindings with --no-deps
    -v                                                                      # Enable verbose compilation output
    --vv                                                                    # Enable very verbose compilation output
    --help(-h)                                                              # Print raco make help
    ...files: path                                                          # Racket source files to compile
]

# Create a standalone executable from a Racket source module.
export extern "raco exe" [
    -o: path                                                                # Output executable file path
    --gui                                                                   # Generate a GUI executable (GRacket base)
    --launcher(-l)                                                          # Generate a thin launcher script/binary
    --embed-dlls                                                            # Embed runtime DLLs on Windows
    --config-path: path                                                     # Set embedded configuration directory path
    --collects-path: path                                                   # Set embedded main collects path
    --collects-dest: directory                                              # Write embedded collection files to directory
    --ico: path                                                             # Set Windows .ico icon file
    --icns: path                                                            # Set macOS .icns icon file
    --orig-exe                                                              # Embed into original Racket binary instead of stub
    (
        --3m                                                                # Build executable using BC 3m runtime variant
        | --cgc                                                             # Build executable using BC CGC runtime variant
        | --cs                                                              # Build executable using Chez Scheme (CS) variant
    )?
    "++lib"*: string                                                        # Embed extra collection library module
    "++lang"*: string                                                       # Embed runtime reader support for #lang
    "++named-lib"*: (prefix: string, lib: string)                           # Embed library module under prefix
    "++named-file"*: (prefix: string, file: path)                           # Embed arbitrary data file under prefix
    "++aux"*: path                                                          # Attach auxiliary metadata file by extension
    "++exf"*: string                                                        # Add command-line flag embedded in executable
    --exf*: string                                                          # Remove embedded command-line flag
    --exf-clear                                                             # Clear all embedded command-line flags
    --exf-show                                                              # Show embedded command-line flags
    -v                                                                      # Verbose mode
    --vv                                                                    # Very verbose mode
    --help(-h)                                                              # Print raco exe help
    source_file: path                                                       # Entry Racket module file
]

# Assemble standalone executable(s) and runtime libraries into a distribution directory.
export extern "raco distribute" [
    --collects-path: path                                                   # Relative path to main collects inside dist
    "++collects-copy"*: directory                                           # Copy extra collection directory contents
    -v                                                                      # Verbose mode
    --help(-h)                                                              # Print raco distribute help
    dest_dir: directory                                                     # Target distribution directory
    (...executables: path)+                                                 # Executables created by raco exe
]

# Flatten a Racket module and its dependencies into a single whole-program module.
export extern "raco demodularize(demod)" [
    -o: path                                                                # Output demodularized .zo file path
    --exclude-modules(-e)*: string                                          # Keep specified module external
    --work(-w): directory                                                   # Cache intermediate compiled files in directory
    --garbage-collect(-g)                                                   # Prune unused definitions aggressively
    --recompile(-r)                                                         # Recompile output bytecode after merging
    --compile-any(-M)                                                       # Emit machine-independent demodularized zo
    -v                                                                      # Verbose mode
    --help(-h)                                                              # Print raco demodularize help
    source_file: path                                                       # Root Racket module file to flatten
]

# Decompile Racket source or compiled .zo bytecode files.
export extern "raco decompile" [
    --force                                                                 # Ignore timestamp mismatch on .zo file
    --columns(-n): int                                                      # Pretty-print output width in columns
    --linklet                                                               # Decompile at low-level linklet representation
    --no-disassemble                                                        # Do not disassemble native CS machine code
    --no-syntax                                                             # Omit decompilation of syntax objects
    --partial-fasl                                                          # Show detailed FASL serialization structure
    --help(-h)                                                              # Print raco decompile help
    (...files: path)+                                                       # Source or .zo bytecode files
]

# Run tests across Racket files, directories, collections, or packages.
@example "Run tests in files" "raco test <path_to_tests1_rkt> <path_to_tests2_rkt>"
export extern "raco test" [
    (
        --collection(-c)                                                    # Interpret arguments as collection paths
        | --lib(-l)                                                         # Interpret arguments as module library paths
        | --package(-p)                                                     # Interpret arguments as installed package names
        | --modules(-m)                                                     # Interpret arguments as file module paths
    )?
    --drdr                                                                  # Configure defaults mimicking DrDr CI runner
    --submodule(-s)*: string                                                # Test submodule name to run (default 'test')
    "++arg"*: string                                                        # Pass single argument to tested program
    "++args"*: string                                                       # Pass whitespace-split arguments to program
    (
        --run-if-absent(-r)                                                 # Require top-level module if submodule absent
        | --no-run-if-absent(-x)                                            # Skip file when named submodule is absent
    )?
    --first-avail                                                           # Run only the first available named submodule
    --configure-runtime                                                     # Configure language runtime before running test
    (
        --direct                                                            # Run tests directly in current Racket process
        | --process                                                         # Isolate each test in a separate OS process
        | --place                                                           # Isolate each test in a separate Racket place
    )?
    --jobs(-j): int                                                         # Run up to N tests in parallel
    --timeout: number                                                       # Per-test timeout in seconds
    --fresh-user                                                            # Run each test with fresh PLTUSERHOME directory
    --empty-stdin                                                           # Provide EOF immediately on standard input
    --quiet-program(-Q)                                                     # Suppress program stdout/stderr unless failing
    --check-stderr(-e)                                                      # Treat any output on stderr as test failure
    --deps                                                                  # Also test reverse/forward package dependencies
    (
        --errortrace                                                        # Enable errortrace stack instrumentation
        | --make(-y)                                                        # Enable automatic bytecode compilation before run
    )?
    "++ignore-stderr"*: string                                              # Ignore stderr lines matching regex pattern
    --quiet(-q)                                                             # Suppress file-by-file progress output
    --heartbeat                                                             # Periodically report still-running tests
    --table(-t)                                                             # Print summary timing and count table
    --output(-o): path                                                      # Write test log output to file
    --help(-h)                                                              # Print raco test help
    ...targets: path | string                                               # Files, directories, collections, or packages
]

# Macro-expand a Racket source file and pretty-print the expanded form.
export extern "raco expand" [
    --columns(-n): int                                                      # Pretty-print width in columns
    --help(-h)                                                              # Print raco expand help
    (...files: path)+                                                       # Racket source files to expand
]

# Read and pretty-print datum forms from Racket source files.
export extern "raco read" [
    --columns(-n): int                                                      # Pretty-print width in columns
    --help(-h)                                                              # Print raco read help
    (...files: path)+                                                       # Racket source files to read
]

# Pack files or collections into a .plt distribution archive.
export extern "raco pack" [
    --collect                                                               # Treat arguments as collection names
    --plt-name: string                                                      # Descriptive title stored in .plt archive
    --replace                                                               # Allow unpacked files to overwrite existing
    --at-plt                                                                # Make paths relative to user addon directory
    (
        --all-users                                                         # Unpack into main installation when writable
        | --force-all-users                                                 # Require main installation when unpacking
    )?
    --include-compiled                                                      # Include compiled/ .zo directories in archive
    "++setup"*: string                                                      # Run raco setup on collection after unpack
    -v                                                                      # Verbose mode
    --help(-h)                                                              # Print raco pack help
    dest_file: path                                                         # Output .plt archive file
    (...paths: path | string)+                                              # Files, directories, or collections to pack
]

# Unpack files or collections from a .plt archive.
export extern "raco unpack" [
    --list(-l)                                                              # List archive contents without unpacking
    --config(-c)                                                            # Show archive configuration metadata
    --force(-f)                                                             # Overwrite existing files during unpack
    --help(-h)                                                              # Print raco unpack help
    (...archives: path)+                                                    # .plt archive files to unpack
]

# Search and open Racket HTML documentation in a web browser.
@example "Search local documentation" "raco docs <search_terms>"
export extern "raco docs(doc)" [
    --help(-h)                                                              # Print raco docs help
    ...queries: string                                                      # Search terms or binding identifiers
]

# Render Scribble (.scrbl) documentation into HTML, LaTeX, PDF, Markdown, or text.
export extern "raco scribble" [
    (
        --html                                                              # Render single-page HTML output (default)
        | --htmls                                                           # Render multi-page HTML directory output
        | --latex                                                           # Render LaTeX (.tex) source output
        | --pdf                                                             # Render PDF output via pdflatex
        | --xelatex                                                         # Render PDF output via xelatex
        | --dvipdf                                                          # Render PDF output via latex + dvipdf
        | --markdown                                                        # Render Markdown (.md) output
        | --text                                                            # Render plain-text output
    )?
    --dest: directory                                                       # Output directory for rendered files
    --dest-name: string                                                     # Base filename for rendered document
    --dest-base: path                                                       # Prefix path for auxiliary output files
    "++style"*: path                                                        # Add supplementary style file (.css / .tex)
    --style: path                                                           # Replace main style file
    --prefix: path                                                          # Replace document prefix file
    "++xref-in"*: (module_path: string, proc_id: string)                    # Load cross-reference database via module/proc
    --xref-in*: path                                                        # Load serialized cross-reference file (.sxref)
    --xref-out: path                                                        # Save serialized cross-reference file (.sxref)
    --info-in*: path                                                        # Load cross-reference info from file
    --info-out: path                                                        # Write cross-reference info to file
    --redirect: string                                                      # Base URL for external documentation links
    --redirect-main: string                                                 # Base URL for main installation doc links
    --quiet(-q)                                                             # Suppress rendering status output
    --help(-h)                                                              # Print raco scribble help
    (...files: path)+                                                       # Scribble (.scrbl) input files
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
