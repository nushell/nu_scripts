# Completions for podman, written in the completion language.
#
# Containers, images, pods, networks, volumes, connections and compose services come from
# `podman … --format json`, described by image, status, size or driver; commands that act on a
# running container are offered only the running ones. `--publish` reads
# `[ip:]host:container[/proto]`, `--volume` reads `source:destination[:options]` with volumes and
# directories as sources, and `--env` reads `NAME=value`. `podman run IMAGE COMMAND…` completes
# the command. `podman-containers`, `podman-images`, `podman-volumes` and `podman-networks` are
# also user-facing commands that return tables.

# podman's JSON output for `args`, or nothing on any failure.
def --wrapped podman-json [...args: string]: nothing -> list<any> {
    try {
        let out = ^podman ...$args --format json | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout | from json | if ($in | describe) =~ '^(list|table)' { $in } else { [] }
    } catch { [] }
}

# A container's first name (podman reports `Names` as a list).
def first-name []: any -> string {
    let names = $in
    if ($names | describe | str starts-with 'list') { $names | first } else { $names }
}

# The containers, running or not: `name`, `id`, `image`, `state` (running, exited …) and the
# readable `status` ("Up 2 hours").
@refresh 2sec
@example "Names of the containers that are running" { podman-containers | where state == running | get name }
@example "Containers started from an image" { podman-containers | where image =~ nginx }
export def podman-containers []: nothing -> table<name: string, id: string, image: string, state: string, status: string, description: string> {
    podman-json ps --all | each {|c|
        let name = $c.Names | first-name
        {name: $name, id: ($c.Id | str substring 0..<12), image: $c.Image, state: ($c.State | str lowercase), status: $c.Status, description: $"($c.Image) — ($c.Status)"}
    }
}

# The images: `image` as people name them (`repository:tag`, or the id of an untagged one),
# `repository`, `tag`, `id` and `size`.
@refresh 5sec
@example "The images over a gigabyte" { podman-images | where size > 1gb | get image }
@example "Every tag of one repository" { podman-images | where repository =~ alpine | get tag }
export def podman-images []: nothing -> table<image: string, repository: string, tag: string, id: string, size: filesize, description: string> {
    podman-json images | each {|i|
        let names = $i.Names? | default []
        let id = $i.Id | str substring 0..<12
        let size = $i.Size? | default 0 | into filesize
        let created = $i.CreatedAt? | default ''
        if ($names | is-empty) {
            [{image: $id, repository: '<none>', tag: '<none>', id: $id, size: $size, description: $"untagged, ($size)"}]
        } else {
            $names | each {|n|
                let parts = $n | parse --regex '^(?<repository>.+):(?<tag>[^:/]+)$'
                let repository = $parts.0?.repository? | default $n
                let tag = $parts.0?.tag? | default latest
                {image: $n, repository: $repository, tag: $tag, id: $id, size: $size, description: $"($id), ($size)"}
            }
        }
    } | flatten
}

# The pods: `name`, `status` and how many containers each has.
@refresh 2sec
export def podman-pods []: nothing -> table<name: string, status: string, description: string> {
    podman-json pod ps | each {|p| {name: $p.Name, status: ($p.Status | str lowercase), description: $"($p.Status), ($p.Containers | length) containers"} }
}

# The networks: `name`, `id` and `driver`.
@refresh 10sec
@example "Names of the bridge networks" { podman-networks | where driver == bridge | get name }
export def podman-networks []: nothing -> table<name: string, id: string, driver: string, description: string> {
    podman-json network ls | each {|n| {name: $n.name, id: ($n.id | str substring 0..<12), driver: $n.driver, description: $n.driver} }
}

# The volumes: `name` and `driver`.
@refresh 10sec
@example "Names of the local volumes" { podman-volumes | where driver == local | get name }
export def podman-volumes []: nothing -> table<name: string, driver: string, description: string> {
    podman-json volume ls | each {|v| {name: $v.Name, driver: $v.Driver, description: $"($v.Driver) volume"} }
}

# The system connections, by name, with their URI.
@refresh 30sec
export def podman-connections []: nothing -> table<name: string, description: string> {
    podman-json system connection ls | each {|c| {name: $c.Name, description: (if $c.Default { $"default, ($c.URI)" } else { $c.URI })} }
}

# The services of the compose project in the working directory.
@refresh --watch [compose.yaml compose.yml docker-compose.yaml docker-compose.yml podman-compose.yaml]
export def podman-compose-services []: nothing -> list<string> {
    try {
        let out = ^podman compose config --services | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

# A published port: `[ip:][host[-end]:]container[-end][/protocol]`, such as `8080:80` or
# `127.0.0.1:5432:5432/tcp`.
type podman-port = [(ip: string@none ":")? (host: string@none ":")? container: string@none ("/" string@[tcp udp sctp])?]

# A volume: `[source:]destination[:options]`, the source a volume or a host path.
type podman-volume = [(source: string@podman-volumes.name | path) ":" destination: string@none (":" list<string@[ro rw z Z O U copy nocopy rshared shared rslave slave rprivate private noexec exec nosuid suid nodev dev]>)?]

# An environment assignment: `NAME=value`.
type podman-env = [name: string@env "=" text]

# podman's top-level shorthands for container, image and system commands (`podman run` is
# `podman container run`).
@refresh once
def podman-shorthands []: nothing -> table<name: string, expansion: string, description: string> {
    [
        [name expansion description];
        [run "container run" "Run a command in a new container"]
        [create "container create" "Create a container without starting it"]
        [exec "container exec" "Run a command in a running container"]
        [ps "container list" "List the containers"]
        [logs "container logs" "Print the logs of containers"]
        [stop "container stop" "Stop running containers"]
        [restart "container restart" "Restart containers"]
        [start "container start" "Start containers"]
        [rm "container rm" "Remove containers"]
        [kill "container kill" "Send a signal to running containers"]
        [attach "container attach" "Attach to a running container"]
        [top "container top" "Show the processes of a container"]
        [stats "container stats" "Show the resource usage of containers"]
        [cp "container cp" "Copy files between a container and the host"]
        [pause "container pause" "Pause the processes of containers"]
        [unpause "container unpause" "Resume paused containers"]
        [port "container port" "List a container's port mappings"]
        [rename "container rename" "Rename a container"]
        [diff "container diff" "Show the changes to a container's file system"]
        [export "container export" "Export a container's file system as a tar archive"]
        [commit "container commit" "Create an image from a container's changes"]
        [wait "container wait" "Wait for containers to stop and print their exit codes"]
        [build "image build" "Build an image from a Containerfile"]
        [images "image list" "List the images"]
        [rmi "image remove" "Remove images"]
        [pull "image pull" "Pull an image from a registry"]
        [push "image push" "Push an image to a registry"]
        [tag "image tag" "Add a name to an image"]
        [save "image save" "Save images to an archive"]
        [load "image load" "Load images from an archive"]
        [history "image history" "Show the history of an image"]
        [info "system info" "Show information about the host and podman"]
        [events "system events" "Print the events of the podman service"]
    ]
}

# Manage pods, containers and images.
@expand podman-shorthands
export extern podman [
    shorthand?: string@podman-shorthands.name         # Shorthand of a container, image or system command
    --cdi-spec-dir: directory                         # Set the CDI spec directory path (may be set multiple times)
    --cgroup-manager: string@[cgroupfs systemd]       # Cgroup manager to use
    --config: directory                               # Location of authentication config file
    --conmon: path                                    # Path of the conmon binary
    --connection(-c): string@podman-connections.name  # Connection to use for remote Podman service
    --events-backend: string@[file journald none]     # Events backend to use
    --hooks-dir: directory                            # Set the OCI hooks directory path (may be set multiple times)
    --identity: path                                  # Path to SSH identity file
    --imagestore: directory                           # Path to the 'image store', different from 'graph root'
    --log-level: string@[trace debug info warn warning error fatal panic]  # Log messages above specified level
    --module: string@none                             # Load the containers.conf(5) module
    --network-cmd-path: path                          # Path to the command for configuring the network
    --network-config-dir: directory                   # Path of the configuration directory for networks
    --out: path                                       # Send output (stdout) from podman to a file
    --remote(-r)                                      # Access remote Podman service
    --root: directory                                 # Path to the graph root directory where images, containers, etc. are stored
    --runroot: directory                              # Path to the 'run directory' where all state information is stored
    --runtime: string@none                            # Path to the OCI-compatible binary used to run containers
    --runtime-flag: string@none                       # Add global flags for the container runtime
    --ssh: string@[golang native]                     # Define the ssh mode
    --storage-driver: string@none                     # Select which storage driver is used to manage storage of images and containers
    --storage-opt: string@none                        # Used to pass an option to the storage driver
    --syslog                                          # Output podman-internal logs to syslog as well as the console
    --tls-ca: path                                    # Trust certs signed only by this CA
    --tls-cert: path                                  # Path to TLS certificate file
    --tls-key: path                                   # Path to TLS key file
    --tmpdir: directory                               # Path to the tmp directory for libpod state content
    --transient-store                                 # Enable transient container storage
    --url: string@none                                # URL to access Podman service (CONTAINER_HOST)
    --volumepath: directory                           # Path to the volume directory in which volume data is stored
]


# Manage containers.
export extern "podman container" []

# Manage images.
export extern "podman image" []

# Manage pods.
export extern "podman pod" []

# Manage networks.
export extern "podman network" []

# Manage volumes.
export extern "podman volume" []

# Manage podman.
export extern "podman system" []

# Manage the destinations of the podman service.
export extern "podman system connection" []

# Print help or the version.
export extern podman [
    (
        --version(-v)  # Print version information and quit
        | --help(-h)   # Print usage
    )
]



# Run a command in a new container.
@at-most-one [--rm --restart]
@at-most-one [--rmi --restart]
export extern "podman container run" [
    image: string@podman-images.image                     # The image to create the container from
    ...command: string@command                            # The command to run inside the container, and its arguments
    --detach(-d)                                          # Run container in background and print container ID
    --detach-keys: string@none                            # Override the key sequence for detaching a container
    --rmi                                                 # Remove image unless used by other containers, implies --rm
    --sig-proxy                                           # Proxy received signals to the process
    --add-host: string@none                               # Add a custom host-to-IP mapping (host:ip)
    --annotation: string@none                             # Add an annotation to the container (passed through to the OCI runtime) (default map[])
    --arch: string@none                                   # Use ARCH instead of the architecture of the machine for choosing images
    --attach(-a): string@[stdin stdout stderr]            # Attach to STDIN, STDOUT or STDERR
    --authfile: path                                      # Path of the authentication file. Use REGISTRY_AUTH_FILE environment variable to override
    --blkio-weight: string@none                           # Block IO (relative weight), between 10 and 1000, or 0 to disable (default 0)
    --blkio-weight-device: string@none                    # Block IO weight (relative device weight) (default [])
    --cap-add: string@none                                # Add Linux capabilities
    --cap-drop: string@none                               # Drop Linux capabilities
    --cert-dir: string@none                               # Pathname of a directory containing TLS certificates and keys
    --cgroup-conf: string@none                            # Configure cgroup v2 (key=value)
    --cgroup-parent: string@none                          # Optional parent cgroup for the container
    --cgroupns: string@[host private]                     # Cgroup namespace to use (host|private)
    --cgroups: string@[enabled disabled no-conmon split]  # Control container cgroup configuration ("enabled"|"disabled"|"no-conmon"|"split") (default "enabled")
    --chrootdirs: string@none                             # Chroot directories inside the container
    --cidfile: path                                       # Write the container ID to the file
    --conmon-pidfile: path                                # Path to the file that will receive the PID of conmon
    --cpu-period: string@none                             # Limit CPU CFS (Completely Fair Scheduler) period
    --cpu-quota: string@none                              # Limit CPU CFS (Completely Fair Scheduler) quota
    --cpu-rt-period: string@none                          # Limit CPU real-time period in microseconds
    --cpu-rt-runtime: string@none                         # Limit CPU real-time runtime in microseconds
    --cpu-shares(-c): string@none                         # CPU shares (relative weight)
    --cpus: string@none                                   # Number of CPUs
    --cpuset-cpus: string@none                            # CPUs in which to allow execution (0-3, 0,1)
    --cpuset-mems: string@none                            # MEMs in which to allow execution (0-3, 0,1)
    --creds: string@none                                  # Credentials (USERNAME:PASSWORD) to use for authenticating to a registry
    --decryption-key: string@none                         # Key needed to decrypt the image (e.g. /path/to/key.pem)
    --device: path                                        # Add a host device to the container
    --device-cgroup-rule: string@none                     # Add a rule to the cgroup allowed devices int
    --device-read-bps: string@none                        # Limit read rate (bytes per second) from a device (default [])
    --device-read-iops: string@none                       # Limit read rate (IO per second) from a device (default [])
    --device-write-bps: string@none                       # Limit write rate (bytes per second) to a device (default [])
    --device-write-iops: string@none                      # Limit write rate (IO per second) to a device (default [])
    --disable-content-trust                               # Skip image verification (default true)
    --dns: string@none                                    # Set custom DNS servers
    --dns-option: string@none                             # Set DNS options
    --dns-search: string@none                             # Set custom DNS search domains
    --domainname: string@none                             # Container NIS domain name
    --entrypoint: string@none                             # Overwrite the default ENTRYPOINT of the image
    --env(-e): podman-env                                 # Set environment variables
    --env-file: path                                      # Read in a file of environment variables
    --env-host                                            # Use all current host environment variables in container
    --env-merge: string@none                              # Preprocess environment variables from image before injecting them into the container
    --expose: string@none                                 # Expose a port or a range of ports
    --gidmap: string@none                                 # GID map to use for the user namespace
    --gpus: string@none                                   # GPU devices to add to the container ('all' to pass all GPUs)
    --group-add: string@groups                            # Add additional groups to join
    --group-entry: string@none                            # Entry to write to /etc/group
    --health-cmd: string@none                             # Command to run to check health
    --health-interval: string@none                        # Time between running the check (ms|s|m|h) (default 0s)
    --health-log-destination: string@none                 # Set the destination of the HealthCheck log. Directory path, local or events_logger (local use container state file)  (default "local")
    --health-max-log-count: string@none                   # Set maximum number of attempts in the HealthCheck log file. ('0' value means an infinite number of attempts in the log file) (default 5)
    --health-max-log-size: string@none                    # Set maximum length in characters of stored HealthCheck log. ('0' value means an infinite log length) (default 500)
    --health-on-failure: string@[none kill restart stop]  # Action to take once the container turns unhealthy (default "none")
    --health-retries: string@none                         # Consecutive failures needed to report unhealthy
    --health-start-period: string@none                    # Time between running the check during the start period (ms|s|m|h) (default 0s)
    --health-startup-cmd: string@none                     # Set a startup healthcheck command for the container
    --health-startup-interval: string@none                # Set an interval for the startup healthcheck.  (default "30s")
    --health-startup-retries: string@none                 # Set the maximum number of retries before the startup healthcheck will restart the container
    --health-startup-success: string@none                 # Set the number of consecutive successes before the startup healthcheck is marked as successful and the normal healthcheck begins (0 indicates any success will start the regular healthcheck)
    --health-startup-timeout: string@none                 # Set the maximum amount of time that the startup healthcheck may take before it is considered failed (default "30s")
    --health-timeout: string@none                         # Maximum time to allow one check to run (ms|s|m|h) (default 0s)
    --hostname(-h): string@none                           # Container host name
    --hosts-file: path                                    # Base file to create the /etc/hosts file inside the container, or one of the special values. ("image"|"none")
    --hostuser: string@none                               # Host user account to add to /etc/passwd within container
    --http-proxy                                          # Set proxy environment variables in the container based on the host proxy vars (default true)
    --image-volume: string@[anonymous bind tmpfs ignore]  # Tells podman how to handle the builtin image volumes ("bind"|"tmpfs"|"ignore") (default "anonymous")
    --init                                                # Run an init inside the container that forwards signals and reaps processes
    --init-path: path                                     # Path to the container-init binary
    --interactive(-i)                                     # Keep STDIN open even if not attached
    --ip: string@none                                     # IPv4 address (e.g., 172.30.100.104)
    --ip6: string@none                                    # IPv6 address (e.g., 2001:db8::33)
    --ipc: string@none                                    # IPC mode to use
    --label(-l): string@none                              # Set meta data on a container
    --label-file: path                                    # Read in a line delimited file of labels
    --log-driver: string@[k8s-file journald none passthrough passthrough-tty]  # Logging driver for the container
    --log-opt: string@none                                # Log driver options
    --mac-address: string@none                            # Container MAC address (e.g., 92:d0:c6:0a:29:33)
    --memory(-m): string@none                             # Memory limit
    --memory-reservation: string@none                     # Memory soft limit
    --memory-swap: string@none                            # Swap limit equal to memory plus swap: '-1' to enable unlimited swap
    --memory-swappiness: string@none                      # Tune container memory swappiness (0 to 100) (default -1)
    --mount: string@none                                  # Attach a filesystem mount to the container
    --name: string@none                                   # Assign a name to the container
    --network: string@podman-networks.name                # Connect a container to a network
    --network-alias: string@none                          # Add network-scoped alias for the container
    --no-healthcheck                                      # Disable any container-specified HEALTHCHECK
    --no-hostname                                         # Do not create /etc/hostname within the container, use the image's
    --no-hosts                                            # Do not create /etc/hosts within the container, use the image's
    --oom-kill-disable                                    # Disable OOM Killer
    --oom-score-adj: string@none                          # Tune host's OOM preferences (-1000 to 1000)
    --os: string@none                                     # Use OS instead of the running OS for choosing images
    --passwd                                              # Add entries to /etc/passwd and /etc/group (default true)
    --passwd-entry: string@none                           # Entry to write to /etc/passwd
    --personality: string@none                            # Configure execution domain using personality (e.g., LINUX/LINUX32)
    --pid: string@none                                    # PID namespace to use
    --pidfile: path                                       # Write the container process ID to the file
    --pids-limit: string@none                             # Tune container pids limit (set -1 for unlimited)
    --platform: string@none                               # Set platform if server is multi-platform capable
    --pod: string@podman-pods.name                        # Run container in an existing pod
    --pod-id-file: path                                   # Read the pod ID from the file
    --preserve-fd: string@none                            # Pass a file descriptor into the container (default [])
    --preserve-fds: string@none                           # Pass a number of additional file descriptors into the container
    --privileged                                          # Give extended privileges to this container
    --publish(-p): podman-port                            # Publish a container's port(s) to the host ([ip:]host:container[/proto])
    --publish-all(-P)                                     # Publish all exposed ports to random ports
    --pull: string@[always missing never newer]           # Pull image before running ("always", "missing", "never") (default "missing")
    --quiet(-q)                                           # Suppress the pull output
    --rdt-class: string@none                              # Class of Service (COS) that the container should be assigned to
    --read-only                                           # Mount the container's root filesystem as read only
    --read-only-tmpfs                                     # When running --read-only containers mount read-write tmpfs on /dev, /dev/shm, /run, /tmp and /var/tmp (default true)
    --replace                                             # If a container with the same name exists, replace it
    --requires: string@podman-containers.name             # Add one or more requirement containers that must be started before this container will start
    --restart: string@[no always on-failure unless-stopped]  # Restart policy to apply when a container exits (default "no")
    --retry: string@none                                  # Number of times to retry in case of failure when performing pull (default 3)
    --retry-delay: string@none                            # Delay between retries in case of pull failures
    --rm                                                  # Automatically remove the container when it exits
    --rootfs                                              # The first argument is not an image but the rootfs to the exploded container
    --sdnotify: string@[container conmon healthy ignore]  # Control sd-notify behavior ("container"|"conmon"|"healthy"|"ignore") (default "container")
    --seccomp-policy: string@none                         # Policy for selecting a seccomp profile (experimental) (default "default")
    --secret: string@none                                 # Add secret to container
    --security-opt: string@none                           # Security Options
    --shm-size: string@none                               # Size of /dev/shm
    --shm-size-systemd: string@none                       # Size of systemd specific tmpfs mounts (/run, /run/lock) (format: <number>[<unit>], where unit = b (bytes), k (kibibytes), m (mebibytes), or g (gibibytes))
    --stop-signal: string@signals                         # Signal to stop the container
    --stop-timeout: string@none                           # Timeout (in seconds) to stop a container
    --subgidname: string@none                             # Name of range listed in /etc/subgid for use in user namespace
    --subuidname: string@none                             # Name of range listed in /etc/subuid for use in user namespace
    --sysctl: string@none                                 # Sysctl options (default map[])
    --systemd: string@["true" "false" always]             # Run container in systemd mode ("true"|"false"|"always") (default "true")
    --timeout: string@none                                # Maximum length of time a container is allowed to run. The container will be killed automatically after the time expires
    --tls-verify                                          # Require HTTPS and verify certificates when contacting registries for pulling images
    --tmpfs: string@none                                  # Mount a tmpfs directory
    --tty(-t)                                             # Allocate a pseudo-TTY
    --tz: string@none                                     # Set timezone in container
    --uidmap: string@none                                 # UID map to use for the user namespace
    --ulimit: string@none                                 # Ulimit options (default [])
    --umask: string@none                                  # Set umask in container (default "0022")
    --unsetenv: string@none                               # Unset environment default variables in container
    --unsetenv-all                                        # Unset all default environment variables in container
    --user(-u): string@users                              # Username or UID (format: <name|uid>[:<group|gid>])
    --userns: string@none                                 # User namespace to use
    --uts: string@none                                    # UTS namespace to use
    --variant: string@none                                # Use VARIANT instead of the running architecture variant for choosing images
    --volume(-v): podman-volume                           # Bind mount a volume
    --volume-driver: string@none                          # Optional volume driver for the container
    --volumes-from: string@podman-containers.name         # Mount volumes from the specified container(s)
    --workdir(-w): string@none                            # Working directory inside the container
    --help                                                # Print usage
]


# Create a container without starting it.
export extern "podman container create" [
    image: string@podman-images.image                     # The image to create the container from
    ...command: string@command                            # The command to run inside the container, and its arguments
    --add-host: string@none                               # Add a custom host-to-IP mapping (host:ip)
    --annotation: string@none                             # Add an annotation to the container (passed through to the OCI runtime) (default map[])
    --arch: string@none                                   # Use ARCH instead of the architecture of the machine for choosing images
    --attach(-a): string@[stdin stdout stderr]            # Attach to STDIN, STDOUT or STDERR
    --authfile: path                                      # Path of the authentication file. Use REGISTRY_AUTH_FILE environment variable to override
    --blkio-weight: string@none                           # Block IO (relative weight), between 10 and 1000, or 0 to disable (default 0)
    --blkio-weight-device: string@none                    # Block IO weight (relative device weight) (default [])
    --cap-add: string@none                                # Add Linux capabilities
    --cap-drop: string@none                               # Drop Linux capabilities
    --cert-dir: string@none                               # Pathname of a directory containing TLS certificates and keys
    --cgroup-conf: string@none                            # Configure cgroup v2 (key=value)
    --cgroup-parent: string@none                          # Optional parent cgroup for the container
    --cgroupns: string@[host private]                     # Cgroup namespace to use (host|private)
    --cgroups: string@[enabled disabled no-conmon split]  # Control container cgroup configuration ("enabled"|"disabled"|"no-conmon"|"split") (default "enabled")
    --chrootdirs: string@none                             # Chroot directories inside the container
    --cidfile: path                                       # Write the container ID to the file
    --conmon-pidfile: path                                # Path to the file that will receive the PID of conmon
    --cpu-period: string@none                             # Limit CPU CFS (Completely Fair Scheduler) period
    --cpu-quota: string@none                              # Limit CPU CFS (Completely Fair Scheduler) quota
    --cpu-rt-period: string@none                          # Limit CPU real-time period in microseconds
    --cpu-rt-runtime: string@none                         # Limit CPU real-time runtime in microseconds
    --cpu-shares(-c): string@none                         # CPU shares (relative weight)
    --cpus: string@none                                   # Number of CPUs
    --cpuset-cpus: string@none                            # CPUs in which to allow execution (0-3, 0,1)
    --cpuset-mems: string@none                            # MEMs in which to allow execution (0-3, 0,1)
    --creds: string@none                                  # Credentials (USERNAME:PASSWORD) to use for authenticating to a registry
    --decryption-key: string@none                         # Key needed to decrypt the image (e.g. /path/to/key.pem)
    --device: path                                        # Add a host device to the container
    --device-cgroup-rule: string@none                     # Add a rule to the cgroup allowed devices int
    --device-read-bps: string@none                        # Limit read rate (bytes per second) from a device (default [])
    --device-read-iops: string@none                       # Limit read rate (IO per second) from a device (default [])
    --device-write-bps: string@none                       # Limit write rate (bytes per second) to a device (default [])
    --device-write-iops: string@none                      # Limit write rate (IO per second) to a device (default [])
    --disable-content-trust                               # Skip image verification (default true)
    --dns: string@none                                    # Set custom DNS servers
    --dns-option: string@none                             # Set DNS options
    --dns-search: string@none                             # Set custom DNS search domains
    --domainname: string@none                             # Container NIS domain name
    --entrypoint: string@none                             # Overwrite the default ENTRYPOINT of the image
    --env(-e): podman-env                                 # Set environment variables
    --env-file: path                                      # Read in a file of environment variables
    --env-host                                            # Use all current host environment variables in container
    --env-merge: string@none                              # Preprocess environment variables from image before injecting them into the container
    --expose: string@none                                 # Expose a port or a range of ports
    --gidmap: string@none                                 # GID map to use for the user namespace
    --gpus: string@none                                   # GPU devices to add to the container ('all' to pass all GPUs)
    --group-add: string@groups                            # Add additional groups to join
    --group-entry: string@none                            # Entry to write to /etc/group
    --health-cmd: string@none                             # Command to run to check health
    --health-interval: string@none                        # Time between running the check (ms|s|m|h) (default 0s)
    --health-log-destination: string@none                 # Set the destination of the HealthCheck log. Directory path, local or events_logger (local use container state file)  (default "local")
    --health-max-log-count: string@none                   # Set maximum number of attempts in the HealthCheck log file. ('0' value means an infinite number of attempts in the log file) (default 5)
    --health-max-log-size: string@none                    # Set maximum length in characters of stored HealthCheck log. ('0' value means an infinite log length) (default 500)
    --health-on-failure: string@[none kill restart stop]  # Action to take once the container turns unhealthy (default "none")
    --health-retries: string@none                         # Consecutive failures needed to report unhealthy
    --health-start-period: string@none                    # Time between running the check during the start period (ms|s|m|h) (default 0s)
    --health-startup-cmd: string@none                     # Set a startup healthcheck command for the container
    --health-startup-interval: string@none                # Set an interval for the startup healthcheck.  (default "30s")
    --health-startup-retries: string@none                 # Set the maximum number of retries before the startup healthcheck will restart the container
    --health-startup-success: string@none                 # Set the number of consecutive successes before the startup healthcheck is marked as successful and the normal healthcheck begins (0 indicates any success will start the regular healthcheck)
    --health-startup-timeout: string@none                 # Set the maximum amount of time that the startup healthcheck may take before it is considered failed (default "30s")
    --health-timeout: string@none                         # Maximum time to allow one check to run (ms|s|m|h) (default 0s)
    --hostname(-h): string@none                           # Container host name
    --hosts-file: path                                    # Base file to create the /etc/hosts file inside the container, or one of the special values. ("image"|"none")
    --hostuser: string@none                               # Host user account to add to /etc/passwd within container
    --http-proxy                                          # Set proxy environment variables in the container based on the host proxy vars (default true)
    --image-volume: string@[anonymous bind tmpfs ignore]  # Tells podman how to handle the builtin image volumes ("bind"|"tmpfs"|"ignore") (default "anonymous")
    --init                                                # Run an init inside the container that forwards signals and reaps processes
    --init-ctr: string@[always once]                      # Make this a pod init container
    --init-path: path                                     # Path to the container-init binary
    --interactive(-i)                                     # Keep STDIN open even if not attached
    --ip: string@none                                     # IPv4 address (e.g., 172.30.100.104)
    --ip6: string@none                                    # IPv6 address (e.g., 2001:db8::33)
    --ipc: string@none                                    # IPC mode to use
    --label(-l): string@none                              # Set meta data on a container
    --label-file: path                                    # Read in a line delimited file of labels
    --log-driver: string@[k8s-file journald none passthrough passthrough-tty]  # Logging driver for the container
    --log-opt: string@none                                # Log driver options
    --mac-address: string@none                            # Container MAC address (e.g., 92:d0:c6:0a:29:33)
    --memory(-m): string@none                             # Memory limit
    --memory-reservation: string@none                     # Memory soft limit
    --memory-swap: string@none                            # Swap limit equal to memory plus swap: '-1' to enable unlimited swap
    --memory-swappiness: string@none                      # Tune container memory swappiness (0 to 100) (default -1)
    --mount: string@none                                  # Attach a filesystem mount to the container
    --name: string@none                                   # Assign a name to the container
    --network: string@podman-networks.name                # Connect a container to a network
    --network-alias: string@none                          # Add network-scoped alias for the container
    --no-healthcheck                                      # Disable any container-specified HEALTHCHECK
    --no-hostname                                         # Do not create /etc/hostname within the container, use the image's
    --no-hosts                                            # Do not create /etc/hosts within the container, use the image's
    --oom-kill-disable                                    # Disable OOM Killer
    --oom-score-adj: string@none                          # Tune host's OOM preferences (-1000 to 1000)
    --os: string@none                                     # Use OS instead of the running OS for choosing images
    --passwd                                              # Add entries to /etc/passwd and /etc/group (default true)
    --passwd-entry: string@none                           # Entry to write to /etc/passwd
    --personality: string@none                            # Configure execution domain using personality (e.g., LINUX/LINUX32)
    --pid: string@none                                    # PID namespace to use
    --pidfile: path                                       # Write the container process ID to the file
    --pids-limit: string@none                             # Tune container pids limit (set -1 for unlimited)
    --platform: string@none                               # Set platform if server is multi-platform capable
    --pod: string@podman-pods.name                        # Run container in an existing pod
    --pod-id-file: path                                   # Read the pod ID from the file
    --preserve-fd: string@none                            # Pass a file descriptor into the container (default [])
    --preserve-fds: string@none                           # Pass a number of additional file descriptors into the container
    --privileged                                          # Give extended privileges to this container
    --publish(-p): podman-port                            # Publish a container's port(s) to the host ([ip:]host:container[/proto])
    --publish-all(-P)                                     # Publish all exposed ports to random ports
    --pull: string@[always missing never newer]           # Pull image before running ("always", "missing", "never") (default "missing")
    --quiet(-q)                                           # Suppress the pull output
    --rdt-class: string@none                              # Class of Service (COS) that the container should be assigned to
    --read-only                                           # Mount the container's root filesystem as read only
    --read-only-tmpfs                                     # When running --read-only containers mount read-write tmpfs on /dev, /dev/shm, /run, /tmp and /var/tmp (default true)
    --replace                                             # If a container with the same name exists, replace it
    --requires: string@podman-containers.name             # Add one or more requirement containers that must be started before this container will start
    (
        --restart: string@[no always on-failure unless-stopped]  # Restart policy to apply when a container exits (default "no")
        | --rm                                            # Automatically remove the container when it exits
    )?
    --retry: string@none                                  # Number of times to retry in case of failure when performing pull (default 3)
    --retry-delay: string@none                            # Delay between retries in case of pull failures
    --rootfs                                              # The first argument is not an image but the rootfs to the exploded container
    --sdnotify: string@[container conmon healthy ignore]  # Control sd-notify behavior ("container"|"conmon"|"healthy"|"ignore") (default "container")
    --seccomp-policy: string@none                         # Policy for selecting a seccomp profile (experimental) (default "default")
    --secret: string@none                                 # Add secret to container
    --security-opt: string@none                           # Security Options
    --shm-size: string@none                               # Size of /dev/shm
    --shm-size-systemd: string@none                       # Size of systemd specific tmpfs mounts (/run, /run/lock) (format: <number>[<unit>], where unit = b (bytes), k (kibibytes), m (mebibytes), or g (gibibytes))
    --stop-signal: string@signals                         # Signal to stop the container
    --stop-timeout: string@none                           # Timeout (in seconds) to stop a container
    --storage-opt: string@none                            # Storage driver option (a global podman option)
    --subgidname: string@none                             # Name of range listed in /etc/subgid for use in user namespace
    --subuidname: string@none                             # Name of range listed in /etc/subuid for use in user namespace
    --sysctl: string@none                                 # Sysctl options (default map[])
    --systemd: string@["true" "false" always]             # Run container in systemd mode ("true"|"false"|"always") (default "true")
    --timeout: string@none                                # Maximum length of time a container is allowed to run. The container will be killed automatically after the time expires
    --tls-verify                                          # Require HTTPS and verify certificates when contacting registries for pulling images
    --tmpfs: string@none                                  # Mount a tmpfs directory
    --tty(-t)                                             # Allocate a pseudo-TTY
    --tz: string@none                                     # Set timezone in container
    --uidmap: string@none                                 # UID map to use for the user namespace
    --ulimit: string@none                                 # Ulimit options (default [])
    --umask: string@none                                  # Set umask in container (default "0022")
    --unsetenv: string@none                               # Unset environment default variables in container
    --unsetenv-all                                        # Unset all default environment variables in container
    --user(-u): string@users                              # Username or UID (format: <name|uid>[:<group|gid>])
    --userns: string@none                                 # User namespace to use
    --uts: string@none                                    # UTS namespace to use
    --variant: string@none                                # Use VARIANT instead of the running architecture variant for choosing images
    --volume(-v): podman-volume                           # Bind mount a volume
    --volume-driver: string@none                          # Optional volume driver for the container
    --volumes-from: string@podman-containers.name         # Mount volumes from the specified container(s)
    --workdir(-w): string@none                            # Working directory inside the container
    --help                                                # Print usage
]


# Run a command in a running container.
export extern "podman container exec" [
    container: string@podman-containers.name(state: running)  # The running container
    ...command: string@command   # The command to run, and its arguments
    --cidfile: path              # Read the container ID from the file
    --detach(-d)                 # Run the exec session in detached mode (backgrounded)
    --detach-keys: string@none   # Select the key sequence for detaching a container
    --env(-e): podman-env        # Set environment variables
    --env-file: path             # Read in a file of environment variables
    --interactive(-i)            # Make STDIN available to the contained process
    --latest(-l)                 # Act on the latest container podman is aware of
    --preserve-fd: string@none   # Pass a list of additional file descriptors to the container
    --preserve-fds: string@none  # Pass N additional file descriptors to the container
    --privileged                 # Give the process extended Linux capabilities inside the container
    --tty(-t)                    # Allocate a pseudo-TTY
    --user(-u): string@users     # Sets the username or UID used and optionally the groupname or GID for the specified command
    --workdir(-w): string@none   # Working directory inside the container
    --help                       # Print usage
]


# List the containers.
@alias [ls]
@alias [ps]
export extern "podman container list" [
    --all(-a)                  # Show all the containers, default is only running containers
    --external                 # Show containers in storage not controlled by Podman
    --filter(-f): string@none  # Filter output based on conditions given
    (
        --format: string@none  # Pretty-print containers to JSON or using a Go template
        | --quiet(-q)          # Print the numeric IDs of the containers only
    )?
    --last(-n): string@none    # Print the n last created containers (all states)
    --latest(-l)               # Act on the latest container podman is aware of
    --no-trunc                 # Display the extended information
    --noheading                # Do not print headers
    --ns                       # Display namespace information
    --pod(-p)                  # Print the ID and name of the pod the containers are associated with
    --size(-s)                 # Display the total file sizes
    --sort: string@[command created id image names runningfor size status]  # Sort output by the given field
    --sync                     # Sync container state with OCI runtime
    --watch(-w): string@none   # Watch the ps output on an interval in seconds
    --help(-h)                 # Print usage
]



# Print the logs of containers.
export extern "podman container logs" [
    ...containers: string@podman-containers.name  # The containers
    --color                                       # Output the containers with different colors in the log
    --follow(-f)                                  # Follow log output
    --latest(-l)                                  # Act on the latest container podman is aware of
    --names(-n)                                   # Output the container name in the log
    --since: string@none                          # Show logs since TIMESTAMP
    --tail: string@none                           # Output the specified number of LINES at the end of the logs
    --timestamps(-t)                              # Output the timestamps in the log
    --until: string@none                          # Show logs until TIMESTAMP
    --help                                        # Print usage
]


# Stop running containers.
export extern "podman container stop" [
    ...containers: string@podman-containers.name(state: running)  # The containers to stop
    (
        --all(-a)              # Stop all running containers
        | --latest(-l)         # Act on the latest container podman is aware of
    )?
    --cidfile: path            # Read the container ID from the file
    --filter(-f): string@none  # Filter output based on conditions given
    --ignore(-i)               # Ignore errors when a specified container is missing
    --time(-t): string@none    # Seconds to wait for stop before killing the container
    --help(-h)                 # Print usage
]


# Restart containers.
export extern "podman container restart" [
    ...containers: string@podman-containers.name  # The containers to restart
    (
        --all(-a)                                 # Restart all non-running containers
        | --latest(-l)                            # Act on the latest container podman is aware of
    )?
    --cidfile: path                               # Read the container ID from the file
    --filter(-f): string@none                     # Filter output based on conditions given
    --running                                     # Restart only running containers
    --time(-t): string@none                       # Seconds to wait for stop before killing the container
    --help(-h)                                    # Print usage
]


# Start containers.
export extern "podman container start" [
    ...containers: string@podman-containers.name  # The containers to start
    (
        --all                                     # Start all containers regardless of their state or configuration
        | --latest(-l)                            # Act on the latest container podman is aware of
    )?
    --attach(-a)                                  # Attach container's STDOUT and STDERR
    --detach-keys: string@none                    # Select the key sequence for detaching a container
    --filter(-f): string@none                     # Filter output based on conditions given
    --interactive(-i)                             # Make STDIN available to the contained process
    --sig-proxy                                   # Proxy received signals to the process
    --help(-h)                                    # Print usage
]


# Remove containers.
export extern "podman container rm" [
    ...containers: string@podman-containers.name  # The containers to remove
    (
        --all(-a)                                 # Remove all containers
        | --latest(-l)                            # Act on the latest container podman is aware of
    )?
    --cidfile: path                               # Read the container ID from the file
    --depend                                      # Remove container and all containers that depend on the selected container
    --filter: string@none                         # Filter output based on conditions given
    --force(-f)                                   # Force removal of a running or unusable container
    --ignore(-i)                                  # Ignore errors when a specified container is missing
    --time(-t): string@none                       # Seconds to wait for stop before killing the container
    --volumes(-v)                                 # Remove anonymous volumes associated with the container
    --help(-h)                                    # Print usage
]


# Send a signal to running containers.
export extern "podman container kill" [
    ...containers: string@podman-containers.name(state: running)  # The containers to kill
    (
        --all(-a)                 # Signal all running containers
        | --latest(-l)            # Act on the latest container podman is aware of
    )?
    --cidfile: path               # Read the container ID from the file
    --signal(-s): string@signals  # Signal to send to the container
    --help(-h)                    # Print usage
]


# Attach to a running container.
export extern "podman container attach" [
    container: string@podman-containers.name(state: running)  # The running container
    --detach-keys: string@none  # Select the key sequence for detaching a container
    --latest(-l)                # Act on the latest container podman is aware of
    --no-stdin                  # Do not attach STDIN
    --sig-proxy                 # Proxy received signals to the process
    --help(-h)                  # Print usage
]


# Show the processes of a container.
export extern "podman container top" [
    container: string@podman-containers.name(state: running)  # The running container
    ...descriptors: string@none  # Format descriptors (e.g. pid user args)
    --latest(-l)                 # Act on the latest container podman is aware of
    --help(-h)                   # Print usage
]


# Show the resource usage of containers.
export extern "podman container stats" [
    ...containers: string@podman-containers.name(state: running)  # The containers to watch (default: all running)
    --all(-a)                    # Show all containers
    --format: string@none        # Pretty-print container statistics to JSON or using a Go template
    --interval(-i): string@none  # Time in seconds between stats reports
    --latest(-l)                 # Act on the latest container podman is aware of
    --no-reset                   # Disable resetting the screen between intervals
    --no-stream                  # Disable streaming stats and only pull the first result
    --no-trunc                   # Do not truncate output
    --help(-h)                   # Print usage
]


# Copy files between a container and the host.
export extern "podman container cp" [
    source: path   # CONTAINER:SRC_PATH, or a local path (- for stdin)
    dest: path     # CONTAINER:DEST_PATH, or a local path (- for stdout)
    --archive(-a)  # Chown copied files to the primary uid/gid of the destination container
    --overwrite    # Allow to overwrite directories with non-directories and vice versa
    --help(-h)     # Print usage
]


# Pause the processes of containers.
export extern "podman container pause" [
    ...containers: string@podman-containers.name(state: running)  # The containers to pause
    (
        --all(-a)              # Pause all running containers
        | --latest(-l)         # Act on the latest container podman is aware of
    )?
    --cidfile: path            # Read the container ID from the file
    --filter(-f): string@none  # Filter output based on conditions given
    --help(-h)                 # Print usage
]


# Resume paused containers.
export extern "podman container unpause" [
    ...containers: string@podman-containers.name  # The containers to unpause
    (
        --all(-a)                                 # Unpause all paused containers
        | --latest(-l)                            # Act on the latest container podman is aware of
    )?
    --cidfile: path                               # Read the container ID from the file
    --filter(-f): string@none                     # Filter output based on conditions given
    --help(-h)                                    # Print usage
]


# List a container's port mappings.
export extern "podman container port" [
    container?: string@podman-containers.name  # The container
    port?: string@none                         # PRIVATE_PORT[/PROTO]
    --all(-a)                                  # Display port information for all containers
    --latest(-l)                               # Act on the latest container podman is aware of
    --help(-h)                                 # Print usage
]


# Rename a container.
export extern "podman container rename" [
    container: string@podman-containers.name  # The container to rename
    new_name: string@none                     # The new name
    --help(-h)                                # Print usage
]


# Show the changes to a container's file system.
export extern "podman container diff" [
    container: string@podman-containers.name  # The container
    --format: string@none                     # Change the output format (json)
    --latest(-l)                              # Act on the latest container podman is aware of
    --help(-h)                                # Print usage
]


# Export a container's file system as a tar archive.
export extern "podman container export" [
    container: string@podman-containers.name  # The container
    --output(-o): path                        # Write to a specified file (default: stdout, which must be redirected)
    --help(-h)                                # Print usage
]


# Create an image from a container's changes.
export extern "podman container commit" [
    container: string@podman-containers.name  # The container
    image?: string@none                       # IMAGE[:TAG] for the new image
    --author(-a): string@none                 # Set the author for the image committed
    --change(-c): string@none                 # Apply the following possible instructions to the created image
    --config: path                            # File containing a container configuration to merge into the image
    --format(-f): string@[oci docker]         # Format of the image manifest and metadata
    --iidfile: path                           # Write the image ID to the file
    --include-volumes                         # Include container volumes as image volumes
    --message(-m): string@none                # Set commit message for imported image
    --pause(-p)                               # Pause container during commit
    --quiet(-q)                               # Suppress output
    --squash(-s)                              # Squash newly built layers into a single new layer
    --help(-h)                                # Print usage
]


# Wait for containers to stop and print their exit codes.
export extern "podman container wait" [
    ...containers: string@podman-containers.name(state: running)  # The containers to wait for
    --condition: string@[configured created exited healthy initialized paused removing running stopped stopping unhealthy]  # Condition to wait on
    --exit-first-match           # Wait for exit of first container which matches conditions, ignore other ones
    --ignore                     # Ignore if a container does not exist
    --interval(-i): string@none  # Time Interval to wait before polling for completion
    --latest(-l)                 # Act on the latest container podman is aware of
    --help(-h)                   # Print usage
]

# Update the configuration of an existing container
export extern "podman container update" [
    container?: string@podman-containers.name             # The container to update
    --blkio-weight: string@none                           # Block IO weight (relative weight), between 10 and 1000
    --blkio-weight-device: string@none                    # Block IO weight (relative device weight, DEVICE_NAME:WEIGHT)
    --cpu-period: string@none                             # Limit the CPU CFS (Completely Fair Scheduler) period
    --cpu-quota: string@none                              # Limit the CPU CFS (Completely Fair Scheduler) quota
    --cpu-rt-period: string@none                          # Limit the CPU real-time period in microseconds
    --cpu-rt-runtime: string@none                         # Limit the CPU real-time runtime in microseconds
    --cpu-shares(-c): string@none                         # CPU shares (relative weight)
    --cpus: string@none                                   # Number of CPUs (0 means no limit)
    --cpuset-cpus: string@none                            # CPUs in which to allow execution (0-3, 0,1)
    --cpuset-mems: string@none                            # Memory nodes (MEMs) in which to allow execution (NUMA only)
    --device-read-bps: string@none                        # Limit read rate (bytes per second) from a device
    --device-read-iops: string@none                       # Limit read rate (IO per second) from a device
    --device-write-bps: string@none                       # Limit write rate (bytes per second) to a device
    --device-write-iops: string@none                      # Limit write rate (IO per second) to a device
    --env(-e): podman-env                                 # Set environment variables in the container
    --health-cmd: string@none                             # Set a healthcheck command ('none' disables the existing healthcheck)
    --health-interval: string@none                        # Interval for the healthcheck
    --health-log-destination: string@none                 # Destination of the HealthCheck log (directory path, local or events_logger)
    --health-max-log-count: string@none                   # Maximum number of attempts kept in the HealthCheck log
    --health-max-log-size: string@none                    # Maximum length in characters of the stored HealthCheck log
    --health-on-failure: string@[none kill restart stop]  # Action to take once the container turns unhealthy
    --health-retries: string@none                         # Number of retries allowed before a healthcheck is considered unhealthy
    --health-start-period: string@none                    # Initialization time needed for the container to bootstrap
    --health-startup-cmd: string@none                     # Startup healthcheck command
    --health-startup-interval: string@none                # Interval for the startup healthcheck
    --health-startup-retries: string@none                 # Maximum number of retries before the startup healthcheck restarts the container
    --health-startup-success: string@none                 # Consecutive successes before the startup healthcheck is marked successful
    --health-startup-timeout: string@none                 # Maximum time the startup healthcheck may take
    --health-timeout: string@none                         # Maximum time allowed to complete the healthcheck
    --latest(-l)                                          # Act on the latest container podman is aware of
    --memory(-m): string@none                             # Memory limit (<number>[<unit>])
    --memory-reservation: string@none                     # Memory soft limit (<number>[<unit>])
    --memory-swap: string@none                            # Swap limit equal to memory plus swap: '-1' to enable unlimited swap
    --memory-swappiness: string@none                      # Container memory swappiness (0 to 100, or -1 for system default)
    --no-healthcheck                                      # Disable healthchecks on the container
    --pids-limit: string@none                             # Container pids limit (-1 for unlimited)
    --restart: string@[always no never on-failure unless-stopped]  # Restart policy to apply when the container exits
    --ulimit: string@none                                 # Ulimit options
    --unsetenv: string@none                               # Unset environment default variables in the container
    --help(-h)                                            # Print usage
]

# Show the configuration of containers, images, pods, networks or volumes.
export extern "podman inspect" [
    ...objects: string@podman-containers.name  # Names or IDs of the objects to inspect
    --format(-f): string@none                  # Format the output to a Go template or json
    --latest(-l)                               # Act on the latest container podman is aware of
    --size(-s)                                 # Display total file size
    --type(-t): string@[all container image network pod volume]  # Specify inspect-object type
    --help(-h)                                 # Print usage
]

# Show the configuration of containers.
export extern "podman container inspect" [
    ...containers: string@podman-containers.name  # The containers to inspect
    --format(-f): string@none                     # Format the output to a Go template or json
    --latest(-l)                                  # Act on the latest container podman is aware of
    --size(-s)                                    # Display total file size
    --help(-h)                                    # Print usage
]

# Remove every stopped container.
export extern "podman container prune" [
    --filter: string@none  # Provide filter values (e.g. 'label=<key>=<value>')
    --force(-f)            # Do not prompt for confirmation
    --help(-h)             # Print usage
]


# Create a pod.
export extern "podman pod create" [
    name?: string@none                         # The name of the new pod
    --add-host: string@none                    # Add a custom host-to-IP mapping (host:ip)
    --cgroup-parent: string@none               # Set parent cgroup for the pod
    --cpus: string@none                        # Number of CPUs
    --dns: string@none                         # Set custom DNS servers
    --exit-policy: string@[continue stop]      # Behaviour when the last container exits
    --hostname: string@none                    # Set the pod's hostname
    --infra                                    # Create an infra container associated with the pod to share namespaces with
    --infra-command: string@none               # The command to run on the infra container when the pod is started
    --infra-image: string@podman-images.image  # Container image to use for the infra container
    --infra-name: string@none                  # The name used as infra container name
    --label(-l): string@none                   # Set metadata on pod
    --label-file: path                         # Read in a line delimited file of labels
    --memory(-m): string@none                  # Memory limit
    --name(-n): string@none                    # Assign a name to the pod
    --network: string@podman-networks.name     # Connect the pod to a network
    --pod-id-file: path                        # Write the pod ID to the file
    --publish(-p): podman-port                 # Publish a container's port(s) to the host
    --replace                                  # If a pod with the same name exists, replace it
    --share: string@none                       # A comma delimited list of kernel namespaces the pod will share
    --userns: string@none                      # User namespace to use
    --volume(-v): podman-volume                # Bind mount a volume
    --help(-h)                                 # Print usage
]

# List the pods.
@alias [ls]
@alias [ps]
export extern "podman pod list" [
    --ctr-ids                                      # Display the container UUIDs
    --ctr-names                                    # Display the container names
    --ctr-status                                   # Display the container status
    --filter(-f): string@none                      # Filter output based on conditions given
    (
        --format: string@none                      # Pretty-print pods to JSON or using a Go template
        | --quiet(-q)                              # Print the numeric IDs of the pods only
    )?
    --latest(-l)                                   # Act on the latest pod podman is aware of
    --no-trunc                                     # Do not truncate pod and container IDs
    --noheading                                    # Do not print headers
    --ns                                           # Display namespace information of the pod
    --sort: string@[created id name status netns]  # Sort output by created, id, name, or number
    --help(-h)                                     # Print usage
]


# Remove pods.
export extern "podman pod rm" [
    ...pods: string@podman-pods.name  # The pods to remove
    (
        --all(-a)                     # Remove all running pods
        | --latest(-l)                # Act on the latest pod podman is aware of
    )?
    --force(-f)                       # Force removal of a running pod by first stopping all containers, then removing all containers in the pod
    --ignore(-i)                      # Ignore errors when a specified pod is missing
    --pod-id-file: path               # Read the pod ID from the file
    --time(-t): string@none           # Seconds to wait for pod stop before killing the container
    --help(-h)                        # Print usage
]

# Start pods.
export extern "podman pod start" [
    ...pods: string@podman-pods.name  # The pods to start
    (
        --all(-a)                     # Start all pods
        | --latest(-l)                # Act on the latest pod podman is aware of
    )?
    --pod-id-file: path               # Read the pod ID from the file
    --help(-h)                        # Print usage
]

# Stop pods.
export extern "podman pod stop" [
    ...pods: string@podman-pods.name  # The pods to stop
    (
        --all(-a)                     # Stop all running pods
        | --latest(-l)                # Act on the latest pod podman is aware of
    )?
    --ignore(-i)                      # Ignore errors when a specified pod is missing
    --pod-id-file: path               # Read the pod ID from the file
    --time(-t): string@none           # Seconds to wait for pod stop before killing the container
    --help(-h)                        # Print usage
]



# Build an image from a Containerfile.
export extern "podman image build" [
    context?: path                          # Build context directory or URL
    --add-host: string@none                 # Add a custom host-to-IP mapping (host:ip)
    --all-platforms                         # Attempt to build for all base image platforms
    --annotation: string@none               # Set metadata for an image
    --arch: string@none                     # Set the ARCH of the image (default: amd64)
    --authfile: path                        # Path of the authentication file
    --build-arg: string@none                # Argument=value to supply to the builder
    --build-arg-file: path                  # Argfile.conf containing argument=value lines
    --build-context: string@none            # Additional build context (argument=value)
    --cache-from: string@none               # Remote repositories used as cache sources
    --cache-to: string@none                 # Remote repositories used as cache destinations
    --cache-ttl: string@none                # Only consider cache images under this duration
    --cap-add: string@none                  # Add the specified Linux capability
    --cap-drop: string@none                 # Drop the specified Linux capability
    --cert-dir: directory                   # Certificates directory for registry access
    --cgroup-parent: string@none            # Optional parent cgroup for the container
    --cgroupns: string@[private host]       # Cgroup namespace ('private' or 'host')
    --compat-volumes                        # Preserve VOLUME contents during RUN
    --compress                              # Legacy option, no effect
    --cpp-flag: string@none                 # Additional flags for the C preprocessor
    --cpu-period: string@none               # Limit the CPU CFS period
    --cpu-quota: string@none                # Limit the CPU CFS quota
    --cpu-shares(-c): string@none           # CPU shares (relative weight)
    --cpuset-cpus: string@none              # CPUs allowed to execute (e.g. 0-3, 0,1)
    --cpuset-mems: string@none              # NUMA memory nodes to use
    --created-annotation                    # Set image created annotation
    --creds: string@none                    # Registry credentials [username[:password]]
    --cw: string@none                       # Confidential workload options
    --decryption-key: path                  # Key needed to decrypt the image
    --device: string@none                   # Additional devices to provide
    --disable-compression(-D)               # Do not compress layers by default
    --disable-content-trust                 # Docker-specific NOOP option
    --dns: string@none                      # Custom DNS servers or 'none'
    --dns-option: string@none               # Custom DNS options
    --dns-search: string@none               # Custom DNS search domains
    --env: string@none                      # Set environment variables for the image
    --file(-f): path                        # Pathname or URL of a Dockerfile
    --force-rm                              # Always remove intermediate containers
    --format: string@[oci docker]           # Image manifest format (default: oci)
    --from: string@none                     # Override first FROM image
    --group-add: string@groups              # Add additional groups to container process
    --hooks-dir: string@none                # OCI hooks directory (repeatable)
    --http-proxy                            # Pass through HTTP proxy env vars
    --identity-label                        # Add default identity label
    --ignorefile: path                      # Alternate .dockerignore file path
    --iidfile: path                         # File to write image ID to
    --inherit-annotations                   # Inherit annotations from base image
    --inherit-labels                        # Inherit labels from base image
    --ipc: string@none                      # IPC namespace ('private', 'host', or path)
    --isolation: string@none                # Process isolation type
    --jobs: string@none                     # Number of parallel build stages
    --label: string@none                    # Set metadata labels for the image
    --layer-label: string@none              # Metadata labels for intermediate images
    --layers                                # Use intermediate layers during build
    --logfile: path                         # Log output to file
    --logsplit                              # Split logfile per platform
    --manifest: string@none                 # Add image to manifest list
    --memory(-m): string@none               # Memory limit (<number>[<unit>])
    --memory-swap: string@none              # Memory + swap limit
    --network: string@podman-networks.name  # Network mode or namespace
    --no-cache                              # Do not use cached images
    --no-hostname                           # Do not create /etc/hostname
    --no-hosts                              # Do not create /etc/hosts
    --omit-history                          # Omit build history from image
    --os: string@none                       # Override target OS (default: linux)
    --os-feature: string@none               # Required OS feature
    --os-version: string@none               # Required OS version
    --output(-o): string@none               # Output destination (type=local,dest=path)
    --pid: string@none                      # PID namespace ('private', 'host', or path)
    --platform: string@none                 # Target platform OS/ARCH[/VARIANT]
    --pull: string@[always missing never newer "true" "false"]  # Image pull policy
    --quiet(-q)                             # Suppress build output
    --retry: string@none                    # Number of push/pull retries
    --retry-delay: string@none              # Delay between retries
    --rewrite-timestamp                     # Rewrite layer timestamps
    --rm                                    # Remove intermediate containers on success
    --runtime-flag: string@none             # Global flags for container runtime
    --sbom: string@none                     # SBOM preset configuration
    --sbom-image-output: string@none        # Add SBOM results to image path
    --sbom-image-purl-output: string@none   # Add SBOM purl results to image path
    --sbom-merge-strategy: string@none      # Merge SBOM results strategy
    --sbom-output: path                     # Write SBOM results to file
    --sbom-purl-output: path                # Write SBOM purl results to file
    --sbom-scanner-command: string@none     # Scanner command inside scanner image
    --sbom-scanner-image: string@none       # Scanner image to use
    --secret: string@none                   # Secret file exposed to the build
    --security-opt: string@none             # Security options
    --shm-size: string@none                 # Size of /dev/shm
    --sign-by: string@none                  # Sign image with GPG fingerprint
    --skip-unused-stages                    # Skip unused build stages
    --source-date-epoch: string@none        # Set timestamps relative to epoch
    (
        --squash                            # Squash image layers into one
        | --squash-all                      # Squash all layers into one
    )?
    --ssh: string@none                      # SSH agent socket or keys
    --stdin                                 # Pass stdin into containers
    --tag(-t): string@none                  # Tag name for the built image
    --target: string@none                   # Target build stage
    --timestamp: string@none                # Set timestamps in image and layers
    --tls-verify                            # Require HTTPS and verify certificates
    --ulimit: string@none                   # Ulimit options
    --unsetannotation: string@none          # Unset inherited annotations
    --unsetenv: string@none                 # Unset environment variables
    --unsetlabel: string@none               # Unset inherited labels
    --userns: string@none                   # User namespace mode or path
    --userns-gid-map: string@none           # GID mapping for user namespace
    --userns-gid-map-group: string@none     # Subgid group name
    --userns-uid-map: string@none           # UID mapping for user namespace
    --userns-uid-map-user: string@none      # Subuid user name
    --uts: string@none                      # UTS namespace mode or path
    --variant: string@none                  # Override image variant
    --volume(-v): podman-volume             # Bind mount a volume into container
    --help                                  # Print usage
]

# Build an image from a Containerfile (Docker buildx compatible).
export extern "podman buildx build" [
    context?: path                          # Build context directory or URL
    --add-host: string@none                 # Add a custom host-to-IP mapping (host:ip)
    --all-platforms                         # Attempt to build for all base image platforms
    --annotation: string@none               # Set metadata for an image
    --arch: string@none                     # Set the ARCH of the image (default: amd64)
    --authfile: path                        # Path of the authentication file
    --build-arg: string@none                # Argument=value to supply to the builder
    --build-arg-file: path                  # Argfile.conf containing argument=value lines
    --build-context: string@none            # Additional build context (argument=value)
    --cache-from: string@none               # Remote repositories used as cache sources
    --cache-to: string@none                 # Remote repositories used as cache destinations
    --cache-ttl: string@none                # Only consider cache images under this duration
    --cap-add: string@none                  # Add the specified Linux capability
    --cap-drop: string@none                 # Drop the specified Linux capability
    --cert-dir: directory                   # Certificates directory for registry access
    --cgroup-parent: string@none            # Optional parent cgroup for the container
    --cgroupns: string@[private host]       # Cgroup namespace ('private' or 'host')
    --compat-volumes                        # Preserve VOLUME contents during RUN
    --compress                              # Legacy option, no effect
    --cpp-flag: string@none                 # Additional flags for the C preprocessor
    --cpu-period: string@none               # Limit the CPU CFS period
    --cpu-quota: string@none                # Limit the CPU CFS quota
    --cpu-shares(-c): string@none           # CPU shares (relative weight)
    --cpuset-cpus: string@none              # CPUs allowed to execute (e.g. 0-3, 0,1)
    --cpuset-mems: string@none              # NUMA memory nodes to use
    --created-annotation                    # Set image created annotation
    --creds: string@none                    # Registry credentials [username[:password]]
    --cw: string@none                       # Confidential workload options
    --decryption-key: path                  # Key needed to decrypt the image
    --device: string@none                   # Additional devices to provide
    --disable-compression(-D)               # Do not compress layers by default
    --disable-content-trust                 # Docker-specific NOOP option
    --dns: string@none                      # Custom DNS servers or 'none'
    --dns-option: string@none               # Custom DNS options
    --dns-search: string@none               # Custom DNS search domains
    --env: string@none                      # Set environment variables for the image
    --file(-f): path                        # Pathname or URL of a Dockerfile
    --force-rm                              # Always remove intermediate containers
    --format: string@[oci docker]           # Image manifest format (default: oci)
    --from: string@none                     # Override first FROM image
    --group-add: string@groups              # Add additional groups to container process
    --hooks-dir: string@none                # OCI hooks directory (repeatable)
    --http-proxy                            # Pass through HTTP proxy env vars
    --identity-label                        # Add default identity label
    --ignorefile: path                      # Alternate .dockerignore file path
    --iidfile: path                         # File to write image ID to
    --inherit-annotations                   # Inherit annotations from base image
    --inherit-labels                        # Inherit labels from base image
    --ipc: string@none                      # IPC namespace ('private', 'host', or path)
    --isolation: string@none                # Process isolation type
    --jobs: string@none                     # Number of parallel build stages
    --label: string@none                    # Set metadata labels for the image
    --layer-label: string@none              # Metadata labels for intermediate images
    --layers                                # Use intermediate layers during build
    --logfile: path                         # Log output to file
    --logsplit                              # Split logfile per platform
    --manifest: string@none                 # Add image to manifest list
    --memory(-m): string@none               # Memory limit (<number>[<unit>])
    --memory-swap: string@none              # Memory + swap limit
    --network: string@podman-networks.name  # Network mode or namespace
    --no-cache                              # Do not use cached images
    --no-hostname                           # Do not create /etc/hostname
    --no-hosts                              # Do not create /etc/hosts
    --omit-history                          # Omit build history from image
    --os: string@none                       # Override target OS (default: linux)
    --os-feature: string@none               # Required OS feature
    --os-version: string@none               # Required OS version
    --output(-o): string@none               # Output destination (type=local,dest=path)
    --pid: string@none                      # PID namespace ('private', 'host', or path)
    --platform: string@none                 # Target platform OS/ARCH[/VARIANT]
    --pull: string@[always missing never newer "true" "false"]  # Image pull policy
    --quiet(-q)                             # Suppress build output
    --retry: string@none                    # Number of push/pull retries
    --retry-delay: string@none              # Delay between retries
    --rewrite-timestamp                     # Rewrite layer timestamps
    --rm                                    # Remove intermediate containers on success
    --runtime-flag: string@none             # Global flags for container runtime
    --sbom: string@none                     # SBOM preset configuration
    --sbom-image-output: string@none        # Add SBOM results to image path
    --sbom-image-purl-output: string@none   # Add SBOM purl results to image path
    --sbom-merge-strategy: string@none      # Merge SBOM results strategy
    --sbom-output: path                     # Write SBOM results to file
    --sbom-purl-output: path                # Write SBOM purl results to file
    --sbom-scanner-command: string@none     # Scanner command inside scanner image
    --sbom-scanner-image: string@none       # Scanner image to use
    --secret: string@none                   # Secret file exposed to the build
    --security-opt: string@none             # Security options
    --shm-size: string@none                 # Size of /dev/shm
    --sign-by: string@none                  # Sign image with GPG fingerprint
    --skip-unused-stages                    # Skip unused build stages
    --source-date-epoch: string@none        # Set timestamps relative to epoch
    (
        --squash                            # Squash image layers into one
        | --squash-all                      # Squash all layers into one
    )?
    --ssh: string@none                      # SSH agent socket or keys
    --stdin                                 # Pass stdin into containers
    --tag(-t): string@none                  # Tag name for the built image
    --target: string@none                   # Target build stage
    --timestamp: string@none                # Set timestamps in image and layers
    --tls-verify                            # Require HTTPS and verify certificates
    --ulimit: string@none                   # Ulimit options
    --unsetannotation: string@none          # Unset inherited annotations
    --unsetenv: string@none                 # Unset environment variables
    --unsetlabel: string@none               # Unset inherited labels
    --userns: string@none                   # User namespace mode or path
    --userns-gid-map: string@none           # GID mapping for user namespace
    --userns-gid-map-group: string@none     # Subgid group name
    --userns-uid-map: string@none           # UID mapping for user namespace
    --userns-uid-map-user: string@none      # Subuid user name
    --uts: string@none                      # UTS namespace mode or path
    --variant: string@none                  # Override image variant
    --volume(-v): podman-volume             # Bind mount a volume into container
    --help                                  # Print usage
]


# List the images.
@alias [ls]
export extern "podman image list" [
    repository?: string@none                         # Only show images of this repository[:tag]
    --all(-a)                                        # Show all images (default hides intermediate images)
    --digests                                        # Show digests
    --filter(-f): string@none                        # Filter output based on conditions provided
    (
        --format: string@none                        # Change the output format to JSON or a Go template
        | --quiet(-q)                                # Display only image IDs
    )?
    --history                                        # Display the image name history
    --no-trunc                                       # Do not truncate output
    --noheading(-n)                                  # Do not print column headings
    --sort: string@[created id repository size tag]  # Sort by created, id, repository, size, or tag
    --help(-h)                                       # Print usage
]


# Remove images.
@alias [rm]
export extern "podman image remove" [
    ...images: string@podman-images.image  # The images to remove
    --all(-a)                              # Remove all images
    --force(-f)                            # Force Removal of the image
    --ignore(-i)                           # Ignore errors if a specified image does not exist
    --no-prune                             # Do not remove dangling images
    --help(-h)                             # Print usage
]


# Pull an image from a registry.
@at-most-one [--platform --arch]
@at-most-one [--platform --os]
export extern "podman image pull" [
    image: string@podman-images.image              # NAME[:TAG|@DIGEST]
    --all-tags(-a)                                 # All tagged images in the repository will be pulled
    --arch: string@none                            # Use ARCH instead of the architecture of the machine for choosing images
    --authfile: path                               # Path of the authentication file
    --cert-dir: directory                          # Pathname of a directory containing TLS certificates and keys
    --creds: string@none                           # Credentials (USERNAME:PASSWORD) to use for authenticating to a registry
    --decryption-key: path                         # Key needed to decrypt the image
    --disable-content-trust                        # This is a Docker specific option and is a NOOP
    --os: string@none                              # Use OS instead of the running OS for choosing images
    --platform: string@none                        # Specify the platform for selecting the image
    --policy: string@[always missing never newer]  # Specify a policy for pulling images
    --quiet(-q)                                    # Suppress output information when pulling images
    --retry: string@none                           # Number of times to retry in case of failure when performing pull
    --retry-delay: string@none                     # Delay between retries in case of pull failures
    --tls-verify                                   # Require HTTPS and verify certificates when contacting registries
    --variant: string@none                         # Use VARIANT instead of the running architecture variant for choosing images
    --help(-h)                                     # Print usage
]


# Push an image to a registry.
export extern "podman image push" [
    image: string@podman-images.image      # The image to push
    destination?: string@none              # The destination (transport:details), default the image name
    --authfile: path                       # Path of the authentication file
    --cert-dir: directory                  # Path to a directory containing TLS certificates and keys
    --compress                             # Compress tarball image layers when pushing to a directory using the 'dir' transport
    --compression-format: string@[gzip zstd zstd:chunked]  # Compression format to use
    --compression-level: string@none       # Compression level to use
    --creds: string@none                   # Credentials (USERNAME:PASSWORD) to use for authenticating to a registry
    --digestfile: path                     # Write the digest of the pushed image to the specified file
    --disable-content-trust                # This is a Docker specific option and is a NOOP
    --encrypt-layer: string@none           # Layers to encrypt, 0-indexed layer indices with support for negative indexing
    --encryption-key: string@none          # Key with the encryption protocol to use to encrypt the image
    --force-compression                    # Use the specified compression algorithm even if the destination contains a differently-compressed variant already
    --format(-f): string@[oci v2s1 v2s2]   # Manifest type to use when pushing to a registry
    --quiet(-q)                            # Suppress output information when pushing images
    --remove-signatures                    # Discard any pre-existing signatures in the image
    --retry: string@none                   # Number of times to retry in case of failure when performing push
    --retry-delay: string@none             # Delay between retries in case of push failures
    --sign-by: string@none                 # Add a signature at the destination using the specified key
    --sign-by-sq-fingerprint: string@none  # Sign the image using a Sequoia-PGP key with the specified FINGERPRINT
    --sign-by-sigstore: path               # Sign the image using a sigstore parameter file at PATH
    --sign-by-sigstore-private-key: path   # Sign the image using a sigstore private key at PATH
    --sign-passphrase-file: path           # Read a passphrase for signing an image from PATH
    --tls-verify                           # Require HTTPS and verify certificates when contacting registries
    --help(-h)                             # Print usage
]


# Add a name to an image.
export extern "podman image tag" [
    source: string@podman-images.image  # The image to tag
    ...targets: string@none             # The new names (TARGET_IMAGE[:TAG])
    --help(-h)                          # Print usage
]


# Save images to an archive.
export extern "podman image save" [
    ...images: string@podman-images.image  # The images to save
    --compress                             # Compress tarball image layers when saving to a directory using the 'dir' transport
    --format: string@[docker-archive oci-archive oci-dir docker-dir]  # Save image to the given format
    --multi-image-archive(-m)              # Interpret additional arguments as images not tags and create a multi-image-archive
    --output(-o): path                     # Write to a specified file (default: stdout, which must be redirected)
    --quiet(-q)                            # Suppress the output
    --uncompressed                         # Accept uncompressed layers when copying OCI images
    --help(-h)                             # Print usage
]


# Load images from an archive.
export extern "podman image load" [
    --input(-i): path  # Read from specified archive file (default: stdin)
    --quiet(-q)        # Suppress the output
    --help(-h)         # Print usage
]


# Show the history of an image.
export extern "podman image history" [
    image: string@podman-images.image  # The image
    (
        --format: string@none          # Change the output to JSON or a Go template
        | --quiet(-q)                  # Display the numeric IDs only
    )?
    --human(-H)                        # Display sizes and dates in human readable format
    --no-trunc                         # Do not truncate the output
    --help(-h)                         # Print usage
]

# Show the configuration of images.
export extern "podman image inspect" [
    ...images: string@podman-images.image  # The images to inspect
    --format(-f): string@none              # Format the output to a Go template or json
    --help(-h)                             # Print usage
]

# Check whether an image exists locally.
export extern "podman image exists" [
    image: string@podman-images.image  # The image
    --help(-h)                         # Print usage
]

# Inspect changes to an image's file systems
export extern "podman image diff" [
    image: string@podman-images.image    # The image
    image2?: string@podman-images.image  # A second image to compare against
    --format: string@[json]              # Change the output format
    --help(-h)                           # Print usage
]

# Import a tarball to create a filesystem image
export extern "podman image import" [
    path: path                  # The tarball (or URL) to import
    reference?: string@none     # The name for the new image
    --arch: string@none         # Set the architecture of the imported image
    --change(-c): string@none   # Apply an instruction to the created image (CMD, ENTRYPOINT, ENV, EXPOSE, LABEL, ONBUILD, STOPSIGNAL, USER, VOLUME, WORKDIR)
    --message(-m): string@none  # Set commit message for the imported image
    --os: string@none           # Set the OS of the imported image
    --quiet(-q)                 # Suppress output
    --variant: string@none      # Set the variant of the imported image
    --help(-h)                  # Print usage
]

# Mount an image's root filesystem
export extern "podman image mount" [
    ...images: string@podman-images.image  # The images to mount
    --all(-a)                              # Mount all images
    --format: string@[json]                # Print the mounted images in the specified format
    --help(-h)                             # Print usage
]

# Remove unused images.
export extern "podman image prune" [
    --all(-a)              # Remove all images not in use by containers, not just dangling ones
    --build-cache          # Remove persistent build cache created by --mount=type=cache
    --external             # Remove images even when they are used by external containers (e.g., by build containers)
    --filter: string@none  # Provide filter values (e.g. 'label=<key>=<value>')
    --force(-f)            # Do not prompt for confirmation
    --help(-h)             # Print usage
]

# Search registries for images.
export extern "podman search" [
    term: string@none          # The search term (registry/term)
    --authfile: path           # Path of the authentication file
    --cert-dir: directory      # Path to a directory containing TLS certificates and keys
    --compatible               # List stars, official and automated columns (Docker compatibility)
    --creds: string@none       # Credentials (USERNAME:PASSWORD) to use for authenticating to a registry
    --filter(-f): string@none  # Filter output based on conditions provided
    --format: string@none      # Change the output format to JSON or a Go template
    --limit: string@none       # Limit the number of results
    --list-tags                # List the tags of the input registry
    --no-trunc                 # Do not truncate the output
    --tls-verify               # Require HTTPS and verify certificates when contacting registries
    --help(-h)                 # Print usage
]


# Log in to a container registry.
export extern "podman login" [
    registry?: string@hosts          # The registry
    --authfile: path                 # Path of the authentication file
    --cert-dir: directory            # Use certificates at the specified path to access the registry
    --compat-auth-file: path         # Path of a Docker-compatible config file to update instead
    --get-login                      # Return the current login user for the registry
    (
        --password(-p): string@none  # Password for registry
        | --password-stdin           # Take the password from stdin
    )?
    --secret: string@none            # Retrieve password from a podman secret
    --tls-verify                     # Require HTTPS and verify certificates when contacting registries
    --username(-u): string@none      # Username for registry
    --verbose(-v)                    # Write more detailed information to stdout
    --help(-h)                       # Print usage
]

# Log out of a container registry.
export extern "podman logout" [
    registry?: string@hosts   # The registry
    --all(-a)                 # Remove the cached credentials for all registries in the auth file
    --authfile: path          # Path of the authentication file
    --compat-auth-file: path  # Path of a Docker-compatible config file to update instead
    --help(-h)                # Print usage
]

# Print the version.
export extern "podman version" [
    --format(-f): string@none  # Change the output format to JSON or a Go template
    --help(-h)                 # Print usage
]


# Show information about the host and podman.
export extern "podman system info" [
    --format(-f): string@none  # Change the output format to JSON or a Go template
    --help(-h)                 # Print usage
]


# Run compose workloads with an external compose provider.
export extern "podman compose" [
    --dry-run                           # Execute command in dry run mode
    --in-pod: string@none               # Podman-compose: pod usage ('true', 'false', or a custom pod name)
    --pod-args: string@none             # Podman-compose: custom arguments passed to `podman pod`
    --podman-path: path                 # Podman-compose: alternate path to podman (default: the one in $PATH)
    --podman-args: string@none          # Podman-compose: custom global arguments passed to `podman`
    --podman-pull-args: string@none     # Podman-compose: custom arguments passed to `podman pull`
    --podman-push-args: string@none     # Podman-compose: custom arguments passed to `podman push`
    --podman-build-args: string@none    # Podman-compose: custom arguments passed to `podman build`
    --podman-inspect-args: string@none  # Podman-compose: custom arguments passed to `podman inspect`
    --podman-run-args: string@none      # Podman-compose: custom arguments passed to `podman run`
    --podman-start-args: string@none    # Podman-compose: custom arguments passed to `podman start`
    --podman-stop-args: string@none     # Podman-compose: custom arguments passed to `podman stop`
    --podman-rm-args: string@none       # Podman-compose: custom arguments passed to `podman rm`
    --podman-volume-args: string@none   # Podman-compose: custom arguments passed to `podman volume`
    --no-ansi                           # Podman-compose: do not print ANSI control characters
    --no-cleanup                        # Podman-compose: do not stop and remove existing pod and containers
    --parallel: string@none             # Podman-compose: number of parallel operations
    --verbose                           # Podman-compose: print debugging output
    --version(-v)                       # Show the compose provider's version
    --env-file: path                    # Specify an alternate environment file
    --file(-f): path                    # Compose configuration files
    --profile: string@none              # Specify a profile to enable
    --project-directory: directory      # Specify an alternate working directory
    --project-name(-p): string@none     # Project name
    --help(-h)                          # Print usage
]

# Create and start the services.
export extern "podman compose up" [
    ...services: string@podman-compose-services       # The services to start
    (
        --abort-on-container-exit                     # Stops all containers if any container was stopped
        | --detach(-d)                                # Detached mode: Run containers in the background
    )?
    --abort-on-container-failure                      # Stops all containers if any container stops with a non-zero exit code
    --always-recreate-deps                            # Recreate dependent containers
    (
        --build                                       # Build images before starting containers
        | --no-build                                  # Don't build an image, even if it's missing
    )?
    --build-arg: string@none                          # Podman-compose: set build-time variables for services
    --exit-code-from: string@podman-compose-services  # Return the exit code of the selected service container
    (
        --force-recreate                              # Recreate containers even if their configuration and image haven't changed
        | --no-recreate                               # If containers already exist, don't recreate them
    )?
    --no-cache                                        # Podman-compose: do not use cache when building the image
    --no-color                                        # Produce monochrome output
    --no-deps                                         # Don't start linked services
    --no-log-prefix                                   # Don't print prefix in logs
    --no-start                                        # Don't start the services after creating them
    --pull: string@[always missing never]             # Pull image before running
    --pull-always                                     # Podman-compose: attempt to pull a newer image, failing even if it exists locally
    --quiet-pull                                      # Pull without printing progress information
    --remove-orphans                                  # Remove containers for services not defined in the Compose file
    --renew-anon-volumes(-V)                          # Recreate anonymous volumes instead of retrieving data from the previous containers
    --scale: string@none                              # Scale SERVICE to NUM instances (SERVICE=NUM)
    --timeout(-t): string@none                        # Use this timeout in seconds for container shutdown
    --timestamps                                      # Show timestamps
    --wait                                            # Wait for services to be running|healthy. Implies detached mode
    --help(-h)                                        # Print usage
    --dry-run                                         # Execute command in dry run mode
]

# Stop and remove the services.
export extern "podman compose down" [
    ...services: string@podman-compose-services  # The services to stop and remove
    --remove-orphans                             # Remove containers for services not defined in the Compose file
    --rmi: string@[all local]                    # Remove images used by services
    --timeout(-t): string@none                   # Specify a shutdown timeout in seconds
    --volumes(-v)                                # Remove named volumes declared in the "volumes" section and anonymous volumes
    --help(-h)                                   # Print usage
    --dry-run                                    # Execute command in dry run mode
]

# List the services' containers.
export extern "podman compose ps" [
    ...services: string@podman-compose-services  # The services to list
    --all(-a)                                    # Show all stopped containers
    --filter: string@none                        # Filter services by a property
    (
        --format: string@none                    # Format output using a custom template
        | --quiet(-q)                            # Only display IDs
    )?
    --no-trunc                                   # Don't truncate output
    --orphans                                    # Include orphaned services (not declared by project) (default true)
    --services                                   # Display services
    --status: string@[paused restarting removing running dead created exited]  # Filter services by status
    --help(-h)                                   # Print usage
    --dry-run                                    # Execute command in dry run mode
]

# Print the services' logs.
export extern "podman compose logs" [
    ...services: string@podman-compose-services  # The services whose logs to show
    --follow(-f)                                 # Follow log output
    --no-color                                   # Produce monochrome output
    --no-log-prefix                              # Don't print prefix in logs
    --since: string@none                         # Show logs since timestamp or relative (e.g. 42m)
    --tail(-n): string@none                      # Number of lines to show from the end of the logs for each container
    --timestamps(-t)                             # Show timestamps
    --until: string@none                         # Show logs before a timestamp or relative time
    --help(-h)                                   # Print usage
]

# Build the services' images.
export extern "podman compose build" [
    ...services: string@podman-compose-services  # The services to build
    --build-arg: string@none                     # Set build-time variables for services
    --no-cache                                   # Do not use cache when building the image
    --pull                                       # Always attempt to pull a newer version of the image
    --push                                       # Push service images
    --quiet(-q)                                  # Don't print anything to STDOUT
    --help(-h)                                   # Print usage
]

# Run a command in a service's container.
export extern "podman compose exec" [
    service: string@podman-compose-services  # The service
    ...command: string@command               # The command to run, and its arguments
    --detach(-d)                             # Detached mode: Run command in the background
    --env(-e): podman-env                    # Set environment variables
    --index: string@none                     # Index of the container if service has multiple replicas
    --no-TTY(-T)                             # Disable pseudo-TTY allocation
    --privileged                             # Give extended privileges to the process
    --user(-u): string@users                 # Run the command as this user
    --workdir(-w): string@none               # Path to workdir directory for this command
    --help(-h)                               # Print usage
]

# Run a one-off command in a new service container.
export extern "podman compose run" [
    service: string@podman-compose-services  # The service
    ...command: string@command               # The command to run, and its arguments
    --build                                  # Build image before starting container
    --detach(-d)                             # Run container in background and print container ID
    --entrypoint: string@none                # Override the entrypoint of the image
    --env(-e): podman-env                    # Set environment variables
    --interactive(-i)                        # Keep STDIN open even if not attached
    --label(-l): string@none                 # Add or override a label
    --name: string@none                      # Assign a name to the container
    --no-TTY(-T)                             # Disable pseudo-TTY allocation
    --no-deps                                # Don't start linked services
    --publish(-p): podman-port               # Publish a container's port(s) to the host
    --remove-orphans                         # Remove containers for services not defined in the Compose file
    --rm                                     # Automatically remove the container when it exits
    --service-ports                          # Run command with all service's ports enabled and mapped to the host
    --use-aliases                            # Use the service's network aliases in the network(s) the container connects to
    --user(-u): string@users                 # Run as specified username or uid
    --volume(-v): podman-volume              # Bind mount a volume
    --workdir(-w): string@none               # Working directory inside the container
    --help(-h)                               # Print usage
]

# Pull the services' images.
export extern "podman compose pull" [
    ...services: string@podman-compose-services  # The services to pull
    --ignore-pull-failures                       # Pull what it can and ignores images with pull failures
    --include-deps                               # Also pull services declared as dependencies
    --quiet(-q)                                  # Pull without printing progress information
    --help(-h)                                   # Print usage
]

# Restart services.
export extern "podman compose restart" [
    ...services: string@podman-compose-services  # The services to restart
    --no-deps                                    # Don't restart dependent services
    --timeout(-t): string@none                   # Specify a shutdown timeout in seconds
    --help(-h)                                   # Print usage
    --dry-run                                    # Execute command in dry run mode
]

# Stop services.
export extern "podman compose stop" [
    ...services: string@podman-compose-services  # The services to stop
    --timeout(-t): string@none                   # Specify a shutdown timeout in seconds
    --help(-h)                                   # Print usage
    --dry-run                                    # Execute command in dry run mode
]

# Start services.
export extern "podman compose start" [
    ...services: string@podman-compose-services  # The services to start
    --help(-h)                                   # Print usage
]


# Create a network.
export extern "podman network create" [
    name?: string@none                            # The name of the new network
    --disable-dns                                 # Disable dns plugin
    --dns: string@none                            # DNS servers this network will use
    --driver(-d): string@[bridge macvlan ipvlan]  # Driver to manage the network
    --gateway: string@none                        # IPv4 or IPv6 gateway for the subnet
    --ignore                                      # Don't fail if network already exists
    --interface-name: string@none                 # Interface name which is used by the driver
    --internal                                    # Restrict external access from this network
    --ip-range: string@none                       # Allocate container IP from range
    --ipam-driver: string@[host-local dhcp none]  # IP Address Management Driver
    --ipv6                                        # Enable IPv6 networking
    --label: string@none                          # Set metadata on a network
    --opt(-o): string@none                        # Set driver specific options
    --route: string@none                          # Static routes
    --subnet: string@none                         # Subnets in CIDR format
    --help(-h)                                    # Print usage
]

# List the networks.
@alias [ls]
export extern "podman network list" [
    --filter(-f): string@none  # Provide filter values (e.g. 'name=podman')
    (
        --format: string@none  # Pretty-print networks to JSON or using a Go template
        | --quiet(-q)          # Display only names
    )?
    --no-trunc                 # Display the full network ID
    --noheading                # Do not print headers
    --help(-h)                 # Print usage
]

# Remove networks.
@alias [rm]
export extern "podman network remove" [
    ...networks: string@podman-networks.name  # The networks to remove
    --force(-f)                               # Remove any containers using network
    --time(-t): string@none                   # Seconds to wait for running containers to stop before killing the container
    --help(-h)                                # Print usage
]

# Show the configuration of networks.
export extern "podman network inspect" [
    ...networks: string@podman-networks.name  # The networks to inspect
    --format(-f): string@none                 # Pretty-print network to JSON or using a Go template
    --help(-h)                                # Print usage
]

# Connect a container to a network.
export extern "podman network connect" [
    network: string@podman-networks.name      # The network
    container: string@podman-containers.name  # The container to connect
    --alias: string@none                      # Network scoped alias for container
    --ip: string@none                         # Set a static ipv4 address for this container network
    --ip6: string@none                        # Set a static ipv6 address for this container network
    --mac-address: string@none                # Set a static mac address for this container network
    --help(-h)                                # Print usage
]

# Disconnect a container from a network.
export extern "podman network disconnect" [
    network: string@podman-networks.name      # The network
    container: string@podman-containers.name  # The container to disconnect
    --force(-f)                               # Force removal of container from network
    --help(-h)                                # Print usage
]

# Check whether a network exists.
export extern "podman network exists" [
    network: string@podman-networks.name  # The network
    --help(-h)                            # Print usage
]

# Remove unused networks.
export extern "podman network prune" [
    --filter: string@none  # Provide filter values (e.g. 'label=<key>=<value>')
    --force(-f)            # Do not prompt for confirmation
    --help(-h)             # Print usage
]


# Create a volume.
export extern "podman volume create" [
    name?: string@none         # The name of the new volume
    --driver(-d): string@none  # Specify volume driver name
    --gid: string@none         # Set a GID for the volume
    --ignore                   # Don't fail if volume already exists
    --label(-l): string@none   # Set metadata for a volume
    --opt(-o): string@none     # Set driver specific options
    --uid: string@none         # Set a UID for the volume
    --help(-h)                 # Print usage
]

# List the volumes.
@alias [ls]
export extern "podman volume list" [
    --filter(-f): string@none  # Filter volume output
    (
        --format: string@none  # Format volume output using JSON or a Go template
        | --quiet(-q)          # Print volume output in quiet mode
    )?
    --noheading(-n)            # Do not print headers
    --help(-h)                 # Print usage
]

# Remove volumes.
@alias [rm]
export extern "podman volume remove" [
    ...volumes: string@podman-volumes.name  # The volumes to remove
    --all(-a)                               # Remove all volumes
    --force(-f)                             # Remove a volume by force, even if it is being used by a container
    --time(-t): string@none                 # Seconds to wait for running containers to stop before killing the container
    --help(-h)                              # Print usage
]

# Show the configuration of volumes.
export extern "podman volume inspect" [
    ...volumes: string@podman-volumes.name  # The volumes to inspect
    --all(-a)                               # Inspect all volumes
    --format(-f): string@none               # Format volume output using Go template
    --help(-h)                              # Print usage
]

# Check whether a volume exists.
export extern "podman volume exists" [
    volume: string@podman-volumes.name  # The volume
    --help(-h)                          # Print usage
]

# Remove unused volumes.
export extern "podman volume prune" [
    --filter: string@none  # Provide filter values (e.g. 'label=<key>=<value>')
    --force(-f)            # Do not prompt for confirmation
    --help(-h)             # Print usage
]


# Show podman's disk usage.
export extern "podman system df" [
    --format: string@none  # Pretty-print images using a Go template
    --verbose(-v)          # Show detailed information on disk usage
    --help(-h)             # Print usage
]

# Remove unused data.
export extern "podman system prune" [
    --all(-a)              # Remove all unused data
    --build                # Remove build containers
    --external             # Remove container data in storage not controlled by podman
    --filter: string@none  # Provide filter values (e.g. 'label=<key>=<value>')
    --force(-f)            # Do not prompt for confirmation. The default is false
    --volumes              # Prune volumes
    --help(-h)             # Print usage
]

# Print the events of the podman service.
export extern "podman system events" [
    --filter(-f): string@none  # Filter output
    --format: string@none      # Format the output using a Go template
    --no-trunc                 # Do not truncate the output
    --since: string@none       # Show all events created since timestamp
    --stream                   # Stream new events; for testing only
    --until: string@none       # Show all events until timestamp
    --help(-h)                 # Print usage
]


# List the destinations of the podman service.
@alias [ls]
export extern "podman system connection list" [
    (
        --format(-f): string@none  # Custom Go template for printing connections
        | --quiet(-q)              # Print only the connection names
    )?
    --help(-h)                     # Print usage
]

# Set the default destination.
export extern "podman system connection default" [
    connection: string@podman-connections.name  # The connection to make the default
    --help(-h)                                  # Print usage
]

# Remove a destination.
@alias [rm]
export extern "podman system connection remove" [
    connection?: string@podman-connections.name  # The connection to remove
    --all(-a)                                    # Remove all connections
    --help(-h)                                   # Print usage
]
