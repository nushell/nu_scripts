# Completions for dive (wagoodman/dive: cmd/dive/cli/** & anchore/clio).

const DIVE_SOURCES = {
    docker: "Docker Engine daemon (default)"
    podman: "Podman daemon / service"
    docker-archive: "Docker `save` tarball archive on disk"
    docker-tar: "Alias for docker-archive"
    oci-archive: "OCI image tarball archive on disk"
    oci-dir: "OCI image layout directory on disk"
    registry: "Remote OCI/Docker container registry pull"
    oci-registry: "Alias for registry"
    containerd: "Local containerd daemon store"
    containers-storage: "Local containers/storage (Podman/Buildah) graph root"
    auto: "Auto-detect across local files, daemons, stores, then remote registry"
}

const DIVE_SCHEME_SOURCES = {
    docker: "Docker Engine image (`docker://<ref>`)"
    podman: "Podman image (`podman://<ref>`)"
    docker-archive: "Docker tarball (`docker-archive://<path>`)"
    docker-tar: "Docker tarball alias (`docker-tar://<path>`)"
    oci-archive: "OCI tarball (`oci-archive://<path>`)"
    oci-dir: "OCI layout directory (`oci-dir://<path>`)"
    registry: "Remote registry image (`registry://<ref>`)"
    oci-registry: "Remote registry alias (`oci-registry://<ref>`)"
    containerd: "containerd image (`containerd://<ref>`)"
    containers-storage: "containers/storage image (`containers-storage://<ref>`)"
}

const DIVE_PATH_SOURCES = {
    docker-archive: "Docker save tarball (`docker-archive:<path>`)"
    docker-tar: "Docker save tarball alias (`docker-tar:<path>`)"
    oci-archive: "OCI tarball (`oci-archive:<path>`)"
    oci-dir: "OCI layout directory (`oci-dir:<path>`)"
}

const DIVE_OS = {
    linux: "Linux container image"
    windows: "Windows container image"
    darwin: "Darwin/macOS image"
    freebsd: "FreeBSD image"
    wasip1: "WebAssembly WASI Preview 1"
}

const DIVE_ARCH = {
    amd64: "64-bit x86"
    arm64: "64-bit ARM (AArch64)"
    arm: "32-bit ARM"
    386: "32-bit x86"
    ppc64le: "64-bit PowerPC little-endian"
    s390x: "IBM System z"
    riscv64: "64-bit RISC-V"
    wasm: "WebAssembly"
}

const DIVE_VERSION_FORMATS = {
    text: "Human-readable key-value version summary (default)"
    json: "JSON version and runtime metadata"
}

const DIVE_SHELLS = {
    bash: "Bourne Again SHell completions"
    zsh: "Z shell completions"
    fish: "Friendly Interactive SHell completions"
    powershell: "PowerShell completions"
}

type dive-platform = [
    os: string@$DIVE_OS "/" arch: string@$DIVE_ARCH ("/" variant: string)?
]

type dive-image-ref = [
    scheme: string@$DIVE_SCHEME_SOURCES "://" ref: text
    | pscheme: string@$DIVE_PATH_SOURCES ":" archive: path
    | image: text
]

type dive-app-flags = (
    --source: string@$DIVE_SOURCES        # Image source when reference has no scheme (default: docker)
    --platform: dive-platform             # Select target platform from multi-arch image (`os/arch[/variant]`)
    --ignore-errors(-i)                   # Ignore image parsing errors (deprecated no-op)
    --json(-j): path                      # Skip TUI and export layer analysis JSON to file
    --ci                                  # Skip TUI and validate image against CI rules
    --ci-config: path                     # YAML file defining CI validation rules (default: .dive-ci)
    --lowestEfficiency: float             # Lowest allowable image efficiency ratio 0..1 (with --ci)
    --highestWastedBytes: string          # Highest allowable wasted bytes, e.g. `20MB` or `disabled` (with --ci)
    --highestUserWastedPercent: float     # Highest allowable user wasted bytes ratio 0..1 (with --ci)
    --help(-h)                            # Show command help
)

# Explore each layer in a container image and estimate wasted space
@global [--config --verbose --quiet]
@example "Analyze a Docker image" "dive <your_image_tag>"
export extern dive [
    --config(-c)*: path                   # Application configuration file path(s)
    --verbose(-v)*                        # Increase log verbosity (-v info, -vv debug, -vvv trace)
    --quiet(-q)                           # Suppress all status and log output
    ...dive-app-flags
    image?: dive-image-ref                # Container image reference or `<source>://<ref>`
]

# Build an image with Docker and analyze it (`dive build -t app .`)
@example "Build an image and start analyzing it" "dive build -t <some_tag>"
export extern "dive build" [
    ...args: string@(argv-of "docker image build")  # Arguments for `docker build`
]

# Build an image with dive's options before `--` (`dive build --ci -- -t app .`)
export extern "dive build" [
    ...dive-app-flags
    --
    ...args: string@(argv-of "docker image build")  # Arguments for `docker build`
]

# Show dive application and runtime version metadata
export extern "dive version" [
    --output(-o): string@$DIVE_VERSION_FORMATS # Output format (default: text)
    --help(-h)                                 # Show command help
]

# Display resolved dive configuration YAML
export extern "dive config" [
    --load                                # Load and validate active configuration files before printing
    --help(-h)                            # Show command help
]

# List search paths and precedence order for dive configuration files
export extern "dive config locations" [
    --all                                 # Include every supported config file extension
    --help(-h)                            # Show command help
]

# Generate shell completion script
export extern "dive completion" [
    --no-descriptions                     # Disable completion descriptions
    --help(-h)                            # Show command help
    shell?: string@$DIVE_SHELLS           # Target shell
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
