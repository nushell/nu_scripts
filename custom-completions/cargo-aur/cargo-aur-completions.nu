# Completions for cargo-aur, which builds a release tarball and a PKGBUILD for the Arch User
# Repository, in the completion language. Load with `use cargo-aur-completions.nu *`.

# Build a release tarball of the binaries and write a PKGBUILD for it.
export extern "cargo aur" [
    --output(-o): directory  # Write the tarball and PKGBUILD here (default: target/cargo-aur)
    --musl(-m)  # Build a static binary for x86_64-unknown-linux-musl
    --dryrun(-d)  # Check the metadata without building anything
    --version(-v)  # Print the version
    --help(-h)  # Print help
]
