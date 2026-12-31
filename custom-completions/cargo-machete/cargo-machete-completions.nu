# Completions for cargo-machete, which finds unused dependencies (`cargo machete`), in the
# completion language.

# Options of `cargo machete`
type cargo-machete-flags = (
    --with-metadata  # Use `cargo metadata` to resolve renamed dependencies
    --skip-target-dir  # Skip anything inside a `target/` directory
    --fix  # Remove the unused dependencies from the Cargo.toml files
    --no-ignore  # Also scan the files .gitignore and .ignore exclude
    --version  # Print the version
    --help  # Print help
)

# Find the unused dependencies of the crates in some directories.
export extern "cargo machete" [
    ...paths: directory  # Directories to scan (default: the current one)
    ...cargo-machete-flags
]

# Find the unused dependencies of the crates in some directories.
export extern cargo-machete [
    ...paths: directory  # Directories to scan (default: the current one)
    ...cargo-machete-flags
]
