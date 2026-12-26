# Completions for nerdctl (containerd/nerdctl v2: cmd/nerdctl/**).

const NERDCTL_CGROUP_MANAGERS = {
    systemd: "systemd cgroup driver"
    cgroupfs: "Direct cgroupfs driver"
    none: "Disable cgroup management (rootless)"
}

const NERDCTL_SNAPSHOTTERS = {
    overlayfs: "Linux overlayfs snapshotter (default)"
    native: "Naive copy-based snapshotter"
    btrfs: "Btrfs subvolume snapshotter"
    zfs: "ZFS clone snapshotter"
    fuse-overlayfs: "Rootless FUSE overlayfs snapshotter"
    stargz: "eStargz lazy-pulling snapshotter"
    nydus: "Nydus RAFS lazy-pulling snapshotter"
    overlaybd: "OverlayBD block-level lazy-pulling snapshotter"
    soci: "AWS SOCI lazy-pulling snapshotter"
    devmapper: "Device-mapper thin-pool snapshotter"
}

const NERDCTL_PULL_POLICIES = {
    always: "Always pull image from registry"
    missing: "Pull image only when not present locally (default)"
    never: "Never pull image; require local image"
}

const NERDCTL_UNPACK_MODES = {
    auto: "Unpack automatically for single current platform (default)"
    "true": "Force image layer unpacking into snapshotter"
    "false": "Skip unpacking layers"
}

const NERDCTL_VERIFY_PROVIDERS = {
    none: "Do not verify image signatures (default)"
    cosign: "Verify image signature with Sigstore Cosign"
    notation: "Verify image signature with Notary Project Notation"
}

const NERDCTL_SIGN_PROVIDERS = {
    none: "Do not sign pushed image (default)"
    cosign: "Sign pushed image with Sigstore Cosign"
    notation: "Sign pushed image with Notary Project Notation"
}

const NERDCTL_INSPECT_MODES = {
    dockercompat: "Docker-compatible JSON schema (default)"
    native: "containerd-native JSON schema"
}

const NERDCTL_INSPECT_TYPES = {
    container: "Inspect container object"
    image: "Inspect image object"
    network: "Inspect network object"
    volume: "Inspect volume object"
    namespace: "Inspect containerd namespace"
}

const NERDCTL_PROGRESS_MODES = {
    auto: "Automatic TTY/plain progress selection (default)"
    plain: "Plain line-by-line build progress"
    tty: "Interactive TTY progress display"
}

const NERDCTL_CGROUPNS_MODES = {
    host: "Share host cgroup namespace"
    private: "Create private container cgroup namespace"
}

const NERDCTL_SYSTEMD_MODES = {
    "true": "Enable systemd mode inside container"
    "false": "Disable systemd mode (default)"
    always: "Force systemd mounts and stop signal even if entrypoint is not init"
}

const NERDCTL_ISOLATION_MODES = {
    default: "Platform default container isolation"
    host: "Host isolation (Windows)"
    process: "Process-level isolation (Windows)"
    hyperv: "Hyper-V hypervisor isolation (Windows)"
}

const NERDCTL_ATTACH_STREAMS = {options: {case_sensitive: false}, completions: {
    STDIN: "Standard input stream"
    STDOUT: "Standard output stream"
    STDERR: "Standard error stream"
}}

const NERDCTL_LOG_DRIVERS = {
    json-file: "Docker JSON file logging driver (default)"
    journald: "systemd journald logging driver"
    fluentd: "Fluentd forward logging driver"
    syslog: "Syslog logging driver"
    none: "Disable container log capture"
}

const NERDCTL_COMMIT_COMPRESSION = {
    gzip: "Gzip layer compression (default)"
    zstd: "Zstandard layer compression"
}

const NERDCTL_COMMIT_FORMATS = {
    docker: "Docker v2 image manifest format (default)"
    oci: "OCI image manifest format"
}

const NERDCTL_GZIP_HELPERS = {
    pigz: "Parallel gzip helper"
    igzip: "Intel ISA-L fast gzip helper"
    gzip: "Standard gzip binary"
}

const NERDCTL_NYDUS_COMPRESSORS = {
    none: "Uncompressed Nydus blobs"
    lz4_block: "LZ4 block compression (default)"
    zstd: "Zstandard compression"
}

const NERDCTL_EROFS_MODES = {
    raw: "Uncompressed EROFS layer image"
    zstd: "Zstandard-compressed EROFS layer image"
}

const NERDCTL_GPG_VERSIONS = {
    v1: "GnuPG v1"
    v2: "GnuPG v2"
}

const NERDCTL_NET_DRIVERS = {
    bridge: "CNI bridge network driver (default)"
    macvlan: "CNI macvlan network driver"
    ipvlan: "CNI ipvlan network driver"
    nat: "Windows NAT network driver"
}

const NERDCTL_IPAM_DRIVERS = {
    default: "Default host-local IPAM driver"
    host-local: "CNI host-local IPAM plugin"
    dhcp: "CNI DHCP IPAM plugin"
}

const NERDCTL_COMPOSE_FORMATS = {
    table: "Aligned table output (default)"
    json: "JSON array output"
}

const NERDCTL_COMPOSE_VERSION_FORMATS = {
    pretty: "Human-readable version string (default)"
    json: "JSON version object"
}

const NERDCTL_COMPOSE_STATUSES = {
    paused: "Paused service containers"
    restarting: "Restarting service containers"
    removing: "Containers being removed"
    running: "Running service containers"
    dead: "Dead service containers"
    created: "Created but unstarted containers"
    exited: "Exited service containers"
}

const NERDCTL_PORT_PROTOS = {
    tcp: "TCP transport (default)"
    udp: "UDP transport"
    sctp: "SCTP transport"
}

const NERDCTL_SHELLS = {
    bash: "Bourne Again SHell completions"
    zsh: "Z shell completions"
    fish: "Friendly Interactive SHell completions"
    powershell: "PowerShell completions"
}

const NERDCTL_OS = {
    linux: "Linux"
    windows: "Windows"
    freebsd: "FreeBSD"
    darwin: "Darwin"
    wasip1: "WASI Preview 1"
}

const NERDCTL_ARCH = {
    amd64: "64-bit x86"
    arm64: "64-bit ARM (AArch64)"
    arm: "32-bit ARM"
    386: "32-bit x86"
    ppc64le: "64-bit PowerPC LE"
    s390x: "IBM System z"
    riscv64: "64-bit RISC-V"
    loong64: "64-bit LoongArch"
    wasm: "WebAssembly"
}

const NERDCTL_SIGNALS = {
    SIGTERM: "Graceful termination signal"
    SIGKILL: "Immediate kill signal"
    SIGINT: "Interrupt signal"
    SIGHUP: "Hangup / reload signal"
    SIGQUIT: "Quit and dump core signal"
    SIGUSR1: "User-defined signal 1"
    SIGUSR2: "User-defined signal 2"
    SIGSTOP: "Stop process signal"
    SIGCONT: "Continue stopped process"
    TERM: "Graceful termination signal"
    KILL: "Immediate kill signal"
    INT: "Interrupt signal"
    HUP: "Hangup / reload signal"
    QUIT: "Quit signal"
    USR1: "User-defined signal 1"
    USR2: "User-defined signal 2"
}

const NERDCTL_CAPS = {
    ALL: "All Linux capabilities"
    AUDIT_CONTROL: "Configure kernel auditing"
    AUDIT_READ: "Read audit log via multicast netlink"
    AUDIT_WRITE: "Write records to kernel auditing log"
    BLOCK_SUSPEND: "Employ features that can block system suspend"
    BPF: "Employ privileged BPF operations"
    CHECKPOINT_RESTORE: " employ checkpoint/restore helpers"
    CHOWN: "Make arbitrary changes to file UIDs and GIDs"
    DAC_OVERRIDE: "Bypass file read, write, and execute permission checks"
    DAC_READ_SEARCH: "Bypass file read and directory search permission checks"
    FOWNER: "Bypass permission checks on operations requiring filesystem UID match"
    FSETID: "Keep set-user-ID and set-group-ID mode bits when file is modified"
    IPC_LOCK: "Lock memory (mlock, mlockall, mmap, shmctl)"
    IPC_OWNER: "Bypass permission checks for System V IPC objects"
    KILL: "Bypass permission checks for sending signals"
    LEASE: "Establish leases on arbitrary files"
    LINUX_IMMUTABLE: "Set FS_APPEND_FL and FS_IMMUTABLE_FL inode flags"
    MAC_ADMIN: "Override Mandatory Access Control (Smack/AppArmor)"
    MAC_OVERRIDE: "Configure Mandatory Access Control policy"
    MKNOD: "Create special files using mknod(2)"
    NET_ADMIN: "Perform network configuration and firewall administration"
    NET_BIND_SERVICE: "Bind a socket to privileged ports (< 1024)"
    NET_BROADCAST: "Make socket broadcasts and listen to multicasts"
    NET_RAW: "Use RAW and PACKET sockets"
    PERFMON: "Employ performance monitoring mechanisms"
    SETFCAP: "Set file capabilities"
    SETGID: "Make arbitrary manipulations of process GIDs"
    SETPCAP: "Modify process capability sets"
    SETUID: "Make arbitrary manipulations of process UIDs"
    SYS_ADMIN: "Perform a range of system administration operations"
    SYS_BOOT: "Use reboot(2) and kexec_load(2)"
    SYS_CHROOT: "Use chroot(2) and change mount namespaces"
    SYS_MODULE: "Load and unload kernel modules"
    SYS_NICE: "Raise process nice value and change scheduling policies"
    SYS_PACCT: "Use acct(2) process accounting"
    SYS_PTRACE: "Trace arbitrary processes using ptrace(2)"
    SYS_RAWIO: "Perform raw I/O port operations"
    SYS_RESOURCE: "Override resource limits and quotas"
    SYS_TIME: "Set system clock and real-time hardware clock"
    SYS_TTY_CONFIG: "Use vhangup(2) and employ privileged tty ioctl operations"
    SYSLOG: "Perform privileged syslog(2) operations"
    WAKE_ALARM: "Trigger something that will wake up the system"
}

# Pure-filesystem discovery of containerd namespaces without running nerdctl/ctr
@refresh 10sec
def nerdctl-namespaces []: nothing -> list<string> {
    mut ns = ["default" "moby" "k8s.io"]
    let data_root = ($env.NERDCTL_DATA_ROOT? | default "/var/lib/nerdctl")
    if ($data_root | path exists) {
        for sub in (try { %ls $data_root | where type == "dir" | get name } catch { [] }) {
            let children = try { %ls $sub | where type == "dir" | get name | each {|p| $p | path basename } } catch { [] }
            $ns = ($ns | append $children)
        }
    }
    let task_dir = "/run/containerd/io.containerd.runtime.v2.task"
    if ($task_dir | path exists) {
        let rt_ns = try { %ls $task_dir | where type == "dir" | get name | each {|p| $p | path basename } } catch { [] }
        $ns = ($ns | append $rt_ns)
    }
    $ns | uniq
}

# Pure-filesystem discovery of nerdctl containers from state store (never runs nerdctl)
@refresh 5sec
def nerdctl-containers []: nothing -> list<string> {
    let xdg_data = ($env.XDG_DATA_HOME? | default ($nu.home-dir | path join ".local" "share"))
    let roots = ["/var/lib/nerdctl" ($xdg_data | path join "nerdctl")]
    mut out = []
    for r in $roots {
        if ($r | path exists) {
            let names_files = try { glob $"($r)/*/*/names/*" } catch { [] }
            for nf in $names_files {
                $out = ($out | append ($nf | path basename))
            }
        }
    }
    $out | uniq
}

# Pure-filesystem discovery of nerdctl volumes from volume store
@refresh 10sec
def nerdctl-volumes []: nothing -> list<string> {
    let xdg_data = ($env.XDG_DATA_HOME? | default ($nu.home-dir | path join ".local" "share"))
    let roots = ["/var/lib/nerdctl" ($xdg_data | path join "nerdctl")]
    mut out = []
    for r in $roots {
        if ($r | path exists) {
            let vols = try { glob $"($r)/*/*/volumes/*/*" | where ($it | path type) == "dir" | each {|p| $p | path basename } } catch { [] }
            $out = ($out | append $vols)
        }
    }
    $out | uniq
}

# Pure-filesystem discovery of CNI network names from /etc/cni/net.d and ~/.config/cni/net.d
@refresh 10sec
def nerdctl-networks []: nothing -> list<string> {
    mut nets = ["bridge" "host" "none"]
    let xdg_cfg = ($env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join ".config"))
    let dirs = [($env.NETCONFPATH? | default "/etc/cni/net.d") ($xdg_cfg | path join "cni" "net.d")]
    for d in $dirs {
        if ($d | path exists) {
            for f in (try { glob $"($d)/*.{conf,conflist,json}" } catch { [] }) {
                let parsed = try { open --raw $f | from json } catch { {} }
                let n = ($parsed.name? | default "")
                if ($n | is-not-empty) { $nets = ($nets | append $n) }
            }
        }
    }
    $nets | uniq
}

# Pure-filesystem discovery of Compose service names from compose.yaml / docker-compose.yml in $PWD
@refresh 5sec
def nerdctl-compose-services []: nothing -> list<string> {
    let candidates = ["compose.yaml" "compose.yml" "docker-compose.yaml" "docker-compose.yml"]
    for c in $candidates {
        let p = ($env.PWD | path join $c)
        if ($p | path exists) {
            let parsed = try { open --raw $p | from yaml } catch { {} }
            let svcs = try { $parsed.services? | default {} | columns } catch { [] }
            if ($svcs | is-not-empty) { return $svcs }
        }
    }
    []
}

# Pure-filesystem discovery of loaded AppArmor profiles from /sys/kernel/security/apparmor/profiles
@refresh 30sec
def nerdctl-apparmor-profiles []: nothing -> list<string> {
    let p = "/sys/kernel/security/apparmor/profiles"
    mut out = ["nerdctl-default"]
    if ($p | path exists) {
        let found = try {
            open --raw $p | lines | each {|l| $l | split row " " | first } | where ($it | is-not-empty)
        } catch { [] }
        $out = ($out | append $found)
    }
    $out | uniq
}

type nerdctl-kv = [key: string "=" val: text]
type nerdctl-env = [key: string "=" val: text | key: string]
type nerdctl-host-ip = [host: string ":" ip: string]
type nerdctl-user = [user: string ":" group: string | user: string]
type nerdctl-port-range = [start: int ("-" end: int)?]

type nerdctl-port-publish = [
    ip: string ":" hport: nerdctl-port-range ":" cport: nerdctl-port-range ("/" proto: string@$NERDCTL_PORT_PROTOS)?
    | ip: string "::" cport: nerdctl-port-range ("/" proto: string@$NERDCTL_PORT_PROTOS)?
    | hport: nerdctl-port-range ":" cport: nerdctl-port-range ("/" proto: string@$NERDCTL_PORT_PROTOS)?
    | cport: nerdctl-port-range ("/" proto: string@$NERDCTL_PORT_PROTOS)?
]

type nerdctl-restart-policy = [
    "no"
    | "always"
    | "unless-stopped"
    | "on-failure:" max_retries: int
    | "on-failure"
]

type nerdctl-platform = [
    os: string@$NERDCTL_OS "/" arch: string@$NERDCTL_ARCH ("/" variant: string)?
    | arch: string@$NERDCTL_ARCH
]

type nerdctl-net-spec = [
    "container:" container: string@nerdctl-containers
    | "ns:" netns: path
    | net: string@nerdctl-networks
]

type nerdctl-ipc-spec = [
    "host"
    | "private"
    | "shareable"
    | "container:" container: string@nerdctl-containers
]

type nerdctl-cp-spec = [
    container: string@nerdctl-containers ":" cpath: text
    | "-"
    | local_path: path
]

type nerdctl-compose-cp-spec = [
    service: string@nerdctl-compose-services ":" cpath: text
    | "-"
    | local_path: path
]

type nerdctl-scale-spec = [
    service: string@nerdctl-compose-services "=" replicas: int
]

type nerdctl-verify-flags = (
    --verify: string@$NERDCTL_VERIFY_PROVIDERS              # Image signature verifier (none|cosign|notation)
    --cosign-key: string                                    # Public key path, KMS URI, or K8s secret for cosign
    --cosign-certificate-identity: string                   # Expected Fulcio certificate identity
    --cosign-certificate-identity-regexp: string            # Go regex for expected Fulcio certificate identity
    --cosign-certificate-oidc-issuer: string                # Expected OIDC issuer URL for Fulcio certificate
    --cosign-certificate-oidc-issuer-regexp: string         # Go regex for expected OIDC issuer
)

type nerdctl-create-common-flags = (
    --tty(-t)                                               # Allocate a pseudo-TTY
    --interactive(-i)                                       # Keep STDIN open even if not attached
    --restart: nerdctl-restart-policy                       # Restart policy when container exits
    --rm                                                    # Automatically remove container when it exits
    --pull: string@$NERDCTL_PULL_POLICIES                   # Pull image policy (always|missing|never)
    --quiet(-q)                                             # Suppress image pull progress output
    --stop-signal: string@$NERDCTL_SIGNALS                  # Signal to stop container (default: SIGTERM)
    --stop-timeout: int                                     # Stop timeout in seconds
    --init                                                  # Run init process inside container (default: tini)
    --init-binary: string                                   # Custom init binary name or path
    --platform: nerdctl-platform                            # Target image platform (`os/arch[/variant]`)
    --isolation: string@$NERDCTL_ISOLATION_MODES            # Container isolation technology
    --network(--net)*: list<nerdctl-net-spec>               # Connect container to network(s)
    --dns*: list<string>                                    # Custom DNS servers
    --dns-search*: list<string>                             # Custom DNS search domains
    --dns-opt(--dns-option)*: list<string>                  # Custom DNS resolver options
    --publish(-p)*: list<nerdctl-port-publish>              # Publish container port(s) to host
    --expose*: list<string>                                 # Expose a port or range of ports
    --publish-all(-P)                                       # Publish all exposed ports to random host ports
    --ip: string                                            # IPv4 address to assign to container
    --ip6: string                                           # IPv6 address to assign to container
    --hostname(-h): string                                  # Container host name
    --domainname: string                                    # Container NIS/DNS domain name
    --mac-address: string                                   # Container MAC address
    --add-host*: list<nerdctl-host-ip>                      # Custom host-to-IP mapping (`host:ip`)
    --ipc: nerdctl-ipc-spec                                 # IPC namespace mode
    --pid: string                                           # PID namespace mode (`host` or `container:<id>`)
    --uts: string                                           # UTS namespace mode (`host`)
    --cpus: float                                           # Number of CPUs allocated
    --memory(-m): string                                    # Memory limit (e.g. `512m`, `2g`)
    --memory-reservation: string                            # Memory soft limit
    --memory-swap: string                                   # Total memory + swap limit (`-1` for unlimited)
    --memory-swappiness: int                                # Container memory swappiness (0..100)
    --kernel-memory: string                                 # Kernel memory limit (deprecated)
    --oom-kill-disable                                      # Disable Linux OOM killer for container
    --oom-score-adj: int                                    # Tune host OOM killer score (-1000..1000)
    --pids-limit: int                                       # Tune container PID limit (`-1` unlimited)
    --cgroup-conf*: list<nerdctl-kv>                        # Configure cgroup v2 (`key=value`)
    --cgroupns: string@$NERDCTL_CGROUPNS_MODES              # Cgroup namespace mode (`host`|`private`)
    --cgroup-parent: string                                 # Optional parent cgroup path
    --cpuset-cpus: string                                   # CPUs in which to allow execution (`0-3`, `0,1`)
    --cpuset-mems: string                                   # Memory nodes in which to allow execution
    --cpu-shares: int                                       # CPU shares (relative weight)
    --cpu-quota: int                                        # CPU CFS quota in microseconds
    --cpu-period: int                                       # CPU CFS period in microseconds
    --cpu-rt-period: int                                    # CPU real-time period in microseconds
    --cpu-rt-runtime: int                                   # CPU real-time runtime in microseconds
    --device*: list<string>                                 # Expose host device to container
    --device-cgroup-rule*: string                           # Add rule to cgroup allowed devices list
    --ulimit*: list<string>                                 # Ulimit options (`type=soft[:hard]`)
    --rdt-class: string                                     # Intel RDT class name (CLOS)
    --blkio-weight: int                                     # Block I/O relative weight (10..1000)
    --blkio-weight-device*: string                          # Per-device block I/O weight (`DEVICE:WEIGHT`)
    --device-read-bps*: string                              # Limit read rate (`DEVICE:RATE`)
    --device-read-iops*: string                             # Limit read IOPS (`DEVICE:RATE`)
    --device-write-bps*: string                             # Limit write rate (`DEVICE:RATE`)
    --device-write-iops*: string                            # Limit write IOPS (`DEVICE:RATE`)
    --user(-u): nerdctl-user                                # Username or UID (`<name|uid>[:<group|gid>]`)
    --umask: string                                         # Process umask inside container (default: 0022)
    --group-add*: list<string>                              # Additional supplementary groups
    --security-opt*: string                                 # Security options (`seccomp=...`, `apparmor=...`, `no-new-privileges`)
    --cap-add*: list<string@$NERDCTL_CAPS>                  # Add Linux capabilities
    --cap-drop*: list<string@$NERDCTL_CAPS>                 # Drop Linux capabilities
    --privileged                                            # Give extended privileges to container
    --systemd: string@$NERDCTL_SYSTEMD_MODES                # Allow running systemd inside container
    --runtime: string                                       # OCI runtime name or binary (e.g. `crun`, `io.containerd.runsc.v1`)
    --sysctl*: nerdctl-kv                                   # Namespaced kernel parameters (`key=value`)
    --gpus*: string                                         # GPU devices to add (`all` or device request)
    --volume(-v)*: string                                   # Bind mount a volume (`src:dst[:opts]`)
    --tmpfs*: string                                        # Mount a tmpfs directory
    --mount*: string                                        # Attach a structured filesystem mount (`type=...,src=...,dst=...`)
    --volumes-from*: string@nerdctl-containers              # Mount volumes from another container
    --read-only                                             # Mount container root filesystem read-only
    --rootfs                                                # First positional argument is an exploded rootfs path
    --health-cmd: string                                    # Command to run to check container health
    --health-interval: duration                             # Time between running health checks
    --health-timeout: duration                              # Maximum time allowed for single health check
    --health-retries: int                                   # Consecutive failures needed to report unhealthy
    --health-start-period: duration                         # Initialization grace period for health checks
    --health-start-interval: duration                       # Health check interval during start period
    --no-healthcheck                                        # Disable any image-defined HEALTHCHECK
    --entrypoint*: string                                   # Overwrite image default ENTRYPOINT
    --workdir(-w): string                                   # Working directory inside container
    --env(-e)*: nerdctl-env                                 # Set environment variables (`KEY=VAL` or `KEY`)
    --env-file*: list<path>                                 # Read environment variables from file
    --name: string                                          # Assign a name to the container
    --label(-l)*: nerdctl-kv                                # Set container metadata label (`key=value`)
    --label-file*: list<path>                               # Read line-delimited labels from file
    --annotation*: nerdctl-kv                               # Pass OCI annotation (`key=value`)
    --cidfile: path                                         # Write container ID to file
    --pidfile: path                                         # Write container task PID to file
    --log-driver: string@$NERDCTL_LOG_DRIVERS               # Container logging driver or logURI
    --log-opt*: nerdctl-kv                                  # Log driver options (`key=value`)
    --shm-size: string                                      # Size of `/dev/shm`
    --ipfs-address: string                                  # Multiaddr of IPFS API
    --userns: string                                        # User namespace mode (`host` disables userns-remap)
    ...nerdctl-verify-flags
    --help                                                  # Show command help
)

type nerdctl-build-flags = (
    --buildkit-host: string                                 # BuildKit daemon address
    --add-host*: nerdctl-host-ip                            # Custom host-to-IP mapping (`host:ip`)
    --ulimit*: list<string>                                 # Ulimit options for RUN instructions
    --shm-size: string                                      # Size of `/dev/shm` for RUN instructions
    --tag(-t)*: string                                      # Image name and optional tag (`name:tag`)
    --file(-f): path                                        # Path to Dockerfile
    --target: string                                        # Target build stage to build
    --build-arg*: nerdctl-env                               # Build-time variables (`KEY=VAL` or `KEY`)
    --no-cache                                              # Do not use cache when building image
    --output(-o): string                                    # Output destination (`type=local,dest=path`)
    --progress: string@$NERDCTL_PROGRESS_MODES              # Progress output mode (auto|plain|tty)
    --provenance: string                                    # Shorthand for `--attest=type=provenance`
    --pull                                                  # Always attempt to pull newer base image
    --secret*: string                                       # Secret to expose (`id=mysecret,src=/path`)
    --allow*: string                                        # Extra privileged entitlement (`network.host`, `security.insecure`)
    --attest*: string                                       # Attestation parameters (`type=sbom,...`)
    --ssh*: string                                          # SSH agent socket or keys (`default|<id>[=<socket>|<key>]`)
    --quiet(-q)                                             # Suppress build output and print image ID
    --sbom: string                                          # Shorthand for `--attest=type=sbom`
    --cache-from*: string                                   # External cache sources
    --cache-to*: string                                     # Cache export destinations
    --rm                                                    # Remove intermediate containers (default: true)
    --network: string                                       # Network mode for RUN during build (`default`|`none`|`host`)
    --platform*: list<nerdctl-platform>                     # Target build platform(s)
    --build-context*: nerdctl-kv                            # Additional named build context (`name=path`)
    --iidfile: path                                         # Write built image ID to file
    --label*: nerdctl-kv                                    # Set metadata label for built image
    --source-policy-file: path                              # BuildKit source policy file
    --help(-h)                                              # Show command help
)

type nerdctl-ps-flags = (
    --all(-a)                                               # Show all containers (default shows just running)
    --last(-n): int                                         # Show N last created containers
    --latest(-l)                                            # Show latest created container
    --no-trunc                                              # Do not truncate output
    --quiet(-q)                                             # Only display container IDs
    --size(-s)                                              # Display total container file sizes
    --format: string                                        # Go template or `wide` output format
    --filter(-f)*: list<string>                             # Filter containers by condition (`status=running`, `name=...`)
    --help(-h)                                              # Show command help
)

type nerdctl-images-flags = (
    --quiet(-q)                                             # Only show numeric image IDs
    --no-trunc                                              # Do not truncate output
    --format: string                                        # Go template or `wide` output format
    --filter(-f)*: list<string>                             # Filter images (`dangling=true`, `reference=...`, `before=...`)
    --digests                                               # Show image digests
    --names                                                 # Show containerd image names
    --all(-a)                                               # Show all images
    --tree                                                  # Render multi-platform images as a tree (experimental)
    --help(-h)                                              # Show command help
)

type nerdctl-crypt-flags = (
    --platform*: list<nerdctl-platform>                     # Encrypt/decrypt for specific platform(s)
    --all-platforms                                         # Encrypt/decrypt across all platforms
    --gpg-homedir: directory                                # GPG home directory (default: ~/.gnupg)
    --gpg-version: string@$NERDCTL_GPG_VERSIONS             # GPG version (`v1` or `v2`)
    --key*: string                                          # Secret key path with optional `:password`
    --dec-recipient*: string                                # PKCS7 x509 certificate recipient for decryption
    --recipient*: string                                    # Encryption recipient (`pgp:...`, `jwe:...`, `pkcs7:...`)
    --help(-h)                                              # Show command help
)

# Docker-compatible CLI for containerd
@global
@example "Start or stop an existing container" "nerdctl <start_stop> <container_name>"
export extern nerdctl [
    --debug                                                 # Enable debug mode
    --debug-full                                            # Enable verbose full debug output
    --log-file: path                                        # Append nerdctl logs to file
    --address(-a -H --host): string                         # containerd socket address (`unix:///run/containerd/containerd.sock`)
    --namespace(-n): string@nerdctl-namespaces              # containerd namespace (`default`, `moby`, `k8s.io`)
    --snapshotter(--storage-driver): string@$NERDCTL_SNAPSHOTTERS  # containerd snapshotter backend
    --cni-path: directory                                   # CNI plugins binary directory
    --cni-netconfpath: directory                            # CNI network configuration directory
    --data-root: directory                                  # Persistent nerdctl state root directory
    --cgroup-manager: string@$NERDCTL_CGROUP_MANAGERS       # Cgroup manager (`systemd`|`cgroupfs`|`none`)
    --insecure-registry                                     # Skip HTTPS cert verification and allow HTTP fallback
    --hosts-dir*: list<directory>                           # Registry `hosts.toml` / TLS certs directory
    --experimental                                          # Enable experimental features
    --host-gateway-ip: string                               # IP resolved for `host-gateway` in `--add-host`
    --bridge-ip: string                                     # IP address for default nerdctl bridge network
    --kube-hide-dupe                                        # Deduplicate images in `k8s.io` namespace
    --selinux-enabled                                       # Enable SELinux labeling support
    --cdi-spec-dirs*: list<directory>                       # Directories to scan for CDI device specs
    --userns-remap: string                                  # User namespace ID mapping user or `host`
    --global-dns*: list<string>                             # Global DNS servers for containers
    --global-dns-opts*: list<string>                        # Global DNS resolver options
    --global-dns-search*: list<string>                      # Global DNS search domains
    --version(-v)                                           # Print nerdctl version
    --help(-h)                                              # Show usage help
]

# Create and run a new container from an image
@options-first
@at-most-one [--no-healthcheck --health-cmd]
@example "Start a container from an image, with a custom name" "nerdctl run --name <container_name> <image>"
export extern "nerdctl run" [
    --detach(-d)                                            # Run container in background and print ID
    --attach(-a)*: list<string@$NERDCTL_ATTACH_STREAMS>     # Attach to STDIN, STDOUT, or STDERR
    --sig-proxy                                             # Proxy received signals to container process (default: true)
    --detach-keys: string                                   # Override key sequence for detaching container
    ...nerdctl-create-common-flags
    image: string                                           # Container image or rootfs path
    command?: string                                        # Command to execute inside container
    ...args: any                                            # Arguments passed to container command
]

# Create a new container without starting it
@options-first
@at-most-one [--no-healthcheck --health-cmd]
export extern "nerdctl create" [
    ...nerdctl-create-common-flags
    image: string                                           # Container image or rootfs path
    command?: string                                        # Command to execute inside container
    ...args: any                                            # Arguments passed to container command
]

# Run a command inside a running container
@options-first
@example "Open an interactive tty with Bourne shell (`sh`) inside a running container" "nerdctl exec -it <container_name> sh"
export extern "nerdctl exec" [
    --tty(-t)                                               # Allocate a pseudo-TTY
    --interactive(-i)                                       # Keep STDIN open even if not attached
    --detach(-d)                                            # Run command in background
    --workdir(-w): string                                   # Working directory inside container
    --env(-e)*: nerdctl-env                                 # Set environment variables (`KEY=VAL` or `KEY`)
    --env-file*: list<path>                                 # Read environment variables from file
    --privileged                                            # Give extended privileges to command
    --user(-u): nerdctl-user                                # Username or UID (`<name|uid>[:<group|gid>]`)
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target running container
    command: string                                         # Command executable to run
    ...args: any                                            # Arguments passed to command
]

# Update resource configuration of one or more containers
export extern "nerdctl update" [
    --cpus: float                                           # Number of CPUs
    --cpu-period: int                                       # CPU CFS period in microseconds
    --cpu-quota: int                                        # CPU CFS quota in microseconds
    --cpu-shares: int                                       # CPU shares (relative weight)
    --memory(-m): string                                    # Memory limit
    --memory-reservation: string                            # Memory soft limit
    --memory-swap: string                                   # Total memory + swap limit
    --kernel-memory: string                                 # Kernel memory limit (deprecated)
    --cpuset-cpus: string                                   # CPUs in which to allow execution
    --cpuset-mems: string                                   # Memory nodes in which to allow execution
    --pids-limit: int                                       # Container PID limit
    --blkio-weight: int                                     # Block I/O weight (10..1000)
    --restart: nerdctl-restart-policy                       # Restart policy to apply
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# List containers
@example "List all containers (running and stopped)" "nerdctl ps -a"
export extern "nerdctl ps" [...nerdctl-ps-flags]

# Fetch the logs of a container
@example "Fetch and follow the logs of a container" "nerdctl logs -f <container_name>"
export extern "nerdctl logs" [
    --follow(-f)                                            # Follow log output
    --timestamps(-t)                                        # Show log timestamps
    --tail(-n): string                                      # Number of lines from end of logs or `all`
    --since: string                                         # Show logs since timestamp or relative duration
    --until: string                                         # Show logs before timestamp or relative duration
    --details                                               # Show extra attributes provided to logs
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
]

# List port mappings or a specific mapping for a container
export extern "nerdctl port" [
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
    private_port?: string                                   # Optional `<port>[/<proto>]`
]

# Stop one or more running containers
export extern "nerdctl stop" [
    --time(-t): int                                         # Seconds to wait before sending SIGKILL (default: 10)
    --signal(-s): string@$NERDCTL_SIGNALS                   # Stop signal to send (default: SIGTERM)
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Start one or more stopped containers
export extern "nerdctl start" [
    --attach(-a)                                            # Attach STDOUT/STDERR and forward signals
    --detach-keys: string                                   # Override key sequence for detaching
    --interactive(-i)                                       # Attach container STDIN
    --checkpoint: string                                    # Restore from checkpoint name
    --checkpoint-dir: directory                             # Custom checkpoint directory
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Restart one or more containers
export extern "nerdctl restart" [
    --time(-t): int                                         # Seconds to wait for stop before killing (default: 10)
    --signal(-s): string@$NERDCTL_SIGNALS                   # Signal to send to stop container
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Kill one or more running containers
export extern "nerdctl kill" [
    --signal(-s): string@$NERDCTL_SIGNALS                   # Signal to send to container (default: KILL)
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Remove one or more containers
@example "Remove stopped containers" "nerdctl rm <container1> <container2>"
export extern "nerdctl rm" [
    --force(-f)                                             # Force removal of running container (uses SIGKILL)
    --volumes(-v)                                           # Remove anonymous volumes associated with container
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Pause all processes within one or more containers
export extern "nerdctl pause" [
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Unpause all processes within one or more containers
export extern "nerdctl unpause" [
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Inspect changes to files or directories on a container's filesystem
export extern "nerdctl diff" [
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
]

# Block until one or more containers stop, then print exit codes
export extern "nerdctl wait" [
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Rename an existing container
export extern "nerdctl rename" [
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Existing container
    new_name: string                                        # New container name
]

# Attach local standard input, output, and error streams to a running container
export extern "nerdctl attach" [
    --detach-keys: string                                   # Override detach key sequence
    --no-stdin                                              # Do not attach STDIN
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Running container
]

# Execute the healthcheck command in a container
export extern "nerdctl healthcheck" [
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
]

# Export a container's filesystem as a tar archive
export extern "nerdctl export" [
    --output(-o): path                                      # Write archive to file instead of STDOUT
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
]

# Create a new image from a container's changes
export extern "nerdctl commit" [
    --author(-a): string                                    # Commit author (`Name <email>`)
    --message(-m): string                                   # Commit message
    --change(-c)*: string                                   # Apply Dockerfile instruction (`CMD`, `ENTRYPOINT`)
    --pause(-p)                                             # Pause container during commit (default: true)
    --compression: string@$NERDCTL_COMMIT_COMPRESSION       # Layer compression algorithm (`gzip`|`zstd`)
    --format: string@$NERDCTL_COMMIT_FORMATS                # Committed image format (`docker`|`oci`)
    --estargz                                               # Convert committed layer to eStargz
    --estargz-compression-level: int                        # eStargz compression level (1..9)
    --estargz-chunk-size: int                               # eStargz chunk size
    --estargz-min-chunk-size: int                           # Minimum bytes per gzip stream in eStargz
    --zstdchunked                                           # Convert committed layer to zstd:chunked
    --zstdchunked-compression-level: int                    # zstd:chunked compression level
    --zstdchunked-chunk-size: int                           # zstd:chunked chunk size
    --timeout: duration                                     # Commit timeout duration (default: 1h)
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Source container
    repository: string                                      # Target `REPOSITORY[:TAG]`
]

# Copy files/folders between a container and the local filesystem
export extern "nerdctl cp" [
    --follow-link(-L)                                       # Always follow symbolic links in source path
    --help(-h)                                              # Show command help
    src: nerdctl-cp-spec                                    # `CONTAINER:SRC_PATH` or local `SRC_PATH` / `-`
    dest: nerdctl-cp-spec                                   # `CONTAINER:DEST_PATH` or local `DEST_PATH` / `-`
]

# Display the running processes of a container
@options-first
export extern "nerdctl top" [
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
    ...ps_options: any                                      # Arguments forwarded to `ps`
]

# Display a live stream of container resource usage statistics
export extern "nerdctl stats" [
    --all(-a)                                               # Show all containers (default shows just running)
    --format: string                                        # Pretty-print stats using Go template
    --no-stream                                             # Disable streaming and print first sample only
    --no-trunc                                              # Do not truncate output
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Optional container filter list
]

# Build an image from a Dockerfile using BuildKit
export extern "nerdctl build" [
    ...nerdctl-build-flags
    context?: path                                          # Build context directory, archive, or URL
]

# List local images
export extern "nerdctl images" [
    ...nerdctl-images-flags
    repository?: string                                     # Optional `REPOSITORY[:TAG]` filter
]

# Pull an image from a registry (or `ipfs://` / `ipns://`)
@example "Pull an image from a container registry" "nerdctl pull <image>"
export extern "nerdctl pull" [
    --unpack: string@$NERDCTL_UNPACK_MODES                  # Unpack image layers (`auto`|`true`|`false`)
    --platform*: list<nerdctl-platform>                     # Pull content for specific platform(s)
    --all-platforms                                         # Pull content for all platforms
    ...nerdctl-verify-flags
    --soci-index-digest: string                             # Explicit SOCI index digest
    --quiet(-q)                                             # Suppress verbose progress output
    --ipfs-address: string                                  # Multiaddr of IPFS API
    --help(-h)                                              # Show command help
    image: string                                           # Image `NAME[:TAG|@DIGEST]`
]

# Push an image or repository to a registry (or `ipfs://` / `ipns://`)
export extern "nerdctl push" [
    --platform*: list<nerdctl-platform>                     # Push content for specific platform(s)
    --all-platforms                                         # Push content for all platforms
    --all-tags(-a)                                          # Push all local tags of repository
    --estargz                                               # Convert image to eStargz before pushing
    --ipfs-ensure-image                                     # Ensure entire image is local before IPFS push
    --ipfs-address: string                                  # Multiaddr of IPFS API
    --sign: string@$NERDCTL_SIGN_PROVIDERS                  # Sign pushed image (`none`|`cosign`|`notation`)
    --cosign-key: string                                    # Private key path, KMS URI, or K8s secret for cosign
    --notation-key-name: string                             # Notation key name from key list
    --soci-span-size: int                                   # SOCI span size in bytes
    --soci-min-layer-size: int                              # Minimum layer size in bytes to build SOCI zTOC
    --quiet(-q)                                             # Suppress verbose output
    --allow-nondistributable-artifacts                      # Allow pushing non-distributable foreign layers
    --help(-h)                                              # Show command help
    image: string                                           # Image `NAME[:TAG]`
]

# Load an image from a tar archive or STDIN
export extern "nerdctl load" [
    --input(-i): path                                       # Read from tar archive file instead of STDIN
    --quiet(-q)                                             # Suppress load progress output
    --platform*: list<nerdctl-platform>                     # Import content for specific platform(s)
    --all-platforms                                         # Import content for all platforms
    --help(-h)                                              # Show command help
]

# Save one or more images to a tar archive (STDOUT by default)
export extern "nerdctl save" [
    --output(-o): path                                      # Write archive to file instead of STDOUT
    --quiet(-q)                                             # Suppress save progress output
    --platform*: list<nerdctl-platform>                     # Export content for specific platform(s)
    --all-platforms                                         # Export content for all platforms
    --help(-h)                                              # Show command help
    ...images: string                                       # Image(s) to export
]

# Import a tarball to create a filesystem image
export extern "nerdctl import" [
    --message(-m): string                                   # Set commit message for imported image
    --platform: nerdctl-platform                            # Set target platform for imported image
    --help(-h)                                              # Show command help
    source: string                                          # Archive file path, URL, or `-`
    repository?: string                                     # Optional target `REPOSITORY[:TAG]`
]

# Create a target image tag that refers to a source image
export extern "nerdctl tag" [
    --help(-h)                                              # Show command help
    source_image: string                                    # Source `IMAGE[:TAG]`
    target_image: string                                    # Target `IMAGE[:TAG]`
]

# Remove one or more images
export extern "nerdctl rmi" [
    --force(-f)                                             # Force removal of image
    --async                                                 # Perform garbage collection asynchronously
    --help(-h)                                              # Show command help
    ...images: string                                       # Image(s) to remove
]

# Show the layer history of an image
export extern "nerdctl history" [
    --format(-f): string                                    # Format output with Go template
    --quiet(-q)                                             # Only print numeric layer IDs
    --human(-H)                                             # Print sizes and dates in human-readable format
    --no-trunc                                              # Do not truncate output
    --help(-h)                                              # Show command help
    image: string                                           # Target image
]

# Search a container registry for images
export extern "nerdctl search" [
    --no-trunc                                              # Do not truncate output
    --filter(-f)*: list<string>                             # Filter results (`stars=N`, `is-automated=true`, `is-official=true`)
    --limit: int                                            # Maximum number of search results
    --format: string                                        # Pretty-print search results using Go template
    --help(-h)                                              # Show command help
    term: string                                            # Registry search query
]

# Stream real-time events from containerd
export extern "nerdctl events" [
    --format: string                                        # Format events with Go template (e.g. `{{json .}}`)
    --filter(-f)*: list<string>                             # Filter events (`event=start`, `status=...`)
    --help(-h)                                              # Show command help
]

# Display system-wide containerd and host information
export extern "nerdctl info" [
    --mode: string@$NERDCTL_INSPECT_MODES                   # Output schema (`dockercompat`|`native`)
    --format(-f): string                                    # Format output with Go template
    --help(-h)                                              # Show command help
]

# Show nerdctl and containerd daemon version information
export extern "nerdctl version" [
    --format(-f): string                                    # Format version output with Go template
    --help(-h)                                              # Show command help
]

# Return low-level information on containers, images, networks, volumes, or namespaces
export extern "nerdctl inspect" [
    --size(-s)                                              # Display total file sizes (containers)
    --format(-f): string                                    # Format output with Go template
    --type: string@$NERDCTL_INSPECT_TYPES                   # Restrict lookup to object type
    --mode: string@$NERDCTL_INSPECT_MODES                   # Output schema (`dockercompat`|`native`)
    --help(-h)                                              # Show command help
    ...objects: string                                      # Target object names or IDs
]

# Log in to a container registry
export extern "nerdctl login" [
    --username(-u): string                                  # Registry username
    --password(-p): string                                  # Registry password
    --password-stdin                                        # Read registry password from STDIN
    --help(-h)                                              # Show command help
    server?: string                                         # Registry server hostname
]

# Log out from a container registry
export extern "nerdctl logout" [
    --help(-h)                                              # Show command help
    server?: string                                         # Registry server hostname
]

# Generate shell completion script
export extern "nerdctl completion" [
    --no-descriptions                                       # Disable completion descriptions
    --help(-h)                                              # Show command help
    shell: string@$NERDCTL_SHELLS                           # Target shell
]

# ---------------- Management command: container ----------------
# Manage containers
export extern "nerdctl container" [--help(-h)]

# Create and run a new container from an image
@options-first
@at-most-one [--no-healthcheck --health-cmd]
export extern "nerdctl container run" [
    --detach(-d)                                            # Run container in background and print ID
    --attach(-a)*: list<string@$NERDCTL_ATTACH_STREAMS>     # Attach to STDIN, STDOUT, or STDERR
    --sig-proxy                                             # Proxy received signals to container process
    --detach-keys: string                                   # Override detach key sequence
    ...nerdctl-create-common-flags
    image: string                                           # Container image or rootfs path
    command?: string                                        # Command to execute inside container
    ...args: any                                            # Arguments passed to container command
]

# Create a new container without starting it
@options-first
@at-most-one [--no-healthcheck --health-cmd]
export extern "nerdctl container create" [
    ...nerdctl-create-common-flags
    image: string                                           # Container image or rootfs path
    command?: string                                        # Command to execute inside container
    ...args: any                                            # Arguments passed to container command
]

# Run a command inside a running container
@options-first
export extern "nerdctl container exec" [
    --tty(-t)                                               # Allocate a pseudo-TTY
    --interactive(-i)                                       # Keep STDIN open
    --detach(-d)                                            # Run command in background
    --workdir(-w): string                                   # Working directory inside container
    --env(-e)*: nerdctl-env                                 # Set environment variables
    --env-file*: list<path>                                 # Read environment variables from file
    --privileged                                            # Give extended privileges to command
    --user(-u): nerdctl-user                                # Username or UID
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
    command: string                                         # Command to run
    ...args: any                                            # Command arguments
]

# Update resource configuration of one or more containers
export extern "nerdctl container update" [
    --cpus: float                                           # Number of CPUs
    --cpu-period: int                                       # CPU CFS period
    --cpu-quota: int                                        # CPU CFS quota
    --cpu-shares: int                                       # CPU shares
    --memory(-m): string                                    # Memory limit
    --memory-reservation: string                            # Memory soft limit
    --memory-swap: string                                   # Total memory + swap limit
    --kernel-memory: string                                 # Kernel memory limit
    --cpuset-cpus: string                                   # Allowed CPUs
    --cpuset-mems: string                                   # Allowed memory nodes
    --pids-limit: int                                       # Container PID limit
    --blkio-weight: int                                     # Block I/O weight
    --restart: nerdctl-restart-policy                       # Restart policy
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# List containers
export extern "nerdctl container ls(list)" [...nerdctl-ps-flags]

# Display detailed information on one or more containers
export extern "nerdctl container inspect" [
    --mode: string@$NERDCTL_INSPECT_MODES                   # Output schema (`dockercompat`|`native`)
    --size(-s)                                              # Display total file sizes
    --format(-f): string                                    # Format output with Go template
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Fetch the logs of a container
export extern "nerdctl container logs" [
    --follow(-f)                                            # Follow log output
    --timestamps(-t)                                        # Show timestamps
    --tail(-n): string                                      # Number of lines from end or `all`
    --since: string                                         # Show logs since timestamp/duration
    --until: string                                         # Show logs before timestamp/duration
    --details                                               # Show extra log attributes
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
]

# List port mappings or a specific mapping for a container
export extern "nerdctl container port" [
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
    private_port?: string                                   # Optional `<port>[/<proto>]`
]

# Remove one or more containers
export extern "nerdctl container rm" [
    --force(-f)                                             # Force removal of running container
    --volumes(-v)                                           # Remove anonymous volumes
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Stop one or more running containers
export extern "nerdctl container stop" [
    --time(-t): int                                         # Seconds to wait before SIGKILL
    --signal(-s): string@$NERDCTL_SIGNALS                   # Stop signal
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Start one or more stopped containers
export extern "nerdctl container start" [
    --attach(-a)                                            # Attach STDOUT/STDERR
    --detach-keys: string                                   # Override detach keys
    --interactive(-i)                                       # Attach STDIN
    --checkpoint: string                                    # Checkpoint name
    --checkpoint-dir: directory                             # Checkpoint directory
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Restart one or more containers
export extern "nerdctl container restart" [
    --time(-t): int                                         # Seconds to wait before killing
    --signal(-s): string@$NERDCTL_SIGNALS                   # Stop signal
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Kill one or more running containers
export extern "nerdctl container kill" [
    --signal(-s): string@$NERDCTL_SIGNALS                   # Signal to send
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Pause all processes within one or more containers
export extern "nerdctl container pause" [
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Unpause all processes within one or more containers
export extern "nerdctl container unpause" [
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Inspect changes to files or directories on a container's filesystem
export extern "nerdctl container diff" [
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
]

# Block until one or more containers stop, then print exit codes
export extern "nerdctl container wait" [
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Target container(s)
]

# Create a new image from a container's changes
export extern "nerdctl container commit" [
    --author(-a): string                                    # Commit author
    --message(-m): string                                   # Commit message
    --change(-c)*: string                                   # Apply Dockerfile instruction
    --pause(-p)                                             # Pause container during commit
    --compression: string@$NERDCTL_COMMIT_COMPRESSION       # Compression (`gzip`|`zstd`)
    --format: string@$NERDCTL_COMMIT_FORMATS                # Format (`docker`|`oci`)
    --estargz                                               # Convert layer to eStargz
    --estargz-compression-level: int                        # eStargz compression level
    --estargz-chunk-size: int                               # eStargz chunk size
    --estargz-min-chunk-size: int                           # eStargz minimum gzip chunk size
    --zstdchunked                                           # Convert layer to zstd:chunked
    --zstdchunked-compression-level: int                    # zstd:chunked compression level
    --zstdchunked-chunk-size: int                           # zstd:chunked chunk size
    --timeout: duration                                     # Commit timeout
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Source container
    repository: string                                      # Target `REPOSITORY[:TAG]`
]

# Rename an existing container
export extern "nerdctl container rename" [
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Existing container
    new_name: string                                        # New container name
]

# Remove all stopped containers
export extern "nerdctl container prune" [
    --force(-f)                                             # Do not prompt for confirmation
    --help(-h)                                              # Show command help
]

# Display a live stream of container resource usage statistics
export extern "nerdctl container stats" [
    --all(-a)                                               # Show all containers
    --format: string                                        # Go template format
    --no-stream                                             # Single snapshot without streaming
    --no-trunc                                              # Do not truncate output
    --help(-h)                                              # Show command help
    ...containers: string@nerdctl-containers                # Optional containers
]

# Attach local standard input, output, and error streams to a running container
export extern "nerdctl container attach" [
    --detach-keys: string                                   # Override detach keys
    --no-stdin                                              # Do not attach STDIN
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
]

# Execute the healthcheck command in a container
export extern "nerdctl container healthcheck" [
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
]

# Export a container's filesystem as a tar archive
export extern "nerdctl container export" [
    --output(-o): path                                      # Output tar file path
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
]

# Copy files/folders between a container and the local filesystem
export extern "nerdctl container cp" [
    --follow-link(-L)                                       # Always follow symlinks in source
    --help(-h)                                              # Show command help
    src: nerdctl-cp-spec                                    # Source spec
    dest: nerdctl-cp-spec                                   # Destination spec
]

# ---------------- Management command: image ----------------
# Manage images
export extern "nerdctl image" [--help(-h)]

# Build an image from a Dockerfile using BuildKit
export extern "nerdctl image build" [
    ...nerdctl-build-flags
    context?: path                                          # Build context path or URL
]

# List local images
export extern "nerdctl image ls(list)" [
    ...nerdctl-images-flags
    repository?: string                                     # Optional `REPOSITORY[:TAG]`
]

# Show the layer history of an image
export extern "nerdctl image history" [
    --format(-f): string                                    # Go template format
    --quiet(-q)                                             # Only show numeric IDs
    --human(-H)                                             # Human-readable sizes and dates
    --no-trunc                                              # Do not truncate output
    --help(-h)                                              # Show command help
    image: string                                           # Target image
]

# Pull an image from a registry (or `ipfs://` / `ipns://`)
export extern "nerdctl image pull" [
    --unpack: string@$NERDCTL_UNPACK_MODES                  # Unpack mode (`auto`|`true`|`false`)
    --platform*: list<nerdctl-platform>                     # Target platform(s)
    --all-platforms                                         # Pull all platforms
    ...nerdctl-verify-flags
    --soci-index-digest: string                             # SOCI index digest
    --quiet(-q)                                             # Suppress progress output
    --ipfs-address: string                                  # Multiaddr of IPFS API
    --help(-h)                                              # Show command help
    image: string                                           # Image `NAME[:TAG]`
]

# Push an image or repository to a registry (or `ipfs://` / `ipns://`)
export extern "nerdctl image push" [
    --platform*: list<nerdctl-platform>                     # Target platform(s)
    --all-platforms                                         # Push all platforms
    --all-tags(-a)                                          # Push all tags of image
    --estargz                                               # Convert to eStargz
    --ipfs-ensure-image                                     # Ensure image is locally available
    --ipfs-address: string                                  # Multiaddr of IPFS API
    --sign: string@$NERDCTL_SIGN_PROVIDERS                  # Sign image (`none`|`cosign`|`notation`)
    --cosign-key: string                                    # Cosign private key
    --notation-key-name: string                             # Notation signing key name
    --soci-span-size: int                                   # SOCI span size
    --soci-min-layer-size: int                              # Minimum layer size for SOCI zTOC
    --quiet(-q)                                             # Suppress progress output
    --allow-nondistributable-artifacts                      # Allow non-distributable blobs
    --help(-h)                                              # Show command help
    image: string                                           # Image `NAME[:TAG]`
]

# Load an image from a tar archive or STDIN
export extern "nerdctl image load" [
    --input(-i): path                                       # Input tar archive
    --quiet(-q)                                             # Suppress output
    --platform*: list<nerdctl-platform>                     # Specific platform(s)
    --all-platforms                                         # All platforms
    --help(-h)                                              # Show command help
]

# Save one or more images to a tar archive (STDOUT by default)
export extern "nerdctl image save" [
    --output(-o): path                                      # Output tar archive
    --quiet(-q)                                             # Suppress output
    --platform*: list<nerdctl-platform>                     # Specific platform(s)
    --all-platforms                                         # All platforms
    --help(-h)                                              # Show command help
    ...images: string                                       # Image(s) to save
]

# Import a tarball to create a filesystem image
export extern "nerdctl image import" [
    --message(-m): string                                   # Commit message
    --platform: nerdctl-platform                            # Target platform
    --help(-h)                                              # Show command help
    source: string                                          # Tarball path, URL, or `-`
    repository?: string                                     # Target `REPOSITORY[:TAG]`
]

# Create a target image tag that refers to a source image
export extern "nerdctl image tag" [
    --help(-h)                                              # Show command help
    source_image: string                                    # Source image
    target_image: string                                    # Target image tag
]

# Remove one or more images
export extern "nerdctl image rm(remove)" [
    --force(-f)                                             # Force removal
    --async                                                 # Asynchronous GC
    --help(-h)                                              # Show command help
    ...images: string                                       # Image(s) to remove
]

# Display detailed information on one or more images
export extern "nerdctl image inspect" [
    --mode: string@$NERDCTL_INSPECT_MODES                   # Output schema (`dockercompat`|`native`)
    --format(-f): string                                    # Go template format
    --platform: nerdctl-platform                            # Inspect specific platform
    --help(-h)                                              # Show command help
    ...images: string                                       # Image(s) to inspect
]

# Convert an image to another format (eStargz, zstd:chunked, Nydus, OverlayBD, SOCI, EROFS)
export extern "nerdctl image convert" [
    --format: string                                        # Output format Go template
    --estargz                                               # Convert layers to eStargz
    --estargz-record-in: path                               # Read `ctr-remote optimize` record file
    --estargz-compression-level: int                        # eStargz compression level
    --estargz-chunk-size: int                               # eStargz chunk size
    --estargz-min-chunk-size: int                           # Minimum gzip stream bytes
    --estargz-external-toc                                  # Separate TOC JSON into external image
    --estargz-keep-diff-id                                  # Convert without changing diffID
    --estargz-gzip-helper: string@$NERDCTL_GZIP_HELPERS     # Decompression helper (`pigz`|`igzip`|`gzip`)
    --zstd                                                  # Convert layers to zstd
    --zstd-compression-level: int                           # zstd compression level
    --zstdchunked                                           # Convert layers to zstd:chunked
    --zstdchunked-record-in: path                           # Read zstd:chunked record file
    --zstdchunked-compression-level: int                    # zstd:chunked compression level
    --zstdchunked-chunk-size: int                           # zstd:chunked chunk size
    --nydus                                                 # Convert OCI image to Nydus image
    --nydus-builder-path: path                              # Path to `nydus-image` binary
    --nydus-work-dir: directory                             # Work directory for Nydus conversion
    --nydus-prefetch-patterns: string                       # File path patterns to prefetch
    --nydus-compressor: string@$NERDCTL_NYDUS_COMPRESSORS   # Nydus compressor (`none`|`lz4_block`|`zstd`)
    --overlaybd                                             # Convert tar.gz layers to OverlayBD
    --overlaybd-fs-type: string                             # Filesystem type for OverlayBD (default: ext4)
    --overlaybd-dbstr: string                               # Database config string for OverlayBD
    --overlaybd-vsize: int                                  # Virtual block device size in GB (default: 64)
    --soci                                                  # Convert image to SOCI Index v2
    --soci-min-layer-size: int                              # Minimum layer size for SOCI conversion
    --soci-span-size: int                                   # SOCI span size
    --erofs: string@$NERDCTL_EROFS_MODES                    # Convert layers to EROFS (`raw`|`zstd`)
    --erofs-compressors: string                             # `mkfs.erofs` compressor options
    --erofs-mkfs-options: string                            # Extra `mkfs.erofs` options
    --uncompress                                            # Convert tar.gz layers to uncompressed tar
    --oci                                                   # Convert Docker media types to OCI media types
    --platform*: list<nerdctl-platform>                     # Convert specific platform(s)
    --all-platforms                                         # Convert all platforms
    --help(-h)                                              # Show command help
    source_ref: string                                      # Source image reference
    ...target_refs: string                                  # Target image reference(s)
]

# Encrypt the layers of an image
export extern "nerdctl image encrypt" [
    ...nerdctl-crypt-flags
    source_ref: string                                      # Source plaintext image reference
    ...target_refs: string                                  # Target encrypted image reference(s)
]

# Decrypt the layers of an image
export extern "nerdctl image decrypt" [
    ...nerdctl-crypt-flags
    source_ref: string                                      # Source encrypted image reference
    ...target_refs: string                                  # Target decrypted image reference(s)
]

# Remove unused images
export extern "nerdctl image prune" [
    --all(-a)                                               # Remove all unused images, not just dangling
    --filter*: list<string>                                 # Filter images (`until=...`, `label=...`)
    --force(-f)                                             # Do not prompt for confirmation
    --help(-h)                                              # Show command help
]

# ---------------- Management command: builder ----------------
# Manage builds
export extern "nerdctl builder" [--help(-h)]

# Build an image from a Dockerfile using BuildKit
export extern "nerdctl builder build" [
    ...nerdctl-build-flags
    context?: path                                          # Build context path or URL
]

# Remove the build cache
export extern "nerdctl builder prune" [
    --buildkit-host: string                                 # BuildKit daemon address
    --all(-a)                                               # Remove all unused build cache
    --force(-f)                                             # Do not prompt for confirmation
    --help(-h)                                              # Show command help
]

# Debug a Dockerfile build interactively
export extern "nerdctl builder debug" [
    --file(-f): path                                        # Name of Dockerfile
    --target: string                                        # Target build stage to debug
    --build-arg*: nerdctl-env                               # Build-time variables
    --image: string                                         # Image to use for debugging stage
    --ssh*: string                                          # Forward SSH agent/keys to build
    --secret*: string                                       # Expose secret to build
    --help(-h)                                              # Show command help
    context?: path                                          # Build context directory
]

# ---------------- Management command: network ----------------
# Manage networks
export extern "nerdctl network" [--help(-h)]

# List networks
export extern "nerdctl network ls(list)" [
    --quiet(-q)                                             # Only display network IDs
    --filter(-f)*: list<string>                             # Filter networks (`name=...`, `driver=...`)
    --format: string                                        # Format output with Go template
    --help(-h)                                              # Show command help
]

# Display detailed information on one or more networks
export extern "nerdctl network inspect" [
    --mode: string@$NERDCTL_INSPECT_MODES                   # Output schema (`dockercompat`|`native`)
    --format(-f): string                                    # Format output with Go template
    --help(-h)                                              # Show command help
    ...networks: string@nerdctl-networks                    # Network(s) to inspect
]

# Create a network
export extern "nerdctl network create" [
    --driver(-d): string@$NERDCTL_NET_DRIVERS               # Network driver (`bridge`|`macvlan`|`ipvlan`)
    --opt(-o)*: nerdctl-kv                                  # Driver-specific options (`mtu=9000`, `mode=bridge`)
    --ipam-driver: string@$NERDCTL_IPAM_DRIVERS             # IPAM driver (`default`|`host-local`|`dhcp`)
    --ipam-opt*: nerdctl-kv                                 # IPAM driver options
    --subnet*: string                                       # Subnet in CIDR format (`10.5.0.0/16`)
    --gateway*: string                                      # IPv4 or IPv6 gateway address
    --ip-range*: string                                     # Allocate container IP from CIDR sub-range
    --aux-address*: nerdctl-kv                              # Reserved auxiliary addresses (`name=IP`)
    --label*: nerdctl-kv                                    # Network metadata labels
    --ipv4                                                  # Enable IPv4 networking (default: true)
    --ipv6                                                  # Enable IPv6 networking
    --internal                                              # Restrict external network access
    --help(-h)                                              # Show command help
    network: string                                         # Name of network to create
]

# Remove one or more networks
export extern "nerdctl network rm(remove)" [
    --help(-h)                                              # Show command help
    ...networks: string@nerdctl-networks                    # Network(s) to remove
]

# Remove all unused networks
export extern "nerdctl network prune" [
    --force(-f)                                             # Do not prompt for confirmation
    --help(-h)                                              # Show command help
]

# ---------------- Management command: volume ----------------
# Manage volumes
export extern "nerdctl volume" [--help(-h)]

# List volumes
export extern "nerdctl volume ls(list)" [
    --quiet(-q)                                             # Only display volume names
    --format: string                                        # Format output with Go template
    --size(-s)                                              # Display disk usage of volumes
    --filter(-f)*: list<string>                             # Filter volumes (`name=...`, `label=...`, `size=...`)
    --help(-h)                                              # Show command help
]

# Display detailed information on one or more volumes
export extern "nerdctl volume inspect" [
    --format(-f): string                                    # Format output with Go template
    --size(-s)                                              # Display disk usage of volume
    --help(-h)                                              # Show command help
    ...volumes: string@nerdctl-volumes                      # Volume(s) to inspect
]

# Create a volume
export extern "nerdctl volume create" [
    --label*: nerdctl-kv                                    # Set metadata label on volume
    --help(-h)                                              # Show command help
    volume?: string                                         # Optional volume name (anonymous if omitted)
]

# Remove one or more volumes
export extern "nerdctl volume rm(remove)" [
    --force(-f)                                             # Force removal of volume
    --help(-h)                                              # Show command help
    ...volumes: string@nerdctl-volumes                      # Volume(s) to remove
]

# Remove all unused volumes
export extern "nerdctl volume prune" [
    --all(-a)                                               # Remove all unused volumes, not just anonymous
    --force(-f)                                             # Do not prompt for confirmation
    --help(-h)                                              # Show command help
]

# ---------------- Management command: namespace (alias: ns) ----------------
# Manage containerd namespaces
export extern "nerdctl namespace(ns)" [--help(-h)]

# List containerd namespaces
export extern "nerdctl namespace ls(list)" [
    --quiet(-q)                                             # Only display namespace names
    --format(-f): string                                    # Format output with Go template
    --help(-h)                                              # Show command help
]

# Display detailed information on one or more namespaces
export extern "nerdctl namespace inspect" [
    --format(-f): string                                    # Format output with Go template
    --help(-h)                                              # Show command help
    ...namespaces: string@nerdctl-namespaces                # Namespace(s) to inspect
]

# Create a containerd namespace
export extern "nerdctl namespace create" [
    --label(-l)*: nerdctl-kv                                # Set labels for namespace
    --help(-h)                                              # Show command help
    namespace: string                                       # New namespace name
]

# Update the labels of a namespace
export extern "nerdctl namespace update" [
    --label(-l)*: nerdctl-kv                                # Updated namespace label(s) (`key=value`)
    --help(-h)                                              # Show command help
    namespace: string@nerdctl-namespaces                    # Target namespace
]

# Remove one or more namespaces
export extern "nerdctl namespace remove(rm)" [
    --cgroup(-c)                                            # Delete the namespace's cgroup
    --help(-h)                                              # Show command help
    ...namespaces: string@nerdctl-namespaces                # Namespace(s) to remove
]

# ---------------- Management command: system ----------------
# Manage the host system
export extern "nerdctl system" [--help(-h)]

# Show disk usage
export extern "nerdctl system df" [
    --verbose(-v)                                           # Show detailed space usage per object
    --format: string                                        # Format output with Go template
    --help(-h)                                              # Show command help
]

# Stream real-time events from containerd
export extern "nerdctl system events" [
    --format: string                                        # Format events with Go template
    --filter(-f)*: list<string>                             # Filter events
    --help(-h)                                              # Show command help
]

# Display system-wide information
export extern "nerdctl system info" [
    --mode: string@$NERDCTL_INSPECT_MODES                   # Output schema (`dockercompat`|`native`)
    --format(-f): string                                    # Format output with Go template
    --help(-h)                                              # Show command help
]

# Remove unused data
export extern "nerdctl system prune" [
    --all(-a)                                               # Remove all unused images, not just dangling
    --force(-f)                                             # Do not prompt for confirmation
    --volumes                                               # Prune unused volumes as well
    --help(-h)                                              # Show command help
]

# ---------------- Management command: manifest ----------------
# Manage image manifests and indexes
export extern "nerdctl manifest" [--help(-h)]

# Display a manifest or image index
export extern "nerdctl manifest inspect" [
    --verbose                                               # Include verbose layer and platform details
    --insecure                                              # Allow communication with insecure registry
    --help(-h)                                              # Show command help
    manifest: string                                        # Manifest or index reference
]

# Create a local manifest list or index
export extern "nerdctl manifest create" [
    --amend                                                 # Amend existing manifest list/index
    --insecure                                              # Allow communication with insecure registry
    --help(-h)                                              # Show command help
    index: string                                           # Target index / manifest list name
    ...manifests: string                                    # Member manifest references
]

# Add platform information to a manifest list entry
export extern "nerdctl manifest annotate" [
    --os: string@$NERDCTL_OS                                # Set operating system
    --arch: string@$NERDCTL_ARCH                            # Set CPU architecture
    --os-version: string                                    # Set OS version
    --variant: string                                       # Set architecture variant
    --os-features*: string                                  # Set required OS features
    --help(-h)                                              # Show command help
    index: string                                           # Target index / manifest list
    manifest: string                                        # Member manifest to annotate
]

# Push a manifest list or index to a registry
export extern "nerdctl manifest push" [
    --insecure                                              # Allow communication with insecure registry
    --purge                                                 # Remove local manifest list after pushing
    --help(-h)                                              # Show command help
    index: string                                           # Index / manifest list to push
]

# Remove one or more local manifest lists
export extern "nerdctl manifest rm" [
    --help(-h)                                              # Show command help
    ...indexes: string                                      # Index / manifest list(s) to remove
]

# ---------------- Management command: checkpoint ----------------
# Manage container checkpoints
export extern "nerdctl checkpoint" [--help(-h)]

# Create a checkpoint from a running container
export extern "nerdctl checkpoint create" [
    --leave-running                                         # Leave container running after checkpointing
    --checkpoint-dir: directory                             # Custom checkpoint storage directory
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Running container
    checkpoint: string                                      # Checkpoint name
]

# List the checkpoints of a container
export extern "nerdctl checkpoint ls(list)" [
    --checkpoint-dir: directory                             # Custom checkpoint storage directory
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
]

# Remove a checkpoint
export extern "nerdctl checkpoint rm(remove)" [
    --checkpoint-dir: directory                             # Custom checkpoint storage directory
    --help(-h)                                              # Show command help
    container: string@nerdctl-containers                    # Target container
    checkpoint: string                                      # Checkpoint name
]

# ---------------- Management command: apparmor ----------------
# Manage AppArmor profiles
export extern "nerdctl apparmor" [--help(-h)]

# List the loaded AppArmor profiles
export extern "nerdctl apparmor ls(list)" [
    --quiet(-q)                                             # Only display profile names
    --format: string                                        # Format output with Go template
    --help(-h)                                              # Show command help
]

# Display the default AppArmor profile
export extern "nerdctl apparmor inspect" [
    --help(-h)                                              # Show command help
]

# Load the default AppArmor profile
export extern "nerdctl apparmor load" [
    --help(-h)                                              # Show command help
]

# Unload an AppArmor profile
export extern "nerdctl apparmor unload" [
    --help(-h)                                              # Show command help
    profile?: string@nerdctl-apparmor-profiles              # AppArmor profile name (default: nerdctl-default)
]

# ---------------- Management command: ipfs ----------------
# Distribute images over IPFS
export extern "nerdctl ipfs" [--help(-h)]
# Run a read-only registry backed by IPFS
export extern "nerdctl ipfs registry" [--help(-h)]

# Serve a read-only registry backed by IPFS on localhost
export extern "nerdctl ipfs registry serve" [
    --listen-registry: string                               # Local address to listen on (default: localhost:5050)
    --ipfs-address: string                                  # Multiaddr of IPFS API
    --read-retry-num: int                                   # Retry count on IPFS read failures
    --read-timeout: duration                                # Timeout duration per IPFS read request
    --help(-h)                                              # Show command help
]

# ---------------- Management command: compose ----------------
# Define and run multi-container applications
@global
export extern "nerdctl compose" [
    --file(-f)*: path                                       # Alternate Compose file(s)
    --project-directory: directory                          # Alternate working directory
    --project-name(-p): string                              # Alternate Compose project name
    --env-file: path                                        # Alternate environment `.env` file
    --ipfs-address: string                                  # Multiaddr of IPFS API
    --profile*: string                                      # Enable Compose profile(s)
    --help(-h)                                              # Show command help
]

# Create and start containers
@at-most-one [--detach --abort-on-container-exit]
@at-most-one [--build --no-build]
@at-most-one [--force-recreate --no-recreate]
export extern "nerdctl compose up" [
    --detach(-d)                                            # Run service containers in background
    --abort-on-container-exit                               # Stop all containers if any container exits
    --no-build                                              # Do not build missing images
    --no-color                                              # Produce monochrome output
    --no-log-prefix                                         # Omit service name prefix in logs
    --build                                                 # Build images before starting containers
    --ipfs                                                  # Allow pulling base images from IPFS during build
    --quiet-pull                                            # Pull without printing progress information
    --remove-orphans                                        # Remove containers for services not in Compose file
    --force-recreate                                        # Recreate containers even if config/image unchanged
    --no-recreate                                           # Do not recreate existing containers
    --scale*: nerdctl-scale-spec                            # Scale `SERVICE=NUM` instances
    --pull: string@$NERDCTL_PULL_POLICIES                   # Image pull policy (`always`|`missing`|`never`)
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional target service(s)
]

# Stop and remove containers, networks and volumes
export extern "nerdctl compose down" [
    --volumes(-v)                                           # Remove named and anonymous volumes
    --remove-orphans                                        # Remove containers for services not in Compose file
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional target service(s)
]

# Build or rebuild services
export extern "nerdctl compose build" [
    --build-arg*: nerdctl-env                               # Build-time variables for services
    --no-cache                                              # Do not use cache when building
    --progress: string@$NERDCTL_PROGRESS_MODES              # Build progress output mode
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s) to build
]

# Validate and view the Compose file
export extern "nerdctl compose config" [
    --quiet(-q)                                             # Only validate configuration without printing
    --services                                              # Print service names, one per line
    --volumes                                               # Print volume names, one per line
    --hash: string                                          # Print service config hash (`*` for all services)
    --help(-h)                                              # Show command help
]

# Copy files between a service container and the local filesystem
export extern "nerdctl compose cp" [
    --dry-run                                               # Test copy operation without modifying files
    --follow-link(-L)                                       # Always follow symlinks in source path
    --index: int                                            # Replica container index when service is scaled
    --help(-h)                                              # Show command help
    src: nerdctl-compose-cp-spec                            # `SERVICE:SRC_PATH` or local `SRC_PATH` / `-`
    dest: nerdctl-compose-cp-spec                           # `SERVICE:DEST_PATH` or local `DEST_PATH` / `-`
]

# Create containers for services
@at-most-one [--build --no-build]
@at-most-one [--force-recreate --no-recreate]
export extern "nerdctl compose create" [
    --build                                                 # Build images before creating containers
    --no-build                                              # Do not build missing images
    --force-recreate                                        # Recreate containers even if unchanged
    --no-recreate                                           # Do not recreate existing containers
    --pull: string@$NERDCTL_PULL_POLICIES                   # Pull policy (`always`|`missing`|`never`)
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Stream container events for services
export extern "nerdctl compose events" [
    --format: string                                        # Format events with Go template (e.g. `{{json .}}`)
    --filter(-f)*: list<string>                             # Filter events by condition
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Run a command in a running service container
@options-first
export extern "nerdctl compose exec" [
    --no-TTY(-T)                                            # Disable pseudo-TTY allocation
    --detach(-d)                                            # Run command in background
    --workdir(-w): string                                   # Working directory inside container
    --env(-e)*: nerdctl-env                                 # Set environment variables
    --privileged                                            # Give extended privileges to command
    --user(-u): nerdctl-user                                # Username or UID (`<user>[:<group>]`)
    --index: int                                            # Replica index (default: 1)
    --interactive(-i)                                       # Keep STDIN open
    --tty(-t)                                               # Allocate pseudo-TTY
    --help(-h)                                              # Show command help
    service: string@nerdctl-compose-services                # Target Compose service
    command: string                                         # Command to execute
    ...args: any                                            # Arguments passed to command
]

# List the images used by service containers
export extern "nerdctl compose images" [
    --format: string                                        # Output format (`json`)
    --quiet(-q)                                             # Only show numeric image IDs
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Force stop service containers
export extern "nerdctl compose kill" [
    --signal(-s): string@$NERDCTL_SIGNALS                   # Signal to send (default: SIGKILL)
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Show the logs of service containers
export extern "nerdctl compose logs" [
    --follow(-f)                                            # Follow log output
    --timestamps(-t)                                        # Show timestamps
    --tail: string                                          # Number of lines from end of logs or `all`
    --no-color                                              # Monochrome output
    --no-log-prefix                                         # Omit container prefix in logs
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# List Compose projects
export extern "nerdctl compose ls" [
    --all(-a)                                               # Show stopped Compose projects as well
    --quiet(-q)                                             # Only display project names
    --format: string@$NERDCTL_COMPOSE_FORMATS               # Output format (`table`|`json`)
    --filter*: string                                       # Filter projects (`name=REGEXP`)
    --help(-h)                                              # Show command help
]

# Pause services
export extern "nerdctl compose pause" [
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Unpause services
export extern "nerdctl compose unpause" [
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Print the public port of a port binding
export extern "nerdctl compose port" [
    --index: int                                            # Replica container index (default: 1)
    --protocol: string@$NERDCTL_PORT_PROTOS                 # Port transport protocol (`tcp`|`udp`)
    --help(-h)                                              # Show command help
    service: string@nerdctl-compose-services                # Target service
    private_port: int                                       # Container private port
]

# List the containers of services
export extern "nerdctl compose ps" [
    --format: string@$NERDCTL_COMPOSE_FORMATS               # Output format (`table`|`json`)
    --filter: string                                        # Filter containers by condition
    --status*: string@$NERDCTL_COMPOSE_STATUSES             # Filter services by container status
    --quiet(-q)                                             # Only display container IDs
    --services                                              # Display service names
    --all(-a)                                               # Show all containers including stopped
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Pull service images
export extern "nerdctl compose pull" [
    --quiet(-q)                                             # Pull without progress output
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Push service images
export extern "nerdctl compose push" [
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Restart service containers
export extern "nerdctl compose restart" [
    --timeout(-t): int                                      # Seconds to wait before killing (default: 10)
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Remove stopped service containers
export extern "nerdctl compose rm" [
    --force(-f)                                             # Do not prompt for confirmation
    --stop(-s)                                              # Stop running containers before removing
    --volumes(-v)                                           # Remove anonymous volumes attached to containers
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Run a one-off command on a service
@options-first
@at-most-one [--build --no-build]
export extern "nerdctl compose run" [
    --detach(-d)                                            # Run container in background
    --no-build                                              # Do not build missing image
    --no-color                                              # Monochrome output
    --no-log-prefix                                         # Omit log prefix
    --build                                                 # Build image before starting container
    --quiet-pull                                            # Pull without progress information
    --remove-orphans                                        # Remove orphan containers
    --name: string                                          # Assign explicit container name
    --no-deps                                               # Do not start linked services
    --interactive(-i)                                       # Keep STDIN open (default: true)
    --rm                                                    # Remove container automatically on exit
    --user(-u): nerdctl-user                                # Username or UID (`<user>[:<group>]`)
    --volume(-v)*: string                                   # Bind mount a volume
    --entrypoint*: string                                   # Overwrite image default ENTRYPOINT
    --env(-e)*: nerdctl-env                                 # Set environment variables
    --label(-l)*: nerdctl-kv                                # Set container labels
    --workdir(-w): string                                   # Working directory inside container
    --publish*: list<nerdctl-port-publish>                  # Publish container ports to host
    --service-ports                                         # Enable and map service's configured ports
    --help(-h)                                              # Show command help
    service: string@nerdctl-compose-services                # Target Compose service
    command?: string                                        # Optional one-off command
    ...args: any                                            # Command arguments
]

# Set the number of containers of services
export extern "nerdctl compose scale" [
    --no-deps                                               # Do not start linked services
    --help(-h)                                              # Show command help
    ...specs: nerdctl-scale-spec                            # `SERVICE=REPLICAS` specifications
]

# Start services
export extern "nerdctl compose start" [
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Display a live stream of the resource usage of services
export extern "nerdctl compose stats" [
    --all(-a)                                               # Show all containers
    --format: string                                        # Format stats with Go template
    --no-stream                                             # Pull first sample only
    --no-trunc                                              # Do not truncate output
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Stop services
export extern "nerdctl compose stop" [
    --timeout(-t): int                                      # Seconds to wait before killing (default: 10)
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Display the running processes of service containers
export extern "nerdctl compose top" [
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Optional service(s)
]

# Show the Compose version
export extern "nerdctl compose version" [
    --format(-f): string@$NERDCTL_COMPOSE_VERSION_FORMATS   # Output format (`pretty`|`json`)
    --short                                                 # Print Compose version number only
    --help(-h)                                              # Show command help
]

# Block until service containers stop
export extern "nerdctl compose wait" [
    --down-project                                          # Tear down project when containers stop
    --help(-h)                                              # Show command help
    ...services: string@nerdctl-compose-services            # Service(s) to wait on
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
