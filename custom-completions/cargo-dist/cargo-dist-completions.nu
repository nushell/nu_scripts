# Completions for dist (cargo-dist: `cargo dist`, or `dist` on its own), which builds release
# archives and installers and the CI that publishes them, in the completion language.
# Load with `use cargo-dist-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_DIST_LEVELS = {
    off: "Nothing"
    error: "Errors"
    warn: "Warnings and errors (default)"
    info: "Information"
    debug: "Debugging output"
    trace: "Everything"
}

const CARGO_DIST_INSTALLERS = {
    shell: "Shell script installer"
    powershell: "PowerShell script installer"
    npm: "npm package"
    homebrew: "Homebrew formula"
    msi: "Windows installer"
    pkg: "macOS installer package"
}

const CARGO_DIST_ARTIFACTS = {
    host: "What this machine can build (default)"
    local: "The artifacts of each target"
    global: "The artifacts for every target: installers, npm package, manifest"
    all: "Both local and global"
    lies: "Fake artifacts, for testing"
}

const CARGO_DIST_STEPS = {
    check: "Check that hosting is set up"
    create: "Create the release"
    upload: "Upload the artifacts"
    release: "Publish the release"
    announce: "Announce the release"
}

# The output of a program, or nothing when it fails or is missing; never installs toolchains.
def cargo-dist-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The targets dist-workspace.toml or Cargo.toml configures, then every target rustc knows.
def cargo-dist-targets []: nothing -> table<value: string, description: string> {
    let workspace = if ('dist-workspace.toml' | path exists) {
        try { open dist-workspace.toml | get -o dist.targets | default [] } catch { [] }
    } else { [] }
    let cargo = if ('Cargo.toml' | path exists) {
        try { open Cargo.toml | get -o workspace.metadata.dist.targets | default [] } catch { [] }
    } else { [] }
    let configured = $workspace ++ $cargo | each {|t| {value: $t, description: 'configured'} }
    $configured ++ (cargo-dist-quietly { ^rustc --print target-list } | lines | each {|t| {value: $t, description: ''} })
    | uniq-by value
}

# Release tags: the version of Cargo.toml as v<version> and <name>-v<version>, the latest git
# tags, and `timestamp`.
def cargo-dist-tags []: nothing -> table<value: string, description: string> {
    let package = if ('Cargo.toml' | path exists) { try { open Cargo.toml | get -o package } catch { null } } else { null }
    let versioned = if ($package.version? | describe) == string {
        [{value: $"v($package.version)", description: 'every package at this version'} {value: $"($package.name)-v($package.version)", description: $"only ($package.name)"}]
    } else { [] }
    let tags = cargo-dist-quietly { ^git tag --sort=-creatordate } | lines | first 30 | each {|t| {value: $t, description: 'git tag'} }
    $versioned ++ $tags ++ [{value: timestamp, description: 'A tag made of the time, with --force-tag'}] | uniq-by value
}

# Options of every command
type cargo-dist-global-flags = (
    --verbose(-v): string@$CARGO_DIST_LEVELS  # How much to log
    --output-format(-o): string@[human json]  # Format of the output
    --no-local-paths  # Leave local paths out of the output
    --target(-t)*: list<string@cargo-dist-targets>  # Targets to build for
    --installer(-i)*: list<string@$CARGO_DIST_INSTALLERS>  # Installers to build
    --ci(-c)*: list<string@[github]>  # CI to generate for
    --tag: string@cargo-dist-tags  # Tag of the release
    --force-tag  # Make the packages' versions match --tag
    --allow-dirty  # Allow generated files that are out of date
    --help(-h)  # Print help
)

# Options of build, manifest and plan
type cargo-dist-build-flags = (
    --artifacts(-a): string@$CARGO_DIST_ARTIFACTS  # Which artifacts to build
    --print(-p)*: list<string@[linkage]>  # Extra reports to print
)

# Options of init and selfupdate
type cargo-dist-init-flags = (
    --yes(-y)  # Accept every default without asking
    --skip-generate  # Don't run generate afterwards
    --with-json-config: path  # JSON file of settings to apply
    --hosting*: list<string@[github]>  # Where to host the releases
)

# Options of generate
type cargo-dist-generate-flags = (
    --mode*: list<string@[ci msi]>  # What to generate (default: everything)
    --check  # Only check that the generated files are up to date
)

# Options of linkage
type cargo-dist-linkage-flags = (
    --print-output  # Print the report
    --print-json  # Print the report as JSON
    --from-json: path  # Read the report from this JSON file
)

# Options of selfupdate
type cargo-dist-selfupdate-flags = (
    --version: string  # Version to update to (default: the latest)
    --prerelease  # Allow a prerelease
    --skip-init  # Don't run init afterwards
    ...cargo-dist-init-flags
)

# --- cargo dist -----------------------------------------------------------------------------------

# Build releases and the CI that publishes them.
@global
export extern "cargo dist" [
    ...cargo-dist-global-flags
    --version(-V)  # Print the version
]

# Build the release artifacts.
export extern "cargo dist build" [...cargo-dist-build-flags]

# Set up dist for this workspace, or change its setup.
export extern "cargo dist init" [...cargo-dist-init-flags]

# Move the dist config to the current format.
export extern "cargo dist migrate" []

# Generate the CI and installer files.
export extern "cargo dist generate" [...cargo-dist-generate-flags]

# Report the libraries the binaries link against.
export extern "cargo dist linkage" [...cargo-dist-linkage-flags]

# Print the release manifest without building.
export extern "cargo dist manifest" [...cargo-dist-build-flags]

# Print the JSON schema of the release manifest.
export extern "cargo dist manifest-schema" [--output: path]

# Show what a release would build.
export extern "cargo dist plan" [...cargo-dist-build-flags]

# Create, upload, release and announce on the hosting.
export extern "cargo dist host" [--steps*: list<string@$CARGO_DIST_STEPS>]

# Update dist itself.
export extern "cargo dist selfupdate" [...cargo-dist-selfupdate-flags]

# --- dist -----------------------------------------------------------------------------------------

# Build releases and the CI that publishes them.
@global
export extern dist [
    ...cargo-dist-global-flags
    --version(-V)  # Print the version
]

# Build the release artifacts.
export extern "dist build" [...cargo-dist-build-flags]

# Set up dist for this workspace, or change its setup.
export extern "dist init" [...cargo-dist-init-flags]

# Move the dist config to the current format.
export extern "dist migrate" []

# Generate the CI and installer files.
export extern "dist generate" [...cargo-dist-generate-flags]

# Report the libraries the binaries link against.
export extern "dist linkage" [...cargo-dist-linkage-flags]

# Print the release manifest without building.
export extern "dist manifest" [...cargo-dist-build-flags]

# Print the JSON schema of the release manifest.
export extern "dist manifest-schema" [--output: path]

# Show what a release would build.
export extern "dist plan" [...cargo-dist-build-flags]

# Create, upload, release and announce on the hosting.
export extern "dist host" [--steps*: list<string@$CARGO_DIST_STEPS>]

# Update dist itself.
export extern "dist selfupdate" [...cargo-dist-selfupdate-flags]
