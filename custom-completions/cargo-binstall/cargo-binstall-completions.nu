# Completions for cargo-binstall, which installs crates from prebuilt binaries
# (`cargo binstall`), in the completion language. Completion reads local files only.

const CARGO_BINSTALL_PKG_FMTS = {
    tar: "TAR archive"
    tbz2: "TAR archive, bzip2-compressed"
    tgz: "TAR archive, gzip-compressed"
    txz: "TAR archive, xz-compressed"
    tzstd: "TAR archive, zstd-compressed"
    zip: "ZIP archive"
    bin: "The binary itself"
}

const CARGO_BINSTALL_STRATEGIES = {
    crate-meta-data: "Prebuilt binaries the crate's metadata points to"
    quick-install: "Prebuilt binaries of cargo-quickinstall"
    compile: "Build from source with `cargo install` (must come last)"
}

const CARGO_BINSTALL_LOG_LEVELS = {
    off: "No logging"
    error: "Errors only"
    warn: "Warnings and errors"
    info: "Informational messages too (default)"
    debug: "Debug messages too"
    trace: "Everything"
}

# The registries of ~/.cargo/config.toml and ./.cargo/config.toml.
@refresh --watch [.cargo/config.toml]
def cargo-binstall-registries []: nothing -> table<value: string, description: string> {
    let home = $env.CARGO_HOME? | default ($nu.home-dir | path join .cargo)
    let regs = [($home | path join config.toml) ('.cargo' | path join config.toml)]
        | where { path exists }
        | each {|f|
            try {
                open --raw $f | from toml | get -o registries | default {} | transpose value tbl
                | each {|r| {value: $r.value, description: ($r.tbl.index? | default '')} }
            } catch { [] }
        }
        | flatten
    [{value: crates-io, description: 'crates.io'}] ++ $regs | uniq-by value
}

# The target triples rustc knows.
@refresh once
def cargo-binstall-targets []: nothing -> list<string> {
    let out = try { ^rustc --print target-list | complete } catch { return [] }
    if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
}

# A crate to install, `NAME[@VERSION]`.
type cargo-binstall-crate = [crate: string ("@" version: string)?]

# Options of cargo-binstall
type cargo-binstall-flags = (
    --version: string  # Version (requirement) to install
    --targets*: list<string@cargo-binstall-targets>  # Target triples to try, in order
    --pkg-url: string  # Template of the URL to download from
    --pkg-fmt: string@$CARGO_BINSTALL_PKG_FMTS  # Format of the download
    --bin-dir: string  # Template of the binaries' path inside the download
    --no-discover-github-token  # Don't look for a GitHub token in git or gh's configuration
    --root-certificates*: path  # Also trust this PEM root certificate
    --manifest-path: path  # Use this local Cargo.toml (or its directory) for the crate's metadata
    --git: string  # Use the crate's metadata from this git repository
    --registry: string@cargo-binstall-registries.value  # Registry to look the crate up in
    --index: string  # Registry index URL to look the crate up in
    --maximum-resolution-timeout: int  # Seconds to spend finding a download per target and strategy
    --rate-limit: [ms: int ("/" requests: int)?]  # Limit the requests: `ms` or `ms/requests`
    --strategies*: list<string@$CARGO_BINSTALL_STRATEGIES>  # Strategies to try, in order
    --disable-strategies*: list<string@$CARGO_BINSTALL_STRATEGIES>  # Strategies not to try
    --no-symlinks  # Install the binaries themselves, not versioned symlinks
    --dry-run  # Show what would be installed without installing
    --no-confirm(-y)  # Don't ask for confirmation
    --no-cleanup  # Keep the downloaded files
    --continue-on-failure  # Go on with the other crates when one fails
    --no-track  # Don't record the installation in cargo's metadata
    --disable-telemetry  # Don't send cargo-quickinstall statistics
    --install-path: directory  # Install the binaries into this directory
    --root: directory  # Installation root (default: $CARGO_HOME)
    --locked  # Build with the crate's Cargo.lock when compiling
    --force  # Install even if the crate is installed already
    --min-tls-version: string@["1.2" "1.3"]  # Lowest TLS version to accept
    --github-token: string  # GitHub token to look up releases with
    --only-signed  # Install only signed packages
    --skip-signatures  # Don't check signatures
    --log-level: string@$CARGO_BINSTALL_LOG_LEVELS  # How much to log
    --verbose(-v)  # Same as --log-level debug
    --quiet(-q)  # Same as --log-level off
    --json-output  # Print the log as JSON
    --help(-h)  # Print help
)

# Install crates from prebuilt binaries, falling back to `cargo install`.
@at-most-one [--manifest-path --git]
@at-most-one [--index --registry]
@at-most-one [--only-signed --skip-signatures]
@at-most-one [--verbose --quiet]
@example "Install a package from <https://crates.io>" "cargo binstall <package>"
@example "Install a specific version of a package (latest by default)" "cargo binstall <package>@<version>"
@example "Install a package and disable confirmation prompts" "cargo binstall -y <package>"
export extern "cargo binstall" [
    crate: cargo-binstall-crate  # Crate to install (`name[@version]`)
    ...crates: cargo-binstall-crate  # More crates to install
    ...cargo-binstall-flags
]

# Print the version.
export extern "cargo binstall" [(-V)]

# Install crates from prebuilt binaries, falling back to `cargo install`.
@at-most-one [--manifest-path --git]
@at-most-one [--index --registry]
@at-most-one [--only-signed --skip-signatures]
@at-most-one [--verbose --quiet]
export extern cargo-binstall [
    crate: cargo-binstall-crate  # Crate to install (`name[@version]`)
    ...crates: cargo-binstall-crate  # More crates to install
    ...cargo-binstall-flags
]

# Print the version.
export extern cargo-binstall [(-V)]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
