# Completions for cargo-cache, which shows and cleans what cargo keeps in $CARGO_HOME, in the
# completion language. Load with `use cargo-cache-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_CACHE_DIRS = {
    git-db: "Bare clones of git dependencies (git/db)"
    git-repos: "Checkouts of git dependencies (git/checkouts)"
    registry-sources: "Extracted crate sources (registry/src)"
    registry-crate-cache: "Downloaded .crate files (registry/cache)"
    registry-index: "Registry indexes (registry/index)"
    registry: "All of the registry caches"
    all: "Everything"
}

const CARGO_CACHE_UNITS = {
    B: "Bytes"
    K: "Kilobytes"
    M: "Megabytes"
    G: "Gigabytes"
    T: "Terabytes"
}

# --- cargo cache ----------------------------------------------------------------------------------

# Show the size of $CARGO_HOME's caches, or clean them.
@requires [--remove-if-older-than --remove-if-younger-than] [--remove-dir]
export extern "cargo cache" [
    --autoclean(-a)  # Remove extracted sources and git checkouts
    --autoclean-expensive(-e)  # Same as --autoclean, and recompress the git repositories
    --fsck(-f)  # Check the cached git repositories with git fsck
    --gc(-g)  # Recompress the cached git repositories with git gc
    --info(-i)  # Describe each cache directory and what is safe to delete
    --keep-duplicate-crates(-k): int  # Keep only this many versions of each crate
    --list-dirs(-l)  # Print the cache directories
    --dry-run(-n)  # Show what would be removed
    --remove-dir(-r): list<string@$CARGO_CACHE_DIRS>  # Remove these cache directories
    --remove-if-older-than(-o): string  # With --remove-dir, only what is older than this date or time
    --remove-if-younger-than(-y): string  # With --remove-dir, only what is younger than this date or time
    --top-cache-items(-t): int  # List the largest items of each cache
    --debug  # Print timings and statistics
    --help(-h)  # Print help
    --version(-V)  # Print the version
]

# Find cached crates by name or regex.
export extern "cargo cache query(q)" [
    query: string  # Name or regex of the crates
    --sort-by(-s): string@[name size]  # Sort by name or size
    --human-readable  # Print sizes in human-readable units
    --help(-h)  # Print help
]

# Show the size of the target directory of this project.
export extern "cargo cache local(l)" [
    --help(-h)  # Print help
]

# Show the size of the caches of each registry.
export extern "cargo cache registry(r registries)" [
    --help(-h)  # Print help
]

# Show the size of the sccache cache.
export extern "cargo cache sccache(sc)" [
    --help(-h)  # Print help
]

# Remove the oldest items until the caches are this small.
export extern "cargo cache trim" [
    --limit(-l): [size: int unit: string@$CARGO_CACHE_UNITS]  # The size to trim to, as 500M or 5G
    --dry-run(-n)  # Show what would be removed
    --help(-h)  # Print help
]

# Remove the crates that no dependency of this project uses.
export extern "cargo cache clean-unref" [
    --manifest-path: path  # Cargo.toml of the project
    --dry-run(-n)  # Show what would be removed
    --help(-h)  # Print help
]

# Show the size of the installed toolchains.
export extern "cargo cache toolchain" [
    --help(-h)  # Print help
]

# Check the cached .crate files against their extracted sources.
export extern "cargo cache verify" [
    --clean-corrupted(-c)  # Remove the sources that don't match
    --dry-run(-n)  # Show what would be removed
    --help(-h)  # Print help
]
